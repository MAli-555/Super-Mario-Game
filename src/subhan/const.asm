
; const.asm - constants for keyboard, timer, physics and collision
; written by: Subhan

; keyboard and timer interrupts
KEYBOARD_INT equ 09h
TIMER_INT equ 1Ch
KEYBOARD_PORT equ 60h
PIC_COMMAND equ 20h
PIC_EOI equ 20h

; keyboard scan codes
KEY_ESC equ 01h
KEY_ENTER equ 1Ch
KEY_P equ 19h
KEY_T equ 14h
KEY_C equ 2Eh
KEY_LSHIFT equ 2Ah
KEY_SPACE equ 39h
KEY_UP equ 48h
KEY_LEFT equ 4Bh
KEY_RIGHT equ 4Dh
KEY_DOWN equ 50h
KEY_EXTENDED equ 0E0h
KEY_RELEASE_BIT equ 80h
KEY_CODE_MASK equ 7Fh
KEY_TABLE_SIZE equ 128

; mario health and form
SMALL_HP equ 1
MAX_HP equ 2
FORM_SMALL equ 0
FORM_SUPER equ 1
LEVEL_TIME equ 300

; timer settings
TICKS_PER_SEC equ 18
TICKS_LONG_SEC equ 19
LONG_SECOND equ 4
SECONDS_IN_PATTERN equ 5

; mario size and collision
SMALL_H equ 16
SUPER_H equ 32
PIT_Y equ 192
MARIO_MAX_X equ 944
HIT_LEFT equ 2
HIT_RIGHT equ 13
HIT_WIDTH equ 12
HIT_CENTER equ 8
TILE_ALIGN equ 0FFF0h

; values used for signed speed calculations
SIGN_BIT equ 80h
ALL_ONES equ 0FFh

; physics values use 8.8 fixed point
WALK_ACCEL equ 0057h
FRICTION equ 002Bh
MAX_WALK equ 0278h
MAX_RUN equ 041Fh
GRAVITY equ 00AEh
JUMP_SPEED equ 0F6F0h
JUMP_CUT equ 0FCB4h
MAX_FALL equ 0697h
STOMP_BOUNCE equ 0FB0Eh
