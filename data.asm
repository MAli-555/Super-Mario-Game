marioX           dw START_X
marioXFrac       db 0
marioY           dw START_Y

marioYFrac       db 0
marioPrevY       dw START_Y
marioSpeedX      dw 0
marioSpeedY      dw 0
isOnGround       db TRUE

marioFacing      db FACE_RIGHT

marioForm        db FORM_SMALL
marioHealth      db SMALL_HP
invulnTimer      dw 0
stompChain       db 0

timeLeft         dw LEVEL_TIME

; Timer variables
tickCount        dw 0
lastTick         dw 0
ticksThisSecond  db 0

secondPattern    db 0

oldTimerISR      dd 0

; Keyboard variables
keyTable         times KEY_TABLE_SIZE db 0

keyHitTable      times KEY_TABLE_SIZE db 0
extendedKey      db FALSE
oldKeyboardISR   dd 0

; Input flags
leftPressed      db FALSE
rightPressed     db FALSE

jumpPressed      db FALSE

runPressed       db FALSE
jumpStartPressed db FALSE

upPressed        db FALSE
downPressed      db FALSE
pausePressed     db FALSE

enterPressed     db FALSE
escPressed       db FALSE
debugTimePressed db FALSE
debugCoinsPressed db FALSE

; =====================================================================
; data.asm - enemies, items, score, texts and game state (Modules 11-14)
; written by: Tufail
; =====================================================================

; ===== enemies =====
; working table (changed while playing)
enemyTable      times ENEMY_TABLE_BYTES db 0

; start table: type, state / x / x fraction, direction / y / y fraction, spare / fall speed / timer
enemyStart:
                db TYPE_GOOMBA, ES_WAITING
                dw 10*TILE_SIZE
                db 0, DIR_LEFT
                dw START_Y
                db 0, 0
                dw 0, 0

                db TYPE_GOOMBA, ES_WAITING
                dw 24*TILE_SIZE
                db 0, DIR_LEFT
                dw START_Y
                db 0, 0
                dw 0, 0

                db TYPE_GOOMBA, ES_WAITING
                dw 25*TILE_SIZE
                db 0, DIR_LEFT
                dw START_Y
                db 0, 0
                dw 0, 0

                db TYPE_KOOPA, ES_WAITING
                dw 33*TILE_SIZE
                db 0, DIR_LEFT
                dw START_Y
                db 0, 0
                dw 0, 0

                db TYPE_GOOMBA, ES_WAITING
                dw 44*TILE_SIZE
                db 0, DIR_LEFT
                dw START_Y
                db 0, 0
                dw 0, 0

                db TYPE_KOOPA, ES_WAITING
                dw 48*TILE_SIZE
                db 0, DIR_LEFT
                dw START_Y
                db 0, 0
                dw 0, 0

                ; two empty records
                times 2*ENTITY_SIZE db 0

; ===== items (mushrooms and popped coins) =====
itemTable       times ITEM_TABLE_BYTES db 0

; ===== stomp chain points =====
stompPoints     dw 100, 200, 400, 500, 800, 1000, 2000, 4000, 5000, 8000

; ===== score and status =====
scoreLow        dw 0                ; score low word
scoreHigh       dw 0                ; score high word
coinCount       db 0                ; coins 0 to 99
livesLeft       db START_LIVES      ; lives

gameState       dw ST_TITLE         ; current state
menuSelection   db MENU_START       ; menu item picked

; ===== texts (end with 0) =====
txtScore        db 'SCORE', TEXT_END
txtCoins        db 'COINS', TEXT_END
txtWorld        db 'WORLD', TEXT_END
txtTime         db 'TIME', TEXT_END
txtLives        db 'LIVES', TEXT_END
txtHealth       db 'HEALTH', TEXT_END
txtWorldNumber  db '1-1', TEXT_END
txtHint         db ' ARROWS move  SHIFT run  SPACE jump  P pause  ESC title  T time=5  C +99 coins', TEXT_END

txtTitle        db 'S U P E R   M A R I O   E N G I N E', TEXT_END
txtSubtitle     db 'an 8088 assembly game for the COAL course', TEXT_END
txtStart        db '  START GAME  ', TEXT_END
txtExit         db '     EXIT     ', TEXT_END
txtMenuHelp     db 'UP/DOWN choose    ENTER select    ESC exit', TEXT_END
txtTeam         db 'Team: Ali (25F-0837), Subhan, Tufail', TEXT_END
txtPaused       db 'P A U S E D', TEXT_END
txtPauseHelp    db 'P resume    ESC title', TEXT_END
txtWorldLine    db 'WORLD 1-1', TEXT_END
txtLevelDone    db 'L E V E L   C O M P L E T E !', TEXT_END
txtGameOver     db 'G A M E   O V E R', TEXT_END
txtFinalScore   db 'SCORE', TEXT_END
txtCoinsLine    db 'COINS', TEXT_END
txtTimeLeft     db 'TIME LEFT', TEXT_END
txtTimeBonus    db 'TIME BONUS (TIME x 50)', TEXT_END
txtPressEnter   db 'press ENTER', TEXT_END
