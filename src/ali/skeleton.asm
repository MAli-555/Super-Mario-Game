; skeleton.asm it is the skeletn that opens and closes the game smoothly mainly, bios and dos commands are used here.

; SetupGame - sets text mode, colours and hides the cursor
; input: none
SetupGame:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx

                ; 80 x 25 colour text mode
                mov  ah, VIDEO_SET_MODE
                mov  al, MODE_TEXT
                int  VIDEO_INT

                ; turn off blink so we get 16 back colours
                mov  ax, VIDEO_BLINK
                mov  bl, BLINK_OFF
                int  VIDEO_INT

                ; hide the cursor
                mov  ah, VIDEO_CURSOR
                mov  cx, CURSOR_HIDE
                int  VIDEO_INT

                ; use our own keyboard and timer handlers
                call InstallKeyboard
                call InstallTimer

                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret

; ShutdownGame: gives back the handlers, text mode, exit to DOS
; input: none
ShutdownGame:
                push bp
                mov  bp, sp

                ; old keyboard and timer handlers back
                call RestoreKeyboard
                call RestoreTimer

                ; normal text mode again
                mov  ah, VIDEO_SET_MODE
                mov  al, MODE_TEXT
                int  VIDEO_INT

                ; exit to DOS
                mov  ah, DOS_EXIT
                mov  al, EXIT_CODE_OK
                int  DOS_INT
