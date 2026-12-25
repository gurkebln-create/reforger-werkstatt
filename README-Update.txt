Reforger Werkstatt 0.7.3 – Fortschritt beim Auflösen von Abhängigkeiten

Die Benutzeroberfläche zeigt während der Abhängigkeitsprüfung die aktuelle Mod-ID, den Namen (sobald bekannt), die Anzahl abgeschlossener Prüfungen, die bisher entdeckten Mods und die verstrichene Zeit. Die Gesamtzahl ist zunächst nicht endgültig: Weitere Abhängigkeiten können während der Prüfung hinzukommen. Es wird keine geschätzte Prozentzahl angezeigt. Der externe Workshop-Dienst und dessen Anfragegrenzen gelten weiterhin; dieses Update entfernt die Wartezeit zwischen externen Abfragen nicht.

Die Prüfung läuft in einem Hintergrund-Job, um regelmäßig den Status abrufen zu können. Pro Container kann jeweils eine solche Prüfung laufen. Wenn die Modauswahl oder das Profil zwischenzeitlich geändert wird, übernimmt die Oberfläche das Ergebnis nicht. Bereits gespeicherte Daten werden nicht automatisch verändert. Ein Container-Neustart bricht die laufende Prüfung ab. Nach einem Neuladen der Browserseite läuft eine begonnene Prüfung im Hintergrund bis zum Ende weiter; der Fortschritt wird in dieser Version nicht wiederhergestellt. Bitte warten, bevor die Prüfung erneut gestartet wird.

Installation auf der bisherigen Unraid-Installation: Zuerst einen laufenden Spielserver stoppen. Das Update setzt Version 0.7.2 mit unveränderten Programmdateien voraus. ZIP nach /mnt/user/appdata/Downloads kopieren und auf Unraid ausführen:

cd /mnt/user/appdata/Downloads
unzip Version-0.7.3-Reforger.zip
cd Version-0.7.3-Reforger
chmod +x update.sh
./update.sh

Das Skript sichert Programm- und Compose-Dateien. Profil-, Spielstands-, Icon- und Compose-Daten bleiben unverändert. Der Container wird neu erstellt; der Spielserver startet nicht automatisch. Nach erfolgreicher Installation den Browser neu laden. Falls der Image-Build fehlschlägt, werden die Programmdateien zurückgesetzt. Schlägt das Starten des neuen Containers fehl, bitte die Terminalausgabe mitteilen.

Die Job-API und Oberfläche wurden lokal mit simulierten Workshop-Antworten getestet. Ein Live-Test auf Unraid und mit der externen API war in der Entwicklungsumgebung nicht möglich.
