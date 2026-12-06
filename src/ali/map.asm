;level map and tile drawing

; draws one tile
; input: [bp+4] tile code, [bp+6] column, [bp+8] row
DrawTile:
                push bp
                mov  bp, sp
                push ax
                push cx
                push dx
                push si
                push di

                ; find the tile picture (code * 16 bytes)
                mov  si, [bp+4]
                mov  cl, TILE_ART_SHIFT
                shl  si, cl
                add  si, tileArt

                mov  dx, 0                  ; row in the tile
DrawTile_rowLoop:
                cmp  dx, TILE_ROWS_CELLS
                jge  DrawTile_done

                ; find the first cell of this row
                mov  ax, [bp+8]
                add  ax, dx
                push ax
                push word [bp+6]
                call CellOffset
                mov  di, ax

                mov  cx, 0                  ; column in the tile
DrawTile_colLoop:
                cmp  cx, TILE_COLS_CELLS
                jge  DrawTile_nextRow

                ; skip cells outside the screen
                mov  ax, [bp+6]
                add  ax, cx
                cmp  ax, 0
                jl   DrawTile_skip
                cmp  ax, SCREEN_COLS
                jge  DrawTile_skip

                ; copy the cell
                mov  ax, [si]
                mov  [frameBuffer+di], ax

DrawTile_skip:
                add  si, 2
                add  di, 2
                inc  cx
                jmp  DrawTile_colLoop

DrawTile_nextRow:
                inc  dx
                jmp  DrawTile_rowLoop

DrawTile_done:
                pop  di
                pop  si
                pop  dx
                pop  cx
                pop  ax
                pop  bp
                ret  6

; DrawMap - draws the part of the level the camera sees
; input: none
DrawMap:
                push bp
                mov  bp, sp
                sub  sp, 4                  ; [bp-2] first tile, [bp-4] cell shift
                push ax
                push cx
                push dx

                ; first tile column = cameraX / 16
                mov  ax, [cameraX]
                mov  cl, TILE_SHIFT
                shr  ax, cl
                mov  [bp-2], ax

                ; cell shift = (cameraX mod 16) / 4
                mov  ax, [cameraX]
                and  ax, TILE_MASK
                mov  cl, PX_TO_COL_SHIFT
                shr  ax, cl
                mov  [bp-4], ax

                ; draw every map row under the HUD
                mov  dx, MAP_FIRST_ROW
DrawMap_loop:
                cmp  dx, MAP_H
                jge  DrawMap_done
                push word [bp-4]
                push word [bp-2]
                push dx
                call DrawMapRow
                inc  dx
                jmp  DrawMap_loop

DrawMap_done:
                pop  dx
                pop  cx
                pop  ax
                mov  sp, bp
                pop  bp
                ret

; DrawMapRow - draws one row of tiles
; input: [bp+4] map row, [bp+6] first tile column, [bp+8] cell shift
DrawMapRow:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx
                push dx

                mov  bx, 0                  ; tile number on screen
DrawMapRow_loop:
                cmp  bx, DRAW_TILES
                jge  DrawMapRow_done

                ; stop at the end of the level
                mov  dx, [bp+6]
                add  dx, bx
                cmp  dx, MAP_W
                jge  DrawMapRow_done

                ; text row = map row * 2
                mov  ax, [bp+4]
                mov  cl, TILE_ROW_SHIFT
                shl  ax, cl
                push ax

                ; text column = tile number * 4 - cell shift
                mov  ax, bx
                mov  cl, TILE_COL_SHIFT
                shl  ax, cl
                sub  ax, [bp+8]
                push ax

                ; get the tile code and draw it
                push word [bp+4]
                push dx
                call GetMapTile
                push ax
                call DrawTile

                inc  bx
                jmp  DrawMapRow_loop

DrawMapRow_done:
                pop  dx
                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret  6

; GetMapTile - reads a tile from the working map
; input: [bp+4] tile column, [bp+6] tile row
; output: AX = tile code
GetMapTile:
                push bp
                mov  bp, sp
                push bx
                push dx

                ; left or right of the level = wall
                mov  ax, T_GROUND
                cmp  word [bp+4], 0
                jl   GetMapTile_done
                cmp  word [bp+4], MAP_W
                jge  GetMapTile_done

                ; above or below the level = sky
                mov  ax, T_SKY
                cmp  word [bp+6], 0
                jl   GetMapTile_done
                cmp  word [bp+6], MAP_H
                jge  GetMapTile_done

                ; place = row * 60 + column
                mov  ax, [bp+6]
                mov  bx, MAP_W
                mul  bx
                add  ax, [bp+4]
                mov  bx, ax

                ; read the tile
                mov  al, [workMap+bx]
                mov  ah, 0

GetMapTile_done:
                pop  dx
                pop  bx
                pop  bp
                ret  4

; GetTile - reads the tile at a pixel position
; input: [bp+4] x in pixels, [bp+6] y in pixels
; output: AX = tile code
GetTile:
                push bp
                mov  bp, sp
                push bx
                push cx

                ; tile row = y / 16
                mov  ax, [bp+6]
                mov  cl, TILE_SHIFT
                sar  ax, cl
                push ax

                ; tile column = x / 16
                mov  bx, [bp+4]
                sar  bx, cl
                push bx
                call GetMapTile

                pop  cx
                pop  bx
                pop  bp
                ret  4

; ResetMap - copies the original level into the working map
; input: none
ResetMap:
                push bp
                mov  bp, sp
                push cx
                push si
                push di
                push es

                ; copy levelMap to workMap
                push ds
                pop  es
                mov  si, levelMap
                mov  di, workMap
                mov  cx, MAP_SIZE
                cld
                rep  movsb

                pop  es
                pop  di
                pop  si
                pop  cx
                pop  bp
                ret
