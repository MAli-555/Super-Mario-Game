SCREEN_W        equ 320         ; screen width's pixels
SCREEN_H        equ 200         ; screen height's pixels
SCREEN_SIZE     equ 64000       ; total bytes on screen(area in pixels)
VIDEO_SEG      equ 0A000h      ; graphics video memory segment
MODE_GRAPHICS   equ 0013h       ; VGA mode
MODE_TEXT       equ 0003h       ; text mode


; tiles and map
TILE_SIZE       equ 16          ; tile width and height
MAP_W           equ 60          ; level width in tiles
MAP_H           equ 12          ; level height in tiles
MAP_SIZE        equ 720         ; MAP_W * MAP_H bytes
LEVEL_W_PX      equ 960         ; level width in pixels
HUD_H           equ 16          ; TOP strip height(Entities Bar)
GROUND_ROW      equ 10          ; first ground row(there are 2)

; Tile codes
T_SKY           equ 0
T_GROUND        equ 1
T_BRICK         equ 2
T_QCOIN         equ 3           ; coin representation
T_QMUSH         equ 4           ; question block with mushroom
T_EMPTY         equ 5           ; used question block
T_PIPE_TL       equ 6           ; pipe top-left
T_PIPE_TR       equ 7           ; pipe top-right
T_PIPE_BL       equ 8           ; pipe body-left
T_PIPE_BR       equ 9           ; pipe body-right
T_STAIR         equ 10
T_COIN          equ 11
T_FLAG          equ 12

; Keyboard scan codes 
KEY_ESC         equ 01h
KEY_ENTER       equ 1Ch
KEY_P           equ 19h
KEY_LSHIFT      equ 2Ah
KEY_SPACE       equ 39h
KEY_UP          equ 48h
KEY_LEFT        equ 4Bh
KEY_RIGHT       equ 4Dh
KEY_DOWN        equ 50h

;Game limits
START_LIVES     equ 3           
MAX_LIVES       equ 99          ; lives can not go above this
MAX_HP          equ 2           ; Super Mario health
LEVEL_TIME      equ 300         ; seconds per life
TICKS_PER_SEC   equ 18          ; timer ticks in one second
BLINKING_TICKS    equ 36        ; Time after hitting (in sec = 2) for blinking
FLAT_TICKS      equ 18          ; flat Goomba stays about 1 second
KICK_GRACE      equ 8           ; frames a kicked shell ignores Mario
MAX_ENEMIES     equ 8           ; enemies active at one time
COINS_FOR_LIFE  equ 100         ; coins needed for an extra life
CAMERA_FOLLOW   equ 160         ; screen x where camera starts following
CAMERA_MAX      equ 640         ; LEVEL_W_PX - SCREEN_W
START_X         equ 32          ; Mario start x in pixels
START_Y         equ 144         ; Mario start y (row 9 * 16)
SMALL_H         equ 16          ; Small Mario height
SUPER_H         equ 32          ; Super Mario height
PIT_Y           equ 192         ; below this Mario dies

;Physics (8.8 fixed point)
WALK_ACCEL      equ 0020h       ; 0.125 px per frame
FRICTION        equ 0010h       ; 0.0625
MAX_WALK        equ 0180h       ; 1.5
MAX_RUN         equ 0280h       ; 2.5
GRAVITY         equ 0040h       ; 0.25
JUMP_SPEED      equ 0FA80h      ; -5.5 (upward)
JUMP_CUT        equ 0FE00h      ; -2.0
MAX_FALL        equ 0400h       ; 4.0
STOMP_BOUNCE    equ 0FD00h      ; -3.0
GOOMBA_SPEED    equ 0080h       ; 0.5
KOOPA_SPEED     equ 00C0h       ; 0.75
SHELL_SPEED     equ 0300h       ; 3.0
MUSHROOM_SPEED  equ 0100h       ; 1.0

; Game states
ST_TITLE        equ 0
ST_PLAYING      equ 1
ST_PAUSED       equ 2
ST_DYING        equ 3
ST_LIFE_LOST    equ 4
ST_WIN          equ 5
ST_LEVEL_DONE   equ 6
ST_GAME_OVER    equ 7
ST_EXIT         equ 8