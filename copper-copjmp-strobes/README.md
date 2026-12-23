# Copper COPJMP strobe tests lc5–lc8

Six small Amiga test programs. Each one asks the same question: when COPJMP1 and/or COPJMP2 are strobed while Copper DMA is off, which address does the Copper load when it gets its next DMA cycle?

The tests follow the style of the vAmigaTS tests `Agnus/Copper/lc/lc1b` and `lc2b`. In those two, COP1LC OR COP2LC happens to equal COP2LC, so they cannot tell "the later strobe wins" from "OR". In lc5–lc8 every candidate address has its own colour.

## Result on real machines

| Test | Pending when Copper DMA comes back on | A500 (Agnus 8371) | A500+ (Agnus 8375) |
|---|---|---|---|
| `lc5` | frame-start restart (COP1LC) + COPJMP2 | blue = COP1LC OR COP2LC | blue |
| `lc6` | COPJMP1, then COPJMP2 (one `MOVE.L`) | blue | blue |
| `lc6b` | COPJMP1, then COPJMP2 (two `MOVE.W`) | blue | blue |
| `lc6c` | COPJMP1, then COPJMP2 (two reads) | blue | blue |
| `lc7` | COPJMP2, then COPJMP1 | blue | blue |
| `lc8` | COPJMP2 only (control case) | green = COP2LC | green |

So on both machines, when two restarts are pending at once, the Copper starts at COP1LC OR COP2LC, whatever the order. A single COPJMP2 starts it at COP2LC.

![Captures: A500 and A500+, lc5 to lc8](captures/contact-sheet.png)

- **A500:** Rev 5A board, Agnus 8371 (OCS), Kickstart 1.3. Measured in three sessions (25 November, 8 December and 16 December 2026), with the same result each time. The captures in `captures/a500-agnus-8371/` are from 16 December 2026.
- **A500+:** Agnus 8375 (ECS), Denise 8373, Kickstart 3.1. Measured on 22 December 2026; captures in `captures/a500plus-agnus-8375/`.
- Captured with RGBtoHDMI (1920×1200), about 11 seconds after a reset. The ADF was booted from a Gotek floppy emulator.
- Not measured on AGA (A1200/A4000).

## Colour key

The Copper lists start at a multiple of $400. COP1LC points to base+$100 and COP2LC to base+$200, so COP1LC OR COP2LC is base+$300 and COP1LC AND COP2LC is base+$000. The legend at the top shows red, green, blue and yellow in this order. Below it, the screen shows where the Copper started:

| Colour | Copper started at |
|---|---|
| red | COP1LC |
| green | COP2LC |
| blue | COP1LC OR COP2LC |
| yellow | COP1LC AND COP2LC |
| white | another address between these lists |
| grey | nowhere (the colour written by the CPU stays until the end of the frame) |
| magenta | nowhere, but the old list resumes in line $C0 (grey above; lc6 to lc8 only) |

The grey in the captures is drawn by the CPU while Copper DMA is off, as designed: the band at lines $70–$80 in lc6 to lc8, and the area from line $F0 at the bottom of lc5.

lc6, lc6b, lc6c and lc7 draw the same picture, so their captures are byte-identical files on each machine. Each one comes from its own run of its own ADF (checksums in `SHA256SUMS`).

## The tests

- **lc5:** Copper DMA is off during VSYNC, so the restart from COP1LC at the start of the frame is still pending. The VBLANK interrupt handler strobes COPJMP2 and switches Copper DMA on. This is the same situation as vAmigaTS `lc1b`, but COP2LC is not changed after the strobe.
- **lc6:** Copper DMA is on during VSYNC. A Copper list draws the legend and waits for line $C0. In line $70 the CPU switches Copper DMA off and strobes COPJMP1 and COPJMP2 with one long-word write: `MOVE.L #0,COPJMP1` writes $DFF088 first and $DFF08A two colour clocks later. In line $80 Copper DMA is switched on again.
- **lc6b:** as lc6, but with two `MOVE.W`, COPJMP1 first.
- **lc6c:** as lc6b, but the strobes are triggered by reading COPJMP1 and COPJMP2.
- **lc7:** as lc6b, in reverse order: COPJMP2 first, COPJMP1 second.
- **lc8:** as lc6b, but only COPJMP2 is written. This is the control case for lc6, lc6b, lc6c and lc7.

The colour changes made by the CPU (lines $70 and $80, in lc5 line $F0) are not synchronised to the beam. As in vAmigaTS `lc2b`, they can shift horizontally from frame to frame. The result colour does not depend on them.

## Running

Write the ADF to a floppy or put it on a Gotek, boot it, and look at the screen after a few seconds. The programs take over the machine and run until reset. The `.retrosh` files are vAmiga regression scripts in the vAmigaTS format (`_ocs` and `_ecs`).

vAmiga draws lc5–lc7 differently from both machines above (green or red instead of blue; checked with vAmiga 5.0). A vAmiga screenshot is therefore not a reference for these tests; use the captures.

## Building

The sources use the vAmigaTS include tree (`../../../../include/registers.i` and the NDK `hardware/*.i`). To rebuild, copy the six folders into a vAmigaTS checkout under `Agnus/Copper/lc/`. Then build them with the vAmigaTS recipe (`shared/base.mk` by alpine9000: vasm 2.0f, vlink 0.17a, makeadf). The same recipe rebuilds the existing `lc1`–`lc4`, `lc1b` and `lc2b` byte for byte. `SHA256SUMS` lists the checksums; the ADFs here are the ones that ran on both machines.

## Credits and license

- Test framework, the structure of the tests and the `.retrosh` script format: [vAmigaTS](https://github.com/dirkwhoffmann/vAmigaTS) by Dirk Hoffmann. lc5–lc8 are derived from his `Agnus/Copper/lc/lc1b`.
- `ministartup.s`: copied unchanged from vAmigaTS `lc1b` (Scarab Demo System start-up code).
- New tests and captures: darius600.
- License: GPL-3.0, as vAmigaTS ([`LICENSE`](../LICENSE)).
