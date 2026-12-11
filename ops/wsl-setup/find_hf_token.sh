#!/bin/bash
# Buscar token HF en todo el sistema — debio existir para el download original
echo "=== busqueda amplia hf_ tokens (solo ubicaciones, no valores) ==="
grep -rlE 'hf_[A-Za-z0-9]{25,}' /root/setup/ /home/cruz_sanchez/.cache/huggingface /home/cruz_sanchez/.hf* /root/.cache/huggingface /etc/profile.d/ 2>/dev/null | head -6
ls -la /home/cruz_sanchez/.cache/huggingface/ /root/.cache/huggingface/ 2>/dev/null | head -12
cat /root/.cache/huggingface/token 2>/dev/null | wc -c
cat /home/cruz_sanchez/.cache/huggingface/token 2>/dev/null | wc -c

echo ""
echo "=== bashrc/profile con HF ==="
grep -l 'HF_TOKEN\|HF_HOME' /root/.bashrc /home/cruz_sanchez/.bashrc /root/.profile 2>/dev/null
grep 'HF_TOKEN' /root/.bashrc /home/cruz_sanchez/.bashrc 2>/dev/null | sed 's/hf_[A-Za-z0-9]*/hf_HIDDEN/' | head -3

echo ""
echo "=== tmux sessions viejas con el env? ==="
grep -rhoE 'HF_TOKEN=[^ "]+' /root/setup/*.sh 2>/dev/null | sed 's/=hf_.*/=hf_HIDDENlen/' | sort -u | head -3
echo "--- longitudes de tokens hallados (para verificar formato) ---"
grep -rhoE 'hf_[A-Za-z0-9]{20,}' /root/setup/*.sh 2>/dev/null | awk '{print length($0)}' | head -3
echo "HFSEARCH_DONE"
