; =====================================================================
; constant.asm - all fixed numbers of the game
; only EQU lines, so this file adds no bytes
; =====================================================================

; ===== true / false =====
TRUE            equ 1               ; flag on
FALSE           equ 0               ; flag off

; ===== characters =====
CH_SPACE        equ 32              ; empty cell
CH_HEART        equ 3               ; heart for health
CH_FULL         equ 219             ; full block
CH_LOWER        equ 220             ; lower half block
CH_UPPER        equ 223             ; upper half block
CH_SHADE1       equ 176             ; light shade
CH_SHADE2       equ 177             ; medium shade
CH_SHADE3       equ 178             ; dark shade
CH_POLE         equ 186             ; double line for the flag pole
CH_QUESTION     equ '?'             ; question mark on "?" blocks

; ===== DOS and BIOS services =====
DOS_INT         equ 21h             ; DOS interrupt
DOS_GET_VECTOR  equ 35h             ; get interrupt vector
DOS_SET_VECTOR  equ 25h             ; set interrupt vector
DOS_EXIT        equ 4Ch             ; end program
EXIT_CODE_OK    equ 00h             ; return code 0

VIDEO_INT       equ 10h             ; BIOS video interrupt
VIDEO_SET_MODE  equ 00h             ; set video mode
VIDEO_CURSOR    equ 01h             ; set cursor shape
VIDEO_BLINK     equ 1003h           ; blink on/off service
BLINK_OFF       equ 00h             ; 0 = bright back colours, no blink
CURSOR_HIDE     equ 2000h           ; cursor shape that hides it

KEYBOARD_INT    equ 09h             ; keyboard interrupt
TIMER_INT       equ 1Ch             ; user timer interrupt
KEYBOARD_PORT   equ 60h             ; port with the scan code
PIC_COMMAND     equ 20h             ; PIC command port
PIC_EOI         equ 20h             ; end of interrupt value

; ===== text screen =====
VIDEO_SEG       equ 0B800h          ; text video memory
MODE_TEXT       equ 03h             ; 80 x 25 colour text
SCREEN_COLS     equ 80              ; columns on screen
SCREEN_ROWS     equ 25              ; rows on screen
SCREEN_CELLS    equ 2000            ; 80 * 25 cells
BYTES_PER_ROW   equ 160             ; 80 cells * 2 bytes
ROW_SHIFT_128   equ 7               ; row * 128
ROW_SHIFT_32    equ 5               ; row * 32
BLANK_CELL      equ 0720h           ; space, grey on black

; ===== colours =====
COL_BLACK       equ 0
COL_BLUE        equ 1
COL_GREEN       equ 2
COL_CYAN        equ 3
COL_RED         equ 4
COL_MAGENTA     equ 5
COL_BROWN       equ 6
COL_LGREY       equ 7
COL_DGREY       equ 8
COL_LBLUE       equ 9
COL_LGREEN      equ 10
COL_LCYAN       equ 11
COL_LRED        equ 12
COL_LMAGENTA    equ 13
COL_YELLOW      equ 14
COL_WHITE       equ 15
FG              equ 256             ; colour * FG = text colour of a cell
BG              equ 4096            ; colour * BG = back colour of a cell
BG_MASK         equ 0F0h            ; back colour bits of the colour byte

; ===== ready made cells =====
SKY_CELL        equ CH_SPACE + COL_WHITE*FG + COL_LBLUE*BG

; ===== virtual pixels (game logic uses 320 x 200) =====
SCREEN_W        equ 320             ; screen width in pixels
SCREEN_H        equ 200             ; screen height in pixels
PX_TO_COL_SHIFT equ 2               ; column = x / 4
PX_TO_ROW_SHIFT equ 3               ; row = y / 8

; ===== tiles and map =====
TILE_SIZE       equ 16              ; tile size in pixels
TILE_SHIFT      equ 4               ; tile = pixel / 16
TILE_MASK       equ 15              ; pixel inside a tile
TILE_COLS_CELLS equ 4               ; tile = 4 columns
TILE_ROWS_CELLS equ 2               ; tile = 2 rows
TILE_ROW_SHIFT  equ 1               ; text row = tile row * 2
TILE_COL_SHIFT  equ 2               ; text column = tile column * 4
TILE_ART_SHIFT  equ 4               ; tile picture = code * 16 bytes
DRAW_TILES      equ 21              ; 20 tiles + 1 part tile
MAP_W           equ 60              ; level width in tiles
MAP_H           equ 12              ; level height in tiles
MAP_SIZE        equ 720             ; 60 * 12 bytes
MAP_FIRST_ROW   equ 1               ; row 0 is for the HUD
LEVEL_W_PX      equ 960             ; level width in pixels
HUD_H           equ 16              ; HUD height in pixels
GROUND_ROW      equ 10              ; first ground row

; ===== tile codes =====
T_SKY           equ 0               ; sky
T_GROUND        equ 1               ; ground
T_BRICK         equ 2               ; brick
T_QCOIN         equ 3               ; "?" block with coin
T_QMUSH         equ 4               ; "?" block with mushroom
T_EMPTY         equ 5               ; used block
T_PIPE_TL       equ 6               ; pipe top left
T_PIPE_TR       equ 7               ; pipe top right
T_PIPE_BL       equ 8               ; pipe body left
T_PIPE_BR       equ 9               ; pipe body right
T_STAIR         equ 10              ; stair block
T_COIN          equ 11              ; coin
T_FLAG          equ 12              ; flag pole
T_FLAG_TOP      equ 13              ; flag pole with the flag

; ===== tile picture cells =====
GROUND_CELL     equ CH_SHADE3 + COL_BROWN*FG + COL_RED*BG      ; brown/red dirt
BRICK_CELL      equ CH_UPPER + COL_RED*FG + COL_BLACK*BG       ; red brick over dark line
MORTAR_CELL     equ CH_FULL + COL_BLACK*FG                     ; dark line between bricks
QBOX_CELL       equ CH_SPACE + COL_YELLOW*BG                   ; yellow box
QMARK_CELL      equ CH_QUESTION + COL_BROWN*FG + COL_YELLOW*BG ; "?" on yellow
QBASE_CELL      equ CH_UPPER + COL_YELLOW*FG + COL_BROWN*BG    ; box bottom edge
EMPTY_CELL      equ CH_SHADE1 + COL_BLACK*FG + COL_BROWN*BG    ; used block
EMPTY_BASE      equ CH_UPPER + COL_BROWN*FG + COL_DGREY*BG     ; used block edge
PIPE_LIGHT      equ CH_FULL + COL_LGREEN*FG                    ; pipe shine
PIPE_DARK       equ CH_FULL + COL_GREEN*FG                     ; pipe body
STAIR_CELL      equ CH_SHADE3 + COL_BROWN*FG + COL_LGREY*BG    ; stone block
COIN_TOP        equ CH_LOWER + COL_YELLOW*FG + COL_LBLUE*BG    ; coin top half
COIN_BOTTOM     equ CH_UPPER + COL_YELLOW*FG + COL_LBLUE*BG    ; coin bottom half
POLE_CELL       equ CH_POLE + COL_WHITE*FG + COL_LBLUE*BG      ; flag pole
FLAG_FULL       equ CH_FULL + COL_LGREEN*FG                    ; flag cloth
FLAG_LOW        equ CH_LOWER + COL_LGREEN*FG + COL_LBLUE*BG    ; flag lower half
FLAG_HIGH       equ CH_UPPER + COL_LGREEN*FG + COL_LBLUE*BG    ; flag upper half

; ===== sprites =====
SPRITE_W        equ 0               ; offset of width in a sprite
SPRITE_H        equ 2               ; offset of height in a sprite
SPRITE_HEADER   equ 4               ; cells start after width and height
SPRITE_COLS     equ 4               ; every sprite is 4 cells wide
SMALL_ROWS      equ 2               ; 16 pixel high sprite = 2 rows
BIG_ROWS        equ 4               ; 32 pixel high sprite = 4 rows
SPRITE_NONE     equ 0               ; flags: normal drawing
SPRITE_MIRROR   equ 1               ; flag: face left
SPRITE_BLINK    equ 2               ; flag: draw only on even frames
BLINK_FRAME_BIT equ 1               ; odd frame bit

; sprite colours
M_RED           equ COL_RED                 ; mario cap and shirt
M_SKIN          equ COL_LRED                ; mario face
M_BLUE          equ COL_BLUE                ; mario overalls
M_SHOE          equ COL_BROWN               ; mario hair and shoes
G_BODY          equ COL_BROWN               ; goomba body
G_EYE           equ COL_WHITE               ; goomba eyes
G_FOOT          equ COL_DGREY               ; goomba feet
K_SHELL         equ COL_GREEN               ; koopa shell
K_SHINE         equ COL_LGREEN              ; koopa shell shine
K_SKIN          equ COL_YELLOW              ; koopa head and feet
K_BELLY         equ COL_WHITE               ; shell bottom
R_CAP           equ COL_RED                 ; mushroom cap
R_SPOT          equ COL_WHITE               ; mushroom spots
R_STEM          equ COL_YELLOW              ; mushroom stem
C_GOLD          equ COL_YELLOW              ; coin
NO_CELL         equ 0                       ; see-through cell

; mario poses
POSE_STAND      equ 0               ; standing picture
POSE_RUN        equ 1               ; running picture
POSE_JUMP       equ 2               ; jumping picture
POSE_COUNT      equ 3               ; pictures per form
RUN_FRAME_BIT   equ 4               ; swap run picture every 4 frames
WALK_FRAME_BIT  equ 8               ; swap goomba steps every 8 frames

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

; ===== game limits =====
START_LIVES     equ 3               ; lives at start
MAX_LIVES       equ 99              ; most lives
SMALL_HP        equ 1               ; small mario health
MAX_HP          equ 2               ; super mario health
FORM_SMALL      equ 0               ; small mario
FORM_SUPER      equ 1               ; super mario
LEVEL_TIME      equ 300             ; seconds per life
TICKS_PER_SEC   equ 18              ; ticks in one second
TICKS_LONG_SEC  equ 19              ; every 5th second has 19 ticks
LONG_SECOND     equ 4               ; place of the long second
SECONDS_IN_PATTERN equ 5            ; 5 seconds = 91 ticks = 18.2 a second
BLINKING_TICKS  equ 36              ; 2 seconds of blinking
FLAT_TICKS      equ 18              ; flat goomba stays 1 second
KICK_GRACE      equ 8               ; frames a kicked shell ignores mario
MAX_ENEMIES     equ 8               ; enemies at one time
ENEMY_TABLE_BYTES equ MAX_ENEMIES * ENTITY_SIZE
COINS_FOR_LIFE  equ 100             ; coins for an extra life
DEBUG_TIME      equ 5               ; time after T key
DEBUG_COINS     equ 99              ; coins added by C key
CAMERA_FOLLOW   equ 160             ; camera follows after this x
CAMERA_MAX      equ 640             ; last camera position
START_X         equ 32              ; mario start x
START_Y         equ 144             ; mario start y (row 9)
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
FACE_LEFT       equ 0               ; looking left
FACE_RIGHT      equ 1               ; looking right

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
GOOMBA_SPEED    equ 00D3h           ; 0.82  (spec 0.5)
KOOPA_SPEED     equ 013Ch           ; 1.24  (spec 0.75)
SHELL_SPEED     equ 04F2h           ; 4.95  (spec 3.0)
MUSHROOM_SPEED  equ 01A6h           ; 1.65  (spec 1.0)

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
