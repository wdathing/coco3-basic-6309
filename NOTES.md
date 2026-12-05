# Notes: open questions and next steps

Status as of 2026-12-05.

## Decisions needed

1. **Room for more code.** The resident part of Super Extended BASIC
   (`$E000`-`$FDFF`) has 11 bytes left. Color BASIC has about 44 dead bytes,
   in four pieces. The next speed-ups need more room than that. The first of
   them is a fast path for numeric constants, which BASIC re-parses from
   ASCII every time it runs a line: about 600 cycles a digit, by floating
   point multiply and add.

   The options are:
   - **Use RAM block `$37` as a code bank.** It is the one 8K block of a 128K
     machine that BASIC never uses. It would hold code copied from the free
     7.5K of the ROM's `$C000` half at boot. However, some programs use that
     block, for example RAM disks and programs that `LPOKE` there, and they
     would clash with the ROM.
   - **Keep everything resident and shrink code.** Merging the
     `G1BITPIX`/`G2BITBIX`/`G4BITPIX` pixel routines saves about 44 bytes but
     slows every hi-res pixel. Sharing the `HR ERROR` check saves about 22.
   - **Drop the `CLS 100` easter egg** (the authors' names). Their text is in
     the boot code, so this frees only a little resident space.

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

- **Numeric constants.** Replace the per-digit floating point step
  (`LBD86`) with an integer accumulator while it is exact (up to about 4.2e8),
  and convert at `LBD65`. Decimals, exponents and longer numbers keep the old
  path. The design is done and needs about 95 bytes (see above).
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
