# Code Review & Architecture Highlights — `EDLIN.asm`

*Code review / architecture summary generated with Google Gemini*

`EDLIN.asm` is a compact, line-oriented editor (`AMODE 24` / `RMODE 24`) written in 1993 by Christian Kulovits in mainframe assembler. Built as a recovery utility, it edits sequential files or partitioned members from TSO or directly from an MVS console when interactive sessions are down.

---

## 1. Dual Execution & Console Security

### Runtime Environment Detection
* At startup, the program checks its host environment to pick the right I/O path:
  * **TSO Terminal Mode:** Talks directly to the user screen via standard terminal I/O services.
  * **Started Task Mode:** Listens for operator `MODIFY` and `STOP` commands and sends multi-line replies back to the requesting console.

### Operator Authentication via RACF
* When started as a console task, the editor checks whether RACF is active on the system.
* If security is enabled, it prompts the operator for credentials and verifies them before allowing file edits, falling back cleanly when RACF is inactive.

---

## 2. Dynamic Memory & Member Creation

### Doubly Linked Line Buffer
* During input processing, each record is stored in its own dynamically allocated block chained forward and backward in memory, regardless of record length.
* Moving, inserting, or deleting text blocks simply updates list pointers without shifting data in storage.

### Creating New Members Without Abends
* A custom `DCB` abend exit intercepts `S013-18` (member not found) when opening a missing PDS member for input.
* Instead of failing, the editor starts with an empty buffer and creates the new member when saving.

---

## 3. Command Set & Extensibility

### Line & Block Operations
* The command router handles classic line-editor actions: selecting or replacing lines, inserting, deleting single rows or ranges, moving blocks, saving (`W` / `E`), quitting with confirmation (`Q`), and displaying built-in help (`?`).
* Listings mark the active line with `*` and show a column ruler that scrolls horizontally with an optional column offset.

### Prepared Dispatcher Hooks
* Stubs for `COPY`, `PAGE`, `REPLACE`, and `SEARCH` are already wired into the command table for future expansion.
