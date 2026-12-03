
InstallKeyboard:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx
                push es

                ; save the old handler 
                mov  ah, DOS_GET_VECTOR
                mov  al, KEYBOARD_INT
                int  DOS_INT
                mov  [oldKeyboardISR], bx
                mov  [oldKeyboardISR+2], es

                ; put our handler 
                mov  ah, DOS_SET_VECTOR
                mov  al, KEYBOARD_INT
                mov  dx, KeyboardISR
                int  DOS_INT

                pop  es
                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret


RestoreKeyboard:
                push bp
                mov  bp, sp
                push ax
                push dx
                push ds

                ; DS:DX = old handler
                mov  ah, DOS_SET_VECTOR

                mov  al, KEYBOARD_INT
                lds  dx, [oldKeyboardISR]
                int  DOS_INT

                pop  ds
                pop  dx
                pop  ax
                pop  bp
                ret


KeyboardISR:
                push ax
                push bx
                push ds

                push cs
                pop  ds

                in   al, KEYBOARD_PORT

                cmp  al, KEY_EXTENDED
                jne  KeyboardISR_code
                mov  byte [extendedKey], TRUE
                jmp  KeyboardISR_eoi

KeyboardISR_code:
                mov  bl, al
                and  bl, KEY_CODE_MASK
                mov  bh, 0

                mov  ah, [extendedKey]
                mov  byte [extendedKey], FALSE
                cmp  ah, TRUE
                jne  KeyboardISR_state
                cmp  bl, KEY_LSHIFT
                je   KeyboardISR_eoi

KeyboardISR_state:
                ; release bit set = key let go
                test al, KEY_RELEASE_BIT
                jnz  KeyboardISR_release

                ; new press (not a repeat): mark held and hit
                cmp  byte [keyTable+bx], TRUE
                je   KeyboardISR_eoi
                mov  byte [keyTable+bx], TRUE
                mov  byte [keyHitTable+bx], TRUE
                jmp  KeyboardISR_eoi

KeyboardISR_release:
                mov  byte [keyTable+bx], FALSE

KeyboardISR_eoi:
                ; tell the PIC we are done
                mov  al, PIC_EOI
                out  PIC_COMMAND, al

                pop  ds
                pop  bx
                pop  ax
                iret

Input:
                push bp
                mov  bp, sp

                ; keys that are held down
                call ReadHeldKeys

                ; keys that were just pressed
                call ReadKeyHits

                pop  bp
                ret

; ReadHeldKeys - sets flags for keys held down
; input: none
ReadHeldKeys:
                push bp
                mov  bp, sp
                push ax

                ; left arrow
                mov  ax, KEY_LEFT
                push ax
                call IsKeyHeld
                mov  [leftPressed], al

                ; right arrow
                mov  ax, KEY_RIGHT
                push ax
                call IsKeyHeld
                mov  [rightPressed], al

                ; space (jump)
                mov  ax, KEY_SPACE
                push ax
                call IsKeyHeld
                mov  [jumpPressed], al

                ; left shift (run)
                mov  ax, KEY_LSHIFT
                push ax
                call IsKeyHeld
                mov  [runPressed], al

                pop  ax
                pop  bp
                ret

; ReadKeyHits - sets flags for keys pressed this frame
; input: none
ReadKeyHits:
                push bp
                mov  bp, sp
                push ax

                mov  ax, KEY_SPACE          ; start a jump
                push ax
                call TakeKeyHit
                mov  [jumpStartPressed], al

                mov  ax, KEY_P              ; pause
                push ax
                call TakeKeyHit
                mov  [pausePressed], al

                mov  ax, KEY_ENTER          ; enter
                push ax
                call TakeKeyHit
                mov  [enterPressed], al

                mov  ax, KEY_ESC            ; esc
                push ax
                call TakeKeyHit
                mov  [escPressed], al

                mov  ax, KEY_UP             ; menu up
                push ax
                call TakeKeyHit
                mov  [upPressed], al

                mov  ax, KEY_DOWN           ; menu down
                push ax
                call TakeKeyHit
                mov  [downPressed], al

                mov  ax, KEY_T              ; debug: time = 5
                push ax
                call TakeKeyHit
                mov  [debugTimePressed], al

                mov  ax, KEY_C              ; debug: + 99 coins
                push ax
                call TakeKeyHit
                mov  [debugCoinsPressed], al

                pop  ax
                pop  bp
                ret

; IsKeyHeld - is a key held down?
; input: [bp+4] scan code
; output: AX = TRUE or FALSE
IsKeyHeld:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]
                mov  al, [keyTable+bx]
                mov  ah, 0

                pop  bx
                pop  bp
                ret  2

; TakeKeyHit - was a key just pressed? (clears it)
; input: [bp+4] scan code
; output: AX = TRUE or FALSE
TakeKeyHit:
                push bp
                mov  bp, sp
                push bx

                ; read and clear with interrupts off
                mov  bx, [bp+4]
                cli
                mov  al, [keyHitTable+bx]
                mov  byte [keyHitTable+bx], FALSE
                sti
                mov  ah, 0

                pop  bx
                pop  bp
                ret  2
