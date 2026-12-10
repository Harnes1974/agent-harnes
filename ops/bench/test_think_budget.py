"""Re-test de nanbeige42 con budget amplio: los bloques <think> consumian
el budget en el benchmark principal. Verifica si con tokens suficientes
el modelo completa pensamiento y responde correctamente."""
import json
import sys
import time
import urllib.request

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

BASE = "http://localhost:11434/v1/chat/completions"


def chat(model, messages, tools=None, max_tokens=2048):
  body = {"model": model, "messages": messages, "max_tokens": max_tokens, "temperature": 0.1}
  if tools:
    body["tools"] = tools
  req = urllib.request.Request(
      BASE, data=json.dumps(body).encode(), headers={"Content-Type": "application/json"}
  )
  t0 = time.time()
  with urllib.request.urlopen(req, timeout=300) as resp:
    data = json.loads(resp.read())
  return data["choices"][0]["message"], time.time() - t0, data["choices"][0].get("finish_reason")


def strip_think(text):
  """Simula lo que haria un cliente que ignora bloques think."""
  if "</think>" in text:
    return text.split("</think>")[-1].strip()
  return text.strip()


def main():
  model = "aurora-nanbeige42-v18m:latest"

  print("== T1 exact-follow con budget 2048 ==")
  msg, secs, fin = chat(model, [
      {"role": "user", "content": "Reply with exactly: READY-NO-MORE and nothing else."}
  ])
  text = (msg.get("content") or "").strip()
  clean = strip_think(text)
  print(f"  finish={fin} {secs:.1f}s rawlen={len(text)}")
  print(f"  post-think: {clean[:80]!r}")
  print(f"  PASS" if clean == "READY-NO-MORE" else f"  FAIL")

  print("\n== T3 engineering con budget 2048 ==")
  msg, secs, fin = chat(model, [
      {"role": "user", "content": (
          "A steel rod stress is 25 ksi. Convert exactly to MPa (1 ksi = 6.894757 MPa). "
          "End your reply with a line containing only the numeric value in MPa rounded to 2 decimals."
      )}
  ])
  text = (msg.get("content") or "").strip()
  clean = strip_think(text)
  lines = [l.strip() for l in clean.splitlines() if l.strip()]
  last = lines[-1] if lines else ""
  print(f"  finish={fin} {secs:.1f}s last-line: {last[:60]!r}")
  print(f"  contiene 172.37: {'172.37' in clean}")

  print("\n== T2 tool-calling (ya paso) confirmacion + latencia ==")
  tools = [{
      "type": "function",
      "function": {
          "name": "write_file",
          "description": "Write text content to a file path.",
          "parameters": {
              "type": "object",
              "properties": {"path": {"type": "string"}, "content": {"type": "string"}},
              "required": ["path", "content"],
          },
      },
  }]
  msg, secs, fin = chat(model, [
      {"role": "user", "content": "Write the text HELLO into /app/hello.txt using write_file."}
  ], tools=tools)
  calls = msg.get("tool_calls") or []
  print(f"  finish={fin} {secs:.1f}s tool_calls={len(calls)}")
  if calls:
    args = json.loads(calls[0]["function"]["arguments"])
    print(f"  path={args.get('path')!r} content={args.get('content')!r}")

  print("\n== T5 audit-reasoning con budget 2048 ==")
  msg, secs, fin = chat(model, [
      {"role": "user", "content": (
          "A task required a CSV report at /out/report.csv with columns load_kN,deflection_mm.\n"
          "The file actually contains columns: load,deflection (no units) and 3 data rows.\n"
          "Answer with exactly one line: DEFECT or COMPLIANT, then one sentence why."
      )}
  ])
  text = (msg.get("content") or "").strip()
  clean = strip_think(text)
  print(f"  finish={fin} {secs:.1f}s first-line: {clean.splitlines()[0][:60]!r}")
  print(f"  empieza DEFECT: {clean.upper().startswith('DEFECT')}")


if __name__ == "__main__":
  main()
