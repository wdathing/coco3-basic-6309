# Testing on real hardware

Everything so far has been tested in XRoar only. This list says what to try on
a real CoCo 3 with a 6309 and what each result means. Note what fails and the
values from step 2, then pass them back.

## 1. The EPROM

`src/coco3-6309.rom` (NTSC) or `src/coco3-6309p.rom` (PAL) is the whole
32K for the motherboard ROM socket (27C256, or a One ROM). Run `make -C src`
first if you have changed anything.

## 2. Power on with no cartridge

The usual Super Extended BASIC banner and `OK`. Then:

```
PRINT PEEK(&HFEE1);PEEK(&HFEE4);PEEK(&HFEE5)
```

| Value | Expected |
|---|---|
| first: fastest speed found | `1` on a stock GIME, `2` on a GIME-Z |
| second: speed in use | the same as the first |
| third: native mode | `1` |

If the first number is wrong, the power-on speed check is misreading this
machine.

Also try a warm reset (the reset button: the program in memory stays) and a
cold one (Ctrl-Alt-Reset).

## 3. Speed and mode

```
10 T=TIMER:FOR I=1 TO 2000:NEXT:PRINT TIMER-T
```

Run it after each of `SPEED 0,0`, `SPEED 1,0`, `SPEED 1,1` and `SPEED 2,1`
(on a GIME-Z). Each step down that list should print a smaller number.
`SPEED 2` on a stock GIME acts as `SPEED 1`.

`SOUND 100,60` should last a second at every speed. `PLAY "CDEFGAB"` should
sound the same at every speed.

## 4. Cassette and printer

These drop to normal speed while they run, then go back:

- `CSAVE` and `CLOAD` a short program.
- `LLIST` to a serial printer, or a terminal on the bit-banger port at 600 baud.

## 5. Disk cartridges

Try each one you have, at the power-on speed:

| Cartridge | Try |
|---|---|
| Disk BASIC (floppy) | `DIR`, `SAVE`/`LOAD`, `OPEN`/`WRITE#`/`INPUT#`, `BACKUP`, `DSKINI` (it hangs in XRoar, even on the stock ROM) |
| HDB-DOS, serial port (`hdbdw3cc3`) | `DIR`, `SAVE`/`LOAD` on a DriveWire server. Disk I/O drops to double speed and emulation mode, so its serial timing should hold |
| FujiDOS, serial port | as HDB-DOS, plus `TIME$`, `IP$` and `CONFIG`. FujiDOS's own commands are not slowed down yet: if they fail and disk I/O works, that is why |
| FujiDOS or HDB-DOS, Becker port | as above (this worked in XRoar) |

After disk I/O, `PRINT PEEK(&HFEE4);PEEK(&HFEE5)` should show the power-on
values again.

## 6. Graphics

```
HSCREEN 2:HCLS 1:HCIRCLE(160,96),80,3:HPAINT(160,96),4,3:HLINE(0,0)-(319,191),PSET,BF
```

Then `HGET`/`HPUT` and `HPRINT`, and `PCLS`/`CIRCLE`/`PAINT` on `PMODE 4`. Look
for garbage or wrong colors.

## 7. Programs you use

A few of your own BASIC programs, and something that pokes the MMU or uses
512K. Programs that use RAM block `$37` (some RAM disks, `LPOKE` to
`&H6E000`-`&H6FFFF`) clash with this ROM's code bank. BASIC then
crashes the next time it reads a number.
