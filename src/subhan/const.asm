; =====================================================================
; const.asm - numbers for keyboard, timer, physics and collision (Modules 7-10)
; written by: Subhan
; =====================================================================

KEYBOARD_INT    equ 09h             ; keyboard interrupt
TIMER_INT       equ 1Ch             ; user timer interrupt
KEYBOARD_PORT   equ 60h             ; port with the scan code
PIC_COMMAND     equ 20h             ; PIC command port
PIC_EOI         equ 20h             ; end of interrupt value

; ===== keyboard scan codes =====
KEY_ESC         equ 01h             ; Esc
KEY_ENTER       equ 1Ch             ; Enter
KEY_P           equ 19h             ; P
KEY_T           equ 14h             ; T (debug time)
KEY_C           equ 2Eh             ; C (debug coins)
KEY_LSHIFT      equ 2Ah             ; Left Shift
KEY_SPACE       equ 39h             ; Space
KEY_UP          equ 48h             ; Up arrow
KEY_LEFT        equ 4Bh             ; Left arrow
KEY_RIGHT       equ 4Dh             ; Right arrow
KEY_DOWN        equ 50h             ; Down arrow
KEY_EXTENDED    equ 0E0h            ; extra byte before arrow keys
KEY_RELEASE_BIT equ 80h             ; key let go
KEY_CODE_MASK   equ 7Fh             ; scan code without the release bit
KEY_TABLE_SIZE  equ 128             ; one byte per key

SMALL_HP        equ 1               ; small mario health
MAX_HP          equ 2               ; super mario health
FORM_SMALL      equ 0               ; small mario
FORM_SUPER      equ 1               ; super mario
LEVEL_TIME      equ 300             ; seconds per life
TICKS_PER_SEC   equ 18              ; ticks in one second
TICKS_LONG_SEC  equ 19              ; every 5th second has 19 ticks
LONG_SECOND     equ 4               ; place of the long second
SECONDS_IN_PATTERN equ 5            ; 5 seconds = 91 ticks = 18.2 a second

SMALL_H         equ 16              ; small mario height
SUPER_H         equ 32              ; super mario height
PIT_Y           equ 192             ; below this mario dies
MARIO_MAX_X     equ 944             ; right end of level minus mario width
HIT_LEFT        equ 2               ; hitbox left side (from x)
HIT_RIGHT       equ 13              ; hitbox right side (from x)
HIT_WIDTH       equ 12              ; hitbox width
HIT_CENTER      equ 8               ; middle of mario
TILE_ALIGN      equ 0FFF0h          ; and with this = start of the tile
SIGN_BIT        equ 80h             ; minus sign bit of a byte
ALL_ONES        equ 0FFh            ; byte with all bits on

; ===== physics (8.8 fixed point, made for 18 frames a second) =====
; speeds = spec * 1.648, accelerations = spec * 2.72
WALK_ACCEL      equ 0057h           ; 0.34  (spec 0.125)
FRICTION        equ 002Bh           ; 0.17  (spec 0.0625)
MAX_WALK        equ 0278h           ; 2.47  (spec 1.5)
MAX_RUN         equ 041Fh           ; 4.12  (spec 2.5)
GRAVITY         equ 00AEh           ; 0.68  (spec 0.25)
JUMP_SPEED      equ 0F6F0h          ; -9.06 (spec -5.5)
JUMP_CUT        equ 0FCB4h          ; -3.30 (spec -2.0)
MAX_FALL        equ 0697h           ; 6.59  (spec 4.0)
STOMP_BOUNCE    equ 0FB0Eh          ; -4.95 (spec -3.0)
