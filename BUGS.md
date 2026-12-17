# Bugs

Bugs in the original CoCo 3 BASIC ROM, and what this ROM does about them.
Most come from *Super Extended Basic Unravelled II* (Spectral Associates),
whose "Bugs" section lists them with Spectral's approved fixes.

`tests/bugs.bas` shows each fixed bug: compare `tests/results/bugs-stock.txt`
(the stock ROM) with `tests/results/bugs-fixed.txt` (this ROM).

## Fixed

| Bug | Stock behaviour | Fix |
|---|---|---|
| `PALETTE RGB` and `PALETTE CMP` copy only 15 of the 16 palette registers | Register 15 keeps whatever it had | Copy 16 (`SE648`) with a block move. The count byte at `$E649` stays stock (15): programs that apply Spectral's fix themselves (poke 16 there) check for 16 to see whether they already have |
| `HPUT ...,NOT` | Complements the screen under the rectangle and ignores the buffer | Complement the buffer (`SEF10`), Spectral's fix |
| `HDRAW` relative moves of -256 or more, such as `"BM-320,+0"` | Negates only the low byte, so the move goes the wrong way | `JSR NEGACCD`, Spectral's fix |
| `ERLIN` for an error in a line over 32767 | Negative: the line number is converted as a signed integer | Convert it unsigned. As a result an error in direct mode gives `ERLIN` 65535, not -1 |

## Not fixed

| Bug | Why not |
|---|---|
| Super Extended BASIC's function tokens start at `$29`, not `$28`, so `$28` is never used | Renumbering them would break programs saved with them |
| `LIST` hangs on a line holding a Disk BASIC token when Disk BASIC isn't fitted | Needs a design for unknown tokens; not a small fix |
| Mixing Extended BASIC and Super Extended BASIC graphics commands (`LINE` after `HLINE`) can corrupt the program, because both use the same direct page variables | Needs separate variables, not a small fix |
| A routine near `SF963` removes a string from the string stack without resetting `LASTPT`, which Unravelled says "may cause bugs" | No failing case known yet |

## Bugs in this ROM

Bugs this ROM itself had, now fixed.

| Version | Bug | Cause | Fix |
|---|---|---|---|
| 1.0 | A vertical `HLINE` could run away and write over memory | The byte-at-a-time horizontal path was also used for vertical lines | Vertical lines use the stock pixel loop again (`SE921`); `tests/vlines.bas` |
| 1.0-1.2 | On a real 6309, decimal numbers below 65536 read as 0: `PRINT 3000` printed 0, so `CLEAR 3000` reserved no string space and the next string gave ?OS. Hex numbers were fine. XRoar did not show it | The number reader (`BNUM9`) tested for 0 with `LDQ`'s Z flag. On a real HD6309 `LDQ` sets Z from D only, so $00000BB8 looked like 0 | Test D OR W instead. XRoar's `LDQ` from memory now behaves as the chip does (it already did for `LDQ #`), so `tests/numparse.bas` catches it. `bench/OPTEST.DSK` checks the 6309 instructions the number reader uses on real hardware |
| 1.0-1.3 | A program that loads its own copy of stock `PLAY` (Burger Time's MUSIC.BIN) crashed at the end of its first note | BASIC runs in 6309 native mode, where an interrupt also stacks E and F. Stock PLAY's timer, called from the IRQ, takes U from `7,S` (6809 offset), got the wrong word and returned into garbage. This ROM's own PLAY was safe: it runs in emulation mode | IRQ and NMI handlers reached through the RAM vectors get a 6809-layout copy of the frame (`INTSHM`, which replaces the NMI-only shim); `tests/playnative.bas` |
| 1.0-1.4 | BASIC PAC-MAN showed nothing playable | It skips its set-up (its graphics characters, its colours) when `PEEK(&HE649)=16`, its sign that it has already poked Spectral's PALETTE fix in. This ROM had the fix as that very poke | Keep the stock byte and copy all 16 registers with `TFM`; `tests/layout.sh` checks the byte |
| 1.6 | With HDB-DOS, the screen editor's → typed characters of the last line entered over the line on screen, and ↓ did nothing | HDB-DOS hooks console in (`RVEC4`) with FlexiKey, which takes → as "recall the next character of the last line" and ↓ as "skip one". The editor read its keys through that hook | In screen mode the editor reads keys straight from the keyboard (`LA1B1`), past the hook. FlexiKey still works outside screen mode. `tests/all.sh` runs the editor test under HDB-DOS and FujiDOS |

## Not a bug

* Spectral's "force HSCREEN to clear the hi-res screen" poke (`&HE6C6`) turns the
  `BSR CLRHIRES` there into `BRN`: it stops `HSCREEN` clearing the screen.
  Stock `HSCREEN` already clears it.
* `HPRINT` tests `VALTYP` with `BNE` where Unravelled suggests `BMI`; `VALTYP` is
  only ever 0 or `$FF`, so they behave the same.
* In XRoar, a program that reads a PIA data register while the interrupt line is
  changing can get a storm of interrupts with no flag set. Reading the register
  clears the IRQ, but XRoar has already queued it to be raised 1 µs later, and
  that queued event still fires. In native mode each spurious IRQ nests, and the
  stack grows by 14 bytes until it runs into the program. This is an XRoar bug
  (`mc6821.c`), not a ROM bug; the local XRoar build dequeues the event on a
  read. The screen editor reads the key state from `KEYBUF`, not from the PIA.
