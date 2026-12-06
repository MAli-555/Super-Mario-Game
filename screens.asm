; =====================================================================
; screens.asm - Module 14 - game states, screens and menus
; written by: Tufail
; =====================================================================

; Update - changes the game for the current state
; input: none
Update:
                push bp
                mov  bp, sp

                ; pick the state
                cmp  word [gameState], ST_TITLE
                je   Update_title
                cmp  word [gameState], ST_PLAYING
                je   Update_playing
                cmp  word [gameState], ST_PAUSED
                je   Update_paused
                cmp  word [gameState], ST_DYING
                je   Update_dying
                cmp  word [gameState], ST_LIFE_LOST
                je   Update_lifeLost
                cmp  word [gameState], ST_WIN
                je   Update_win
                cmp  word [gameState], ST_LEVEL_DONE
                je   Update_endScreen
                cmp  word [gameState], ST_GAME_OVER
                je   Update_endScreen
                jmp  Update_done

Update_title:
                call UpdateTitle
                jmp  Update_done
Update_playing:
                call UpdatePlaying
                jmp  Update_done
Update_paused:
                call UpdatePaused
                jmp  Update_done
Update_dying:
                call UpdateDying
                jmp  Update_done
Update_lifeLost:
                call UpdateLifeLost
                jmp  Update_done
Update_win:
                call UpdateWin
                jmp  Update_done
Update_endScreen:
                call UpdateEndScreen

Update_done:
                pop  bp
                ret

; UpdateTitle - menu on the title screen
; input: none
UpdateTitle:
                push bp
                mov  bp, sp

                ; up picks START, down picks EXIT
                cmp  byte [upPressed], TRUE
                jne  UpdateTitle_down
                mov  byte [menuSelection], MENU_START
UpdateTitle_down:
                cmp  byte [downPressed], TRUE
                jne  UpdateTitle_esc
                mov  byte [menuSelection], MENU_EXIT

UpdateTitle_esc:
                ; esc leaves the game
                cmp  byte [escPressed], TRUE
                je   UpdateTitle_exit

                ; enter does the picked item
                cmp  byte [enterPressed], TRUE
                jne  UpdateTitle_done
                cmp  byte [menuSelection], MENU_START
                jne  UpdateTitle_exit

                ; start a new game
                call NewGame
                mov  word [gameState], ST_PLAYING
                jmp  UpdateTitle_done

UpdateTitle_exit:
                mov  word [gameState], ST_EXIT
                mov  byte [quitGame], TRUE

UpdateTitle_done:
                pop  bp
                ret

; UpdatePlaying - one frame of play
; input: none
UpdatePlaying:
                push bp
                mov  bp, sp

                ; esc goes back to the title
                cmp  byte [escPressed], TRUE
                jne  UpdatePlaying_pause
                call GoToTitle
                jmp  UpdatePlaying_done

UpdatePlaying_pause:
                ; P pauses the game
                cmp  byte [pausePressed], TRUE
                jne  UpdatePlaying_frame
                mov  word [gameState], ST_PAUSED
                jmp  UpdatePlaying_done

UpdatePlaying_frame:
                ; count frames (for blinking and walking pictures)
                inc  word [frameCount]
                call HandleDebugKeys

                ; move everything, then check touches
                call UpdateMario
                call UpdateEnemies
                call UpdateItems
                call CheckMarioEnemies
                call CheckMarioItems
                call CheckMapCoins

                ; mario died from an enemy: stop here
                cmp  word [gameState], ST_PLAYING
                jne  UpdatePlaying_done

                ; clock, death and flag, camera
                call UpdateTimer
                call CheckWinOrDeath
                call UpdateCamera

UpdatePlaying_done:
                pop  bp
                ret

; UpdatePaused - waits for P or esc
; input: none
UpdatePaused:
                push bp
                mov  bp, sp

                ; P goes back to the game
                cmp  byte [pausePressed], TRUE
                jne  UpdatePaused_esc
                mov  word [gameState], ST_PLAYING
                jmp  UpdatePaused_done

UpdatePaused_esc:
                ; esc goes to the title
                cmp  byte [escPressed], TRUE
                jne  UpdatePaused_done
                call GoToTitle

UpdatePaused_done:
                pop  bp
                ret

; UpdateEndScreen - level complete or game over: enter goes to title
; input: none
UpdateEndScreen:
                push bp
                mov  bp, sp

                cmp  byte [enterPressed], TRUE
                jne  UpdateEndScreen_done
                call GoToTitle

UpdateEndScreen_done:
                pop  bp
                ret

; Draw - draws the screen for the current state
; input: none
Draw:
                push bp
                mov  bp, sp

                ; pick the state
                cmp  word [gameState], ST_TITLE
                je   Draw_title
                cmp  word [gameState], ST_PAUSED
                je   Draw_paused
                cmp  word [gameState], ST_LIFE_LOST
                je   Draw_lifeLost
                cmp  word [gameState], ST_LEVEL_DONE
                je   Draw_levelDone
                cmp  word [gameState], ST_GAME_OVER
                je   Draw_gameOver
                cmp  word [gameState], ST_EXIT
                je   Draw_done

                ; playing, dying and win show the game
                call DrawPlaying
                jmp  Draw_copy

Draw_title:
                call DrawTitle
                jmp  Draw_copy
Draw_paused:
                call DrawPaused
                jmp  Draw_copy
Draw_lifeLost:
                call DrawLifeLost
                jmp  Draw_copy
Draw_levelDone:
                call DrawLevelDone
                jmp  Draw_copy
Draw_gameOver:
                call DrawGameOver

Draw_copy:
                ; show the finished picture
                call CopyBufferToScreen

Draw_done:
                pop  bp
                ret

; DrawTitle - level in the back, box with name and menu
; input: none
DrawTitle:
                push bp
                mov  bp, sp
                push ax

                ; level and mario in the back
                call ClearBuffer
                call DrawMap
                call DrawMario

                ; the box
                mov  ax, ATTR_BOX
                push ax
                mov  ax, TITLE_BOX_H
                push ax
                mov  ax, TITLE_BOX_W
                push ax
                mov  ax, TITLE_BOX_ROW
                push ax
                mov  ax, TITLE_BOX_COL
                push ax
                call DrawBox

                ; game name and line under it
                mov  ax, ATTR_TITLE
                push ax
                mov  ax, txtTitle
                push ax
                mov  ax, TITLE_NAME_ROW
                push ax
                call PrintCentered
                mov  ax, ATTR_BOX
                push ax
                mov  ax, txtSubtitle
                push ax
                mov  ax, TITLE_SUB_ROW
                push ax
                call PrintCentered

                call DrawTitleMenu

                pop  ax
                pop  bp
                ret

; DrawTitleMenu - menu items, help and team names
; input: none
DrawTitleMenu:
                push bp
                mov  bp, sp
                push ax

                ; START GAME
                mov  ax, MENU_START
                push ax
                call MenuColour
                push ax
                mov  ax, txtStart
                push ax
                mov  ax, MENU_START_ROW
                push ax
                call PrintCentered

                ; EXIT
                mov  ax, MENU_EXIT
                push ax
                call MenuColour
                push ax
                mov  ax, txtExit
                push ax
                mov  ax, MENU_EXIT_ROW
                push ax
                call PrintCentered

                ; keys help
                mov  ax, ATTR_BOX
                push ax
                mov  ax, txtMenuHelp
                push ax
                mov  ax, MENU_HELP_ROW
                push ax
                call PrintCentered

                ; team
                mov  ax, ATTR_TEAM
                push ax
                mov  ax, txtTeam
                push ax
                mov  ax, TEAM_ROW
                push ax
                call PrintCentered

                pop  ax
                pop  bp
                ret

; MenuColour - colour of a menu item
; input: [bp+4] menu item
; output: AX = colour (highlight if picked)
MenuColour:
                push bp
                mov  bp, sp
                push bx

                mov  ax, ATTR_BOX
                mov  bl, [menuSelection]
                mov  bh, 0
                cmp  bx, [bp+4]
                jne  MenuColour_done
                mov  ax, ATTR_PICKED

MenuColour_done:
                pop  bx
                pop  bp
                ret  2

; DrawPaused - game picture with a PAUSED box
; input: none
DrawPaused:
                push bp
                mov  bp, sp
                push ax

                call DrawPlaying

                ; small box
                mov  ax, ATTR_BOX
                push ax
                mov  ax, PAUSE_BOX_H
                push ax
                mov  ax, PAUSE_BOX_W
                push ax
                mov  ax, PAUSE_BOX_ROW
                push ax
                mov  ax, PAUSE_BOX_COL
                push ax
                call DrawBox

                ; text
                mov  ax, ATTR_TITLE
                push ax
                mov  ax, txtPaused
                push ax
                mov  ax, PAUSE_TEXT_ROW
                push ax
                call PrintCentered
                mov  ax, ATTR_BOX
                push ax
                mov  ax, txtPauseHelp
                push ax
                mov  ax, PAUSE_HELP_ROW
                push ax
                call PrintCentered

                pop  ax
                pop  bp
                ret

; DrawLifeLost - black screen with world, mario and lives
; input: none
DrawLifeLost:
                push bp
                mov  bp, sp
                push ax

                call ClearBuffer
                call DrawHUD

                ; WORLD 1-1
                mov  ax, ATTR_HUD
                push ax
                mov  ax, txtWorldLine
                push ax
                mov  ax, LIFE_WORLD_ROW
                push ax
                call PrintCentered

                ; mario picture
                mov  ax, SPRITE_NONE
                push ax
                mov  ax, smallStand
                push ax
                mov  ax, LIFE_MARIO_Y
                push ax
                mov  ax, LIFE_MARIO_X
                push ax
                call DrawSprite

                ; x lives
                mov  ax, CH_X + ATTR_HUD*FG
                push ax
                mov  ax, LIFE_TEXT_ROW
                push ax
                mov  ax, LIFE_TEXT_COL
                push ax
                call PutCell
                mov  ax, ATTR_HUD
                push ax
                call GetLivesDigits
                push ax
                mov  al, [livesLeft]
                mov  ah, 0
                push ax
                mov  ax, LIFE_TEXT_ROW
                push ax
                mov  ax, LIFE_TEXT_COL + HEART_GAP
                push ax
                call DrawSmallNumber

                pop  ax
                pop  bp
                ret

; DrawEndBox - black screen with a box and a big title
; input: [bp+4] title text address
DrawEndBox:
                push bp
                mov  bp, sp
                push ax

                call ClearBuffer

                mov  ax, ATTR_BOX
                push ax
                mov  ax, END_BOX_H
                push ax
                mov  ax, END_BOX_W
                push ax
                mov  ax, END_BOX_ROW
                push ax
                mov  ax, END_BOX_COL
                push ax
                call DrawBox

                ; title
                mov  ax, ATTR_TITLE
                push ax
                push word [bp+4]
                mov  ax, END_TITLE_ROW
                push ax
                call PrintCentered

                ; press enter
                mov  ax, ATTR_BOX
                push ax
                mov  ax, txtPressEnter
                push ax
                mov  ax, END_ENTER_ROW
                push ax
                call PrintCentered

                pop  ax
                pop  bp
                ret  2

; DrawLevelDone - score, coins, time left and time bonus
; input: none
DrawLevelDone:
                push bp
                mov  bp, sp
                push ax

                mov  ax, txtLevelDone
                push ax
                call DrawEndBox

                ; final score
                mov  ax, SCORE_DIGITS
                push ax
                push word [scoreHigh]
                push word [scoreLow]
                mov  ax, txtFinalScore
                push ax
                mov  ax, END_LINE1_ROW
                push ax
                call DrawStatLine

                ; coins
                mov  ax, COIN_DIGITS
                push ax
                mov  ax, 0
                push ax
                mov  al, [coinCount]
                mov  ah, 0
                push ax
                mov  ax, txtCoinsLine
                push ax
                mov  ax, END_LINE2_ROW
                push ax
                call DrawStatLine

                ; time left
                mov  ax, TIME_DIGITS
                push ax
                mov  ax, 0
                push ax
                push word [timeLeft]
                mov  ax, txtTimeLeft
                push ax
                mov  ax, END_LINE3_ROW
                push ax
                call DrawStatLine

                ; time bonus
                mov  ax, BONUS_DIGITS
                push ax
                mov  ax, 0
                push ax
                push word [levelBonus]
                mov  ax, txtTimeBonus
                push ax
                mov  ax, END_LINE4_ROW
                push ax
                call DrawStatLine

                pop  ax
                pop  bp
                ret

; DrawGameOver - game over and final score
; input: none
DrawGameOver:
                push bp
                mov  bp, sp
                push ax

                mov  ax, txtGameOver
                push ax
                call DrawEndBox

                ; final score
                mov  ax, SCORE_DIGITS
                push ax
                push word [scoreHigh]
                push word [scoreLow]
                mov  ax, txtFinalScore
                push ax
                mov  ax, END_LINE2_ROW
                push ax
                call DrawStatLine

                pop  ax
                pop  bp
                ret

; DrawStatLine - a name on the left, a number on the right
; input: [bp+4] row, [bp+6] text address, [bp+8] low word,
;        [bp+10] high word, [bp+12] digits
DrawStatLine:
                push bp
                mov  bp, sp
                push ax

                ; name
                mov  ax, ATTR_BOX
                push ax
                push word [bp+6]
                push word [bp+4]
                mov  ax, STAT_NAME_COL
                push ax
                call PrintText

                ; number
                mov  ax, ATTR_BOX
                push ax
                push word [bp+12]
                push word [bp+10]
                push word [bp+8]
                push word [bp+4]
                mov  ax, STAT_VALUE_COL
                push ax
                call DrawNumber

                pop  ax
                pop  bp
                ret  10

; TextLength - counts the letters of a text
; input: [bp+4] text address
; output: AX = length
TextLength:
                push bp
                mov  bp, sp
                push si

                mov  si, [bp+4]
                mov  ax, 0
TextLength_loop:
                cmp  byte [si], TEXT_END
                je   TextLength_done
                inc  ax
                inc  si
                jmp  TextLength_loop

TextLength_done:
                pop  si
                pop  bp
                ret  2

; PrintCentered - writes a text in the middle of a row
; input: [bp+4] row, [bp+6] text address, [bp+8] colour
PrintCentered:
                push bp
                mov  bp, sp
                push ax
                push bx

                ; column = (80 - length) / 2
                push word [bp+6]
                call TextLength
                mov  bx, SCREEN_COLS
                sub  bx, ax
                shr  bx, 1

                push word [bp+8]
                push word [bp+6]
                push word [bp+4]
                push bx
                call PrintText

                pop  bx
                pop  ax
                pop  bp
                ret  6

; DrawBox - a filled box with a double line border
; input: [bp+4] column, [bp+6] row, [bp+8] width, [bp+10] height, [bp+12] colour
DrawBox:
                push bp
                mov  bp, sp
                push ax

                ; fill the inside
                mov  ah, [bp+12]
                mov  al, CH_SPACE
                push ax
                push word [bp+10]
                push word [bp+8]
                push word [bp+6]
                push word [bp+4]
                call FillRect

                ; top and bottom lines
                push word [bp+12]
                push word [bp+10]
                push word [bp+8]
                push word [bp+6]
                push word [bp+4]
                call DrawBoxTopBottom

                ; left and right lines
                push word [bp+12]
                push word [bp+10]
                push word [bp+8]
                push word [bp+6]
                push word [bp+4]
                call DrawBoxSides

                ; corners
                push word [bp+12]
                push word [bp+10]
                push word [bp+8]
                push word [bp+6]
                push word [bp+4]
                call DrawBoxCorners

                pop  ax
                pop  bp
                ret  10

; DrawBoxTopBottom - top and bottom lines of a box
; input: [bp+4] column, [bp+6] row, [bp+8] width, [bp+10] height, [bp+12] colour
DrawBoxTopBottom:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx

                push dx

                ; line cell, length without corners, start column, thickness
                mov  ah, [bp+12]
                mov  al, BOX_H_LINE
                mov  bx, [bp+8]
                sub  bx, BOX_CORNERS
                mov  cx, [bp+4]
                inc  cx
                mov  dx, BOX_LINE_SIZE

                ; top line
                push ax
                push dx                     ; thickness 1
                push bx
                push word [bp+6]
                push cx
                call FillRect

                ; bottom line (row + height - 1)
                push ax
                push dx                     ; thickness 1
                push bx
                mov  ax, [bp+6]
                add  ax, [bp+10]
                dec  ax
                push ax
                push cx
                call FillRect

                pop  dx
                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret  10

; DrawBoxSides - left and right lines of a box
; input: [bp+4] column, [bp+6] row, [bp+8] width, [bp+10] height, [bp+12] colour
DrawBoxSides:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx

                push dx

                ; line cell, length without corners, start row, thickness
                mov  ah, [bp+12]
                mov  al, BOX_V_LINE
                mov  bx, [bp+10]
                sub  bx, BOX_CORNERS
                mov  cx, [bp+6]
                inc  cx
                mov  dx, BOX_LINE_SIZE

                ; left line
                push ax
                push bx
                push dx                     ; thickness 1
                push cx
                push word [bp+4]
                call FillRect

                ; right line (column + width - 1)
                push ax
                push bx
                push dx                     ; thickness 1
                push cx
                mov  ax, [bp+4]
                add  ax, [bp+8]
                dec  ax
                push ax
                call FillRect

                pop  dx
                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret  10

; DrawBoxCorners - four corners of a box
; input: [bp+4] column, [bp+6] row, [bp+8] width, [bp+10] height, [bp+12] colour
DrawBoxCorners:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx

                ; bx = right column, cx = bottom row
                mov  bx, [bp+4]
                add  bx, [bp+8]
                dec  bx
                mov  cx, [bp+6]
                add  cx, [bp+10]
                dec  cx

                mov  ah, [bp+12]
                mov  al, BOX_TOP_LEFT
                push ax
                push word [bp+6]
                push word [bp+4]
                call PutCell

                mov  al, BOX_TOP_RIGHT
                push ax
                push word [bp+6]
                push bx
                call PutCell

                mov  al, BOX_BOTTOM_LEFT
                push ax
                push cx
                push word [bp+4]
                call PutCell

                mov  al, BOX_BOTTOM_RIGHT
                push ax
                push cx
                push bx
                call PutCell

                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret  10
