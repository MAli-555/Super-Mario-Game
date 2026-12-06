
; ===== Entity information =====
E_TYPE  equ 0    ; type of entity
E_STATE equ 1    ; current state
E_X  equ 2    ; x position
E_XFRAC  equ 4  ; fraction of x
E_DIR    equ 5    ; moving direction
E_Y equ 6   ; y position
E_YFRAC    equ 8    ; fraction of y
E_SPEEDY   equ 10   ; falling speed
E_TIMER equ 12    ; timer value

ENTITY_SIZE     equ 14  ; size of one entity
MAX_ITEMS       equ 4 ; maximum mushrooms and coins
ITEM_TABLE_BYTES equ MAX_ITEMS * ENTITY_SIZE

; entity types
TYPE_NONE   equ 0   ; empty
TYPE_GOOMBA   equ 1  ; goomba
TYPE_KOOPA   equ 2   ; koopa
TYPE_MUSHROOM   equ 3  ; mushroom
TYPE_COINPOP    equ 4   ; coin from block

; entity states
ES_WAITING      equ 0       ; not started
ES_WALKING      equ 1       ; walking
ES_FLAT equ 2               ; flattened goomba
ES_SHELL        equ 3       ; shell standing still
ES_SLIDING      equ 4       ; shell moving

DIR_LEFT        equ 0       ; left
DIR_RIGHT equ 1             ; right

; dimensions and positions
ENTITY_W        equ 16
ENTITY_H        equ 16
ENTITY_RIGHT    equ 15
ENTITY_MIDDLE equ 8
FOOT_LEFT       equ 2
FOOT_RIGHT      equ 13

LEFT_BEHIND     equ 48      ; remove entity behind camera
STOMP_LINE      equ 8

; ===== Points =====
POINTS_COIN     equ 200
POINTS_BRICK    equ 50      ; breaking a brick
POINTS_MUSHROOM equ 1000
POINTS_KICK      equ 400

POINTS_SHELL_KILL equ 500  ; enemy hit by shell
TIME_BONUS      equ 50
CHAIN_ONE_UP    equ 10     ; extra life after 11 stomps

SCORE_MAX_HIGH  equ 000Fh
SCORE_MAX_LOW   equ 423Fh
STOMP_HIGH  equ 0F800h

; items and blocks
COINPOP_TICKS   equ 8       ; coin display time
COINPOP_STEP equ 3          ; upward movement

BLINKING_TICKS  equ 36
FLAT_TICKS   equ 18      ; flat goomba time
KICK_GRACE  equ 8       ; shell protection frames

MAX_ENEMIES     equ 8
ENEMY_TABLE_BYTES equ MAX_ENEMIES * ENTITY_SIZE
COINS_FOR_LIFE  equ 100     ; coins needed for extra life

START_LIVES     equ 3
MAX_LIVES equ 99

; movement speeds
GOOMBA_SPEED equ 00D3h
KOOPA_SPEED  equ 013Ch

SHELL_SPEED  equ 04F2h
MUSHROOM_SPEED  equ 01A6h

; ===== HUD and text =====
TEXT_END  equ 0
CH_ZERO   equ '0'
CH_X       equ 'x'
DECIMAL_BASE    equ 10

ATTR_HUD equ COL_WHITE
ATTR_HINT  equ COL_LGREY
ATTR_HURRY equ COL_YELLOW

ATTR_HEART_ON   equ COL_LRED
ATTR_HEART_OFF  equ COL_DGREY

HUD_LABEL_ROW   equ 0
HUD_VALUE_ROW   equ 1

HUD_SCORE_COL equ 3
HUD_COINS_COL equ 18
HUD_WORLD_COL equ 32
HUD_TIME_COL  equ 46


HUD_LIVES_COL equ 57
HUD_HEALTH_COL  equ 69

SCORE_DIGITS equ 6
COIN_DIGITS  equ 2
TIME_DIGITS  equ 3

LIVES_TWO_DIGITS equ 10
ONE_DIGIT       equ 1

HEART_GAP equ 2
HINT_ROW  equ 24


HURRY_TIME      equ 100
HURRY_BLINK_BIT equ 8

; ===== Screen colors =====
ATTR_BOX        equ COL_WHITE + COL_BLUE*16
ATTR_TITLE equ COL_YELLOW + COL_BLUE*16

ATTR_TEAM  equ COL_LCYAN + COL_BLUE*16

ATTR_PICKED     equ COL_BLACK + COL_YELLOW*16

; box characters
BOX_TOP_LEFT    equ 201
BOX_TOP_RIGHT   equ 187

BOX_BOTTOM_LEFT equ 200
BOX_BOTTOM_RIGHT equ 188

BOX_H_LINE  equ 205
BOX_V_LINE  equ 186


BOX_CORNERS   equ 2
BOX_LINE_SIZE equ 1

; title screen positions
TITLE_BOX_COL equ 12
TITLE_BOX_ROW equ 3
TITLE_BOX_W   equ 56
TITLE_BOX_H     equ 15

TITLE_NAME_ROW equ 5
TITLE_SUB_ROW  equ 7
MENU_START_ROW equ 10
MENU_EXIT_ROW  equ 12
MENU_HELP_ROW   equ 14
TEAM_ROW        equ 16

; pause menu
PAUSE_BOX_COL equ 27
PAUSE_BOX_ROW equ 9
PAUSE_BOX_W   equ 26
PAUSE_BOX_H     equ 6
PAUSE_TEXT_ROW  equ 10
PAUSE_HELP_ROW  equ 12

; end screen
END_BOX_COL     equ 16
END_BOX_ROW     equ 5

END_BOX_W       equ 48
END_BOX_H       equ 14

END_TITLE_ROW   equ 7
END_LINE1_ROW   equ 10
END_LINE2_ROW   equ 11

END_LINE3_ROW   equ 12
END_LINE4_ROW   equ 13
END_ENTER_ROW   equ 16

STAT_NAME_COL   equ 21
STAT_VALUE_COL  equ 52
BONUS_DIGITS    equ 5

; life lost screen
LIFE_WORLD_ROW  equ 9
LIFE_MARIO_X    equ 140
LIFE_MARIO_Y    equ 96

LIFE_TEXT_COL   equ 41
LIFE_TEXT_ROW   equ 13
LIVES_DIGITS    equ 2

; ===== Game states =====
ST_TITLE     equ 0
ST_PLAYING   equ 1   ; game running
ST_PAUSED    equ 2     ; paused
ST_DYING     equ 3  ; death animation
ST_LIFE_LOST equ 4
ST_WIN          equ 5 ; winning animation
ST_LEVEL_DONE   equ 6
ST_GAME_OVER    equ 7
ST_EXIT         equ 8       ; exit program

; menu options
MENU_START      equ 0
MENU_EXIT       equ 1
