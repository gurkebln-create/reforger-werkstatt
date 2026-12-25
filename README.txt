Reforger Werkstatt 0.3.0 – Update für Port 6444

Enthält die Korrektur für die Workshop-Abfragen, ein Szenario-Dropdown mit Conflict Everon und nach erfolgreichem Auflösen verfügbaren Szenarien aus den Mod-Metadaten, eigene Szenario-ID, Spiel- und Admin-Passwort, UDP-Spielport, Versionsnummer und Status-/Ressourcenanzeige.

Die Szenario-Liste ist nur so vollständig wie die Antwort des Workshop-Dienstes. Die gewählte Szenario-ID wird im Profil gespeichert; die Liste aus Mod-Metadaten wird nach dem Laden der Seite beim erneuten Auflösen wieder aufgebaut. Andere IDs können direkt eingetragen werden.

Die Statusanzeige erkennt, ob der verwaltete Starter aktiv ist und ob ein zugehöriger ArmaReforgerServer-Prozess beobachtet wird. „Spielserver-Prozess läuft“ bedeutet nicht, dass die Mission geladen oder der Server erreichbar ist. CPU und RAM betreffen die Prozessgruppe des Spielservers und Starters, nicht den gesamten Unraid-Host. 100 % CPU entsprechen einem CPU-Kern; die erste Messung braucht Zeit. Die Werte hängen davon ab, ob das Basis-Image seine Prozesse in derselben Prozessgruppe startet.

Änderungen an Spielpasswort, Szenario oder UDP-Port gelten nach Profil speichern, Server stoppen, Profil aktivieren und Server starten. Bei Bedarf müssen Router-Freigaben und öffentliche Ports passend zum Spielport eingestellt werden. Die Weboberfläche bleibt auf TCP 6444. A2S und RCON werden in dieser Version nicht über gesonderte Eingabefelder verwaltet; vorhandene Einträge bleiben im JSON-Editor verfügbar.

Installation: Läuft ein Spielserver, zuerst über die Oberfläche stoppen. ZIP nach /mnt/user/appdata/Downloads kopieren und dann im Unraid-Terminal:

cd /mnt/user/appdata/Downloads
unzip Version-0.3-Reforger.zip
cd Version-0.3-Reforger
chmod +x update.sh
./update.sh

Das Skript akzeptiert die ursprüngliche Version für Port 6444 oder die Version mit Workshop-Update. Es sichert die bisherigen Programmdateien und Compose-Datei. Ein bereits eingerichtetes Icon-Label, gespeicherte Profile, Passwort und Spielstände bleiben erhalten. Unbekannte oder veränderte Programmdateien führen zum Abbruch. Nach erfolgreicher Installation Browser neu laden. Der Spielserver startet nach der Container-Neuerstellung nicht automatisch.

Mit simulierten Daten und lokalen Tests geprüft, noch nicht mit echtem Reforger-Server oder Unraid getestet. Bei Fehlern die Terminalausgabe mitteilen.
