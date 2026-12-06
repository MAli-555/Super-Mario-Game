# Super Mario Engine - COAL Project

A side-scrolling platform game written in 16-bit x86 assembly (Intel 8088, real mode) for the
Computer Organization and Assembly Language course. Assembled with NASM into `MARIO.COM` and run in DOSBox.

## Team

| Member | Roll number | Modules built |
|---|---|---|
| Ali | 25F-0837 | 1-6: skeleton, video, map and tiles, sprites, frame buffer, camera; GitHub repo |
| Subhan | _to fill in_ | 7-10: keyboard handler, timer and clock, Mario physics, collision |
| Tufail | _to fill in_ | 11-14: enemies and shells, blocks/coins/mushroom, score and HUD, screens and menus |
| All three | | 15: death, win, restart, clean exit; testing, README and report |

## Files

Each member's work is in their own folder. Every folder has its own numbers (`const.asm`, `EQU` only),
its own variables and pictures (`data.asm`) and its code files.

| File | Module | What is in it |
|---|---|---|
| `src/mario.asm` | 1 | Main file: includes every other file, then the game loop |
| `src/ali/const.asm`, `src/ali/data.asm` | 1-6 | Screen, colour, tile and sprite numbers; level map, tile and sprite pictures, frame buffer |
| `src/ali/skeleton.asm` | 1 | `SetupGame`, `ShutdownGame` |
| `src/ali/screen.asm` | 2 | `CellOffset`, `IsCellOnScreen`, `PutCell`, `FillRect` |
| `src/ali/map.asm` | 3 | `DrawTile`, `DrawMap`, `DrawMapRow`, `GetMapTile`, `GetTile`, `ResetMap` |
| `src/ali/sprites.asm` | 4 | `DrawSprite` and its helpers, `DrawMario` |
| `src/ali/buffer.asm` | 5 | `ClearBuffer`, `CopyBufferToScreen`, `DrawPlaying` |
| `src/ali/camera.asm` | 6 | `UpdateCamera`, `IsOnScreenX` |
| `src/subhan/const.asm`, `src/subhan/data.asm` | 7-10 | Key codes, timer and physics numbers; Mario, keyboard, input and timer variables |
| `src/subhan/keyboard.asm` | 7 | INT 9 handler, install/restore, `Input` and key helpers |
| `src/subhan/timer.asm` | 8 | INT 1Ch handler, install/restore, `WaitForTick`, `UpdateTimer` |
| `src/subhan/physics.asm` | 9 | `UpdateMario` and walking, jumping, gravity, `MoveBySpeed` |
| `src/subhan/collide.asm` | 10 | Tile collision, `RectsOverlap`, stomp test, flag pole test |
| `src/tufail/const.asm`, `src/tufail/data.asm` | 11-14 | Enemy, item, score, HUD and screen numbers; enemy tables, score, texts, game state |
| `src/tufail/enemies.asm` | 11 | Goombas, Koopas, shells, stomp chain, hurting Mario, drawing enemies |
| `src/tufail/items.asm` | 12 | Bricks, "?" blocks, coins, mushroom |
| `src/tufail/hud.asm` | 13 | `AddScore`, `AddCoin`, `AddLife`, number and text drawing, the HUD |
| `src/tufail/screens.asm` | 14 | `Update` and `Draw` state chains, title, pause, life lost, level complete, game over, boxes |
| `src/all/const.asm`, `src/all/data.asm`, `src/all/flow.asm` | 15 | Death, life lost, win sequence, new game, level reset, debug keys |
| `build.bat` | 1 | Builds `MARIO.COM` and the listing `mario.lst` |

All file and folder names have at most 8 letters, because DOSBox 0.74 only sees DOS 8.3 names.

## Build and run (DOSBox 0.74 or later)

NASM (`nasm.exe`) is expected in `C:\Coal\nasm`, next to this project folder.

```
mount c C:\Coal
c:
cd SUPER-~1
build
mario
```

`build` takes about a minute at the default DOSBox speed (3000 cycles). Press **Ctrl+F12** a few times
before building to make it faster. The game itself runs at the same speed at any cycle setting,
because it is timed by the timer interrupt.

## Controls

| Key | Action |
|---|---|
| Left / Right arrow | Walk |
| Left Shift (hold) | Run |
| Space | Jump (hold for a higher jump) |
| Up / Down arrow | Move the menu highlight |
| Enter | Select in menus, continue on end screens |
| P | Pause / resume |
| Esc | Back to the title (from the game), exit (from the title) |

### Debug keys (only while playing)

| Key | Action |
|---|---|
| T | Sets the time to 5 seconds (to test death by time and the hurry blink) |
| C | Adds 99 coins (press twice to test the extra life at 100 coins) |

## Memory choices

- The program is a single-segment `.COM` file (`ORG 100h`): code, data and stack share one 64 KB segment.
- The display is **80 x 25 colour text mode** (segment `B800h`), not Mode 13h.
- The **frame buffer is a 4000-byte array (`frameBuffer`) inside the program segment**: 2000 cells,
  2 bytes each (character + colour). No second segment is needed.
  Every frame it is cleared with `REP STOSW`, everything is drawn into it, and then it is copied to
  `B800h:0000` with one `REP MOVSW`.
- The level is stored twice: `levelMap` (never changed) and `workMap` (changed when blocks are hit
  and coins are taken). `ResetMap` copies the original back with `REP MOVSB`.
- Enemies are fixed 14-byte records. The start table (`enemyStart`) is copied to the working table
  (`enemyTable`) with `REP MOVSB` at every level start. Mushrooms and popped coins use the same record layout.

## How the game works

- **Game loop**: `WaitForTick` -> `Input` -> `Update` -> `Draw`, until `quitGame` is set.
  - `Input` only reads the key tables filled by our INT 9 handler and sets flags.
  - `Update` only changes game values (in the order of spec section 5.13).
  - `Draw` only draws into the frame buffer and copies it to the screen.
- **Keyboard**: our own INT 9 handler reads port 60h, skips the E0h byte (and the fake shift sent after it),
  keeps a 128-byte "key held" table and a "key just pressed" table, and sends EOI to the PIC.
- **Timer**: our own INT 1Ch handler only counts ticks (about 18.2 per second). The game runs one frame per tick.
  One game second is 18 ticks, and every 5th second is 19 ticks, so 5 seconds = 91 ticks = 18.2 per second.
- **Vectors**: saved with INT 21h AH=35h and restored with INT 21h AH=25h on exit.
- **Positions** are a whole-pixel word plus a fraction byte. Speeds are 8.8 fixed point words.
  All game logic uses 320 x 200 "virtual pixels" like the spec. Only drawing converts to text cells
  (1 cell = 4 x 8 pixels, 1 tile = 4 x 2 cells).
- **Score** is 32-bit (two words, `ADD` then `ADC`), shown with repeated division by 10. Clamped to 999,999.

### Game states

The state is kept in `gameState` and chosen with a `cmp` / `je` chain.

- **TITLE** - program start, after Game Over and after Level Complete. Up/Down picks START GAME or EXIT,
  Enter selects, Esc exits.
- **PLAYING** - normal play. P pauses, Esc goes to the title, death goes to DYING, the flag goes to WIN.
- **PAUSED** - the picture stays with a PAUSED box and nothing moves. P resumes, Esc goes to the title.
- **DYING** - Mario hops up (no hop for a pit) and falls off the screen without collisions (about 1.5 s).
  Then lives - 1, and LIFE LOST or GAME OVER.
- **LIFE LOST** - shows WORLD 1-1, Mario and the lives left for about 2 s, then the level restarts.
- **WIN** - flag points, Mario slides down the pole, then walks right for 1 second.
- **LEVEL COMPLETE** - shows score, coins, time left and the time bonus (time x 50). Enter goes to the title.
- **GAME OVER** - shows the final score. Enter goes to the title.
- **EXIT** - restores INT 9 and INT 1Ch, sets text mode 3, returns to DOS.

## The level (60 x 12 tiles)

- 2 pits (2 and 3 tiles wide).
- 2 pipes (2 and 3 tiles high).
- 3 coin "?" blocks and 2 mushroom "?" blocks (the first mushroom block is at the start).
- 2 groups of 3 bricks.
- 10 free coins (above both pits, high above the tall pipe, and a low row after the tall pipe).
- 4 Goombas and 2 Koopas.
- 4 stair steps, then a flag pole 7 tiles high with a base block.

## Deviations from the manual (with reasons)

| Deviation | Reason |
|---|---|
| 80 x 25 colour text mode (B800h) instead of VGA Mode 13h (A000h) | Required by our instructor's project rules |
| 16 colours instead of 256 | Text mode colour attributes have 16 colours |
| Frame buffer in the program segment, not a second segment | A text screen is only 4000 bytes |
| INT 1Ch handler does not chain to the old handler | Project rules: the BIOS INT 8 already sends the EOI; the default INT 1Ch does nothing |
| State machine uses a `cmp` / `je` chain, not a jump table | Indirect jumps are not in our syllabus |
| HUD text uses ASCII characters, not a bitmap font | Text mode already has a font |
| Blinking draws Mario every second frame (no half-transparent drawing) | Text cells cannot be half transparent |
| Physics constants scaled for 18.2 frames per second | Speeds x 1.648 and accelerations x 2.72, so the jump stays about 3.8 tiles high |
| Mario hitting a block with only the edge of his head uses the block that was hit | The spec rule (block under the middle of the head) is kept when that block is solid |

## Bonus features

- Walking animation (Mario run/stand pictures, two Goomba steps).
- "Hurry" blink: the time turns yellow and blinks below 100 seconds.

## Known limitations

- Movement on screen is in steps: 4 pixels across and 8 pixels down per text cell, so jumps look less smooth
  than in pixel graphics (the game logic is still pixel exact).
- Sprites are small (4 x 2 cells for Small Mario), so detail is limited.
- Building with the DOS NASM 0.98 inside DOSBox is slow at the default speed (about a minute).
- No sound, no second level, no score pop-ups.
