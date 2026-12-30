# EuroScope AIRAC Updater

[English](README.md) · **Deutsch**

Mit diesem PowerShell-Skript für Windows kannst du bei jedem AIRAC-Wechsel das komplette AeroNav-Paket frisch installieren, ohne deine VATSIM-Daten, dein Observer-Rufzeichen oder deinen Hoppie-Code erneut einzugeben. Das Skript sichert das bisherige Paket und wendet deine hinterlegten Einstellungen an. Weitere Anpassungen kannst du über eigene Dateien oder ein PowerShell-Skript übernehmen.

![EuroScope AIRAC Updater bei der Eingabe eines ZIP-Dateinamens oder einer FIR (EDGG, EDMM, EDWW, EDXX oder EXCXO)](docs/images/airac-prompt.png)

<details>
<summary>Erster Start · config.txt einrichten</summary>

![Der Updater erstellt config.txt und zeigt, welche Pfade und persönlichen Angaben zu prüfen sind](docs/images/airac-first-run.png)

</details>
<details>
<summary>Konfigurationsfehler · Hinweise zur Korrektur</summary>

![Der Updater ergänzt realname und nennt fünf Einstellungen, die vor dem Neustart zu korrigieren sind](docs/images/airac-config-errors.png)

</details>

## Einmalige Einrichtung

1. Schließe EuroScope und sichere deine EuroScope-Daten zusätzlich an einem separaten Ort. Der Updater ersetzt frühere Sicherungen desselben Pakets. Lass EuroScope geschlossen, bis das Update abgeschlossen ist.
2. [Lade den Updater als ZIP herunter](https://github.com/malanquerido/euroscope-airac-updater/releases/latest/download/euroscope-airac-updater.zip). Entpacke alle drei Dateien zusammen in einen Ordner mit Schreibzugriff außerhalb deines EuroScope-Datenordners.
3. Starte `run.bat` per Doppelklick. Der Updater legt daneben `config.txt` an. Drücke **Enter**, um die Datei im Windows-Editor zu öffnen, oder **Esc**, um sie selbst in einem anderen Editor zu öffnen. Der Updater schließt sich in beiden Fällen. Lass `update.ps1` unverändert.
4. Ersetze die [vier Platzhalter](#einstellungen-in-configtxt) durch deine Angaben und prüfe die voreingestellten Pfade. Ändere nur den Wert nach dem Gleichheitszeichen. Der Kommentar ab `#` kann stehen bleiben.
5. Speichere die Datei und starte `run.bat` erneut. Falls der Updater Fehler auflistet, öffne die Datei mit **Enter** oder beende den Updater mit **Esc** und bearbeite sie selbst. Speichere deine Korrekturen und starte den Updater erneut.

## AIRAC-Paket aktualisieren

Schließe EuroScope, starte `run.bat` und wähle eine der beiden Möglichkeiten.

- Gib `EDGG`, `EDMM`, `EDWW`, `EDXX` (FIS) oder `EXCXO` (vNAAATS) ein, um ein Paket bei AeroNav zu suchen. Der Updater klickt im neu geöffneten Edge-Fenster einmal auf **Login with VATSIM/Navigraph**. Melde dich bei Bedarf an oder bestätige den Zugriff in Edge. Bleibt der Link sichtbar, klicke ihn selbst an. Nach der Rückkehr zu AeroNav wird der Download automatisch fortgesetzt.
- Wenn du das Paket bereits bei [AeroNav](https://files.aero-nav.com/) heruntergeladen hast, lege die ZIP-Datei in `packagedir` ab und gib den ursprünglichen Dateinamen ein.

Wiederhole diesen Schritt bei jedem AIRAC-Wechsel.

## Einstellungen in config.txt

Jeder Startbildschirm zeigt den Pfad zur verwendeten `config.txt`. Änderungen gelten ab dem nächsten Start. Der Updater ergänzt fehlende Einträge und behält vorhandene Werte und Kommentare bei. Ältere Kommentare können daher vom aktuellen Stand abweichen.

**Du nutzt den Updater bereits?** Behalte `config.txt` und `custom.ps1`. Ersetze die Ratingwerte `0` oder `5` durch dein tatsächliches Rating. Lösche die alten Platzhalter `PASSWORD` und `YOUR-HOPPIE-CODE` oder trage deine eigenen Werte ein.

### Pflichtfelder

Ersetze alle vier Platzhalter. Für das Rating sind beispielsweise `vatsimrating=C3` und `vatsimrating=6` gleichwertig.

| Feld | Platzhalter | Beispiel | Bedeutung |
| --- | --- | --- | --- |
| `vatsimcid` | `0000000` | `1234567` | Numerische VATSIM-ID |
| `realname` | `YourName` | `Max Müller` | Dein Vor- und Nachname |
| `obscallsign` | `XX_OBS` | `MM_OBS` | Observer-Rufzeichen mit der Endung _OBS |
| `vatsimrating` | `0` | `C3` | Kürzel oder Profilnummer (S1=1, S2=2, S3=3, C1=4, C3=6) |

### Pfade und Server

Behalte die Vorgaben bei, wenn sie zu deiner Installation passen. Der Updater trägt die vollständigen Windows-Pfade ein.

- Die Ordner `packagedir`, `esdocsdir` und `esappdir` müssen existieren.
- Bei `startes=Y` muss der Ordner `esappdir` die Datei `EuroScope.exe` enthalten.
- Der Updater legt `backupdir` bei Bedarf an. Wähle dafür einen eigenen Ordner außerhalb des zu aktualisierenden Pakets.
- Der Ordner `customfilesdir` muss nur bei `usecustomfiles=Y` existieren.
- Lass `defaultserver` auf `AUTOMATIC` oder gib einen Servernamen ohne Leerzeichen ein.

| Feld | Vorgabe | Bedeutung |
| --- | --- | --- |
| `packagedir` | `%USERPROFILE%\Downloads` | Ordner für heruntergeladene ZIP-Pakete |
| `esdocsdir` | `%USERPROFILE%\AppData\Roaming\EuroScope` | EuroScope-Datenordner |
| `esappdir` | `%ProgramFiles(x86)%\EuroScope` | Ordner mit EuroScope.exe |
| `backupdir` | `%USERPROFILE%\AppData\Roaming\EuroScope\_Backups` | Vollständiger Sicherungspfad, abweichend von esdocsdir |
| `customfilesdir` | `%USERPROFILE%\AppData\Roaming\EuroScope\_Custom` | Quellordner bei usecustomfiles=Y |
| `defaultserver` | `AUTOMATIC` | VATSIM-Servername oder AUTOMATIC |

### Optionale Felder

Diese drei Felder dürfen leer bleiben. Passwort und Hoppie-Code kannst du dann manuell in EuroScope eingeben. Für vatger-Pakete kannst du unter `frsscturl` einen HTTP- oder HTTPS-Link zur ZIP-Datei angeben.

| Feld | Vorgabe | Bedeutung |
| --- | --- | --- |
| `vatsimpasswd` | leer | Optionales Passwort im Klartext |
| `hoppiecode` | leer | Optionaler Hoppie-Code im Klartext |
| `frsscturl` | leer | Optionale URL für FRS_SCT.zip |

**Schütze deine Zugangsdaten.** Passwort und Hoppie-Code stehen im Klartext in der Datei. Lade `config.txt` niemals hoch und entferne Zugangsdaten und persönliche Pfade aus Screenshots und Fehlerberichten.

### Schalter

`Y` aktiviert die Funktion, `N` deaktiviert sie. Lass den voreingestellten Wert stehen, wenn du nichts ändern möchtest.

| Feld | Vorgabe | Bedeutung |
| --- | --- | --- |
| `autoupdate` | `Y` | Skript über GitHub Releases aktualisieren |
| `usesubdirs` | `Y` | Eigenen Ordner pro Paket verwenden |
| `usecustomfiles` | `N` | Dateien aus customfilesdir kopieren |
| `delpackage` | `N` | ZIP-Datei nach der Installation löschen |
| `startes` | `Y` | EuroScope nach erfolgreichem Update starten |

## Automatische Updates über GitHub

Ab `v20261218-47` sucht der Updater bei aktivierter Updatefunktion auf [GitHub](https://github.com/malanquerido/euroscope-airac-updater/releases) nach der neuesten stabilen Version. Er prüft die ZIP-Datei anhand der SHA-256-Prüfsumme von GitHub, ersetzt `update.ps1` und `custom-sample.ps1` und startet neu. Schlägt die Prüfung fehl, läuft die bisherige Version weiter.

Ältere Versionen fragen weiterhin benhofer.de ab. Für den manuellen Wechsel entpacke einmalig die im neuesten GitHub-Release angehängte Datei `euroscope-airac-updater.zip` in deinen Updater-Ordner. Behalte deine bisherigen Dateien `config.txt` und `custom.ps1`. Die Quellcodearchive von GitHub haben eine andere Ordnerstruktur.

## Eigene Anpassungen

- **Dateien** — Setze `usecustomfiles=Y` und lege deine Dateien unter `customfilesdir` in derselben Ordnerstruktur wie im Paket ab. Sie überschreiben beim Update die entsprechenden Dateien.
- **PowerShell** — In `custom-sample.ps1` findest du Beispiele zur Monitorauswahl, zu Listenpositionen und zu Plugin-Einträgen für vStrips oder RDF für TrackAudio. Übernimm nur den gewünschten Code in eine Datei namens `custom.ps1` neben `run.bat`. Der Updater führt diese Datei automatisch aus. Einige Beispiele sind bereits aktiv. Bei einem Update des Skripts kann die Beispieldatei ersetzt werden.

In `custom.ps1` aktualisiert `Set-EuroScopeSettings` Einträge im Format `Schlüssel:Wert` und ergänzt fehlende Schlüssel vor `END` oder am Dateiende. Verwende für TopSky `-Separator "="` und für Profile einen Tabulator als Trennzeichen. Mit `-ExistingOnly` überspringst du fehlende Schlüssel.

Das Beispiel setzt die CDM-Fensterposition für Langen, Bremen und die zugehörigen PHX-Profile. In EDGG PHX klappt es WeatherReader auf und platziert die Controllerliste darunter. Der Updater kopiert eigene Dateien **nach** der Ausführung von `custom.ps1`. Eine Datei mit demselben Pfad hat daher Vorrang.

Prüfe die Skripte vor der Verwendung. Bei Problemen kannst du den Paketnamen und die Fehlermeldung ohne persönliche Daten im [Forum von vatger](https://board.vatsim-germany.org/threads/tool-powershell-script-fuer-airac-update-mit-erhaltung-eigener-einstellungen.69729/) posten.

## Projektlinks

[Änderungen](CHANGELOG.md) · [Roadmap](ROADMAP.md) · [Mitwirken](CONTRIBUTING.md) · [Fehler und Vorschläge](https://github.com/malanquerido/euroscope-airac-updater/issues)
