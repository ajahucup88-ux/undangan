#!/usr/bin/env bash
# Membangun assets/app.css (Tailwind preflight + font lokal) dan menyalin index.html ke 404.html.
# 404.html wajib sama dengan index.html: GitHub Pages menyajikannya untuk link /nama-tamu.
# Jalankan setiap selesai mengubah index.html atau admin.html:
#   bash build.sh
set -euo pipefail
cd "$(dirname "$0")"
npx tailwindcss@3 -c tailwind.config.js -i src/input.css -o assets/.tw.css --minify
cat src/fonts.css assets/.tw.css > assets/app.css
rm -f assets/.tw.css
cp index.html 404.html
echo "OK: assets/app.css $(wc -c < assets/app.css) bytes, 404.html disalin dari index.html"
