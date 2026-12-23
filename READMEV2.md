# MVS EDLIN — Line-Oriented Editor for z/OS TSO & MVS Console

**MVS EDLIN** is a lightweight, MS-DOS `EDLIN`-inspired line-oriented text editor written in System/370 & MVS/ESA Assembler (**HLASM**) in **1993** by **Christian Kulovits** in Vienna, Austria.

Designed as an emergency and systems programming utility, it runs seamlessly in two modes:
1. **Interactive TSO Mode (`TPUT`/`TGET`):** Operates like a classic line editor at a TSO terminal.
2. **MVS Started Task / Console Mode (`MODIFY` / `STOP` via CIB/`QEDIT`):** Allows a systems programmer to edit sequential datasets or PDS members directly from an **MVS Master Console** when TSO or ISPF is unavailable (for example, to fix a broken `SYS1.PARMLIB` or `VTAM` member during recovery).

> **Note on Versions:** The original 1993 source (`EDLIN.asm`) is preserved untouched as a historical baseline. An extended version (`EDLINV2.asm`), in which the missing `COPY`, `PAGE`, `REPLACE`, and `SEARCH` commands were implemented with the assistance of Google Gemini, is also provided—community testing and feedback on live MVS/Hercules or z/OS systems are warmly welcomed!

---

## Key Features

* **Automatic Environment Detection (`EXTRACT FIELDS=(COMM,TSO)`):** Automatically switches between TSO terminal I/O and MVS console `WTO`/`WTOR` + `MODIFY` command processing.
* **Console RACF Authentication (`RACSTAT` / `RACINIT`):** When started as a console task on a RACF-protected system, prompts the console operator via `WTOR` for userid and password and validates credentials via `RACINIT` (with graceful `FAILSOFT` fallback if RACF is inactive).
* **Create New PDS Members Gracefully (`DCB ABEND Exit`):** Uses a custom `EXLST` DCB ABEND exit (`X'11'`) to intercept and ignore `S013-18` (*member not found*) during `OPEN INPUT`, allowing `EDLIN` to create brand-new PDS members from scratch upon saving (`E`).
* **Doubly Linked In-Memory Buffer (`GETMAIN`/`FREEMAIN`):** Loads records of any `LRECL` into a doubly linked list (`LNNXT`/`LNPRV`), enabling instant block moves without memory copying.
* **Multiline WTO (`MLWTO`) Console Output:** Routes formatted listings (with current-line `*` marker and horizontal column ruler scrolling) and built-in help directly back to the requesting console (`CIBCONID`).

---

## Command Reference

| Command | Syntax | Description |
| :--- | :--- | :--- |
| **Edit** | `[row] [data]` | Selects `row` as the current line (`*`) and optionally replaces its text. |
| **Insert** | `[row]I [data]` | Inserts a new line before `row` (or before current line / at EOF). |
| **Delete** | `[1st][,last]D` | Deletes a single line or range of lines and frees their storage. |
| **List** | `[1st][,last][,col]L` | Displays lines with line numbers, current-line `*` marker, and column ruler starting at `col`. |
| **Page** | `[1st][,last][,col]P` | Displays 20 lines (one page) starting at `1st` or the active line, with optional column offset.
| **Move** | `[1st],[last],destM` | Moves a block of lines before `dest`. |
| **Copy** | `[1st],[last],destC` | Duplicates a line or block of lines before `dest` (or at EOF).
| **Search** | `[row]?text` | Scans forward from `row` (or the next line) for `text` and selects the first match.
| **Replace** | `[row]R /old/new/` | Replaces `old` with `new` on `row` (or the active line) and displays the updated record.
| **Write** | `[rows]W` | Saves the first `rows` lines (or all lines) to the output file without exiting. |
| **End** | `E` | Saves all changes to the output file, frees memory, and exits. |
| **Quit** | `Q` | Prompts for confirmation (`Y/N`) and exits without saving. |
| **Help** | `?` | Displays the command overview on the console. |

*(Note: `COPY`, `PAGE`, `REPLACE`, and `SEARCH` parser hooks are prepared in the command dispatcher.)*

---

## Sample Started Task JCL & Console Usage

```jcl
//EDLIN    PROC DSN=,MEM=
//EDLIN    EXEC PGM=EDLIN
//STEPLIB  DD   DISP=SHR,DSN=SYS1.LOCAL.LINKLIB
//IEFRDER  DD   DISP=SHR,DSN=&DSN(&MEM)
```

Start from the MVS console and issue `MODIFY` (`F`) commands:

## Sample Console Session Output

The following simulated MVS system console session demonstrates starting `EDLIN` as a started task to fix a JCL procedure in `SYS1.PROCLIB(DAILYJOB)`, inspecting lines with the column ruler (`L`), replacing text (`R`), inserting a new DD statement (`I`), verifying the result, and saving cleanly (`E`):

```text
S EDLIN,DSN='SYS1.PROCLIB',MEM=DAILYJOB
IEF695I START EDLIN    WITH JOBNAME EDLIN    IS ASSIGNED TO USER STCUSER , GROUP SYS1
\$HASP373 EDLIN    STARTED
*01 EDLIN  Enter RACF Userid:
R 01,SYSPROG
IEE600I REPLY TO 01 IS;SYSPROG
*02 EDLIN  Enter RACF Password:
R 02,SUPPRESSED
IEE600I REPLY TO 02 IS;SUPPRESSED
EDLIN  The entire input file has been read

F EDLIN,1,10L
EDLIN
List Output                         DAILYJOB
... ----+----1----+----2----+----3----+----4----+----5----+----6----+-
  1 //DAILYJOB PROC                                                   
  2 //STEP01   EXEC PGM=IEFBR14                                       
  3 //SYSPRINT DD SYSOUT=X                                            
  4 //SYSIN    DD DUMMY                                               
--------------------------- Bottom of data ---------------------------

F EDLIN,3R /SYSOUT=X/SYSOUT=*/
EDLIN
List Output                         DAILYJOB
... ----+----1----+----2----+----3----+----4----+----5----+----6----+-
  3*//SYSPRINT DD SYSOUT=*                                            
--------------------------- Bottom of data ---------------------------

F EDLIN,4I //SYSOUT   DD SYSOUT=*

F EDLIN,1,10L
EDLIN
List Output                         DAILYJOB
... ----+----1----+----2----+----3----+----4----+----5----+----6----+-
  1 //DAILYJOB PROC                                                   
  2 //STEP01   EXEC PGM=IEFBR14                                       
  3 //SYSPRINT DD SYSOUT=*                                            
  4*//SYSOUT   DD SYSOUT=*                                            
  5 //SYSIN    DD DUMMY                                               
--------------------------- Bottom of data ---------------------------

F EDLIN,E
\$HASP395 EDLIN    ENDED
```
---
**Aborting an edit session without saving (Q)**

```text
F EDLIN,2D
F EDLIN,Q
*03 EDLIN  Abort edit (Y/N)?
R 03,Y
IEE600I REPLY TO 03 IS;Y
\$HASP395 EDLIN    ENDED
```
---

## Real-World Emergency Use Case: Entering a CA Emergency Key (`EKG`) via Master Console

When activating a cold-standby mainframe or recovering a system before TSO/VTAM and ISPF are available, **EDLIN** can be started directly under the Master Subsystem (`SUB=MSTR`) to update critical parameter libraries—such as entering a CA Common Services (`CAS9`) Emergency Key Generation (`EKG`) code into `CAI.PPOPTION(EKG)`:

```text
S EDLIN.E,SUB=MSTR,DSN=CAI.PPOPTION(EKG)

*51 EDLIN Enter userid
IEE600I REPLY TO 51 IS;SUPPRESSED
*52 EDLIN Enter password
IEE600I REPLY TO 52 IS;SUPPRESSED
EDLIN    ICH70001I SYSPROG1 LAST ACCESS AT 08:06:08 ON THURSDAY, APRIL 27,
EDLIN    EDLIN Waiting for requests

F E,L
EDLIN    Line oriented Editor
List Output                                       EDLIN, by Christian Kulovits 1993
... ----+----1----+----2----+----3----+----4----+----5----+----6----+----
  1 *
  2 * EKG code dated from 24th April 2006 and valid for 10 days
  3 *
  4 EKG(B1478137)
----------------------------- Bottom of data -----------------------------

F E,4 EKG(B1478137)     EDITED BY EDLIN
EDLIN    EDLIN Waiting for requests

F E,L
EDLIN    Line oriented Editor 822
List Output                                       EDLIN, by Christian Kulovits 1993
... ----+----1----+----2----+----3----+----4----+----5----+----6----+----
  1 *
  2 * EKG code dated from 24th April 2006 and valid for 10 days
  3 *
  4*EKG(B1478137)     EDITED BY EDLIN
----------------------------- Bottom of data -----------------------------

F E,E
IEF404I EDLIN - ENDED - TIME=09.34.23
```

### Why This Matters
* **Zero Subsystem Dependencies (`SUB=MSTR`):** Runs before JES3, VTAM, TSO, or ISPF are active.
* **Full RACF Authentication (`WTOR` + `RACROUTE`):** Prompts for userid and password via suppressed operator replies (`IEE600I REPLY ... IS;SUPPRESSED`) so credentials never appear in `SYSLOG`.
* **Line-Oriented Console Editing (`F E,<cmd>`):** Supports listing (`L`), editing (`4 ...`), inserting (`I`), deleting (`D`), searching/replacing (`R`), and saving (`W` / `E`) directly from an HMC/2074 master console.


---

## Repository Structure

```text
mvs-edlin/
├── README.md                 # Documentation, command reference & sample JCL
├── READMEV2.md               # Documentation, command reference & sample JCL
├── asm/
│   └── EDLIN.asm             # HLASM source code (AMODE 24 / RMODE 24)
│   └── EDLINV2.asm           # HLASM source code (AMODE 24 / RMODE 24)
├── docs/
│   └── CODE_REVIEW.md
│   └── CODE_REVIEW_DE.md
└── jcl/
    └── edlin.jcl             # Job Control Language (assemble, link & run)
```

```

---

## Author

**Christian Kulovits** — Retired IBM Mainframe Systems Programmer (1979–2014), Vienna, Austria.
