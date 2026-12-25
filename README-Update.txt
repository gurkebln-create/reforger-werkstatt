Reforger Werkstatt 0.7.2 – Unraid-Icon

Diese Unterversion ergänzt die Unraid-Integration des bereits eingeführten Icons mit Zahnrad und Gabelschlüssel. Das Update trägt die feste URL des Projekticons in das Docker-Label net.unraid.docker.icon ein. Wenn die beiden bekannten zwischengespeicherten Icon-Dateien für reforger-werkstatt existieren, werden nur diese aktualisiert und vorher im Sicherungsordner gesichert. Andere Container-Icons werden nicht verändert.

Die Darstellung hängt von Unraid, der verwendeten Version und gegebenenfalls weiteren Caches ab. Nach der Installation die Unraid-Docker-Seite neu laden. Falls das Icon weiterhin unverändert ist, bitte die Terminalausgabe mitteilen. Die Anzeige selbst wurde nicht auf einem echten Unraid-Server getestet.

Installation auf der bisherigen Unraid-Installation: Zuerst einen laufenden Spielserver stoppen. Das Update akzeptiert Version 0.7.0 oder 0.7.1 mit unveränderten Programmdateien. ZIP nach /mnt/user/appdata/Downloads kopieren und auf Unraid ausführen:

cd /mnt/user/appdata/Downloads
unzip Version-0.7.2-Reforger.zip
cd Version-0.7.2-Reforger
chmod +x update.sh
./update.sh

Das Skript sichert Programm- und Compose-Dateien. Profil-, Spielstands- und Zugangsdaten bleiben unverändert. Der Container wird neu erstellt; der Spielserver startet nicht automatisch. Nach erfolgreicher Installation den Browser neu laden. Falls Compose-Prüfung oder Image-Build fehlschlagen, werden die Programmdateien zurückgesetzt. Schlägt das Starten des neuen Containers fehl, bitte die Terminalausgabe mitteilen.

Wenn die Compose-Datei oder das Dockerfile von der erwarteten Struktur abweicht, wird das Update nicht automatisch eingespielt. Das Skript bestätigt das gesetzte Docker-Label mit docker inspect. Ein erfolgreiches Label allein beweist nicht, dass die Unraid-Oberfläche das Bild bereits anzeigt.
