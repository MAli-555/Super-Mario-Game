; =====================================================================
; physics.asm - Module 9 - mario movement and physics
; written by: Subhan
; =====================================================================

; UpdateMario - moves mario for one frame
; input: none
UpdateMario:
                push bp
                mov  bp, sp

                call UpdateMarioSpeedX
                call UpdateMarioJump
                call ApplyMarioGravity
                call MoveMarioX
                call MoveMarioY

                pop  bp
                ret

; UpdateMarioSpeedX - left/right speed from the arrow keys
; input: none
UpdateMarioSpeedX:
                push bp
                mov  bp, sp
                push ax
                push bx

                ; speed limit: walk, or run with shift
                mov  bx, MAX_WALK
                cmp  byte [runPressed], TRUE
                jne  UpdateMarioSpeedX_keys
                mov  bx, MAX_RUN

UpdateMarioSpeedX_keys:
                ; both or no arrows: slow down
                mov  al, [rightPressed]
                cmp  al, [leftPressed]
                je   UpdateMarioSpeedX_friction
                cmp  byte [rightPressed], TRUE
                jne  UpdateMarioSpeedX_left

                ; move mario right
                mov  byte [marioFacing], FACE_RIGHT
                add  word [marioSpeedX], WALK_ACCEL
                cmp  [marioSpeedX], bx
                jle  UpdateMarioSpeedX_done
                mov  [marioSpeedX], bx
                jmp  UpdateMarioSpeedX_done

UpdateMarioSpeedX_left:
                ; move mario left
                mov  byte [marioFacing], FACE_LEFT
                sub  word [marioSpeedX], WALK_ACCEL
                neg  bx
                cmp  [marioSpeedX], bx
                jge  UpdateMarioSpeedX_done
                mov  [marioSpeedX], bx
                jmp  UpdateMarioSpeedX_done

UpdateMarioSpeedX_friction:
                call ApplyFriction

UpdateMarioSpeedX_done:
                pop  bx
                pop  ax
                pop  bp
                ret

; ApplyFriction - slows mario down to 0
; input: none
ApplyFriction:
                push bp
                mov  bp, sp

                cmp  word [marioSpeedX], 0
                je   ApplyFriction_done
                jl   ApplyFriction_left

                ; moving right: take some speed away
                sub  word [marioSpeedX], FRICTION
                jge  ApplyFriction_done
                mov  word [marioSpeedX], 0
                jmp  ApplyFriction_done

ApplyFriction_left:
                ; moving left: add some speed back
                add  word [marioSpeedX], FRICTION
                jle  ApplyFriction_done
                mov  word [marioSpeedX], 0

ApplyFriction_done:
                pop  bp
                ret

; UpdateMarioJump - starts a jump and makes short hops
; input: none
UpdateMarioJump:
                push bp
                mov  bp, sp
                push ax

                ; jump only when standing on something
                cmp  byte [jumpStartPressed], TRUE
                jne  UpdateMarioJump_cut
                cmp  byte [isOnGround], TRUE
                jne  UpdateMarioJump_cut
                mov  word [marioSpeedY], JUMP_SPEED
                mov  byte [isOnGround], FALSE

UpdateMarioJump_cut:
                ; space let go while going up fast: cut the jump
                cmp  byte [jumpPressed], TRUE
                je   UpdateMarioJump_done
                mov  ax, JUMP_CUT
                cmp  [marioSpeedY], ax
                jge  UpdateMarioJump_done
                mov  [marioSpeedY], ax

UpdateMarioJump_done:
                pop  ax
                pop  bp
                ret

; ApplyMarioGravity - pulls mario down
; input: none
ApplyMarioGravity:
                push bp
                mov  bp, sp

                ; add gravity, not faster than max fall
                add  word [marioSpeedY], GRAVITY
                cmp  word [marioSpeedY], MAX_FALL
                jle  ApplyMarioGravity_done
                mov  word [marioSpeedY], MAX_FALL

ApplyMarioGravity_done:
                pop  bp
                ret

; MoveBySpeed - adds a speed to a position
; input: [bp+4] address of position (word, then fraction byte),
;        [bp+6] speed (8.8)
MoveBySpeed:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                mov  bx, [bp+4]
                mov  ax, [bp+6]

                ; whole part of speed with its sign in dx
                mov  dl, ah
                mov  dh, 0
                test dl, SIGN_BIT
                jz   MoveBySpeed_add
                mov  dh, ALL_ONES

MoveBySpeed_add:
                ; add fraction, then whole part with the carry
                add  [bx+2], al
                adc  [bx], dx

                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  4

; MoveMarioX - moves mario left/right and stops at walls
; input: none
MoveMarioX:
                push bp
                mov  bp, sp
                push ax

                ; x = x + speed
                push word [marioSpeedX]
                mov  ax, marioX
                push ax
                call MoveBySpeed

                ; not past the right end of the level
                cmp  word [marioX], MARIO_MAX_X
                jle  MoveMarioX_walls
                mov  word [marioX], MARIO_MAX_X
                mov  byte [marioXFrac], 0
                mov  word [marioSpeedX], 0

MoveMarioX_walls:
                call CheckMarioWalls

                pop  ax
                pop  bp
                ret

; MoveMarioY - moves mario up/down, checks head and feet
; input: none
MoveMarioY:
                push bp
                mov  bp, sp
                push ax

                ; remember y for the stomp test
                mov  ax, [marioY]
                mov  [marioPrevY], ax

                ; y = y + speed
                push word [marioSpeedY]
                mov  ax, marioY
                push ax
                call MoveBySpeed

                ; going up: check head, else check feet
                cmp  word [marioSpeedY], 0
                jl   MoveMarioY_head
                call CheckMarioFeet
                jmp  MoveMarioY_done

MoveMarioY_head:
                call CheckMarioHead

MoveMarioY_done:
                pop  ax
                pop  bp
                ret

; GetMarioHeight - height of mario in pixels
; input: none
; output: AX = 16 or 32
GetMarioHeight:
                push bp
                mov  bp, sp

                mov  ax, SMALL_H
                cmp  byte [marioForm], FORM_SUPER
                jne  GetMarioHeight_done
                mov  ax, SUPER_H

GetMarioHeight_done:
                pop  bp
                ret
