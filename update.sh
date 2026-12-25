#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source_dir=$PWD
project=/mnt/user/appdata/reforger-werkstatt/reforger-werkstatt
icon_url=https://raw.githubusercontent.com/gurkebln-create/reforger-werkstatt/251d97328c5995f15f52a21fa14d1b794991384b/icon.png
[[ -f "$project/compose.yaml" && -f "$project/.env" && -f "$project/app.py" && -f "$project/index.html" && -f "$project/Dockerfile" ]] || { echo "Projektdateien nicht gefunden: $project"; exit 1; }
apphash=$(sha256sum "$project/app.py" | awk '{print $1}')
indexhash=$(sha256sum "$project/index.html" | awk '{print $1}')
case "$apphash:$indexhash" in
 76781ee813a49c77c4bb1d9347d0ac737a9a72e71d05b146c1021983e8bf2c2c:f3ea5a30a0ea9b405a8e12a30ecd79ed49dbdbd2ae21cd38be588ca1d8975066|6fd59cb9bb321ebe659cc1b15ba673cad6c0ffebc67b55f211b77ddb019b5284:7c608db847ca5206cdd45d92bb0142413299c8f7cac8a43a2055f545c3dff44c) ;;
 *) echo 'Unbekannte oder veränderte Version; erwartet wird 0.7.0 oder 0.7.1. Keine Änderung vorgenommen.'; exit 1;;
esac
[[ $(sha256sum "$project/Dockerfile" | awk '{print $1}') == 9fb1e382b68a19996e62955201164de5e4cf2f0e2f7cfb6b2f0a36e81e4a8952 ]] || { echo 'Dockerfile unbekannt; keine Änderung vorgenommen.'; exit 1; }
tmp=$(mktemp "$project/.compose-icon.XXXXXXXX")
trap 'rm -f "$tmp"' EXIT
awk -v icon="$icon_url" -f "$source_dir/compose-icon.awk" "$project/compose.yaml" "$project/compose.yaml" > "$tmp"
backup="$project/sicherung-vor-0.7.2-$(date +%Y%m%d-%H%M%S)"
mkdir -m 700 "$backup"
cp -p "$project/app.py" "$project/index.html" "$project/compose.yaml" "$backup/"
if [[ -f "$project/icon.png" ]]; then cp -p "$project/icon.png" "$backup/icon.png"; fi
cp "$source_dir/app.py" "$source_dir/index.html" "$source_dir/icon.png" "$project/"
cat "$tmp" > "$project/compose.yaml"
cd "$project"
if ! docker compose config -q || ! docker compose build; then
 cp -p "$backup/app.py" "$backup/index.html" "$backup/compose.yaml" "$project/"
 if [[ -f "$backup/icon.png" ]]; then cp -p "$backup/icon.png" "$project/icon.png"; else rm -f "$project/icon.png"; fi
 echo "Prüfung oder Build fehlgeschlagen; bisherige Dateien wiederhergestellt. Sicherung: $backup"
 exit 1
fi
if ! docker compose up -d --no-build; then
 echo "Container konnte nicht gestartet werden. Sicherung der vorherigen Dateien: $backup"
 exit 1
fi
actual=$(docker inspect -f '{{ index .Config.Labels "net.unraid.docker.icon" }}' reforger-werkstatt)
if [[ "$actual" != "$icon_url" ]]; then
 echo 'Container läuft, aber das Icon-Label stimmt nicht. Bitte Ausgabe und Compose-Datei prüfen.'; exit 1
fi
count=0
for folder in /var/lib/docker/unraid/images /var/local/emhttp/plugins/dynamix.docker.manager/images; do
 cache="$folder/reforger-werkstatt-icon.png"
 if [[ -f "$cache" && ! -L "$cache" ]]; then
  count=$((count+1));cp -p "$cache" "$backup/icon-cache-$count.png"
  if ! cp "$project/icon.png" "$cache"; then echo "Cache-Kopie konnte nicht aktualisiert werden: $cache"; fi
 fi
done
printf 'Version 0.7.2 installiert. Geprüftes Icon-Label: %s\n' "$actual"
printf 'Bestehende Icon-Cache-Dateien bearbeitet: %s. Sicherung: %s\n' "$count" "$backup"
echo 'Docker-Seite in Unraid neu laden. Falls das Icon unverändert ist, bitte die Terminalausgabe mitteilen.'
