#!/bin/bash
# Relanzar build solar SIN timeout corto — nohup para que sobreviva
CACHE=~/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b/tasks
cd "$CACHE/solar-supplemental-review/environment" || exit 1
nohup docker build -t solar-test-build . > /home/cruz_sanchez/logs/solar_dockerbuild3.log 2>&1 &
echo "build relanzado pid=$!"
sleep 5
ps aux | grep 'docker build' | grep -v grep | wc -l | xargs echo "procesos build vivos:"
echo "REBUILD_LAUNCHED"
