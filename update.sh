#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source_dir=$PWD
project=/mnt/user/appdata/reforger-werkstatt/reforger-werkstatt
[[ -f "$project/compose.yaml" && -f "$project/.env" && -f "$project/app.py" && -f "$project/index.html" ]] || { echo "Projektdateien nicht gefunden: $project"; exit 1; }
apphash=$(sha256sum "$project/app.py" | awk '{print $1}')
indexhash=$(sha256sum "$project/index.html" | awk '{print $1}')
case "$apphash:$indexhash" in
 245e82cfef8f40206494fd0c5e88e7b318c9c7aba070e43607858d4d6ad67448:7ab35ce9863af765e3ce8c56abaf3326843fd5ed420d60dcd83ce767e911804d|bf2d747917f983405cf8f521db7341b72f38eeb370a9f887ca792bd95f0124ce:7ab35ce9863af765e3ce8c56abaf3326843fd5ed420d60dcd83ce767e911804d|e4bf89a155670b9fb3adfd45ba0f5ef1d3730ef47b299dca1c835bbbdad80556:ade2a67bdc0f1712e2b20ee306209ed459f198fc07725bc8a5cd6946095c13fa|15e96e183b41024aee64df935b6d73ec63b03cc8d90bc2d31423ca2c582ab226:e6438d75914c445580ec19e34870e36883882ae1d0628bad730e2699bf5a20b8) ;;
 *) echo 'Unbekannte oder veränderte Version; keine Änderung vorgenommen. Bitte Terminalausgabe mitteilen.'; exit 1;;
esac
backup="$project/sicherung-vor-0.5-$(date +%Y%m%d-%H%M%S)"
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
printf 'Version 0.5.0 installiert. Sicherung: %s\n' "$backup"
