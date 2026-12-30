#!/usr/bin/env bash
# يجلب صفحات المصحف الـ604 (ملفات webp) من مستودع حلقتي إلى assets/quran/
# يعمل في CI ومحليًا، ولا يعيد تنزيل ما هو موجود.
set -u
BASE="https://raw.githubusercontent.com/sumousoft-bot/halaqati-quran-pages/main/pages"
DEST="$(cd "$(dirname "$0")/.." && pwd)/assets/quran"
mkdir -p "$DEST"
have=$(ls "$DEST"/*.webp 2>/dev/null | wc -l)
if [ "$have" -ge 604 ]; then
  echo "الصفحات موجودة ($have)."
  exit 0
fi
echo "تنزيل الصفحات الناقصة (الموجود: $have)..."
seq -f '%03g' 1 604 | xargs -P 10 -I{} sh -c "test -s '$DEST/{}.webp' || curl -s -f -o '$DEST/{}.webp' '$BASE/{}.webp'"
missing=0
for n in $(seq -f '%03g' 1 604); do
  [ -s "$DEST/$n.webp" ] || missing=$((missing + 1))
done
echo "ناقص: $missing"
[ "$missing" -eq 0 ]
