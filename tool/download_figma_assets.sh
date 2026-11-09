#!/bin/bash
# Mengunduh semua gambar hasil export Figma ke assets/images/, lalu mengganti
# Image.network(...) / NetworkImage(...) menjadi Image.asset(...) / AssetImage(...).
# Alasan: link gambar dari exporter hanya berlaku 30 hari.
#
# Jalankan dari mana saja:  bash tool/download_figma_assets.sh
set -euo pipefail
cd "$(dirname "$0")/.."

PATTERN='https://storage\.googleapis\.com/tagjs-prod\.appspot\.com/[^"]+'
urls=$(grep -rhoE "$PATTERN" lib | sort -u || true)
if [ -z "$urls" ]; then
  echo "Tidak ada link gambar Figma di lib/. Sudah pernah dijalankan?"
  exit 0
fi

mkdir -p assets/images
total=$(echo "$urls" | wc -l | tr -d ' ')
echo "Mengunduh $total gambar ke assets/images/ ..."
fail=0
for url in $urls; do
  name=$(basename "$url" | sed 's/_expires_30_days//')
  [ -s "assets/images/$name" ] && continue
  if ! curl -fsSL --retry 2 "$url" -o "assets/images/$name"; then
    echo "  GAGAL: $url"
    rm -f "assets/images/$name"
    fail=$((fail + 1))
  fi
done

if [ "$fail" -gt 0 ]; then
  echo "$fail gambar gagal diunduh. Kode TIDAK diubah. Coba jalankan lagi."
  exit 1
fi

find lib -name '*.dart' -print0 | xargs -0 perl -0pi -e '
  s#Image\.network\(\s*"https://storage\.googleapis\.com/tagjs-prod\.appspot\.com/[^"]*/([^"/]+?)_expires_30_days(\.\w+)"#Image.asset("assets/images/$1$2"#g;
  s#NetworkImage\(\s*"https://storage\.googleapis\.com/tagjs-prod\.appspot\.com/[^"]*/([^"/]+?)_expires_30_days(\.\w+)"#AssetImage("assets/images/$1$2"#g;
'

if ! grep -q "assets/images/" pubspec.yaml; then
  perl -0pi -e 's/(\n  uses-material-design: true)[ \t]*\n?/$1\n  assets:\n    - assets\/images\/\n/' pubspec.yaml
fi

left=$( (grep -rcE "$PATTERN" lib || true) | awk -F: '{s+=$2} END {print s}')
echo "Selesai. Sisa link online di kode: $left (harusnya 0)."
echo "Lanjutkan dengan: flutter pub get && flutter run"
