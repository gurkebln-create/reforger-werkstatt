Reforger Werkstatt 0.7.1 – Workshop-Suche

- Seitennavigation: erste, vorherige, nächste und letzte Seite sowie direkter Seitensprung.
- Anzeige von aktueller Seite, Gesamtseiten, Trefferzahl und Trefferbereich, sofern der externe Dienst die Werte übermittelt.
- Die Werkstatt kürzt Suchbegriffe nicht mehr auf 100 Zeichen und setzt keine eigene Höchstzahl an Suchergebnissen oder Seiten.
- Ergebnisse werden weiterhin seitenweise vom externen Dienst geladen. Dessen Verfügbarkeit, Datenbestand und Anfragegrenzen bleiben bestehen. Die Werkstatt kann weder vollständige Workshop-Abdeckung noch unbegrenzte Anfragen garantieren.
- Bei fehlenden Metadaten wird keine Gesamtseitenzahl erfunden.

Installation auf der bisherigen Unraid-Installation: Zuerst einen laufenden Spielserver stoppen. Das Update setzt Version 0.7.0 mit unveränderten Programmdateien voraus. ZIP nach /mnt/user/appdata/Downloads kopieren und auf Unraid ausführen:

cd /mnt/user/appdata/Downloads
unzip Version-0.7.1-Reforger.zip
cd Version-0.7.1-Reforger
chmod +x update.sh
./update.sh

Das Skript sichert Programm- und Compose-Dateien. Profil-, Spielstands-, Icon- und Compose-Daten bleiben unverändert. Der Container wird neu erstellt; der Spielserver startet nicht automatisch. Nach erfolgreicher Installation den Browser neu laden. Falls der Image-Build fehlschlägt, werden die Programmdateien zurückgesetzt. Schlägt das Starten des neuen Containers fehl, bitte die Terminalausgabe mitteilen.

Die Suche und Pagination wurden mit simulierten API-Antworten getestet. Ein Live-Test auf Unraid und mit der externen API war in der Entwicklungsumgebung nicht möglich.
