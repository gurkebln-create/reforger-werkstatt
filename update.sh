#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source_dir=$PWD
project=/mnt/user/appdata/reforger-werkstatt/reforger-werkstatt
[[ -f "$project/compose.yaml" && -f "$project/.env" && -f "$project/app.py" && -f "$project/index.html" ]] || { echo "Projektdateien nicht gefunden: $project"; exit 1; }
apphash=$(sha256sum "$project/app.py" | awk '{print $1}')
indexhash=$(sha256sum "$project/index.html" | awk '{print $1}')
if [[ "$apphash" != 76781ee813a49c77c4bb1d9347d0ac737a9a72e71d05b146c1021983e8bf2c2c || "$indexhash" != f3ea5a30a0ea9b405a8e12a30ecd79ed49dbdbd2ae21cd38be588ca1d8975066 ]]; then
 echo 'Das Update setzt die unveränderte Version 0.7.0 voraus. Keine Änderung vorgenommen.'
 exit 1
fi
backup="$project/sicherung-vor-0.7.1-$(date +%Y%m%d-%H%M%S)"
mkdir -m 700 "$backup"
cp -p "$project/app.py" "$project/index.html" "$project/compose.yaml" "$backup/"
cp "$source_dir/app.py" "$source_dir/index.html" "$project/"
cd "$project"
if ! docker compose build; then
 cp -p "$backup/app.py" "$backup/index.html" "$project/"
 echo "Build fehlgeschlagen; bisherige Programmdateien wiederhergestellt. Sicherung: $backup"
 exit 1
fi
if ! docker compose up -d --no-build; then
 echo "Container konnte nicht gestartet werden. Sicherung der vorherigen Dateien: $backup"
 echo 'Bitte Terminalausgabe im Chat mitteilen.'
 exit 1
fi
printf 'Version 0.7.1 installiert. Sicherung: %s\n' "$backup"
