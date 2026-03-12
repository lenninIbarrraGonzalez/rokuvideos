#!/usr/bin/env bash
# snap.sh — Toma un screenshot del Roku cuando lo llames
# Uso: ./snap.sh 01   (guarda frame_01.jpg)

ROKU_IP="192.168.2.7"
ROKU_USER="rokudev"
ROKU_PASS="s4t4n4s"
OUT_DIR="/tmp/cinepoku-demo"
mkdir -p "$OUT_DIR"

FRAME="${1:-xx}"
OUT="$OUT_DIR/frame_${FRAME}.jpg"

echo -n "Capturando frame_${FRAME}... "

html=$(curl -s --digest -u "$ROKU_USER:$ROKU_PASS" \
  -X POST "http://$ROKU_IP/plugin_inspect" \
  -F "mysubmit=Screenshot" \
  -F "archive=@/tmp/empty.zip;type=application/zip")

img_url=$(echo "$html" | python3 -c "
import sys, re
html = sys.stdin.read()
m = re.search(r'pkgs/dev\.(jpg|png|bmp)[^\"]*', html)
if m: print('/' + m.group(0))
" 2>/dev/null)

if [ -z "$img_url" ]; then
  echo "ERROR: no se encontró URL de imagen"
  exit 1
fi

sleep 0.5
curl -s --digest -u "$ROKU_USER:$ROKU_PASS" \
  "http://$ROKU_IP${img_url}" -o "$OUT"

SIZE=$(du -sh "$OUT" | cut -f1)
echo "OK → $OUT ($SIZE)"
