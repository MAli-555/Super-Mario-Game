IsSolidTile:
push bp
mov  bp, sp
mov ax, FALSE
cmp word [bp+4], T_GROUND
jb  IsSolidTile_done
cmp word [bp+4], T_STAIR
ja   IsSolidTile_done
mov  ax, TRUE

IsSolidTile_done:
pop  bp
ret  2


IsSolidAt:
push bp
mov  bp, sp
push word [bp+6]
push word [bp+4]
call GetTile
push ax
call IsSolidTile
pop  bp
ret  4


IsSideBlocked:
push bp
mov  bp, sp
push bx
push dx
; check top of mario
push word [marioY]
push word [bp+4]
call IsSolidAt
cmp  ax, TRUE
je   IsSideBlocked_done
; check middle of mario
call GetMarioHeight
mov  dx, ax                 ; dx = height
shr  ax, 1
add  ax, [marioY]
push ax
push word [bp+4]
call IsSolidAt
cmp  ax, TRUE
je   IsSideBlocked_done
; check bottom of mario
mov  bx, [marioY]
add  bx, dx
dec  bx
push bx
push word [bp+4]
call IsSolidAt

IsSideBlocked_done:
pop  dx
pop  bx
pop  bp
ret  2


CheckMarioWalls:
push bp
mov  bp, sp
push ax
cmp  word [marioSpeedX], 0
je   CheckMarioWalls_done
jl   CheckMarioWalls_left
; moving right: check right side
mov  ax, [marioX]
add  ax, HIT_RIGHT
push ax
call IsSideBlocked
cmp  ax, TRUE
jne  CheckMarioWalls_done
; put mario just left of the wall
mov  ax, [marioX]
add  ax, HIT_RIGHT
and  ax, TILE_ALIGN
sub  ax, HIT_RIGHT + 1
jmp  CheckMarioWalls_stop

CheckMarioWalls_left:
; moving left: check left side
mov  ax, [marioX]
add  ax, HIT_LEFT
push ax
call IsSideBlocked
cmp  ax, TRUE
jne  CheckMarioWalls_done
; put mario just right of the wall
mov  ax, [marioX]
add  ax, HIT_LEFT
and  ax, TILE_ALIGN
add  ax, TILE_SIZE - HIT_LEFT

CheckMarioWalls_stop:
mov [marioX], ax
mov byte [marioXFrac], 0
mov  word [marioSpeedX], 0

CheckMarioWalls_done:
pop ax
pop bp
ret
CheckMarioFeet:
push bp
mov  bp, sp
push ax
push dx
; dx = first pixel under mario's feet
call GetMarioHeight
add  ax, [marioY]
mov  dx, ax
; check left foot
push dx
mov  ax, [marioX]
add  ax, HIT_LEFT
push ax
call IsSolidAt
cmp  ax, TRUE
je   CheckMarioFeet_land
; check right foot
push dx
mov  ax, [marioX]
add  ax, HIT_RIGHT
push ax
call IsSolidAt
cmp  ax, TRUE
je   CheckMarioFeet_land
; nothing under mario
mov  byte [isOnGround], FALSE
jmp  CheckMarioFeet_done
land:
; stand on top of the tile
and  dx, TILE_ALIGN
call GetMarioHeight
sub  dx, ax
mov  [marioY], dx
mov  byte [marioYFrac], 0
mov  word [marioSpeedY], 0
mov  byte [isOnGround], TRUE
mov  byte [stompChain], 0

CheckMarioFeet_done:
pop dx
pop ax
pop bp
ret
CheckMarioHead:
push bp
mov  bp, sp
push ax
push bx
push cx
; check left of head (bx = x that hit)
mov  bx, [marioX]
add  bx, HIT_LEFT
push word [marioY]
push bx
call IsSolidAt
cmp  ax, TRUE
je   CheckMarioHead_hit
; check right of head
mov  bx, [marioX]
add  bx, HIT_RIGHT
push word [marioY]
push bx
call IsSolidAt
cmp  ax, TRUE
jne  CheckMarioHead_done

CheckMarioHead_hit:
mov  ax, [marioX]
add  ax, HIT_CENTER
push word [marioY]
push ax
call IsSolidAt
cmp  ax, TRUE
jne  CheckMarioHead_block
mov  bx, [marioX]
add  bx, HIT_CENTER

CheckMarioHead_block:
; hit that block
mov  ax, [marioY]
mov  cl, TILE_SHIFT
sar  ax, cl
push ax                     ; tile row
sar  bx, cl
push bx                     ; tile column
call HitBlock

mov  ax, [marioY]
and  ax, TILE_ALIGN
add  ax, TILE_SIZE
mov  [marioY], ax
mov  byte [marioYFrac], 0
mov  word [marioSpeedY], 0

CheckMarioHead_done:
                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret


RectsOverlap:
push bp
mov  bp, sp
push bx

mov  ax, FALSE

; x1 < x2 + w2
mov  bx, [bp+12]
add  bx, [bp+16]
cmp  [bp+4], bx
jge  RectsOverlap_done

; x2 < x1 + w1
mov  bx, [bp+4]
add  bx, [bp+8]
cmp  [bp+12], bx
jge  RectsOverlap_done

; y1 < y2 + h2
mov  bx, [bp+14]
add  bx, [bp+18]
cmp  [bp+6], bx
jge  RectsOverlap_done

mov  bx, [bp+6]
add  bx, [bp+10]
cmp  [bp+14], bx
jge  RectsOverlap_done

mov  ax, TRUE

RectsOverlap_done:
pop  bx
pop  bp
ret  16

MarioTouches:
push bp
mov  bp, sp
push bx
 mov  bx, [bp+4]

; box of the enemy (16 x 16)
mov  ax, ENTITY_H
push ax
mov  ax, ENTITY_W
push ax
push word [bx+E_Y]
push word [bx+E_X]

; box of mario (hitbox 12 wide)
call GetMarioHeight
push ax
mov  ax, HIT_WIDTH
push ax
push word [marioY]
mov  ax, [marioX]
add  ax, HIT_LEFT
push ax
call RectsOverlap

pop  bx
pop  bp
ret  2

IsStomp:
push bp
mov  bp, sp
push bx
push dx

mov  bx, [bp+4]
mov  dx, FALSE

cmp  word [marioSpeedY], 0
jle  IsStomp_done

call GetMarioHeight
add  ax, [marioPrevY]
dec  ax                     ; feet last frame
mov  bx, [bx+E_Y]
add  bx, STOMP_LINE
cmp  ax, bx
jge  IsStomp_done
mov  dx, TRUE

IsStomp_done:
mov  ax, dx
pop  dx
pop  bx
pop  bp
ret  2


IsPoleAt:
push bp
mov  bp, sp

push word [bp+6]
push word [bp+4]
call GetTile

; pole or pole with flag
cmp  ax, T_FLAG
je   IsPoleAt_yes
cmp  ax, T_FLAG_TOP
je   IsPoleAt_yes
mov  ax, FALSE
jmp  IsPoleAt_done

IsPoleAt_yes:
mov  ax, TRUE

IsPoleAt_done:
pop  bp
ret  4


IsTouchingPole:
push bp
mov  bp, sp
push bx

 mov  bx, [marioX]
 add  bx, HIT_RIGHT          ; right side of mario

; check top
push word [marioY]
push bx
call IsPoleAt
cmp  ax, TRUE
je   IsTouchingPole_done

; check bottom
call GetMarioHeight
add  ax, [marioY]
dec  ax
push ax
push bx
call IsPoleAt

IsTouchingPole_done:
pop bx
pop bp
ret