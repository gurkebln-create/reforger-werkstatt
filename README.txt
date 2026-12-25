Reforger Werkstatt 0.5.0

Das Serverprotokoll befindet sich aufklappbar am Ende der Seite. Das Tool speichert SteamID64 (17 Ziffern) oder Bohemia Identity IDs als Strings in game.admins. Frühere Angaben bleiben erhalten. Die SteamID64 ist nicht der sichtbare Steam-Name und kann sich von einer Identity ID unterscheiden. Für Konsolen-Spieler kann weiterhin die Identity ID eingetragen werden.

Unter „Gewählte Mods“ werden aktive und deaktivierte Mods mit Schaltflächen angezeigt. Eine deaktivierte Mod bleibt als Auswahl pro Profil gespeichert, wird aber nicht in die config.json geschrieben. „Entfernen“ nimmt sie aus der Auswahl und löscht keine Moddateien vom Server.

Nach jeder Änderung der Modliste „Abhängigkeiten auflösen“ klicken. Wenn eine deaktivierte oder entfernte Mod von einer aktiven Mod benötigt wird, meldet das Tool den Konflikt und übernimmt die unvollständige Liste nicht. Die benötigte Mod aktivieren oder die abhängige Mod ebenfalls deaktivieren bzw. entfernen. Die Prüfung ist nur so zuverlässig wie die Antworten des externen Workshop-Dienstes. Die Mod-Auswahl bleibt nach Änderung zunächst ungespeichert: Profil speichern, Server stoppen, gespeichertes Profil aktivieren und Server starten.

Deaktivierte Mods werden unter /data/modstate getrennt von der Serverkonfiguration gespeichert. Bei Backups der Profile auch dieses Verzeichnis sichern. Die config.json enthält weiterhin nur für Arma vorgesehene Felder. Bei der erneuten Abhängigkeitsauflösung werden wie in den vorigen Versionen die Mod-Versionen leer gelassen; manuell festgelegte Versionen gehen dabei verloren.

Installation: Läuft ein Spielserver, zuerst über die Oberfläche stoppen. ZIP nach /mnt/user/appdata/Downloads kopieren und auf Unraid ausführen:

cd /mnt/user/appdata/Downloads
unzip Version-0.5-Reforger.zip
cd Version-0.5-Reforger
chmod +x update.sh
./update.sh

Das Skript akzeptiert die ursprüngliche Version für Port 6444, das Workshop-Update, 0.3.0 und 0.4.0. Es sichert Programmdateien und Compose-Datei. Ein bereits eingerichtetes Icon-Label, gespeicherte Profile, Passwort und Spielstände bleiben erhalten. Unbekannte oder veränderte Dateien führen zum Abbruch. Nach erfolgreicher Installation Browser neu laden. Der Spielserver startet nach der Container-Neuerstellung nicht automatisch.

Die Modverwaltung und SteamID-Übernahme wurden lokal mit simulierten API-Antworten getestet. Ein Live-Test mit Reforger auf Unraid war nicht möglich.
