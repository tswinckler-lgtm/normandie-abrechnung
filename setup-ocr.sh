#!/bin/sh
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
cd "$tmp"
npm install tesseract.js@5 tesseract.js-core@5 pdfjs-dist@4.10.38
cd - >/dev/null
mkdir -p vendor/core vendor/lang
cp "$tmp/node_modules/tesseract.js/dist/tesseract.min.js" "$tmp/node_modules/tesseract.js/dist/worker.min.js" vendor/
cp "$tmp/node_modules/tesseract.js-core/"*.wasm* vendor/core/
cp "$tmp/node_modules/pdfjs-dist/build/pdf.mjs" "$tmp/node_modules/pdfjs-dist/build/pdf.worker.mjs" vendor/
for lang in deu fra eng; do curl -fL "https://tessdata.projectnaptha.com/4.0.0/$lang.traineddata.gz" -o "vendor/lang/$lang.traineddata.gz"; done
node -e 'const fs=require("fs");fs.writeFileSync("vendor/ocr-files.json",JSON.stringify(fs.readdirSync("vendor",{recursive:true}).filter(x=>fs.statSync("vendor/"+x).isFile()).map(x=>"./vendor/"+x)))'
