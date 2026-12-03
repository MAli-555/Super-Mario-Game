; =====================================================================
; const.asm - numbers for death, win and debug keys (Module 15)
; written by: Ali, Subhan and Tufail
; =====================================================================

; ===== death and win =====
DEATH_HOP       equ 0F780h          ; jump speed of the death hop (-8.5)
DYING_TICKS     equ 27              ; death animation (1.5 s)
LIFE_LOST_TICKS equ 36              ; life lost screen (2 s)
WIN_SLIDE       equ 0               ; win step: slide down the pole
WIN_WALK        equ 1               ; win step: walk away
WIN_SLIDE_STEP  equ 6               ; pixels per frame down the pole
WIN_WALK_TICKS  equ 18              ; walk for 1 second
POLE_OFFSET     equ 6               ; mario x = pole tile x - 6
POLE_BASE_Y     equ 144             ; top of the pole base block
FLAG_ROW_TOP    equ 3               ; feet on rows 2-3 = 5000
FLAG_ROW_HIGH   equ 4               ; row 4 = 2000
FLAG_ROW_MID    equ 5               ; row 5 = 800
FLAG_ROW_LOW    equ 7               ; rows 6-7 = 400, lower = 100
FLAG_POINTS_TOP equ 5000
FLAG_POINTS_HIGH equ 2000
FLAG_POINTS_MID equ 800
FLAG_POINTS_LOW equ 400
FLAG_POINTS_BOTTOM equ 100

DEBUG_TIME      equ 5               ; time after T key
DEBUG_COINS     equ 99              ; coins added by C key
