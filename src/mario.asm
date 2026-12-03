; =====================================================================
; mario.asm - Super Mario Engine main file
; makes MARIO.COM
; game loop: WaitForTick -> Input -> Update -> Draw
; inputs of a subroutine are listed as [bp+4], [bp+6], ...
; so the caller pushes them from last to first
; =====================================================================

[org 0x0100]

; include paths start from the project folder
%include "src\constant.asm"         ; numbers only, no bytes

                jmp  start          ; skip data and subroutines

%include "src\data.asm"             ; variables and pictures


; ===== SETUP AND EXIT =====

; SetupGame - sets text mode, colours and hides the cursor
; input: none
SetupGame:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx

                ; 80 x 25 colour text mode
                mov  ah, VIDEO_SET_MODE
                mov  al, MODE_TEXT
                int  VIDEO_INT

                ; turn off blink so we get 16 back colours
                mov  ax, VIDEO_BLINK
                mov  bl, BLINK_OFF
                int  VIDEO_INT

                ; hide the cursor
                mov  ah, VIDEO_CURSOR
                mov  cx, CURSOR_HIDE
                int  VIDEO_INT

                ; use our own keyboard and timer handlers
                call InstallKeyboard
                call InstallTimer

                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret

; ShutdownGame - gives back the handlers, text mode, exit to DOS
; input: none
ShutdownGame:
                push bp
                mov  bp, sp

                ; old keyboard and timer handlers back
                call RestoreKeyboard
                call RestoreTimer

                ; normal text mode again
                mov  ah, VIDEO_SET_MODE
                mov  al, MODE_TEXT
                int  VIDEO_INT

                ; exit to DOS
                mov  ah, DOS_EXIT
                mov  al, EXIT_CODE_OK
                int  DOS_INT


; ===== INTERRUPTS =====

; InstallKeyboard - saves the old INT 9 and puts ours in
; input: none
InstallKeyboard:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx
                push es

                ; save the old handler (ES:BX)
                mov  ah, DOS_GET_VECTOR
                mov  al, KEYBOARD_INT
                int  DOS_INT
                mov  [oldKeyboardISR], bx
                mov  [oldKeyboardISR+2], es

                ; put our handler (DS:DX)
                mov  ah, DOS_SET_VECTOR
                mov  al, KEYBOARD_INT
                mov  dx, KeyboardISR
                int  DOS_INT

                pop  es
                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret

; RestoreKeyboard - puts the old INT 9 back
; input: none
RestoreKeyboard:
                push bp
                mov  bp, sp
                push ax
                push dx
                push ds

                ; DS:DX = old handler
                mov  ah, DOS_SET_VECTOR
                mov  al, KEYBOARD_INT
                lds  dx, [oldKeyboardISR]
                int  DOS_INT

                pop  ds
                pop  dx
                pop  ax
                pop  bp
                ret

; InstallTimer - saves the old INT 1Ch and puts ours in
; input: none
InstallTimer:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx
                push es

                ; save the old handler (ES:BX)
                mov  ah, DOS_GET_VECTOR
                mov  al, TIMER_INT
                int  DOS_INT
                mov  [oldTimerISR], bx
                mov  [oldTimerISR+2], es

                ; put our handler (DS:DX)
                mov  ah, DOS_SET_VECTOR
                mov  al, TIMER_INT
                mov  dx, TimerISR
                int  DOS_INT

                pop  es
                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret

; RestoreTimer - puts the old INT 1Ch back
; input: none
RestoreTimer:
                push bp
                mov  bp, sp
                push ax
                push dx
                push ds

                ; DS:DX = old handler
                mov  ah, DOS_SET_VECTOR
                mov  al, TIMER_INT
                lds  dx, [oldTimerISR]
                int  DOS_INT

                pop  ds
                pop  dx
                pop  ax
                pop  bp
                ret

; KeyboardISR - our INT 9: runs on every key press and release
; (interrupt handler: no stack inputs, ends with iret)
KeyboardISR:
                push ax
                push bx
                push ds

                ; use our own data segment
                push cs
                pop  ds

                ; read the scan code
                in   al, KEYBOARD_PORT

                ; E0 byte: remember it and wait for the next byte
                cmp  al, KEY_EXTENDED
                jne  KeyboardISR_code
                mov  byte [extendedKey], TRUE
                jmp  KeyboardISR_eoi

KeyboardISR_code:
                ; key number without the release bit
                mov  bl, al
                and  bl, KEY_CODE_MASK
                mov  bh, 0

                ; shift sent after E0 is fake, skip it
                mov  ah, [extendedKey]
                mov  byte [extendedKey], FALSE
                cmp  ah, TRUE
                jne  KeyboardISR_state
                cmp  bl, KEY_LSHIFT
                je   KeyboardISR_eoi

KeyboardISR_state:
                ; release bit set = key let go
                test al, KEY_RELEASE_BIT
                jnz  KeyboardISR_release

                ; new press (not a repeat): mark held and hit
                cmp  byte [keyTable+bx], TRUE
                je   KeyboardISR_eoi
                mov  byte [keyTable+bx], TRUE
                mov  byte [keyHitTable+bx], TRUE
                jmp  KeyboardISR_eoi

KeyboardISR_release:
                mov  byte [keyTable+bx], FALSE

KeyboardISR_eoi:
                ; tell the PIC we are done
                mov  al, PIC_EOI
                out  PIC_COMMAND, al

                pop  ds
                pop  bx
                pop  ax
                iret

; TimerISR - our INT 1Ch: runs 18.2 times a second
; (interrupt handler: the BIOS INT 8 already sends the EOI)
TimerISR:
                ; count one tick
                inc  word [cs:tickCount]
                iret


; ===== TIMING =====

; WaitForTick - waits for the next timer tick
; input: none
WaitForTick:
                push bp
                mov  bp, sp
                push ax

WaitForTick_loop:
                ; wait until the tick count changes
                mov  ax, [tickCount]
                cmp  ax, [lastTick]
                je   WaitForTick_loop

                ; remember this tick
                mov  [lastTick], ax

                pop  ax
                pop  bp
                ret


; ===== INPUT =====

; Input - turns keys into flags
; input: none
Input:
                push bp
                mov  bp, sp

                ; keys that are held down
                call ReadHeldKeys

                ; keys that were just pressed
                call ReadKeyHits

                pop  bp
                ret

; ReadHeldKeys - sets flags for keys held down
; input: none
ReadHeldKeys:
                push bp
                mov  bp, sp
                push ax

                ; left arrow
                mov  ax, KEY_LEFT
                push ax
                call IsKeyHeld
                mov  [leftPressed], al

                ; right arrow
                mov  ax, KEY_RIGHT
                push ax
                call IsKeyHeld
                mov  [rightPressed], al

                ; space (jump)
                mov  ax, KEY_SPACE
                push ax
                call IsKeyHeld
                mov  [jumpPressed], al

                ; left shift (run)
                mov  ax, KEY_LSHIFT
                push ax
                call IsKeyHeld
                mov  [runPressed], al

                pop  ax
                pop  bp
                ret

; ReadKeyHits - sets flags for keys pressed this frame
; input: none
ReadKeyHits:
                push bp
                mov  bp, sp
                push ax

                mov  ax, KEY_SPACE          ; start a jump
                push ax
                call TakeKeyHit
                mov  [jumpStartPressed], al

                mov  ax, KEY_P              ; pause
                push ax
                call TakeKeyHit
                mov  [pausePressed], al

                mov  ax, KEY_ENTER          ; enter
                push ax
                call TakeKeyHit
                mov  [enterPressed], al

                mov  ax, KEY_ESC            ; esc
                push ax
                call TakeKeyHit
                mov  [escPressed], al

                mov  ax, KEY_UP             ; menu up
                push ax
                call TakeKeyHit
                mov  [upPressed], al

                mov  ax, KEY_DOWN           ; menu down
                push ax
                call TakeKeyHit
                mov  [downPressed], al

                mov  ax, KEY_T              ; debug: time = 5
                push ax
                call TakeKeyHit
                mov  [debugTimePressed], al

                mov  ax, KEY_C              ; debug: + 99 coins
                push ax
                call TakeKeyHit
                mov  [debugCoinsPressed], al

                pop  ax
                pop  bp
                ret

; IsKeyHeld - is a key held down?
; input: [bp+4] scan code
; output: AX = TRUE or FALSE
IsKeyHeld:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]
                mov  al, [keyTable+bx]
                mov  ah, 0

                pop  bx
                pop  bp
                ret  2

; TakeKeyHit - was a key just pressed? (clears it)
; input: [bp+4] scan code
; output: AX = TRUE or FALSE
TakeKeyHit:
                push bp
                mov  bp, sp
                push bx

                ; read and clear with interrupts off
                mov  bx, [bp+4]
                cli
                mov  al, [keyHitTable+bx]
                mov  byte [keyHitTable+bx], FALSE
                sti
                mov  ah, 0

                pop  bx
                pop  bp
                ret  2


; ===== UPDATE =====

; Update - changes the game for the current state
; input: none
Update:
                push bp
                mov  bp, sp

                ; pick the state
                cmp  word [gameState], ST_TITLE
                je   Update_title
                cmp  word [gameState], ST_PLAYING
                je   Update_playing
                cmp  word [gameState], ST_PAUSED
                je   Update_paused
                cmp  word [gameState], ST_DYING
                je   Update_dying
                cmp  word [gameState], ST_LIFE_LOST
                je   Update_lifeLost
                cmp  word [gameState], ST_WIN
                je   Update_win
                cmp  word [gameState], ST_LEVEL_DONE
                je   Update_endScreen
                cmp  word [gameState], ST_GAME_OVER
                je   Update_endScreen
                jmp  Update_done

Update_title:
                call UpdateTitle
                jmp  Update_done
Update_playing:
                call UpdatePlaying
                jmp  Update_done
Update_paused:
                call UpdatePaused
                jmp  Update_done
Update_dying:
                call UpdateDying
                jmp  Update_done
Update_lifeLost:
                call UpdateLifeLost
                jmp  Update_done
Update_win:
                call UpdateWin
                jmp  Update_done
Update_endScreen:
                call UpdateEndScreen

Update_done:
                pop  bp
                ret

; UpdateTitle - menu on the title screen
; input: none
UpdateTitle:
                push bp
                mov  bp, sp

                ; up picks START, down picks EXIT
                cmp  byte [upPressed], TRUE
                jne  UpdateTitle_down
                mov  byte [menuSelection], MENU_START
UpdateTitle_down:
                cmp  byte [downPressed], TRUE
                jne  UpdateTitle_esc
                mov  byte [menuSelection], MENU_EXIT

UpdateTitle_esc:
                ; esc leaves the game
                cmp  byte [escPressed], TRUE
                je   UpdateTitle_exit

                ; enter does the picked item
                cmp  byte [enterPressed], TRUE
                jne  UpdateTitle_done
                cmp  byte [menuSelection], MENU_START
                jne  UpdateTitle_exit

                ; start a new game
                call NewGame
                mov  word [gameState], ST_PLAYING
                jmp  UpdateTitle_done

UpdateTitle_exit:
                mov  word [gameState], ST_EXIT
                mov  byte [quitGame], TRUE

UpdateTitle_done:
                pop  bp
                ret

; UpdatePlaying - one frame of play
; input: none
UpdatePlaying:
                push bp
                mov  bp, sp

                ; esc goes back to the title
                cmp  byte [escPressed], TRUE
                jne  UpdatePlaying_pause
                call GoToTitle
                jmp  UpdatePlaying_done

UpdatePlaying_pause:
                ; P pauses the game
                cmp  byte [pausePressed], TRUE
                jne  UpdatePlaying_frame
                mov  word [gameState], ST_PAUSED
                jmp  UpdatePlaying_done

UpdatePlaying_frame:
                ; count frames (for blinking and walking pictures)
                inc  word [frameCount]
                call HandleDebugKeys

                ; move everything, then check touches
                call UpdateMario
                call UpdateEnemies
                call UpdateItems
                call CheckMarioEnemies
                call CheckMarioItems
                call CheckMapCoins

                ; mario died from an enemy: stop here
                cmp  word [gameState], ST_PLAYING
                jne  UpdatePlaying_done

                ; clock, death and flag, camera
                call UpdateTimer
                call CheckWinOrDeath
                call UpdateCamera

UpdatePlaying_done:
                pop  bp
                ret

; UpdatePaused - waits for P or esc
; input: none
UpdatePaused:
                push bp
                mov  bp, sp

                ; P goes back to the game
                cmp  byte [pausePressed], TRUE
                jne  UpdatePaused_esc
                mov  word [gameState], ST_PLAYING
                jmp  UpdatePaused_done

UpdatePaused_esc:
                ; esc goes to the title
                cmp  byte [escPressed], TRUE
                jne  UpdatePaused_done
                call GoToTitle

UpdatePaused_done:
                pop  bp
                ret

; UpdateDying - death animation: mario falls off the screen
; input: none
UpdateDying:
                push bp
                mov  bp, sp
                push ax

                inc  word [stateTimer]

                ; fall with gravity, no walls or floors
                call ApplyMarioGravity
                push word [marioSpeedY]
                mov  ax, marioY
                push ax
                call MoveBySpeed

                ; wait 1.5 s and until mario is off the screen
                cmp  word [stateTimer], DYING_TICKS
                jb   UpdateDying_done
                cmp  word [marioY], SCREEN_H
                jl   UpdateDying_done
                call LoseLife

UpdateDying_done:
                pop  ax
                pop  bp
                ret

; UpdateLifeLost - shows lives left for 2 s, then restarts the level
; input: none
UpdateLifeLost:
                push bp
                mov  bp, sp

                inc  word [stateTimer]
                cmp  word [stateTimer], LIFE_LOST_TICKS
                jb   UpdateLifeLost_done
                call ResetLevel
                mov  word [gameState], ST_PLAYING

UpdateLifeLost_done:
                pop  bp
                ret

; UpdateWin - slide down the pole, then walk away
; input: none
UpdateWin:
                push bp
                mov  bp, sp

                cmp  byte [winPhase], WIN_SLIDE
                jne  UpdateWin_walk
                call SlideDownPole
                jmp  UpdateWin_done

UpdateWin_walk:
                ; walk right for 1 second
                inc  word [frameCount]
                mov  word [marioSpeedX], MAX_WALK
                mov  byte [marioFacing], FACE_RIGHT
                call MoveMarioX
                call ApplyMarioGravity
                call MoveMarioY
                inc  word [stateTimer]
                cmp  word [stateTimer], WIN_WALK_TICKS
                jb   UpdateWin_done
                call FinishLevel

UpdateWin_done:
                pop  bp
                ret

; SlideDownPole - moves mario down the pole to its base
; input: none
SlideDownPole:
                push bp
                mov  bp, sp
                push ax
                push dx

                ; move mario down
                add  word [marioY], WIN_SLIDE_STEP

                ; feet reached the base block?
                call GetMarioHeight
                mov  dx, ax
                add  ax, [marioY]
                cmp  ax, POLE_BASE_Y
                jl   SlideDownPole_done

                ; stand on the base, start walking
                mov  ax, POLE_BASE_Y
                sub  ax, dx
                mov  [marioY], ax
                mov  byte [marioYFrac], 0
                mov  byte [winPhase], WIN_WALK
                mov  word [stateTimer], 0

SlideDownPole_done:
                pop  dx
                pop  ax
                pop  bp
                ret

; UpdateEndScreen - level complete or game over: enter goes to title
; input: none
UpdateEndScreen:
                push bp
                mov  bp, sp

                cmp  byte [enterPressed], TRUE
                jne  UpdateEndScreen_done
                call GoToTitle

UpdateEndScreen_done:
                pop  bp
                ret


; ===== UPDATE: MARIO =====

; UpdateMario - moves mario for one frame
; input: none
UpdateMario:
                push bp
                mov  bp, sp

                call UpdateMarioSpeedX
                call UpdateMarioJump
                call ApplyMarioGravity
                call MoveMarioX
                call MoveMarioY

                pop  bp
                ret

; UpdateMarioSpeedX - left/right speed from the arrow keys
; input: none
UpdateMarioSpeedX:
                push bp
                mov  bp, sp
                push ax
                push bx

                ; speed limit: walk, or run with shift
                mov  bx, MAX_WALK
                cmp  byte [runPressed], TRUE
                jne  UpdateMarioSpeedX_keys
                mov  bx, MAX_RUN

UpdateMarioSpeedX_keys:
                ; both or no arrows: slow down
                mov  al, [rightPressed]
                cmp  al, [leftPressed]
                je   UpdateMarioSpeedX_friction
                cmp  byte [rightPressed], TRUE
                jne  UpdateMarioSpeedX_left

                ; move mario right
                mov  byte [marioFacing], FACE_RIGHT
                add  word [marioSpeedX], WALK_ACCEL
                cmp  [marioSpeedX], bx
                jle  UpdateMarioSpeedX_done
                mov  [marioSpeedX], bx
                jmp  UpdateMarioSpeedX_done

UpdateMarioSpeedX_left:
                ; move mario left
                mov  byte [marioFacing], FACE_LEFT
                sub  word [marioSpeedX], WALK_ACCEL
                neg  bx
                cmp  [marioSpeedX], bx
                jge  UpdateMarioSpeedX_done
                mov  [marioSpeedX], bx
                jmp  UpdateMarioSpeedX_done

UpdateMarioSpeedX_friction:
                call ApplyFriction

UpdateMarioSpeedX_done:
                pop  bx
                pop  ax
                pop  bp
                ret

; ApplyFriction - slows mario down to 0
; input: none
ApplyFriction:
                push bp
                mov  bp, sp

                cmp  word [marioSpeedX], 0
                je   ApplyFriction_done
                jl   ApplyFriction_left

                ; moving right: take some speed away
                sub  word [marioSpeedX], FRICTION
                jge  ApplyFriction_done
                mov  word [marioSpeedX], 0
                jmp  ApplyFriction_done

ApplyFriction_left:
                ; moving left: add some speed back
                add  word [marioSpeedX], FRICTION
                jle  ApplyFriction_done
                mov  word [marioSpeedX], 0

ApplyFriction_done:
                pop  bp
                ret

; UpdateMarioJump - starts a jump and makes short hops
; input: none
UpdateMarioJump:
                push bp
                mov  bp, sp
                push ax

                ; jump only when standing on something
                cmp  byte [jumpStartPressed], TRUE
                jne  UpdateMarioJump_cut
                cmp  byte [isOnGround], TRUE
                jne  UpdateMarioJump_cut
                mov  word [marioSpeedY], JUMP_SPEED
                mov  byte [isOnGround], FALSE

UpdateMarioJump_cut:
                ; space let go while going up fast: cut the jump
                cmp  byte [jumpPressed], TRUE
                je   UpdateMarioJump_done
                mov  ax, JUMP_CUT
                cmp  [marioSpeedY], ax
                jge  UpdateMarioJump_done
                mov  [marioSpeedY], ax

UpdateMarioJump_done:
                pop  ax
                pop  bp
                ret

; ApplyMarioGravity - pulls mario down
; input: none
ApplyMarioGravity:
                push bp
                mov  bp, sp

                ; add gravity, not faster than max fall
                add  word [marioSpeedY], GRAVITY
                cmp  word [marioSpeedY], MAX_FALL
                jle  ApplyMarioGravity_done
                mov  word [marioSpeedY], MAX_FALL

ApplyMarioGravity_done:
                pop  bp
                ret

; MoveBySpeed - adds a speed to a position
; input: [bp+4] address of position (word, then fraction byte),
;        [bp+6] speed (8.8)
MoveBySpeed:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                mov  bx, [bp+4]
                mov  ax, [bp+6]

                ; whole part of speed with its sign in dx
                mov  dl, ah
                mov  dh, 0
                test dl, SIGN_BIT
                jz   MoveBySpeed_add
                mov  dh, ALL_ONES

MoveBySpeed_add:
                ; add fraction, then whole part with the carry
                add  [bx+2], al
                adc  [bx], dx

                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  4

; MoveMarioX - moves mario left/right and stops at walls
; input: none
MoveMarioX:
                push bp
                mov  bp, sp
                push ax

                ; x = x + speed
                push word [marioSpeedX]
                mov  ax, marioX
                push ax
                call MoveBySpeed

                ; not past the right end of the level
                cmp  word [marioX], MARIO_MAX_X
                jle  MoveMarioX_walls
                mov  word [marioX], MARIO_MAX_X
                mov  byte [marioXFrac], 0
                mov  word [marioSpeedX], 0

MoveMarioX_walls:
                call CheckMarioWalls

                pop  ax
                pop  bp
                ret

; MoveMarioY - moves mario up/down, checks head and feet
; input: none
MoveMarioY:
                push bp
                mov  bp, sp
                push ax

                ; remember y for the stomp test
                mov  ax, [marioY]
                mov  [marioPrevY], ax

                ; y = y + speed
                push word [marioSpeedY]
                mov  ax, marioY
                push ax
                call MoveBySpeed

                ; going up: check head, else check feet
                cmp  word [marioSpeedY], 0
                jl   MoveMarioY_head
                call CheckMarioFeet
                jmp  MoveMarioY_done

MoveMarioY_head:
                call CheckMarioHead

MoveMarioY_done:
                pop  ax
                pop  bp
                ret

; GetMarioHeight - height of mario in pixels
; input: none
; output: AX = 16 or 32
GetMarioHeight:
                push bp
                mov  bp, sp

                mov  ax, SMALL_H
                cmp  byte [marioForm], FORM_SUPER
                jne  GetMarioHeight_done
                mov  ax, SUPER_H

GetMarioHeight_done:
                pop  bp
                ret


; ===== UPDATE: TILE COLLISION =====

; IsSolidTile - can mario stand on this tile?
; input: [bp+4] tile code
; output: AX = TRUE or FALSE
IsSolidTile:
                push bp
                mov  bp, sp

                ; tiles from ground to stair are solid
                mov  ax, FALSE
                cmp  word [bp+4], T_GROUND
                jb   IsSolidTile_done
                cmp  word [bp+4], T_STAIR
                ja   IsSolidTile_done
                mov  ax, TRUE

IsSolidTile_done:
                pop  bp
                ret  2

; IsSolidAt - is there a solid tile at this pixel?
; input: [bp+4] x, [bp+6] y
; output: AX = TRUE or FALSE
IsSolidAt:
                push bp
                mov  bp, sp

                push word [bp+6]
                push word [bp+4]
                call GetTile
                push ax
                call IsSolidTile

                pop  bp
                ret  4

; IsSideBlocked - is mario's side touching a wall?
; input: [bp+4] x of the side
; output: AX = TRUE or FALSE
IsSideBlocked:
                push bp
                mov  bp, sp
                push bx
                push dx

                ; check top of mario
                push word [marioY]
                push word [bp+4]
                call IsSolidAt
                cmp  ax, TRUE
                je   IsSideBlocked_done

                ; check middle of mario
                call GetMarioHeight
                mov  dx, ax                 ; dx = height
                shr  ax, 1
                add  ax, [marioY]
                push ax
                push word [bp+4]
                call IsSolidAt
                cmp  ax, TRUE
                je   IsSideBlocked_done

                ; check bottom of mario
                mov  bx, [marioY]
                add  bx, dx
                dec  bx
                push bx
                push word [bp+4]
                call IsSolidAt

IsSideBlocked_done:
                pop  dx
                pop  bx
                pop  bp
                ret  2

; CheckMarioWalls - stops mario at walls
; input: none
CheckMarioWalls:
                push bp
                mov  bp, sp
                push ax

                cmp  word [marioSpeedX], 0
                je   CheckMarioWalls_done
                jl   CheckMarioWalls_left

                ; moving right: check right side
                mov  ax, [marioX]
                add  ax, HIT_RIGHT
                push ax
                call IsSideBlocked
                cmp  ax, TRUE
                jne  CheckMarioWalls_done

                ; put mario just left of the wall
                mov  ax, [marioX]
                add  ax, HIT_RIGHT
                and  ax, TILE_ALIGN
                sub  ax, HIT_RIGHT + 1
                jmp  CheckMarioWalls_stop

CheckMarioWalls_left:
                ; moving left: check left side
                mov  ax, [marioX]
                add  ax, HIT_LEFT
                push ax
                call IsSideBlocked
                cmp  ax, TRUE
                jne  CheckMarioWalls_done

                ; put mario just right of the wall
                mov  ax, [marioX]
                add  ax, HIT_LEFT
                and  ax, TILE_ALIGN
                add  ax, TILE_SIZE - HIT_LEFT

CheckMarioWalls_stop:
                mov  [marioX], ax
                mov  byte [marioXFrac], 0
                mov  word [marioSpeedX], 0

CheckMarioWalls_done:
                pop  ax
                pop  bp
                ret

; CheckMarioFeet - lands mario on the ground
; input: none
CheckMarioFeet:
                push bp
                mov  bp, sp
                push ax
                push dx

                ; dx = first pixel under mario's feet
                call GetMarioHeight
                add  ax, [marioY]
                mov  dx, ax

                ; check left foot
                push dx
                mov  ax, [marioX]
                add  ax, HIT_LEFT
                push ax
                call IsSolidAt
                cmp  ax, TRUE
                je   CheckMarioFeet_land

                ; check right foot
                push dx
                mov  ax, [marioX]
                add  ax, HIT_RIGHT
                push ax
                call IsSolidAt
                cmp  ax, TRUE
                je   CheckMarioFeet_land

                ; nothing under mario
                mov  byte [isOnGround], FALSE
                jmp  CheckMarioFeet_done

CheckMarioFeet_land:
                ; stand on top of the tile
                and  dx, TILE_ALIGN
                call GetMarioHeight
                sub  dx, ax
                mov  [marioY], dx
                mov  byte [marioYFrac], 0
                mov  word [marioSpeedY], 0
                mov  byte [isOnGround], TRUE
                mov  byte [stompChain], 0

CheckMarioFeet_done:
                pop  dx
                pop  ax
                pop  bp
                ret

; CheckMarioHead - stops mario when his head hits a block
; input: none
CheckMarioHead:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx

                ; check left of head (bx = x that hit)
                mov  bx, [marioX]
                add  bx, HIT_LEFT
                push word [marioY]
                push bx
                call IsSolidAt
                cmp  ax, TRUE
                je   CheckMarioHead_hit

                ; check right of head
                mov  bx, [marioX]
                add  bx, HIT_RIGHT
                push word [marioY]
                push bx
                call IsSolidAt
                cmp  ax, TRUE
                jne  CheckMarioHead_done

CheckMarioHead_hit:
                ; use the block over the middle of the head if it is solid
                mov  ax, [marioX]
                add  ax, HIT_CENTER
                push word [marioY]
                push ax
                call IsSolidAt
                cmp  ax, TRUE
                jne  CheckMarioHead_block
                mov  bx, [marioX]
                add  bx, HIT_CENTER

CheckMarioHead_block:
                ; hit that block
                mov  ax, [marioY]
                mov  cl, TILE_SHIFT
                sar  ax, cl
                push ax                     ; tile row
                sar  bx, cl
                push bx                     ; tile column
                call HitBlock

                ; put mario under the block and start falling
                mov  ax, [marioY]
                and  ax, TILE_ALIGN
                add  ax, TILE_SIZE
                mov  [marioY], ax
                mov  byte [marioYFrac], 0
                mov  word [marioSpeedY], 0

CheckMarioHead_done:
                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret


; ===== UPDATE: ENTITY COLLISION =====

; RectsOverlap - do two boxes touch?
; input: [bp+4] x1, [bp+6] y1, [bp+8] w1, [bp+10] h1,
;        [bp+12] x2, [bp+14] y2, [bp+16] w2, [bp+18] h2
; output: AX = TRUE or FALSE
RectsOverlap:
                push bp
                mov  bp, sp
                push bx

                mov  ax, FALSE

                ; x1 < x2 + w2
                mov  bx, [bp+12]
                add  bx, [bp+16]
                cmp  [bp+4], bx
                jge  RectsOverlap_done

                ; x2 < x1 + w1
                mov  bx, [bp+4]
                add  bx, [bp+8]
                cmp  [bp+12], bx
                jge  RectsOverlap_done

                ; y1 < y2 + h2
                mov  bx, [bp+14]
                add  bx, [bp+18]
                cmp  [bp+6], bx
                jge  RectsOverlap_done

                ; y2 < y1 + h1
                mov  bx, [bp+6]
                add  bx, [bp+10]
                cmp  [bp+14], bx
                jge  RectsOverlap_done

                mov  ax, TRUE

RectsOverlap_done:
                pop  bx
                pop  bp
                ret  16

; MarioTouches - does mario touch an enemy or item?
; input: [bp+4] address of the record
; output: AX = TRUE or FALSE
MarioTouches:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]

                ; box of the enemy (16 x 16)
                mov  ax, ENTITY_H
                push ax
                mov  ax, ENTITY_W
                push ax
                push word [bx+E_Y]
                push word [bx+E_X]

                ; box of mario (hitbox 12 wide)
                call GetMarioHeight
                push ax
                mov  ax, HIT_WIDTH
                push ax
                push word [marioY]
                mov  ax, [marioX]
                add  ax, HIT_LEFT
                push ax
                call RectsOverlap

                pop  bx
                pop  bp
                ret  2

; IsStomp - is mario landing on top of an enemy?
; input: [bp+4] address of the enemy
; output: AX = TRUE or FALSE
IsStomp:
                push bp
                mov  bp, sp
                push bx
                push dx

                mov  bx, [bp+4]
                mov  dx, FALSE

                ; mario must be moving down
                cmp  word [marioSpeedY], 0
                jle  IsStomp_done

                ; last frame his feet were above the enemy's upper half
                call GetMarioHeight
                add  ax, [marioPrevY]
                dec  ax                     ; feet last frame
                mov  bx, [bx+E_Y]
                add  bx, STOMP_LINE
                cmp  ax, bx
                jge  IsStomp_done
                mov  dx, TRUE

IsStomp_done:
                mov  ax, dx
                pop  dx
                pop  bx
                pop  bp
                ret  2

; IsPoleAt - is there a flag pole at this pixel?
; input: [bp+4] x, [bp+6] y
; output: AX = TRUE or FALSE
IsPoleAt:
                push bp
                mov  bp, sp

                push word [bp+6]
                push word [bp+4]
                call GetTile

                ; pole or pole with flag
                cmp  ax, T_FLAG
                je   IsPoleAt_yes
                cmp  ax, T_FLAG_TOP
                je   IsPoleAt_yes
                mov  ax, FALSE
                jmp  IsPoleAt_done

IsPoleAt_yes:
                mov  ax, TRUE

IsPoleAt_done:
                pop  bp
                ret  4

; IsTouchingPole - does mario's right side touch the pole?
; input: none
; output: AX = TRUE or FALSE
IsTouchingPole:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [marioX]
                add  bx, HIT_RIGHT          ; right side of mario

                ; check top
                push word [marioY]
                push bx
                call IsPoleAt
                cmp  ax, TRUE
                je   IsTouchingPole_done

                ; check bottom
                call GetMarioHeight
                add  ax, [marioY]
                dec  ax
                push ax
                push bx
                call IsPoleAt

IsTouchingPole_done:
                pop  bx
                pop  bp
                ret


; ===== UPDATE: ENEMIES =====

; ResetEnemies - puts all enemies back at the start
; input: none
ResetEnemies:
                push bp
                mov  bp, sp
                push cx
                push si
                push di
                push es

                ; copy enemyStart to enemyTable
                push ds
                pop  es
                mov  si, enemyStart
                mov  di, enemyTable
                mov  cx, ENEMY_TABLE_BYTES
                cld
                rep  movsb

                pop  es
                pop  di
                pop  si
                pop  cx
                pop  bp
                ret

; UpdateEnemies - moves every enemy
; input: none
UpdateEnemies:
                push bp
                mov  bp, sp
                push bx
                push cx

                ; update each record
                mov  bx, enemyTable
                mov  cx, MAX_ENEMIES
UpdateEnemies_loop:
                push bx
                call UpdateEnemy
                add  bx, ENTITY_SIZE
                loop UpdateEnemies_loop

                ; enemies that bump into each other
                call CheckEnemyPairs

                pop  cx
                pop  bx
                pop  bp
                ret

; UpdateEnemy - moves one enemy
; input: [bp+4] address of the enemy
UpdateEnemy:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]

                ; empty record
                cmp  byte [bx+E_TYPE], TYPE_NONE
                je   UpdateEnemy_done

                ; waiting: start when near the screen
                cmp  byte [bx+E_STATE], ES_WAITING
                jne  UpdateEnemy_flat
                push bx
                call WakeEnemy
                jmp  UpdateEnemy_done

UpdateEnemy_flat:
                ; flat goomba: wait, then remove
                cmp  byte [bx+E_STATE], ES_FLAT
                jne  UpdateEnemy_grace
                dec  word [bx+E_TIMER]
                jnz  UpdateEnemy_done
                mov  byte [bx+E_TYPE], TYPE_NONE
                jmp  UpdateEnemy_done

UpdateEnemy_grace:
                ; kick grace time goes down
                cmp  word [bx+E_TIMER], 0
                je   UpdateEnemy_move
                dec  word [bx+E_TIMER]

UpdateEnemy_move:
                ; walk, fall, and remove if gone
                push bx
                call MoveEntityX
                push bx
                call FallEntity
                push bx
                call RemoveIfGone

UpdateEnemy_done:
                pop  bx
                pop  bp
                ret  2

; WakeEnemy - starts an enemy when it is one tile from the screen
; input: [bp+4] address of the enemy
WakeEnemy:
                push bp
                mov  bp, sp
                push ax
                push bx

                mov  bx, [bp+4]

                ; x < camera + 320 + 16 ?
                mov  ax, [cameraX]
                add  ax, SCREEN_W + TILE_SIZE
                cmp  [bx+E_X], ax
                jge  WakeEnemy_done
                mov  byte [bx+E_STATE], ES_WALKING

WakeEnemy_done:
                pop  bx
                pop  ax
                pop  bp
                ret  2

; EntitySpeedX - left/right speed of an enemy or item
; input: [bp+4] address of the record
; output: AX = speed (minus = left)
EntitySpeedX:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]
                mov  ax, 0

                ; mushroom
                cmp  byte [bx+E_TYPE], TYPE_MUSHROOM
                jne  EntitySpeedX_slide
                mov  ax, MUSHROOM_SPEED
                jmp  EntitySpeedX_dir

EntitySpeedX_slide:
                ; sliding shell
                cmp  byte [bx+E_STATE], ES_SLIDING
                jne  EntitySpeedX_walk
                mov  ax, SHELL_SPEED
                jmp  EntitySpeedX_dir

EntitySpeedX_walk:
                ; walking goomba or koopa
                cmp  byte [bx+E_STATE], ES_WALKING
                jne  EntitySpeedX_done
                mov  ax, GOOMBA_SPEED
                cmp  byte [bx+E_TYPE], TYPE_KOOPA
                jne  EntitySpeedX_dir
                mov  ax, KOOPA_SPEED

EntitySpeedX_dir:
                ; going left = minus speed
                cmp  byte [bx+E_DIR], DIR_LEFT
                jne  EntitySpeedX_done
                neg  ax

EntitySpeedX_done:
                pop  bx
                pop  bp
                ret  2

; MoveEntityX - moves an enemy or item left/right
; input: [bp+4] address of the record
MoveEntityX:
                push bp
                mov  bp, sp
                push ax
                push bx

                mov  bx, [bp+4]

                ; not moving = nothing to do
                push bx
                call EntitySpeedX
                cmp  ax, 0
                je   MoveEntityX_done

                ; x = x + speed
                push ax
                mov  ax, bx
                add  ax, E_X
                push ax
                call MoveBySpeed

                ; turn at walls
                push bx
                call CheckEntityWall

                ; walking koopas also turn at edges
                cmp  byte [bx+E_TYPE], TYPE_KOOPA
                jne  MoveEntityX_done
                cmp  byte [bx+E_STATE], ES_WALKING
                jne  MoveEntityX_done
                push bx
                call CheckEntityLedge

MoveEntityX_done:
                pop  bx
                pop  ax
                pop  bp
                ret  2

; TurnEntity - turns an enemy or item around
; input: [bp+4] address of the record
TurnEntity:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]
                cmp  byte [bx+E_DIR], DIR_LEFT
                je   TurnEntity_right
                mov  byte [bx+E_DIR], DIR_LEFT
                jmp  TurnEntity_done

TurnEntity_right:
                mov  byte [bx+E_DIR], DIR_RIGHT

TurnEntity_done:
                pop  bx
                pop  bp
                ret  2

; CheckEntityWall - turns around at a wall
; input: [bp+4] address of the record
CheckEntityWall:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                mov  bx, [bp+4]

                ; front side x (right side when going right)
                mov  ax, [bx+E_X]
                cmp  byte [bx+E_DIR], DIR_RIGHT
                jne  CheckEntityWall_test
                add  ax, ENTITY_RIGHT

CheckEntityWall_test:
                ; wall at the middle height?
                mov  dx, [bx+E_Y]
                add  dx, ENTITY_MIDDLE
                push dx
                push ax
                call IsSolidAt
                cmp  ax, TRUE
                jne  CheckEntityWall_done

                ; step back out of the wall
                mov  ax, [bx+E_X]
                cmp  byte [bx+E_DIR], DIR_RIGHT
                jne  CheckEntityWall_fromLeft
                add  ax, ENTITY_RIGHT
                and  ax, TILE_ALIGN
                sub  ax, ENTITY_W
                jmp  CheckEntityWall_turn

CheckEntityWall_fromLeft:
                and  ax, TILE_ALIGN
                add  ax, TILE_SIZE

CheckEntityWall_turn:
                mov  [bx+E_X], ax
                mov  byte [bx+E_XFRAC], 0
                push bx
                call TurnEntity

CheckEntityWall_done:
                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  2

; CheckEntityLedge - turns around at the edge of a platform
; input: [bp+4] address of the record
CheckEntityLedge:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                mov  bx, [bp+4]

                ; only when standing on something
                cmp  word [bx+E_SPEEDY], 0
                jne  CheckEntityLedge_done

                ; front foot x
                mov  ax, [bx+E_X]
                cmp  byte [bx+E_DIR], DIR_RIGHT
                jne  CheckEntityLedge_test
                add  ax, ENTITY_RIGHT

CheckEntityLedge_test:
                ; ground under the front foot?
                mov  dx, [bx+E_Y]
                add  dx, ENTITY_H
                push dx
                push ax
                call IsSolidAt
                cmp  ax, TRUE
                je   CheckEntityLedge_done

                ; no ground: turn around
                push bx
                call TurnEntity

CheckEntityLedge_done:
                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  2

; FallEntity - gravity for an enemy or item
; input: [bp+4] address of the record
FallEntity:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                mov  bx, [bp+4]

                ; add gravity, not faster than max fall
                add  word [bx+E_SPEEDY], GRAVITY
                cmp  word [bx+E_SPEEDY], MAX_FALL
                jle  FallEntity_move
                mov  word [bx+E_SPEEDY], MAX_FALL

FallEntity_move:
                ; y = y + speed
                push word [bx+E_SPEEDY]
                mov  ax, bx
                add  ax, E_Y
                push ax
                call MoveBySpeed

                ; dx = first pixel under the feet
                mov  dx, [bx+E_Y]
                add  dx, ENTITY_H

                ; check left and right foot
                push dx
                mov  ax, [bx+E_X]
                add  ax, FOOT_LEFT
                push ax
                call IsSolidAt
                cmp  ax, TRUE
                je   FallEntity_land
                push dx
                mov  ax, [bx+E_X]
                add  ax, FOOT_RIGHT
                push ax
                call IsSolidAt
                cmp  ax, TRUE
                jne  FallEntity_done

FallEntity_land:
                ; stand on top of the tile
                and  dx, TILE_ALIGN
                sub  dx, ENTITY_H
                mov  [bx+E_Y], dx
                mov  byte [bx+E_YFRAC], 0
                mov  word [bx+E_SPEEDY], 0

FallEntity_done:
                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  2

; RemoveIfGone - removes an enemy that fell or is far behind
; input: [bp+4] address of the enemy
RemoveIfGone:
                push bp
                mov  bp, sp
                push ax
                push bx

                mov  bx, [bp+4]

                ; fell below the map
                cmp  word [bx+E_Y], PIT_Y
                jge  RemoveIfGone_remove

                ; more than 32 pixels left of the screen
                mov  ax, [cameraX]
                sub  ax, LEFT_BEHIND
                cmp  [bx+E_X], ax
                jge  RemoveIfGone_done

RemoveIfGone_remove:
                mov  byte [bx+E_TYPE], TYPE_NONE

RemoveIfGone_done:
                pop  bx
                pop  ax
                pop  bp
                ret  2

; IsEnemyMoving - is this enemy alive and on the screen?
; input: [bp+4] address of the enemy
; output: AX = TRUE or FALSE
IsEnemyMoving:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]
                mov  ax, FALSE

                ; empty, waiting or flat = no
                cmp  byte [bx+E_TYPE], TYPE_NONE
                je   IsEnemyMoving_done
                cmp  byte [bx+E_STATE], ES_WAITING
                je   IsEnemyMoving_done
                cmp  byte [bx+E_STATE], ES_FLAT
                je   IsEnemyMoving_done
                mov  ax, TRUE

IsEnemyMoving_done:
                pop  bx
                pop  bp
                ret  2

; EntitiesTouch - do two enemies touch?
; input: [bp+4] first enemy, [bp+6] second enemy
; output: AX = TRUE or FALSE
EntitiesTouch:
                push bp
                mov  bp, sp
                push bx
                push si

                mov  si, [bp+4]
                mov  bx, [bp+6]

                ; second box
                mov  ax, ENTITY_H
                push ax
                mov  ax, ENTITY_W
                push ax
                push word [bx+E_Y]
                push word [bx+E_X]

                ; first box
                mov  ax, ENTITY_H
                push ax
                mov  ax, ENTITY_W
                push ax
                push word [si+E_Y]
                push word [si+E_X]
                call RectsOverlap

                pop  si
                pop  bx
                pop  bp
                ret  4

; CheckEnemyPairs - checks every pair of enemies
; input: none
CheckEnemyPairs:
                push bp
                mov  bp, sp
                push si
                push di

                mov  si, enemyTable
CheckEnemyPairs_outer:
                cmp  si, enemyTable + ENEMY_TABLE_BYTES
                jae  CheckEnemyPairs_done

                ; every enemy after si
                mov  di, si
                add  di, ENTITY_SIZE
CheckEnemyPairs_inner:
                cmp  di, enemyTable + ENEMY_TABLE_BYTES
                jae  CheckEnemyPairs_next
                push di
                push si
                call EnemyMeetsEnemy
                add  di, ENTITY_SIZE
                jmp  CheckEnemyPairs_inner

CheckEnemyPairs_next:
                add  si, ENTITY_SIZE
                jmp  CheckEnemyPairs_outer

CheckEnemyPairs_done:
                pop  di
                pop  si
                pop  bp
                ret

; EnemyMeetsEnemy - two enemies touch: shell kill or turn around
; input: [bp+4] first enemy, [bp+6] second enemy
EnemyMeetsEnemy:
                push bp
                mov  bp, sp
                push ax
                push si
                push di

                mov  si, [bp+4]
                mov  di, [bp+6]

                ; both must be moving
                push si
                call IsEnemyMoving
                cmp  ax, TRUE
                jne  EnemyMeetsEnemy_done
                push di
                call IsEnemyMoving
                cmp  ax, TRUE
                jne  EnemyMeetsEnemy_done

                ; do they touch?
                push di
                push si
                call EntitiesTouch
                cmp  ax, TRUE
                jne  EnemyMeetsEnemy_done

                ; first is a sliding shell: second dies
                cmp  byte [si+E_STATE], ES_SLIDING
                jne  EnemyMeetsEnemy_second
                push di
                call ShellKills
                jmp  EnemyMeetsEnemy_done

EnemyMeetsEnemy_second:
                ; second is a sliding shell: first dies
                cmp  byte [di+E_STATE], ES_SLIDING
                jne  EnemyMeetsEnemy_turn
                push si
                call ShellKills
                jmp  EnemyMeetsEnemy_done

EnemyMeetsEnemy_turn:
                ; walk away from each other
                push di
                push si
                call TurnApart

EnemyMeetsEnemy_done:
                pop  di
                pop  si
                pop  ax
                pop  bp
                ret  4

; ShellKills - a sliding shell removes an enemy (+500)
; input: [bp+4] address of the enemy hit
ShellKills:
                push bp
                mov  bp, sp
                push ax
                push bx

                mov  bx, [bp+4]
                mov  byte [bx+E_TYPE], TYPE_NONE

                ; add 500 to score
                mov  ax, POINTS_SHELL_KILL
                push ax
                call AddScore

                pop  bx
                pop  ax
                pop  bp
                ret  2

; TurnApart - makes two enemies face away from each other
; input: [bp+4] first enemy, [bp+6] second enemy
TurnApart:
                push bp
                mov  bp, sp
                push ax
                push si
                push di

                mov  si, [bp+4]
                mov  di, [bp+6]

                ; first on the left: first goes left, second goes right
                mov  ax, [si+E_X]
                cmp  ax, [di+E_X]
                jge  TurnApart_firstRight
                mov  byte [si+E_DIR], DIR_LEFT
                mov  byte [di+E_DIR], DIR_RIGHT
                jmp  TurnApart_done

TurnApart_firstRight:
                mov  byte [si+E_DIR], DIR_RIGHT
                mov  byte [di+E_DIR], DIR_LEFT

TurnApart_done:
                pop  di
                pop  si
                pop  ax
                pop  bp
                ret  4


; ===== UPDATE: MARIO AND ENEMIES =====

; CheckMarioEnemies - mario against every enemy
; input: none
CheckMarioEnemies:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx

                mov  bx, enemyTable
                mov  cx, MAX_ENEMIES
CheckMarioEnemies_loop:
                push bx
                call MarioMeetsEnemy

                ; only one stomp per frame
                cmp  ax, TRUE
                je   CheckMarioEnemies_done

                ; stop if mario died
                cmp  word [gameState], ST_PLAYING
                jne  CheckMarioEnemies_done

                add  bx, ENTITY_SIZE
                loop CheckMarioEnemies_loop

CheckMarioEnemies_done:
                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret

; MarioMeetsEnemy - stomp, kick or hurt
; input: [bp+4] address of the enemy
; output: AX = TRUE if mario stomped it
MarioMeetsEnemy:
                push bp
                mov  bp, sp
                push bx
                push dx

                mov  bx, [bp+4]
                mov  dx, FALSE

                ; only moving enemies
                push bx
                call IsEnemyMoving
                cmp  ax, TRUE
                jne  MarioMeetsEnemy_done

                ; a just kicked shell ignores mario
                cmp  byte [bx+E_STATE], ES_SLIDING
                jne  MarioMeetsEnemy_touch
                cmp  word [bx+E_TIMER], 0
                jne  MarioMeetsEnemy_done

MarioMeetsEnemy_touch:
                ; check if enemy is touched
                push bx
                call MarioTouches
                cmp  ax, TRUE
                jne  MarioMeetsEnemy_done

                ; landed on top = stomp
                push bx
                call IsStomp
                cmp  ax, TRUE
                jne  MarioMeetsEnemy_side
                push bx
                call StompEnemy
                mov  dx, TRUE
                jmp  MarioMeetsEnemy_done

MarioMeetsEnemy_side:
                ; still shell from the side: kick it
                cmp  byte [bx+E_STATE], ES_SHELL
                jne  MarioMeetsEnemy_hurt
                push bx
                call KickShell
                jmp  MarioMeetsEnemy_done

MarioMeetsEnemy_hurt:
                call HurtMario

MarioMeetsEnemy_done:
                mov  ax, dx
                pop  dx
                pop  bx
                pop  bp
                ret  2

; StompEnemy - mario lands on an enemy
; input: [bp+4] address of the enemy
StompEnemy:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]

                ; still shell: kick it
                cmp  byte [bx+E_STATE], ES_SHELL
                jne  StompEnemy_goomba
                push bx
                call KickShell
                jmp  StompEnemy_bounce

StompEnemy_goomba:
                ; goomba becomes flat
                cmp  byte [bx+E_TYPE], TYPE_GOOMBA
                jne  StompEnemy_shell
                mov  byte [bx+E_STATE], ES_FLAT
                mov  word [bx+E_TIMER], FLAT_TICKS
                jmp  StompEnemy_points

StompEnemy_shell:
                ; koopa or sliding shell becomes a still shell
                mov  byte [bx+E_STATE], ES_SHELL
                mov  word [bx+E_TIMER], 0

StompEnemy_points:
                call AddStompPoints

StompEnemy_bounce:
                call BounceMario

                pop  bx
                pop  bp
                ret  2

; KickShell - kicks a still shell away from mario (+400)
; input: [bp+4] address of the shell
KickShell:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                mov  bx, [bp+4]

                ; mario left of the shell: shell goes right
                mov  ax, [marioX]
                add  ax, HIT_CENTER
                mov  dx, [bx+E_X]
                add  dx, ENTITY_MIDDLE
                mov  byte [bx+E_DIR], DIR_RIGHT
                cmp  ax, dx
                jl   KickShell_slide
                mov  byte [bx+E_DIR], DIR_LEFT

KickShell_slide:
                ; slide, and ignore mario for a few frames
                mov  byte [bx+E_STATE], ES_SLIDING
                mov  word [bx+E_TIMER], KICK_GRACE

                ; add 400 to score
                mov  ax, POINTS_KICK
                push ax
                call AddScore

                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  2

; BounceMario - mario jumps up after a stomp
; input: none
BounceMario:
                push bp
                mov  bp, sp

                ; higher bounce when space is held
                mov  word [marioSpeedY], STOMP_BOUNCE
                cmp  byte [jumpPressed], TRUE
                jne  BounceMario_done
                mov  word [marioSpeedY], STOMP_HIGH

BounceMario_done:
                mov  byte [isOnGround], FALSE
                pop  bp
                ret

; AddStompPoints - points for a stomp, more for each stomp in one jump
; input: none
AddStompPoints:
                push bp
                mov  bp, sp
                push bx

                ; chain number
                mov  bl, [stompChain]
                mov  bh, 0

                ; 11th stomp and more: one life
                cmp  bx, CHAIN_ONE_UP
                jb   AddStompPoints_score
                call AddLife
                jmp  AddStompPoints_next

AddStompPoints_score:
                ; points from the table
                shl  bx, 1
                push word [stompPoints+bx]
                call AddScore

AddStompPoints_next:
                ; chain + 1
                cmp  byte [stompChain], CHAIN_ONE_UP
                jae  AddStompPoints_done
                inc  byte [stompChain]

AddStompPoints_done:
                pop  bx
                pop  bp
                ret

; HurtMario - enemy touched mario
; input: none
HurtMario:
                push bp
                mov  bp, sp
                push ax

                ; blinking = nothing happens
                cmp  word [invulnTimer], 0
                jne  HurtMario_done

                ; small mario dies
                cmp  byte [marioHealth], MAX_HP
                jne  HurtMario_die

                ; super mario becomes small and blinks
                mov  byte [marioHealth], SMALL_HP
                mov  ax, FORM_SMALL
                push ax
                call SetMarioForm
                mov  word [invulnTimer], BLINKING_TICKS
                jmp  HurtMario_done

HurtMario_die:
                mov  ax, FALSE              ; not a pit
                push ax
                call KillMario

HurtMario_done:
                pop  ax
                pop  bp
                ret

; SetMarioForm - small or super, feet stay in place
; input: [bp+4] new form
SetMarioForm:
                push bp
                mov  bp, sp
                push ax
                push dx

                ; feet = y + old height
                call GetMarioHeight
                add  ax, [marioY]
                mov  dx, ax

                ; change the form
                mov  al, [bp+4]
                mov  [marioForm], al

                ; y = feet - new height
                call GetMarioHeight
                sub  dx, ax
                mov  [marioY], dx

                pop  dx
                pop  ax
                pop  bp
                ret  2


; ===== UPDATE: SCORE =====

; AddScore - adds points to the 32-bit score
; input: [bp+4] points
AddScore:
                push bp
                mov  bp, sp
                push ax

                ; add low word, then carry to high word
                mov  ax, [bp+4]
                add  [scoreLow], ax
                adc  word [scoreHigh], 0

                ; not more than 999999
                cmp  word [scoreHigh], SCORE_MAX_HIGH
                jb   AddScore_done
                ja   AddScore_clamp
                cmp  word [scoreLow], SCORE_MAX_LOW
                jbe  AddScore_done

AddScore_clamp:
                mov  word [scoreHigh], SCORE_MAX_HIGH
                mov  word [scoreLow], SCORE_MAX_LOW

AddScore_done:
                pop  ax
                pop  bp
                ret  2

; AddCoin - one more coin, 100 coins = one life
; input: none
AddCoin:
                push bp
                mov  bp, sp

                inc  byte [coinCount]
                cmp  byte [coinCount], COINS_FOR_LIFE
                jb   AddCoin_done
                mov  byte [coinCount], 0
                call AddLife

AddCoin_done:
                pop  bp
                ret

; AddLife - one more life, not more than 99
; input: none
AddLife:
                push bp
                mov  bp, sp

                cmp  byte [livesLeft], MAX_LIVES
                jae  AddLife_done
                inc  byte [livesLeft]

AddLife_done:
                pop  bp
                ret


; ===== UPDATE: GAME FLOW =====

; KillMario - mario dies, start the death animation
; input: [bp+4] TRUE = fell in a pit
KillMario:
                push bp
                mov  bp, sp

                ; freeze everything and switch state
                mov  word [gameState], ST_DYING
                mov  word [stateTimer], 0
                mov  word [marioSpeedX], 0
                mov  byte [marioHealth], 0
                mov  word [invulnTimer], 0

                ; hop up, but not for a pit
                mov  word [marioSpeedY], 0
                cmp  word [bp+4], TRUE
                je   KillMario_done
                mov  word [marioSpeedY], DEATH_HOP

KillMario_done:
                pop  bp
                ret  2

; LoseLife - one life less: life lost screen or game over
; input: none
LoseLife:
                push bp
                mov  bp, sp

                dec  byte [livesLeft]
                cmp  byte [livesLeft], 0
                je   LoseLife_over

                ; lives left: show them, then restart
                mov  word [gameState], ST_LIFE_LOST
                mov  word [stateTimer], 0
                jmp  LoseLife_done

LoseLife_over:
                mov  word [gameState], ST_GAME_OVER

LoseLife_done:
                pop  bp
                ret

; CheckWinOrDeath - pit, clock and flag pole
; input: none
CheckWinOrDeath:
                push bp
                mov  bp, sp
                push ax

                ; fell in a pit
                cmp  word [marioY], PIT_Y
                jl   CheckWinOrDeath_time
                mov  ax, TRUE
                push ax
                call KillMario
                jmp  CheckWinOrDeath_done

CheckWinOrDeath_time:
                ; clock reached 0
                cmp  word [timeLeft], 0
                jne  CheckWinOrDeath_flag
                mov  ax, FALSE
                push ax
                call KillMario
                jmp  CheckWinOrDeath_done

CheckWinOrDeath_flag:
                ; touched the flag pole
                call IsTouchingPole
                cmp  ax, TRUE
                jne  CheckWinOrDeath_done
                call StartWin

CheckWinOrDeath_done:
                pop  ax
                pop  bp
                ret

; StartWin - flag points, mario holds the pole
; input: none
StartWin:
                push bp
                mov  bp, sp
                push ax
                push cx

                ; feet row = (y + height - 1) / 16
                call GetMarioHeight
                add  ax, [marioY]
                dec  ax
                mov  cl, TILE_SHIFT
                sar  ax, cl
                push ax
                call GetFlagPoints
                push ax
                call AddScore

                ; put mario next to the pole
                mov  ax, [marioX]
                add  ax, HIT_RIGHT
                and  ax, TILE_ALIGN
                sub  ax, POLE_OFFSET
                mov  [marioX], ax
                mov  byte [marioXFrac], 0
                mov  word [marioSpeedX], 0
                mov  word [marioSpeedY], 0
                mov  byte [marioFacing], FACE_RIGHT

                ; start the win steps
                mov  word [gameState], ST_WIN
                mov  byte [winPhase], WIN_SLIDE
                mov  word [stateTimer], 0

                pop  cx
                pop  ax
                pop  bp
                ret

; GetFlagPoints - points for the height on the pole
; input: [bp+4] map row of mario's feet
; output: AX = points
GetFlagPoints:
                push bp
                mov  bp, sp

                mov  ax, FLAG_POINTS_TOP
                cmp  word [bp+4], FLAG_ROW_TOP
                jle  GetFlagPoints_done
                mov  ax, FLAG_POINTS_HIGH
                cmp  word [bp+4], FLAG_ROW_HIGH
                jle  GetFlagPoints_done
                mov  ax, FLAG_POINTS_MID
                cmp  word [bp+4], FLAG_ROW_MID
                jle  GetFlagPoints_done
                mov  ax, FLAG_POINTS_LOW
                cmp  word [bp+4], FLAG_ROW_LOW
                jle  GetFlagPoints_done
                mov  ax, FLAG_POINTS_BOTTOM

GetFlagPoints_done:
                pop  bp
                ret  2

; FinishLevel - time bonus, then level complete screen
; input: none
FinishLevel:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                ; bonus = time left * 50
                mov  ax, [timeLeft]
                mov  bx, TIME_BONUS
                mul  bx
                mov  [levelBonus], ax
                push ax
                call AddScore

                mov  word [gameState], ST_LEVEL_DONE

                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret

; GoToTitle - back to the title screen
; input: none
GoToTitle:
                push bp
                mov  bp, sp

                ; fresh level behind the title
                call NewGame
                mov  byte [menuSelection], MENU_START
                mov  word [gameState], ST_TITLE

                pop  bp
                ret

; NewGame - score, coins and lives back to start, then reset the level
; input: none
NewGame:
                push bp
                mov  bp, sp

                mov  word [scoreLow], 0
                mov  word [scoreHigh], 0
                mov  byte [coinCount], 0
                mov  byte [livesLeft], START_LIVES
                call ResetLevel

                pop  bp
                ret

; ResetLevel - map, enemies, items, mario, clock and camera
; input: none
ResetLevel:
                push bp
                mov  bp, sp

                call ResetMap
                call ResetEnemies
                call ClearItems
                call ResetMario

                ; clock back to 300
                mov  word [timeLeft], LEVEL_TIME
                mov  byte [ticksThisSecond], 0
                mov  byte [secondPattern], 0

                ; camera back to the start
                mov  word [cameraX], 0
                mov  word [stateTimer], 0

                pop  bp
                ret

; ResetMario - small mario standing at the start
; input: none
ResetMario:
                push bp
                mov  bp, sp

                mov  word [marioX], START_X
                mov  byte [marioXFrac], 0
                mov  word [marioY], START_Y
                mov  byte [marioYFrac], 0
                mov  word [marioPrevY], START_Y
                mov  word [marioSpeedX], 0
                mov  word [marioSpeedY], 0
                mov  byte [isOnGround], TRUE
                mov  byte [marioFacing], FACE_RIGHT
                mov  byte [marioForm], FORM_SMALL
                mov  byte [marioHealth], SMALL_HP
                mov  word [invulnTimer], 0
                mov  byte [stompChain], 0

                pop  bp
                ret

; HandleDebugKeys - T sets time to 5, C adds 99 coins
; input: none
HandleDebugKeys:
                push bp
                mov  bp, sp
                push cx

                ; T: time = 5
                cmp  byte [debugTimePressed], TRUE
                jne  HandleDebugKeys_coins
                mov  word [timeLeft], DEBUG_TIME

HandleDebugKeys_coins:
                ; C: add 99 coins one by one
                cmp  byte [debugCoinsPressed], TRUE
                jne  HandleDebugKeys_done
                mov  cx, DEBUG_COINS
HandleDebugKeys_loop:
                call AddCoin
                loop HandleDebugKeys_loop

HandleDebugKeys_done:
                pop  cx
                pop  bp
                ret


; ===== UPDATE: BLOCKS AND ITEMS =====

; HitBlock - mario's head hits a tile from below
; input: [bp+4] tile column, [bp+6] tile row
HitBlock:
                push bp
                mov  bp, sp
                push ax

                ; which tile was hit?
                push word [bp+6]
                push word [bp+4]
                call GetMapTile
                cmp  ax, T_BRICK
                je   HitBlock_brick
                cmp  ax, T_QCOIN
                je   HitBlock_coin
                cmp  ax, T_QMUSH
                je   HitBlock_mushroom
                jmp  HitBlock_done

HitBlock_brick:
                ; only super mario breaks bricks
                cmp  byte [marioForm], FORM_SUPER
                jne  HitBlock_done
                mov  ax, T_SKY
                push ax
                push word [bp+6]
                push word [bp+4]
                call SetMapTile

                ; add 50 to score
                mov  ax, POINTS_BRICK
                push ax
                call AddScore
                jmp  HitBlock_done

HitBlock_coin:
                ; block gives its coin
                push word [bp+6]
                push word [bp+4]
                call EmptyBlock
                call CollectCoin

                ; show the coin popping out
                mov  ax, TYPE_COINPOP
                push ax
                push word [bp+6]
                push word [bp+4]
                call SpawnOnBlock
                jmp  HitBlock_done

HitBlock_mushroom:
                ; block gives a mushroom
                push word [bp+6]
                push word [bp+4]
                call EmptyBlock
                mov  ax, TYPE_MUSHROOM
                push ax
                push word [bp+6]
                push word [bp+4]
                call SpawnOnBlock

HitBlock_done:
                pop  ax
                pop  bp
                ret  4

; EmptyBlock - turns a "?" block into a used block
; input: [bp+4] tile column, [bp+6] tile row
EmptyBlock:
                push bp
                mov  bp, sp
                push ax

                mov  ax, T_EMPTY
                push ax
                push word [bp+6]
                push word [bp+4]
                call SetMapTile

                pop  ax
                pop  bp
                ret  4

; SetMapTile - changes a tile in the working map
; input: [bp+4] tile column, [bp+6] tile row, [bp+8] new tile code
SetMapTile:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                ; place = row * 60 + column
                mov  ax, [bp+6]
                mov  bx, MAP_W
                mul  bx
                add  ax, [bp+4]
                mov  bx, ax

                ; write the tile
                mov  al, [bp+8]
                mov  [workMap+bx], al

                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  6

; SpawnOnBlock - puts an item on top of a block
; input: [bp+4] tile column, [bp+6] tile row, [bp+8] item type
SpawnOnBlock:
                push bp
                mov  bp, sp
                push ax
                push cx

                mov  cl, TILE_SHIFT

                ; y = row * 16 - 16 (on top of the block)
                mov  ax, [bp+6]
                shl  ax, cl
                sub  ax, TILE_SIZE
                push ax

                ; x = column * 16
                mov  ax, [bp+4]
                shl  ax, cl
                push ax

                push word [bp+8]
                call SpawnItem

                pop  cx
                pop  ax
                pop  bp
                ret  6

; SpawnItem - puts a new item in a free record
; input: [bp+4] type, [bp+6] x, [bp+8] y
SpawnItem:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx

                ; find an empty record
                mov  bx, itemTable
                mov  cx, MAX_ITEMS
SpawnItem_find:
                cmp  byte [bx+E_TYPE], TYPE_NONE
                je   SpawnItem_fill
                add  bx, ENTITY_SIZE
                loop SpawnItem_find
                jmp  SpawnItem_done         ; table full

SpawnItem_fill:
                ; fill the record
                mov  al, [bp+4]
                mov  [bx+E_TYPE], al
                mov  byte [bx+E_STATE], ES_WALKING
                mov  ax, [bp+6]
                mov  [bx+E_X], ax
                mov  byte [bx+E_XFRAC], 0
                mov  byte [bx+E_DIR], DIR_RIGHT
                mov  ax, [bp+8]
                mov  [bx+E_Y], ax
                mov  byte [bx+E_YFRAC], 0
                mov  word [bx+E_SPEEDY], 0
                mov  word [bx+E_TIMER], COINPOP_TICKS

SpawnItem_done:
                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret  6

; ClearItems - removes all items
; input: none
ClearItems:
                push bp
                mov  bp, sp
                push ax
                push cx
                push di
                push es

                ; fill the item table with 0
                push ds
                pop  es
                mov  di, itemTable
                mov  cx, ITEM_TABLE_BYTES
                mov  al, TYPE_NONE
                cld
                rep  stosb

                pop  es
                pop  di
                pop  cx
                pop  ax
                pop  bp
                ret

; UpdateItems - moves all items
; input: none
UpdateItems:
                push bp
                mov  bp, sp
                push bx
                push cx

                mov  bx, itemTable
                mov  cx, MAX_ITEMS
UpdateItems_loop:
                push bx
                call UpdateItem
                add  bx, ENTITY_SIZE
                loop UpdateItems_loop

                pop  cx
                pop  bx
                pop  bp
                ret

; UpdateItem - moves one mushroom or popped coin
; input: [bp+4] address of the item
UpdateItem:
                push bp
                mov  bp, sp
                push ax
                push bx

                mov  bx, [bp+4]

                ; popped coin: rise, then go away
                cmp  byte [bx+E_TYPE], TYPE_COINPOP
                jne  UpdateItem_mushroom
                sub  word [bx+E_Y], COINPOP_STEP
                dec  word [bx+E_TIMER]
                jnz  UpdateItem_done
                jmp  UpdateItem_remove

UpdateItem_mushroom:
                cmp  byte [bx+E_TYPE], TYPE_MUSHROOM
                jne  UpdateItem_done

                ; move mushroom right, turn at walls, fall
                push bx
                call MoveEntityX
                push bx
                call FallEntity

                ; fell in a pit
                cmp  word [bx+E_Y], PIT_Y
                jge  UpdateItem_remove

                ; left the screen on the left
                mov  ax, [bx+E_X]
                add  ax, ENTITY_W
                cmp  ax, [cameraX]
                jge  UpdateItem_done

UpdateItem_remove:
                mov  byte [bx+E_TYPE], TYPE_NONE

UpdateItem_done:
                pop  bx
                pop  ax
                pop  bp
                ret  2

; CheckMarioItems - mario takes mushrooms
; input: none
CheckMarioItems:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx

                mov  bx, itemTable
                mov  cx, MAX_ITEMS
CheckMarioItems_loop:
                ; only mushrooms
                cmp  byte [bx+E_TYPE], TYPE_MUSHROOM
                jne  CheckMarioItems_next

                ; check if mushroom is touched
                push bx
                call MarioTouches
                cmp  ax, TRUE
                jne  CheckMarioItems_next
                mov  byte [bx+E_TYPE], TYPE_NONE
                call EatMushroom

CheckMarioItems_next:
                add  bx, ENTITY_SIZE
                loop CheckMarioItems_loop

                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret

; EatMushroom - +1000, small mario becomes super
; input: none
EatMushroom:
                push bp
                mov  bp, sp
                push ax

                ; add 1000 to score
                mov  ax, POINTS_MUSHROOM
                push ax
                call AddScore

                ; already super: only points
                cmp  byte [marioForm], FORM_SUPER
                je   EatMushroom_done
                mov  byte [marioHealth], MAX_HP
                mov  ax, FORM_SUPER
                push ax
                call SetMarioForm

EatMushroom_done:
                pop  ax
                pop  bp
                ret

; CollectCoin - +200 and one more coin
; input: none
CollectCoin:
                push bp
                mov  bp, sp
                push ax

                ; add 200 to score
                mov  ax, POINTS_COIN
                push ax
                call AddScore
                call AddCoin

                pop  ax
                pop  bp
                ret

; CheckMapCoins - mario takes coins lying on the map
; input: none
CheckMapCoins:
                push bp
                mov  bp, sp
                push ax

                ; left side of mario
                mov  ax, [marioX]
                add  ax, HIT_LEFT
                push ax
                call CheckCoinsAtSide

                ; right side of mario
                mov  ax, [marioX]
                add  ax, HIT_RIGHT
                push ax
                call CheckCoinsAtSide

                pop  ax
                pop  bp
                ret

; CheckCoinsAtSide - checks top, middle and bottom of one side
; input: [bp+4] x of the side
CheckCoinsAtSide:
                push bp
                mov  bp, sp
                push ax
                push dx

                ; top
                push word [marioY]
                push word [bp+4]
                call CollectCoinAt

                ; middle
                call GetMarioHeight
                mov  dx, ax
                shr  ax, 1
                add  ax, [marioY]
                push ax
                push word [bp+4]
                call CollectCoinAt

                ; bottom
                add  dx, [marioY]
                dec  dx
                push dx
                push word [bp+4]
                call CollectCoinAt

                pop  dx
                pop  ax
                pop  bp
                ret  2

; CollectCoinAt - takes the coin at a pixel if there is one
; input: [bp+4] x, [bp+6] y
CollectCoinAt:
                push bp
                mov  bp, sp
                push ax
                push cx

                ; check if coin is touched
                push word [bp+6]
                push word [bp+4]
                call GetTile
                cmp  ax, T_COIN
                jne  CollectCoinAt_done

                ; coin tile becomes sky
                mov  ax, T_SKY
                push ax
                mov  cl, TILE_SHIFT
                mov  ax, [bp+6]
                sar  ax, cl
                push ax                     ; tile row
                mov  ax, [bp+4]
                sar  ax, cl
                push ax                     ; tile column
                call SetMapTile

                call CollectCoin

CollectCoinAt_done:
                pop  cx
                pop  ax
                pop  bp
                ret  4


; ===== UPDATE: CLOCK =====

; UpdateTimer - blink timer and the level clock
; input: none
UpdateTimer:
                push bp
                mov  bp, sp
                push ax

                ; blink timer goes down every frame
                cmp  word [invulnTimer], 0
                je   UpdateTimer_clock
                dec  word [invulnTimer]

UpdateTimer_clock:
                ; one more tick in this second
                inc  byte [ticksThisSecond]

                ; ticks needed: 18, or 19 for every 5th second
                mov  al, TICKS_PER_SEC
                cmp  byte [secondPattern], LONG_SECOND
                jne  UpdateTimer_check
                mov  al, TICKS_LONG_SEC

UpdateTimer_check:
                cmp  [ticksThisSecond], al
                jb   UpdateTimer_done
                mov  byte [ticksThisSecond], 0

                ; next place in the 5 second pattern
                inc  byte [secondPattern]
                cmp  byte [secondPattern], SECONDS_IN_PATTERN
                jb   UpdateTimer_second
                mov  byte [secondPattern], 0

UpdateTimer_second:
                ; one second less on the clock
                cmp  word [timeLeft], 0
                je   UpdateTimer_done
                dec  word [timeLeft]

UpdateTimer_done:
                pop  ax
                pop  bp
                ret


; ===== UPDATE: CAMERA =====

; UpdateCamera - moves the camera after mario moved
; input: none
UpdateCamera:
                push bp
                mov  bp, sp
                push ax

                ; mario screen x = marioX - cameraX
                mov  ax, [marioX]
                sub  ax, [cameraX]
                cmp  ax, CAMERA_FOLLOW
                jle  UpdateCamera_wall

                ; new camera = marioX - 160
                mov  ax, [marioX]
                sub  ax, CAMERA_FOLLOW

                ; not past the end of the level
                cmp  ax, CAMERA_MAX
                jle  UpdateCamera_forward
                mov  ax, CAMERA_MAX

UpdateCamera_forward:
                ; camera never moves back
                cmp  ax, [cameraX]
                jle  UpdateCamera_wall
                mov  [cameraX], ax

UpdateCamera_wall:
                ; mario can not walk out on the left
                mov  ax, [cameraX]
                cmp  [marioX], ax
                jge  UpdateCamera_done
                mov  [marioX], ax
                mov  byte [marioXFrac], 0
                mov  word [marioSpeedX], 0

UpdateCamera_done:
                pop  ax
                pop  bp
                ret

; IsOnScreenX - checks if something at world x can be seen
; input: [bp+4] world x
; output: AX = TRUE or FALSE
IsOnScreenX:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]
                sub  bx, [cameraX]          ; screen x
                mov  ax, FALSE

                ; -16 < screen x < 320
                cmp  bx, -TILE_SIZE
                jle  IsOnScreenX_done
                cmp  bx, SCREEN_W
                jge  IsOnScreenX_done
                mov  ax, TRUE

IsOnScreenX_done:
                pop  bx
                pop  bp
                ret  2


; ===== DRAW =====

; Draw - draws the screen for the current state
; input: none
Draw:
                push bp
                mov  bp, sp

                ; pick the state
                cmp  word [gameState], ST_TITLE
                je   Draw_title
                cmp  word [gameState], ST_PAUSED
                je   Draw_paused
                cmp  word [gameState], ST_LIFE_LOST
                je   Draw_lifeLost
                cmp  word [gameState], ST_LEVEL_DONE
                je   Draw_levelDone
                cmp  word [gameState], ST_GAME_OVER
                je   Draw_gameOver
                cmp  word [gameState], ST_EXIT
                je   Draw_done

                ; playing, dying and win show the game
                call DrawPlaying
                jmp  Draw_copy

Draw_title:
                call DrawTitle
                jmp  Draw_copy
Draw_paused:
                call DrawPaused
                jmp  Draw_copy
Draw_lifeLost:
                call DrawLifeLost
                jmp  Draw_copy
Draw_levelDone:
                call DrawLevelDone
                jmp  Draw_copy
Draw_gameOver:
                call DrawGameOver

Draw_copy:
                ; show the finished picture
                call CopyBufferToScreen

Draw_done:
                pop  bp
                ret

; DrawPlaying - draws the game picture
; input: none
DrawPlaying:
                push bp
                mov  bp, sp

                call ClearBuffer
                call DrawMap
                call DrawItems
                call DrawEnemies
                call DrawMario
                call DrawHUD

                pop  bp
                ret

; DrawTitle - level in the back, box with name and menu
; input: none
DrawTitle:
                push bp
                mov  bp, sp
                push ax

                ; level and mario in the back
                call ClearBuffer
                call DrawMap
                call DrawMario

                ; the box
                mov  ax, ATTR_BOX
                push ax
                mov  ax, TITLE_BOX_H
                push ax
                mov  ax, TITLE_BOX_W
                push ax
                mov  ax, TITLE_BOX_ROW
                push ax
                mov  ax, TITLE_BOX_COL
                push ax
                call DrawBox

                ; game name and line under it
                mov  ax, ATTR_TITLE
                push ax
                mov  ax, txtTitle
                push ax
                mov  ax, TITLE_NAME_ROW
                push ax
                call PrintCentered
                mov  ax, ATTR_BOX
                push ax
                mov  ax, txtSubtitle
                push ax
                mov  ax, TITLE_SUB_ROW
                push ax
                call PrintCentered

                call DrawTitleMenu

                pop  ax
                pop  bp
                ret

; DrawTitleMenu - menu items, help and team names
; input: none
DrawTitleMenu:
                push bp
                mov  bp, sp
                push ax

                ; START GAME
                mov  ax, MENU_START
                push ax
                call MenuColour
                push ax
                mov  ax, txtStart
                push ax
                mov  ax, MENU_START_ROW
                push ax
                call PrintCentered

                ; EXIT
                mov  ax, MENU_EXIT
                push ax
                call MenuColour
                push ax
                mov  ax, txtExit
                push ax
                mov  ax, MENU_EXIT_ROW
                push ax
                call PrintCentered

                ; keys help
                mov  ax, ATTR_BOX
                push ax
                mov  ax, txtMenuHelp
                push ax
                mov  ax, MENU_HELP_ROW
                push ax
                call PrintCentered

                ; team
                mov  ax, ATTR_TEAM
                push ax
                mov  ax, txtTeam
                push ax
                mov  ax, TEAM_ROW
                push ax
                call PrintCentered

                pop  ax
                pop  bp
                ret

; MenuColour - colour of a menu item
; input: [bp+4] menu item
; output: AX = colour (highlight if picked)
MenuColour:
                push bp
                mov  bp, sp
                push bx

                mov  ax, ATTR_BOX
                mov  bl, [menuSelection]
                mov  bh, 0
                cmp  bx, [bp+4]
                jne  MenuColour_done
                mov  ax, ATTR_PICKED

MenuColour_done:
                pop  bx
                pop  bp
                ret  2

; DrawPaused - game picture with a PAUSED box
; input: none
DrawPaused:
                push bp
                mov  bp, sp
                push ax

                call DrawPlaying

                ; small box
                mov  ax, ATTR_BOX
                push ax
                mov  ax, PAUSE_BOX_H
                push ax
                mov  ax, PAUSE_BOX_W
                push ax
                mov  ax, PAUSE_BOX_ROW
                push ax
                mov  ax, PAUSE_BOX_COL
                push ax
                call DrawBox

                ; text
                mov  ax, ATTR_TITLE
                push ax
                mov  ax, txtPaused
                push ax
                mov  ax, PAUSE_TEXT_ROW
                push ax
                call PrintCentered
                mov  ax, ATTR_BOX
                push ax
                mov  ax, txtPauseHelp
                push ax
                mov  ax, PAUSE_HELP_ROW
                push ax
                call PrintCentered

                pop  ax
                pop  bp
                ret

; DrawLifeLost - black screen with world, mario and lives
; input: none
DrawLifeLost:
                push bp
                mov  bp, sp
                push ax

                call ClearBuffer
                call DrawHUD

                ; WORLD 1-1
                mov  ax, ATTR_HUD
                push ax
                mov  ax, txtWorldLine
                push ax
                mov  ax, LIFE_WORLD_ROW
                push ax
                call PrintCentered

                ; mario picture
                mov  ax, SPRITE_NONE
                push ax
                mov  ax, smallStand
                push ax
                mov  ax, LIFE_MARIO_Y
                push ax
                mov  ax, LIFE_MARIO_X
                push ax
                call DrawSprite

                ; x lives
                mov  ax, CH_X + ATTR_HUD*FG
                push ax
                mov  ax, LIFE_TEXT_ROW
                push ax
                mov  ax, LIFE_TEXT_COL
                push ax
                call PutCell
                mov  ax, ATTR_HUD
                push ax
                call GetLivesDigits
                push ax
                mov  al, [livesLeft]
                mov  ah, 0
                push ax
                mov  ax, LIFE_TEXT_ROW
                push ax
                mov  ax, LIFE_TEXT_COL + HEART_GAP
                push ax
                call DrawSmallNumber

                pop  ax
                pop  bp
                ret

; DrawEndBox - black screen with a box and a big title
; input: [bp+4] title text address
DrawEndBox:
                push bp
                mov  bp, sp
                push ax

                call ClearBuffer

                mov  ax, ATTR_BOX
                push ax
                mov  ax, END_BOX_H
                push ax
                mov  ax, END_BOX_W
                push ax
                mov  ax, END_BOX_ROW
                push ax
                mov  ax, END_BOX_COL
                push ax
                call DrawBox

                ; title
                mov  ax, ATTR_TITLE
                push ax
                push word [bp+4]
                mov  ax, END_TITLE_ROW
                push ax
                call PrintCentered

                ; press enter
                mov  ax, ATTR_BOX
                push ax
                mov  ax, txtPressEnter
                push ax
                mov  ax, END_ENTER_ROW
                push ax
                call PrintCentered

                pop  ax
                pop  bp
                ret  2

; DrawLevelDone - score, coins, time left and time bonus
; input: none
DrawLevelDone:
                push bp
                mov  bp, sp
                push ax

                mov  ax, txtLevelDone
                push ax
                call DrawEndBox

                ; final score
                mov  ax, SCORE_DIGITS
                push ax
                push word [scoreHigh]
                push word [scoreLow]
                mov  ax, txtFinalScore
                push ax
                mov  ax, END_LINE1_ROW
                push ax
                call DrawStatLine

                ; coins
                mov  ax, COIN_DIGITS
                push ax
                mov  ax, 0
                push ax
                mov  al, [coinCount]
                mov  ah, 0
                push ax
                mov  ax, txtCoinsLine
                push ax
                mov  ax, END_LINE2_ROW
                push ax
                call DrawStatLine

                ; time left
                mov  ax, TIME_DIGITS
                push ax
                mov  ax, 0
                push ax
                push word [timeLeft]
                mov  ax, txtTimeLeft
                push ax
                mov  ax, END_LINE3_ROW
                push ax
                call DrawStatLine

                ; time bonus
                mov  ax, BONUS_DIGITS
                push ax
                mov  ax, 0
                push ax
                push word [levelBonus]
                mov  ax, txtTimeBonus
                push ax
                mov  ax, END_LINE4_ROW
                push ax
                call DrawStatLine

                pop  ax
                pop  bp
                ret

; DrawGameOver - game over and final score
; input: none
DrawGameOver:
                push bp
                mov  bp, sp
                push ax

                mov  ax, txtGameOver
                push ax
                call DrawEndBox

                ; final score
                mov  ax, SCORE_DIGITS
                push ax
                push word [scoreHigh]
                push word [scoreLow]
                mov  ax, txtFinalScore
                push ax
                mov  ax, END_LINE2_ROW
                push ax
                call DrawStatLine

                pop  ax
                pop  bp
                ret

; DrawStatLine - a name on the left, a number on the right
; input: [bp+4] row, [bp+6] text address, [bp+8] low word,
;        [bp+10] high word, [bp+12] digits
DrawStatLine:
                push bp
                mov  bp, sp
                push ax

                ; name
                mov  ax, ATTR_BOX
                push ax
                push word [bp+6]
                push word [bp+4]
                mov  ax, STAT_NAME_COL
                push ax
                call PrintText

                ; number
                mov  ax, ATTR_BOX
                push ax
                push word [bp+12]
                push word [bp+10]
                push word [bp+8]
                push word [bp+4]
                mov  ax, STAT_VALUE_COL
                push ax
                call DrawNumber

                pop  ax
                pop  bp
                ret  10


; ===== DRAW: SCREEN HELPERS =====

; CellOffset - finds a cell in the frame buffer
; input: [bp+4] column, [bp+6] row
; output: AX = offset in bytes
CellOffset:
                push bp
                mov  bp, sp
                push bx
                push cx

                ; row * 160 = row * 128 + row * 32
                mov  ax, [bp+6]
                mov  cl, ROW_SHIFT_128
                shl  ax, cl
                mov  bx, [bp+6]
                mov  cl, ROW_SHIFT_32
                shl  bx, cl
                add  ax, bx

                ; add column * 2
                mov  bx, [bp+4]
                shl  bx, 1
                add  ax, bx

                pop  cx
                pop  bx
                pop  bp
                ret  4

; IsCellOnScreen - checks if a cell is inside the screen
; input: [bp+4] column, [bp+6] row
; output: AX = TRUE or FALSE
IsCellOnScreen:
                push bp
                mov  bp, sp

                mov  ax, FALSE

                ; check column
                cmp  word [bp+4], 0
                jl   IsCellOnScreen_done
                cmp  word [bp+4], SCREEN_COLS
                jge  IsCellOnScreen_done

                ; check row
                cmp  word [bp+6], 0
                jl   IsCellOnScreen_done
                cmp  word [bp+6], SCREEN_ROWS
                jge  IsCellOnScreen_done

                mov  ax, TRUE

IsCellOnScreen_done:
                pop  bp
                ret  4

; PutCell - puts one cell in the frame buffer
; input: [bp+4] column, [bp+6] row, [bp+8] cell (char + colour)
PutCell:
                push bp
                mov  bp, sp
                push ax
                push bx

                ; skip if outside the screen
                push word [bp+6]
                push word [bp+4]
                call IsCellOnScreen
                cmp  ax, TRUE
                jne  PutCell_done

                ; write the cell
                push word [bp+6]
                push word [bp+4]
                call CellOffset
                mov  bx, ax
                mov  ax, [bp+8]
                mov  [frameBuffer+bx], ax

PutCell_done:
                pop  bx
                pop  ax
                pop  bp
                ret  6

; FillRect - fills a box with one cell
; input: [bp+4] column, [bp+6] row, [bp+8] width,
;        [bp+10] height, [bp+12] cell
FillRect:
                push bp
                mov  bp, sp
                push ax
                push cx
                push dx

                mov  dx, 0                  ; row counter
FillRect_rowLoop:
                cmp  dx, [bp+10]
                jge  FillRect_done
                mov  cx, 0                  ; column counter

FillRect_colLoop:
                cmp  cx, [bp+8]
                jge  FillRect_nextRow

                ; put one cell
                push word [bp+12]
                mov  ax, [bp+6]
                add  ax, dx
                push ax
                mov  ax, [bp+4]
                add  ax, cx
                push ax
                call PutCell

                inc  cx
                jmp  FillRect_colLoop

FillRect_nextRow:
                inc  dx
                jmp  FillRect_rowLoop

FillRect_done:
                pop  dx
                pop  cx
                pop  ax
                pop  bp
                ret  10


; ===== DRAW: TEXT AND NUMBERS =====

; PrintText - writes a text into the frame buffer
; input: [bp+4] column, [bp+6] row, [bp+8] text address, [bp+10] colour
PrintText:
                push bp
                mov  bp, sp
                push ax
                push bx
                push si

                mov  si, [bp+8]
                mov  bx, [bp+4]
PrintText_loop:
                ; stop at the end mark
                mov  al, [si]
                cmp  al, TEXT_END
                je   PrintText_done

                ; put one letter
                mov  ah, [bp+10]
                push ax
                push word [bp+6]
                push bx
                call PutCell

                inc  si
                inc  bx
                jmp  PrintText_loop

PrintText_done:
                pop  si
                pop  bx
                pop  ax
                pop  bp
                ret  8

; TextLength - counts the letters of a text
; input: [bp+4] text address
; output: AX = length
TextLength:
                push bp
                mov  bp, sp
                push si

                mov  si, [bp+4]
                mov  ax, 0
TextLength_loop:
                cmp  byte [si], TEXT_END
                je   TextLength_done
                inc  ax
                inc  si
                jmp  TextLength_loop

TextLength_done:
                pop  si
                pop  bp
                ret  2

; PrintCentered - writes a text in the middle of a row
; input: [bp+4] row, [bp+6] text address, [bp+8] colour
PrintCentered:
                push bp
                mov  bp, sp
                push ax
                push bx

                ; column = (80 - length) / 2
                push word [bp+6]
                call TextLength
                mov  bx, SCREEN_COLS
                sub  bx, ax
                shr  bx, 1

                push word [bp+8]
                push word [bp+6]
                push word [bp+4]
                push bx
                call PrintText

                pop  bx
                pop  ax
                pop  bp
                ret  6

; DrawBox - a filled box with a double line border
; input: [bp+4] column, [bp+6] row, [bp+8] width, [bp+10] height, [bp+12] colour
DrawBox:
                push bp
                mov  bp, sp
                push ax

                ; fill the inside
                mov  ah, [bp+12]
                mov  al, CH_SPACE
                push ax
                push word [bp+10]
                push word [bp+8]
                push word [bp+6]
                push word [bp+4]
                call FillRect

                ; top and bottom lines
                push word [bp+12]
                push word [bp+10]
                push word [bp+8]
                push word [bp+6]
                push word [bp+4]
                call DrawBoxTopBottom

                ; left and right lines
                push word [bp+12]
                push word [bp+10]
                push word [bp+8]
                push word [bp+6]
                push word [bp+4]
                call DrawBoxSides

                ; corners
                push word [bp+12]
                push word [bp+10]
                push word [bp+8]
                push word [bp+6]
                push word [bp+4]
                call DrawBoxCorners

                pop  ax
                pop  bp
                ret  10

; DrawBoxTopBottom - top and bottom lines of a box
; input: [bp+4] column, [bp+6] row, [bp+8] width, [bp+10] height, [bp+12] colour
DrawBoxTopBottom:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx

                push dx

                ; line cell, length without corners, start column, thickness
                mov  ah, [bp+12]
                mov  al, BOX_H_LINE
                mov  bx, [bp+8]
                sub  bx, BOX_CORNERS
                mov  cx, [bp+4]
                inc  cx
                mov  dx, BOX_LINE_SIZE

                ; top line
                push ax
                push dx                     ; thickness 1
                push bx
                push word [bp+6]
                push cx
                call FillRect

                ; bottom line (row + height - 1)
                push ax
                push dx                     ; thickness 1
                push bx
                mov  ax, [bp+6]
                add  ax, [bp+10]
                dec  ax
                push ax
                push cx
                call FillRect

                pop  dx
                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret  10

; DrawBoxSides - left and right lines of a box
; input: [bp+4] column, [bp+6] row, [bp+8] width, [bp+10] height, [bp+12] colour
DrawBoxSides:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx

                push dx

                ; line cell, length without corners, start row, thickness
                mov  ah, [bp+12]
                mov  al, BOX_V_LINE
                mov  bx, [bp+10]
                sub  bx, BOX_CORNERS
                mov  cx, [bp+6]
                inc  cx
                mov  dx, BOX_LINE_SIZE

                ; left line
                push ax
                push bx
                push dx                     ; thickness 1
                push cx
                push word [bp+4]
                call FillRect

                ; right line (column + width - 1)
                push ax
                push bx
                push dx                     ; thickness 1
                push cx
                mov  ax, [bp+4]
                add  ax, [bp+8]
                dec  ax
                push ax
                call FillRect

                pop  dx
                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret  10

; DrawBoxCorners - four corners of a box
; input: [bp+4] column, [bp+6] row, [bp+8] width, [bp+10] height, [bp+12] colour
DrawBoxCorners:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx

                ; bx = right column, cx = bottom row
                mov  bx, [bp+4]
                add  bx, [bp+8]
                dec  bx
                mov  cx, [bp+6]
                add  cx, [bp+10]
                dec  cx

                mov  ah, [bp+12]
                mov  al, BOX_TOP_LEFT
                push ax
                push word [bp+6]
                push word [bp+4]
                call PutCell

                mov  al, BOX_TOP_RIGHT
                push ax
                push word [bp+6]
                push bx
                call PutCell

                mov  al, BOX_BOTTOM_LEFT
                push ax
                push cx
                push word [bp+4]
                call PutCell

                mov  al, BOX_BOTTOM_RIGHT
                push ax
                push cx
                push bx
                call PutCell

                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret  10

; DrawNumber - writes a 32-bit number with leading zeros
; input: [bp+4] column, [bp+6] row, [bp+8] low word,
;        [bp+10] high word, [bp+12] digits, [bp+14] colour
DrawNumber:
                push bp
                mov  bp, sp
                sub  sp, 4                  ; [bp-2] high, [bp-4] low
                push ax
                push bx
                push cx
                push dx

                mov  ax, [bp+10]
                mov  [bp-2], ax
                mov  ax, [bp+8]
                mov  [bp-4], ax

                ; get digits by dividing by 10, keep them on the stack
                mov  cx, [bp+12]
                mov  bx, DECIMAL_BASE
DrawNumber_divide:
                ; divide the high word first
                mov  dx, 0
                mov  ax, [bp-2]
                div  bx
                mov  [bp-2], ax

                ; then remainder:low word
                mov  ax, [bp-4]
                div  bx
                mov  [bp-4], ax

                ; dx = next digit (from the right)
                push dx
                loop DrawNumber_divide

                ; take digits back in the right order and print
                mov  cx, [bp+12]
                mov  bx, [bp+4]
DrawNumber_print:
                pop  dx
                add  dl, CH_ZERO
                mov  dh, [bp+14]
                push dx
                push word [bp+6]
                push bx
                call PutCell
                inc  bx
                loop DrawNumber_print

                pop  dx
                pop  cx
                pop  bx
                pop  ax
                mov  sp, bp
                pop  bp
                ret  12

; DrawSmallNumber - writes a 16-bit number
; input: [bp+4] column, [bp+6] row, [bp+8] number, [bp+10] digits, [bp+12] colour
DrawSmallNumber:
                push bp
                mov  bp, sp
                push ax

                push word [bp+12]           ; colour
                push word [bp+10]           ; digits
                mov  ax, 0
                push ax                     ; high word = 0
                push word [bp+8]            ; low word
                push word [bp+6]
                push word [bp+4]
                call DrawNumber

                pop  ax
                pop  bp
                ret  10


; ===== DRAW: HUD =====

; DrawHUD - draws score, coins, world, time, lives and health
; input: none
DrawHUD:
                push bp
                mov  bp, sp

                call DrawHudLabels
                call DrawHudScore
                call DrawHudTime
                call DrawHudLives
                call DrawHearts
                call DrawHint

                pop  bp
                ret

; DrawLabel - writes one HUD text
; input: [bp+4] column, [bp+6] row, [bp+8] text address
DrawLabel:
                push bp
                mov  bp, sp
                push ax

                mov  ax, ATTR_HUD
                push ax
                push word [bp+8]
                push word [bp+6]
                push word [bp+4]
                call PrintText

                pop  ax
                pop  bp
                ret  6

; DrawHudLabels - writes the names on the top row
; input: none
DrawHudLabels:
                push bp
                mov  bp, sp
                push ax
                push bx

                mov  bx, HUD_LABEL_ROW

                mov  ax, txtScore
                push ax
                push bx
                mov  ax, HUD_SCORE_COL
                push ax
                call DrawLabel

                mov  ax, txtCoins
                push ax
                push bx
                mov  ax, HUD_COINS_COL
                push ax
                call DrawLabel

                mov  ax, txtWorld
                push ax
                push bx
                mov  ax, HUD_WORLD_COL
                push ax
                call DrawLabel

                mov  ax, txtTime
                push ax
                push bx
                mov  ax, HUD_TIME_COL
                push ax
                call DrawLabel

                mov  ax, txtLives
                push ax
                push bx
                mov  ax, HUD_LIVES_COL
                push ax
                call DrawLabel

                mov  ax, txtHealth
                push ax
                push bx
                mov  ax, HUD_HEALTH_COL
                push ax
                call DrawLabel

                pop  bx
                pop  ax
                pop  bp
                ret

; DrawHudScore - writes score, coins and world number
; input: none
DrawHudScore:
                push bp
                mov  bp, sp
                push ax

                ; score, 6 digits
                mov  ax, ATTR_HUD
                push ax
                mov  ax, SCORE_DIGITS
                push ax
                push word [scoreHigh]
                push word [scoreLow]
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_SCORE_COL
                push ax
                call DrawNumber

                ; "x" and coins, 2 digits
                mov  ax, CH_X + ATTR_HUD*FG
                push ax
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_COINS_COL
                push ax
                call PutCell
                mov  ax, ATTR_HUD
                push ax
                mov  ax, COIN_DIGITS
                push ax
                mov  al, [coinCount]
                mov  ah, 0
                push ax
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_COINS_COL + 1
                push ax
                call DrawSmallNumber

                ; world 1-1
                mov  ax, txtWorldNumber
                push ax
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_WORLD_COL
                push ax
                call DrawLabel

                pop  ax
                pop  bp
                ret

; DrawHudTime - writes the time (blinks when below 100)
; input: none
DrawHudTime:
                push bp
                mov  bp, sp
                push ax

                ; normal colour
                mov  ax, ATTR_HUD
                cmp  word [timeLeft], HURRY_TIME
                jae  DrawHudTime_draw

                ; hurry: yellow, and hidden on some frames
                mov  ax, ATTR_HURRY
                test word [frameCount], HURRY_BLINK_BIT
                jnz  DrawHudTime_done

DrawHudTime_draw:
                push ax                     ; colour
                mov  ax, TIME_DIGITS
                push ax
                push word [timeLeft]
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_TIME_COL
                push ax
                call DrawSmallNumber

DrawHudTime_done:
                pop  ax
                pop  bp
                ret

; DrawHudLives - writes "x" and the lives
; input: none
DrawHudLives:
                push bp
                mov  bp, sp
                push ax

                ; "x"
                mov  ax, CH_X + ATTR_HUD*FG
                push ax
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_LIVES_COL
                push ax
                call PutCell

                ; lives number
                mov  ax, ATTR_HUD
                push ax
                call GetLivesDigits
                push ax
                mov  al, [livesLeft]
                mov  ah, 0
                push ax
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_LIVES_COL + 1
                push ax
                call DrawSmallNumber

                pop  ax
                pop  bp
                ret

; GetLivesDigits - 1 digit below 10 lives, else 2
; input: none
; output: AX = digits
GetLivesDigits:
                push bp
                mov  bp, sp

                mov  ax, ONE_DIGIT
                cmp  byte [livesLeft], LIVES_TWO_DIGITS
                jb   GetLivesDigits_done
                mov  ax, LIVES_DIGITS

GetLivesDigits_done:
                pop  bp
                ret

; DrawHearts - two hearts: full ones = health
; input: none
DrawHearts:
                push bp
                mov  bp, sp
                push ax

                ; first heart: full when health is 1 or more
                mov  ax, CH_HEART + ATTR_HEART_OFF*FG
                cmp  byte [marioHealth], SMALL_HP
                jb   DrawHearts_first
                mov  ax, CH_HEART + ATTR_HEART_ON*FG
DrawHearts_first:
                push ax
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_HEALTH_COL
                push ax
                call PutCell

                ; second heart: full when health is 2
                mov  ax, CH_HEART + ATTR_HEART_OFF*FG
                cmp  byte [marioHealth], MAX_HP
                jb   DrawHearts_second
                mov  ax, CH_HEART + ATTR_HEART_ON*FG
DrawHearts_second:
                push ax
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_HEALTH_COL + HEART_GAP
                push ax
                call PutCell

                pop  ax
                pop  bp
                ret

; DrawHint - writes the controls on the bottom row
; input: none
DrawHint:
                push bp
                mov  bp, sp
                push ax

                mov  ax, ATTR_HINT
                push ax
                mov  ax, txtHint
                push ax
                mov  ax, HINT_ROW
                push ax
                mov  ax, 0
                push ax
                call PrintText

                pop  ax
                pop  bp
                ret


; ===== DRAW: FRAME BUFFER =====

; ClearBuffer - fills the frame buffer with blank cells
; input: none
ClearBuffer:
                push bp
                mov  bp, sp
                push ax
                push cx
                push di
                push es

                ; es:di = frame buffer
                push ds
                pop  es
                mov  di, frameBuffer

                ; fill 2000 cells
                mov  ax, BLANK_CELL
                mov  cx, SCREEN_CELLS
                cld
                rep  stosw

                pop  es
                pop  di
                pop  cx
                pop  ax
                pop  bp
                ret

; CopyBufferToScreen - copies the frame buffer to video memory
; input: none
CopyBufferToScreen:
                push bp
                mov  bp, sp
                push ax
                push cx
                push si
                push di
                push es

                ; es:di = video memory, ds:si = frame buffer
                mov  ax, VIDEO_SEG
                mov  es, ax
                mov  di, 0
                mov  si, frameBuffer

                ; copy 2000 cells
                mov  cx, SCREEN_CELLS
                cld
                rep  movsw

                pop  es
                pop  di
                pop  si
                pop  cx
                pop  ax
                pop  bp
                ret


; ===== DRAW: SPRITES =====

; GetSpriteCell - reads one cell of a sprite
; input: [bp+4] sprite address, [bp+6] row, [bp+8] column, [bp+10] flags
; output: AX = cell
GetSpriteCell:
                push bp
                mov  bp, sp
                push bx
                push dx
                push si

                mov  si, [bp+4]
                mov  bx, [bp+8]             ; column

                ; facing left: column = width - 1 - column
                test word [bp+10], SPRITE_MIRROR
                jz   GetSpriteCell_find
                mov  bx, [si+SPRITE_W]
                sub  bx, [bp+8]
                dec  bx

GetSpriteCell_find:
                ; cell number = row * width + column
                mov  ax, [bp+6]
                mul  word [si+SPRITE_W]
                add  ax, bx
                shl  ax, 1
                add  si, ax

                ; read the cell
                mov  ax, [si+SPRITE_HEADER]

                pop  si
                pop  dx
                pop  bx
                pop  bp
                ret  8

; DrawSpriteCell - draws one sprite cell, skips see-through parts
; input: [bp+4] column, [bp+6] row, [bp+8] cell
DrawSpriteCell:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                ; empty cell = nothing to draw
                cmp  word [bp+8], NO_CELL
                je   DrawSpriteCell_done

                ; skip if outside the screen
                push word [bp+6]
                push word [bp+4]
                call IsCellOnScreen
                cmp  ax, TRUE
                jne  DrawSpriteCell_done

                ; find the cell in the buffer
                push word [bp+6]
                push word [bp+4]
                call CellOffset
                mov  bx, ax
                mov  ax, [bp+8]

                ; back colour 0 = keep the back colour already there
                test ah, BG_MASK
                jnz  DrawSpriteCell_write
                mov  dl, [frameBuffer+bx+1]
                and  dl, BG_MASK
                or   ah, dl

DrawSpriteCell_write:
                mov  [frameBuffer+bx], ax

DrawSpriteCell_done:
                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  6

; DrawSprite - draws a sprite at a screen position
; input: [bp+4] x, [bp+6] y (pixels), [bp+8] sprite address, [bp+10] flags
DrawSprite:
                push bp
                mov  bp, sp
                sub  sp, 4                  ; [bp-2] column, [bp-4] row
                push ax
                push cx
                push dx
                push si

                ; blinking: skip odd frames
                test word [bp+10], SPRITE_BLINK
                jz   DrawSprite_start
                test word [frameCount], BLINK_FRAME_BIT
                jnz  DrawSprite_done

DrawSprite_start:
                ; pixels to cells
                mov  ax, [bp+4]
                mov  cl, PX_TO_COL_SHIFT
                sar  ax, cl
                mov  [bp-2], ax
                mov  ax, [bp+6]
                mov  cl, PX_TO_ROW_SHIFT
                sar  ax, cl
                mov  [bp-4], ax

                mov  si, [bp+8]
                mov  dx, 0                  ; row counter
DrawSprite_rowLoop:
                cmp  dx, [si+SPRITE_H]
                jge  DrawSprite_done
                mov  cx, 0                  ; column counter

DrawSprite_colLoop:
                cmp  cx, [si+SPRITE_W]
                jge  DrawSprite_nextRow

                ; get the cell
                push word [bp+10]
                push cx
                push dx
                push si
                call GetSpriteCell

                ; draw it at (column + cx, row + dx)
                push ax
                mov  ax, [bp-4]
                add  ax, dx
                push ax
                mov  ax, [bp-2]
                add  ax, cx
                push ax
                call DrawSpriteCell

                inc  cx
                jmp  DrawSprite_colLoop

DrawSprite_nextRow:
                inc  dx
                jmp  DrawSprite_rowLoop

DrawSprite_done:
                pop  si
                pop  dx
                pop  cx
                pop  ax
                mov  sp, bp
                pop  bp
                ret  8

; GetMarioSprite - picks the mario picture
; input: none
; output: AX = sprite address
GetMarioSprite:
                push bp
                mov  bp, sp
                push bx

                ; in the air (or dying) = jump pose
                mov  bx, POSE_JUMP
                cmp  word [gameState], ST_DYING
                je   GetMarioSprite_form
                cmp  byte [isOnGround], TRUE
                jne  GetMarioSprite_form

                ; standing still = stand pose
                mov  bx, POSE_STAND
                cmp  word [marioSpeedX], 0
                je   GetMarioSprite_form

                ; walking: swap run and stand pictures
                test word [frameCount], RUN_FRAME_BIT
                jz   GetMarioSprite_form
                mov  bx, POSE_RUN

GetMarioSprite_form:
                ; super mario pictures come after the small ones
                cmp  byte [marioForm], FORM_SUPER
                jne  GetMarioSprite_pick
                add  bx, POSE_COUNT

GetMarioSprite_pick:
                ; read the address from the table
                shl  bx, 1
                mov  ax, [marioSprites+bx]

                pop  bx
                pop  bp
                ret

; GetMarioFlags - picks mirror and blink flags for mario
; input: none
; output: AX = flags
GetMarioFlags:
                push bp
                mov  bp, sp

                mov  ax, SPRITE_NONE

                ; looking left = mirror
                cmp  byte [marioFacing], FACE_LEFT
                jne  GetMarioFlags_blink
                or   ax, SPRITE_MIRROR

GetMarioFlags_blink:
                ; hurt = blink
                cmp  word [invulnTimer], 0
                je   GetMarioFlags_done
                or   ax, SPRITE_BLINK

GetMarioFlags_done:
                pop  bp
                ret

; DrawMario - draws mario
; input: none
DrawMario:
                push bp
                mov  bp, sp
                push ax

                ; flags and picture
                call GetMarioFlags
                push ax
                call GetMarioSprite
                push ax

                ; y and screen x
                push word [marioY]
                mov  ax, [marioX]
                sub  ax, [cameraX]
                push ax
                call DrawSprite

                pop  ax
                pop  bp
                ret


; ===== DRAW: ENEMIES AND ITEMS =====

; DrawEnemies - draws all enemies
; input: none
DrawEnemies:
                push bp
                mov  bp, sp
                push ax

                mov  ax, MAX_ENEMIES
                push ax
                mov  ax, enemyTable
                push ax
                call DrawEntityTable

                pop  ax
                pop  bp
                ret

; DrawItems - draws mushrooms and popped coins
; input: none
DrawItems:
                push bp
                mov  bp, sp
                push ax

                mov  ax, MAX_ITEMS
                push ax
                mov  ax, itemTable
                push ax
                call DrawEntityTable

                pop  ax
                pop  bp
                ret

; DrawEntityTable - draws every record in a table
; input: [bp+4] table address, [bp+6] number of records
DrawEntityTable:
                push bp
                mov  bp, sp
                push bx
                push cx

                mov  bx, [bp+4]
                mov  cx, [bp+6]
DrawEntityTable_loop:
                push bx
                call DrawEntity
                add  bx, ENTITY_SIZE
                loop DrawEntityTable_loop

                pop  cx
                pop  bx
                pop  bp
                ret  4

; DrawEntity - draws one enemy or item
; input: [bp+4] address of the record
DrawEntity:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                mov  bx, [bp+4]

                ; empty record
                cmp  byte [bx+E_TYPE], TYPE_NONE
                je   DrawEntity_done

                ; only if it can be seen
                push word [bx+E_X]
                call IsOnScreenX
                cmp  ax, TRUE
                jne  DrawEntity_done

                ; koopa picture faces right, mirror it for left
                mov  dx, SPRITE_NONE
                cmp  byte [bx+E_TYPE], TYPE_KOOPA
                jne  DrawEntity_draw
                cmp  byte [bx+E_DIR], DIR_RIGHT
                je   DrawEntity_draw
                mov  dx, SPRITE_MIRROR

DrawEntity_draw:
                push dx                     ; flags
                push bx
                call GetEntitySprite
                push ax                     ; picture
                push word [bx+E_Y]          ; y
                mov  ax, [bx+E_X]
                sub  ax, [cameraX]
                push ax                     ; screen x
                call DrawSprite

DrawEntity_done:
                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  2

; GetEntitySprite - picks the picture of an enemy or item
; input: [bp+4] address of the record
; output: AX = sprite address
GetEntitySprite:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]

                ; mushroom and coin
                mov  ax, mushroomArt
                cmp  byte [bx+E_TYPE], TYPE_MUSHROOM
                je   GetEntitySprite_done
                mov  ax, coinArt
                cmp  byte [bx+E_TYPE], TYPE_COINPOP
                je   GetEntitySprite_done

                ; koopa: walking or shell
                cmp  byte [bx+E_TYPE], TYPE_KOOPA
                jne  GetEntitySprite_goomba
                mov  ax, koopaShell
                cmp  byte [bx+E_STATE], ES_SHELL
                jae  GetEntitySprite_done
                mov  ax, koopaWalk
                jmp  GetEntitySprite_done

GetEntitySprite_goomba:
                ; goomba: flat or walking (two steps)
                mov  ax, goombaFlat
                cmp  byte [bx+E_STATE], ES_FLAT
                je   GetEntitySprite_done
                mov  ax, goombaWalk1
                test word [frameCount], WALK_FRAME_BIT
                jz   GetEntitySprite_done
                mov  ax, goombaWalk2

GetEntitySprite_done:
                pop  bx
                pop  bp
                ret  2


; ===== DRAW: MAP =====

; DrawTile - draws one tile
; input: [bp+4] tile code, [bp+6] column, [bp+8] row
DrawTile:
                push bp
                mov  bp, sp
                push ax
                push cx
                push dx
                push si
                push di

                ; find the tile picture (code * 16 bytes)
                mov  si, [bp+4]
                mov  cl, TILE_ART_SHIFT
                shl  si, cl
                add  si, tileArt

                mov  dx, 0                  ; row in the tile
DrawTile_rowLoop:
                cmp  dx, TILE_ROWS_CELLS
                jge  DrawTile_done

                ; find the first cell of this row
                mov  ax, [bp+8]
                add  ax, dx
                push ax
                push word [bp+6]
                call CellOffset
                mov  di, ax

                mov  cx, 0                  ; column in the tile
DrawTile_colLoop:
                cmp  cx, TILE_COLS_CELLS
                jge  DrawTile_nextRow

                ; skip cells outside the screen
                mov  ax, [bp+6]
                add  ax, cx
                cmp  ax, 0
                jl   DrawTile_skip
                cmp  ax, SCREEN_COLS
                jge  DrawTile_skip

                ; copy the cell
                mov  ax, [si]
                mov  [frameBuffer+di], ax

DrawTile_skip:
                add  si, 2
                add  di, 2
                inc  cx
                jmp  DrawTile_colLoop

DrawTile_nextRow:
                inc  dx
                jmp  DrawTile_rowLoop

DrawTile_done:
                pop  di
                pop  si
                pop  dx
                pop  cx
                pop  ax
                pop  bp
                ret  6

; DrawMap - draws the part of the level the camera sees
; input: none
DrawMap:
                push bp
                mov  bp, sp
                sub  sp, 4                  ; [bp-2] first tile, [bp-4] cell shift
                push ax
                push cx
                push dx

                ; first tile column = cameraX / 16
                mov  ax, [cameraX]
                mov  cl, TILE_SHIFT
                shr  ax, cl
                mov  [bp-2], ax

                ; cell shift = (cameraX mod 16) / 4
                mov  ax, [cameraX]
                and  ax, TILE_MASK
                mov  cl, PX_TO_COL_SHIFT
                shr  ax, cl
                mov  [bp-4], ax

                ; draw every map row under the HUD
                mov  dx, MAP_FIRST_ROW
DrawMap_loop:
                cmp  dx, MAP_H
                jge  DrawMap_done
                push word [bp-4]
                push word [bp-2]
                push dx
                call DrawMapRow
                inc  dx
                jmp  DrawMap_loop

DrawMap_done:
                pop  dx
                pop  cx
                pop  ax
                mov  sp, bp
                pop  bp
                ret

; DrawMapRow - draws one row of tiles
; input: [bp+4] map row, [bp+6] first tile column, [bp+8] cell shift
DrawMapRow:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx
                push dx

                mov  bx, 0                  ; tile number on screen
DrawMapRow_loop:
                cmp  bx, DRAW_TILES
                jge  DrawMapRow_done

                ; stop at the end of the level
                mov  dx, [bp+6]
                add  dx, bx
                cmp  dx, MAP_W
                jge  DrawMapRow_done

                ; text row = map row * 2
                mov  ax, [bp+4]
                mov  cl, TILE_ROW_SHIFT
                shl  ax, cl
                push ax

                ; text column = tile number * 4 - cell shift
                mov  ax, bx
                mov  cl, TILE_COL_SHIFT
                shl  ax, cl
                sub  ax, [bp+8]
                push ax

                ; get the tile code and draw it
                push word [bp+4]
                push dx
                call GetMapTile
                push ax
                call DrawTile

                inc  bx
                jmp  DrawMapRow_loop

DrawMapRow_done:
                pop  dx
                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret  6


; ===== MAP HELPERS =====

; GetMapTile - reads a tile from the working map
; input: [bp+4] tile column, [bp+6] tile row
; output: AX = tile code
GetMapTile:
                push bp
                mov  bp, sp
                push bx
                push dx

                ; left or right of the level = wall
                mov  ax, T_GROUND
                cmp  word [bp+4], 0
                jl   GetMapTile_done
                cmp  word [bp+4], MAP_W
                jge  GetMapTile_done

                ; above or below the level = sky
                mov  ax, T_SKY
                cmp  word [bp+6], 0
                jl   GetMapTile_done
                cmp  word [bp+6], MAP_H
                jge  GetMapTile_done

                ; place = row * 60 + column
                mov  ax, [bp+6]
                mov  bx, MAP_W
                mul  bx
                add  ax, [bp+4]
                mov  bx, ax

                ; read the tile
                mov  al, [workMap+bx]
                mov  ah, 0

GetMapTile_done:
                pop  dx
                pop  bx
                pop  bp
                ret  4

; GetTile - reads the tile at a pixel position
; input: [bp+4] x in pixels, [bp+6] y in pixels
; output: AX = tile code
GetTile:
                push bp
                mov  bp, sp
                push bx
                push cx

                ; tile row = y / 16
                mov  ax, [bp+6]
                mov  cl, TILE_SHIFT
                sar  ax, cl
                push ax

                ; tile column = x / 16
                mov  bx, [bp+4]
                sar  bx, cl
                push bx
                call GetMapTile

                pop  cx
                pop  bx
                pop  bp
                ret  4

; ResetMap - copies the original level into the working map
; input: none
ResetMap:
                push bp
                mov  bp, sp
                push cx
                push si
                push di
                push es

                ; copy levelMap to workMap
                push ds
                pop  es
                mov  si, levelMap
                mov  di, workMap
                mov  cx, MAP_SIZE
                cld
                rep  movsb

                pop  es
                pop  di
                pop  si
                pop  cx
                pop  bp
                ret


; ===== MAIN PROGRAM =====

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
