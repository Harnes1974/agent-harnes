#!/bin/bash
# Test: alcanzabilidad de collaboraoffice.com desde DENTRO de un contenedor docker
# (el build falla ahi aunque WSL host lo alcanza)
echo "=== 1. wget collabora keyring desde contenedor ==="
timeout 60 docker run --rm debian:bookworm-slim bash -c '
  apt-get update -qq >/dev/null 2>&1
  apt-get install -y -qq wget >/dev/null 2>&1
  echo "--- intento wget ---"
  wget -q --timeout=20 https://collaboraoffice.com/downloads/gpg/collaboraonline-release-keyring.gpg -O /tmp/k.gpg && echo "WGET OK" || echo "WGET FALLO exit $?"
  ls -la /tmp/k.gpg 2>/dev/null
  echo "--- dns ---"
  getent hosts collaboraoffice.com || echo "DNS FALLO collaboraoffice.com"
  getent hosts www.collaboraoffice.com || echo "DNS FALLO www"
  echo "--- repos CODE-deb ---"
  wget -q --timeout=20 -O /dev/null "https://www.collaboraoffice.com/repos/CollaboraOnline/CODE-deb/Release" && echo "REPO OK" || echo "REPO FALLO"
' 2>&1 | grep -v '^\(Get\|Hit\|Ign\|Reading\|Building\|Preparing\|Selecting\|Unpacking\|Setting\|Processing\|debconf\|use of uninitialized\|Fetched\)' | head -20
echo "DOCKER_NET_TEST_DONE"
