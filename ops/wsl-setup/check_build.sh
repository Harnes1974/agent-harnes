#!/bin/bash
# Verifica que el build de la imagen verifier este progresando (no colgado)
echo "--- procesos buildkit/docker activos ---"
ps aux | grep -E 'buildkit|dockerd' | grep -v grep | awk '{print $3"% cpu", $11}' | head -4

echo "--- espacio consumido por docker (crece si build activo) ---"
docker system df 2>/dev/null | head -5

echo "--- build en curso? buscar procesos de compilacion ---"
ps aux | grep -iE 'gcc|cc1|make|cmake|pip|apt' | grep -v grep | awk '{print $3"%", substr($0, index($0,$11), 90)}' | head -5

echo "--- hijos de containerd-shim (build containers efimeros) ---"
ps aux | grep -E 'containerd-shim|runc' | grep -v grep | wc -l

echo "--- actividad de red disco reciente en cache de docker ---"
find /var/lib/docker -type f -mmin -2 2>/dev/null | head -3 | cut -c1-100
find /var/lib/docker -type f -mmin -2 2>/dev/null | wc -l
