# CoCo 3 BASIC for the 6309

`src/` builds a Color Computer 3 BASIC ROM for machines fitted with a Hitachi
6309. It is Color BASIC, Extended Color BASIC and Super Extended BASIC 2.0 in
one 32K image for the motherboard EPROM. Bring your own disk controller:
Disk BASIC, HDB-DOS and FujiNet's FujiDOS all plug in as usual.

It is a work in progress.

## Building

    cd src
    make

This needs [lwasm](http://lwtools.projects.l-w.ca). It writes
`coco3-6309.rom` (NTSC) and `coco3-6309p.rom` (PAL), each 32K.

## What is different

**Speed.** At power-on the ROM switches to the fastest speed the machine has:
turbo on a GIME-Z, otherwise double speed. It runs the 6309 in native mode.

It drops back to normal speed while the cassette motor is on and while it
prints or sends to the serial (bit-banger) port, which need normal-speed
timing.

Disk BASIC floppy access runs no faster than double speed, because it fails
at turbo even on the stock ROM.

`SPEED s[,n]` sets the speed and the CPU mode:

| Argument | Values |
|---|---|
| `s` | 0 normal, 1 double, 2 turbo; anything faster than the machine has gives its fastest |
| `n` | 1 native mode, 0 6809 emulation mode |

A 6309 division by zero gives `?/0 ERROR`. An illegal instruction gives
`?FC ERROR`.

**Faster BASIC.** Measured in an emulator at the same clock speed as the
stock ROM, BASIC runs about twice as fast. The speed-ups are:

- floating point multiply and add with 6309 instructions
- a quicker BREAK check before each statement
- a cache for variable lookups
- a cache for the line numbers of `GOTO`, `GOSUB` and `THEN`
- `TFM` text scrolling
- hi-res graphics: `HCLS` with stack blasting, solid lines and boxes a byte
  at a time, and `HGET` and `HPUT` a row at a time

Apart from the bug fixes, every result is bit for bit the same as the stock
ROM's. The tests check this.

| Test | Same clock as stock | At double speed, vs stock at normal | At turbo, vs stock at normal |
|---|---|---|---|
| GOTO | 2.01x | 4.0x | 6.5x |
| FOR | 1.98x | 4.0x | 6.3x |
| ARITH | 1.34x | 2.7x | 4.3x |
| GOSUB | 2.99x | 6.0x | 9.6x |
| STRING | 1.61x | 3.2x | 5.2x |
| MATHFN | 2.55x | 5.1x | 8.2x |
| ARRAY | 1.51x | 3.0x | 4.8x |
| VARS | 2.36x | 4.7x | 7.6x |
| PRINT32 | 1.47x | 3.0x | 4.7x |
| PRINT80 | 1.65x | 3.3x | 5.3x |
| LINE | 1.19x | 2.4x | 3.8x |
| PCLS | 1.27x | 2.5x | 4.1x |
| CIRCLE | 1.16x | 2.3x | 3.7x |
| PAINT | 1.19x | 2.4x | 3.8x |
| HCLS | 5.65x | 11.3x | 18.1x |
| HLINE | 1.85x | 3.7x | 5.9x |
| HBOX | 14.28x | 28.7x | 45.9x |
| HCIRCLE | 1.60x | 3.2x | 5.1x |
| HDRAW | 2.90x | 5.8x | 9.3x |
| HPAINT | 1.18x | 2.4x | 3.8x |
| HPUT | 2.69x | 5.4x | 8.7x |
| HGET | 2.96x | 5.9x | 9.5x |
| HPRINT | 1.23x | 2.5x | 4.0x |
| **Overall** | **2.01x** | **4.0x** | **6.5x** |

The figures are from `tests/bench.bas` (`tests/bench.sh`, `tests/compare.py`).
The overall figure is the geometric mean.

**Bug fixes.** See [BUGS.md](BUGS.md).

## Compatibility

- Disk ROMs and programs call into Color, Extended and Super Extended BASIC,
  sometimes into the middle of a routine, so every routine is at its stock
  address. CMOC-compiled programs, such as FujiNet's CONFIG, are one example:
  CMOC's `width()` calls $F643, inside `WIDTH`. Where a routine was rewritten,
  its stock address jumps to the new code at the end of the ROM.
  `tests/layout.sh` checks every label, and the addresses CMOC calls.
  (Version 1.0 moved Super Extended BASIC's routines, and FujiNet's CONFIG
  stopped with `?FC ERROR IN 110`. Fixed in 1.1.)
- HDB-DOS's DriveWire transfers are timed loops and fail in native mode and at
  turbo. `SPEED 1,0` (double speed, emulation mode) should suit it, but that is
  untested.
- Some new code runs in 6309 native mode. The floating point routines and the
  variable and line lookups use the W register without saving it, so
  machine code that keeps something in W must save it before calling them.
- The ROM uses parts of the constant RAM page that BASIC left free:

  | Address | Use |
  |---|---|
  | `$FE70`-`$FED1` | the variable and line caches |
  | `$FEE0`-`$FEEB` | speed and mode settings |

## Testing

`tests/all.sh` runs everything against the stock ROM's results. It covers:

- BASIC results and screens
- the bug fixes
- cassette and disk I/O at each speed
- the `SPEED` command
- floating point
- hi-res graphics and text
- the keyboard and BREAK
- variables
- line numbers

It needs an [XRoar](https://www.6809.org.uk/xroar/) built with GIME-Z
emulation and a few test-only registers. That build isn't published yet.

---

# Original README


## TRS-80 Color Computer ROM source code

This is a collection of 6809 assembly language sources (and the C source code for a 6809 assembler) which allow one to fully build all "rom" images for variations of the [TRS-80 Color Computer](http://en.wikipedia.org/wiki/TRS-80_Color_Computer).  The built rom images can be used with emulators such as [mame](http://www.mamedev.org) that can fully simulate a running TRS-80 Color Computer.

Most of this has been collected from internet sources.  Of particular note is the classic "Unravelled" series of [books](http://techheap.packetizer.com/computers/coco/unravelled_series/) which was the origin of most of the assembly code.


### Provided Files

| file         | description                              |                                                                      |
| ------------ | ---------------------------------------- | -------------------------------------------------------------------- |
| a09.c        | a 6809 assembler                         | slightly modified from the original found [here](http://www.hermannseib.com/english/opensource.htm) |
| Makefile     | instructions for building via make       | (just run "make" to build all rom version permutations)              |
| cocodefs.asm | symbol definitions for Color Computer    | (memory map and constants - used during assembly)                    |
| bas.asm      | assembly source for Color Basic          | (can build versions 1.0, 1.1, 1.2, 1.3, and 2.0)                     |
| extbas.asm   | assembly source for Exended Color Basic  | (can build versions 1.0, 1.1, and 2.0)                               |
| disk.asm     | assembly source for Disk Basic           | (can build versions 1.0 and 1.1)                                     |
| supbas.asm   | assembly source for Super Color Basic    | (can build version 2.0)                                              |
| non-standard-changes-for-asm6809.patch | ROM asm changes for [asm6809](https://www.6809.org.uk/asm6809/) assembler      | To build using the asm6809 assembler, apply patch and edit makefile |
| non-standard-changes-for-lwasm.patch   | ROM asm changes for [lwasm](http://lwtools.projects.l-w.ca) assembler          | To build using the lwasm assembler, apply patch and edit makefile   |
| non-standard-changes-for-mamou.patch   | ROM asm changes for [mamou](http://toolshed.sourceforge.net) assembler         | To build using the mamou assembler, apply patch and edit makefile   |
| non-standard-changes-for-vasm.patch    | ROM asm changes for [vasm](http://sun.hasenbraten.de/vasm/) oldstyle assembler | To build using the vasm assembler, apply patch and edit makefile    |
| README.md    | this README file                         | you are here.                                                        |


This was all put together under linux, but it should be straightforward enough to build everything on other platforms.  For windows, [msys2](http://www.mamedev.org/tools/), [cygwin](http://www.cygwin.com), or [wsl](http://www.microsoft.com/en-us/p/ubuntu/9nblggh4msv6) may be helpful.

When you run `make` the a09 assembler is compiled and is then used to build the rom files.  Afterwards, you should have all of the following files (named as specified for use with [mame](http://www.mamedev.org)).  The Makefile includes expected SHA-1 hashes for the roms and compares them all (via "sha1sum") after assembling to ensure they match bit-for-bit the original contents of the machine ROMs.


### Built Files

| file                 | description                              |                                                                      |
| -------------------- | ---------------------------------------- | -------------------------------------------------------------------- |
| bas10.rom            | Color Basic 1.0                          | $A000 to $BFFF in TRS-80 rom                                         |
| bas11.rom            | Color Basic 1.1                          | $A000 to $BFFF in TRS-80 rom                                         |
| bas12.rom            | Color Basic 1.2                          | $A000 to $BFFF in TRS-80 rom                                         |
| bas13.rom            | Color Basic 1.3                          | $A000 to $BFFF in TRS-80 rom                                         |
| bas20.rom            | Color Basic 2.0                          | $A000 to $BFFF in TRS-80 rom                                         |
| extbas10.rom         | Extended Color Basic 1.0                 | $8000 to $9FFF in TRS-80 rom                                         |
| extbas11.rom         | Extended Color Basic 1.1                 | $8000 to $9FFF in TRS-80 rom                                         |
| extbas20.rom         | Extended Color Basic 2.0                 | $8000 to $9FFF in TRS-80 rom                                         |
| disk10.rom           | Disk Basic 1.0                           | $C000 to $DFFF in TRS-80 rom                                         |
| disk11.rom           | Disk Basic 1.1                           | $C000 to $DFFF in TRS-80 rom                                         |
| supbas20.rom         | Super Basic 2.0                          | $C000 to $FFFF in TRS-80 rom                                         |
| supbas20p.rom        | Super Basic 2.0 (pal)                    | $C000 to $FFFF in TRS-80 rom                                         |
| coco3.rom            | Full Color Computer 3 ROM image          | (concatenation of extbas20.rom, bas20.rom, supbas20.rom)             |
| coco3p.rom           | Full Color Computer 3 (PAL) ROM image    | (concatenation of extbas20.rom, bas20.rom, supbas20p.rom)            |
| \*.lst               | assembly listings                        | full listings for each assembled rom (for information only)          |
| auto\_\*             | preprocessed files                       | (just used during assembly - you can delete them)                    |
| a09                  | the compiled 6809 assembler itself       |                                                                      |

Running `make clean` will remove all the built files.
