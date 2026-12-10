# Cronología del Proyecto PLE — Agent Harness

Competencia: Kaggle PLE (Professional Live Engineering). Deadline: 5 enero 2027.
Hardware: RTX 3060 12GB VRAM + 32GB RAM, Windows + WSL2 Ubuntu, Ollama local.

---

## Fase 1 — Descubrimiento y diseño del harness (antes del 10 dic 2026)

- Se construyó el harness híbrido `agent-harnes` basado en Hermes Agent v0.22.2 (commit pinneado `d923a5e`), con:
  - `hermes_runner.py`: reglas operativas (registro de deliverables temprano, cálculos reproducibles, validación de entregables desde rutas finales, resumen conciso).
  - `thinking_patch.py` aplicado en install.
  - Tests de regresión (pure-function y orquestador).
  - `submission.yaml` pasando `kit check`.
- Primeras corridas con Gemini de pago:
  - HTTP 402 persistente — la API de Gemini rechazaba sin créditos.
  - Baseline parcial histórico: fire-test 0.692 (verifier real).
- Investigación del foro de Kaggle:
  - Staff (Arijit Ray) confirmó: **no hay créditos gratuitos** por volumen de participantes.
  - Confirmado también: artifacts finales deben ser de uno de los 11 modelos listados, pero pueden ser **self-hosted** ("served by any provider/self-hosted").
  - Stage 2 promedia 3 ejecuciones con sanity checks.
- Reglas verificadas en `docs/rules.md` del kit:
  - Entry = **un commit de un repositorio GitHub** (literal, no alternativas).
  - Artifacts deben exportarse por `eval/run.py` del harness presentado, corriendo el `model_api` declarado — prohibido crearlos/editarlos a mano o con otro modelo.
  - `openai-compatible/*` solo válido para iteración dev local, nunca para submission.

## Fase 2 — Callejón nanbeige (9-10 dic 2026)

- Se importó `ple-nanbeige` (fine-tune propio BF16, 8.3GB) en Ollama como intento de costo cero.
- Smoke test de tool-calling: **válido** (8s, formato OpenAI correcto).
- Velocidad medida: ~9.4 tok/s.
- Corrida `devset-local-1`/`devset-local-2`: 6+ horas de GPU al 97%.
- **Resultado: fracaso productivo** — 0 artifacts, 0 rewards, 0 tareas completadas. El modelo era demasiado lento/verboso para completar trabajo agéntico real. nanbeige quedó descartado para este proyecto.
- Nota: nanbeige nunca podía generar artifacts finales válidos de todos modos (no está en la lista de 11).

## Fase 3 — El hallazgo decisivo: gemma-4-26b (10 dic 2026, mañana)

- **Decisión estratégica**: `google-cloud/gemma-4-26b` es el único modelo open-weight de los 11 listados que cabe en hardware de consumo.
- Investigación web: `gemma4:26b` en Ollama — 18GB descarga, Q4_K_M 16.8GB, arquitectura MoE con solo **3.8B parámetros activos**, licencia Apache 2.0.
- Descarga completada (~26-31 MB/s, ~12 min).
- **Validación en hardware real**:
  - Tool-calling: válido en 1s, formato OpenAI perfecto.
  - Velocidad sostenida caliente con num_ctx 32768: **16.2-17.9 tok/s** (3 mediciones).
  - Carga en memoria: 36s. Split ~79% GPU / 21% CPU.
  - Veredicto: 2x la velocidad de nanbeige con calidad de modelo moderno — viable para trabajo agéntico serio.
- `submission.yaml` actualizado a `model_api: google-cloud/gemma-4-26b` (ambas copias, Windows y WSL).

## Fase 4 — Pipeline de costo cero operativo (10 dic 2026, mediodía)

**Cronología detallada del día:**

| Hora aprox. | Evento |
|---|---|
| 10:56 | Diagnóstico: corrida nanbeige ocupaba GPU (11.3GB, 97%) sin producir nada en 6h |
| 11:00 | Decisión: matar pipeline nanbeige, pivotar todo a gemma |
| 11:04 | Descarga gemma4:26b iniciada en tmux (primera instancia murió por nohup; relanzada en tmux) |
| 11:16 | Descarga completa — 18GB instalados |
| 11:20 | Test en frío engañoso (3.7 tok/s incluía carga); test caliente correcto: 17.9 tok/s |
| 11:30 | `devset-gemma-1` lanzado — proxy LiteLLM con config gemma, juez `gemma-4-26b` |
| ~11:50 | **Falla detectada**: eval terminó en minutos con artifacts vacíos. Causa raíz: mismatch — copia WSL de `submission.yaml` aún decía `gemini-4-neon`, proxy no servía ese nombre → `ProxyModelNotFoundError` en cada llamada |
| 11:57 | Credenciales Kaggle guardadas en `/home/cruz_sanchez/.kaggle/kaggle.json` (chmod 600), backup en memoria persistente |
| 12:02 | Usuario cuestiona alternativas a GitHub (GitLab/HF/Kaggle Datasets); verificación de regla: GitHub es mandatorio literal |
| 12:09 | Usuario crea cuenta GitHub **Harnes1974** |
| 12:10 | `devset-gemma-2` relanzado con fix completo: submission sincronizado + alias fallback gemini-4-neon en proxy por resiliencia |
| 12:17 | Commit local de 81 archivos (scan de secretos limpio; clave Kaggle scrubbed de `setup_kaggle.sh`) |
| 12:18 | Repo `Harnes1974/agent-harnes` creado (privado, vacío) |
| 12:39 | **Push completado**: rama `main` en GitHub — bloqueante de entry RESUELTO |
| 12:25-12:50 | Trials corriendo: 24 tareas (2 paralelo). Verificación profunda: `serve.py` vivo, hermes inicializado (`SOUL.md`, `task.md` creados), GPU 33-36% sostenido, 4 turnos/min, cero errores de proxy |

## Fase 4.5 — Diagnóstico de los 5 builds fallidos (paralelo, 10 dic)

- Tareas afectadas (dominio eléctrico/utility): `solar-witness-test-package`, `solar-supplemental-review`, `pre-application-capacity-response`, `permission-to-operate-memo`, `backfeed-energization-reply`.
- Las 5 comparten install de MCP server `nextcloud_browser` en su imagen de entorno.
- Reproducción manual del build: PHP y Nextcloud 31.0.10 se instalan bien; muere exactamente en **"Installing Collabora Online (CODE) from Debian packages"**.
- Test de red en contenedor: `wget` del keyring de collaboraoffice.com falla con exit 8 (error HTTP del servidor tras redirect 301). El repo CODE-deb sí responde. Posible breakage upstream que afectaría a todos los participantes — pendiente confirmar destino final del redirect.
- Consecuencia: dev set local corre 24/29 tareas. Las 5 utility quedan sin medir localmente hasta resolver esto.

| 13:41 | **fire-test completa** — primera tarea del pipeline gemma con 55 archivos de artifacts exportados (deliverables, trajectory.json, logs) |
| ~13:45 | **Fallo del juez detectado**: `GRADER FAILED: judge timed out after 840s` x2. Causa: prompts de calificación enormes en GPU compartida con 2 agentes. Mitigación clave encontrada en eval/README: **el leaderboard califica con Claude Opus 5.5 propio** — el juez local solo aproxima para iteración; los artifacts no se ven afectados |
| 13:56 | Usuario necesita la GPU 10 min para otro pipeline — parada limpia del eval (contenedores + eval down; gemma atascado en "Stopping" requirió `pkill -9 ollama`) |
| 14:10 | GPU liberada pero ocupada de nuevo: se descubre que **Predictor_anomalo** (proyecto sísmico del usuario, creado ago-2026) corre una suite duplicada de daemons con watchdog que respawnea — 9.6GB VRAM. Usuario lo limpia manualmente |
| 14:19 | `devset-gemma-3` relanzado — pero entra a re-construir las 5 imágenes solar rotas (~1h perdida por corrida) |
| 14:23 | Decisión: relanzar como `devset-gemma-4` con `--tasks` explícito excluyendo las 5 solar (24 tareas) |
| 14:26 | **devset-gemma-4 verificado corriendo**: trials directos en 2.5min, GPU 42%, cooling-water-flush-plan y data-center-site-model activos |
| 14:30 | Documentación completa creada: `docs/MANUAL_OPERATIVO.md` + `docs/ROADMAP.md` a petición del usuario ("no estar adivinando") |

## Estado actual (10 dic 2026, ~14:30)

## Estado anterior (10 dic 2026, ~13:15)

**Resuelto:**
- Entry desbloqueada: repo GitHub con commit del harness ✓
- Pipeline costo-cero end-to-end: gemma-4-26b self-hosteado (modelo listado oficial) + proxy LiteLLM + juez gemma ✓
- `devset-gemma-2` corriendo con trabajo real verificado ✓
- Credenciales Kaggle almacenadas seguras ✓

**En curso:**
- `devset-gemma-2`: 24 tareas, estimado 12-36h de corrida continua (4 turnos/min/tarea, 2 paralelo).
- Primeros rewards/artifacts esperados en 2-4 horas.

**Pendiente:**
- Fix/workaround Collabora para las 5 tareas utility.
- Writeup: documentar modelo/juez; investigar requisito cross-model (comparación 2 modelos).
- INTEL por aplicar: trampas que dan cero silencioso en Linux; egress proxy cierra conexiones idle 30min.
- Hacer público el repo al cierre de la competencia (regla).

## Lecciones aprendidas (para no repetir)

1. **Verificar modelo end-to-end antes de correr**: el mismatch neon/gemma costó una corrida entera. El smoke test del proxy no basta — hay que verificar que el nombre que el harness envía coincide con lo que el proxy sirve.
2. **Copias divergentes matan**: `submission.yaml` existe en Windows Y WSL — editar una sola crea drift silencioso.
3. **Cold-start contamina benchmarks**: el primer test de gemma (3.7 tok/s) incluía carga de 18GB de disco. Medir caliente siempre.
4. **nohup no sobrevive en WSL** al cerrar la sesión — usar tmux para todo lo largo.
5. **Inline bash vía PowerShell es frágil** (escaping de `$`, comillas) — el patrón confiable es scripts `.sh` copiados a `/root/setup/` con `sed -i 's/\r$//'`.
6. **`ps` no existe en las imágenes de contenedor del kit** — inspeccionar procesos vía `/proc/<pid>/cmdline`.
7. **Velocidad ≠ viabilidad**: nanbeige era gratis y "funcionaba" pero jamás completó una tarea en 6h. La métrica que importa es tareas completadas, no tokens/s ni uptime.
8. **No hardcodear secretos en scripts del repo** — la clave Kaggle estuvo expuesta en `setup_kaggle.sh` hasta el scrub; verificar con grep antes de cada push.
