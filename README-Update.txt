Reforger Werkstatt 0.7.4 – gewählte Mods aufklappbar

Der Bereich „Gewählte Mods“ lässt sich nun auf- und zuklappen. In der Überschrift steht, wie viele Mods aktiv und deaktiviert sind. Die Mod-Auswahl, Links und Schaltflächen befinden sich im aufklappbaren Bereich. Die Abhängigkeitsprüfung bleibt darunter auch bei zugeklappter Liste sichtbar.

Installation auf der bisherigen Unraid-Installation: Zuerst einen laufenden Spielserver stoppen. Das Update setzt Version 0.7.3 mit unveränderten Programmdateien voraus. ZIP nach /mnt/user/appdata/Downloads kopieren und auf Unraid ausführen:

cd /mnt/user/appdata/Downloads
unzip Version-0.7.4-Reforger.zip
cd Version-0.7.4-Reforger
chmod +x update.sh
./update.sh

Das Skript sichert Programm- und Compose-Dateien. Profil-, Spielstands-, Icon- und Compose-Daten bleiben unverändert. Der Container wird neu erstellt; der Spielserver startet nicht automatisch. Nach erfolgreicher Installation den Browser neu laden. Falls der Image-Build fehlschlägt, werden die Programmdateien zurückgesetzt. Schlägt das Starten des neuen Containers fehl, bitte die Terminalausgabe mitteilen.

Die Modanzahlen und der Prüfungsablauf wurden lokal mit simulierten Daten getestet. Ein Live-Test auf Unraid und ein grafischer Browserlayout-Test waren in der Entwicklungsumgebung nicht möglich.
