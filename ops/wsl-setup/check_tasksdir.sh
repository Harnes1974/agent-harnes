#!/bin/bash
# Verificar estructura esperada por --tasks-dir
grep -n -B2 -A12 'tasks-dir\|tasks_dir' /home/cruz_sanchez/ple-main/eval/run.py 2>/dev/null | head -30 | cut -c1-130
echo "---"
ls /root/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b/tasks/emergency-spillway-check/ 2>/dev/null | head -5
echo "TASKSDIR_CHECK_DONE"
