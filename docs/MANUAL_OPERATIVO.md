# Manual Operativo — Pipeline PLE Costo Cero

Este documento describe exactamente cómo funciona el pipeline, cómo operarlo y cómo diagnosticarlo. Sin adivinanzas: cada afirmación está verificada contra el sistema real al 10 dic 2026.

---

## 1. Arquitectura del pipeline (verificada)

```
[Tareas PLE: 29 dev tasks en HuggingFace google/physical-engineerings-last-exam]
        |
        v
[eval/run.py del kit ple-main]  ← corre en WSL como root, via tmux "evalrun"
        |  - construye imagen docker del harness agent-harnes (se cachea)
        |  - construye imágenes de entorno de cada tarea
        |  - lanza trials 2 en paralelo via Harbor 0.20.0
        v
[Contenedores por trial]
  - plebench-serve-XXX     → corre el harness (serve.py → hermes agent)
  - plebench-egress-XXX    → proxy de salida (controla/qué red ve el agente)
  - <tarea>__env-main-1    → el "mundo" de la tarea (archivos, MCP servers)
  - <tarea>__verifier__    → corre DESPUÉS del agente, califica
        |
        v
[LLM calls] → egress → http://<docker-bridge>:4000/v1 (LiteLLM proxy en host WSL)
        |
        v
[Ollama localhost:11434] → gemma4-26b-32k (18GB, Q4_K_M, ctx 32768)
        |
        v
[GPU RTX 3060 12GB] — modelo corre ~21% GPU / 79% CPU (RAM 32GB)
```

**Datos de performance medidos:**
- Velocidad sostenida: 17.9 tok/s generación
- Ritmo observado en trials: ~4 turnos de agente por minuto
- Una tarea completa (fire-test medido): ~83 minutos incluyendo verificación
- 24 tareas a 2 paralelo: ~16 horas de corrida continua

## 2. Componentes y rutas exactas

| Componente | Ruta/ubicación |
|---|---|
| Repo harness (Windows) | `C:\Users\Cruz Sanchez\Agent_Harnes` |
| Copia WSL del harness | `/home/cruz_sanchez/Agent_Harnes` — **DEBE estar sincronizada con Windows** |
| Kit PLE | `/home/cruz_sanchez/ple-main` |
| Config proxy gemma (fuente) | `C:\...\Agent_Harnes\ops\proxy\proxy_gemma_config.yaml` |
| Config proxy (copia activa) | `/home/cruz_sanchez/proxy_gemma_config.yaml` |
| Env del eval | `/home/cruz_sanchez/pilot.env` (MODEL_PROXY_URL/KEY, HF_TOKEN, JUDGE_MODEL) |
| Log proxy | `/home/cruz_sanchez/logs/proxy_gemma.log` |
| Log eval actual | `/home/cruz_sanchez/logs/devset-gemma-4.log` |
| Resultados | `/home/cruz_sanchez/runs/devset-gemma-4/attempt1/jobs/dev/` |
| Credenciales Kaggle | `/home/cruz_sanchez/.kaggle/kaggle.json` (chmod 600) |
| Scripts de ops | `C:\...\Agent_Harnes\ops\wsl-setup\*.sh` → se copian a `/root/setup/` |

**Modelos que el proxy sirve** (todos apuntan al mismo gemma local):
- `gemma-4-26b` — nombre oficial listado en la competencia
- `gemma-4-26b-judge` — el juez local
- `gemini-4-neon` / `gemini-4-neon-judge` — alias legacy por si una copia vieja de submission.yaml pide neon

## 3. Operación: comandos exactos

### Lanzar todo desde cero (GPU libre)
```bash
# En PowerShell Windows — copiar script y ejecutar:
wsl -d Ubuntu -u root -- bash -c "bash /root/setup/launch_g4_nosolar.sh"
```
El script hace, en orden: mata corridas viejas, para contenedores huérfanos, lanza eval en tmux `evalrun` con las 24 tareas sin-solar, 2 paralelo.

**Prerequisito**: ollama corriendo + gemma caliente + proxy vivo. Si la máquina reinició, primero:
```bash
wsl -d Ubuntu -u root -- bash /root/setup/relaunch_gemma3.sh
```
(levanta ollama, calienta gemma, levanta proxy LiteLLM con uv, smoke test)

### Verificar salud de la corrida
```bash
wsl -d Ubuntu -u root -- bash /root/setup/pulse_gemma2.sh
```
Muestra: posts acumulados, errores de modelo (deben ser cero), GPU, contenedores, tail del eval.

### Verificar rewards/artifacts
```bash
wsl -d Ubuntu -u root -- bash /root/setup/check_first_rewards.sh
```

### Parar todo y liberar GPU
```bash
wsl -d Ubuntu -u root -- bash /root/setup/stop_eval_free_gpu.sh
```
**OJO**: si gemma queda en "Stopping..." atascado, hay que `pkill -9 -f ollama` (mata ollama entero; relanzar después con relaunch_gemma3.sh).

### Patrón confiable para scripts nuevos
1. Escribir `.sh` en Windows (`ops/wsl-setup/`)
2. Copiar: `cp '/mnt/c/Users/Cruz Sanchez/Agent_Harnes/ops/wsl-setup/X.sh' /root/setup/`
3. `sed -i 's/\r$//' /root/setup/X.sh` (quitar CRLF)
4. Ejecutar `bash /root/setup/X.sh`

**NUNCA** inline bash complejo desde PowerShell — el escaping de `$` y comillas falla sistemáticamente.

## 4. Diagnóstico: qué mirar según síntoma

| Síntoma | Causa probable verificada | Dónde mirar |
|---|---|---|
| 0 posts en proxy log | eval murió o mismatch de modelo | `tail logs/devset-gemma-4.log`; grep ModelNotFound en proxy log |
| ProxyModelNotFoundError | submission.yaml WSL desincronizado pide nombre que proxy no sirve | diff `submission.yaml` Windows vs `/home/cruz_sanchez/Agent_Harnes/` |
| Containers up, 0 archivos en job dir | NORMAL — artifacts se exportan al final del trial | no es bug; verificar posts fluyendo en vez |
| "no hay proceso hermes" via ps | `ps` NO EXISTE en las imágenes del kit | usar `/proc/<pid>/cmdline` en su lugar |
| judge timed out after 840s | CONOCIDO: prompts de calificación enormes + GPU compartida con 2 agentes. No afecta artifacts ni submission final (leaderboard califica con Claude Opus 5.5 propio) | grade.log del trial |
| Builds solar fallan | CONOCIDO: wget del keyring collaboraoffice.com muere exit 8 dentro de docker build (301 redirect → server error). Posible breakage upstream | por eso corremos --tasks sin las 5 solar |
| GPU llena sin eval corriendo | Predictor_anomalo (proyecto sísmico del usuario) tiene watchdog que respawnea y carga ~9.6GB | nvidia-smi; decision del usuario si coexisten o se turnan |
| VRAM no se libera tras unload | ollama atascado en "Stopping" | pkill -9 -f ollama |
| tmux vacío tras relogin | nohup NO sobrevive cierre de sesión WSL — usar siempre tmux | tmux ls |
| Modelo borrado en Windows rompe el pipeline | **CRÍTICO (incidente real 11 dic)**: el pipeline usa el ollama de WINDOWS, no uno nativo de WSL — WSL localhost:11434 se reenvía por localhost forwarding de WSL2. Los gemmas de Windows SON los del pipeline | verificar siempre con curl antes de borrar |

## 3.5 Topología REAL de ollama (verificada tras incidente 11 dic)

**El pipeline NO usa un ollama nativo de WSL.** La cadena real:
```
agente (docker) → egress → host.docker.internal:4000 (litellm en WSL)
  → localhost:11434 → [WSL2 localhost forwarding] → ollama serve de WINDOWS
  → GPU vía driver Windows
```
Existe un proceso `ollama serve` dentro de WSL pero es irrelevante — el puerto lo sirve Windows por forwarding. Evidencia: `curl localhost:11434/api/tags` desde WSL lista los modelos de Windows (neurosys/frankenstein).

**REGLA DURA antes de borrar/modificar modelos**: verificar qué servidor sirve el pipeline:
```bash
wsl -d Ubuntu -u root -- curl -s localhost:11434/api/tags
```
Si la lista muestra los modelos de Windows, el pipeline depende de Windows — no borrar gemma4 ni sus variantes de Windows jamás durante la competencia.

## 4.6 Uso de disco (medido 11 dic 2026)

| Componente | Tamaño | Notas |
|---|---|---|
| Docker build cache | 236 GB (156 GB reclamables) | el elefante — acelera rebuilds, no afecta corridas ni resultados |
| Docker imágenes | 79 GB (23 GB reclamables) | imágenes de entornos de tareas + verifiers |
| Modelos ollama | 34 GB | gemma4-26b-32k + gemma4:26b + ple-nanbeige (este último ya inútil, 8.3GB recuperables) |
| runs/artifacts | 7.1 GB | crece ~3-5 GB por corrida completa |
| Kit + repo | <60 MB | trivial |

**Limpieza segura cuando haga falta** (no afecta corridas en curso ni resultados):
- `docker builder prune` — recupera ~150GB pero la próxima corrida reconstruye imágenes (~30-60min extra una vez)
- Borrar `ple-nanbeige` de ollama — 8.3GB, el modelo fue descartado con evidencia
- Runs viejas (`devset-gemma-1/2`) si ya no se necesitan para comparación

**NO borrar**: `devset-gemma-4` y `devset-gemma-5-1p` — son la evidencia del experimento de ablación citada en el writeup.

## 4.5 Resiliencia ante crashes/cortes de luz (VERIFICADO en código y en crash real)

El kit tiene checkpointing integrado (`eval/run.py`):
- Función `checkpoints()`: thread de fondo que preserva resultados de tareas completadas aunque el proceso muera abruptamente
- Función `trials_by_task()`: al relanzar, tareas con `result.json` se reconocen como completas; las incompletas **se reintentan automáticamente**

**Regla operativa**: si la PC muere, relanzar con el MISMO nombre de corrida y MISMA lista de tareas — el sistema reanuda donde quedó. NO usar nombre nuevo (eso empieza de cero).

**Limitación verificada**: no hay checkpoint intra-tarea — una tarea al 90% se rehace desde cero (pérdida máxima ~80-90 min por tarea en curso). Evidencia real: crash del 10-11 dic, 12/24 tareas sobrevivieron intactas.

**Procedimiento post-crash**:
1. `bash /root/setup/experiment_1parallel.sh` pasos 1-4 (restaurar ollama+gemma+proxy) — o relaunch_gemma3.sh
2. Relanzar eval con mismo run-name y tasks
3. Verificar con morning_report.sh qué se preservó

## 5. Lo que está verificado vs lo que NO

**Verificado (evidencia directa):**
- gemma4:26b tool-calling correcto, 17.9 tok/s caliente, ctx 32k
- Pipeline completo genera artifacts reales (fire-test: 55 archivos exportados, deliverables + trajectory.json)
- El leaderboard califica con Claude Opus 5.5 propio — juez local es solo para iteración (eval/README.md)
- Regla de entry: commit de repo GitHub — cumplida (Harnes1974/agent-harnes)
- Self-hosting permitido: "served by any provider/self-hosted" (staff Kaggle); modelos submitibles son los google-cloud/<id> listados

**NO verificado (no afirmar sin evidencia):**
- Que los artifacts locales de gemma-4-26b self-hosteado sean aceptados como submission final sin cuestionamiento — la interpretación es sólida pero no hay confirmación oficial explícita de la ruta exacta google-cloud+self-hosted
- Que el breakage de Collabora afecte a todos los participantes (probable, no confirmado)
- Calidad real de gemma como agente en tareas complejas — fire-test produjo artifacts pero el reward del leaderboard es desconocido

## 6. Decisiones de diseño y su razón

1. **gemma-4-26b**: único modelo open-weight de los 11 listados que cabe en hardware consumo. MoE 3.8B activos → viable a 17.9 tok/s en 3060.
2. **Juez = mismo gemma**: costo cero. Sabemos que subestima la medición real (leaderboard usa Opus) — se usa solo para comparar iteraciones entre sí, no como número absoluto.
3. **2 paralelo**: el default. Bajar a 1 daría más aire al juez pero duplica el tiempo total. Se eligió throughput de artifacts.
4. **Excluir 5 solar — RESUELTO (2026-12-11)**: causa raíz encontrada. El `install.sh` de `nextcloud_browser` baja el keyring GPG de `https://collaboraoffice.com/downloads/gpg/...` que redirige a `www.collaboraonline.com` y ese dominio devuelve **HTTP 500** (upstream roto, no nuestro sistema). El repo apt en sí (flat, `Suites: ./`) está sano y el keyring existe en `www.collaboraoffice.com` directo. **Parche**: `sed` de la URL a `www.collaboraoffice.com` en los `install.sh` de las 5 tareas dentro del cache WSL (`~/.cache/plebench/tasks/<commit>/tasks/*/environment/tools/mcp_servers/nextcloud_browser/scripts/install.sh`, backups `.bak` creados). Script: `ops/wsl-setup/patch_collabora.sh`. ADVERTENCIA: si el cache de tasks se regenera (nuevo commit del dataset), el parche hay que reaplicarlo. En Stage 2 los builds corren en infra del evaluador — esto solo afecta generación local de artifacts.
5. **Hermes v0.22.2 pinneado**: commit exacto `d923a5e` para reproducibilidad — la competencia exige repo con commit inmutable.
