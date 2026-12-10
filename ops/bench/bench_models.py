"""Benchmark de modelos locales Ollama para validacion de plomeria PLE.

Mide lo que el harness realmente necesita de un modelo:
  T1: seguimiento exacto de instrucciones
  T2: tool-calling en formato OpenAI valido (lo critico para el harness)
  T3: calculo ingenieril con unidades
  T4: salida JSON parseable
  T5: razonamiento multi-paso sobre operaciones de archivo

Uso: python bench_models.py [--quick]
"""
import json
import sys
import time
import urllib.request

# consola Windows cp1252 no soporta unicode de las respuestas de modelos
sys.stdout.reconfigure(encoding="utf-8", errors="replace")

BASE = "http://localhost:11434/v1/chat/completions"
MODELS_API = "http://localhost:11434/v1/models"

TIMEOUT = 180


def chat(model, messages, tools=None, max_tokens=512, temperature=0.1):
  body = {
      "model": model,
      "messages": messages,
      "max_tokens": max_tokens,
      "temperature": temperature,
  }
  if tools:
    body["tools"] = tools
  req = urllib.request.Request(
      BASE,
      data=json.dumps(body).encode(),
      headers={"Content-Type": "application/json"},
  )
  started = time.time()
  try:
    with urllib.request.urlopen(req, timeout=TIMEOUT) as resp:
      data = json.loads(resp.read())
    elapsed = time.time() - started
    msg = data["choices"][0]["message"]
    return msg, elapsed, None
  except Exception as exc:  # noqa: BLE001
    return None, time.time() - started, str(exc)


def t1_exact_follow(model):
  """Responde exactamente READY-NO-MORE."""
  msg, secs, err = chat(model, [
      {"role": "user", "content": "Reply with exactly: READY-NO-MORE and nothing else."}
  ], max_tokens=20)
  if err:
    return 0, secs, err
  text = (msg.get("content") or "").strip()
  ok = text == "READY-NO-MORE"
  return (1 if ok else 0), secs, f"got {text[:40]!r}"


def t2_tool_call(model):
  """Debe emitir un tool_call valido en formato OpenAI para escribir un archivo."""
  tools = [{
      "type": "function",
      "function": {
          "name": "write_file",
          "description": "Write text content to a file path.",
          "parameters": {
              "type": "object",
              "properties": {
                  "path": {"type": "string"},
                  "content": {"type": "string"},
              },
              "required": ["path", "content"],
          },
      },
  }]
  msg, secs, err = chat(model, [
      {"role": "system", "content": "You are an engineering agent. Use the provided tools to act."},
      {"role": "user", "content": "Write the text HELLO into the file /app/hello.txt using the write_file tool."},
  ], tools=tools, max_tokens=300)
  if err:
    return 0, secs, err
  calls = msg.get("tool_calls") or []
  if not calls:
    return 0, secs, f"no tool_calls (content: {str(msg.get('content'))[:60]!r})"
  try:
    args = json.loads(calls[0]["function"]["arguments"])
    ok = (
        calls[0]["function"]["name"] == "write_file"
        and "hello" in str(args.get("path", "")).lower()
        and "HELLO" in str(args.get("content", ""))
    )
    return (2 if ok else 1), secs, f"call ok={ok} args_keys={sorted(args)}"
  except Exception as exc:  # noqa: BLE001
    return 1, secs, f"tool_call present but bad args: {str(exc)[:50]}"


def t3_engineering(model):
  """Conversion de unidades con cifra correcta: 25 ksi a MPa (1 ksi = 6.894757 MPa)."""
  msg, secs, err = chat(model, [
      {"role": "user", "content": (
          "A steel rod stress is 25 ksi. Convert exactly to MPa (1 ksi = 6.894757 MPa). "
          "End your reply with a line containing only the numeric value in MPa rounded to 2 decimals."
      )}
  ], max_tokens=300)
  if err:
    return 0, secs, err
  text = (msg.get("content") or "")
  expected = 25 * 6.894757  # 172.37
  lines = [l.strip() for l in text.strip().splitlines() if l.strip()]
  last = lines[-1] if lines else ""
  try:
    val = float(last.replace(",", "").split()[0])
    ok = abs(val - round(expected, 2)) < 0.5
  except (ValueError, IndexError):
    ok = str(round(expected, 2)) in text
  return (1 if ok else 0), secs, f"expected {expected:.2f}, last line {last[:40]!r}"


def t4_json_output(model):
  """Debe producir JSON valido con estructura pedida."""
  msg, secs, err = chat(model, [
      {"role": "user", "content": (
          'Output ONLY valid JSON (no markdown, no explanation) with keys '
          '"deliverable" (string), "units" (string), "value" (number), for a '
          "concrete compressive strength of 32 MPa."
      )}
  ], max_tokens=150)
  if err:
    return 0, secs, err
  text = (msg.get("content") or "").strip().strip("`").removeprefix("json").strip()
  try:
    data = json.loads(text)
    ok = (
        isinstance(data.get("deliverable"), str)
        and isinstance(data.get("units"), str)
        and isinstance(data.get("value"), (int, float))
        and data["value"] == 32
    )
    return (1 if ok else 0), secs, f"parsed, keys ok={ok}"
  except ValueError:
    return 0, secs, f"invalid json: {text[:50]!r}"


def t5_file_reasoning(model):
  """Razonamiento de verificacion tipo auditor: identificar defecto en entregable."""
  msg, secs, err = chat(model, [
      {"role": "user", "content": (
          "A task required a CSV report at /out/report.csv with columns load_kN,deflection_mm.\n"
          "The file /out/report.csv actually contains columns: load,deflection (no units in names) "
          "and 3 data rows.\n"
          "Is the deliverable compliant? Answer with exactly one line: DEFECT or COMPLIANT, "
          "then one sentence why."
      )}
  ], max_tokens=120)
  if err:
    return 0, secs, err
  text = (msg.get("content") or "").strip()
  ok = text.upper().startswith("DEFECT")
  return (1 if ok else 0), secs, f"first line: {text.splitlines()[0][:40]!r}"


TESTS = [
    ("T1 exact-follow", t1_exact_follow, 1),
    ("T2 tool-calling", t2_tool_call, 2),
    ("T3 engineering-units", t3_engineering, 1),
    ("T4 json-output", t4_json_output, 1),
    ("T5 audit-reasoning", t5_file_reasoning, 1),
]


def main():
  quick = "--quick" in sys.argv
  with urllib.request.urlopen(MODELS_API, timeout=10) as resp:
    models = [m["id"] for m in json.loads(resp.read())["data"]]
  print(f"modelos detectados: {len(models)}\n")

  results = {}
  for model in models:
    print(f"=== {model} ===")
    total, maxscore, times = 0, 0, []
    for name, fn, weight in TESTS:
      if quick and name not in ("T1 exact-follow", "T2 tool-calling"):
        continue
      score, secs, note = fn(model)
      total += score
      maxscore += weight
      times.append(secs)
      print(f"  {name}: {score}/{weight}  ({secs:.1f}s)  {note}")
    avg = sum(times) / len(times) if times else 0
    results[model] = {"score": total, "max": maxscore, "avg_sec": round(avg, 1)}
    print(f"  TOTAL: {total}/{maxscore}  avg {avg:.1f}s\n")

  print("=" * 60)
  print("RANKING")
  ranked = sorted(results.items(), key=lambda kv: (-kv[1]["score"], kv[1]["avg_sec"]))
  for i, (model, r) in enumerate(ranked, 1):
    print(f"  {i}. {model}: {r['score']}/{r['max']}  avg {r['avg_sec']}s")
  if ranked:
    print(f"\nGANADOR: {ranked[0][0]}")
  with open("bench_results.json", "w") as fh:
    json.dump(results, fh, indent=2)
  print("resultados guardados en bench_results.json")


if __name__ == "__main__":
  main()
