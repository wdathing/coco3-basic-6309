# Benchmark disk

`BENCH.DSK` runs on any CoCo 1, 2 or 3 with a disk system: `RUN"BENCH"`.
`mkdisk.sh` rebuilds it from `bench.bas` and `detect.asm`.

## What it reports

| Line | How it's found |
|---|---|
| ROM | this ROM: `PEEK(&HBD89)=69`, then the version. A stock CoCo 3: its reset vector. Otherwise Extended BASIC's banner |
| CPU | 6309 or 6809: `CLRD` clears B only on a 6309. Native or emulation: this ROM's mode byte (`$FEE6`) |
| clock | loops of a 15-cycle loop in one video field, run in emulation mode (`EXEC` uses it) |
| video | scan lines in one field: 262 NTSC, 312 PAL |
| RAM | CoCo 3: 512K if RAM blocks `$00` and `$30` differ |
| DOS | the name after `AUTOEXECBAS` in `$C000`-`$DFFF` (HDB-DOS, FujiDOS), else the Disk BASIC version |
| I/O | Becker port, serial DriveWire and FujiNet from the DOS name. CoCo SDC from its flash registers (not probed with a Becker port, which shares `$FF42`). WD17xx floppy controller from its track register |

Then 21 tests, timed with `TIMER`, each against a stock CoCo 3 at normal
speed (XRoar). The screen shows them, and each run is appended to
`RESULTS.TXT` on the disk as 64-byte lines, under the label you type.

`HCLS` and `HPAINT` aren't timed: they run with interrupts off, which
stops `TIMER`, on the stock ROM as well. Times are in 1/60 s steps, so
results under a second at turbo are only good to a few percent.

## Ahl's benchmark

`RUN"AHL"` runs David Ahl's simple benchmark from Creative Computing
(November 1983) as published, with a timer added. It prints the accuracy
and randomness figures, then the time. On a CoCo, `RND(0)` is the right
call, as the listing uses, because Color BASIC's `RND(1)` is always 1. The
time assumes 60 Hz: on a PAL machine, multiply it by 1.2.

In XRoar, both ROMs print accuracy 5.96284867E-04 and randomness 7.3876276,
so the two are bit for bit the same. The times:

| ROM and speed | Seconds | vs stock at normal speed |
|---|---|---|
| Stock CoCo 3, normal | 140.7 | 1x |
| Stock CoCo 3, double | 70.1 | 2.0x |
| Stock CoCo 3, GIME-Z turbo | 43.8 | 3.2x |
| 6309 BASIC, normal | 54.4 | 2.6x |
| 6309 BASIC, double | 27.0 | 5.2x |
| 6309 BASIC, GIME-Z turbo | 16.8 | 8.4x |

## Automatic runs

`POKE&H7E80,65` before `RUN"BENCH"` skips the label prompt and the key
pauses, and ends with a jump to `$7FF0`. `runbench.sh [ROM] [xroar options]`
uses this in XRoar and prints the screens and `RESULTS.TXT`.
`RUN"AHL"` after the same `POKE` ends with that jump too.
