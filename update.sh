#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source_dir=$PWD
project=/mnt/user/appdata/reforger-werkstatt/reforger-werkstatt
[[ -f "$project/compose.yaml" && -f "$project/.env" && -f "$project/app.py" && -f "$project/index.html" ]] || { echo "Projektdateien nicht gefunden: $project"; exit 1; }
apphash=$(sha256sum "$project/app.py" | awk '{print $1}')
indexhash=$(sha256sum "$project/index.html" | awk '{print $1}')
case "$apphash:$indexhash" in
 245e82cfef8f40206494fd0c5e88e7b318c9c7aba070e43607858d4d6ad67448:7ab35ce9863af765e3ce8c56abaf3326843fd5ed420d60dcd83ce767e911804d|bf2d747917f983405cf8f521db7341b72f38eeb370a9f887ca792bd95f0124ce:7ab35ce9863af765e3ce8c56abaf3326843fd5ed420d60dcd83ce767e911804d|e4bf89a155670b9fb3adfd45ba0f5ef1d3730ef47b299dca1c835bbbdad80556:ade2a67bdc0f1712e2b20ee306209ed459f198fc07725bc8a5cd6946095c13fa|15e96e183b41024aee64df935b6d73ec63b03cc8d90bc2d31423ca2c582ab226:e6438d75914c445580ec19e34870e36883882ae1d0628bad730e2699bf5a20b8|e17e6c211bb4a02f292b9667082f0018ec7dd7f7773c190e1d717cc5c575df36:95364048f15a885c393897a044b03c98129e679512029eb47b4da45ecdc6b9b9|eeac4b31c4dd0b6ab3ea71fb287b179b05700c1768a4729e1db224f79c7bc92f:bb731ec0f4ffa3ac53796e692da0b6be4c3b50a1e591bd7b3836e7cbf16c96b7) ;;
 *) echo 'Unbekannte oder veränderte Version; keine Änderung vorgenommen. Bitte Terminalausgabe mitteilen.'; exit 1;;
esac
[[ -f "$project/Dockerfile" ]] || { echo 'Dockerfile fehlt.'; exit 1; }
dockerhash=$(sha256sum "$project/Dockerfile" | awk '{print $1}')
[[ "$dockerhash" == 07dec5386061d89574d94272a0cde7dd02dec0ca4c7249366301826952abdca7 ]] || { echo 'Dockerfile unbekannt; keine Änderung vorgenommen.'; exit 1; }
backup="$project/sicherung-vor-0.7-$(date +%Y%m%d-%H%M%S)"
mkdir -m 700 "$backup"
cp -p "$project/app.py" "$project/index.html" "$project/compose.yaml" "$project/Dockerfile" "$backup/"
if [[ -f "$project/icon.png" ]]; then cp -p "$project/icon.png" "$backup/icon.png"; fi
cp "$source_dir/app.py" "$source_dir/index.html" "$source_dir/Dockerfile" "$source_dir/icon.png" "$project/"
old_url=https://raw.githubusercontent.com/jcoker85/UnraidTemplates/main/Jamxx/images/armareforger.png
new_url=https://raw.githubusercontent.com/gurkebln-create/reforger-werkstatt/main/icon.png
if grep -Fq "$old_url" "$project/compose.yaml"; then
 sed -i "s|$old_url|$new_url|g" "$project/compose.yaml"
else
 echo "Unraid-Icon-Label wurde nicht automatisch angepasst; vorhandene Compose-Einstellung bleibt erhalten."
fi
cd "$project"
if ! docker compose build; then
 cp -p "$backup/app.py" "$backup/index.html" "$backup/Dockerfile" "$backup/compose.yaml" "$project/"
 if [[ -f "$backup/icon.png" ]]; then cp -p "$backup/icon.png" "$project/icon.png"; else rm -f "$project/icon.png"; fi
 echo "Build fehlgeschlagen; ursprüngliche Programmdateien wiederhergestellt. Sicherung: $backup"
 exit 1
fi
docker compose up -d --no-build
printf 'Version 0.7.0 installiert. Sicherung: %s\n' "$backup"
