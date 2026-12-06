; =====================================================================
; data.asm - mario, keyboard, input flags and timer (Modules 7-10)
; written by: Subhan
; =====================================================================

; ===== mario =====
marioX          dw START_X          ; x in pixels
marioXFrac      db 0                ; x fraction
marioY          dw START_Y          ; top y in pixels
marioYFrac      db 0                ; y fraction
marioPrevY      dw START_Y          ; y in the last frame
marioSpeedX     dw 0                ; left/right speed
marioSpeedY     dw 0                ; up/down speed
isOnGround      db TRUE             ; standing on something?
marioFacing     db FACE_RIGHT       ; looking left or right
marioForm       db FORM_SMALL       ; small or super
marioHealth     db SMALL_HP         ; 1 = small, 2 = super
invulnTimer     dw 0                ; blink time left
stompChain      db 0                ; stomps in one jump

timeLeft        dw LEVEL_TIME       ; seconds left

; ===== timer =====
tickCount       dw 0                ; added by the timer handler
lastTick        dw 0                ; tick seen by the last frame
ticksThisSecond db 0                ; ticks counted for one second
secondPattern   db 0                ; 0..4, every 5th second is 19 ticks

oldTimerISR     dd 0                ; old INT 1Ch

; ===== keyboard =====
keyTable        times KEY_TABLE_SIZE db 0   ; TRUE = key held
keyHitTable     times KEY_TABLE_SIZE db 0   ; TRUE = key just pressed
extendedKey     db FALSE            ; last byte was E0
oldKeyboardISR  dd 0                ; old INT 9

; ===== input flags =====
leftPressed     db FALSE            ; left arrow held
rightPressed    db FALSE            ; right arrow held
jumpPressed     db FALSE            ; space held
runPressed      db FALSE            ; left shift held
jumpStartPressed db FALSE           ; space just pressed
upPressed       db FALSE            ; up arrow pressed
downPressed     db FALSE            ; down arrow pressed
pausePressed    db FALSE            ; P pressed
enterPressed    db FALSE            ; enter pressed
escPressed      db FALSE            ; esc pressed
debugTimePressed db FALSE           ; T pressed
debugCoinsPressed db FALSE          ; C pressed
