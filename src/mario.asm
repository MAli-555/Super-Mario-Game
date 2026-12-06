; --------------------------------------------------------------------
; mario.asm - Super Mario Engine main file (Module 1)
; makes MARIO.COM
; game loop: WaitForTick -> Input -> Update -> Draw
; inputs of a subroutine are listed as [bp+4], [bp+6], ...
; so the caller pushes them from last to first
;
; every member's work is in their own folder:
;   src\ali     Modules 1-6   (screen, map, sprites, buffer, camera)
;   src\subhan  Modules 7-10  (keyboard, timer, physics, collision)
;   src\tufail  Modules 11-14 (enemies, items, HUD, screens)
;   src\all     Module 15     (death, win, restart)
; --------------------------------------------------------------------

[org 0x0100]

; --- numbers (EQU only, no bytes) ---
; include paths start from the project folder
%include "src\ali\const.asm"
%include "src\subhan\const.asm"
%include "src\tufail\const.asm"
%include "src\all\const.asm"

                jmp  start          ; skip data and subroutines

; --- variables and pictures ---
%include "src\ali\data.asm"
%include "src\subhan\data.asm"
%include "src\tufail\data.asm"
%include "src\all\data.asm"

; --- Ali: Modules 1-6 ---
%include "src\ali\skeleton.asm"
%include "src\ali\screen.asm"
%include "src\ali\map.asm"
%include "src\ali\sprites.asm"
%include "src\ali\buffer.asm"
%include "src\ali\camera.asm"

; --- Subhan: Modules 7-10 ---
%include "src\subhan\keyboard.asm"
%include "src\subhan\timer.asm"
%include "src\subhan\physics.asm"
%include "src\subhan\collide.asm"

; --- Tufail: Modules 11-14 ---
%include "src\tufail\enemies.asm"
%include "src\tufail\items.asm"
%include "src\tufail\hud.asm"
%include "src\tufail\screens.asm"

; --- all three: Module 15 ---
%include "src\all\flow.asm"


; --- MAIN PROGRAM ---

start:
                call SetupGame
                call NewGame                ; level behind the title

                ; one frame each time round
GameLoop:
                call WaitForTick
                call Input
                call Update
                call Draw
                cmp  byte [quitGame], TRUE
                jne  GameLoop

                ; clean exit
                call ShutdownGame
