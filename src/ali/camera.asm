; camera.asm, camera and scrolling 

; moves the camera after mario moved
; input: none
UpdateCamera:
                push bp
                mov  bp, sp
                push ax

                ; mario screen x = marioX - cameraX
                mov  ax, [marioX]
                sub  ax, [cameraX]
                cmp  ax, CAMERA_FOLLOW
                jle  UpdateCamera_wall

                ; new camera = marioX - 160
                mov  ax, [marioX]
                sub  ax, CAMERA_FOLLOW

                ; not past the end of the level
                cmp  ax, CAMERA_MAX
                jle  UpdateCamera_forward
                mov  ax, CAMERA_MAX

UpdateCamera_forward:
                ; camera never moves back
                cmp  ax, [cameraX]
                jle  UpdateCamera_wall
                mov  [cameraX], ax

UpdateCamera_wall:
                ; mario can not walk out on the left
                mov  ax, [cameraX]
                cmp  [marioX], ax
                jge  UpdateCamera_done
                mov  [marioX], ax
                mov  byte [marioXFrac], 0
                mov  word [marioSpeedX], 0

UpdateCamera_done:
                pop  ax
                pop  bp
                ret

IsOnScreenX:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]
                sub  bx, [cameraX]          ; screen x
                mov  ax, FALSE

                ; -16 < screen x < 320
                cmp  bx, -TILE_SIZE
                jle  IsOnScreenX_done
                cmp  bx, SCREEN_W
                jge  IsOnScreenX_done
                mov  ax, TRUE

IsOnScreenX_done:
                pop  bx
                pop  bp
                ret  2
