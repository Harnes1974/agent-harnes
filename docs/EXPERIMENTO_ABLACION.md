# Experimento de Ablación Controlada — Throughput vs Capacidad

**Materia prima para Writeup Criterio 1 (Insight & Failure Analysis, 25 pts) y Criterio 3 (Cross-Model, 15 pts).**
Datos verificados contra trajectories reales, 10-11 dic 2026.

---

## Pregunta experimental

Cuando un agente con modelo open-weight falla una tarea de ingeniería long-horizon, ¿la causa es la infraestructura de serving (throughput insuficiente → timeouts) o la capacidad del modelo (no seguir instrucciones específicas)?

La literatura de agentes usualmente confunde ambos modos de fallo bajo "el modelo no pudo". Este experimento los separa.

## Diseño

Ablación controlada con **una sola variable**: paralelismo de agentes sobre GPU compartida.

| | Config A (devset-gemma-4) | Config B (devset-gemma-5-1p) |
|---|---|---|
| Modelo | gemma-4-26b-32k self-hosted | idéntico |
| Harness | agent-harnes, mismo commit | idéntico |
| Tarea | `engineers-estimate-check` | idéntica |
| Juez | gemma-4-26b-judge | idéntico |
| **Variable** | **2 agentes en paralelo** | **1 agente (GPU dedicada)** |
| Throughput efectivo por agente | ~9 tok/s | ~18 tok/s |

## Resultados

| Métrica | Config A (2-paralelo) | Config B (1-paralelo) |
|---|---|---|
| Turnos alcanzados | 35 | **63** |
| Fallos de API en trajectory | presentes ("custom didn't answer after 3 attempts — temporarily unavailable") | **0** |
| Terminación | muerte por timeout de cliente a mitad de la tarea | completó su ciclo de trabajo |
| Reward final | 0.0 | **0.0** |
| Veredicto del juez | NOT DELIVERED | NOT DELIVERED — mismo archivo faltante |

## El contraste decisivo: qué pedía la tarea vs qué entregó

**La tarea pedía** (trajectory, turno 1, textual): auditar una estimación existente (`DSR_Ph3_Engineers_Estimate`) contra planos (hojas C-6, C-8, C-9) y tablas HGL (`DSR_Ph3_StormDrain_HGL`); entregar subtotal corregido de Section 2, tabla línea-por-línea de cambios con su hoja de origen, y el memo revisado.

**El agente entregó**: un diseño de drenaje pluvial **nuevo** — Line A, 14 reaches, análisis HGL propio (2,872.67 → 2,857.91 ft), velocidades máx 14.25 fps, freeboard mín 1.29 ft, estimación de costo de $1,276,934 en tubería RCP. Archivos: `plans.txt` (38KB), `unit_cost.txt` (28KB). Contenido técnicamente denso y coherente en sí mismo — pero correspondiente a **una tarea que nadie le pidió**.

## Interpretación: dos modos de fallo separados

**Modo 1 — Falla de infraestructura (eliminable)**: a throughput ~9 tok/s, las respuestas largas del agente exceden los timeouts del cliente del harness; tras 3 reintentos la tarea muere a mitad. Este modo es un artifact del serving local en GPU de consumo — en un endpoint rápido no existe.

**Modo 2 — Falla de capacidad (intrínseca al modelo)**: eliminado el Modo 1 por completo (cero errores de API, 63 turnos, ciclo completo), gemma-4-26b **deriva hacia patrones genéricos de ingeniería** en vez de ejecutar la instrucción específica. La tarea era de *auditoría contra documentos fuente*; el modelo produjo *diseño original*. La instrucción multi-fuente (3 referencias de archivos distintos que debían cruzarse) se pierde en favor del patrón más probable del entrenamiento: "haz ingeniería de drenaje".

## Por qué esto importa para la comunidad (ángulo writeup)

1. **El throughput es una variable de confusión oculta** en benchmarks de agentes self-hosted: un modelo puede parecer incapaz cuando el problema es el serving, y viceversa — un serving lento puede ocultar incapacidad al impedir que el agente complete suficiente trabajo para exhibir su falla real.
2. **Coherencia local ≠ corrección de tarea**: los entregables de gemma eran internamente consistentes, con números plausibles y estructura profesional. Un evaluador que solo mirara "produjo contenido técnico" concluiría éxito parcial. El reward 0.0 es correcto: la coherencia del contenido no compensa responder la pregunta equivocada.
3. **Long-horizon multi-source instruction following** es el cuello de botella real para modelos open-weight en ingeniería: no es razonamiento matemático (los cálculos hidráulicos eran competentes) sino la fidelidad a la consigna a lo largo de decenas de turnos.

## Contexto cross-model (Criterio 3)

| Modelo | Tamaño/tipo | Velocidad local | Resultado | Modo de fallo dominante |
|---|---|---|---|---|
| nanbeige4-3b bf16 | 3B dense, 8.3GB | 9.4 tok/s | 0 tareas en 6h GPU | latencia agéntica: correcto pero demasiado lento para el budget de tiempo |
| gemma-4-26b Q4 | 26B MoE (3.8B activos), 18GB | 17.9 tok/s | 0.0-0.014 dev | deriva de instrucción: rápido pero infiel a la consigna |
| gemini-4-neon | frontier cloud | n/a (API) | 0.692 fire-test (histórico) | — (capaz) |

## Cadena de evidencia (para auditores del writeup)

- Config A: `/runs/devset-gemma-4/attempt1/jobs/dev/engineers-estimate-check__KqkovcY/` — trajectory con fallo API en turno 35
- Config B: `/runs/devset-gemma-5-1p/attempt1/jobs/dev/engineers-estimate-check__9VpHq6a/` — 63 turnos, 0 fallos API, deliverables incorrectos
- Ambos con artifacts exportados por `eval/run.py` sin intervención manual

## Matiz decisivo: la incapacidad es dependiente del tipo de tarea (fire-test, Config B)

`fire-test-validation-memo` en Config B completó con resultado cualitativamente distinto:

- **51 turnos, 0 fallos de API** — mismo aislamiento de infraestructura que engineers-estimate
- **Entregó exactamente lo pedido**: `output/validation_memo.docx` + `output/email_to_bianca.txt`, formatos correctos
- **Contenido de ingeniería real y correcto**: simulación 131 min vs test certificado 118 min (reporte RBFMT-25-0918), error +13 min contra criterio de aceptación |E| ≤ 11.8 min (10% de D), incertidumbre de validación ±9 min, decisión FAIL correctamente fundamentada, análisis comparativo de gradientes térmicos (85°C test vs 79°C sim)
- **Juicio profesional defendible**: rechazó la cifra "enmendada" por el cliente (129 min) en favor del dato certificado — la decisión éticamente correcta en práctica de ingeniería
- Reward numérico no disponible: el juez local murió por timeout de 840s (problema conocido con prompts de calificación grandes, documentado antes del incidente)

### Hipótesis refinada: síntesis vs auditoría

| Tarea | Tipo cognitivo | Resultado Config B |
|---|---|---|
| engineers-estimate-check | **auditoría cruzada**: verificar estimación existente contra planos específicos, reportar diferencias | deriva total — generó diseño nuevo en vez de verificar el existente |
| fire-test-validation-memo | **síntesis**: integrar múltiples fuentes en un memo de validación | ejecución correcta — deliverables exactos, análisis metodológicamente correcto |

**gemma-4-26b puede sintetizar pero no puede auditar.** La auditoría exige resistir la generación de contenido nuevo y mantener fidelidad a fuentes específicas línea por línea; la síntesis permite que el patrón generativo del modelo trabaje a favor. Este es un modo de fallo más fino que "el modelo no es capaz" — y directamente accionable: harness o prompts que conviertan auditorías en subtareas de síntesis acotadas podrían mitigarlo parcialmente (a investigar).

## Pendiente antes de cerrar conclusiones

- [x] `fire-test-validation-memo` en Config B — NO repite deriva: entregó correctamente (sin reward numérico por timeout del juez)
- [ ] `emergency-spillway-check` en Config B — en curso (sobrevivió incidente de borrado de modelo 11 dic 9:15-9:40am)
- [ ] Posible re-calificación manual de fire-test Config B si se logra re-correr el verificador sobre artifacts existentes
