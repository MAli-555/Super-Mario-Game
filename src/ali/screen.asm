; screen.asm: text screen cells and boxes of colour


; CellOffset - finds a cell in the frame buffer
; input: [bp+4] column, [bp+6] row
; output: AX = offset in bytes
CellOffset:
                push bp
                mov  bp, sp
                push bx
                push cx

                ; row * 160 = row * 128 + row * 32
                mov  ax, [bp+6]
                mov  cl, ROW_SHIFT_128
                shl  ax, cl
                mov  bx, [bp+6]
                mov  cl, ROW_SHIFT_32
                shl  bx, cl
                add  ax, bx

                ; add column * 2
                mov  bx, [bp+4]
                shl  bx, 1
                add  ax, bx

                pop  cx
                pop  bx
                pop  bp
                ret  4

; IsCellOnScreen - checks if a cell is inside the screen
; input: [bp+4] column, [bp+6] row
; output: AX = TRUE or FALSE
IsCellOnScreen:
                push bp
                mov  bp, sp

                mov  ax, FALSE

                ; check column
                cmp  word [bp+4], 0
                jl   IsCellOnScreen_done
                cmp  word [bp+4], SCREEN_COLS
                jge  IsCellOnScreen_done

                ; check row
                cmp  word [bp+6], 0
                jl   IsCellOnScreen_done
                cmp  word [bp+6], SCREEN_ROWS
                jge  IsCellOnScreen_done

                mov  ax, TRUE

IsCellOnScreen_done:
                pop  bp
                ret  4

; PutCell - puts one cell in the frame buffer
; input: [bp+4] column, [bp+6] row, [bp+8] cell (char + colour)
PutCell:
                push bp
                mov  bp, sp
                push ax
                push bx

                ; skip if outside the screen
                push word [bp+6]
                push word [bp+4]
                call IsCellOnScreen
                cmp  ax, TRUE
                jne  PutCell_done

                ; write the cell
                push word [bp+6]
                push word [bp+4]
                call CellOffset
                mov  bx, ax
                mov  ax, [bp+8]
                mov  [frameBuffer+bx], ax

PutCell_done:
                pop  bx
                pop  ax
                pop  bp
                ret  6

; FillRect - fills a box with one cell
; input: [bp+4] column, [bp+6] row, [bp+8] width,
;        [bp+10] height, [bp+12] cell
FillRect:
                push bp
                mov  bp, sp
                push ax
                push cx
                push dx

                mov  dx, 0                  ; row counter
FillRect_rowLoop:
                cmp  dx, [bp+10]
                jge  FillRect_done
                mov  cx, 0                  ; column counter

FillRect_colLoop:
                cmp  cx, [bp+8]
                jge  FillRect_nextRow

                ; put one cell
                push word [bp+12]
                mov  ax, [bp+6]
                add  ax, dx
                push ax
                mov  ax, [bp+4]
                add  ax, cx
                push ax
                call PutCell

                inc  cx
                jmp  FillRect_colLoop

FillRect_nextRow:
                inc  dx
                jmp  FillRect_rowLoop

FillRect_done:
                pop  dx
                pop  cx
                pop  ax
                pop  bp
                ret  10
