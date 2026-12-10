#!/bin/bash
# Guardar credenciales kaggle de forma segura
mkdir -p /home/cruz_sanchez/.kaggle
# La clave real NO va en el repo. Escribirla manualmente o copiar el json ya
# existente. Este script solo crea la estructura si no existe.
if [ ! -f /home/cruz_sanchez/.kaggle/kaggle.json ]; then
  echo "FALTA kaggle.json - escribirla manualmente en /home/cruz_sanchez/.kaggle/kaggle.json"
  echo '{"username":"TU_USUARIO","key":"TU_KEY"}' > /home/cruz_sanchez/.kaggle/kaggle.json
fi
chmod 600 /home/cruz_sanchez/.kaggle/kaggle.json
python3 -c 'import json; d=json.load(open("/home/cruz_sanchez/.kaggle/kaggle.json")); print("json valido, user:", d["username"])'
ls -la /home/cruz_sanchez/.kaggle/kaggle.json | awk '{print "perms:", $1}'
echo "KAGGLE_SETUP_DONE"
