# CoCo 3 BASIC for the 6309

`src/` builds a Color Computer 3 BASIC ROM for machines fitted with a Hitachi
6309. It is Color BASIC, Extended Color BASIC and Super Extended BASIC 2.0 in
one 32K image for the motherboard EPROM. Bring your own disk controller:
Disk BASIC, HDB-DOS and FujiNet's FujiDOS all plug in as usual.

The current version is 1.7. It is a work in progress.

To keep the stock ROM and choose between them at power-on, put both on a
[One ROM](https://onerom.org) and boot through
[coco-grub](https://github.com/wdathing/coco-grub), a boot menu that can also
pair this ROM with HDB-DOS or FujiDOS over a FujiNet.

## Building

    cd src
    make

This needs [lwasm](http://lwtools.projects.l-w.ca). It writes
`coco3-6309.rom` (NTSC) and `coco3-6309p.rom` (PAL), each 32K.

## What is different

For users: the [manual](docs/MANUAL.md), and a one-page [cheat sheet](docs/CHEATSHEET.md).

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
| GOTO | 2.43x | 4.9x | 7.8x |
| FOR | 1.99x | 4.0x | 6.3x |
| ARITH | 1.46x | 2.9x | 4.7x |
| GOSUB | 2.99x | 6.0x | 9.6x |
| STRING | 1.71x | 3.4x | 5.5x |
| MATHFN | 2.61x | 5.2x | 8.4x |
| ARRAY | 1.51x | 3.0x | 4.9x |
| VARS | 2.41x | 4.8x | 7.8x |
| PRINT32 | 1.48x | 3.0x | 4.8x |
| PRINT80 | 1.65x | 3.3x | 5.3x |
| LINE | 1.26x | 2.5x | 4.1x |
| PCLS | 1.27x | 2.6x | 4.1x |
| CIRCLE | 1.19x | 2.4x | 3.8x |
| PAINT | 1.19x | 2.4x | 3.8x |
| HCLS | 5.19x | 10.4x | 16.6x |
| HLINE | 1.92x | 3.9x | 6.2x |
| HBOX | 14.33x | 28.8x | 46.1x |
| HCIRCLE | 1.62x | 3.3x | 5.2x |
| HDRAW | 3.07x | 6.2x | 9.9x |
| HPAINT | 1.18x | 2.4x | 3.8x |
| HPUT | 2.98x | 6.0x | 9.6x |
| HGET | 3.31x | 6.6x | 10.7x |
| HPRINT | 1.27x | 2.6x | 4.1x |
| **Overall** | **2.08x** | **4.2x** | **6.7x** |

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
- Disk I/O runs at double speed at most, in 6309 emulation mode, under Disk
  BASIC, HDB-DOS and FujiDOS. HDB-DOS's DriveWire routines are timed loops, and
  Disk BASIC's floppy code fails at turbo even on the stock ROM. FujiDOS's own
  FujiNet commands are not slowed down yet.
- Machine code started with `EXEC` (so `LOADM` and `RUNM` programs too) or
  `USR` runs at double speed at most, in 6309 emulation mode, as it would on
  the stock ROM. Its I/O may be timed with instructions: FujiNet's CONFIG,
  talking to the FujiNet cartridge at turbo, left the FujiNet hung (1.1).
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

### On a real CoCo 3

Two disks check the ROM on a real CoCo 3, under Disk BASIC, HDB-DOS or
FujiDOS. First check that this ROM is running: the last line of the
power-on banner is `ENHANCED FOR THE 6309 V1.7`.

**Speed: `bench/BENCH.DSK`, `RUN"BENCH"`.** It reports the ROM, the CPU and
its mode, the clock, the RAM and the DOS. Then it times 21 of the tests in
the table above, and shows each against a stock CoCo 3 at normal speed. So
compare its figures with the table's last two columns: about 4.2x overall at
double speed, and about 6.7x at turbo on a GIME-Z. Those figures come from
XRoar, so a real machine may differ somewhat. Times are in 1/60 s steps, so
short tests at turbo are only good to a few percent. Each run is appended to
`RESULTS.TXT` on the disk. The disk also carries Ahl's benchmark from
Creative Computing, `RUN"AHL"`, which runs about 2.6x faster than on a
stock ROM at the same clock. See [bench/README.md](bench/README.md).

**Correctness: `hwtest/HWTEST.DSK`, `RUN"TEST"`.** It runs 11 programs, about
500 checks, covering arithmetic, maths functions, strings, program flow,
errors, arrays, `PRINT USING`, disk files, text screens and both kinds of
graphics. It compares every result with the stock ROM's, and should end with
`ALL PASSED`. The summary is also written to `TESTLOG.TXT` on the disk.
`RUN"FLOW"` and the like run one test alone and show each failure. The disk
carries both benchmarks as well. See [hwtest/README.md](hwtest/README.md).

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
