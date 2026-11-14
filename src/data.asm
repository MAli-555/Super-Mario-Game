; Mario

marioX          dw START_X          ; world x in whole pixels
marioXFrac      db 0                ; fraction part of x
marioY          dw START_Y*256      ; y in 8.8 fixed point
marioVX         dw 0                ; horizontal speed (8.8, signed)
marioVY         dw 0                ; vertical speed (8.8, signed)
onGround        db 1                ; 1 = standing on solid tile
facing          db 1                ; 1 = right, 0 = left
form            db 0                ; 0 = small, 1 = super
hp              db 1                ; health: 1 small, 2 super
invulnTimer     dw 0                ; blinking time left in ticks
stompChain      db 0                ; stores number of enemies killed in one jump

; Camera 
cameraX         dw 0                ; world x (left edge) of screen

; Score and status

scoreLo         dw 0                ; low word of 32-bit score
scoreHi         dw 0                ; high word of 32-bit score
coins           db 0                ; coin counter 0 to 99
lives           db START_LIVES
timeLeft        dw LEVEL_TIME

; Timer
ticks           dw 0                ; increased by timer handler
secCounter      db 0                ; counts ticks up to one second
oldTimer        dd 0                ; saved original timer

; Keyboard
keys            times 128 db 0      ; 1 = key held, 0 = released
oldKb           dd 0                ; saved original keyboard vector

; Game
state           dw ST_TITLE         ; current game state
menuSel         db 0                ; 0 = START, 1 = EXIT
bufSeg          dw 0                ; frame buffer segment