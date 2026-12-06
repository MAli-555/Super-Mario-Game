; =====================================================================
; items.asm - Module 12 - blocks, coins and mushroom
; written by: Tufail
; =====================================================================

; HitBlock - mario's head hits a tile from below
; input: [bp+4] tile column, [bp+6] tile row
HitBlock:
                push bp
                mov  bp, sp
                push ax

                ; which tile was hit?
                push word [bp+6]
                push word [bp+4]
                call GetMapTile
                cmp  ax, T_BRICK
                je   HitBlock_brick
                cmp  ax, T_QCOIN
                je   HitBlock_coin
                cmp  ax, T_QMUSH
                je   HitBlock_mushroom
                jmp  HitBlock_done

HitBlock_brick:
                ; only super mario breaks bricks
                cmp  byte [marioForm], FORM_SUPER
                jne  HitBlock_done
                mov  ax, T_SKY
                push ax
                push word [bp+6]
                push word [bp+4]
                call SetMapTile

                ; add 50 to score
                mov  ax, POINTS_BRICK
                push ax
                call AddScore
                jmp  HitBlock_done

HitBlock_coin:
                ; block gives its coin
                push word [bp+6]
                push word [bp+4]
                call EmptyBlock
                call CollectCoin

                ; show the coin popping out
                mov  ax, TYPE_COINPOP
                push ax
                push word [bp+6]
                push word [bp+4]
                call SpawnOnBlock
                jmp  HitBlock_done

HitBlock_mushroom:
                ; block gives a mushroom
                push word [bp+6]
                push word [bp+4]
                call EmptyBlock
                mov  ax, TYPE_MUSHROOM
                push ax
                push word [bp+6]
                push word [bp+4]
                call SpawnOnBlock

HitBlock_done:
                pop  ax
                pop  bp
                ret  4

; EmptyBlock - turns a "?" block into a used block
; input: [bp+4] tile column, [bp+6] tile row
EmptyBlock:
                push bp
                mov  bp, sp
                push ax

                mov  ax, T_EMPTY
                push ax
                push word [bp+6]
                push word [bp+4]
                call SetMapTile

                pop  ax
                pop  bp
                ret  4

; SetMapTile - changes a tile in the working map
; input: [bp+4] tile column, [bp+6] tile row, [bp+8] new tile code
SetMapTile:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                ; place = row * 60 + column
                mov  ax, [bp+6]
                mov  bx, MAP_W
                mul  bx
                add  ax, [bp+4]
                mov  bx, ax

                ; write the tile
                mov  al, [bp+8]
                mov  [workMap+bx], al

                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  6

; SpawnOnBlock - puts an item on top of a block
; input: [bp+4] tile column, [bp+6] tile row, [bp+8] item type
SpawnOnBlock:
                push bp
                mov  bp, sp
                push ax
                push cx

                mov  cl, TILE_SHIFT

                ; y = row * 16 - 16 (on top of the block)
                mov  ax, [bp+6]
                shl  ax, cl
                sub  ax, TILE_SIZE
                push ax

                ; x = column * 16
                mov  ax, [bp+4]
                shl  ax, cl
                push ax

                push word [bp+8]
                call SpawnItem

                pop  cx
                pop  ax
                pop  bp
                ret  6

; SpawnItem - puts a new item in a free record
; input: [bp+4] type, [bp+6] x, [bp+8] y
SpawnItem:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx

                ; find an empty record
                mov  bx, itemTable
                mov  cx, MAX_ITEMS
SpawnItem_find:
                cmp  byte [bx+E_TYPE], TYPE_NONE
                je   SpawnItem_fill
                add  bx, ENTITY_SIZE
                loop SpawnItem_find
                jmp  SpawnItem_done         ; table full

SpawnItem_fill:
                ; fill the record
                mov  al, [bp+4]
                mov  [bx+E_TYPE], al
                mov  byte [bx+E_STATE], ES_WALKING
                mov  ax, [bp+6]
                mov  [bx+E_X], ax
                mov  byte [bx+E_XFRAC], 0
                mov  byte [bx+E_DIR], DIR_RIGHT
                mov  ax, [bp+8]
                mov  [bx+E_Y], ax
                mov  byte [bx+E_YFRAC], 0
                mov  word [bx+E_SPEEDY], 0
                mov  word [bx+E_TIMER], COINPOP_TICKS

SpawnItem_done:
                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret  6

; ClearItems - removes all items
; input: none
ClearItems:
                push bp
                mov  bp, sp
                push ax
                push cx
                push di
                push es

                ; fill the item table with 0
                push ds
                pop  es
                mov  di, itemTable
                mov  cx, ITEM_TABLE_BYTES
                mov  al, TYPE_NONE
                cld
                rep  stosb

                pop  es
                pop  di
                pop  cx
                pop  ax
                pop  bp
                ret

; UpdateItems - moves all items
; input: none
UpdateItems:
                push bp
                mov  bp, sp
                push bx
                push cx

                mov  bx, itemTable
                mov  cx, MAX_ITEMS
UpdateItems_loop:
                push bx
                call UpdateItem
                add  bx, ENTITY_SIZE
                loop UpdateItems_loop

                pop  cx
                pop  bx
                pop  bp
                ret

; UpdateItem - moves one mushroom or popped coin
; input: [bp+4] address of the item
UpdateItem:
                push bp
                mov  bp, sp
                push ax
                push bx

                mov  bx, [bp+4]

                ; popped coin: rise, then go away
                cmp  byte [bx+E_TYPE], TYPE_COINPOP
                jne  UpdateItem_mushroom
                sub  word [bx+E_Y], COINPOP_STEP
                dec  word [bx+E_TIMER]
                jnz  UpdateItem_done
                jmp  UpdateItem_remove

UpdateItem_mushroom:
                cmp  byte [bx+E_TYPE], TYPE_MUSHROOM
                jne  UpdateItem_done

                ; move mushroom right, turn at walls, fall
                push bx
                call MoveEntityX
                push bx
                call FallEntity

                ; fell in a pit
                cmp  word [bx+E_Y], PIT_Y
                jge  UpdateItem_remove

                ; left the screen on the left
                mov  ax, [bx+E_X]
                add  ax, ENTITY_W
                cmp  ax, [cameraX]
                jge  UpdateItem_done

UpdateItem_remove:
                mov  byte [bx+E_TYPE], TYPE_NONE

UpdateItem_done:
                pop  bx
                pop  ax
                pop  bp
                ret  2

; CheckMarioItems - mario takes mushrooms
; input: none
CheckMarioItems:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx

                mov  bx, itemTable
                mov  cx, MAX_ITEMS
CheckMarioItems_loop:
                ; only mushrooms
                cmp  byte [bx+E_TYPE], TYPE_MUSHROOM
                jne  CheckMarioItems_next

                ; check if mushroom is touched
                push bx
                call MarioTouches
                cmp  ax, TRUE
                jne  CheckMarioItems_next
                mov  byte [bx+E_TYPE], TYPE_NONE
                call EatMushroom

CheckMarioItems_next:
                add  bx, ENTITY_SIZE
                loop CheckMarioItems_loop

                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret

; EatMushroom - +1000, small mario becomes super
; input: none
EatMushroom:
                push bp
                mov  bp, sp
                push ax

                ; add 1000 to score
                mov  ax, POINTS_MUSHROOM
                push ax
                call AddScore

                ; already super: only points
                cmp  byte [marioForm], FORM_SUPER
                je   EatMushroom_done
                mov  byte [marioHealth], MAX_HP
                mov  ax, FORM_SUPER
                push ax
                call SetMarioForm

EatMushroom_done:
                pop  ax
                pop  bp
                ret

; CollectCoin - +200 and one more coin
; input: none
CollectCoin:
                push bp
                mov  bp, sp
                push ax

                ; add 200 to score
                mov  ax, POINTS_COIN
                push ax
                call AddScore
                call AddCoin

                pop  ax
                pop  bp
                ret

; CheckMapCoins - mario takes coins lying on the map
; input: none
CheckMapCoins:
                push bp
                mov  bp, sp
                push ax

                ; left side of mario
                mov  ax, [marioX]
                add  ax, HIT_LEFT
                push ax
                call CheckCoinsAtSide

                ; right side of mario
                mov  ax, [marioX]
                add  ax, HIT_RIGHT
                push ax
                call CheckCoinsAtSide

                pop  ax
                pop  bp
                ret

; CheckCoinsAtSide - checks top, middle and bottom of one side
; input: [bp+4] x of the side
CheckCoinsAtSide:
                push bp
                mov  bp, sp
                push ax
                push dx

                ; top
                push word [marioY]
                push word [bp+4]
                call CollectCoinAt

                ; middle
                call GetMarioHeight
                mov  dx, ax
                shr  ax, 1
                add  ax, [marioY]
                push ax
                push word [bp+4]
                call CollectCoinAt

                ; bottom
                add  dx, [marioY]
                dec  dx
                push dx
                push word [bp+4]
                call CollectCoinAt

                pop  dx
                pop  ax
                pop  bp
                ret  2

; CollectCoinAt - takes the coin at a pixel if there is one
; input: [bp+4] x, [bp+6] y
CollectCoinAt:
                push bp
                mov  bp, sp
                push ax
                push cx

                ; check if coin is touched
                push word [bp+6]
                push word [bp+4]
                call GetTile
                cmp  ax, T_COIN
                jne  CollectCoinAt_done

                ; coin tile becomes sky
                mov  ax, T_SKY
                push ax
                mov  cl, TILE_SHIFT
                mov  ax, [bp+6]
                sar  ax, cl
                push ax                     ; tile row
                mov  ax, [bp+4]
                sar  ax, cl
                push ax                     ; tile column
                call SetMapTile

                call CollectCoin

CollectCoinAt_done:
                pop  cx
                pop  ax
                pop  bp
                ret  4

; DrawItems - draws mushrooms and popped coins
; input: none
DrawItems:
                push bp
                mov  bp, sp
                push ax

                mov  ax, MAX_ITEMS
                push ax
                mov  ax, itemTable
                push ax
                call DrawEntityTable

                pop  ax
                pop  bp
                ret
