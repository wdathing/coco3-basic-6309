# Enhanced 6309 BASIC for the CoCo 3: cheat sheet

Version 1.7. Everything in stock CoCo 3 BASIC works as before. This sheet
covers only what is new or different.

## Is it running?

At power-on the banner ends with `ENHANCED FOR THE 6309 V1.7`.

From a program:

```
10 IF PEEK(&HBD89)=69 THEN PRINT "ENHANCED V";PEEK(&HBD8A);".";PEEK(&HBD8B)
```

`PEEK(&HBD89)` is 69 (`E`) on this ROM and 70 on the stock ROM.

## Speed

At power-on BASIC runs at the fastest speed the machine has, in 6309 native
mode:

| GIME | Power-on speed |
|---|---|
| GIME-Z | turbo, about 2.86 MHz |
| any other | double, 1.79 MHz |

### `SPEED s[,n]`

| | | |
|---|---|---|
| `s` | `0` | normal, 0.89 MHz |
| | `1` | double, 1.79 MHz |
| | `2` | turbo (GIME-Z); on another GIME, double |
| `n` | `1` | 6309 native mode (faster) |
| | `0` | 6809 emulation mode |

Leave out `n` to keep the mode. `s` over 2 or `n` over 1 gives `?FC ERROR`.

```
SPEED 0,0     ' run like a stock CoCo 3
SPEED 2,1     ' as fast as it goes
```

### What slows down by itself

Each of these goes back to your `SPEED` when it finishes:

| While | Runs at |
|---|---|
| the cassette motor is on (`CLOAD`, `CSAVE`, `MOTOR ON`, ...) | normal speed |
| printing or sending on the serial port (`LLIST`, `PRINT #-2`) | normal speed |
| `SOUND`, `PLAY` | normal speed, so the pitch and tempo are right |
| disk I/O, `DSKINI`, `BACKUP` (Disk BASIC, HDB-DOS, FujiDOS) | at most double speed, emulation mode |
| `DOS` (booting OS-9) | your speed, emulation mode |
| machine code: `EXEC`, `LOADM` and `RUNM` programs, `USR` | at most double speed, emulation mode |

### Status PEEKs

| `PEEK` | Value |
|---|---|
| `&HFEE0` | speed asked for: 0, 1, 2 |
| `&HFEE1` | fastest speed this machine has |
| `&HFEE4` | speed in use now |
| `&HFEE5` | native mode asked for: 0, 1 |
| `&HFEE6` | native mode in use now: 0, 1 |

## How much faster

Measured in an emulator. Overall, BASIC is about 2x faster than the stock ROM
at the same clock speed. On a GIME-Z at turbo it is about 6.7x faster than a
stock CoCo 3:

| Kind of program | At turbo, vs a stock CoCo 3 |
|---|---|
| loops, `GOTO`, `GOSUB`, variables | 6x - 10x |
| arithmetic, strings, arrays | 5x |
| math functions (`SIN`, `SQR`, ...) | 8x |
| `PRINT`, Extended BASIC graphics | 4x - 5x |
| `HLINE`, `HPUT`, `HGET`, `HDRAW` | 6x - 11x |
| `HCLS` | 17x |
| filled boxes (`HLINE ...,BF`) | 46x |

Results are bit for bit the same as the stock ROM's, apart from the bug fixes
below.

## Full screen editor

At the OK prompt, and whenever a program waits in `INPUT` or `LINE INPUT`,
you can edit anything on the screen. It works on the 32, 40 and 80 column
screens.

**To start:** hold CTRL and press an arrow key. This puts you in screen mode,
and the cursor moves freely over the screen.

**In screen mode:**

| Keys | What they do |
|---|---|
| CTRL + any arrow | Move the cursor |
| ← or → | Move the cursor (nothing is erased) |
| SHIFT + ← | Go to the start of the row |
| Letters, digits, symbols | Type over the character under the cursor |
| CTRL + I | Insert a space at the cursor |
| CTRL + D | Delete the character at the cursor |
| ENTER | Enter the line under the cursor, as if you had typed it |
| BREAK, CLEAR | Leave screen mode, then work as usual |

↑ without CTRL still types `^`, and ↓ alone does nothing.

**Example:** `LIST` the program. Move to a line with CTRL+↑. Fix the line by
typing over it, then press ENTER. BASIC stores the line, just as if you had
typed it.

**What ENTER takes:**

- The whole line under the cursor, without the blanks at its end.
- A long line that wraps onto the next rows is taken as one line, when the
  rows run to the last column.
- On the row where an `INPUT` prompt is, it starts after the prompt.

**Things to know:**

- Two rows that both happen to end in the last column are joined into one
  line, because ENTER can't tell them apart from a wrapped line.
- If the line already reaches the last column of its last row, CTRL + I
  first opens a blank row below it, so nothing is pushed off the line.
- Pressing CTRL alone no longer types `=` into the line. On the stock ROM it
  does.
- With HDB-DOS, start screen mode with CTRL+↑ or CTRL+←. HDB-DOS includes
  FlexiKey, which uses → to recall the last line you typed, one character at a
  time, and uses ↓ to skip one of those characters. Until you are in screen
  mode, FlexiKey gets CTRL+→ and CTRL+↓ first. Once you are in screen mode,
  every arrow moves the cursor. Outside screen mode, FlexiKey works as before.

## New error messages

| Error | When |
|---|---|
| `?/0 ERROR` | division by zero in 6309 machine code |
| `?FC ERROR` | an illegal instruction in 6309 machine code |

## Bugs fixed

| Command | Stock ROM | This ROM |
|---|---|---|
| `PALETTE RGB`, `PALETTE CMP` | leave palette register 15 unchanged | set all 16 |
| `HPUT ...,NOT` | inverts the screen, ignoring the buffer | puts the inverted buffer |
| `HDRAW "BM-320,+0"` (relative moves of -256 or more) | moves the wrong way | moves correctly |
| `ERLIN` in a line above 32767 | negative | the line number; 65535 in direct mode (was -1) |

## Good to know

- **Machine-code programs** run at double speed at most, as on the stock ROM,
  so their I/O timing holds (FujiNet's CONFIG hangs the FujiNet at turbo). A
  program written for normal speed may still run too fast: type `SPEED 0,0`
  first.
- **`TIMER` stops during `HCLS` and `HPAINT`.** They run with interrupts off.
  The stock ROM does this too.
- **RAM block `$37` is used by this ROM** (physical `&H6E000`-`&H6FFFF`).
  A program or RAM disk that writes there crashes BASIC the next time it reads
  a number. Power off and on to recover.
- **The constant RAM page.** This ROM uses `&HFE69`-`&HFE6A`,
  `&HFE70`-`&HFEDC` and `&HFEE0`-`&HFEEC`, which the stock ROM left free.
- **For machine code programmers:** routines called by address are at their
  stock addresses. The floating point routines and the variable and line
  lookups change the 6309's W register (E and F), so save it before calling
  them.
- **Interrupt handlers see a 6809 stack frame.** BASIC runs in native mode,
  where the 6309 also stacks E and F. Handlers reached through the RAM vectors
  (`&H10C` IRQ, `&H109` NMI) get a copy laid out as on a 6809, so code that
  reads the saved registers (`LDS 7,S`, `STX 10,S`) works. A changed return
  address is kept; other changed registers are not. A handler installed at
  `&HFEF7` itself sees the native frame.

## Test and benchmark disks

| Disk | Run | What it does |
|---|---|---|
| `BENCH.DSK` | `RUN"BENCH"` | identifies the ROM, CPU, speed, DOS and disk hardware, times 21 tests, and adds the results to `RESULTS.TXT` |
| `HWTEST.DSK` | `RUN"TEST"` | checks this ROM's results against the stock ROM's: PASS or FAIL for each test, and a summary in `TESTLOG.TXT` |
