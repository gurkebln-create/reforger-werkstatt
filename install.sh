#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
command -v docker >/dev/null || { echo 'Docker fehlt.'; exit 1; }
docker compose version >/dev/null || { echo 'Docker Compose fehlt.'; exit 1; }
if [[ ! -e .env ]]; then
 umask 077
 password=$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')
 printf 'MANAGER_PASSWORD=%s\n' "$password" > .env
 echo "Benutzername: admin"
 echo "Passwort: $password"
 echo 'Passwort wird zusätzlich in der Datei .env gespeichert.'
fi
docker compose up -d --build
echo 'Aufruf im Heimnetz: http://UNRAID-IP:6444'
