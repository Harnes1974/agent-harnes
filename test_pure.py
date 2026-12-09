"""Pure-function regression tests for harness.py and taskbridge.py.

Run: python test_pure.py
No network, no model, no docker required. Not part of the submission runtime;
excluded concerns only, safe to keep in the repo for reproducibility.
"""

import json
import sys

sys.path.insert(0, ".")

import harness  # noqa: E402
import taskbridge  # noqa: E402


def main() -> None:
  # clip: middle truncation by design, keeps head and tail
  assert harness.clip("abc", 3) == "abc"
  out = harness.clip("abcdef", 3)
  assert "characters cut" in out and out.startswith("ab") and out.endswith("f"), repr(out)
  print("clip ok (middle truncation as designed)")

  assert harness.visible("  hello  ") == "hello"
  assert harness.visible("   ") == ""
  print("visible ok")

  merged = harness.merged({"a": 1}, {"b": 2})
  assert merged == {"a": 1, "b": 2}, merged
  print("merged ok")

  blob = harness.log_safe_args("bash", {"command": "echo secret data here", "timeout_sec": 30})
  assert isinstance(blob, str)
  assert "secret" not in blob, blob
  assert "command_sha256" in blob, blob
  assert "command_chars" in blob, blob
  assert "30" in blob, blob
  print("log redaction ok")

  msgs = [
      {"role": "system", "content": "sys"},
      {"role": "user", "content": "hi"},
      {"role": "assistant", "content": "answer"},
  ]
  converted = harness.response_input(msgs)
  assert isinstance(converted, list) and len(converted) > 0
  print("response_input ok, len", len(converted))

  good = harness.parse_arguments({"arguments": '{"command": "ls"}'})
  assert good == {"command": "ls"}, good
  bad = harness.parse_arguments({"arguments": "not json{"})
  assert isinstance(bad, str), bad
  print("parse_arguments ok")

  assert taskbridge.time_share(21600, 1800) == 19800
  assert taskbridge.time_share(1000, 1800, 0.25) == 750
  assert taskbridge.time_share(None, 1800) is None
  print("time_share ok")
  print("ALL PURE FUNCTION TESTS PASS")


if __name__ == "__main__":
  main()
