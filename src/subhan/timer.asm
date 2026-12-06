; =====================================================================
; timer.asm - Module 8 - timer interrupt and game clock
; written by: Subhan
; =====================================================================

; InstallTimer - saves the old INT 1Ch and puts ours in
; input: none
InstallTimer:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx
                push es

                ; save the old handler (ES:BX)
                mov  ah, DOS_GET_VECTOR
                mov  al, TIMER_INT
                int  DOS_INT
                mov  [oldTimerISR], bx
                mov  [oldTimerISR+2], es

                ; put our handler (DS:DX)
                mov  ah, DOS_SET_VECTOR
                mov  al, TIMER_INT
                mov  dx, TimerISR
                int  DOS_INT

                pop  es
                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret

; RestoreTimer - puts the old INT 1Ch back
; input: none
RestoreTimer:
                push bp
                mov  bp, sp
                push ax
                push dx
                push ds

                ; DS:DX = old handler
                mov  ah, DOS_SET_VECTOR
                mov  al, TIMER_INT
                lds  dx, [oldTimerISR]
                int  DOS_INT

                pop  ds
                pop  dx
                pop  ax
                pop  bp
                ret

; TimerISR - our INT 1Ch: runs 18.2 times a second
; (interrupt handler: the BIOS INT 8 already sends the EOI)
TimerISR:
                ; count one tick
                inc  word [cs:tickCount]
                iret

; WaitForTick - waits for the next timer tick
; input: none
WaitForTick:
                push bp
                mov  bp, sp
                push ax

WaitForTick_loop:
                ; wait until the tick count changes
                mov  ax, [tickCount]
                cmp  ax, [lastTick]
                je   WaitForTick_loop

                ; remember this tick
                mov  [lastTick], ax

                pop  ax
                pop  bp
                ret

; UpdateTimer - blink timer and the level clock
; input: none
UpdateTimer:
                push bp
                mov  bp, sp
                push ax

                ; blink timer goes down every frame
                cmp  word [invulnTimer], 0
                je   UpdateTimer_clock
                dec  word [invulnTimer]

UpdateTimer_clock:
                ; one more tick in this second
                inc  byte [ticksThisSecond]

                ; ticks needed: 18, or 19 for every 5th second
                mov  al, TICKS_PER_SEC
                cmp  byte [secondPattern], LONG_SECOND
                jne  UpdateTimer_check
                mov  al, TICKS_LONG_SEC

UpdateTimer_check:
                cmp  [ticksThisSecond], al
                jb   UpdateTimer_done
                mov  byte [ticksThisSecond], 0

                ; next place in the 5 second pattern
                inc  byte [secondPattern]
                cmp  byte [secondPattern], SECONDS_IN_PATTERN
                jb   UpdateTimer_second
                mov  byte [secondPattern], 0

UpdateTimer_second:
                ; one second less on the clock
                cmp  word [timeLeft], 0
                je   UpdateTimer_done
                dec  word [timeLeft]

UpdateTimer_done:
                pop  ax
                pop  bp
                ret
