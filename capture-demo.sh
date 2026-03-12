#!/usr/bin/env bash
# CineRoku Demo Capture Script
# Captura 18 frames del Roku y genera GIF + MP4

set -e

ROKU_IP="192.168.2.7"
ROKU_USER="rokudev"
ROKU_PASS="s4t4n4s"
FRAMES_DIR="/tmp/cinepoku-demo"
OUTPUT_DIR="/home/satanas/Documentos/rokuvideos"

mkdir -p "$FRAMES_DIR"

# Crear zip vacío (Roku plugin_inspect requiere Content-Length, no acepta /dev/null)
python3 -c "
import zipfile, io
buf = io.BytesIO()
with zipfile.ZipFile(buf, 'w') as z: pass
open('/tmp/empty.zip', 'wb').write(buf.getvalue())
" 2>/dev/null || touch /tmp/empty.zip

echo "=== CineRoku Demo Capture ==="
echo ""

# --- Helper: tomar screenshot ---
screenshot() {
  local frame="$1"
  local out="$FRAMES_DIR/frame_${frame}.jpg"

  # Solicitar screenshot al Roku (Digest auth, necesita Content-Length → zip real)
  local html
  html=$(curl -s --digest -u "$ROKU_USER:$ROKU_PASS" \
    -X POST "http://$ROKU_IP/plugin_inspect" \
    -F "mysubmit=Screenshot" \
    -F "archive=@/tmp/empty.zip;type=application/zip")

  # Extraer URL de imagen del HTML (pkgs/dev.jpg?time=... o /tmp/plugin/...)
  local img_url
  img_url=$(echo "$html" | python3 -c "
import sys, re
html = sys.stdin.read()
m = re.search(r'pkgs/dev\.(jpg|png|bmp)[^\"]*', html)
if m: print('/' + m.group(0))
else:
    m2 = re.search(r'/tmp/plugin/[^\"]+', html)
    print(m2.group(0) if m2 else '')
")

  if [ -z "$img_url" ]; then
    echo "  [!] No se pudo obtener imagen para frame $frame"
    return 1
  fi

  # Descargar imagen (Digest auth)
  curl -s --digest -u "$ROKU_USER:$ROKU_PASS" \
    "http://$ROKU_IP${img_url}" \
    -o "$out"

  echo "  [✓] frame_${frame}.jpg"
}

# --- Helper: enviar tecla ---
key() {
  local k="$1"
  curl -s -X POST "http://$ROKU_IP:8060/keypress/$k" > /dev/null
}

# --- Helper: esperar ---
wait_ms() {
  local ms="$1"
  sleep "$(echo "scale=3; $ms/1000" | bc)"
}

# --- Secuencia de captura ---
echo "--- Fase 1: Iniciando app ---"
# Lanzar app sideloaded (dev channel, id=dev)
curl -s -X POST "http://$ROKU_IP:8060/launch/dev" > /dev/null
wait_ms 4000

echo "--- Fase 2: Capturando frames ---"

# Frame 1: Grid inicial con películas cargadas
screenshot "001"

# Navegar en el grid
key Right; wait_ms 400
screenshot "002"

key Right; wait_ms 400
screenshot "003"

key Down; wait_ms 400
screenshot "004"

key Right; wait_ms 400
screenshot "005"

# Abrir panel de detalle
key Select; wait_ms 700
screenshot "006"

wait_ms 600
screenshot "007"

# Cerrar panel, volver al grid
key Back; wait_ms 400
screenshot "008"

# Subir a CategoryBar
key Up; wait_ms 400
screenshot "009"

# Cambiar a segunda categoría (Top Rated)
key Right; wait_ms 500
screenshot "010"

wait_ms 2500
screenshot "011"

# Cambiar a tercera categoría (Estrenos)
key Right; wait_ms 500
screenshot "012"

wait_ms 2000
screenshot "013"

# Bajar al grid
key Down; wait_ms 400
screenshot "014"

# Abrir detalle desde Estrenos
key Select; wait_ms 1500
screenshot "015"

# Volver al grid
key Back; wait_ms 400

# Abrir búsqueda
key Search; wait_ms 700
screenshot "016"

# Volver al grid
key Back; wait_ms 400
screenshot "017"

# Navegar un poco más
key Right; wait_ms 400
screenshot "018"

echo ""
echo "--- Verificando frames ---"
local_count=$(ls "$FRAMES_DIR"/frame_*.jpg 2>/dev/null | wc -l)
echo "  Frames capturados: $local_count / 18"

if [ "$local_count" -lt 10 ]; then
  echo "  [!] Muy pocos frames. Verifica que la app esté corriendo en el Roku."
  exit 1
fi

echo ""
echo "--- Fase 3: Generando GIF (960x540) ---"

# Paso 3a: paleta
ffmpeg -y \
  -framerate 1 \
  -pattern_type glob \
  -i "$FRAMES_DIR/frame_*.jpg" \
  -vf "scale=960:540:flags=lanczos,palettegen=max_colors=256:stats_mode=diff" \
  -update 1 \
  "$FRAMES_DIR/palette.png" 2>/dev/null
echo "  [✓] Paleta generada"

# Paso 3b: GIF
ffmpeg -y \
  -framerate 1 \
  -pattern_type glob \
  -i "$FRAMES_DIR/frame_*.jpg" \
  -i "$FRAMES_DIR/palette.png" \
  -filter_complex "scale=960:540:flags=lanczos[s];[s][1:v]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle" \
  -loop 0 \
  "$FRAMES_DIR/cinepoku-raw.gif" 2>/dev/null
echo "  [✓] GIF crudo generado"

# Paso 3c: optimizar
gifsicle --optimize=3 --delay=60 --loop --colors=256 \
  "$FRAMES_DIR/cinepoku-raw.gif" \
  -o "$OUTPUT_DIR/cinepoku-demo.gif"
echo "  [✓] GIF optimizado"

gif_size=$(du -sh "$OUTPUT_DIR/cinepoku-demo.gif" | cut -f1)
echo "  Tamaño GIF: $gif_size"

# Si supera 10MB, hacer versión reducida
gif_bytes=$(stat -c%s "$OUTPUT_DIR/cinepoku-demo.gif")
if [ "$gif_bytes" -gt 10485760 ]; then
  echo "  [!] GIF > 10MB, generando versión 640x360..."
  gifsicle --resize-width 640 --optimize=3 "$OUTPUT_DIR/cinepoku-demo.gif" \
    -o "$OUTPUT_DIR/cinepoku-demo-small.gif"
  echo "  [✓] Versión reducida: $(du -sh "$OUTPUT_DIR/cinepoku-demo-small.gif" | cut -f1)"
fi

echo ""
echo "--- Fase 4: Generando MP4 (1920x1080 para LinkedIn) ---"

ffmpeg -y \
  -framerate 2 \
  -pattern_type glob \
  -i "$FRAMES_DIR/frame_*.jpg" \
  -vf "scale=1920:1080:flags=lanczos" \
  -c:v libx264 -crf 18 -preset slow \
  -pix_fmt yuv420p -movflags +faststart \
  "$OUTPUT_DIR/cinepoku-demo.mp4" 2>/dev/null

mp4_size=$(du -sh "$OUTPUT_DIR/cinepoku-demo.mp4" | cut -f1)
echo "  [✓] MP4 generado — $mp4_size"

echo ""
echo "=== ¡Listo! ==="
echo ""
echo "Archivos generados en $OUTPUT_DIR:"
ls -lh "$OUTPUT_DIR"/cinepoku-demo*
echo ""
echo "  cinepoku-demo.gif  → para GitHub README"
echo "  cinepoku-demo.mp4  → para LinkedIn"
