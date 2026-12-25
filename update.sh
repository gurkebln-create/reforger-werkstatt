#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source_dir=$PWD
project=/mnt/user/appdata/reforger-werkstatt/reforger-werkstatt
[[ -f "$project/compose.yaml" && -f "$project/.env" && -f "$project/app.py" && -f "$project/index.html" ]] || { echo "Projektdateien nicht gefunden: $project"; exit 1; }
apphash=$(sha256sum "$project/app.py" | awk '{print $1}')
indexhash=$(sha256sum "$project/index.html" | awk '{print $1}')
case "$apphash" in
 245e82cfef8f40206494fd0c5e88e7b318c9c7aba070e43607858d4d6ad67448|bf2d747917f983405cf8f521db7341b72f38eeb370a9f887ca792bd95f0124ce) ;;
 *) echo 'Unbekannte app.py; keine Änderung vorgenommen. Bitte Ausgabe mitteilen.'; exit 1;;
esac
[[ "$indexhash" == 7ab35ce9863af765e3ce8c56abaf3326843fd5ed420d60dcd83ce767e911804d ]] || { echo 'Unbekannte index.html; keine Änderung vorgenommen.'; exit 1; }
backup="$project/sicherung-vor-0.3-$(date +%Y%m%d-%H%M%S)"
mkdir -m 700 "$backup"
cp -p "$project/app.py" "$project/index.html" "$project/compose.yaml" "$backup/"
cp "$source_dir/app.py" "$source_dir/index.html" "$project/"
cd "$project"
if ! docker compose build; then
 cp -p "$backup/app.py" "$backup/index.html" "$project/"
 echo "Build fehlgeschlagen; ursprüngliche Programmdateien wiederhergestellt. Sicherung: $backup"
 exit 1
fi
docker compose up -d --no-build
printf 'Version 0.3.0 installiert. Sicherung: %s\n' "$backup"
