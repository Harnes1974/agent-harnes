#!/bin/bash
# Error exacto del paso Collabora en el build manual
L=/home/cruz_sanchez/logs/manual_build.log
echo "=== todo lo posterior a 'Installing Collabora' ==="
awk '/Installing Collabora/{f=1} f' "$L" 2>/dev/null | head -30 | cut -c1-150
echo ""
echo "=== el paso collabora en install.sh ==="
IS=/home/cruz_sanchez/runs/devset-gemma-1/tasks/solar-witness-test-package/environment/tools/mcp_servers/nextcloud_browser/scripts/install.sh
awk '/Collabora|collabora|CODE/{f=1} f' "$IS" 2>/dev/null | head -35 | cut -c1-150
