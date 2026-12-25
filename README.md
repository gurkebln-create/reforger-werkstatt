# Reforger Werkstatt

Ein unabhängiges, deutschsprachiges Webwerkzeug für einen Arma-Reforger-Dedicated-Server auf Unraid. Version **0.7.4** ist eine experimentelle Testversion: Die Oberfläche und Teile der Logik wurden lokal geprüft; ein vollständiger Live-Test mit einem echten Reforger-Server steht noch aus.

## Funktionen

- Weboberfläche und Spielserver in einem Docker-Container
- Mehrere Konfigurationsprofile, Szenario-Auswahl und Export der `config.json`
- Workshop-Suche mit Seitennavigation, aufklappbare Modliste, Fortschrittsanzeige beim Auflösen und Anzeige direkter Mod-Abhängigkeiten, Workshop-Links sowie Aktivieren und Deaktivieren von Mods
- Admins über SteamID64 oder Bohemia Identity ID und getrennte Spiel- und Admin-Passwörter
- Serverprozess-Status, CPU-/RAM-Anzeige sowie Protokoll und Log-Export

Die Mod-Suche verwendet die unabhängige Schnittstelle von [reforgermods.net](https://reforgermods.net/arma-reforger-mods-api/). Erreichbarkeit, Aktualität und Vollständigkeit der Daten hängen von diesem Dienst ab. Der Bereich für Mod-Downloads zeigt verfügbare Logmeldungen; eine garantierte Fortschrittsanzeige ist nicht implementiert.

## Voraussetzungen

Unraid mit Docker und Docker Compose, ein freier TCP-Port 6444 und ausreichend Speicherplatz für Server und Mods. Das Image baut auf `ghcr.io/acemod/arma-reforger:latest` auf und benötigt beim ersten Serverstart Internetzugang. Wenn ein vorhandener Reforger-Server denselben Spielport verwendet, muss er zuvor gestoppt werden.

## Installation auf Unraid

Das Repository auf den Server kopieren oder klonen und dort ausführen:

```bash
cd /mnt/user/appdata
git clone https://github.com/gurkebln-create/reforger-werkstatt.git
cd reforger-werkstatt
chmod +x install.sh
./install.sh
```

Das Installationsskript erzeugt beim ersten Start ein zufälliges Webpasswort und legt es in `.env` ab. Die Oberfläche ist im Heimnetz über `http://UNRAID-IP:6444` erreichbar, Benutzername `admin`. Die Weboberfläche benutzt HTTP: Port 6443/6444 nicht ins Internet weiterleiten; Zugangsdaten und Konfigurationen werden ohne Verschlüsselung übertragen.

Nach Erstellung und Speichern eines Profils dieses auswählen, aktivieren und den Spielserver über die Oberfläche starten. Der Start kann während Installation und Mod-Downloads längere Zeit dauern. Eine Anzeige des laufenden Prozesses bestätigt keine erfolgreiche Spielerverbindung. Änderungen werden nach Stoppen, Aktivieren des gespeicherten Profils und erneutem Start wirksam.

## Daten

Die Compose-Datei legt persistente Daten unter `/mnt/user/appdata/reforger-werkstatt/` ab: `data/configs` für Profile, `data/modstate` für deaktivierte Mods, `config` für die aktive Konfiguration, `profile` für Profildaten und Spielstände sowie `workshop` für Workshop-Daten. Diese Ordner und `.env` gehören nicht in ein öffentliches Repository. Vor Updates separat sichern.

## Einschränkungen

- Die Anzeige für CPU und RAM umfasst nur Prozesse in der vom Manager gestarteten Prozessgruppe. Die CPU-Prozentzahl bezieht sich auf verfügbare logische CPUs.
- Der Logexport enthält die Starter-/Serverausgabe, nicht automatisch alle separaten Dateien im Reforger-Profil.
- A2S- und RCON-Ports können im JSON-Editor angepasst werden; eigene Formularfelder fehlen noch.
- Beim Auflösen der Abhängigkeiten werden Mod-Versionen nicht festgeschrieben; bestehende Versionsvorgaben in der Modliste gehen dabei verloren.
- Daten des Servers und Serverkonfigurationen können sensible Informationen enthalten. Logdateien vor dem öffentlichen Teilen prüfen.

## Projektstatus und Marken

Community-Projekt, nicht mit Bohemia Interactive verbunden. Arma und Arma Reforger sind Marken ihrer jeweiligen Rechteinhaber. Das Projekt verwendet ein eigenes, KI-generiertes Icon.

Im Profilbrowser muss der Löschknopf zwei Sekunden lang gedrückt gehalten werden. Nach dem Auflösen werden direkte Abhängigkeiten und bekannte Abhängige pro Mod angezeigt; ältere Profile müssen dazu einmal erneut aufgelöst und gespeichert werden.

## Universelles Updateverfahren

Das Updatepaket erkennt bekannte unveränderte Stände und aktualisiert sie direkt auf die Zielversion. Zwischenupdates sind nicht nötig. Geänderte Programmdateien und automatische Rücksprünge werden abgelehnt. Die Updatepakete sind getrennt von einer Neuinstallation; bestehende vorherige Release-ZIPs werden dadurch nicht ersetzt. Spielserver vor dem Update stoppen. Künftige Pakete müssen ihre Versionsprüfliste um neue Stände ergänzen.
