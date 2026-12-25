Reforger Werkstatt – universelles Update auf 0.7.4

Dieses Paket aktualisiert bekannte unveränderte frühere Versionen für Port 6444 direkt auf 0.7.4. Eine Zwischenversion muss nicht installiert werden. Eine bereits installierte neuere Version wird nicht automatisch zurückgesetzt.

Spielserver zuerst stoppen. Dieses ZIP auf Unraid entpacken und im entpackten Ordner ausführen:

chmod +x update.sh
./update.sh

Bei mehreren Installationen oder anderem Pfad: ./update.sh /pfad/zum/programmordner

Die alte Programm- und Compose-Konfiguration wird im Programmordner gesichert. Profile, Spielstände, Workshopdateien und .env werden nicht gelöscht. Ein vorhandenes individuelles Docker-Icon bleibt erhalten. Der Docker-Container wird neu erstellt, aber der Spielserver startet nicht automatisch.

Unbekannte oder veränderte Programmdateien sowie Rücksprünge werden abgelehnt. Bei fehlgeschlagenem Build werden Programmdateien zurückgesetzt. Bei fehlgeschlagenem Containerstart wird zurückgesetzt, der alte Container könnte jedoch gestoppt sein: Terminalausgabe im Chat mitteilen. Änderungen am Quellcode des Updatepakets machen dessen Integritätsprüfung ungültig.

Testversion: Die Update-Logik wurde simuliert getestet, nicht vollständig auf echten Unraid-Installationen.
