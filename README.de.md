# EuroScope AIRAC Updater

[English](README.md) · **Deutsch**

Mit diesem PowerShell-Skript für Windows kannst du bei jedem AIRAC-Wechsel das komplette AeroNav-Paket frisch installieren, ohne deine VATSIM-Daten, dein Observer-Rufzeichen oder deinen Hoppie-Code erneut einzugeben. Das Skript sichert das bisherige Paket und wendet deine hinterlegten Einstellungen an. Weitere Anpassungen kannst du über eigene Dateien oder ein PowerShell-Skript übernehmen.

![EuroScope AIRAC Updater bei der Eingabe eines ZIP-Dateinamens oder einer FIR (EDGG, EDMM, EDWW oder EXCXO)](docs/images/airac-prompt.png)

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
4. Prüfe die Pfade in der Tabelle und fülle die vier Pflichtfelder aus.
   - `vatsimcid` – deine numerische VATSIM-ID
   - `realname` – dein Name
   - `obscallsign` – dein Observer-Rufzeichen, z. B. `AB_OBS`
   - `vatsimrating` – Kürzel oder EuroScope-Profilnummer (`S1=1`, `S2=2`, `S3=3`, `C1=4`, `C3=6`), z. B. `vatsimrating=C3` oder `vatsimrating=6`
5. Passe die übrigen Optionen nach Bedarf an. Lass `vatsimpasswd` und `hoppiecode` leer, wenn du sie in EuroScope manuell eingeben möchtest.
6. Speichere die Datei und starte `run.bat` erneut. Falls der Updater Fehler auflistet, öffne die angezeigte Datei mit **Enter** oder beende den Updater mit **Esc** und bearbeite sie selbst. Speichere deine Korrekturen und starte den Updater erneut.

| Einstellung | Bedeutung |
| --- | --- |
| `esdocsdir` | Ordner mit den AIRAC-Daten. Voreingestellt ist `%APPDATA%\EuroScope`. |
| `esappdir` | Installationsordner von EuroScope. |
| `packagedir` | Ordner für heruntergeladene Pakete. Voreingestellt ist dein Downloadordner. |
| `backupdir` | Vollständiger Pfad für Sicherungen. Wähle einen anderen Ordner als `esdocsdir`. |

Jeder Startbildschirm zeigt den Pfad zur verwendeten `config.txt`. Änderungen gelten ab dem nächsten Start. Der Updater ergänzt fehlende Einträge und behält vorhandene Werte und Kommentare bei. Ältere Kommentare können daher vom aktuellen Stand abweichen.

**Schütze deine Zugangsdaten.** Passwort und Hoppie-Code stehen im Klartext in der Datei. Lade `config.txt` niemals hoch und entferne Zugangsdaten und persönliche Pfade aus Screenshots und Fehlerberichten.

## AIRAC-Paket aktualisieren

Schließe EuroScope, starte `run.bat` und wähle eine der beiden Möglichkeiten.

- Gib `EDGG`, `EDMM`, `EDWW` oder `EXCXO` ein, um ein Paket bei AeroNav zu suchen. Folge gegebenenfalls den Hinweisen in Microsoft Edge.
- Wenn du das Paket bereits bei [AeroNav](https://files.aero-nav.com/) heruntergeladen hast, lege die ZIP-Datei in `packagedir` ab und gib den ursprünglichen Dateinamen ein.

Wiederhole diesen Schritt bei jedem AIRAC-Wechsel. Bei Neuinstallationen aktualisiert sich das Skript automatisch (`autoupdate=Y`). Zum Abschalten setze `autoupdate=N` in `config.txt`. Bestehende Einstellungen bleiben erhalten.

## Automatische Updates über GitHub

Ab `v20261218-47` sucht der Updater bei aktivierter Updatefunktion auf [GitHub](https://github.com/malanquerido/euroscope-airac-updater/releases) nach der neuesten stabilen Version. Er prüft die ZIP-Datei anhand der SHA-256-Prüfsumme von GitHub, ersetzt `update.ps1` und `custom-sample.ps1` und startet neu. Schlägt die Prüfung fehl, läuft die bisherige Version weiter.

Ältere Versionen fragen weiterhin benhofer.de ab. Für den manuellen Wechsel entpacke einmalig die im neuesten GitHub-Release angehängte Datei `euroscope-airac-updater.zip` in deinen Updater-Ordner. Behalte deine bisherigen Dateien `config.txt` und `custom.ps1`. Die Quellcodearchive von GitHub haben eine andere Ordnerstruktur.

## Eigene Anpassungen

- **Dateien** — Setze `usecustomfiles=Y` und lege deine Dateien unter `customfilesdir` in derselben Ordnerstruktur wie im Paket ab. Sie überschreiben beim Update die entsprechenden Dateien.
- **PowerShell** — In `custom-sample.ps1` findest du Beispiele zur Monitorauswahl, zu Listenpositionen und zu Plugin-Einträgen für vStrips oder RDF für TrackAudio. Übernimm nur den gewünschten Code in eine Datei namens `custom.ps1` neben `run.bat`. Der Updater führt diese Datei automatisch aus. Einige Beispiele sind bereits aktiv. Bei einem Update des Skripts kann die Beispieldatei ersetzt werden.

Prüfe die Skripte vor der Verwendung. Bei Problemen kannst du den Paketnamen und die Fehlermeldung ohne persönliche Daten im [Forum von vatger](https://board.vatsim-germany.org/threads/tool-powershell-script-fuer-airac-update-mit-erhaltung-eigener-einstellungen.69729/) posten.

## Projektlinks

[Änderungen](CHANGELOG.md) · [Roadmap](ROADMAP.md) · [Mitwirken](CONTRIBUTING.md) · [Fehler und Vorschläge](https://github.com/malanquerido/euroscope-airac-updater/issues)
