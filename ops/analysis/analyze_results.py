#!/usr/bin/env python3
"""Analyze PLE dev-set run results: per-category breakdown, timing, failure modes.

Usage: python analyze_results.py <run_dir> [<run_dir2> ...]
Reads results.json from each run dir and prints a structured breakdown
suitable for the writeup's per-category analysis (criterion 1) and the
score-vs-cost figure data (criterion 4).
"""

import json
import sys
from collections import defaultdict
from pathlib import Path

# Dev-task category inference from task-id naming conventions.
# Verified against eval/run.py task ids observed in the dev set listing.
CATEGORY_HINTS = {
    "mesh": "mechanical/cfd",
    "cfd": "mechanical/cfd",
    "seismic": "civil/structural",
    "diaphragm": "civil/structural",
    "roof": "civil/structural",
    "shoring": "civil/structural",
    "spillway": "civil/hydraulic",
    "dam": "civil/hydraulic",
    "fill": "civil/geotechnical",
    "compaction": "civil/geotechnical",
    "mep": "mechanical/hvac",
    "hvac": "mechanical/hvac",
    "data-center": "electrical/facilities",
    "data-hall": "electrical/facilities",
    "backfeed": "electrical/power",
    "energization": "electrical/power",
    "cable": "electrical/power",
    "lv-": "electrical/power",
    "permission": "regulatory/compliance",
    "permit": "regulatory/compliance",
    "pre-application": "regulatory/compliance",
    "capacity": "regulatory/compliance",
    "landscape": "civil/site",
    "site": "civil/site",
    "estimate": "cost/quantities",
    "estimate-check": "cost/quantities",
}


def categorize(task_id: str) -> str:
    tid = task_id.lower()
    for hint, cat in CATEGORY_HINTS.items():
        if hint in tid:
            return cat
    return "other"


def analyze(run_dir: Path) -> dict:
    results_file = run_dir / "results.json"
    if not results_file.exists():
        return {"run": run_dir.name, "error": "no results.json"}
    data = json.loads(results_file.read_text(encoding="utf-8"))
    tasks = data.get("tasks", [])
    by_cat = defaultdict(list)
    rows = []
    for t in tasks:
        tid = t.get("id", "?")
        cat = categorize(tid)
        row = {
            "id": tid,
            "category": cat,
            "score": t.get("score"),
            "measured": bool(t.get("measured")),
            "seconds": t.get("seconds"),
            "status": str(t.get("status", ""))[:90],
        }
        by_cat[cat].append(row)
        rows.append(row)
    return {
        "run": run_dir.name,
        "score": data.get("score"),
        "complete": data.get("complete"),
        "unmeasured": data.get("unmeasured", []),
        "tasks": rows,
        "by_category": {
            cat: {
                "n": len(rs),
                "measured": sum(1 for r in rs if r["measured"]),
                "mean_score": (
                    sum(r["score"] or 0 for r in rs if r["measured"])
                    / max(1, sum(1 for r in rs if r["measured"]))
                ),
                "total_seconds": sum(r["seconds"] or 0 for r in rs),
            }
            for cat, rs in sorted(by_cat.items())
        },
    }


def main() -> None:
    for arg in sys.argv[1:]:
        out = analyze(Path(arg))
        print(json.dumps(out, indent=2))


if __name__ == "__main__":
    main()
