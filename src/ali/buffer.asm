; 
; buffer.asm: frame buffer (for no flicker)


; ClearBuffer: fills the frame buffer with blank cells
; input: none
ClearBuffer:
                push bp
                mov  bp, sp
                push ax
                push cx
                push di
                push es

                ; es:di = frame buffer
                push ds
                pop  es
                mov  di, frameBuffer

                ; fill 2000 cells
                mov  ax, BLANK_CELL
                mov  cx, SCREEN_CELLS
                cld
                rep  stosw

                pop  es
                pop  di
                pop  cx
                pop  ax
                pop  bp
                ret

; CopyBufferToScreen: copies the frame buffer to video memory
; input: none
CopyBufferToScreen:
                push bp
                mov  bp, sp
                push ax
                push cx
                push si
                push di
                push es

                ; es:di = video memory, ds:si = frame buffer
                mov  ax, VIDEO_SEG
                mov  es, ax
                mov  di, 0
                mov  si, frameBuffer

                ; copy 2000 cells
                mov  cx, SCREEN_CELLS
                cld
                rep  movsw

                pop  es
                pop  di
                pop  si
                pop  cx
                pop  ax
                pop  bp
                ret

; DrawPlaying: draws the game picture layer by layer 
; input: none
DrawPlaying:
                push bp
                mov  bp, sp

                call ClearBuffer
                call DrawMap
                call DrawItems
                call DrawEnemies
                call DrawMario
                call DrawHUD

                pop  bp
                ret
