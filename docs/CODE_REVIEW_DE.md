# Code Review & Architecture Highlights — `EDLIN.asm`

*Code review / architecture summary generated with Google Gemini*

Bei `EDLIN.asm` handelt es sich um einen schlanken, von MS-DOS EDLIN inspirierten zeilenorientierten Texteditor (`AMODE 24` / `RMODE 24`), der 1993 von Christian Kulovits in System/370- & MVS/ESA-Assembler (**HLASM**) geschrieben wurde. Als Notfall- und Systemprogrammierer-Werkzeug ermöglicht er das Bearbeiten sequenzieller Dateien und PDS-Member sowohl interaktiv unter **TSO** als auch direkt über die **MVS Master Console** – insbesondere dann, wenn TSO oder ISPF während eines System-Recoverys nicht zur Verfügung stehen.

---

## 1. Dualer Betriebsmodus & Konsolen-Authentifizierung

### Automatische Umgebungserkennung (`EXTRACT FIELDS=(COMM,TSO)`)
* Beim Start ermittelt `EDLIN` über das `EXTRACT`-Makro selbstständig, ob es in einer TSO-Sitzung oder als MVS Started Task / Batch-Job läuft:
  * **Interaktiver TSO-Modus:** Kommuniziert über `TPUT` und `TGET` direkt mit dem TSO-Terminal.
  * **MVS-Konsolen-Modus:** Wartet über den Communication ECB auf Operator-Kommandos (`MODIFY` / `F` und `STOP` / `P` via `CIB` / `QEDIT`) und sendet formatierte Antworten über Multi-Line WTO (`MLWTO`) gezielt an die anfordernde Konsolen-ID (`CIBCONID`) zurück.

### Konsolen-Login über RACF (`RACSTAT` & `RACINIT`)
* Wird `EDLIN` als Konsolen-Task auf einem RACF-geschützten System gestartet, prüft es zunächst über `RACSTAT`, ob RACF aktiv ist.
* Bei aktivem RACF fordert das Programm den Operator per `WTOR` zur Eingabe von Userid und Passwort auf und validiert die Zugangsdaten über `RACINIT` (inklusive sauberem `FAILSOFT`-Fallback, falls RACF inaktiv ist). Dadurch bleibt der direkte Dateizugriff über die Systemkonsole jederzeit revisionssicher geschützt.

---

## 2. Speicherverwaltung & Dateizugriff (`GETMAIN` & `DCB ABEND Exit`)

### Doppelt verkettete Zeilenliste im Hauptspeicher
* Beim Einlesen der Eingabedatei (`IEFRDER`) allokiert `EDLIN` für jede Zeile dynamisch Speicher (`GETMAIN` / `FREEMAIN`) und verwaltet alle Sätze unabhängig von der Satzlänge (`LRECL`) in einer doppelt verketteten Liste (`LNNXT` / `LNPRV`).
* Zeilenverschiebungen (`Move`), Einfügungen (`Insert`) und Löschungen (`Delete`) erfolgen dadurch durch reines Umhängen von Zeigern in konstanter Zeit – ohne physisches Umkopieren größerer Speicherblöcke.

### Neuanlage von PDS-Membern ohne S013-Abbruch (`DCB ABEND Exit`)
* Ein besonderes Architekturdetail ist der eigene `EXLST`-`DCB ABEND Exit` (`X'11'`): Öffnet man ein noch nicht existierendes PDS-Member zum Lesen (`OPEN INPUT`), fängt der Exit den Systemabbruch `S013-18` (*member not found*) gezielt ab und setzt die Ignore-Maske.
* Dadurch startet `EDLIN` mit einem leeren Puffer, lässt den Benutzer neue Zeilen erfassen (`I`) und legt das neue PDS-Member beim Speichern (`E` oder `W`) fehlerfrei an.

---

## 3. Befehlsumfang, Ausgabeformatierung & Erweiterbarkeit

### Vollständige Zeilen- und Block-Editierbefehle
* Der Befehls-Dispatcher unterstützt alle klassischen EDLIN-Operationen: Zeilenauswahl und -überschreiben (`[row] [data]`), Einfügen (`I`), Löschen von Einzelzeilen oder Bereichen (`D`), Blockverschiebung (`M`), Zwischenspeichern (`W`), Speichern und Beenden (`E`), Abbrechen mit Sicherheitsabfrage (`Q` mit `Y/N`-Prompt) sowie eine integrierte Konsolenhilfe (`?`).
* Bei der Anzeige (`L`) markiert `EDLIN` die aktuelle Arbeitszeile mit `*` und blendet oberhalb der Ausgabe ein Spaltenlineal ein, das über den optionalen Spalten-Parameter horizontal verschoben werden kann (`[1st][,last][,col]L`).

### Vorbereitete Dispatcher-Hooks für künftige Erweiterungen
* Im Befehls-Dispatcher sind bereits Parser-Einstiegspunkte für `COPY`, `PAGE`, `REPLACE` und `SEARCH` vorbereitet, sodass sich der Funktionsumfang modular erweitern lässt.
