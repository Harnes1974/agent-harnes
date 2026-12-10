#!/usr/bin/env bash
# Bootstrap del entorno PLE dentro de WSL2 Ubuntu.
# Se ejecuta UNA VEZ dentro de Ubuntu ( despues de habilitar SVM en BIOS y
# correr: wsl --install -d Ubuntu ).
#
# Uso:
#   1. Copia este archivo a Ubuntu:  cp /mnt/c/Users/"Cruz Sanchez"/bootstrap_wsl.sh ~
#   2. bash ~/bootstrap_wsl.sh
#
# Que hace:
#   - copia ple-main y Agent_Harnes al filesystem Linux (requerido por el kit;
#     /mnt/c rompe symlinks y line endings)
#   - instala uv, python, git, docker CE nativo en Ubuntu (sin Docker Desktop)
#   - configura git del entry con LF y symlinks correctos
#   - deja el kit listo para: uv run python -m kit check ~/Agent_Harnes

set -euo pipefail

echo "==> 1/6 copiando repos al filesystem Linux"
mkdir -p ~
if [ ! -d ~/ple-main ]; then
  cp -r "/mnt/c/Users/Cruz Sanchez/ple-main" ~/ple-main-copy
  # el repo ple-main tiene un nivel anidado ple-main/ple-main
  mv ~/ple-main-copy/ple-main ~/ple-main 2>/dev/null || mv ~/ple-main-copy ~/ple-main
  rm -rf ~/ple-main-copy
fi
if [ ! -d ~/Agent_Harnes ]; then
  cp -r "/mnt/c/Users/Cruz Sanchez/Agent_Harnes" ~/Agent_Harnes
fi

echo "==> 2/6 corrigiendo estado git de ambos repos"
sudo apt-get update -qq
sudo apt-get install -y -qq git curl ca-certificates python3 python3-venv
cd ~/Agent_Harnes
# el clone venia de Git for Windows: forzar configuracion correcta
git config core.symlinks true
git config core.autocrlf false
git config user.name "Cruz Sanchez"
git config user.email "cruz.sanchez@localhost"
# re-normalizar line endings por si Windows copio CRLF
git rm -r --cached . -q 2>/dev/null || true
git add -A 2>/dev/null || true
if ! git diff --cached --quiet 2>/dev/null; then
  git commit -q -m "Normalize line endings for Linux validation" || true
fi
cd ~/ple-main
git config core.symlinks true 2>/dev/null || true
git config core.autocrlf false 2>/dev/null || true

echo "==> 3/6 instalando uv"
if ! command -v uv >/dev/null 2>&1; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
  grep -q '.local/bin' ~/.bashrc || echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
fi

echo "==> 4/6 instalando docker CE nativo en Ubuntu"
if ! command -v docker >/dev/null 2>&1; then
  sudo install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg --yes
  sudo chmod a+r /etc/apt/keyrings/docker.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
  sudo apt-get update -qq
  sudo apt-get install -y -qq docker-ce docker-ce-cli containerd.io docker-buildx-plugin
  sudo usermod -aG docker "$USER"
fi

echo "==> 5/6 arrancando dockerd"
# WSL2 con systemd arranca docker solo; si no, se arranca manual
if ! sudo docker info >/dev/null 2>&1; then
  if grep -q systemd /etc/wsl.conf 2>/dev/null; then
    sudo systemctl enable --now docker 2>/dev/null || true
  fi
  if ! sudo docker info >/dev/null 2>&1; then
    echo "    arrancando dockerd manualmente en segundo plano"
    sudo nohup dockerd >/tmp/dockerd.log 2>&1 &
    sleep 5
  fi
fi
if sudo docker info >/dev/null 2>&1; then
  echo "    docker OK: $(sudo docker version --format '{{.Server.Version}}' 2>/dev/null || echo '?')"
else
  echo "    ERROR: docker no arranco - revisar /tmp/dockerd.log"
  exit 1
fi

echo "==> 6/6 verificacion final del entorno"
export PATH="$HOME/.local/bin:$PATH"
echo "    uv: $(uv --version 2>/dev/null || echo 'falta')"
echo "    python: $(python3 --version)"
echo "    git: $(git --version)"
echo "    memoria visible para WSL: $(free -g | awk '/Mem:/{print $2}') GB"
echo "    cpus visibles: $(nproc)"

cat <<'DONE'

ENTORNO LISTO. Pasos siguientes (cuando tengas HF_TOKEN y acceso al dataset):

  1. Crear ~/ple-main/local.env con (fuera del repo del entry, ya ignorado por git):
       MODEL_PROXY_URL=http://localhost:4000
       MODEL_PROXY_KEY=<clave que elijas para el proxy>
       HF_TOKEN=<tu token de huggingface>

  2. Arrancar el model proxy (terminal separada):
       cd ~/ple-main && bash kit/model_proxy/start.sh

  3. Validar el harness (build + smoke test):
       cd ~/ple-main && uv run python -m kit check ~/Agent_Harnes

  4. Correr una tarea del dev set como prueba:
       cd ~/ple-main && uv run python eval/run.py ~/Agent_Harnes --env-file local.env --tasks engineers-estimate-check

DONE
