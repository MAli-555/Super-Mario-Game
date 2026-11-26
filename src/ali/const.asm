; =====================================================================
; const.asm - numbers for screen, colours, tiles, sprites and camera (Modules 1-6)
; written by: Ali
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

CAMERA_FOLLOW   equ 160             ; camera follows after this x
CAMERA_MAX      equ 640             ; last camera position
START_X         equ 32              ; mario start x
START_Y         equ 144             ; mario start y (row 9)

FACE_LEFT       equ 0               ; looking left
FACE_RIGHT      equ 1               ; looking right
