; =====================================================================
; enemies.asm - Module 11 - enemies and shells
; written by: Tufail
; =====================================================================

; ResetEnemies - puts all enemies back at the start
; input: none
ResetEnemies:
                push bp
                mov  bp, sp
                push cx
                push si
                push di
                push es

                ; copy enemyStart to enemyTable
                push ds
                pop  es
                mov  si, enemyStart
                mov  di, enemyTable
                mov  cx, ENEMY_TABLE_BYTES
                cld
                rep  movsb

                pop  es
                pop  di
                pop  si
                pop  cx
                pop  bp
                ret

; UpdateEnemies - moves every enemy
; input: none
UpdateEnemies:
                push bp
                mov  bp, sp
                push bx
                push cx

                ; update each record
                mov  bx, enemyTable
                mov  cx, MAX_ENEMIES
UpdateEnemies_loop:
                push bx
                call UpdateEnemy
                add  bx, ENTITY_SIZE
                loop UpdateEnemies_loop

                ; enemies that bump into each other
                call CheckEnemyPairs

                pop  cx
                pop  bx
                pop  bp
                ret

; UpdateEnemy - moves one enemy
; input: [bp+4] address of the enemy
UpdateEnemy:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]

                ; empty record
                cmp  byte [bx+E_TYPE], TYPE_NONE
                je   UpdateEnemy_done

                ; waiting: start when near the screen
                cmp  byte [bx+E_STATE], ES_WAITING
                jne  UpdateEnemy_flat
                push bx
                call WakeEnemy
                jmp  UpdateEnemy_done

UpdateEnemy_flat:
                ; flat goomba: wait, then remove
                cmp  byte [bx+E_STATE], ES_FLAT
                jne  UpdateEnemy_grace
                dec  word [bx+E_TIMER]
                jnz  UpdateEnemy_done
                mov  byte [bx+E_TYPE], TYPE_NONE
                jmp  UpdateEnemy_done

UpdateEnemy_grace:
                ; kick grace time goes down
                cmp  word [bx+E_TIMER], 0
                je   UpdateEnemy_move
                dec  word [bx+E_TIMER]

UpdateEnemy_move:
                ; walk, fall, and remove if gone
                push bx
                call MoveEntityX
                push bx
                call FallEntity
                push bx
                call RemoveIfGone

UpdateEnemy_done:
                pop  bx
                pop  bp
                ret  2

; WakeEnemy - starts an enemy when it is one tile from the screen
; input: [bp+4] address of the enemy
WakeEnemy:
                push bp
                mov  bp, sp
                push ax
                push bx

                mov  bx, [bp+4]

                ; x < camera + 320 + 16 ?
                mov  ax, [cameraX]
                add  ax, SCREEN_W + TILE_SIZE
                cmp  [bx+E_X], ax
                jge  WakeEnemy_done
                mov  byte [bx+E_STATE], ES_WALKING

WakeEnemy_done:
                pop  bx
                pop  ax
                pop  bp
                ret  2

; EntitySpeedX - left/right speed of an enemy or item
; input: [bp+4] address of the record
; output: AX = speed (minus = left)
EntitySpeedX:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]
                mov  ax, 0

                ; mushroom
                cmp  byte [bx+E_TYPE], TYPE_MUSHROOM
                jne  EntitySpeedX_slide
                mov  ax, MUSHROOM_SPEED
                jmp  EntitySpeedX_dir

EntitySpeedX_slide:
                ; sliding shell
                cmp  byte [bx+E_STATE], ES_SLIDING
                jne  EntitySpeedX_walk
                mov  ax, SHELL_SPEED
                jmp  EntitySpeedX_dir

EntitySpeedX_walk:
                ; walking goomba or koopa
                cmp  byte [bx+E_STATE], ES_WALKING
                jne  EntitySpeedX_done
                mov  ax, GOOMBA_SPEED
                cmp  byte [bx+E_TYPE], TYPE_KOOPA
                jne  EntitySpeedX_dir
                mov  ax, KOOPA_SPEED

EntitySpeedX_dir:
                ; going left = minus speed
                cmp  byte [bx+E_DIR], DIR_LEFT
                jne  EntitySpeedX_done
                neg  ax

EntitySpeedX_done:
                pop  bx
                pop  bp
                ret  2

; MoveEntityX - moves an enemy or item left/right
; input: [bp+4] address of the record
MoveEntityX:
                push bp
                mov  bp, sp
                push ax
                push bx

                mov  bx, [bp+4]

                ; not moving = nothing to do
                push bx
                call EntitySpeedX
                cmp  ax, 0
                je   MoveEntityX_done

                ; x = x + speed
                push ax
                mov  ax, bx
                add  ax, E_X
                push ax
                call MoveBySpeed

                ; turn at walls
                push bx
                call CheckEntityWall

                ; walking koopas also turn at edges
                cmp  byte [bx+E_TYPE], TYPE_KOOPA
                jne  MoveEntityX_done
                cmp  byte [bx+E_STATE], ES_WALKING
                jne  MoveEntityX_done
                push bx
                call CheckEntityLedge

MoveEntityX_done:
                pop  bx
                pop  ax
                pop  bp
                ret  2

; TurnEntity - turns an enemy or item around
; input: [bp+4] address of the record
TurnEntity:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]
                cmp  byte [bx+E_DIR], DIR_LEFT
                je   TurnEntity_right
                mov  byte [bx+E_DIR], DIR_LEFT
                jmp  TurnEntity_done

TurnEntity_right:
                mov  byte [bx+E_DIR], DIR_RIGHT

TurnEntity_done:
                pop  bx
                pop  bp
                ret  2

; CheckEntityWall - turns around at a wall
; input: [bp+4] address of the record
CheckEntityWall:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                mov  bx, [bp+4]

                ; front side x (right side when going right)
                mov  ax, [bx+E_X]
                cmp  byte [bx+E_DIR], DIR_RIGHT
                jne  CheckEntityWall_test
                add  ax, ENTITY_RIGHT

CheckEntityWall_test:
                ; wall at the middle height?
                mov  dx, [bx+E_Y]
                add  dx, ENTITY_MIDDLE
                push dx
                push ax
                call IsSolidAt
                cmp  ax, TRUE
                jne  CheckEntityWall_done

                ; step back out of the wall
                mov  ax, [bx+E_X]
                cmp  byte [bx+E_DIR], DIR_RIGHT
                jne  CheckEntityWall_fromLeft
                add  ax, ENTITY_RIGHT
                and  ax, TILE_ALIGN
                sub  ax, ENTITY_W
                jmp  CheckEntityWall_turn

CheckEntityWall_fromLeft:
                and  ax, TILE_ALIGN
                add  ax, TILE_SIZE

CheckEntityWall_turn:
                mov  [bx+E_X], ax
                mov  byte [bx+E_XFRAC], 0
                push bx
                call TurnEntity

CheckEntityWall_done:
                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  2

; CheckEntityLedge - turns around at the edge of a platform
; input: [bp+4] address of the record
CheckEntityLedge:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                mov  bx, [bp+4]

                ; only when standing on something
                cmp  word [bx+E_SPEEDY], 0
                jne  CheckEntityLedge_done

                ; front foot x
                mov  ax, [bx+E_X]
                cmp  byte [bx+E_DIR], DIR_RIGHT
                jne  CheckEntityLedge_test
                add  ax, ENTITY_RIGHT

CheckEntityLedge_test:
                ; ground under the front foot?
                mov  dx, [bx+E_Y]
                add  dx, ENTITY_H
                push dx
                push ax
                call IsSolidAt
                cmp  ax, TRUE
                je   CheckEntityLedge_done

                ; no ground: turn around
                push bx
                call TurnEntity

CheckEntityLedge_done:
                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  2

; FallEntity - gravity for an enemy or item
; input: [bp+4] address of the record
FallEntity:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                mov  bx, [bp+4]

                ; add gravity, not faster than max fall
                add  word [bx+E_SPEEDY], GRAVITY
                cmp  word [bx+E_SPEEDY], MAX_FALL
                jle  FallEntity_move
                mov  word [bx+E_SPEEDY], MAX_FALL

FallEntity_move:
                ; y = y + speed
                push word [bx+E_SPEEDY]
                mov  ax, bx
                add  ax, E_Y
                push ax
                call MoveBySpeed

                ; dx = first pixel under the feet
                mov  dx, [bx+E_Y]
                add  dx, ENTITY_H

                ; check left and right foot
                push dx
                mov  ax, [bx+E_X]
                add  ax, FOOT_LEFT
                push ax
                call IsSolidAt
                cmp  ax, TRUE
                je   FallEntity_land
                push dx
                mov  ax, [bx+E_X]
                add  ax, FOOT_RIGHT
                push ax
                call IsSolidAt
                cmp  ax, TRUE
                jne  FallEntity_done

FallEntity_land:
                ; stand on top of the tile
                and  dx, TILE_ALIGN
                sub  dx, ENTITY_H
                mov  [bx+E_Y], dx
                mov  byte [bx+E_YFRAC], 0
                mov  word [bx+E_SPEEDY], 0

FallEntity_done:
                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  2

; RemoveIfGone - removes an enemy that fell or is far behind
; input: [bp+4] address of the enemy
RemoveIfGone:
                push bp
                mov  bp, sp
                push ax
                push bx

                mov  bx, [bp+4]

                ; fell below the map
                cmp  word [bx+E_Y], PIT_Y
                jge  RemoveIfGone_remove

                ; more than 32 pixels left of the screen
                mov  ax, [cameraX]
                sub  ax, LEFT_BEHIND
                cmp  [bx+E_X], ax
                jge  RemoveIfGone_done

RemoveIfGone_remove:
                mov  byte [bx+E_TYPE], TYPE_NONE

RemoveIfGone_done:
                pop  bx
                pop  ax
                pop  bp
                ret  2

; IsEnemyMoving - is this enemy alive and on the screen?
; input: [bp+4] address of the enemy
; output: AX = TRUE or FALSE
IsEnemyMoving:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]
                mov  ax, FALSE

                ; empty, waiting or flat = no
                cmp  byte [bx+E_TYPE], TYPE_NONE
                je   IsEnemyMoving_done
                cmp  byte [bx+E_STATE], ES_WAITING
                je   IsEnemyMoving_done
                cmp  byte [bx+E_STATE], ES_FLAT
                je   IsEnemyMoving_done
                mov  ax, TRUE

IsEnemyMoving_done:
                pop  bx
                pop  bp
                ret  2

; EntitiesTouch - do two enemies touch?
; input: [bp+4] first enemy, [bp+6] second enemy
; output: AX = TRUE or FALSE
EntitiesTouch:
                push bp
                mov  bp, sp
                push bx
                push si

                mov  si, [bp+4]
                mov  bx, [bp+6]

                ; second box
                mov  ax, ENTITY_H
                push ax
                mov  ax, ENTITY_W
                push ax
                push word [bx+E_Y]
                push word [bx+E_X]

                ; first box
                mov  ax, ENTITY_H
                push ax
                mov  ax, ENTITY_W
                push ax
                push word [si+E_Y]
                push word [si+E_X]
                call RectsOverlap

                pop  si
                pop  bx
                pop  bp
                ret  4

; CheckEnemyPairs - checks every pair of enemies
; input: none
CheckEnemyPairs:
                push bp
                mov  bp, sp
                push si
                push di

                mov  si, enemyTable
CheckEnemyPairs_outer:
                cmp  si, enemyTable + ENEMY_TABLE_BYTES
                jae  CheckEnemyPairs_done

                ; every enemy after si
                mov  di, si
                add  di, ENTITY_SIZE
CheckEnemyPairs_inner:
                cmp  di, enemyTable + ENEMY_TABLE_BYTES
                jae  CheckEnemyPairs_next
                push di
                push si
                call EnemyMeetsEnemy
                add  di, ENTITY_SIZE
                jmp  CheckEnemyPairs_inner

CheckEnemyPairs_next:
                add  si, ENTITY_SIZE
                jmp  CheckEnemyPairs_outer

CheckEnemyPairs_done:
                pop  di
                pop  si
                pop  bp
                ret

; EnemyMeetsEnemy - two enemies touch: shell kill or turn around
; input: [bp+4] first enemy, [bp+6] second enemy
EnemyMeetsEnemy:
                push bp
                mov  bp, sp
                push ax
                push si
                push di

                mov  si, [bp+4]
                mov  di, [bp+6]

                ; both must be moving
                push si
                call IsEnemyMoving
                cmp  ax, TRUE
                jne  EnemyMeetsEnemy_done
                push di
                call IsEnemyMoving
                cmp  ax, TRUE
                jne  EnemyMeetsEnemy_done

                ; do they touch?
                push di
                push si
                call EntitiesTouch
                cmp  ax, TRUE
                jne  EnemyMeetsEnemy_done

                ; first is a sliding shell: second dies
                cmp  byte [si+E_STATE], ES_SLIDING
                jne  EnemyMeetsEnemy_second
                push di
                call ShellKills
                jmp  EnemyMeetsEnemy_done

EnemyMeetsEnemy_second:
                ; second is a sliding shell: first dies
                cmp  byte [di+E_STATE], ES_SLIDING
                jne  EnemyMeetsEnemy_turn
                push si
                call ShellKills
                jmp  EnemyMeetsEnemy_done

EnemyMeetsEnemy_turn:
                ; walk away from each other
                push di
                push si
                call TurnApart

EnemyMeetsEnemy_done:
                pop  di
                pop  si
                pop  ax
                pop  bp
                ret  4

; ShellKills - a sliding shell removes an enemy (+500)
; input: [bp+4] address of the enemy hit
ShellKills:
                push bp
                mov  bp, sp
                push ax
                push bx

                mov  bx, [bp+4]
                mov  byte [bx+E_TYPE], TYPE_NONE

                ; add 500 to score
                mov  ax, POINTS_SHELL_KILL
                push ax
                call AddScore

                pop  bx
                pop  ax
                pop  bp
                ret  2

; TurnApart - makes two enemies face away from each other
; input: [bp+4] first enemy, [bp+6] second enemy
TurnApart:
                push bp
                mov  bp, sp
                push ax
                push si
                push di

                mov  si, [bp+4]
                mov  di, [bp+6]

                ; first on the left: first goes left, second goes right
                mov  ax, [si+E_X]
                cmp  ax, [di+E_X]
                jge  TurnApart_firstRight
                mov  byte [si+E_DIR], DIR_LEFT
                mov  byte [di+E_DIR], DIR_RIGHT
                jmp  TurnApart_done

TurnApart_firstRight:
                mov  byte [si+E_DIR], DIR_RIGHT
                mov  byte [di+E_DIR], DIR_LEFT

TurnApart_done:
                pop  di
                pop  si
                pop  ax
                pop  bp
                ret  4

; CheckMarioEnemies - mario against every enemy
; input: none
CheckMarioEnemies:
                push bp
                mov  bp, sp
                push ax
                push bx
                push cx

                mov  bx, enemyTable
                mov  cx, MAX_ENEMIES
CheckMarioEnemies_loop:
                push bx
                call MarioMeetsEnemy

                ; only one stomp per frame
                cmp  ax, TRUE
                je   CheckMarioEnemies_done

                ; stop if mario died
                cmp  word [gameState], ST_PLAYING
                jne  CheckMarioEnemies_done

                add  bx, ENTITY_SIZE
                loop CheckMarioEnemies_loop

CheckMarioEnemies_done:
                pop  cx
                pop  bx
                pop  ax
                pop  bp
                ret

; MarioMeetsEnemy - stomp, kick or hurt
; input: [bp+4] address of the enemy
; output: AX = TRUE if mario stomped it
MarioMeetsEnemy:
                push bp
                mov  bp, sp
                push bx
                push dx

                mov  bx, [bp+4]
                mov  dx, FALSE

                ; only moving enemies
                push bx
                call IsEnemyMoving
                cmp  ax, TRUE
                jne  MarioMeetsEnemy_done

                ; a just kicked shell ignores mario
                cmp  byte [bx+E_STATE], ES_SLIDING
                jne  MarioMeetsEnemy_touch
                cmp  word [bx+E_TIMER], 0
                jne  MarioMeetsEnemy_done

MarioMeetsEnemy_touch:
                ; check if enemy is touched
                push bx
                call MarioTouches
                cmp  ax, TRUE
                jne  MarioMeetsEnemy_done

                ; landed on top = stomp
                push bx
                call IsStomp
                cmp  ax, TRUE
                jne  MarioMeetsEnemy_side
                push bx
                call StompEnemy
                mov  dx, TRUE
                jmp  MarioMeetsEnemy_done

MarioMeetsEnemy_side:
                ; still shell from the side: kick it
                cmp  byte [bx+E_STATE], ES_SHELL
                jne  MarioMeetsEnemy_hurt
                push bx
                call KickShell
                jmp  MarioMeetsEnemy_done

MarioMeetsEnemy_hurt:
                call HurtMario

MarioMeetsEnemy_done:
                mov  ax, dx
                pop  dx
                pop  bx
                pop  bp
                ret  2

; StompEnemy - mario lands on an enemy
; input: [bp+4] address of the enemy
StompEnemy:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]

                ; still shell: kick it
                cmp  byte [bx+E_STATE], ES_SHELL
                jne  StompEnemy_goomba
                push bx
                call KickShell
                jmp  StompEnemy_bounce

StompEnemy_goomba:
                ; goomba becomes flat
                cmp  byte [bx+E_TYPE], TYPE_GOOMBA
                jne  StompEnemy_shell
                mov  byte [bx+E_STATE], ES_FLAT
                mov  word [bx+E_TIMER], FLAT_TICKS
                jmp  StompEnemy_points

StompEnemy_shell:
                ; koopa or sliding shell becomes a still shell
                mov  byte [bx+E_STATE], ES_SHELL
                mov  word [bx+E_TIMER], 0

StompEnemy_points:
                call AddStompPoints

StompEnemy_bounce:
                call BounceMario

                pop  bx
                pop  bp
                ret  2

; KickShell - kicks a still shell away from mario (+400)
; input: [bp+4] address of the shell
KickShell:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                mov  bx, [bp+4]

                ; mario left of the shell: shell goes right
                mov  ax, [marioX]
                add  ax, HIT_CENTER
                mov  dx, [bx+E_X]
                add  dx, ENTITY_MIDDLE
                mov  byte [bx+E_DIR], DIR_RIGHT
                cmp  ax, dx
                jl   KickShell_slide
                mov  byte [bx+E_DIR], DIR_LEFT

KickShell_slide:
                ; slide, and ignore mario for a few frames
                mov  byte [bx+E_STATE], ES_SLIDING
                mov  word [bx+E_TIMER], KICK_GRACE

                ; add 400 to score
                mov  ax, POINTS_KICK
                push ax
                call AddScore

                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  2

; BounceMario - mario jumps up after a stomp
; input: none
BounceMario:
                push bp
                mov  bp, sp

                ; higher bounce when space is held
                mov  word [marioSpeedY], STOMP_BOUNCE
                cmp  byte [jumpPressed], TRUE
                jne  BounceMario_done
                mov  word [marioSpeedY], STOMP_HIGH

BounceMario_done:
                mov  byte [isOnGround], FALSE
                pop  bp
                ret

; AddStompPoints - points for a stomp, more for each stomp in one jump
; input: none
AddStompPoints:
                push bp
                mov  bp, sp
                push bx

                ; chain number
                mov  bl, [stompChain]
                mov  bh, 0

                ; 11th stomp and more: one life
                cmp  bx, CHAIN_ONE_UP
                jb   AddStompPoints_score
                call AddLife
                jmp  AddStompPoints_next

AddStompPoints_score:
                ; points from the table
                shl  bx, 1
                push word [stompPoints+bx]
                call AddScore

AddStompPoints_next:
                ; chain + 1
                cmp  byte [stompChain], CHAIN_ONE_UP
                jae  AddStompPoints_done
                inc  byte [stompChain]

AddStompPoints_done:
                pop  bx
                pop  bp
                ret

; HurtMario - enemy touched mario
; input: none
HurtMario:
                push bp
                mov  bp, sp
                push ax

                ; blinking = nothing happens
                cmp  word [invulnTimer], 0
                jne  HurtMario_done

                ; small mario dies
                cmp  byte [marioHealth], MAX_HP
                jne  HurtMario_die

                ; super mario becomes small and blinks
                mov  byte [marioHealth], SMALL_HP
                mov  ax, FORM_SMALL
                push ax
                call SetMarioForm
                mov  word [invulnTimer], BLINKING_TICKS
                jmp  HurtMario_done

HurtMario_die:
                mov  ax, FALSE              ; not a pit
                push ax
                call KillMario

HurtMario_done:
                pop  ax
                pop  bp
                ret

; SetMarioForm - small or super, feet stay in place
; input: [bp+4] new form
SetMarioForm:
                push bp
                mov  bp, sp
                push ax
                push dx

                ; feet = y + old height
                call GetMarioHeight
                add  ax, [marioY]
                mov  dx, ax

                ; change the form
                mov  al, [bp+4]
                mov  [marioForm], al

                ; y = feet - new height
                call GetMarioHeight
                sub  dx, ax
                mov  [marioY], dx

                pop  dx
                pop  ax
                pop  bp
                ret  2

; DrawEnemies - draws all enemies
; input: none
DrawEnemies:
                push bp
                mov  bp, sp
                push ax

                mov  ax, MAX_ENEMIES
                push ax
                mov  ax, enemyTable
                push ax
                call DrawEntityTable

                pop  ax
                pop  bp
                ret

; DrawEntityTable - draws every record in a table
; input: [bp+4] table address, [bp+6] number of records
DrawEntityTable:
                push bp
                mov  bp, sp
                push bx
                push cx

                mov  bx, [bp+4]
                mov  cx, [bp+6]
DrawEntityTable_loop:
                push bx
                call DrawEntity
                add  bx, ENTITY_SIZE
                loop DrawEntityTable_loop

                pop  cx
                pop  bx
                pop  bp
                ret  4

; DrawEntity - draws one enemy or item
; input: [bp+4] address of the record
DrawEntity:
                push bp
                mov  bp, sp
                push ax
                push bx
                push dx

                mov  bx, [bp+4]

                ; empty record
                cmp  byte [bx+E_TYPE], TYPE_NONE
                je   DrawEntity_done

                ; only if it can be seen
                push word [bx+E_X]
                call IsOnScreenX
                cmp  ax, TRUE
                jne  DrawEntity_done

                ; koopa picture faces right, mirror it for left
                mov  dx, SPRITE_NONE
                cmp  byte [bx+E_TYPE], TYPE_KOOPA
                jne  DrawEntity_draw
                cmp  byte [bx+E_DIR], DIR_RIGHT
                je   DrawEntity_draw
                mov  dx, SPRITE_MIRROR

DrawEntity_draw:
                push dx                     ; flags
                push bx
                call GetEntitySprite
                push ax                     ; picture
                push word [bx+E_Y]          ; y
                mov  ax, [bx+E_X]
                sub  ax, [cameraX]
                push ax                     ; screen x
                call DrawSprite

DrawEntity_done:
                pop  dx
                pop  bx
                pop  ax
                pop  bp
                ret  2

; GetEntitySprite - picks the picture of an enemy or item
; input: [bp+4] address of the record
; output: AX = sprite address
GetEntitySprite:
                push bp
                mov  bp, sp
                push bx

                mov  bx, [bp+4]

                ; mushroom and coin
                mov  ax, mushroomArt
                cmp  byte [bx+E_TYPE], TYPE_MUSHROOM
                je   GetEntitySprite_done
                mov  ax, coinArt
                cmp  byte [bx+E_TYPE], TYPE_COINPOP
                je   GetEntitySprite_done

                ; koopa: walking or shell
                cmp  byte [bx+E_TYPE], TYPE_KOOPA
                jne  GetEntitySprite_goomba
                mov  ax, koopaShell
                cmp  byte [bx+E_STATE], ES_SHELL
                jae  GetEntitySprite_done
                mov  ax, koopaWalk
                jmp  GetEntitySprite_done

GetEntitySprite_goomba:
                ; goomba: flat or walking (two steps)
                mov  ax, goombaFlat
                cmp  byte [bx+E_STATE], ES_FLAT
                je   GetEntitySprite_done
                mov  ax, goombaWalk1
                test word [frameCount], WALK_FRAME_BIT
                jz   GetEntitySprite_done
                mov  ax, goombaWalk2

GetEntitySprite_done:
                pop  bx
                pop  bp
                ret  2
