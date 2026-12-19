# Hardware test disk

`HWTEST.DSK` is a disk of self-checking BASIC programs for acceptance and
regression testing of a CoCo 3 BASIC ROM on real hardware. Every program
compares what the ROM it runs on produces with what the stock CoCo 3 ROM
produced, and reports PASS or FAIL. Its expected results, the `.EXP` files,
were recorded on the stock ROM in XRoar.

It needs a CoCo 3 and a disk system: Disk BASIC, HDB-DOS or FujiDOS. The
disk must be the current drive.

## Running it

    RUN"TEST"

runs every test in turn, then shows a summary and writes it to
`TESTLOG.TXT` on the disk:

    TEST       PASS FAIL
    ARITH       ...    0  OK
    ...
    TOTAL       ...    0
    ALL PASSED

To see the details of a failing test, run it alone, e.g. `RUN"ARITH"`.
Each failure shows its number, what this ROM produced (`GOT`) and what the
stock ROM produced (`EXP`), and waits for a key.

`RUN"RECORD"` replaces the expected results with what the running ROM
produces. Only do that on a ROM you trust, and keep a copy of the disk
first.

## The tests

| Test | Covers |
|---|---|
| ARITH | number formatting, arithmetic, precedence, comparisons, `INT`/`FIX`, `AND`/`OR`/`NOT`, hex and octal, `HEX$`, `VAL` |
| MATHFN | `SIN` `COS` `TAN` `ATN` `EXP` `LOG` `SQR`, powers, `RND` from a fixed seed, `DEF FN` |
| STRINGS | `LEFT$` `RIGHT$` `MID$` (and the `MID$` statement), `INSTR`, `STRING$`, `CHR$`/`ASC`, comparisons, garbage collection |
| FLOW | `FOR`/`NEXT` corner cases, deep `GOSUB`, `ON GOTO`/`ON GOSUB`, `IF`/`ELSE`, `DATA`/`READ`/`RESTORE`, variable names, `PEEK`/`POKE`, `VARPTR`, `LPEEK`/`LPOKE`, `TIMER` |
| ERRORS | `ON ERR GOTO`, `ERNO` and `ERLIN` for about 30 deliberate errors |
| ARRAYS | one- and three-dimensional arrays, a shell sort, a string sort, a matrix product, default dimensions |
| USING | `PRINT USING` formats and plain `PRINT` layout, written to a file and read back |
| DISKIO | sequential files (`WRITE#`, `INPUT#`, `LINE INPUT#`), random files (`FIELD`, `LSET`, `RSET`, `PUT`, `GET`, `LOF`, `LOC`), `MKN$`/`CVN`, `RENAME`, `KILL`, `FREE` |
| TEXT | 32-column text, `PRINT @`, `TAB`, `CLS n`, semigraphics `SET`/`RESET`/`POINT`, and the 40- and 80-column screens with `LOCATE` and `ATTR` |
| GFX | Extended BASIC graphics: `LINE`, `CIRCLE`, `PAINT`, `DRAW`, `GET`/`PUT`, `PPOINT`, `PCOPY`, in `PMODE` 0, 1, 3 and 4 |
| HGFX | Super Extended BASIC graphics: `HLINE`, `HCIRCLE`, `HPAINT`, `HDRAW`, `HGET`/`HPUT`, `HPRINT`, `HSET`/`HPOINT`, in `HSCREEN` 1 to 4 |

TEXT, GFX and HGFX check screens by checksums of screen memory (the hi-res
screens through the MMU), so a failure says the picture differs, not how.
Look at the screen as it draws. In TEXT, a failure's own message lands on
the screen being checked, so only the first failure there counts.

Things a person has to judge, such as sound and the picture itself, are
outside these tests. For speed, the disk also carries both benchmarks,
`RUN"BENCH"` and Ahl's `RUN"AHL"` (see `bench/README.md`).

## Known differences

This ROM's bug fixes (see `BUGS.md`) change results the stock ROM gets
wrong. The tests avoid those cases: `tests/bugs.bas` covers them.

## How it works

Each program on the disk is its source here with `lib.bas` appended. The
library opens the test's `.EXP` file, checks or records each result, and
keeps the run's state in RAM at `&H7F00`-`&H7FFF`, above the `CLEAR` every
test does:

| Address | Holds |
|---|---|
| `&H7F00`-`&H7F01` | 165, 90 while `TEST` or `RECORD` runs |
| `&H7F02` | 1 when recording |
| `&H7F03` | the test the runner is on |
| `&H7F04`-`&H7F05` | 165, 90 for an automatic run: no prompts, and the summary ends with a jump to `&H7FF0` |
| `&H7F06` | 1 while the runner starts a test, so a test run by hand runs alone |
| `&H7F10`- | four bytes a test: passes and failures |
| `&H7F80`-`&H7F9F` | the checksum routine and its result |

## Rebuilding

    hwtest/build.sh                    # build, record on the stock ROM, check the stock ROM
    hwtest/build.sh check src/coco3-6309.rom -machine-cpu 6309

This needs toolshed's `decb` and the XRoar from the `gime-z` branch.
