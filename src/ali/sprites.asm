
; GetSpriteCell - reads one cell of a sprite
; input: [bp+4] sprite address, [bp+6] row, [bp+8] column, [bp+10] flags
; output: AX = cell
GetSpriteCell:
                push bp
                mov  bp, sp
                push bx
                push dx
                push si

                mov  si, [bp+4]
                mov  bx, [bp+8]             ; column

                ; facing left: column = width - 1 - column
                test word [bp+10], SPRITE_MIRROR
                jz   GetSpriteCell_find
                mov  bx, [si+SPRITE_W]
                sub  bx, [bp+8]
                dec  bx

GetSpriteCell_find:
                ; cell number = row * width + column
                mov  ax, [bp+6]
                mul  word [si+SPRITE_W]
                add  ax, bx
                shl  ax, 1
                add  si, ax

                ; read the cell
                mov  ax, [si+SPRITE_HEADER]

                pop  si
                pop  dx
                pop  bx
                pop  bp
                ret  8

; DrawSpriteCell - draws one sprite cell, skips see-through parts
; input: [bp+4] column, [bp+6] row, [bp+8] cell
DrawSpriteCell:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                ; empty cell = nothing to draw
                cmp  word [bp+8], NO_CELL
                je   DrawSpriteCell_done

                ; skip if outside the screen
                push word [bp+6]
                push word [bp+4]
                call IsCellOnScreen
                cmp  ax, TRUE
                jne  DrawSpriteCell_done

                ; find the cell in the buffer
                push word [bp+6]
                push word [bp+4]
                call CellOffset
                mov  bx, ax
                mov  ax, [bp+8]

                ; back colour 0 = keep the back colour already there
                test ah, BG_MASK
                jnz  DrawSpriteCell_write
                mov  dl, [frameBuffer+bx+1]
                and  dl, BG_MASK
                or   ah, dl

DrawSpriteCell_write:
                mov  [frameBuffer+bx], ax

DrawSpriteCell_done:
                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  6

; DrawSprite - draws a sprite at a screen position
; input: [bp+4] x, [bp+6] y (pixels), [bp+8] sprite address, [bp+10] flags
DrawSprite:
                push bp
                mov  bp, sp
                sub  sp, 4                  ; [bp-2] column, [bp-4] row
                push ax
                push cx
                push dx
                push si

                ; blinking: skip odd frames
                test word [bp+10], SPRITE_BLINK
                jz   DrawSprite_start
                test word [frameCount], BLINK_FRAME_BIT
                jnz  DrawSprite_done

DrawSprite_start:
                ; pixels to cells
                mov  ax, [bp+4]
                mov  cl, PX_TO_COL_SHIFT
                sar  ax, cl
                mov  [bp-2], ax
                mov  ax, [bp+6]
                mov  cl, PX_TO_ROW_SHIFT
                sar  ax, cl
                mov  [bp-4], ax

                mov  si, [bp+8]
                mov  dx, 0                  ; row counter
DrawSprite_rowLoop:
                cmp  dx, [si+SPRITE_H]
                jge  DrawSprite_done
                mov  cx, 0                  ; column counter

DrawSprite_colLoop:
                cmp  cx, [si+SPRITE_W]
                jge  DrawSprite_nextRow

                ; get the cell
                push word [bp+10]
                push cx
                push dx
                push si
                call GetSpriteCell

                ; draw it at (column + cx, row + dx)
                push ax
                mov  ax, [bp-4]
                add  ax, dx
                push ax
                mov  ax, [bp-2]
                add  ax, cx
                push ax
                call DrawSpriteCell

                inc  cx
                jmp  DrawSprite_colLoop

DrawSprite_nextRow:
                inc  dx
                jmp  DrawSprite_rowLoop

DrawSprite_done:
                pop  si
                pop  dx
                pop  cx
                pop  ax
                mov  sp, bp
                pop  bp
                ret  8

; GetMarioSprite, picks the mario picture
; input: none
; output: AX = sprite address
GetMarioSprite:
                push bp
                mov  bp, sp
                push bx

                ; in the air (or dying) = jump pose
                mov  bx, POSE_JUMP
                cmp  word [gameState], ST_DYING
                je   GetMarioSprite_form
                cmp  byte [isOnGround], TRUE
                jne  GetMarioSprite_form

                ; standing still = stand pose
                mov  bx, POSE_STAND
                cmp  word [marioSpeedX], 0
                je   GetMarioSprite_form

                ; walking: swap run and stand pictures
                test word [frameCount], RUN_FRAME_BIT
                jz   GetMarioSprite_form
                mov  bx, POSE_RUN

GetMarioSprite_form:
                ; super mario pictures come after the small ones
                cmp  byte [marioForm], FORM_SUPER
                jne  GetMarioSprite_pick
                add  bx, POSE_COUNT

GetMarioSprite_pick:
                ; read the address from the table
                shl  bx, 1
                mov  ax, [marioSprites+bx]

                pop  bx
                pop  bp
                ret

; GetMarioFlags - picks mirror and blink flags for mario
; input: none
; output: AX = flags
GetMarioFlags:
                push bp
                mov  bp, sp

                mov  ax, SPRITE_NONE

                ; looking left = mirror
                cmp  byte [marioFacing], FACE_LEFT
                jne  GetMarioFlags_blink
                or   ax, SPRITE_MIRROR

GetMarioFlags_blink:
                ; hurt = blink
                cmp  word [invulnTimer], 0
                je   GetMarioFlags_done
                or   ax, SPRITE_BLINK

GetMarioFlags_done:
                pop  bp
                ret

; DrawMario - draws mario
; input: none
DrawMario:
                push bp
                mov  bp, sp
                push ax

                ; flags and picture
                call GetMarioFlags
                push ax
                call GetMarioSprite
                push ax

                ; y and screen x
                push word [marioY]
                mov  ax, [marioX]
                sub  ax, [cameraX]
                push ax
                call DrawSprite

                pop  ax
                pop  bp
                ret
