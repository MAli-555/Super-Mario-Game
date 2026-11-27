; =====================================================================
; const.asm - numbers for enemies, items, score, HUD and screens (Modules 11-14)
; written by: Tufail
; =====================================================================

; ===== enemies and items (records of 14 bytes) =====
E_TYPE          equ 0               ; byte: what it is
E_STATE         equ 1               ; byte: what it is doing
E_X             equ 2               ; word: x in pixels
E_XFRAC         equ 4               ; byte: x fraction
E_DIR           equ 5               ; byte: left or right
E_Y             equ 6               ; word: y in pixels
E_YFRAC         equ 8               ; byte: y fraction
E_SPEEDY        equ 10              ; word: falling speed
E_TIMER         equ 12              ; word: timer
ENTITY_SIZE     equ 14              ; bytes in one record
MAX_ITEMS       equ 4               ; mushrooms and coins at one time
ITEM_TABLE_BYTES equ MAX_ITEMS * ENTITY_SIZE

TYPE_NONE       equ 0               ; empty record
TYPE_GOOMBA     equ 1               ; goomba
TYPE_KOOPA      equ 2               ; koopa
TYPE_MUSHROOM   equ 3               ; mushroom
TYPE_COINPOP    equ 4               ; coin popping out of a block

ES_WAITING      equ 0               ; not started yet
ES_WALKING      equ 1               ; walking
ES_FLAT         equ 2               ; flat goomba
ES_SHELL        equ 3               ; shell standing still
ES_SLIDING      equ 4               ; shell sliding

DIR_LEFT        equ 0               ; moving left
DIR_RIGHT       equ 1               ; moving right

ENTITY_W        equ 16              ; enemy width
ENTITY_H        equ 16              ; enemy height
ENTITY_RIGHT    equ 15              ; last pixel on the right
ENTITY_MIDDLE   equ 8               ; middle of an enemy
FOOT_LEFT       equ 2               ; left foot (from x)
FOOT_RIGHT      equ 13              ; right foot (from x)
LEFT_BEHIND     equ 48              ; removed when this far left of the camera
STOMP_LINE      equ 8               ; upper half of an enemy

; ===== points =====
POINTS_COIN     equ 200             ; coin
POINTS_BRICK    equ 50              ; broken brick
POINTS_MUSHROOM equ 1000            ; mushroom
POINTS_KICK     equ 400             ; kick a shell
POINTS_SHELL_KILL equ 500           ; enemy hit by a shell
TIME_BONUS      equ 50              ; points per second left
CHAIN_ONE_UP    equ 10              ; 11th stomp gives a life
SCORE_MAX_HIGH  equ 000Fh           ; 999999 = 000F423Fh
SCORE_MAX_LOW   equ 423Fh
STOMP_HIGH      equ 0F800h          ; bounce with jump held (-8.0)

; ===== blocks and items =====
COINPOP_TICKS   equ 8               ; frames a popped coin is shown
COINPOP_STEP    equ 3               ; pixels it rises each frame


BLINKING_TICKS  equ 36              ; 2 seconds of blinking
FLAT_TICKS      equ 18              ; flat goomba stays 1 second
KICK_GRACE      equ 8               ; frames a kicked shell ignores mario
MAX_ENEMIES     equ 8               ; enemies at one time
ENEMY_TABLE_BYTES equ MAX_ENEMIES * ENTITY_SIZE
COINS_FOR_LIFE  equ 100             ; coins for an extra life

START_LIVES     equ 3               ; lives at start
MAX_LIVES       equ 99              ; most lives

GOOMBA_SPEED    equ 00D3h           ; 0.82  (spec 0.5)
KOOPA_SPEED     equ 013Ch           ; 1.24  (spec 0.75)
SHELL_SPEED     equ 04F2h           ; 4.95  (spec 3.0)
MUSHROOM_SPEED  equ 01A6h           ; 1.65  (spec 1.0)

; ===== text and HUD =====
TEXT_END        equ 0               ; end of a text
CH_ZERO         equ '0'             ; first digit character
CH_X            equ 'x'             ; "x" before coins and lives
DECIMAL_BASE    equ 10              ; divide by 10 for digits
ATTR_HUD        equ COL_WHITE               ; white on black
ATTR_HINT       equ COL_LGREY               ; grey on black
ATTR_HURRY      equ COL_YELLOW              ; time below 100
ATTR_HEART_ON   equ COL_LRED                ; full heart
ATTR_HEART_OFF  equ COL_DGREY               ; empty heart
HUD_LABEL_ROW   equ 0               ; row of the HUD names
HUD_VALUE_ROW   equ 1               ; row of the HUD numbers
HUD_SCORE_COL   equ 3
HUD_COINS_COL   equ 18
HUD_WORLD_COL   equ 32
HUD_TIME_COL    equ 46
HUD_LIVES_COL   equ 57
HUD_HEALTH_COL  equ 69
SCORE_DIGITS    equ 6               ; 000000
COIN_DIGITS     equ 2               ; 00
TIME_DIGITS     equ 3               ; 300
LIVES_TWO_DIGITS equ 10             ; lives from 10 need 2 digits
ONE_DIGIT       equ 1               ; lives below 10
HEART_GAP       equ 2               ; columns between hearts
HINT_ROW        equ 24              ; bottom row
HURRY_TIME      equ 100             ; time blinks below this
HURRY_BLINK_BIT equ 8               ; blink speed

; ===== screens =====
ATTR_BOX        equ COL_WHITE + COL_BLUE*16     ; white on blue
ATTR_TITLE      equ COL_YELLOW + COL_BLUE*16    ; yellow on blue
ATTR_TEAM       equ COL_LCYAN + COL_BLUE*16     ; light cyan on blue
ATTR_PICKED     equ COL_BLACK + COL_YELLOW*16   ; black on yellow (menu pick)
BOX_TOP_LEFT    equ 201             ; box corner characters
BOX_TOP_RIGHT   equ 187
BOX_BOTTOM_LEFT equ 200
BOX_BOTTOM_RIGHT equ 188
BOX_H_LINE      equ 205             ; double line across
BOX_V_LINE      equ 186             ; double line down
BOX_CORNERS     equ 2               ; two corners in each line
BOX_LINE_SIZE   equ 1               ; lines are 1 cell thick

TITLE_BOX_COL   equ 12              ; title box
TITLE_BOX_ROW   equ 3
TITLE_BOX_W     equ 56
TITLE_BOX_H     equ 15
TITLE_NAME_ROW  equ 5
TITLE_SUB_ROW   equ 7
MENU_START_ROW  equ 10
MENU_EXIT_ROW   equ 12
MENU_HELP_ROW   equ 14
TEAM_ROW        equ 16

PAUSE_BOX_COL   equ 27              ; pause box
PAUSE_BOX_ROW   equ 9
PAUSE_BOX_W     equ 26
PAUSE_BOX_H     equ 6
PAUSE_TEXT_ROW  equ 10
PAUSE_HELP_ROW  equ 12

END_BOX_COL     equ 16              ; level complete / game over box
END_BOX_ROW     equ 5
END_BOX_W       equ 48
END_BOX_H       equ 14
END_TITLE_ROW   equ 7
END_LINE1_ROW   equ 10
END_LINE2_ROW   equ 11
END_LINE3_ROW   equ 12
END_LINE4_ROW   equ 13
END_ENTER_ROW   equ 16
STAT_NAME_COL   equ 21              ; names on the left
STAT_VALUE_COL  equ 52              ; numbers on the right
BONUS_DIGITS    equ 5               ; up to 15000

LIFE_WORLD_ROW  equ 9               ; life lost screen
LIFE_MARIO_X    equ 140             ; mario picture (pixels)
LIFE_MARIO_Y    equ 96
LIFE_TEXT_COL   equ 41              ; "x 3"
LIFE_TEXT_ROW   equ 13
LIVES_DIGITS    equ 2

; ===== game states =====
ST_TITLE        equ 0               ; title screen
ST_PLAYING      equ 1               ; playing
ST_PAUSED       equ 2               ; paused
ST_DYING        equ 3               ; death animation
ST_LIFE_LOST    equ 4               ; lives left screen
ST_WIN          equ 5               ; flag slide
ST_LEVEL_DONE   equ 6               ; level complete screen
ST_GAME_OVER    equ 7               ; game over screen
ST_EXIT         equ 8               ; leave program

; ===== title menu =====
MENU_START      equ 0               ; START GAME
MENU_EXIT       equ 1               ; EXIT
