#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source_dir=$PWD
root=/mnt/user/appdata/reforger-werkstatt
project=${1:-}
if [[ -z "$project" ]]; then
 candidates=()
 for candidate in "$root/reforger-werkstatt" "$root"; do
  [[ -f "$candidate/compose.yaml" && -f "$candidate/.env" && -f "$candidate/app.py" && -f "$candidate/index.html" && -f "$candidate/Dockerfile" ]] && candidates+=("$candidate")
 done
 if (( ${#candidates[@]} != 1 )); then echo 'Programmordner nicht eindeutig gefunden. Bitte den Projektordner als Argument angeben; keine Änderungen vorgenommen.'; exit 1; fi
 project=${candidates[0]}
fi
[[ -d "$project" ]] || { echo 'Programmordner nicht gefunden.'; exit 1; }
project=$(cd "$project" && pwd -P)
for file in compose.yaml .env app.py index.html Dockerfile; do [[ -f "$project/$file" ]] || { echo "Datei fehlt: $file. Keine Änderungen vorgenommen."; exit 1; }; done
for file in app.py index.html Dockerfile versions.tsv target-version.txt compose-icon.awk; do [[ -f "$source_dir/$file" ]] || { echo "Update-Datei fehlt: $file"; exit 1; }; done
command -v docker >/dev/null || { echo 'Docker fehlt.'; exit 1; }
docker compose version >/dev/null || { echo 'Docker Compose fehlt.'; exit 1; }
target=$(cat "$source_dir/target-version.txt")
apphash=$(sha256sum "$project/app.py" | awk '{print $1}')
indexhash=$(sha256sum "$project/index.html" | awk '{print $1}')
targetapp=$(sha256sum "$source_dir/app.py" | awk '{print $1}')
targetindex=$(sha256sum "$source_dir/index.html" | awk '{print $1}')
current=''; target_known=''
while IFS='|' read -r version ah ih; do
 [[ "$apphash:$indexhash" == "$ah:$ih" ]] && current=$version
 [[ "$target:$targetapp:$targetindex" == "$version:$ah:$ih" ]] && target_known=yes
done < "$source_dir/versions.tsv"
[[ -n "$current" ]] || { echo 'Installierte Programmdateien wurden geändert oder sind unbekannt. Keine Änderungen vorgenommen.'; exit 1; }
[[ "$target_known" == yes ]] || { echo 'Updatepaket ist unvollständig oder beschädigt. Keine Änderungen vorgenommen.'; exit 1; }
version_rank() { local a b c; IFS=. read -r a b c <<< "$1"; printf '%d' $((10#$a * 1000000 + 10#$b * 1000 + 10#$c)); }
if (( $(version_rank "$current") > $(version_rank "$target") )); then echo "Installiert: $current; Ziel: $target. Rücksprünge werden nicht automatisch durchgeführt."; exit 1; fi
if [[ "$current" == "$target" ]]; then echo "Version $target ist bereits installiert. Keine Änderungen vorgenommen."; exit 0; fi
old_docker=07dec5386061d89574d94272a0cde7dd02dec0ca4c7249366301826952abdca7
new_docker=9fb1e382b68a19996e62955201164de5e4cf2f0e2f7cfb6b2f0a36e81e4a8952
dockerhash=$(sha256sum "$project/Dockerfile" | awk '{print $1}')
[[ "$dockerhash" == "$old_docker" || "$dockerhash" == "$new_docker" ]] || { echo 'Dockerfile wurde geändert oder ist unbekannt. Keine Änderungen vorgenommen.'; exit 1; }
expected_docker=$old_docker
if (( $(version_rank "$target") >= $(version_rank 0.7.0) )); then expected_docker=$new_docker; [[ -f "$source_dir/icon.png" ]] || { echo 'Icon im Updatepaket fehlt.'; exit 1; }; [[ $(sha256sum "$source_dir/icon.png" | awk '{print $1}') == 27553b98b97529b2078a0befb718caf9b159dbb00deeb91feae5a9d348ff7d21 ]] || { echo 'Icon im Updatepaket ist beschädigt.'; exit 1; }; fi
[[ $(sha256sum "$source_dir/Dockerfile" | awk '{print $1}') == "$expected_docker" ]] || { echo 'Dockerfile im Updatepaket passt nicht zur Zielversion.'; exit 1; }
tmp=''
update_in_progress=no
cleanup() {
 local status=$?
 trap - EXIT
 if [[ "$update_in_progress" == yes && $status -ne 0 ]]; then
  restore_files || echo 'Automatische Wiederherstellung fehlgeschlagen; Sicherung prüfen.' >&2
  echo "Update abgebrochen; vorherige Dateien wurden nach Möglichkeit wiederhergestellt. Sicherung: $backup" >&2
 fi
 [[ -z "$tmp" ]] || rm -f "$tmp"
 exit "$status"
}
trap cleanup EXIT
icon_url=https://raw.githubusercontent.com/gurkebln-create/reforger-werkstatt/251d97328c5995f15f52a21fa14d1b794991384b/icon.png
update_icon=no
if (( $(version_rank "$target") >= $(version_rank 0.7.0) )); then
 icon_line=$(grep -E '^[[:space:]]*net[.]unraid[.]docker[.]icon:' "$project/compose.yaml" || true)
 if [[ -z "$icon_line" || "$icon_line" == *'jcoker85/UnraidTemplates/main/Jamxx/images/armareforger.png'* || "$icon_line" == *'gurkebln-create/reforger-werkstatt/'*'/icon.png'* ]]; then
  tmp=$(mktemp "$project/.compose-update.XXXXXXXX")
  awk -v icon="$icon_url" -f "$source_dir/compose-icon.awk" "$project/compose.yaml" "$project/compose.yaml" > "$tmp"
  update_icon=yes
 else
  echo 'Individuelles Unraid-Icon-Label wird beibehalten.'
 fi
fi
umask 077
backup=$(mktemp -d "$project/sicherung-vor-$target.XXXXXXXX")
cp -p "$project/app.py" "$project/index.html" "$project/Dockerfile" "$project/compose.yaml" "$backup/"
[[ ! -f "$project/icon.png" ]] || cp -p "$project/icon.png" "$backup/icon.png"
restore_files() {
 cp -p "$backup/app.py" "$backup/index.html" "$backup/Dockerfile" "$backup/compose.yaml" "$project/"
 if [[ -f "$backup/icon.png" ]]; then cp -p "$backup/icon.png" "$project/icon.png"; else rm -f "$project/icon.png"; fi
}
update_in_progress=yes
cp "$source_dir/app.py" "$source_dir/index.html" "$source_dir/Dockerfile" "$project/"
if (( $(version_rank "$target") >= $(version_rank 0.7.0) )); then cp "$source_dir/icon.png" "$project/icon.png"; fi
[[ "$update_icon" != yes ]] || cat "$tmp" > "$project/compose.yaml"
cd "$project"
if ! docker compose config -q || ! docker compose build; then
 restore_files
 update_in_progress=no
 echo "Prüfung oder Build fehlgeschlagen; bisherige Dateien wiederhergestellt. Sicherung: $backup"
 exit 1
fi
if ! docker compose up -d --no-build; then
 restore_files
 update_in_progress=no
 echo "Container-Start fehlgeschlagen. Programmdateien wurden zurückgesetzt; der bisherige Container könnte gestoppt sein. Sicherung: $backup"
 echo 'Bitte Terminalausgabe im Chat mitteilen.'
 exit 1
fi
update_in_progress=no
if [[ "$update_icon" == yes ]]; then
 actual=$(docker inspect -f '{{ index .Config.Labels "net.unraid.docker.icon" }}' reforger-werkstatt) || actual=''
 if [[ "$actual" != "$icon_url" ]]; then echo 'Achtung: Das gesetzte Icon-Label konnte nicht bestätigt werden.'
 else
  count=0
  for folder in /var/lib/docker/unraid/images /var/local/emhttp/plugins/dynamix.docker.manager/images; do
   cache="$folder/reforger-werkstatt-icon.png"
   if [[ -f "$cache" && ! -L "$cache" ]]; then
    count=$((count+1));cp -p "$cache" "$backup/icon-cache-$count.png"
    cp "$project/icon.png" "$cache" || echo "Icon-Cache konnte nicht aktualisiert werden: $cache"
   fi
  done
 fi
fi
printf 'Update von %s auf %s abgeschlossen. Sicherung: %s\n' "$current" "$target" "$backup"
echo 'Spielserver startet nach der Container-Neuerstellung nicht automatisch.'
