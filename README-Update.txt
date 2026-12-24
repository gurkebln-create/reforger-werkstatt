Reforger Werkstatt 0.7.0 – Update

Neues Icon mit Zahnrad und Gabelschlüssel im Browser und, wenn das bisherige Standard-Icon-Label in compose.yaml steht, auch auf Unraid. Sollte Unraid noch das alte Bild zeigen, kann der Icon-Zwischenspeicher dafür verantwortlich sein.

Aktive und deaktivierte Mods haben jeweils einen Workshop-Link und einen Bereich „Abhängigkeiten“. Dort stehen direkte Abhängigkeiten und bekannte direkte Abhängige aus der letzten erfolgreichen Auflösung. Bei alten Profilen einmal „Abhängigkeiten auflösen“ und Profil speichern. Der externe Workshop-Dienst kann unvollständige oder veraltete Daten liefern.

Profil löschen: Profil auswählen und die Taste zwei Sekunden gedrückt halten. Wird vor Ablauf losgelassen oder die Profilauswahl geändert, erfolgt keine Löschung. Das funktioniert auch mit gedrückt gehaltener Leertaste oder Eingabetaste. Es werden das gespeicherte Profil und sein Modstatus gelöscht, nicht die aktive config.json oder Spielstände.

Installation auf der bisherigen Unraid-Installation: Spielserver zuerst stoppen. ZIP nach /mnt/user/appdata/Downloads kopieren und ausführen:

cd /mnt/user/appdata/Downloads
unzip Version-0.7-Reforger.zip
cd Version-0.7-Reforger
chmod +x update.sh
./update.sh

Das Skript akzeptiert die vorherigen bereitgestellten Versionen, sichert Programmdateien sowie Dockerfile und Compose-Datei und behält Profile, Zugangsdaten, Spielstände und vorhandene individuelle Compose-Einstellungen. Unbekannte Programmdateien führen zum Abbruch. Der Container wird neu erstellt und der Spielserver startet nicht automatisch. Bei einem fehlgeschlagenen Image-Build werden die Programmdateien wiederhergestellt.

Funktionsprüfungen mit simulierten API-Daten und Benutzereingaben bestanden. Ein Live-Test auf Unraid und ein grafischer Browserlayout-Test waren in der Entwicklungsumgebung nicht möglich.
