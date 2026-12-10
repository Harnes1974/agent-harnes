# Roadmap — Qué falta y qué se puede hacer

Estado al 10 dic 2026, 14:50. Deadline competencia: **5 enero 2027** (26 días restantes).

---

## Requisitos oficiales: gap analysis (verificado contra la página de la competencia 10 dic)

### Cumplidos ✓
- Repo GitHub con commit — `Harnes1974/agent-harnes`
- `submission.yaml` + `serve.py` + `harness.py` en raíz
- LICENSE Apache-2.0 ✓ (verificado contenido)
- `kit check` PASA
- `model_api = google-cloud/gemma-4-26b` — uno de los 11 oficiales
- **Estrategia self-hosted oficialmente legal** (textual de la página): artifacts generados localmente con modelo open-weight self-hosted + `model_api` cambiado al target antes de commit NO descalifica. En nuestro caso el modelo local ES el declarado — consistencia total.

### Faltantes ✗ (con acción)
1. **artifacts/ NO commiteados** — el commit final debe incluir el dir desempacado (≤512MiB, ≤10k archivos, sin LFS ni symlinks) generado por `eval/run.py` y pasar `kit artifacts`. Acción: cuando termine devset-gemma-4 → exportar, copiar a `artifacts/` en repo, commit.
2. **ple-submission GitHub App NO instalada** — obligatorio mientras el repo sea privado (usuario: Settings→Integrations o Marketplace, 2 min).
3. **Writeup Kaggle no existe** — max 2000 palabras, 5 criterios rubric, 3 figuras (arquitectura / score-vs-cost / failure-breakdown-29dev), cover image, SHA 40-char arriba, repo URL en Project Links. Draft en WRITEUP_DRAFT.md pero falta todo lo formal.
4. **Cross-model rubric (15pts)** — mínimo 2 modelos en las 29 dev tasks con tabla comparativa. Material disponible: gemini-4-neon histórico (fire-test 0.692), gemma-4-26b actual, nanbeige fracaso documentado.
5. **Repo público al cierre** — al final de la competencia.
6. **Figuras requieren corrida completa** — score-vs-cost y failure breakdown necesitan datos de las 29 dev (24 corriendo, 5 solar rotas).

### Decisión estratégica pendiente: model_api para Stage 2 (decidir antes del 5 ene, NO a ciegas)

Opciones documentadas:
- **gemma-4-26b** (actual): apuesta a costo mínimo absoluto en la frontera Pareto. Leaderboard oficial: posición baja.
- **gemini-4-hydrogen**: 0.401 leaderboard oficial, reportado como económico.
- **gemini-4-neon**: 0.507 leaderboard oficial — el más alto de los Gemini nuevos.

**Matiz crítico**: el model_api declarado no es un trámite — en Stage 2 el harness corre EN VIVO con ese modelo en las 56 tareas ocultas. Cambiar a neon/hydrogen significa competir de verdad con ese modelo (servido por Google, rápido). La decisión correcta requiere:
1. Score real de gemma en dev (devset-gemma-4, mañana)
2. Costo por token oficial de cada modelo en el cálculo Pareto de la competencia
3. Regla de decisión: si gemma dev-score es decente (>0.2), quedarse — el costo mínimo absoluto juega a favor en Pareto. Si gemma es malo (<0.1), cambiar a hydrogen/neon porque un score bajo no entra al Pareto por barato que sea.

### Intel estratégica de la página oficial
- **Scoring = performance-cost Pareto**: gemma-4-26b open-weight es de los más baratos — score decente + costo mínimo puede entrar al Pareto frontier contra Opus caros.
- **Stage 2 corre en infra de Google** (2 CPU, 4GB RAM, 6h/tarea, modelo servido por su proxy): nuestra velocidad local de GPU es irrelevante allá — solo importa la lógica del harness.
- **Umbral mínimo Stage 2: score medio 0.138** para calificar al Pareto.
- **Stage 2**: 56 tareas ocultas x 3 corridas = 168 task runs; re-corren muestra dev en vivo — hardcodear outputs = descalificación.
- Stage 1 es solo gate de calificación (Top 100); premios se deciden en Stage 2, ties se rompen con score del writeup.

---

## Lo hecho (no repetir)

- [x] Harness agent-harnes completo: hermes_runner + thinking_patch + tests, kit check PASA
- [x] gemma-4-26b validado como modelo viable en hardware propio (17.9 tok/s, tool-calling)
- [x] nanbeige descartado con evidencia (6h GPU, 0 tareas completadas)
- [x] Repo GitHub Harnes1974/agent-harnes creado y pusheado — entry desbloqueada
- [x] Cronología del proyecto documentada
- [x] Manual operativo con comandos exactos
- [x] Pipeline costo-cero corriendo end-to-end con artifacts reales
- [x] Credenciales Kaggle protegidas en WSL

## En curso ahora mismo

- **devset-gemma-4**: 24 tareas corriendo, ETA ~16h (mañana ~6am). Produce artifacts de todas las tareas; rewards locales parciales (juez timeoutea en rubric/checks-judge pero las `checks` puras sí califican).

## Pendientes ordenados por impacto

### P0 — Bloquean o mejoran la submission directamente

1. **Analizar rewards de devset-gemma-4 cuando termine** (mañana)
   - Qué tareas puntúan bien/mal con gemma
   - Leer trajectories de las peores: ¿el modelo falla o el harness lo sabotea?
   - Este análisis decide TODAS las iteraciones siguientes

2. **Iterar el harness según evidencia** (días 2-7)
   - `hermes_runner.py` tiene las reglas operativas — cada iteración debe medirse contra la anterior en las mismas tareas
   - Candidatos ya identificados: manejo de contexto largo (32k se llena en tareas grandes), early deliverable discipline, velocidad de turnos

3. **Writeup de la competencia** (empezar draft ya, refinar al final)
   - Documentar: modelo (gemma-4-26b self-hosted), juez, arquitectura del harness, decisiones
   - **Investigar requisito cross-model**: hay indicios de que el writeup pide comparación de 2 modelos — verificar en la página de la competencia antes de escribir
   - El fire-test 0.692 histórico (gemini de pago) vs gemma local podría servir como comparación

4. **Decidir y ejecutar la submission final** (semana 3-4)
   - Artifacts finales: deben exportarse por eval/run.py del harness commiteado, corriendo el model_api declarado
   - Hacer el repo público al cierre (regla explícita)

### P1 — Recuperan medición o cobertura

5. **Fix de las 5 tareas solar** (Collabora)
   - Verificar el destino final del redirect 301 de collaboraoffice.com (el test quedó interrumpido)
   - Si es breakage upstream: reportar en foro Kaggle (los organizers podrían fixear o confirmar que afecta a todos igual)
   - Workaround posible: pre-descargar keyring en la imagen o pin a versión espejo
   - Impacto: 5 tareas adicionales medibles = mejor estimación del score real

6. **Mejorar medición local del juez**
   - Hoy: judge timeout 840s en tareas rubric/checks-judge por GPU compartida
   - Opciones: recalificar offline después de la corrida (el kit soporta `--regrade RUN_DIR` sin re-correr harness), o correr el juez en una ventana sin agentes activos
   - Recordar: el número local es aproximado de todos modos — Opus es el juez real

### P2 — Riesgos e intel por aplicar

7. **Trampas de cero silencioso en Linux** (INTEL del foro, no aplicado)
   - Hay tareas donde ciertas acciones del agente puntúan cero sin error visible
   - Acción: al analizar trajectories, buscar patrones de tool calls que no producen efecto

8. **Egress proxy cierra conexiones idle a los 30min** (INTEL, no aplicado)
   - Si gemma hace generaciones muy largas de un solo stream, podría morir la conexión
   - Vigilar en logs: errores de red en agentes a los ~30min de una llamada

9. **Coexistencia GPU con Predictor_anomalo**
   - El proyecto sísmico del usuario tiene watchdog que respawnea y carga 9.6GB
   - Decisión pendiente del usuario: turnos horarios, o predictor en CPU-only, o predictor pausado hasta enero
   - **Sin resolver esto, cualquier reinicio de Windows puede dejar la corrida PLE sin VRAM a mitad de la noche**

### P3 — Exploración (solo si sobra tiempo)

10. **Comparación cross-model documentada**: gemini de pago (si el usuario recarga créditos alguna vez) vs gemma local en mismas tareas — material de writeup
11. **Optimización de velocidad ollama**: flash attention, KV cache quantization — medir si sube de 17.9 tok/s
12. **num_ctx mayor**: 32k puede quedar corto en tareas con muchos archivos; probar 48k-64k midiendo costo de velocidad

## Restricciones duras (no negociables, verificadas)

- Entry = 1 commit de repo GitHub — ya existe, mantenerlo actualizado
- Artifacts finales solo via eval/run.py del harness presentado — prohibido tocarlos a mano
- `openai-compatible/*` jamás en submission final — solo dev local
- Repo público al cierre de la competencia
- API keys fuera del repo siempre — scan antes de cada push

## Calendario sugerido

| Semana | Objetivo |
|---|---|
| 10-13 dic | devset-gemma-4 completo + análisis de rewards + primera iteración de harness |
| 14-20 dic | 2-3 iteraciones medidas de harness; fix solar; writeup draft completo |
| 21-27 dic | corrida de validación final con harness congelado; writeup final |
| 28 dic - 3 ene | artifacts finales exportados, verificación de formato, submission |
| 4-5 ene | buffer de emergencia, repo público, cierre |
