# Versionsverlauf

Die folgenden Angaben stammen aus den jeweiligen bereitgestellten Updatepaketen. Sie sind experimentelle Testversionen; ein vollständiger Live-Test mit einem Reforger-Server auf Unraid steht aus. Die Versionspakete 0.3.0 bis 0.7.4 sind Updates für eine bestehende Installation.

## Updateverfahren für 0.3.0 bis 0.7.4

- Universelle Updatepakete erkennen bekannte ältere Stände und überspringen Zwischenversionen.
- Schutz vor unbekannten Programmänderungen und unbeabsichtigten Rücksprüngen; Sicherung vor der Installation.
- Individuelle Icon-Einstellungen werden beibehalten; Test der Updatekombinationen erfolgte simuliert.
- Bereits veröffentlichte Release-Anhänge werden dadurch nicht automatisch ersetzt.

## 0.7.4

- Gewählte Modliste auf- und zuklappbar; Überschrift zeigt aktive und deaktivierte Mods.
- Abhängigkeitsprüfung bleibt auch bei zugeklappter Modliste erreichbar.

## 0.7.3

- Fortschritt beim Auflösen mit aktueller Mod-ID, Modname, Anzahl geprüfter und bisher entdeckter Mods sowie verstrichener Zeit.
- Prüfung im Hintergrund; veraltete Ergebnisse bei Profil- oder Modänderungen werden nicht übernommen.
- Keine Beschleunigung der externen Abfragen; die Gesamtzahl kann während der Prüfung wachsen.

## 0.7.2

- Unraid-Icon-Label auf die feste Projekticon-Version gesetzt.
- Das Update aktualisiert vorhandene Icon-Caches nur für den Reforger-Werkstatt-Container.
- Installationsschritte und Icon-Label geprüft; ein Live-Test auf Unraid steht aus.

## 0.7.1

- Workshop-Suche mit Gesamtseiten, Trefferzahl und direktem Seitensprung, soweit vom Dienst gemeldet.
- Keine eigene Kürzung des Suchbegriffs oder Obergrenze für Ergebnisseiten.
- Grenzen und Verfügbarkeit des externen Workshop-Dienstes gelten weiterhin.

## 0.7.0

- Neues Icon mit Zahnrad und Gabelschlüssel.
- Workshop-Links und aufklappbare direkte Abhängigkeiten sowie bekannte direkte Abhängige in der Modliste.
- Profil löschen durch zwei Sekunden langes Drücken.
- Abhängigkeitsdaten werden pro Profil gespeichert; ältere Profile müssen dafür erneut aufgelöst werden.

## 0.6.0

- Mod-Downloadmeldungen und Serverprotokoll aufklappbar am Seitenende.
- Automatisches Scrollen im Protokoll, abschaltbar.
- Flexibles Layout mit einer bis drei Spalten für verschiedene Bildschirmbreiten.

## 0.5.0

- Serverprotokoll aufklappbar am Seitenende.
- Mods per Schaltfläche aktivieren, deaktivieren und aus der Auswahl entfernen.
- Erforderliche Abhängigkeiten werden bei der erneuten Auflösung berücksichtigt.
- Admin-Eingabe für SteamID64 und Bohemia Identity ID.

## 0.4.0

- Protokollanzeige mit automatischer Aktualisierung und Logexport.
- „Neues Profil“ setzt das Formular einschließlich der Modliste zurück.
- CPU-Anzeige relativ zu verfügbaren logischen CPUs und Anzeige physischer Kerne.
- Browser-Tab-Icon und Bereich für Download- und Workshop-Meldungen.
- Die Downloadanzeige zeigt Logmeldungen, keinen errechneten Fortschritt.

## 0.3.0

- Verbesserte Workshop-Abfragen mit Begrenzung der Anfragerate und Zwischenspeicherung.
- Szenarioauswahl und Möglichkeit, eine eigene Szenario-ID einzutragen.
- Spielpasswort und UDP-Spielport einstellbar; Admin-Passwort separat.
- Serverprozessstatus, CPU-/RAM-Anzeige und Anzeige der Werkzeugversion.

## Frühere Teststände

Vor 0.3.0 gab es ein erstes Installationspaket, eine Anpassung auf Port 6444 sowie separate Updates für Workshop-Abfragen und das Unraid-Icon. Eine eindeutige Versionsnummer für diese einzelnen Stände wurde nicht vergeben.

## Hinweise

Die Versionsnummern 0.3.0 bis 0.7.0 bezeichnen die damals bereitgestellten Updatepakete. Der Protokollstatus „Prozess läuft“ bestätigt keine erfolgreiche Spielerverbindung. Workshop-Daten und Abhängigkeiten hängen von einem externen Dienst ab.
