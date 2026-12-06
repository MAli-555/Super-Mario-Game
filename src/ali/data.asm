; data.asm; camera, level map, tile and sprite pictures, frame buffer (Modules 1-6)
cameraX         dw 0                ; x of the left screen edge

frameCount      dw 0                ; frames so far (for blinking)

quitGame        db FALSE            ; TRUE = stop the game loop

; --- tile pictures ---
; every tile = 2 rows of 4 cells, in tile code order
tileArt:
                ; 0 sky
                dw SKY_CELL,    SKY_CELL,    SKY_CELL,    SKY_CELL
                dw SKY_CELL,    SKY_CELL,    SKY_CELL,    SKY_CELL
                ; 1 ground
                dw GROUND_CELL, GROUND_CELL, GROUND_CELL, GROUND_CELL
                dw GROUND_CELL, GROUND_CELL, GROUND_CELL, GROUND_CELL
                ; 2 brick (bricks with dark lines, rows shifted)
                dw BRICK_CELL,  BRICK_CELL,  BRICK_CELL,  MORTAR_CELL
                dw BRICK_CELL,  MORTAR_CELL, BRICK_CELL,  BRICK_CELL
                ; 3 "?" block with coin
                dw QBOX_CELL,   QMARK_CELL,  QMARK_CELL,  QBOX_CELL
                dw QBASE_CELL,  QBASE_CELL,  QBASE_CELL,  QBASE_CELL
                ; 4 "?" block with mushroom (looks the same)
                dw QBOX_CELL,   QMARK_CELL,  QMARK_CELL,  QBOX_CELL
                dw QBASE_CELL,  QBASE_CELL,  QBASE_CELL,  QBASE_CELL
                ; 5 used block
                dw EMPTY_CELL,  EMPTY_CELL,  EMPTY_CELL,  EMPTY_CELL
                dw EMPTY_BASE,  EMPTY_BASE,  EMPTY_BASE,  EMPTY_BASE
                ; 6 pipe top left
                dw PIPE_LIGHT,  PIPE_LIGHT,  PIPE_DARK,   PIPE_DARK
                dw SKY_CELL,    PIPE_LIGHT,  PIPE_DARK,   PIPE_DARK
                ; 7 pipe top right
                dw PIPE_DARK,   PIPE_DARK,   PIPE_DARK,   PIPE_DARK
                dw PIPE_DARK,   PIPE_DARK,   PIPE_DARK,   SKY_CELL
                ; 8 pipe body left
                dw SKY_CELL,    PIPE_LIGHT,  PIPE_DARK,   PIPE_DARK
                dw SKY_CELL,    PIPE_LIGHT,  PIPE_DARK,   PIPE_DARK
                ; 9 pipe body right
                dw PIPE_DARK,   PIPE_DARK,   PIPE_DARK,   SKY_CELL
                dw PIPE_DARK,   PIPE_DARK,   PIPE_DARK,   SKY_CELL
                ; 10 stair block
                dw STAIR_CELL,  STAIR_CELL,  STAIR_CELL,  STAIR_CELL
                dw STAIR_CELL,  STAIR_CELL,  STAIR_CELL,  STAIR_CELL
                ; 11 coin
                dw SKY_CELL,    COIN_TOP,    COIN_TOP,    SKY_CELL
                dw SKY_CELL,    COIN_BOTTOM, COIN_BOTTOM, SKY_CELL
                ; 12 flag pole
                dw SKY_CELL,    SKY_CELL,    POLE_CELL,   SKY_CELL
                dw SKY_CELL,    SKY_CELL,    POLE_CELL,   SKY_CELL
                ; 13 flag pole with flag
                dw FLAG_LOW,    FLAG_FULL,   POLE_CELL,   SKY_CELL
                dw SKY_CELL,    FLAG_HIGH,   POLE_CELL,   SKY_CELL

; ===== level 1-1 (60 x 12 tiles, never changed) =====
levelMap:
                ; row 0
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
                ; row 1
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
                ; row 2
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0, 13,  0,  0,  0
                ; row 3
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0, 12,  0,  0,  0
                ; row 4
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0, 11, 11
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0, 12,  0,  0,  0
                ; row 5
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0, 12,  0,  0,  0
                ; row 6
                db  0,  0,  0,  0,  0,  0,  4,  0,  0,  3,  0,  0,  0,  0,  0,  2,  2,  2,  3,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  2,  2,  2,  4,  3,  0,  0,  0,  0,  0, 10,  0,  0, 12,  0,  0,  0
                ; row 7
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0, 11, 11,  0,  0,  0,  0,  0,  0,  6,  7
                db  0,  0,  0,  0,  0,  0,  0,  0, 11, 11, 11,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0, 10, 10,  0,  0, 12,  0,  0,  0
                ; row 8
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  6,  7,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  8,  9
                db  0,  0, 11, 11, 11,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0, 10, 10, 10,  0,  0, 12,  0,  0,  0
                ; row 9
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  8,  9,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  8,  9
                db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0, 10, 10, 10, 10,  0,  0, 10,  0,  0,  0
                ; row 10
                db  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  0,  0,  1,  1,  1,  1,  1,  1,  1,  1
                db  1,  1,  1,  1,  1,  1,  1,  1,  0,  0,  0,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1
                ; row 11
                db  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  0,  0,  1,  1,  1,  1,  1,  1,  1,  1
                db  1,  1,  1,  1,  1,  1,  1,  1,  0,  0,  0,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1

; ===== working copy of the level (changed while playing) =====
workMap         times MAP_SIZE db 0

; ===== sprites =====
; each sprite: width, height (in cells), then the cells row by row
; CH_UPPER: text colour = top half, back colour = bottom half
; CH_LOWER: text colour = bottom half
; back colour 0 = see-through (the colour behind stays)

; small mario standing (4 x 2)
smallStand      dw SPRITE_COLS, SMALL_ROWS
                dw CH_LOWER+M_SHOE*FG, CH_UPPER+M_RED*FG+M_SKIN*BG, CH_UPPER+M_RED*FG+M_SKIN*BG, CH_UPPER+M_RED*FG+M_SKIN*BG
                dw CH_UPPER+M_RED*FG+M_SHOE*BG, CH_UPPER+M_BLUE*FG, CH_UPPER+M_BLUE*FG, CH_UPPER+M_RED*FG+M_SHOE*BG

; small mario running
smallRun        dw SPRITE_COLS, SMALL_ROWS
                dw CH_LOWER+M_SHOE*FG, CH_UPPER+M_RED*FG+M_SKIN*BG, CH_UPPER+M_RED*FG+M_SKIN*BG, CH_UPPER+M_RED*FG+M_SKIN*BG
                dw CH_UPPER+M_RED*FG, CH_UPPER+M_BLUE*FG+M_SHOE*BG, CH_UPPER+M_BLUE*FG, CH_LOWER+M_SHOE*FG

; small mario jumping
smallJump       dw SPRITE_COLS, SMALL_ROWS
                dw CH_LOWER+M_SHOE*FG, CH_UPPER+M_RED*FG+M_SKIN*BG, CH_UPPER+M_RED*FG+M_SKIN*BG, CH_FULL+M_SKIN*FG
                dw CH_UPPER+M_RED*FG+M_SHOE*BG, CH_UPPER+M_BLUE*FG, CH_UPPER+M_BLUE*FG, CH_UPPER+M_RED*FG

; super mario standing (4 x 4)
superStand      dw SPRITE_COLS, BIG_ROWS
                dw NO_CELL, CH_FULL+M_RED*FG, CH_FULL+M_RED*FG, CH_LOWER+M_RED*FG
                dw CH_UPPER+M_SHOE*FG, CH_FULL+M_SKIN*FG, CH_FULL+M_SKIN*FG, CH_FULL+M_SKIN*FG
                dw CH_FULL+M_RED*FG, CH_FULL+M_BLUE*FG, CH_FULL+M_BLUE*FG, CH_FULL+M_RED*FG
                dw CH_LOWER+M_SHOE*FG, CH_UPPER+M_BLUE*FG, CH_UPPER+M_BLUE*FG, CH_LOWER+M_SHOE*FG

; super mario running
superRun        dw SPRITE_COLS, BIG_ROWS
                dw NO_CELL, CH_FULL+M_RED*FG, CH_FULL+M_RED*FG, CH_LOWER+M_RED*FG
                dw CH_UPPER+M_SHOE*FG, CH_FULL+M_SKIN*FG, CH_FULL+M_SKIN*FG, CH_FULL+M_SKIN*FG
                dw CH_FULL+M_RED*FG, CH_FULL+M_BLUE*FG, CH_FULL+M_BLUE*FG, CH_FULL+M_RED*FG
                dw NO_CELL, CH_UPPER+M_BLUE*FG+M_SHOE*BG, CH_UPPER+M_BLUE*FG, CH_LOWER+M_SHOE*FG

; super mario jumping
superJump       dw SPRITE_COLS, BIG_ROWS
                dw NO_CELL, CH_FULL+M_RED*FG, CH_FULL+M_RED*FG, CH_UPPER+M_SKIN*FG+M_RED*BG
                dw CH_UPPER+M_SHOE*FG, CH_FULL+M_SKIN*FG, CH_FULL+M_SKIN*FG, CH_FULL+M_SKIN*FG
                dw CH_FULL+M_RED*FG, CH_FULL+M_BLUE*FG, CH_FULL+M_BLUE*FG, CH_FULL+M_RED*FG
                dw CH_LOWER+M_SHOE*FG, CH_UPPER+M_BLUE*FG, CH_UPPER+M_BLUE*FG, NO_CELL

; goomba walking, step 1
goombaWalk1     dw SPRITE_COLS, SMALL_ROWS
                dw CH_LOWER+G_BODY*FG, CH_UPPER+G_BODY*FG+G_EYE*BG, CH_UPPER+G_BODY*FG+G_EYE*BG, CH_LOWER+G_BODY*FG
                dw CH_UPPER+G_BODY*FG+G_FOOT*BG, CH_UPPER+G_BODY*FG, CH_UPPER+G_BODY*FG, CH_UPPER+G_BODY*FG+G_FOOT*BG

; goomba walking, step 2
goombaWalk2     dw SPRITE_COLS, SMALL_ROWS
                dw CH_LOWER+G_BODY*FG, CH_UPPER+G_BODY*FG+G_EYE*BG, CH_UPPER+G_BODY*FG+G_EYE*BG, CH_LOWER+G_BODY*FG
                dw CH_UPPER+G_BODY*FG, CH_UPPER+G_BODY*FG+G_FOOT*BG, CH_UPPER+G_BODY*FG+G_FOOT*BG, CH_UPPER+G_BODY*FG

; goomba flat after a stomp
goombaFlat      dw SPRITE_COLS, SMALL_ROWS
                dw NO_CELL, NO_CELL, NO_CELL, NO_CELL
                dw CH_LOWER+G_FOOT*FG, CH_UPPER+G_BODY*FG+G_FOOT*BG, CH_UPPER+G_BODY*FG+G_FOOT*BG, CH_LOWER+G_FOOT*FG

; koopa walking (faces right)
koopaWalk       dw SPRITE_COLS, SMALL_ROWS
                dw NO_CELL, CH_LOWER+K_SHELL*FG, CH_LOWER+K_SHELL*FG, CH_FULL+K_SKIN*FG
                dw CH_UPPER+K_SHELL*FG+K_SKIN*BG, CH_UPPER+K_SHINE*FG, CH_UPPER+K_SHINE*FG+K_SKIN*BG, CH_UPPER+K_SHELL*FG

; koopa shell
koopaShell      dw SPRITE_COLS, SMALL_ROWS
                dw NO_CELL, CH_LOWER+K_SHELL*FG, CH_LOWER+K_SHELL*FG, NO_CELL
                dw CH_UPPER+K_SHELL*FG+K_BELLY*BG, CH_UPPER+K_SHINE*FG+K_BELLY*BG, CH_UPPER+K_SHINE*FG+K_BELLY*BG, CH_UPPER+K_SHELL*FG+K_BELLY*BG

; mushroom
mushroomArt     dw SPRITE_COLS, SMALL_ROWS
                dw CH_LOWER+R_CAP*FG, CH_UPPER+R_CAP*FG+R_SPOT*BG, CH_UPPER+R_CAP*FG+R_SPOT*BG, CH_LOWER+R_CAP*FG
                dw NO_CELL, CH_FULL+R_STEM*FG, CH_FULL+R_STEM*FG, NO_CELL

; coin that pops out of a "?" block
coinArt         dw SPRITE_COLS, SMALL_ROWS
                dw NO_CELL, CH_LOWER+C_GOLD*FG, CH_LOWER+C_GOLD*FG, NO_CELL
                dw NO_CELL, CH_UPPER+C_GOLD*FG, CH_UPPER+C_GOLD*FG, NO_CELL

; mario pictures: stand, run, jump (small, then super)
marioSprites    dw smallStand, smallRun, smallJump
                dw superStand, superRun, superJump

; --- frame buffer ---
; 80 x 25 cells, 2 bytes each = 4000 bytes
frameBuffer     times SCREEN_CELLS dw BLANK_CELL
