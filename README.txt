Reforger Werkstatt 0.4.0 – Update

Neuerungen: automatische Aktualisierung der Protokollanzeige (letzte 30 kB), Protokoll als Datei herunterladen (letzte 50 MiB), echte Standardwerte bei „Neues Profil“ einschließlich leerer Modliste, CPU-Anteil der verfügbaren logischen CPUs und erkannte physische Kerne, Browser-Tab-Icon und ein Bereich mit Download-/Workshop-Meldungen aus der aktuellen Starter-/Serverausgabe.

Die Modanzeige filtert Serverausgaben mit download, workshop oder addon. Das ist keine echte Fortschrittsanzeige und zeigt nur Meldungen an, die der Server in der Standardausgabe ausgibt. Es kann vorkommen, dass der Server Downloads nicht meldet oder Meldungen nur in Dateien im Server-Profil schreibt. Eine Prozentanzeige ist deshalb nicht enthalten.

Protokollexport: bis zu 50 MiB vom Ende der Datei /data/logs/server.log, darin stehen Ausgaben des verwalteten Starterprozesses über mehrere Serverstarts. Der Export enthält nicht automatisch alle separaten Arma-Logdateien im Profilordner. Die Protokolle können vertrauliche Informationen enthalten.

CPU-Anzeige: 100 % entsprechen der Summe aller für den Container verfügbaren logischen CPUs, einschließlich Hyperthreading. Für die Zählung werden CPU-Affinität und, soweit vom System verfügbar, CPU-Topologiedaten verwendet. CPU-Prozent und RAM betreffen nur die Serverprozessgruppe. Die erste CPU-Messung liefert noch keinen Wert. Die Anzeige hängt davon ab, ob das Server-Image Prozesse in derselben Prozessgruppe startet.

Das Browser-Icon ist das gleiche Arma-Reforger-Icon wie im Unraid-Container und wird vom Browser über GitHub geladen. Falls es nicht angezeigt wird, die Seite ohne Cache neu laden oder Browser-Internetverbindung prüfen.

Die Schaltfläche „Neues Profil“ setzt das Formular und den JSON-Editor auf Standardwerte zurück. Nicht gespeicherte Eingaben gehen verloren; gespeicherte Profile und Mods werden nicht gelöscht.

Installation: Läuft ein Spielserver, zuerst über die Oberfläche stoppen. ZIP nach /mnt/user/appdata/Downloads kopieren und auf Unraid ausführen:

cd /mnt/user/appdata/Downloads
unzip Version-0.4-Reforger.zip
cd Version-0.4-Reforger
chmod +x update.sh
./update.sh

Das Skript akzeptiert die ursprüngliche Version für Port 6444, das Workshop-Update und Version 0.3.0. Es sichert Programmdateien und Compose-Datei. Ein bereits eingerichtetes Icon-Label, gespeicherte Profile, Passwort und Spielstände bleiben erhalten. Unbekannte oder veränderte Dateien führen zum Abbruch. Nach erfolgreicher Installation Browser neu laden. Der Spielserver startet nach der Container-Neuerstellung nicht automatisch.

Die Funktionen wurden lokal und mit simulierten Ausgaben getestet. Ein Live-Test auf Unraid mit tatsächlichen Reforger-Moddownloads war nicht möglich.
