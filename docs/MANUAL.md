# Enhanced 6309 BASIC for the CoCo 3: manual

Version 1.7.

This ROM is the Color Computer 3's BASIC, rebuilt for the Hitachi 6309: Color
BASIC, Extended Color BASIC and Super Extended Color BASIC in one 32K image,
for the motherboard ROM socket. Programs run about twice as fast at the same
clock speed, and up to seven times as fast on a GIME-Z at turbo. It also adds
a full screen editor and fixes several bugs in the stock ROM.

Everything else is the BASIC you know. This manual covers only what is new or
different; for the language itself, use Tandy's *Color Computer 3 Extended
BASIC* manual. For a one-page summary, see [CHEATSHEET.md](CHEATSHEET.md).

## Contents

1. [What you need](#1-what-you-need)
2. [Installing](#2-installing)
3. [Speed](#3-speed)
4. [The full screen editor](#4-the-full-screen-editor)
5. [Disk systems](#5-disk-systems)
6. [Running programs](#6-running-programs)
7. [Bugs fixed](#7-bugs-fixed)
8. [Troubleshooting](#8-troubleshooting)
9. [For machine-code programmers](#9-for-machine-code-programmers)
10. [Reference](#10-reference)

## 1. What you need

- **A CoCo 3 with a Hitachi 6309 CPU.** The ROM uses 6309 instructions from
  the first moment. On a 6809 it crashes at power-on.
- **128K or 512K of RAM.** Both work.
- **Any GIME.** On a GIME-Z the ROM also uses the turbo speed.
- **A disk system, if you want one.** This ROM has no disk code of its own.
  Plug in a Disk BASIC controller, HDB-DOS or FujiNet's FujiDOS as usual.
  See [section 5](#5-disk-systems).

## 2. Installing

There are two images, built by `make` in the `src` folder:

| File | For |
|---|---|
| `coco3-6309.rom` | NTSC machines (North America) |
| `coco3-6309p.rom` | PAL machines |

Each is the whole 32K for the motherboard ROM socket. Burn it to a 27C256
EPROM, or load it into a One ROM or another ROM emulator, in place of the
stock CoCo 3 ROM.

**To check that it's running,** look at the power-on banner. Its last line is:

```
ENHANCED FOR THE 6309 V1.7
```

A program can check too. `PEEK(&HBD89)` is 69 (the letter E) on this ROM and
70 on the stock ROM. The next two bytes are the version:

```
10 IF PEEK(&HBD89)=69 THEN PRINT "ENHANCED V";PEEK(&HBD8A);".";PEEK(&HBD8B)
```

## 3. Speed

### At power-on

BASIC starts at the fastest speed the machine has, with the 6309 in native
mode (its faster mode):

| GIME | Power-on speed |
|---|---|
| GIME-Z | turbo, about 2.86 MHz |
| any other | double speed, 1.79 MHz |

The stock ROM runs at normal speed, 0.89 MHz, with the CPU acting as a 6809.

### The SPEED command

`SPEED s[,n]` sets the speed and the CPU mode.

| Argument | Value | Meaning |
|---|---|---|
| `s` | `0` | normal speed, 0.89 MHz |
| | `1` | double speed, 1.79 MHz |
| | `2` | turbo on a GIME-Z; double speed on any other GIME |
| `n` | `1` | 6309 native mode (faster) |
| | `0` | 6809 emulation mode |

Leave out `n` to keep the current mode. A value of `s` over 2, or of `n`
over 1, gives `?FC ERROR`.

```
SPEED 0,0     ' normal speed, emulation mode: as close to a stock CoCo 3 as it gets
SPEED 1       ' double speed, mode unchanged
SPEED 2,1     ' as fast as it goes
```

`SPEED` works in a program line too, so a program can slow down for a
timing-critical part and speed up again after it.

### When it slows down by itself

Some things only work at their original speed. While they run, the ROM drops
the speed, then goes back to your setting when they finish:

| While | Runs at |
|---|---|
| the cassette motor is on (`CLOAD`, `CSAVE`, `MOTOR ON`, ...) | normal speed |
| printing or sending on the serial port (`LLIST`, `PRINT #-2`) | normal speed |
| `SOUND` and `PLAY` | normal speed, so pitch and tempo are right |
| disk I/O, `DSKINI`, `BACKUP` | at most double speed, emulation mode |
| `DOS` (booting OS-9) | your speed, emulation mode |
| machine code: `EXEC`, `LOADM` and `RUNM` programs, `USR` | at most double speed, emulation mode |

### How much faster

Measured in an emulator, against a stock CoCo 3 at normal speed:

| Kind of program | Same clock as stock | At turbo |
|---|---|---|
| loops, `GOTO`, `GOSUB`, variables | 2x - 3x | 6x - 10x |
| arithmetic, strings, arrays | 1.5x - 1.7x | 5x |
| math functions (`SIN`, `SQR`, ...) | 2.6x | 8x |
| `PRINT`, Extended BASIC graphics | 1.2x - 1.7x | 4x - 5x |
| `HLINE`, `HPUT`, `HGET`, `HDRAW` | 2x - 3.3x | 6x - 11x |
| `HCLS` | 5x | 17x |
| filled boxes (`HLINE ...,BF`) | 14x | 46x |
| **overall** | **2.1x** | **6.7x** |

Where the speed comes from:

- floating point multiply and add with 6309 instructions;
- a cache for variable lookups;
- a cache for the line numbers of `GOTO`, `GOSUB` and `THEN`;
- a quicker BREAK check before each statement;
- faster text scrolling;
- hi-res graphics that work a byte or a row at a time, not a pixel at a time.

**Results don't change.** Apart from the bug fixes in
[section 7](#7-bugs-fixed), every result is bit for bit the same as on the
stock ROM, including the last digit of every floating point number.

### Speed status

These `PEEK`s show the current settings:

| `PEEK` | Value |
|---|---|
| `&HFEE0` | speed asked for: 0, 1 or 2 |
| `&HFEE1` | fastest speed this machine has: 1, or 2 on a GIME-Z |
| `&HFEE4` | speed in use now |
| `&HFEE5` | native mode asked for: 0 or 1 |
| `&HFEE6` | native mode in use now: 0 or 1 |

For example, `PRINT PEEK(&HFEE1)` prints 2 on a GIME-Z.

## 4. The full screen editor

At the OK prompt, and whenever a program waits in `INPUT` or `LINE INPUT`,
you can move the cursor anywhere on the screen, change what is there, and
enter it. It works on the 32, 40 and 80 column screens.

### Starting

Hold CTRL and press an arrow key. This puts the editor in **screen mode**, and
the cursor moves freely. Until you do, the keyboard works exactly as on the
stock ROM.

### Keys in screen mode

| Keys | What they do |
|---|---|
| CTRL + any arrow | Move the cursor |
| ← or → | Move the cursor, without erasing anything |
| SHIFT + ← | Go to the start of the row |
| letters, digits, symbols | Type over the character under the cursor |
| CTRL + I | Insert a space at the cursor, pushing the rest of the line right |
| CTRL + D | Delete the character at the cursor, pulling the rest of the line left |
| ENTER | Enter the line under the cursor, as if you had typed it |
| BREAK, CLEAR | Leave screen mode, then do what they always do |

↑ and ↓ move the cursor only with CTRL held: ↑ alone still types `^`, and ↓
alone does nothing.

### Editing a program line

1. `LIST` the line, or the part of the program it is in.
2. Hold CTRL and press ↑ until the cursor is on the line.
3. Move along it with → and ←, and type over what you want to change.
4. Press ENTER. BASIC stores the line, just as if you had typed it in full.

To **insert** text, put the cursor where it goes, press CTRL + I once for each
character, then type it. To **remove** text, press CTRL + D once for each
character.

Changing the line number and pressing ENTER stores a copy of the line under
the new number; the old line stays.

### What ENTER takes

- The whole line the cursor is on, without the blanks at its end.
- A long line that wraps onto the next rows, taken as one line. Rows are
  joined when a row runs to the last column.
- On the row where an `INPUT` prompt is, only the text after the prompt.

When ENTER takes the line, screen mode ends.

### Things to know

- Two rows that both happen to end in the last column are joined into one
  line, because the editor can't tell them apart from a wrapped line.
- If the line already reaches the last column of its last row, CTRL + I first
  opens a blank row below it, so nothing is pushed off the end.
- Pressing CTRL alone no longer types `=`. On the stock ROM it does.
- With HDB-DOS, start screen mode with CTRL + ↑ or CTRL + ←. See
  [HDB-DOS and FlexiKey](#hdb-dos-and-flexikey).

## 5. Disk systems

This ROM works with Disk BASIC (the Tandy floppy controller), HDB-DOS and
FujiNet's FujiDOS, plugged into the cartridge port or served by a ROM
emulator. They need no changes.

### Speed during disk I/O

Disk I/O runs at double speed at most, in emulation mode, then the speed goes
back to your setting:

- Disk BASIC's floppy code fails at turbo, even on the stock ROM.
- HDB-DOS's and FujiDOS's DriveWire code times the serial port with
  instruction loops written for a 6809.

FujiDOS's own FujiNet commands (`TIME$`, `IP$` and others) are not slowed
down yet. If those fail while `DIR`, `LOAD` and `SAVE` work, that is the
likely reason; try `SPEED 1,0` first.

### HDB-DOS and FlexiKey

Most HDB-DOS builds include FlexiKey, a 1984 line-recall utility. With it, →
at the OK prompt recalls the last line you entered, one character at a time,
and ↓ skips one of those characters.

FlexiKey reads CTRL + → and CTRL + ↓ before the screen editor does, so with
HDB-DOS start screen mode with **CTRL + ↑** or **CTRL + ←**. Once you are in
screen mode, every arrow moves the cursor. Outside screen mode, FlexiKey
works as before.

## 6. Running programs

Nearly every BASIC program runs unchanged, only faster.

**Programs that run too fast.** Games and demos that use `FOR` loops for
timing will run faster. Type `SPEED 0,0` before running them. That gives the
stock clock speed and CPU mode, although BASIC's own speed-ups still apply,
so a busy loop is still about twice as fast as on the stock ROM.

**Machine-code programs** started with `EXEC`, `LOADM`, `RUNM` or `USR` run
at double speed at most, in emulation mode, the same as on a stock CoCo 3
running at double speed. Programs that time their I/O with instructions keep
working: FujiNet's CONFIG, for example, hangs the FujiNet at turbo. A program
written for normal speed may still be too fast at double speed; type
`SPEED 0,0` first.

**Programs that use RAM block `&H37`** clash with this ROM. Block `&H37`,
physical memory `&H6E000`-`&H6FFFF`, holds part of the ROM's code. A program
or RAM disk that writes there crashes BASIC the next time it reads a number.
Power off and on to recover. If a RAM disk lets you choose which blocks it
uses, leave out block `&H37`.

**Programs that poke Spectral's ROM fixes** (for example to `&HE649`) still
work. The ROM keeps the stock bytes they check, and already has the fixes.

## 7. Bugs fixed

These bugs in the stock ROM are fixed. Most come from Spectral Associates'
*Super Extended Basic Unravelled II*.

| Command | Stock ROM | This ROM |
|---|---|---|
| `PALETTE RGB`, `PALETTE CMP` | sets 15 palette registers; register 15 keeps whatever it had | sets all 16 |
| `HPUT ...,NOT` | inverts the screen under the rectangle and ignores the buffer | puts the inverted buffer |
| `HDRAW` moves of -256 or more, such as `"BM-320,+0"` | moves the wrong way | moves correctly |
| `ERLIN` for an error in a line above 32767 | a negative number | the line number; 65535 in direct mode, where it was -1 |

These known bugs are **not** fixed, because fixing them would break existing
programs or needs a larger redesign:

- `LIST` hangs on a line holding a Disk BASIC command when no disk system is
  fitted.
- Mixing Extended BASIC and Super Extended BASIC graphics commands (`LINE`
  after `HLINE`) can corrupt a program, because both use the same memory for
  their variables.

## 8. Troubleshooting

| Problem | What to do |
|---|---|
| Nothing on the screen at power-on | Check the CPU is a 6309; the ROM crashes on a 6809. Check you used the NTSC or PAL image that matches the machine |
| A game or demo runs too fast | `SPEED 0,0` before running it |
| A machine-code program hangs or misbehaves | `SPEED 0,0` first. If it still fails, it may use RAM block `&H37` (see [section 6](#6-running-programs)) |
| BASIC crashes after a RAM disk or a memory test was used | It wrote to block `&H37`. Power off and on |
| A FujiNet command fails while disk access works | `SPEED 1,0`, then try again (see [section 5](#5-disk-systems)) |
| With HDB-DOS, CTRL + → types characters of an earlier line | That is FlexiKey. Start screen mode with CTRL + ↑ or CTRL + ← |
| Pressing CTRL alone doesn't type `=` | This ROM uses CTRL for the screen editor. Type `=` with SHIFT + - |
| `?/0 ERROR` from a machine-code program | The program divided by zero with a 6309 divide instruction |
| `?FC ERROR` from a machine-code program | The program ran an illegal instruction (the 6309 traps these; a 6809 doesn't) |

## 9. For machine-code programmers

**Entry points.** Every documented routine, and every routine that disk ROMs
and compilers are known to call, is at its stock address. Where a routine was
rewritten, its stock address jumps to the new code. CMOC-compiled programs,
such as FujiNet's CONFIG, call into the middle of `WIDTH`, and work.

**The W register.** BASIC runs in 6309 native mode. The floating point
routines and the variable and line lookups change W (E and F) without saving
it, so save W before calling them if you keep something there.

**CPU mode and speed.** `EXEC` and `USR` code is entered in emulation mode at
double speed at most, and the previous mode and speed come back when it
returns to BASIC. Code that switches to native mode itself must switch back
before it returns.

**Interrupt handlers.** In native mode the 6309 also stacks E and F on an
interrupt, so the frame is two bytes longer than a 6809's. Handlers reached
through BASIC's RAM vectors (`&H10C` IRQ, `&H109` NMI) get a copy of the frame
laid out as on a 6809, so code that reads or changes the saved registers
(`LDS 7,S`, `STX 10,S`) works. A changed return address is kept; other
changed registers are not. A handler installed at `&HFEF7` itself sees the
native frame.

**New errors.** Two 6309 traps report as BASIC errors: a division by zero
gives `?/0 ERROR`, and an illegal instruction gives `?FC ERROR`.

**Memory this ROM uses** that the stock ROM left free:

| Address | Use |
|---|---|
| RAM block `&H37` (`&H6E000`-`&H6FFFF`) | the ROM's code bank |
| `&HFE69`-`&HFE6A` | the code bank's return address |
| `&HFE70`-`&HFEDC` | the variable and line caches, and the code bank's exit |
| `&HFEE0`-`&HFEEC` | speed, mode and screen editor settings |

The `&HFE` page is the CoCo 3's constant RAM page, the same in every MMU
task. Code that keeps its own data there must avoid these bytes.

**The line input.** The screen editor sits between BASIC's line input and the
console-in hook (`RVEC4`, `&H16A`). Outside screen mode every key goes through
the hook as before. In screen mode the editor reads the keyboard directly, so
a console-in hook doesn't see those keys.

## 10. Reference

### Version history

| Version | What changed |
|---|---|
| 1.0 | The first release: speed, native mode, the `SPEED` command, the bug fixes |
| 1.1 | Super Extended BASIC's routines back at their stock addresses (FujiNet's CONFIG ran into `?FC ERROR`) |
| 1.2 | Machine code runs at double speed at most, in emulation mode |
| 1.3 | Decimal numbers read correctly on a real 6309 (`PRINT 3000` printed 0) |
| 1.4 | Programs with their own copy of stock `PLAY` (Burger Time's music) no longer crash |
| 1.5 | `PALETTE` keeps the stock byte that BASIC PAC-MAN checks |
| 1.6 | The full screen editor |
| 1.7 | The screen editor works with HDB-DOS's FlexiKey |

### Benchmark disk

`BENCH.DSK`, in the `bench` folder, runs on any CoCo with a disk system:
`RUN"BENCH"`. It identifies the ROM, CPU, speed, disk system and hardware,
times 21 tests against a stock CoCo 3, and adds each run's results to
`RESULTS.TXT` on the disk.

### Source and bug reports

The source, the tests and the full list of bugs are in this repository. See
[BUGS.md](../BUGS.md) for every bug fixed, in the stock ROM and in this one.
