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