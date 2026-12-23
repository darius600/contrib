# contrib

Material contributed to or shown in other Amiga projects: test programs, captures from real machines, evidence for pull requests. Each folder covers one topic. It holds the material and a README that gives the result and how it was obtained.

| Folder | Topic | Machines | Used in |
|---|---|---|---|
| [`copper-copjmp-strobes/`](copper-copjmp-strobes/) | Which address the Copper loads when COPJMP1 and COPJMP2 are both pending while Copper DMA is off (test programs lc5–lc8) | A500 (Agnus 8371), A500+ (Agnus 8375) | [NanoMig](https://github.com/MiSTle-Dev/NanoMig) pull request (to be opened) |

## Machines

- **A500:** Rev 5A board, Agnus 8371 (OCS), Kickstart 1.3.
- **A500+:** Agnus 8375 (ECS), Denise 8373, Kickstart 3.1.

The ADFs are booted from a Gotek floppy emulator, and the screen is captured with RGBtoHDMI (1920×1200). Each folder's README gives the dates and conditions of its captures.

## Credits and license

Credits are given in each folder. The test programs follow the style of [vAmigaTS](https://github.com/dirkwhoffmann/vAmigaTS) by Dirk Hoffmann, and parts of them are derived from it. License: GPL-3.0, as vAmigaTS (`LICENSE`), unless a folder says otherwise.
