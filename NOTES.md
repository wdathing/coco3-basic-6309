# Notes: open questions and next steps

Status as of 2026-12-05.

## Decisions needed

1. **Room for more code: decided, block `$37` is a code bank.** The boot
   copies the ROM's `$C000`-`$DFFF` half into block `$37`. A gate maps it in
   at `$C000` of task 0 with interrupts off, because Disk BASIC's IRQ handler
   (`$D7BC`) lives in the block it swaps out. The gates are in dead Color BASIC
   bytes: `BNK.NUM` (in) and `BNK.OUT` (out, to the address in `BNK.RT`,
   `$FE69`). Bank code must call nothing in `$C000`-`$DFFF` and must stay
   short, since interrupts wait while it runs. A program that writes to block
   `$37` will crash BASIC: this is documented, not checked.

   First user: numeric constants (`BNUM`), 1.04x overall, GOTO 1.20x, ARITH
   1.09x.

2. **HDB-DOS and DriveWire.** HDB-DOS's DriveWire routines are timed loops for
   a 6809 at double speed. They fail in native mode and at turbo. Disk BASIC's
   `DSKCON` is already wrapped to run at double speed at most. HDB-DOS could
   get the same treatment (double speed and emulation mode during its I/O),
   but that needs a reliable way to recognize HDB-DOS and its entry points,
   and an HDB-DOS image to test with.

3. **FujiDOS 6309 build.** Not started. `wdathing/fujidos-coco` is a fork of a
   public repository, so I have not pushed anything there.

## Known issues

- Floppy I/O runs at double speed at most. Disk BASIC fails at turbo even
  on the stock ROM.
- `DSKINI` hangs in XRoar, on the stock ROM as well. The disk test uses a
  preformatted image. Check this on real hardware.
- Everything is tested in XRoar only. Real hardware still needs checking:
  - GIME-Z turbo
  - native mode with real disk controllers
  - the speed detection at power-on

## Next speed-ups

Profiling: `tests/profile.sh 'STATEMENTS'` (time per ROM routine).

- **NEXT.** The add itself is fast now. The rest is unpacking and packing
  the step, the variable and the limit (`LBC14`, `LBB2F`, `LBC35`, `LBC96`):
  about 40% of an empty `FOR` loop.
- **Disk BASIC's statement hook** (`$C800`) costs 25 instructions per
  statement when Disk BASIC is fitted. That is outside this ROM.
- **Graphics.** `HPAINT`, `HCIRCLE`, `HPRINT`, `PAINT` and `LINE` are still
  close to stock.

## Test aids in XRoar

These are on the private `gime-z` branch of `wdathing/xroar-onerom`:

| Option or register | Use |
|---|---|
| `-machine-opt benchclock` | `$FF70`-`$FF73` read a 32-bit clock |
| `$FF75` / `$FF76` (with `benchclock`) | press / release the matrix key at `row<<3|col` |
| `-machine-opt profile=FILE` | `$FF74` = 1 starts counting instructions and clock ticks per address; 0 stops; the counts are written to `FILE` on exit |
| `-machine-opt romsyms=coco3` | use the stock CoCo 3 symbols for this ROM, for auto-typing |
