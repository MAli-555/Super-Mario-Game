; =====================================================================
; hud.asm - Module 13 - score, lives, health and HUD
; written by: Tufail
; =====================================================================

; AddScore - adds points to the 32-bit score
; input: [bp+4] points
AddScore:
                push bp
                mov  bp, sp
                push ax

                ; add low word, then carry to high word
                mov  ax, [bp+4]
                add  [scoreLow], ax
                adc  word [scoreHigh], 0

                ; not more than 999999
                cmp  word [scoreHigh], SCORE_MAX_HIGH
                jb   AddScore_done
                ja   AddScore_clamp
                cmp  word [scoreLow], SCORE_MAX_LOW
                jbe  AddScore_done

AddScore_clamp:
                mov  word [scoreHigh], SCORE_MAX_HIGH
                mov  word [scoreLow], SCORE_MAX_LOW

AddScore_done:
                pop  ax
                pop  bp
                ret  2

; AddCoin - one more coin, 100 coins = one life
; input: none
AddCoin:
                push bp
                mov  bp, sp

                inc  byte [coinCount]
                cmp  byte [coinCount], COINS_FOR_LIFE
                jb   AddCoin_done
                mov  byte [coinCount], 0
                call AddLife

AddCoin_done:
                pop  bp
                ret

; AddLife - one more life, not more than 99
; input: none
AddLife:
                push bp
                mov  bp, sp

                cmp  byte [livesLeft], MAX_LIVES
                jae  AddLife_done
                inc  byte [livesLeft]

AddLife_done:
                pop  bp
                ret

; PrintText - writes a text into the frame buffer
; input: [bp+4] column, [bp+6] row, [bp+8] text address, [bp+10] colour
PrintText:
                push bp
                mov  bp, sp
                push ax
                push bx
                push si

                mov  si, [bp+8]
                mov  bx, [bp+4]
PrintText_loop:
                ; stop at the end mark
                mov  al, [si]
                cmp  al, TEXT_END
                je   PrintText_done

                ; put one letter
                mov  ah, [bp+10]
                push ax
                push word [bp+6]
                push bx
                call PutCell

                inc  si
                inc  bx
                jmp  PrintText_loop

PrintText_done:
                pop  si
                pop  bx
                pop  ax
                pop  bp
                ret  8

; DrawNumber - writes a 32-bit number with leading zeros
; input: [bp+4] column, [bp+6] row, [bp+8] low word,
;        [bp+10] high word, [bp+12] digits, [bp+14] colour
DrawNumber:
                push bp
                mov  bp, sp
                sub  sp, 4                  ; [bp-2] high, [bp-4] low
                push ax
                push bx
                push cx
                push dx

                mov  ax, [bp+10]
                mov  [bp-2], ax
                mov  ax, [bp+8]
                mov  [bp-4], ax

                ; get digits by dividing by 10, keep them on the stack
                mov  cx, [bp+12]
                mov  bx, DECIMAL_BASE
DrawNumber_divide:
                ; divide the high word first
                mov  dx, 0
                mov  ax, [bp-2]
                div  bx
                mov  [bp-2], ax

                ; then remainder:low word
                mov  ax, [bp-4]
                div  bx
                mov  [bp-4], ax

                ; dx = next digit (from the right)
                push dx
                loop DrawNumber_divide

                ; take digits back in the right order and print
                mov  cx, [bp+12]
                mov  bx, [bp+4]
DrawNumber_print:
                pop  dx
                add  dl, CH_ZERO
                mov  dh, [bp+14]
                push dx
                push word [bp+6]
                push bx
                call PutCell
                inc  bx
                loop DrawNumber_print

                pop  dx
                pop  cx
                pop  bx
                pop  ax
                mov  sp, bp
                pop  bp
                ret  12

; DrawSmallNumber - writes a 16-bit number
; input: [bp+4] column, [bp+6] row, [bp+8] number, [bp+10] digits, [bp+12] colour
DrawSmallNumber:
                push bp
                mov  bp, sp
                push ax

                push word [bp+12]           ; colour
                push word [bp+10]           ; digits
                mov  ax, 0
                push ax                     ; high word = 0
                push word [bp+8]            ; low word
                push word [bp+6]
                push word [bp+4]
                call DrawNumber

                pop  ax
                pop  bp
                ret  10

; DrawHUD - draws score, coins, world, time, lives and health
; input: none
DrawHUD:
                push bp
                mov  bp, sp

                call DrawHudLabels
                call DrawHudScore
                call DrawHudTime
                call DrawHudLives
                call DrawHearts
                call DrawHint

                pop  bp
                ret

; DrawLabel - writes one HUD text
; input: [bp+4] column, [bp+6] row, [bp+8] text address
DrawLabel:
                push bp
                mov  bp, sp
                push ax

                mov  ax, ATTR_HUD
                push ax
                push word [bp+8]
                push word [bp+6]
                push word [bp+4]
                call PrintText

                pop  ax
                pop  bp
                ret  6

; DrawHudLabels - writes the names on the top row
; input: none
DrawHudLabels:
                push bp
                mov  bp, sp
                push ax
                push bx

                mov  bx, HUD_LABEL_ROW

                mov  ax, txtScore
                push ax
                push bx
                mov  ax, HUD_SCORE_COL
                push ax
                call DrawLabel

                mov  ax, txtCoins
                push ax
                push bx
                mov  ax, HUD_COINS_COL
                push ax
                call DrawLabel

                mov  ax, txtWorld
                push ax
                push bx
                mov  ax, HUD_WORLD_COL
                push ax
                call DrawLabel

                mov  ax, txtTime
                push ax
                push bx
                mov  ax, HUD_TIME_COL
                push ax
                call DrawLabel

                mov  ax, txtLives
                push ax
                push bx
                mov  ax, HUD_LIVES_COL
                push ax
                call DrawLabel

                mov  ax, txtHealth
                push ax
                push bx
                mov  ax, HUD_HEALTH_COL
                push ax
                call DrawLabel

                pop  bx
                pop  ax
                pop  bp
                ret

; DrawHudScore - writes score, coins and world number
; input: none
DrawHudScore:
                push bp
                mov  bp, sp
                push ax

                ; score, 6 digits
                mov  ax, ATTR_HUD
                push ax
                mov  ax, SCORE_DIGITS
                push ax
                push word [scoreHigh]
                push word [scoreLow]
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_SCORE_COL
                push ax
                call DrawNumber

                ; "x" and coins, 2 digits
                mov  ax, CH_X + ATTR_HUD*FG
                push ax
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_COINS_COL
                push ax
                call PutCell
                mov  ax, ATTR_HUD
                push ax
                mov  ax, COIN_DIGITS
                push ax
                mov  al, [coinCount]
                mov  ah, 0
                push ax
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_COINS_COL + 1
                push ax
                call DrawSmallNumber

                ; world 1-1
                mov  ax, txtWorldNumber
                push ax
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_WORLD_COL
                push ax
                call DrawLabel

                pop  ax
                pop  bp
                ret

; DrawHudTime - writes the time (blinks when below 100)
; input: none
DrawHudTime:
                push bp
                mov  bp, sp
                push ax

                ; normal colour
                mov  ax, ATTR_HUD
                cmp  word [timeLeft], HURRY_TIME
                jae  DrawHudTime_draw

                ; hurry: yellow, and hidden on some frames
                mov  ax, ATTR_HURRY
                test word [frameCount], HURRY_BLINK_BIT
                jnz  DrawHudTime_done

DrawHudTime_draw:
                push ax                     ; colour
                mov  ax, TIME_DIGITS
                push ax
                push word [timeLeft]
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_TIME_COL
                push ax
                call DrawSmallNumber

DrawHudTime_done:
                pop  ax
                pop  bp
                ret

; DrawHudLives - writes "x" and the lives
; input: none
DrawHudLives:
                push bp
                mov  bp, sp
                push ax

                ; "x"
                mov  ax, CH_X + ATTR_HUD*FG
                push ax
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_LIVES_COL
                push ax
                call PutCell

                ; lives number
                mov  ax, ATTR_HUD
                push ax
                call GetLivesDigits
                push ax
                mov  al, [livesLeft]
                mov  ah, 0
                push ax
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_LIVES_COL + 1
                push ax
                call DrawSmallNumber

                pop  ax
                pop  bp
                ret

; GetLivesDigits - 1 digit below 10 lives, else 2
; input: none
; output: AX = digits
GetLivesDigits:
                push bp
                mov  bp, sp

                mov  ax, ONE_DIGIT
                cmp  byte [livesLeft], LIVES_TWO_DIGITS
                jb   GetLivesDigits_done
                mov  ax, LIVES_DIGITS

GetLivesDigits_done:
                pop  bp
                ret

; DrawHearts - two hearts: full ones = health
; input: none
DrawHearts:
                push bp
                mov  bp, sp
                push ax

                ; first heart: full when health is 1 or more
                mov  ax, CH_HEART + ATTR_HEART_OFF*FG
                cmp  byte [marioHealth], SMALL_HP
                jb   DrawHearts_first
                mov  ax, CH_HEART + ATTR_HEART_ON*FG
DrawHearts_first:
                push ax
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_HEALTH_COL
                push ax
                call PutCell

                ; second heart: full when health is 2
                mov  ax, CH_HEART + ATTR_HEART_OFF*FG
                cmp  byte [marioHealth], MAX_HP
                jb   DrawHearts_second
                mov  ax, CH_HEART + ATTR_HEART_ON*FG
DrawHearts_second:
                push ax
                mov  ax, HUD_VALUE_ROW
                push ax
                mov  ax, HUD_HEALTH_COL + HEART_GAP
                push ax
                call PutCell

                pop  ax
                pop  bp
                ret

; DrawHint - writes the controls on the bottom row
; input: none
DrawHint:
                push bp
                mov  bp, sp
                push ax

                mov  ax, ATTR_HINT
                push ax
                mov  ax, txtHint
                push ax
                mov  ax, HINT_ROW
                push ax
                mov  ax, 0
                push ax
                call PrintText

                pop  ax
                pop  bp
                ret
