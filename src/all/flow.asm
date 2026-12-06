; =====================================================================
; flow.asm - Module 15 - death, win, restart and clean exit
; written by: Ali, Subhan and Tufail
; =====================================================================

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
