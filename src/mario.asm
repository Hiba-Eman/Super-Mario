org 100h
 
jmp start
 
; =================================
; MARIO GAME - CONSTANTS
; =================================
 
; Screen dimensions
SCREEN_WIDTH    EQU 320
SCREEN_HEIGHT   EQU 200
 
; Tile dimensions
TILE_WIDTH      EQU 16
TILE_HEIGHT     EQU 16
 
; VGA colours (default palette)
COLOR_BLACK      EQU 0
COLOR_BLUE       EQU 1
COLOR_GREEN      EQU 2
COLOR_CYAN       EQU 3
COLOR_RED        EQU 4
COLOR_MAGENTA    EQU 5
COLOR_BROWN      EQU 6
COLOR_LIGHTGRAY  EQU 7
COLOR_DARKGRAY   EQU 8
COLOR_LIGHTBLUE  EQU 9
COLOR_LIGHTGREEN EQU 10
COLOR_LIGHTCYAN  EQU 11
COLOR_LIGHTRED   EQU 12
COLOR_PINK       EQU 13
COLOR_YELLOW     EQU 14
COLOR_WHITE      EQU 15
 
; Game colours (kaun si cheez kis colour ki hai)
COL_SKY         EQU COLOR_LIGHTBLUE
COL_GROUND      EQU COLOR_BROWN
COL_BRICK       EQU COLOR_RED
COL_PIPE        EQU COLOR_GREEN
COL_HERO        EQU COLOR_LIGHTRED
COL_ENEMY       EQU COLOR_MAGENTA
COL_TEXT        EQU COLOR_WHITE
COL_HUD         EQU COLOR_BLACK
 
; Extra tile colours
COL_QBLOCK      EQU COLOR_YELLOW
COL_EMPTY       EQU COLOR_DARKGRAY
COL_STAIR       EQU COLOR_LIGHTGRAY
COL_COIN        EQU COLOR_WHITE
COL_FLAG        EQU COLOR_LIGHTGREEN
 
; Game limits
MAX_ENEMIES     EQU 6                               ; 4 Goombas + 2 Koopas (max 8 allowed)
MAX_LIVES       EQU 3
MAX_SCORE       EQU 999999          ; 32-bit score cap (AddScore)
 
; Map size (in tiles)
MAP_WIDTH       EQU 60
MAP_HEIGHT      EQU 12
MAP_SIZE        EQU MAP_WIDTH * MAP_HEIGHT
 
; Level and camera (in pixels)
LEVEL_WIDTH     EQU MAP_WIDTH * TILE_WIDTH          ; 60 * 16 = 960
CAMERA_MAX      EQU LEVEL_WIDTH - SCREEN_WIDTH      ; 960 - 320 = 640
CAMERA_FOLLOW_X EQU 160                             ; camera starts following at screen_x = 160
 
; Hero start position and demo speed
HERO_START_X    EQU 32                              ; Section 5.3: level start at world x = 32
HERO_START_Y    EQU 144                             ; 160 (top of ground) - 16 (sprite height)
MOVE_SPEED      EQU 4                               ; pixels per frame
 
; Keyboard scan codes
KEY_LEFT        EQU 4Bh
KEY_RIGHT       EQU 4Dh
KEY_JUMP        EQU 39h
KEY_ESCAPE      EQU 01h
KEY_R           EQU 13h
SC_LSHIFT       EQU 2Ah
SC_RSHIFT       EQU 36h
KEY_UP          EQU 48h
KEY_DOWN        EQU 50h
KEY_P           EQU 19h
SC_ENTER        EQU 1Ch
SC_F1           EQU 3Bh
SC_F2           EQU 3Ch
SC_F3           EQU 3Dh

; Timer constants (Module 8)
PIT_RELOAD      EQU 19886       ; 1193182 / 19886 = 60.0 Hz
TICKS_PER_SEC   EQU 60
FRAME_TICKS     EQU 2           ; 60 / 2 = 30 frames per second

; Frame buffer constants
FRAME_BUFFER_SIZE  EQU 64000
FRAME_BUFFER_PARAS EQU 4000

; =================================
; MODULE 9 - CONSTANTS
; =================================
FORM_SMALL      EQU 0
FORM_SUPER      EQU 1
HP_SMALL        EQU 1
HP_SUPER        EQU 2
INVULN_FRAMES   EQU 60          ; 2 seconds at 30 fps

; Physics (Appendix A.5, 8.8 fixed point, pixels per frame, 30 fps)
ACCEL           EQU 0020h       ;  0.125  walk acceleration
BRAKE           EQU 0040h       ;  0.25   opposite direction (brakes faster)
FRICTION        EQU 0010h       ;  0.0625 no direction key
WALK_MAX        EQU 0180h       ;  1.5    maximum walk speed
RUN_MAX         EQU 0280h       ;  2.5    maximum run speed (Left Shift)
GRAVITY         EQU 0040h       ;  0.25   added every frame
MAX_FALL        EQU 0400h       ;  4.0    maximum fall speed
JUMP_VEL        EQU 0FA80h      ; -5.5    jump start speed (~3.8 tiles)
JUMP_CUT        EQU 0FE00h      ; -2.0    jump cut-off (Space released)
BOUNCE_VEL      EQU 0FD00h      ; -3.0    stomp bounce
BOUNCE_HIGH     EQU 0FA80h      ; -5.5    stomp bounce with Space held

; =================================
; MODULE 10 - CONSTANTS
; =================================
PIT_Y           EQU 192         ; y >= 192 -> below the map
GROUND_Y        EQU 160         ; top of the ground (row 10)
FLAG_COL        EQU 57
FLAG_X          EQU FLAG_COL * 16
BASE_Y          EQU 144         ; top of the base block under the pole

; =================================
; MODULE 11 - CONSTANTS
; =================================
GOOMBA_SPEED    EQU 0080h       ; 0.5  px/frame (8.8)
KOOPA_SPEED     EQU 00C0h       ; 0.75 px/frame
SHELL_SPEED     EQU 0300h       ; 3.0  px/frame
ENT_MAXFALL     EQU 6           ; whole pixels per frame
KICK_GRACE      EQU 8           ; frames a kicked shell ignores Mario
FLAT_TIME       EQU 30          ; flat Goomba stays 1 s
ACTIVATE_X      EQU SCREEN_WIDTH + TILE_WIDTH   ; within one tile of the screen
REMOVE_X        EQU -48         ; more than 32 px left of the screen

EM_EDGE         EQU 1           ; turn around at platform edges (Koopa)
EM_ENEMY        EQU 2           ; turn around at other enemies

E_TYPE          EQU 0           ; db  ENEMY_GOOMBA / ENEMY_KOOPA / ENT_MUSHROOM
E_STATE         EQU 1           ; db  ES_...
E_X             EQU 2           ; dw  world x (whole pixels)
E_XF            EQU 4           ; db  x fraction (8.8)
E_DIR           EQU 5           ; db  0 = right, 1 = left
E_Y             EQU 6           ; dw  world y
E_VY            EQU 8           ; dw  vertical speed (whole pixels)
E_SPEED         EQU 10          ; dw  horizontal speed (8.8)
E_TIMER         EQU 12          ; db  flat timer
E_GRACE         EQU 13          ; db  kick grace
E_SIZE          EQU 14

ES_NONE         EQU 0           ; slot empty / removed
ES_WAIT         EQU 1           ; not yet near the screen
ES_WALK         EQU 2
ES_FLAT         EQU 3           ; stomped Goomba
ES_SHELL        EQU 4           ; stationary shell
ES_SLIDE        EQU 5           ; sliding shell

; =================================
; MODULE 12 - CONSTANTS
; =================================
MUSH_SPEED      EQU 0100h       ; 1.0  px/frame
MAX_MUSH        EQU 4
ENT_MUSHROOM    EQU 2

; =================================
; MODULE 15 - CONSTANTS
; =================================
DEATH_ENEMY     EQU 1           ; death with the hop (enemy / time)
DEATH_PIT       EQU 2           ; pit death: no hop
DEATH_FREEZE    EQU 8           ; frames Mario hangs in the air
DEATH_HOP       EQU 0F900h      ; -7.0: hop of about 48 pixels
DEATH_GRAVITY   EQU 0080h       ; 0.5: stronger gravity so the whole
DEATH_MAXFALL   EQU 0600h       ;      animation lasts about 1.5 s
DEATH_END_Y     EQU 208         ; Mario is below the screen
DYING_MIN       EQU 45          ; the death animation lasts at least 1.5 s
LIFELOST_FRAMES EQU 60          ; Life-lost screen: 2 s
WIN_SLIDE       EQU 3           ; pixels per frame down the pole (~1 s)
WIN_WALK_FRAMES EQU 30          ; walk to the castle door: 1 s

; Tile codes
TILE_SKY         EQU 0
TILE_GROUND      EQU 1
TILE_BRICK       EQU 2
TILE_Q_COIN      EQU 3
TILE_Q_MUSHROOM  EQU 4
TILE_EMPTY_BLOCK EQU 5
TILE_PIPE_TL     EQU 6
TILE_PIPE_TR     EQU 7
TILE_PIPE_BL     EQU 8
TILE_PIPE_BR     EQU 9
TILE_STAIR       EQU 10
TILE_COIN        EQU 11
TILE_FLAG        EQU 12
 
; Enemy types
ENEMY_GOOMBA    EQU 0
ENEMY_KOOPA     EQU 1


; =================================
; SPRITE FLAGS
; =================================
 
SPRITE_NORMAL       EQU 0
SPRITE_MIRROR       EQU 1       ; flip left <-> right (facing left)
SPRITE_BLINK        EQU 2       ; draw only on every second frame
SPRITE_HALF         EQU 4       ; draw every second pixel (half transparent)
 
SPRITE_WIDTH        EQU 16
SPRITE_HEIGHT       EQU 16
 
SUPER_SPRITE_WIDTH  EQU 16
SUPER_SPRITE_HEIGHT EQU 32
 
SPRITE_TRANSPARENT  EQU 0
SPRITE_SUPER        EQU 8       ; sprite is 16 x 32 instead of 16 x 16
 
; =================================
; MAIN PROGRAM
; =================================
 
start:
    call ResetMap               ; working_map = copy of original_map
 
    call AllocateFrameBuffer
    jc exit_program             ; not enough memory -> quit
 
    mov ax, 0013h               ; AH=00 (set video mode), AL=13h (320x200, 256 colours)
    int 10h                     ; BIOS video interrupt
 
    mov ax, 0A000h              ; video memory ka segment
    mov es, ax                  ; ES = video memory (Phase 1 tests draw directly on screen)
 
    ; call Phase1Tests          ; <- remove the ';' to replay the Phase 1 test screens
 
    ; ---------------------------------
    ; From here on EVERYTHING is drawn into the frame buffer.
    ; ES = frame buffer, so PutPixel / FillRect / ClearScreen / DrawSprite
    ; automatically draw there. ShowFrame copies it to the screen.
    ; ---------------------------------
    mov ax, [frame_buffer_segment]
    mov es, ax
 
    ; --- Module 4-6 test screens: remove the ';' to show them first ---
    ; call SpriteGalleryDemo      ; Module 4: every sprite, mirrored, half-transparent
    ; call ClippingDemo           ; Module 4: sprites partly off-screen on all 4 sides
    ; call MovingSpriteDemo       ; Module 5: moving + blinking sprites, no flicker
    ; call CameraDemo             ; Module 6: scrolling level, arrows move Mario

    call GameMain               ; Modules 7-15: the complete game
 
    jmp exit_program

; ---------------------------------------------------------------
; Name     : exit_program
; Purpose  : Text mode and exit to DOS (INT 21h AH = 4Ch)
; Inputs   : none
; Outputs  : does not return
; Registers changed: -
; ---------------------------------------------------------------
exit_program:
    mov ax, 0003h
    int 10h
 
    mov ax, 4C00h
    int 21h

; =================================
; PHASE 1 TEST SCREENS (unchanged, draw directly to video memory)
; ES must be A000h when this is called
; =================================

; ---------------------------------------------------------------
; Name     : Phase1Tests
; Purpose  : Phase 1 test screens: colours, PutPixel, FillRect, DrawTile, map windows, GetTile, ResetMap
; Inputs   : ES = A000h
; Outputs  : drawn on screen
; Registers changed: none (all saved)
; ---------------------------------------------------------------
Phase1Tests:
    push ax
    push bx
    push cx
    push si
    ; ---------------------------------
    ; SCREEN 1: COLOUR TEST
    ; ---------------------------------
 
    mov ax, COLOR_DARKGRAY
    push ax                     ; colour
    call ClearScreen
 
    ; 4 pixels ko 4 corners/centre mein
    mov ax, 0
    push ax                     ; x = 0
    push ax                     ; y = 0
    mov ax, COLOR_RED
    push ax                     ; colour = red
    call PutPixel
 
    mov ax, 319
    push ax                     ; x = 319
    mov ax, 0
    push ax                     ; y = 0
    mov ax, COLOR_GREEN
    push ax                     ; colour = green
    call PutPixel
 
    mov ax, 0
    push ax                     ; x = 0
    mov ax, 199
    push ax                     ; y = 199
    mov ax, COLOR_YELLOW
    push ax                     ; colour = yellow
    call PutPixel
 
    mov ax, 160
    push ax                     ; x = 160
    mov ax, 100
    push ax                     ; y = 100
    mov ax, COLOR_WHITE
    push ax                     ; colour = white
    call PutPixel
 
    ; Test DrawTile: ground tile at column 2, row 3
    mov ax, 2
    push ax                     ; column = 2
    mov ax, 3
    push ax                     ; row = 3
    mov ax, TILE_GROUND
    push ax                     ; tile code = ground
    call DrawTile
 
    ; Test FillRect: green rectangle
    mov ax, 50
    push ax                     ; x = 50
    mov ax, 50
    push ax                     ; y = 50
    mov ax, 100
    push ax                     ; width = 100
    mov ax, 40
    push ax                     ; height = 40
    mov ax, COLOR_GREEN
    push ax                     ; colour = green
    call FillRect
 
    ; Row of the 8 GAME colours (each box 40 pixels wide)
    mov si, game_colour_table   ; SI points to first colour
    mov bx, 0                   ; starting x position
    mov cx, 8                   ; 8 game colours
 
game_colour_loop:
    mov ax, bx
    push ax                     ; x
    mov ax, 100
    push ax                     ; y
    mov ax, 40
    push ax                     ; width
    mov ax, 30
    push ax                     ; height
    xor ax, ax
    mov al, [si]                ; current colour from table
    push ax                     ; colour
    call FillRect
 
    add bx, 40                  ; next box 40 pixels to the right
    inc si                      ; next colour in table
    loop game_colour_loop
 
    ; Row of all 16 VGA colours (each box 20 pixels wide)
    mov si, color_table
    mov bx, 0
    mov cx, 16
 
vga_colour_loop:
    mov ax, bx
    push ax                     ; x
    mov ax, 140
    push ax                     ; y
    mov ax, 20
    push ax                     ; width
    mov ax, 30
    push ax                     ; height
    xor ax, ax
    mov al, [si]
    push ax                     ; colour
    call FillRect
 
    add bx, 20
    inc si
    loop vga_colour_loop
 
    call WaitKey
 
    ; ---------------------------------
    ; SCREEN 2: MAP WINDOW, columns 0-19
    ; ---------------------------------
 
    mov ax, COLOR_BLACK
    push ax
    call ClearScreen
 
    mov ax, 0
    push ax                     ; starting column = 0
    call DrawMap
    call WaitKey
    ; ---------------------------------
    ; SCREEN 3: MAP WINDOW, columns 20-39
    ; ---------------------------------
 
    mov ax, 20
    push ax                     ; starting column = 20
    call DrawMap
    call WaitKey
 
    ; ---------------------------------
    ; SCREEN 4: MAP WINDOW, columns 40-59 + GETTILE TEST
    ; ---------------------------------
 
    mov ax, 40
    push ax                     ; starting column = 40
    call DrawMap
 
    ; GetTile test 1: pixel (48,160) should be GROUND
    mov ax, 48
    push ax                     ; px
    mov ax, 160
    push ax                     ; py
    call GetTile
 
    mov cx, COLOR_GREEN         ; assume pass
    cmp al, TILE_GROUND
    je gettile_test1_show
    mov cx, COLOR_RED           ; failed
 
gettile_test1_show:
    mov ax, 0
    push ax                     ; x = 0
    push ax                     ; y = 0
    mov ax, 16
    push ax                     ; width
    push ax                     ; height
    push cx                     ; colour
    call FillRect
 
    ; GetTile test 2: pixel (912,100) is beyond the screen, should be FLAG
    mov ax, 912
    push ax                     ; px
    mov ax, 100
    push ax                     ; py
    call GetTile
 
    mov cx, COLOR_GREEN         ; assume pass
    cmp al, TILE_FLAG
    je gettile_test2_show
    mov cx, COLOR_RED           ; failed
 
gettile_test2_show:
    mov ax, 20
    push ax                     ; x = 20
    mov ax, 0
    push ax                     ; y = 0
    mov ax, 16
    push ax                     ; width
    push ax                     ; height
    push cx                     ; colour
    call FillRect
 
    call WaitKey
 
    ; ---------------------------------
    ; SCREEN 5: CHANGE WORKING MAP (3 bricks in the air)
    ; ---------------------------------
 
    mov byte [working_map + MAP_WIDTH * 9 + 3], TILE_BRICK
    mov byte [working_map + MAP_WIDTH * 9 + 4], TILE_BRICK
    mov byte [working_map + MAP_WIDTH * 9 + 5], TILE_BRICK
 
    mov ax, 0
    push ax                     ; starting column = 0
    call DrawMap
    call WaitKey
 
    ; ---------------------------------
    ; SCREEN 6: ResetMap restores original, bricks disappear
    ; ---------------------------------
 
    call ResetMap
 
    mov ax, 0
    push ax                     ; starting column = 0
    call DrawMap
    call WaitKey
 
    pop si
    pop cx
    pop bx
    pop ax
    ret


; COLOUR & DEMO TABLES
game_colour_table:
    db COL_SKY, COL_GROUND, COL_BRICK, COL_PIPE
    db COL_HERO, COL_ENEMY, COL_TEXT, COL_HUD
 
color_table:
    db COLOR_BLACK, COLOR_BLUE, COLOR_GREEN, COLOR_CYAN
    db COLOR_RED, COLOR_MAGENTA, COLOR_BROWN, COLOR_LIGHTGRAY
    db COLOR_DARKGRAY, COLOR_LIGHTBLUE, COLOR_LIGHTGREEN, COLOR_LIGHTCYAN
    db COLOR_LIGHTRED, COLOR_PINK, COLOR_YELLOW, COLOR_WHITE

tile_colours:
    db COL_SKY          ; 0  TILE_SKY
    db COL_GROUND       ; 1  TILE_GROUND
    db COL_BRICK        ; 2  TILE_BRICK
    db COL_QBLOCK       ; 3  TILE_Q_COIN
    db COL_QBLOCK       ; 4  TILE_Q_MUSHROOM
    db COL_EMPTY        ; 5  TILE_EMPTY_BLOCK
    db COL_PIPE         ; 6  TILE_PIPE_TL
    db COL_PIPE         ; 7  TILE_PIPE_TR
    db COL_PIPE         ; 8  TILE_PIPE_BL
    db COL_PIPE         ; 9  TILE_PIPE_BR
    db COL_STAIR        ; 10 TILE_STAIR
    db COL_COIN         ; 11 TILE_COIN
    db COL_FLAG         ; 12 TILE_FLAG

frame_buffer_segment dw 0
camera_x        dw 0
demo_x          dw 0
last_tick       dw 0


; =================================
; PUT PIXEL
; =================================
; Parameters (push in this order): x, y, colour
; [bp+8] = x, [bp+6] = y, [bp+4] = colour
; Draws into ES:DI (frame buffer or video memory). No clipping here:
; callers (FillRect, DrawSprite) clip BEFORE calling it.
 
; ---------------------------------------------------------------
; Name     : PutPixel
; Purpose  : Writes one pixel at offset y*320 + x (shifts: y*256 + y*64)
; Inputs   : stack: x, y, colour; ES = target segment
; Outputs  : pixel written
; Registers changed: none
; ---------------------------------------------------------------
PutPixel:
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push di
 
    mov ax, [bp+6]       ; AX = y
    mov bx, ax           ; BX = y ki copy
    mov cl, 8
    shl ax, cl           ; AX = y * 256
    mov cl, 6
    shl bx, cl           ; BX = y * 64
    add ax, bx           ; AX = y * 320
    add ax, [bp+8]       ; AX = y * 320 + x
    mov di, ax           ; DI = pixel ka offset
    mov ax, [bp+4]       ; AX = colour
    mov [es:di], al      ; pixel likh do
 
    pop di
    pop cx
    pop bx
    pop ax
    pop bp
    ret 6                ; 3 parameters = 6 bytes clean
 
 
; =================================
; FILL RECT
; =================================
; Parameters (push in this order): x, y, width, height, colour
; [bp+12] = x, [bp+10] = y, [bp+8] = width, [bp+6] = height, [bp+4] = colour
; x and y are SIGNED. The rectangle is clipped to the screen, then each
; row is filled with one REP STOSB (much faster than PutPixel per pixel).
 
; ---------------------------------------------------------------
; Name     : FillRect
; Purpose  : Fills a rectangle, clipped to the screen, one REP STOSB per row
; Inputs   : stack: x, y, width, height, colour (x, y signed)
; Outputs  : rectangle drawn
; Registers changed: none
; ---------------------------------------------------------------
FillRect:
    push bp
    mov bp, sp
 
    push ax
    push bx
    push cx
    push dx
    push si
    push di
 
    mov si, [bp+12]      ; SI = left   (x)
    mov bx, si
    add bx, [bp+8]       ; BX = right  (x + width)
    mov dx, [bp+10]      ; DX = top    (y)
    mov di, dx
    add di, [bp+6]       ; DI = bottom (y + height)
 
    ; --- clip against the 4 screen edges ---
    cmp si, 0
    jge fill_left_ok
    xor si, si           ; left < 0 -> start at 0
fill_left_ok:
    cmp dx, 0
    jge fill_top_ok
    xor dx, dx           ; top < 0 -> start at 0
fill_top_ok:
    cmp bx, SCREEN_WIDTH
    jle fill_right_ok
    mov bx, SCREEN_WIDTH ; right > 320 -> stop at 320
fill_right_ok:
    cmp di, SCREEN_HEIGHT
    jle fill_bottom_ok
    mov di, SCREEN_HEIGHT ; bottom > 200 -> stop at 200
fill_bottom_ok:
 
    ; --- nothing left to draw? ---
    cmp si, bx
    jge fill_done
    cmp dx, di
    jge fill_done
 
    sub bx, si           ; BX = visible width
    sub di, dx           ; DI = visible height
    mov ax, dx           ; AX = first row (y)
    mov dx, di           ; DX = rows left to draw
 
    ; DI = y * 320 + x   (y*320 = y*256 + y*64)
    mov di, ax
    mov cl, 8
    shl ax, cl           ; y * 256
    mov cl, 6
    shl di, cl           ; y * 64
    add ax, di
    add ax, si           ; + x
    mov di, ax           ; DI = offset of the first pixel
 
    mov ax, [bp+4]       ; AL = colour
    cld
 
fill_row_loop:
    mov cx, bx           ; CX = pixels in this row
    push di              ; remember start of the row
    rep stosb            ; ES:DI = AL, CX times
    pop di
    add di, SCREEN_WIDTH ; next row
    dec dx
    jnz fill_row_loop
 
fill_done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 10               ; 5 parameters = 10 bytes

; =================================
; LEVEL MAP (60 columns x 12 rows)
; =================================
 
original_map:
    ; Row 0 - reserved for HUD
    times MAP_WIDTH db TILE_SKY

    ; Row 1
    times MAP_WIDTH db TILE_SKY

    ; Row 2 - top of the flag pole
    times 57 db TILE_SKY
    db TILE_FLAG
    times 2 db TILE_SKY

    ; Row 3 - flag pole
    times 57 db TILE_SKY
    db TILE_FLAG
    times 2 db TILE_SKY

    ; Row 4 - high coins (on the blocks / bricks), flag pole
    times 14 db TILE_SKY
    db TILE_COIN                                ; col 14
    db TILE_SKY
    db TILE_COIN                                ; col 16
    times 24 db TILE_SKY
    db TILE_COIN                                ; col 41
    times 15 db TILE_SKY
    db TILE_FLAG
    times 2 db TILE_SKY

    ; Row 5 - "?" coin block above the bricks, flag pole
    times 8 db TILE_SKY
    db TILE_Q_COIN                              ; col 8
    times 48 db TILE_SKY
    db TILE_FLAG
    times 2 db TILE_SKY

    ; Row 6 - block group, "?" blocks, bricks, top stair, flag pole
    times 13 db TILE_SKY
    db TILE_BRICK, TILE_Q_MUSHROOM, TILE_BRICK, TILE_Q_COIN, TILE_BRICK   ; cols 13-17
    times 8 db TILE_SKY
    db TILE_Q_COIN                              ; col 26
    times 11 db TILE_SKY
    db TILE_Q_MUSHROOM                          ; col 38
    db TILE_SKY
    db TILE_BRICK, TILE_BRICK, TILE_BRICK       ; cols 40-42
    times 10 db TILE_SKY
    db TILE_STAIR                               ; col 53
    times 3 db TILE_SKY
    db TILE_FLAG
    times 2 db TILE_SKY

    ; Row 7 - bricks, coins above pit 1, pipe 2 top, coins above pit 2, stairs
    times 8 db TILE_SKY
    db TILE_BRICK, TILE_BRICK, TILE_BRICK       ; cols 8-10
    times 11 db TILE_SKY
    db TILE_COIN, TILE_COIN, TILE_COIN          ; cols 22-24 (above pit 1)
    times 21 db TILE_SKY
    db TILE_PIPE_TL, TILE_PIPE_TR               ; cols 46-47
    db TILE_COIN, TILE_COIN                     ; cols 48-49 (above pit 2)
    times 2 db TILE_SKY
    db TILE_STAIR, TILE_STAIR                   ; cols 52-53
    times 3 db TILE_SKY
    db TILE_FLAG
    times 2 db TILE_SKY

    ; Row 8 - pipe 1 top, pipe 2 middle, stairs, flag pole (bottom)
    times 30 db TILE_SKY
    db TILE_PIPE_TL, TILE_PIPE_TR               ; cols 30-31
    times 14 db TILE_SKY
    db TILE_PIPE_BL, TILE_PIPE_BR               ; cols 46-47
    times 3 db TILE_SKY
    db TILE_STAIR, TILE_STAIR, TILE_STAIR       ; cols 51-53
    times 3 db TILE_SKY
    db TILE_FLAG
    times 2 db TILE_SKY

    ; Row 9 - coins under the bricks, pipe bottoms, stairs, pole base
    times 8 db TILE_SKY
    db TILE_COIN, TILE_COIN, TILE_COIN          ; cols 8-10
    times 19 db TILE_SKY
    db TILE_PIPE_BL, TILE_PIPE_BR               ; cols 30-31
    times 14 db TILE_SKY
    db TILE_PIPE_BL, TILE_PIPE_BR               ; cols 46-47
    times 2 db TILE_SKY
    db TILE_STAIR, TILE_STAIR, TILE_STAIR, TILE_STAIR   ; cols 50-53
    times 3 db TILE_SKY
    db TILE_STAIR                               ; col 57: base block of the pole
    times 2 db TILE_SKY

    ; Row 10 - ground with two pits
    times 22 db TILE_GROUND
    times 3 db TILE_SKY                         ; pit 1: cols 22-24
    times 23 db TILE_GROUND
    times 2 db TILE_SKY                         ; pit 2: cols 48-49
    times 10 db TILE_GROUND

    ; Row 11 - ground with the same pits
    times 22 db TILE_GROUND
    times 3 db TILE_SKY
    times 23 db TILE_GROUND
    times 2 db TILE_SKY
    times 10 db TILE_GROUND

; Safety check: assembler gives an error if the table is not exactly MAP_SIZE bytes
times (MAP_SIZE - ($ - original_map)) db 0
times (($ - original_map) - MAP_SIZE) db 0
 
; Working copy of the level (game isi ko change karta hai)
working_map:
    times MAP_SIZE db 0


; =================================
; RESET MAP
; =================================
; Copies original_map into working_map using REP MOVSB
 
; ---------------------------------------------------------------
; Name     : ResetMap
; Purpose  : Copies original_map into working_map with REP MOVSB
; Inputs   : none
; Outputs  : working_map restored
; Registers changed: none
; ---------------------------------------------------------------
ResetMap:
    push cx
    push si
    push di
    push es
 
    push ds
    pop es               ; ES = DS (movsb copies DS:SI -> ES:DI)
 
    mov si, original_map
    mov di, working_map
    mov cx, MAP_SIZE
 
    cld
    rep movsb
 
    pop es
    pop di
    pop si
    pop cx
    ret
 
 
; =================================
; DRAW TILE AT PIXEL POSITION
; =================================
; Parameters (push in this order): x, y, tile_code    (x, y in PIXELS, signed)
; [bp+8] = x, [bp+6] = y, [bp+4] = tile code
; Used by the scrolling map: x can be negative / beyond 320 (FillRect clips).
 
; ---------------------------------------------------------------
; Name     : DrawTileXY
; Purpose  : Draws one tile at a pixel position (clipped): coloured square, flag pole or coin
; Inputs   : stack: x, y, tile code
; Outputs  : tile drawn
; Registers changed: none
; ---------------------------------------------------------------
DrawTileXY:
    push bp
    mov bp, sp
 
    push ax
    push bx
    push cx
 
    mov bx, [bp+4]       ; BX = tile code
    cmp bx, TILE_FLAG
    jbe tilexy_code_ok
    mov bx, TILE_SKY     ; unknown tile code -> draw sky
 
tilexy_code_ok:
    cmp bx, TILE_FLAG
    je tilexy_flag
    cmp bx, TILE_COIN
    je tilexy_coin
    mov cl, [tile_colours + bx]   ; CL = colour of this tile
    mov ch, 0                     ; CX = colour
 
    push word [bp+8]     ; x
    push word [bp+6]     ; y
    mov ax, TILE_WIDTH
    push ax              ; width
    mov ax, TILE_HEIGHT
    push ax              ; height
    push cx              ; colour
    call FillRect
    jmp tilexy_done

tilexy_flag:                     ; flag pole: sky + thin pole in the middle
    push word [bp+8]
    push word [bp+6]
    push word TILE_WIDTH
    push word TILE_HEIGHT
    push word COL_SKY
    call FillRect
    mov ax, [bp+8]
    add ax, 6
    push ax
    push word [bp+6]
    push word 4
    push word TILE_HEIGHT
    push word COL_FLAG
    call FillRect
    jmp tilexy_done

tilexy_coin:                     ; coin: sky + coin sprite
    push word [bp+8]
    push word [bp+6]
    push word TILE_WIDTH
    push word TILE_HEIGHT
    push word COL_SKY
    call FillRect
    push word [bp+8]
    push word [bp+6]
    push word sprite_coin
    push word SPRITE_NORMAL
    call DrawSprite

tilexy_done:
    pop cx
    pop bx
    pop ax
    pop bp
    ret 6
 
 
; =================================
; DRAW TILE
; =================================
; Parameters (push in this order): column, row, tile_code
; [bp+8] = column, [bp+6] = row, [bp+4] = tile code
 
; ---------------------------------------------------------------
; Name     : DrawTile
; Purpose  : Draws one tile at a map column / row
; Inputs   : stack: column, row, tile code
; Outputs  : tile drawn
; Registers changed: none
; ---------------------------------------------------------------
DrawTile:
    push bp
    mov bp, sp
 
    push ax
    push cx
 
    ; X = column * 16
    mov ax, [bp+8]
    mov cl, 4
    shl ax, cl
    push ax              ; x
 
    ; Y = row * 16
    mov ax, [bp+6]
    shl ax, cl           ; CL is still 4
    push ax              ; y
 
    push word [bp+4]     ; tile code
    call DrawTileXY
 
    pop cx
    pop ax
    pop bp
    ret 6
 
 
; =================================
; DRAW MAP
; =================================
; Parameter: starting column of the map window (0 to 40)
; Draws 20 columns x 12 rows
 
; ---------------------------------------------------------------
; Name     : DrawMap
; Purpose  : Draws a 20-column window of working_map
; Inputs   : stack: first column (0..40)
; Outputs  : map drawn
; Registers changed: none
; ---------------------------------------------------------------
DrawMap:
    push bp
    mov bp, sp
 
    push ax
    push bx
    push cx
    push dx
    push si
 
    mov si, working_map
    mov ax, [bp+4]
 
    cmp ax, MAP_WIDTH - 20
    jbe drawmap_valid
    mov ax, MAP_WIDTH - 20
 
drawmap_valid:
    add si, ax
 
    xor bx, bx           ; BX = map row (start at 0)
 
map_row_loop:
    xor dx, dx           ; DX = screen column (start at 0)
    mov cx, 20           ; draw 20 columns
 
map_col_loop:
    push dx              ; column
    push bx              ; row
    xor ax, ax
    mov al, [si]         ; tile code from map
    push ax              ; tile code
    call DrawTile
 
    inc si
    inc dx
    loop map_col_loop
 
    add si, MAP_WIDTH - 20   ; skip the 40 tiles which are not in the window
 
    inc bx               ; next row
    cmp bx, MAP_HEIGHT
    jb map_row_loop
 
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 2


; =================================
; GET TILE
; =================================
; Parameters (push in this order): px, py   (pixel position in the whole level)
; [bp+6] = px, [bp+4] = py
; Returns tile code in AL (TILE_SKY if outside the map)
 
; ---------------------------------------------------------------
; Name     : GetTile
; Purpose  : Converts a level pixel position to a tile code (all collision uses this)
; Inputs   : stack: px, py
; Outputs  : AX = tile code (TILE_SKY outside the map)
; Registers changed: AX
; ---------------------------------------------------------------
GetTile:
    push bp
    mov bp, sp
 
    push bx
    push cx
    push dx
    push si
 
    mov ax, [bp+6]       ; AX = px
    mov dx, [bp+4]       ; DX = py
 
    mov cl, 4
    shr ax, cl           ; column = px / 16
    shr dx, cl           ; row = py / 16
 
    cmp ax, MAP_WIDTH    ; column outside map?
    jae gettile_invalid
    cmp dx, MAP_HEIGHT   ; row outside map?
    jae gettile_invalid
 
    mov cx, ax           ; save column in CX
    mov ax, dx           ; AX = row
    mov bx, MAP_WIDTH
    mul bx               ; AX = row * MAP_WIDTH
    add ax, cx           ; AX = row * MAP_WIDTH + column
 
    mov si, working_map
    add si, ax
    mov al, [si]         ; read the tile code
    xor ah, ah           ; AX = tile code
    jmp gettile_done
 
gettile_invalid:
    mov ax, TILE_SKY
 
gettile_done:
    pop si
    pop dx
    pop cx
    pop bx
    pop bp
    ret 4

; ---- variable ----
clock_ticks     dw 0            ; counts frames (used for blinking and animation)

sprite_mario_stand:
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,4,4,4,4,4,4,0,0,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,0,0,0,0
    db 0,0,0,6,6,6,12,12,12,6,12,0,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,6,12,12,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,12,6,12,0,0,0,0
    db 0,0,0,6,12,12,12,12,12,6,6,0,0,0,0,0
    db 0,0,0,0,4,4,1,1,1,4,4,0,0,0,0,0
    db 0,0,0,4,4,4,1,1,1,4,4,4,0,0,0,0
    db 0,0,0,4,4,4,1,1,1,1,4,4,0,0,0,0
    db 0,0,0,0,1,1,14,1,1,14,1,1,0,0,0,0
    db 0,0,0,0,1,1,1,1,1,1,1,1,0,0,0,0
    db 0,0,0,0,6,6,0,0,0,0,6,6,0,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

sprite_mario_run:
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,4,4,4,4,4,4,0,0,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,0,0,0,0
    db 0,0,0,6,6,6,12,12,12,6,12,0,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,6,12,12,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,12,6,12,0,0,0,0
    db 0,0,0,6,12,12,12,12,12,6,6,0,0,0,0,0
    db 0,0,0,0,4,4,1,1,1,4,4,0,0,0,0,0
    db 0,0,0,4,4,4,1,1,1,4,4,4,0,0,0,0
    db 0,0,0,0,4,4,1,1,1,1,4,4,0,0,0,0
    db 0,0,0,0,1,1,14,1,1,14,0,0,0,0,0,0
    db 0,0,0,1,1,1,1,1,1,1,6,6,0,0,0,0
    db 0,0,6,6,6,0,0,0,0,6,6,6,0,0,0,0
    db 0,6,6,6,0,0,0,0,6,6,6,0,0,0,0,0
    db 6,6,6,0,0,0,0,0,0,6,6,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

sprite_mario_jump:
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,4,4,4,4,4,4,0,0,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,0,0,0,0
    db 0,0,0,6,6,6,12,12,12,6,12,0,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,6,12,12,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,12,6,12,0,0,0,0
    db 0,0,0,6,12,12,12,12,12,6,6,0,0,0,0,0
    db 0,4,4,0,4,4,1,1,1,4,4,0,4,4,0,0
    db 4,4,4,4,4,4,1,1,1,4,4,4,4,4,4,0
    db 0,0,0,4,4,4,1,1,1,1,4,4,0,0,0,0
    db 0,0,0,0,1,1,14,1,1,14,1,1,0,0,0,0
    db 0,0,0,6,6,1,1,1,1,1,6,6,0,0,0,0
    db 0,0,6,6,6,0,0,0,0,6,6,6,0,0,0,0
    db 0,6,6,0,0,0,0,0,0,0,6,6,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

sprite_goomba_walk:
    db 0,0,0,6,6,6,6,6,6,6,6,0,0,0,0,0
    db 0,0,6,6,6,6,6,6,6,6,6,6,0,0,0,0
    db 0,6,6,6,6,6,6,6,6,6,6,6,6,0,0,0
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,0,0
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,0,0
    db 6,6,6,6,12,12,6,6,6,6,12,12,6,6,0,0
    db 6,6,6,6,12,12,6,6,6,6,12,12,6,6,0,0
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,0,0
    db 0,6,6,6,6,6,6,6,6,6,6,6,6,0,0,0
    db 0,0,6,6,6,6,6,6,6,6,6,6,0,0,0,0
    db 0,0,6,6,6,6,6,6,6,6,6,6,0,0,0,0
    db 0,6,6,6,6,6,6,6,6,6,6,6,6,0,0,0
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,0,0
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,0,0
    db 6,6,6,6,0,0,6,6,6,6,0,0,6,6,0,0
    db 6,6,6,0,0,0,0,6,6,0,0,0,0,6,0,0

sprite_goomba_flat:
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,6,6,6,6,6,6,6,6,6,0,0,0,0
    db 0,0,6,6,6,6,6,6,6,6,6,6,6,0,0,0
    db 0,6,6,6,6,6,6,6,6,6,6,6,6,6,0,0
    db 6,6,6,6,12,12,6,6,6,6,12,12,6,6,6,0
    db 6,6,6,6,12,12,6,6,6,6,12,12,6,6,6,0
    db 0,6,6,6,6,6,6,6,6,6,6,6,6,6,0,0
    db 0,0,6,6,6,6,6,6,6,6,6,6,6,0,0,0
    db 0,0,0,6,6,6,6,6,6,6,6,6,0,0,0,0
    db 0,0,0,0,6,6,6,6,6,6,6,0,0,0,0,0
    db 0,0,0,0,0,6,6,6,6,6,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

sprite_koopa_walk:
    db 0,0,0,0,6,6,6,6,6,6,0,0,0,0,0,0
    db 0,0,0,6,6,6,6,6,6,6,6,0,0,0,0,0
    db 0,0,6,6,6,6,6,6,6,6,6,6,0,0,0,0
    db 0,6,6,6,2,2,2,2,2,2,6,6,6,0,0,0
    db 0,6,6,2,2,2,2,2,2,2,2,6,6,0,0,0
    db 0,6,2,2,2,2,2,2,2,2,2,2,6,6,0,0
    db 0,6,2,2,2,2,2,2,2,2,2,2,6,6,0,0
    db 0,6,2,2,2,2,2,2,2,2,2,2,6,6,0,0
    db 0,6,6,2,2,2,2,2,2,2,2,6,6,0,0,0
    db 0,0,6,6,6,6,6,6,6,6,6,6,0,0,0,0
    db 0,0,0,6,6,6,6,6,6,6,6,0,0,0,0,0
    db 0,0,0,6,12,12,6,6,12,12,6,0,0,0,0,0
    db 0,0,0,6,12,12,6,6,12,12,6,0,0,0,0,0
    db 0,0,6,6,6,6,6,6,6,6,6,6,0,0,0,0
    db 0,0,6,6,0,0,0,0,0,0,6,6,0,0,0,0
    db 0,0,6,6,6,6,0,0,6,6,6,6,0,0,0,0

sprite_koopa_shell:
    db 0,0,0,0,6,6,6,6,6,6,0,0,0,0,0,0
    db 0,0,0,6,6,2,2,2,2,6,6,0,0,0,0,0
    db 0,0,6,6,2,2,2,2,2,2,6,6,0,0,0,0
    db 0,6,6,2,2,2,2,2,2,2,2,6,6,0,0,0
    db 0,6,2,2,2,2,2,2,2,2,2,2,6,0,0,0
    db 6,6,2,2,2,2,2,2,2,2,2,2,6,6,0,0
    db 6,6,2,2,6,6,2,2,6,6,2,2,6,6,0,0
    db 6,6,2,2,6,6,2,2,6,6,2,2,6,6,0,0
    db 6,6,2,2,2,2,2,2,2,2,2,2,6,6,0,0
    db 6,6,6,2,2,2,2,2,2,2,2,6,6,6,0,0
    db 0,6,6,6,2,2,2,2,2,2,6,6,6,0,0,0
    db 0,0,6,6,6,6,6,6,6,6,6,6,0,0,0,0
    db 0,0,0,6,6,6,6,6,6,6,6,0,0,0,0,0
    db 0,0,0,0,6,6,6,6,6,6,0,0,0,0,0,0
    db 0,0,0,0,0,6,6,6,6,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

sprite_mushroom:
    db 0,0,0,0,6,6,6,6,6,6,0,0,0,0,0,0
    db 0,0,0,6,6,6,6,6,6,6,6,0,0,0,0,0
    db 0,0,6,6,6,4,4,4,4,6,6,6,0,0,0,0
    db 0,6,6,6,4,4,4,4,4,4,6,6,6,0,0,0
    db 6,6,6,4,4,4,4,4,4,4,4,6,6,6,0,0
    db 6,6,4,4,4,4,4,4,4,4,4,4,6,6,0,0
    db 6,6,4,4,4,4,6,6,4,4,4,4,6,6,0,0
    db 6,6,4,4,4,4,6,6,4,4,4,4,6,6,0,0
    db 0,6,6,4,4,4,4,4,4,4,4,6,6,0,0,0
    db 0,0,6,6,6,6,6,6,6,6,6,6,0,0,0,0
    db 0,0,0,6,6,6,6,6,6,6,0,0,0,0,0,0
    db 0,0,0,6,6,6,6,6,6,6,0,0,0,0,0,0
    db 0,0,0,6,6,6,6,6,6,6,0,0,0,0,0,0
    db 0,0,0,0,6,6,6,6,6,6,0,0,0,0,0,0
    db 0,0,0,0,6,6,6,6,6,6,0,0,0,0,0,0
    db 0,0,0,0,0,6,6,6,6,0,0,0,0,0,0,0

sprite_coin:
    db 0,0,0,0,0,14,14,14,14,0,0,0,0,0,0,0
    db 0,0,0,0,14,14,14,14,14,14,0,0,0,0,0,0
    db 0,0,0,14,14,0,0,0,0,14,14,0,0,0,0,0
    db 0,0,14,14,0,0,0,0,0,0,14,14,0,0,0,0
    db 0,14,14,0,0,0,0,0,0,0,0,14,14,0,0,0
    db 0,14,14,0,0,0,0,0,0,0,0,14,14,0,0,0
    db 14,14,0,0,0,0,0,0,0,0,0,0,14,14,0,0
    db 14,14,0,0,0,0,0,0,0,0,0,0,14,14,0,0
    db 14,14,0,0,0,0,0,0,0,0,0,0,14,14,0,0
    db 14,14,0,0,0,0,0,0,0,0,0,0,14,14,0,0
    db 0,14,14,0,0,0,0,0,0,0,0,14,14,0,0,0
    db 0,14,14,0,0,0,0,0,0,0,0,14,14,0,0,0
    db 0,0,14,14,0,0,0,0,0,0,14,14,0,0,0,0
    db 0,0,0,14,14,0,0,0,0,14,14,0,0,0,0,0
    db 0,0,0,0,14,14,14,14,14,14,0,0,0,0,0,0
    db 0,0,0,0,0,14,14,14,14,0,0,0,0,0,0,0

sprite_super_stand:
    db 0,0,0,0,0,4,4,4,4,4,4,0,0,0,0,0
    db 0,0,0,0,0,4,4,4,4,4,4,0,0,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,0,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,0,0,0,0
    db 0,0,0,6,6,6,12,12,12,6,12,0,0,0,0,0
    db 0,0,0,6,6,6,12,12,12,6,12,0,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,6,12,12,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,6,12,12,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,12,6,12,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,12,6,12,0,0,0,0
    db 0,0,0,6,12,12,12,12,12,6,6,0,0,0,0,0
    db 0,0,0,6,12,12,12,12,12,6,6,0,0,0,0,0
    db 0,0,0,0,4,4,1,1,1,4,4,0,0,0,0,0
    db 0,0,0,0,4,4,1,1,1,4,4,0,0,0,0,0
    db 0,0,0,0,4,4,1,1,1,4,4,0,0,0,0,0
    db 0,0,0,4,4,4,1,1,1,4,4,4,0,0,0,0
    db 0,0,0,4,4,4,1,1,1,4,4,4,0,0,0,0
    db 0,0,0,4,4,4,1,1,1,1,4,4,0,0,0,0
    db 0,0,0,4,4,4,1,1,1,1,4,4,0,0,0,0
    db 0,0,0,4,4,4,1,1,1,1,4,4,0,0,0,0
    db 0,0,0,0,1,1,14,1,1,14,1,1,0,0,0,0
    db 0,0,0,0,1,1,14,1,1,14,1,1,0,0,0,0
    db 0,0,0,0,1,1,1,1,1,1,1,1,0,0,0,0
    db 0,0,0,0,1,1,1,1,1,1,1,1,0,0,0,0
    db 0,0,0,0,1,1,1,1,1,1,1,1,0,0,0,0
    db 0,0,0,0,6,6,0,0,0,0,6,6,0,0,0,0
    db 0,0,0,0,6,6,0,0,0,0,6,6,0,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0

sprite_super_run:
    db 0,0,0,0,0,4,4,4,4,4,4,0,0,0,0,0
    db 0,0,0,0,0,4,4,4,4,4,4,0,0,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,0,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,0,0,0,0
    db 0,0,0,6,6,6,12,12,12,6,12,0,0,0,0,0
    db 0,0,0,6,6,6,12,12,12,6,12,0,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,6,12,12,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,6,12,12,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,12,6,12,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,12,6,12,0,0,0,0
    db 0,0,0,6,12,12,12,12,12,6,6,0,0,0,0,0
    db 0,0,0,6,12,12,12,12,12,6,6,0,0,0,0,0
    db 0,0,0,0,4,4,1,1,1,4,4,0,0,0,0,0
    db 0,0,0,0,4,4,1,1,1,4,4,0,0,0,0,0
    db 0,0,0,0,4,4,1,1,1,4,4,0,0,0,0,0
    db 0,0,0,4,4,4,1,1,1,4,4,4,0,0,0,0
    db 0,0,0,4,4,4,1,1,1,4,4,4,0,0,0,0
    db 0,0,0,0,4,4,1,1,1,1,4,4,0,0,0,0
    db 0,0,0,0,4,4,1,1,1,1,4,4,0,0,0,0
    db 0,0,0,0,4,4,1,1,1,1,4,4,0,0,0,0
    db 0,0,0,0,1,1,14,1,1,14,0,0,0,0,0,0
    db 0,0,0,0,1,1,14,1,1,14,0,0,0,0,0,0
    db 0,0,0,1,1,1,1,1,1,1,6,6,0,0,0,0
    db 0,0,0,1,1,1,1,1,1,1,6,6,0,0,0,0
    db 0,0,0,1,1,1,1,1,1,1,6,6,0,0,0,0
    db 0,0,6,6,6,0,0,0,0,6,6,6,0,0,0,0
    db 0,0,6,6,6,0,0,0,0,6,6,6,0,0,0,0
    db 0,6,6,6,0,0,0,0,6,6,6,0,0,0,0,0
    db 0,6,6,6,0,0,0,0,6,6,6,0,0,0,0,0
    db 0,6,6,6,0,0,0,0,6,6,6,0,0,0,0,0
    db 6,6,6,0,0,0,0,0,0,6,6,0,0,0,0,0
    db 6,6,6,0,0,0,0,0,0,6,6,0,0,0,0,0

sprite_super_jump:
    db 0,0,0,0,0,4,4,4,4,4,4,0,0,0,0,0
    db 0,0,0,0,0,4,4,4,4,4,4,0,0,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,0,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,0,0,0,0
    db 0,0,0,6,6,6,12,12,12,6,12,0,0,0,0,0
    db 0,0,0,6,6,6,12,12,12,6,12,0,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,6,12,12,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,6,12,12,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,12,6,12,0,0,0,0
    db 0,0,6,12,6,12,12,12,12,12,6,12,0,0,0,0
    db 0,0,0,6,12,12,12,12,12,6,6,0,0,0,0,0
    db 0,0,0,6,12,12,12,12,12,6,6,0,0,0,0,0
    db 0,4,4,0,4,4,1,1,1,4,4,0,4,4,0,0
    db 0,4,4,0,4,4,1,1,1,4,4,0,4,4,0,0
    db 0,4,4,0,4,4,1,1,1,4,4,0,4,4,0,0
    db 4,4,4,4,4,4,1,1,1,4,4,4,4,4,4,0
    db 4,4,4,4,4,4,1,1,1,4,4,4,4,4,4,0
    db 0,0,0,4,4,4,1,1,1,1,4,4,0,0,0,0
    db 0,0,0,4,4,4,1,1,1,1,4,4,0,0,0,0
    db 0,0,0,4,4,4,1,1,1,1,4,4,0,0,0,0
    db 0,0,0,0,1,1,14,1,1,14,1,1,0,0,0,0
    db 0,0,0,0,1,1,14,1,1,14,1,1,0,0,0,0
    db 0,0,0,6,6,1,1,1,1,1,6,6,0,0,0,0
    db 0,0,0,6,6,1,1,1,1,1,6,6,0,0,0,0
    db 0,0,0,6,6,1,1,1,1,1,6,6,0,0,0,0
    db 0,0,6,6,6,0,0,0,0,6,6,6,0,0,0,0
    db 0,0,6,6,6,0,0,0,0,6,6,6,0,0,0,0
    db 0,6,6,0,0,0,0,0,0,0,6,6,0,0,0,0
    db 0,6,6,0,0,0,0,0,0,0,6,6,0,0,0,0
    db 0,6,6,0,0,0,0,0,0,0,6,6,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

; ---------------------------------------------------------------
; Name     : DrawSprite
; Purpose  : Draws a 16x16 or 16x32 sprite; colour 0 transparent;
;            mirror, blink, half-transparent; clipped at all edges
; Inputs   : stack: x, y, sprite address, flags
; Outputs  : sprite drawn into ES
; Registers changed: none
; ---------------------------------------------------------------
DrawSprite:
    push bp
    mov bp, sp

    push ax
    push bx
    push cx
    push dx
    push si
    push di

    sub sp, 14

    ; Store parameters in local variables
    mov ax, [bp+10]
    mov [bp-14], ax         ; sprite x

    mov ax, [bp+8]
    mov [bp-16], ax         ; sprite y

    mov ax, [bp+6]
    mov [bp-18], ax         ; sprite address

    mov ax, [bp+4]
    mov [bp-20], ax         ; sprite flags

    mov word [bp-22], 0     ; row = 0

    ; BLINK: draw only on every second frame
    test word [bp-20], SPRITE_BLINK
    jz sprite_row_start

    test word [clock_ticks], 1
    jz sprite_done

sprite_row_start:

    ; Check sprite height (16 or 32 rows)
    test word [bp-20], SPRITE_SUPER
    jz sprite_small_height

    cmp word [bp-22], SUPER_SPRITE_HEIGHT
    jae sprite_done
    jmp sprite_height_checked

sprite_small_height:
    cmp word [bp-22], SPRITE_HEIGHT
    jae sprite_done

sprite_height_checked:

    mov word [bp-24], 0     ; column = 0

sprite_column_loop:

    cmp word [bp-24], SPRITE_WIDTH
    jae sprite_next_row

    ; HALF: skip alternate pixels (checkerboard)
    test word [bp-20], SPRITE_HALF
    jz sprite_find_pixel

    mov ax, [bp-22]
    add ax, [bp-24]
    test al, 1
    jnz sprite_next_pixel

sprite_find_pixel:

    ; Calculate source column
    mov ax, [bp-24]

    ; MIRROR: reverse source column (15 - column)
    test word [bp-20], SPRITE_MIRROR
    jz sprite_source_ready

    mov bx, 15
    sub bx, ax
    mov ax, bx

sprite_source_ready:

    ; Address = sprite + row*16 + column
    mov bx, [bp-22]
    mov cl, 4
    shl bx, cl
    add bx, ax
    add bx, [bp-18]

    mov si, bx
    mov al, [si]

    ; Skip transparent pixels
    cmp al, SPRITE_TRANSPARENT
    je sprite_next_pixel

    mov [bp-26], al         ; save pixel colour

    ; Calculate screen X
    mov ax, [bp-14]
    add ax, [bp-24]

    cmp ax, 0
    jl sprite_next_pixel

    cmp ax, SCREEN_WIDTH
    jge sprite_next_pixel

    mov di, ax              ; save screen X

    ; Calculate screen Y
    mov ax, [bp-16]
    add ax, [bp-22]

    cmp ax, 0
    jl sprite_next_pixel

    cmp ax, SCREEN_HEIGHT
    jge sprite_next_pixel

    ; Draw pixel using PutPixel
    push di                 ; x
    push ax                 ; y

    xor ax, ax
    mov al, [bp-26]
    push ax                 ; colour

    call PutPixel

sprite_next_pixel:

    inc word [bp-24]
    jmp sprite_column_loop

sprite_next_row:

    inc word [bp-22]
    jmp sprite_row_start

sprite_done:

    add sp, 14

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp

    ret 8

; ---------------------------------------------------------------
; Name     : DrawSpriteTable
; Purpose  : Draws a list of sprites (x, y, address, flags per entry)
; Inputs   : stack: table address, count
; Outputs  : sprites drawn
; Registers changed: none
; ---------------------------------------------------------------
DrawSpriteTable:
    push bp
    mov bp, sp

    push cx
    push si

    mov si, [bp+6]
    mov cx, [bp+4]

sprite_table_loop:
    push word [si]              ; x
    push word [si+2]            ; y
    push word [si+4]            ; sprite address
    push word [si+6]            ; flags
    call DrawSprite
    add si, 8                   ; next entry
    loop sprite_table_loop

    pop si
    pop cx
    pop bp
    ret 4

; Each entry = 4 words: x, y, sprite address, flags  (8 bytes)
gallery_table:
    ; Row 1 - small sprites, facing right
    dw   8,   8, sprite_mario_stand, SPRITE_NORMAL
    dw  32,   8, sprite_mario_run,   SPRITE_NORMAL
    dw  56,   8, sprite_mario_jump,  SPRITE_NORMAL
    dw  80,   8, sprite_goomba_walk, SPRITE_NORMAL
    dw 104,   8, sprite_goomba_flat, SPRITE_NORMAL
    dw 128,   8, sprite_koopa_walk,  SPRITE_NORMAL
    dw 152,   8, sprite_koopa_shell, SPRITE_NORMAL
    dw 176,   8, sprite_mushroom,    SPRITE_NORMAL
    dw 200,   8, sprite_coin,        SPRITE_NORMAL

    ; Row 2 - the same sprites MIRRORED (facing left)
    dw   8,  32, sprite_mario_stand, SPRITE_MIRROR
    dw  32,  32, sprite_mario_run,   SPRITE_MIRROR
    dw  56,  32, sprite_mario_jump,  SPRITE_MIRROR
    dw  80,  32, sprite_goomba_walk, SPRITE_MIRROR
    dw 104,  32, sprite_goomba_flat, SPRITE_MIRROR
    dw 128,  32, sprite_koopa_walk,  SPRITE_MIRROR
    dw 152,  32, sprite_koopa_shell, SPRITE_MIRROR
    dw 176,  32, sprite_mushroom,    SPRITE_MIRROR
    dw 200,  32, sprite_coin,        SPRITE_MIRROR

    ; Row 3 - Super Mario 16 x 32: stand, run, jump (right) and mirrored
    dw   8,  60, sprite_super_stand, SPRITE_SUPER
    dw  32,  60, sprite_super_run,   SPRITE_SUPER
    dw  56,  60, sprite_super_jump,  SPRITE_SUPER
    dw 104,  60, sprite_super_stand, SPRITE_SUPER | SPRITE_MIRROR
    dw 128,  60, sprite_super_run,   SPRITE_SUPER | SPRITE_MIRROR
    dw 152,  60, sprite_super_jump,  SPRITE_SUPER | SPRITE_MIRROR

    ; Row 4 - HALF transparent (on the dark strip)
    dw   8, 108, sprite_mario_stand, SPRITE_HALF
    dw  32, 108, sprite_mushroom,    SPRITE_HALF
    dw  64, 104, sprite_super_stand, SPRITE_SUPER | SPRITE_HALF
gallery_end:

GALLERY_COUNT EQU (gallery_end - gallery_table) / 8

clip_table:
    ; left edge
    dw  -8,  60, sprite_mario_stand, SPRITE_NORMAL
    dw -12,  90, sprite_goomba_walk, SPRITE_NORMAL
    dw -10, 120, sprite_super_stand, SPRITE_SUPER
    ; right edge
    dw 312,  60, sprite_mario_stand, SPRITE_MIRROR
    dw 308,  90, sprite_koopa_walk,  SPRITE_MIRROR
    dw 310, 120, sprite_super_run,   SPRITE_SUPER | SPRITE_MIRROR
    ; top edge
    dw  60,  -8, sprite_mushroom,    SPRITE_NORMAL
    dw 110, -12, sprite_coin,        SPRITE_NORMAL
    dw 160, -16, sprite_super_stand, SPRITE_SUPER
    ; bottom edge
    dw  60, 192, sprite_goomba_walk, SPRITE_NORMAL
    dw 110, 196, sprite_koopa_shell, SPRITE_NORMAL
    dw 160, 184, sprite_super_jump,  SPRITE_SUPER
    ; four corners
    dw  -8,  -8, sprite_mario_run,   SPRITE_NORMAL
    dw 312,  -8, sprite_mario_jump,  SPRITE_MIRROR
    dw  -8, 192, sprite_koopa_shell, SPRITE_NORMAL
    dw 312, 192, sprite_coin,        SPRITE_NORMAL
    ; completely outside the screen: nothing may be drawn
    dw -16,  40, sprite_mario_stand, SPRITE_NORMAL
    dw 320,  40, sprite_mario_stand, SPRITE_NORMAL
    dw 200, -16, sprite_mario_stand, SPRITE_NORMAL
    dw 240, 200, sprite_mario_stand, SPRITE_NORMAL
    dw -300, -300, sprite_super_stand, SPRITE_SUPER
    dw 500, 500, sprite_super_stand, SPRITE_SUPER
clip_end:

CLIP_COUNT EQU (clip_end - clip_table) / 8

; ---------------------------------------------------------------
; Name     : SpriteGalleryDemo
; Purpose  : Module 4 test: every sprite normal, mirrored, Super and
;            half-transparent
; Inputs   : ES = target segment (frame buffer)
; Outputs  : frame shown, waits for a key
; Registers changed: none (all saved)
; ---------------------------------------------------------------
SpriteGalleryDemo:
    push ax
    mov ax, COL_SKY
    push ax
    call ClearScreen

    ; dark strip behind the half-transparent sprites
    mov ax, 0
    push ax                     ; x
    mov ax, 100
    push ax                     ; y
    mov ax, 120
    push ax                     ; width
    mov ax, 40
    push ax                     ; height
    mov ax, COLOR_DARKGRAY
    push ax                     ; colour
    call FillRect

    mov ax, gallery_table
    push ax                     ; address of the table
    mov ax, GALLERY_COUNT
    push ax                     ; number of sprites in the table
    call DrawSpriteTable

    call ShowFrame
    call WaitKey
    pop ax
    ret

; ---------------------------------------------------------------
; Name     : ClippingDemo
; Purpose  : Module 4 test: sprites partly / fully outside all four
;            screen edges (nothing may wrap around)
; Inputs   : ES = target segment (frame buffer)
; Outputs  : frame shown, waits for a key
; Registers changed: none (all saved)
; ---------------------------------------------------------------
ClippingDemo:
    push ax
    mov ax, COL_SKY
    push ax
    call ClearScreen

    mov ax, clip_table
    push ax
    mov ax, CLIP_COUNT
    push ax
    call DrawSpriteTable

    call ShowFrame
    call WaitKey
    pop ax
    ret

; ---------------------------------------------------------------
; Name     : MovingSpriteDemo
; Purpose  : Module 5 test: moving and blinking sprites with no flicker
; Inputs   : ES = frame buffer
; Outputs  : runs until a key is pressed
; Registers changed: none (all saved)
; ---------------------------------------------------------------
MovingSpriteDemo:
    push ax
    push cx
    mov word [demo_x], -SPRITE_WIDTH
 
moving_loop:
    call ReadKey
    cmp al, 0
    je moving_no_key
    pop cx
    pop ax
    ret                         ; any key -> leave the demo
moving_no_key:
 
    ; 1. clear the frame buffer
    mov ax, COL_SKY
    push ax
    call ClearScreen
 
    ; ground strip
    xor ax, ax
    push ax                     ; x = 0
    mov ax, 160
    push ax                     ; y = 160
    mov ax, SCREEN_WIDTH
    push ax                     ; width
    mov ax, 40
    push ax                     ; height
    mov ax, COL_GROUND
    push ax                     ; colour
    call FillRect
 
    ; 2. draw everything
    ; Mario running to the right (run / stand alternate every frame)
    push word [demo_x]          ; x
    mov ax, 144
    push ax                     ; y
    mov ax, sprite_mario_stand
    test word [clock_ticks], 1
    jz moving_mario_chosen
    mov ax, sprite_mario_run
moving_mario_chosen:
    push ax                     ; sprite address
    mov ax, SPRITE_NORMAL
    push ax                     ; flags
    call DrawSprite
 
    ; Goomba walking to the left, mirrored every 4th frame (little animation)
    mov ax, 304
    sub ax, [demo_x]            ; x goes 320 -> -16 while Mario goes -16 -> 320
    push ax
    mov ax, 144
    push ax
    mov ax, sprite_goomba_walk
    push ax
    mov ax, [clock_ticks]
    mov cl, 2
    shr ax, cl
    and ax, 1                   ; 0 or 1 = SPRITE_NORMAL or SPRITE_MIRROR
    push ax
    call DrawSprite
 
    ; BLINKING super Mario (visible only on every second frame)
    mov ax, 150
    push ax
    mov ax, 128
    push ax
    mov ax, sprite_super_stand
    push ax
    mov ax, SPRITE_SUPER | SPRITE_BLINK
    push ax
    call DrawSprite
 
    ; BLINKING small Mario jumping, up in the air
    mov ax, 210
    push ax
    mov ax, 80
    push ax
    mov ax, sprite_mario_jump
    push ax
    mov ax, SPRITE_BLINK
    push ax
    call DrawSprite
 
    ; HALF-transparent super Mario (checkerboard of pixels)
    mov ax, 90
    push ax
    mov ax, 128
    push ax
    mov ax, sprite_super_stand
    push ax
    mov ax, SPRITE_SUPER | SPRITE_HALF
    push ax
    call DrawSprite
 
    ; HALF-transparent mushroom
    mov ax, 40
    push ax
    mov ax, 100
    push ax
    mov ax, sprite_mushroom
    push ax
    mov ax, SPRITE_HALF
    push ax
    call DrawSprite
 
    ; 3. wait for the timer tick, then copy the frame to the screen
    call WaitTick
    call ShowFrame
    inc word [clock_ticks]      ; frame counter (blink uses this)
 
    ; move Mario, wrap around at the right edge
    add word [demo_x], MOVE_SPEED
    cmp word [demo_x], SCREEN_WIDTH
    jge moving_wrap
    jmp moving_loop
moving_wrap:
    mov word [demo_x], -SPRITE_WIDTH
    jmp moving_loop


; =================================
; ALLOCATE FRAME BUFFER
; =================================
; Gets 64000 bytes (4000 paragraphs) from DOS for the off-screen buffer.
; Returns CF = 1 if it failed.
 
; ---------------------------------------------------------------
; Name     : AllocateFrameBuffer
; Purpose  : Shrinks the .COM block to 64 KB and gets 64000 bytes from DOS for the frame buffer
; Inputs   : none
; Outputs  : [frame_buffer_segment], CF = 1 on failure
; Registers changed: flags
; ---------------------------------------------------------------
AllocateFrameBuffer:
    push ax
    push bx
    push es
 
    mov ax, cs
    mov es, ax
    mov bx, 1000h
    mov ah, 4Ah
    int 21h
    jc allocate_failed
 
    ; Allocate 64000 bytes for frame buffer
    mov bx, FRAME_BUFFER_PARAS
    mov ah, 48h
    int 21h
    jc allocate_failed
 
    ; Save allocated segment
    mov [frame_buffer_segment], ax
    clc
    jmp allocate_done
 
allocate_failed:
    stc
 
allocate_done:
    pop es
    pop bx
    pop ax
    ret
 
 
; =================================
; CLEAR SCREEN / CLEAR FRAME BUFFER
; =================================
; Parameter: colour
; Fills all 64000 bytes of the segment in ES with that colour using
; REP STOSW (2 pixels per store = 32000 stores).
 
; ---------------------------------------------------------------
; Name     : ClearScreen
; Purpose  : Fills the whole 64000-byte segment in ES with one REP STOSW
; Inputs   : stack: colour
; Outputs  : segment cleared
; Registers changed: none
; ---------------------------------------------------------------
ClearScreen:
    push bp
    mov bp, sp
    push ax
    push cx
    push di
 
    mov ax, [bp+4]                          ; AL = colour
    mov ah, al                              ; AX = colour,colour (2 pixels)
    xor di, di                              ; start of the segment
    mov cx, (SCREEN_WIDTH * SCREEN_HEIGHT) / 2   ; 32000 words
    cld                                     ; forward direction
    rep stosw                               ; store AX at ES:DI, CX times
 
    pop di
    pop cx
    pop ax
    pop bp
    ret 2
 
 
; =================================
; SHOW FRAME
; =================================
; Copies the whole frame buffer to video memory with ONE REP MOVSW.
; DS:SI = frame buffer (source), ES:DI = A000:0000 (destination).
; ES is restored afterwards, so it still points to the frame buffer.
 
; ---------------------------------------------------------------
; Name     : ShowFrame
; Purpose  : Copies the frame buffer to A000h with one REP MOVSW
; Inputs   : [frame_buffer_segment]
; Outputs  : screen updated
; Registers changed: none
; ---------------------------------------------------------------
ShowFrame:
    push ax
    push cx
    push si
    push di
    push ds
    push es
 
    mov ax, [frame_buffer_segment]   ; read this BEFORE we change DS
    mov ds, ax                       ; DS = frame buffer
    mov ax, 0A000h
    mov es, ax                       ; ES = video memory
    xor si, si
    xor di, di
    mov cx, (SCREEN_WIDTH * SCREEN_HEIGHT) / 2   ; 32000 words
    cld
    rep movsw                        ; copy DS:SI -> ES:DI, CX words
 
    pop es
    pop ds
    pop di
    pop si
    pop cx
    pop ax
    ret


; =================================
; DEMO HELPERS (WaitTick, WaitKey, ReadKey)
; =================================
WaitTick:
    push ax
    push cx
    push dx
wait_tick_loop:
    mov ah, 00h
    int 1Ah
    cmp dx, [last_tick]
    je wait_tick_loop
    mov [last_tick], dx
    pop dx
    pop cx
    pop ax
    ret

WaitKey:
    mov ah, 08h
    int 21h
    ret

ReadKey:
    push bx
    xor bx, bx
read_key_loop:
    mov ah, 01h
    int 16h
    jz read_key_done
    mov ah, 00h
    int 16h
    mov bl, ah
    jmp read_key_loop
read_key_done:
    mov al, bl
    pop bx
    ret


; =================================
; DRAW MAP SCROLLED  (Module 6)
; =================================
DrawMapScrolled:
    push bp
    mov bp, sp
 
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    sub sp, 2                   ; local variable [bp-14]
 
    mov ax, [bp+4]              ; AX = camera_x
    cmp ax, CAMERA_MAX
    jbe scroll_camera_ok
    mov ax, CAMERA_MAX          ; never scroll past the end of the level
scroll_camera_ok:
    mov bx, ax
    and bx, 15                  ; BX = camera_x mod 16  (pixel offset)
    mov cl, 4
    shr ax, cl                  ; AX = camera_x / 16    (first map column)
    mov si, working_map
    add si, ax                  ; SI -> tile (row 0, first column)
 
    mov word [bp-14], 20        ; 20 columns ...
    cmp bx, 0
    je scroll_cols_ready
    mov word [bp-14], 21        ; ... or 21 when the first tile is cut off
scroll_cols_ready:
 
    xor dx, dx                  ; DX = y of the current row (in pixels)
 
scroll_row_loop:
    push si                     ; remember the start of this map row
    mov di, 0
    sub di, bx                  ; DI = x of the first tile = 0 - offset (can be negative)
    mov cx, [bp-14]             ; CX = columns in this row
 
scroll_col_loop:
    push di                     ; x (pixels, signed)
    push dx                     ; y (pixels)
    xor ax, ax
    mov al, [si]                ; tile code from the map
    push ax
    call DrawTileXY             ; FillRect clips the partly visible tiles
 
    inc si                      ; next map column
    add di, TILE_WIDTH          ; next tile 16 pixels to the right
    loop scroll_col_loop
 
    pop si                      ; back to the start of the row ...
    add si, MAP_WIDTH           ; ... and down one map row
    add dx, TILE_HEIGHT
    cmp dx, MAP_HEIGHT * TILE_HEIGHT
    jb scroll_row_loop
 
    add sp, 2                   ; drop the local variable
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 2


; =================================
; CAMERA (Module 6)
; =================================
UpdateCamera:
    push ax
 
    mov ax, [hero_x]
    sub ax, CAMERA_FOLLOW_X     ; AX = hero_x - 160  (negative near the start)
    cmp ax, [camera_x]
    jle camera_follow_done      ; signed: not past 160, or would move left -> keep camera
    mov [camera_x], ax          ; follow Mario: his screen_x stays 160
camera_follow_done:
 
    cmp word [camera_x], CAMERA_MAX
    jbe camera_clamp_done
    mov word [camera_x], CAMERA_MAX     ; clamp at the right end of the level
camera_clamp_done:
 
    mov ax, [camera_x]
    cmp [hero_x], ax
    jae camera_hero_ok
    mov [hero_x], ax            ; stop Mario at the left edge of the screen
    mov byte [hero_xf], 0
    cmp word [hero_vx], 0
    jge camera_hero_ok
    mov word [hero_vx], 0       ; was moving left into the edge -> stop
camera_hero_ok:
 
    pop ax
    ret
 
 
ResetCamera:
    mov word [camera_x], 0
    ret
 
 
NewLife:
    mov word [hero_x], HERO_START_X
    mov word [hero_y], HERO_START_Y
    mov byte [hero_direction], 0
    mov byte [hero_moving], 0
    call ResetCamera
    ret


; =================================
; CAMERA DEMO & DEMO DRAW HELPERS (Module 6)
; =================================
enemy_count db MAX_ENEMIES

CameraDemo:
    push ax
    call NewGame                ; hero at start, camera_x = 0
 
camera_loop:
    mov byte [hero_moving], 0
    call ReadKey                ; AL = scan code (0 = no key)
 
    cmp al, KEY_ESCAPE
    jne camera_check_right
    pop ax
    ret                         ; ESC -> leave the demo
 
camera_check_right:
    cmp al, KEY_RIGHT
    jne camera_check_left
    mov byte [hero_direction], 0        ; facing right
    mov byte [hero_moving], 1
    add word [hero_x], MOVE_SPEED
    cmp word [hero_x], LEVEL_WIDTH - SPRITE_WIDTH
    jbe camera_keys_done
    mov word [hero_x], LEVEL_WIDTH - SPRITE_WIDTH   ; right end of the level
    jmp camera_keys_done
 
camera_check_left:
    cmp al, KEY_LEFT
    jne camera_check_r
    mov byte [hero_direction], 1        ; facing left
    mov byte [hero_moving], 1
    sub word [hero_x], MOVE_SPEED
    jnc camera_keys_done                ; no borrow -> still >= 0
    mov word [hero_x], 0                ; went below 0 -> clamp
    jmp camera_keys_done
 
camera_check_r:
    cmp al, KEY_R
    jne camera_keys_done
    call NewLife                ; Mario back to start AND camera_x = 0
 
camera_keys_done:
    call UpdateCamera           ; follow / clamp / stop Mario at left edge
 
    ; --- draw the frame (all into the frame buffer) ---
    mov ax, COL_SKY
    push ax
    call ClearScreen
 
    push word [camera_x]
    call DrawMapScrolled        ; tiles from camera_x / 16, shifted by camera_x mod 16
 
    call DrawEnemies            ; only those with -16 < screen_x < 320
    call DrawHero               ; screen_x = hero_x - camera_x
 
    call WaitTick
    call ShowFrame
    inc word [clock_ticks]
    jmp camera_loop

DrawHero:
    push ax
    push bx
 
    mov ax, [hero_x]
    sub ax, [camera_x]          ; screen_x = world_x - camera_x
    push ax                     ; x
    mov ax, [hero_y]
    push ax                     ; y
 
    mov bx, sprite_mario_stand
    cmp byte [hero_moving], 0
    je hero_sprite_ready
    test word [clock_ticks], 1  ; moving: alternate run / stand every frame
    jz hero_sprite_ready
    mov bx, sprite_mario_run
hero_sprite_ready:
    push bx                     ; sprite address
 
    xor ax, ax
    mov al, [hero_direction]    ; 0 = right, 1 = left (= SPRITE_MIRROR)
    push ax                     ; flags
    call DrawSprite
 
    pop bx
    pop ax
    ret

DrawEnemies:
    push ax
    push bx
    push cx
    push dx
    push si
 
    ; walking animation: mirror the sprite every 4th frame
    mov ax, [clock_ticks]
    mov cl, 2
    shr ax, cl
    and ax, 1
    mov dx, ax                  ; DX = flags (0 or SPRITE_MIRROR)
 
    xor bx, bx                  ; BX = enemy number
 
enemy_draw_loop:
    cmp bl, [enemy_count]
    jae enemy_draw_done
 
    mov si, bx
    shl si, 1                   ; SI = enemy number * 2 (the tables hold words)
    mov ax, [enemy_x + si]
    sub ax, [camera_x]          ; AX = screen_x
    cmp ax, -SPRITE_WIDTH
    jle enemy_next              ; screen_x <= -16 -> completely left of the screen
    cmp ax, SCREEN_WIDTH
    jge enemy_next              ; screen_x >= 320 -> completely right of the screen
 
    push ax                     ; x
    push word [enemy_y + si]    ; y
    mov ax, sprite_goomba_walk
    cmp byte [enemy_type + bx], ENEMY_GOOMBA
    je enemy_sprite_ready
    mov ax, sprite_koopa_walk
enemy_sprite_ready:
    push ax                     ; sprite address
    push dx                     ; flags
    call DrawSprite
 
enemy_next:
    inc bx
    jmp enemy_draw_loop
 
enemy_draw_done:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; =================================
; MODULE 7 - KEYBOARD INTERRUPT (INT 09h)
; =================================
InstallKbd:
    push ax
    push bx
    push cx
    push dx
    push di
    push es

    push ds
    pop es
    mov di, key_table
    mov cx, 128                 ; 128 words = key_table + key_edge
    xor ax, ax
    cld
    rep stosw
    mov byte [kb_ext], 0

    cmp byte [keyboard_installed], 0
    jne InstallKbd_done                   ; already installed
    mov ax, 3509h
    int 21h                     ; ES:BX = old handler
    mov [old_keyboard_offset], bx
    mov [old_keyboard_segment], es
    mov dx, KbdISR
    mov ax, 2509h
    int 21h
    mov byte [keyboard_installed], 1
InstallKbd_done:
    pop es
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret


KbdISR:
    push ax
    push bx
    push ds
    push cs
    pop ds

    in al, 60h                  ; scan code
    cmp al, 0E0h                ; arrow keys send E0h first
    jne KbdISR_not_e0
    mov byte [kb_ext], 1
    jmp KbdISR_ack
KbdISR_not_e0:
    cmp al, 0E1h                ; Pause key prefix: ignore
    je KbdISR_ack

    mov ah, [kb_ext]
    mov byte [kb_ext], 0
    mov bl, al
    and bl, 7Fh                 ; key number without the release bit
    xor bh, bh
    cmp ah, 0
    je KbdISR_store
    cmp bl, SC_LSHIFT           ; E0h + 2Ah / 36h = fake shift (NumLock)
    je KbdISR_ack
    cmp bl, SC_RSHIFT
    je KbdISR_ack

KbdISR_store:
    test al, 80h                ; bit 7 = 1 -> released
    jnz KbdISR_release
    cmp byte [key_table + bx], 0
    jne KbdISR_ack                    ; already held (auto-repeat)
    mov byte [key_table + bx], 1
    mov byte [key_edge + bx], 1
    jmp KbdISR_ack
KbdISR_release:
    mov byte [key_table + bx], 0

KbdISR_ack:
    in al, 61h                  ; acknowledge the keyboard controller
    mov ah, al
    or al, 80h
    out 61h, al
    mov al, ah
    out 61h, al
    mov al, 20h                 ; End Of Interrupt
    out 20h, al

    pop ds
    pop bx
    pop ax
    iret


ConsumeEdge:
    push bp
    mov bp, sp
    push bx
    mov bx, [bp+4]
    and bx, 7Fh
    cmp byte [key_edge + bx], 0
    je ConsumeEdge_no
    mov byte [key_edge + bx], 0
    pop bx
    pop bp
    stc
    ret 2
ConsumeEdge_no:
    pop bx
    pop bp
    clc
    ret 2


UninstallKbd:
    cmp byte [keyboard_installed], 0
    je UninstallKbd_done
    push ax
    push dx
    push ds
    mov dx, [old_keyboard_offset]
    mov ax, [old_keyboard_segment]
    mov ds, ax                  ; DS:DX = old handler
    mov ax, 2509h
    int 21h
    pop ds
    mov byte [keyboard_installed], 0
    pop dx
    pop ax
UninstallKbd_done:
    ret

; --- keyboard data ---
key_table            times 128 db 0
key_edge             times 128 db 0
kb_ext               db 0
old_keyboard_offset  dw 0
old_keyboard_segment dw 0
keyboard_installed   db 0


; =================================
; MODULE 8 - TIMER AND GAME CLOCK (INT 08h)
; =================================
InstallTimer:
    push ax
    push bx
    push dx
    push es

    cmp byte [timer_installed], 0
    jne InstallTimer_done
    mov word [tick_count], 0
    mov word [sec_ticks], 0
    mov word [bios_acc], 0
    mov ax, 3508h
    int 21h
    mov [old_timer_offset], bx
    mov [old_timer_segment], es
    mov dx, TimerISR
    mov ax, 2508h
    int 21h

    cli
    mov al, 36h                 ; channel 0, lo/hi byte, mode 3
    out 43h, al
    mov al, PIT_RELOAD & 0FFh
    out 40h, al
    mov al, PIT_RELOAD >> 8
    out 40h, al
    sti
    mov byte [timer_installed], 1
InstallTimer_done:
    pop es
    pop dx
    pop bx
    pop ax
    ret


UninstallTimer:
    cmp byte [timer_installed], 0
    je UninstallTimer_done
    push ax
    push dx
    push ds

    cli
    mov al, 36h
    out 43h, al
    xor al, al                  ; reload 0 = 65536 -> 18.2 Hz
    out 40h, al
    out 40h, al
    sti

    mov dx, [old_timer_offset]
    mov ax, [old_timer_segment]
    mov ds, ax
    mov ax, 2508h
    int 21h
    pop ds
    mov byte [timer_installed], 0
    pop dx
    pop ax
UninstallTimer_done:
    ret


TimerISR:
    push ax
    push ds
    push cs
    pop ds

    inc word [tick_count]
    inc word [sec_ticks]
    cmp word [sec_ticks], TICKS_PER_SEC
    jb TimerISR_nosec
    mov word [sec_ticks], 0
    inc word [real_seconds]
TimerISR_nosec:
    add word [bios_acc], PIT_RELOAD
    jc TimerISR_chain                   ; 65536 counts passed -> BIOS tick
    mov al, 20h                 ; otherwise only EOI
    out 20h, al
    pop ds
    pop ax
    iret
TimerISR_chain:
    pop ds
    pop ax
    jmp far [cs:old_timer_offset]   ; BIOS handler sends EOI and IRET


WaitFrame:
    push ax
WaitFrame_w:
    mov ax, [tick_count]
    sub ax, [last_frame_tick]
    cmp ax, FRAME_TICKS
    jb WaitFrame_w
    mov ax, [tick_count]
    mov [last_frame_tick], ax
    pop ax
    ret


ShutdownHardware:
    call UninstallTimer
    call UninstallKbd
    ret


; --- timer data ---
old_timer_offset  dw 0
old_timer_segment dw 0
timer_installed   db 0
tick_count        dw 0
last_frame_tick   dw 0
sec_ticks         dw 0
bios_acc          dw 0
real_seconds      dw 0
last_sec          dw 0


; =====================================================================
; MODULE 9 - PLAYER MOVEMENT AND PHYSICS
; =====================================================================

; --- Hero Data Block ---
hero_x          dw HERO_START_X
hero_xf         db 0            ; fraction of x (8.8)
hero_y          dw HERO_START_Y
hero_yf         db 0
hero_vx         dw 0            ; 8.8 signed, pixels per frame
hero_vy         dw 0
hero_h          dw 16           ; 16 (Small) or 32 (Super)
hero_direction  db 0            ; 0 = right, 1 = left (= SPRITE_MIRROR)
hero_moving     db 0
hero_hidden     db 0            ; 1 = went through the castle door
hero_lives      db MAX_LIVES
on_ground       db 0
form            db FORM_SMALL
hp              db HP_SMALL
invuln_timer    db 0
stomp_chain     db 0
jump_latched    db 0
hero_prev_feet  dw 0
death_pending   db 0
death_kind      db 0
dying_timer     dw 0
dying_freeze    dw 0

small_sprites   dw sprite_mario_stand, sprite_mario_run, sprite_mario_jump
super_sprites   dw sprite_super_stand, sprite_super_run, sprite_super_jump

; ---------------------------------------------------------------
; Name     : UpdateHero
; Purpose  : Reads the key table, then walk / run / brake / friction,
;            jump (ground only), variable jump height, gravity; moves
;            one axis at a time with tile collision, collects coins
; Inputs   : none (key_table, hero data)
; Outputs  : hero data updated
; Registers changed: none
; ---------------------------------------------------------------
UpdateHero:
    push ax
    push bx

    mov ax, [hero_y]            ; feet before moving (stomp test)
    add ax, [hero_h]
    mov [hero_prev_feet], ax

    mov bx, WALK_MAX            ; BX = speed limit
    cmp byte [key_table + SC_LSHIFT], 0
    jne UpdateHero_run
    cmp byte [key_table + SC_RSHIFT], 0
    je UpdateHero_maxset
UpdateHero_run:
    mov bx, RUN_MAX
UpdateHero_maxset:

    mov byte [hero_moving], 0
    mov al, [key_table + KEY_RIGHT]
    mov ah, [key_table + KEY_LEFT]
    cmp al, ah
    je UpdateHero_friction                ; none or both -> friction
    cmp al, 0
    je UpdateHero_goleft

    ; ---- right ----
    mov byte [hero_direction], 0
    mov byte [hero_moving], 1
    mov ax, [hero_vx]
    cmp ax, 0
    jl UpdateHero_r_brake
    add ax, ACCEL
    cmp ax, bx
    jle UpdateHero_setvx
    mov ax, [hero_vx]           ; above the limit (Shift released):
    sub ax, FRICTION            ; slow down to the limit
    cmp ax, bx
    jge UpdateHero_setvx
    mov ax, bx
    jmp UpdateHero_setvx
UpdateHero_r_brake:
    add ax, BRAKE               ; opposite direction brakes faster
    jmp UpdateHero_setvx

    ; ---- left ----
UpdateHero_goleft:
    mov byte [hero_direction], 1
    mov byte [hero_moving], 1
    neg bx                      ; BX = -limit
    mov ax, [hero_vx]
    cmp ax, 0
    jg UpdateHero_l_brake
    sub ax, ACCEL
    cmp ax, bx
    jge UpdateHero_setvx
    mov ax, [hero_vx]
    add ax, FRICTION
    cmp ax, bx
    jle UpdateHero_setvx
    mov ax, bx
    jmp UpdateHero_setvx
UpdateHero_l_brake:
    sub ax, BRAKE
    jmp UpdateHero_setvx

    ; ---- no direction: friction ----
UpdateHero_friction:
    mov ax, [hero_vx]
    cmp ax, 0
    jg UpdateHero_fpos
    jl UpdateHero_fneg
    jmp UpdateHero_setvx
UpdateHero_fpos:
    sub ax, FRICTION
    jge UpdateHero_setvx
    xor ax, ax
    jmp UpdateHero_setvx
UpdateHero_fneg:
    add ax, FRICTION
    jle UpdateHero_setvx
    xor ax, ax
UpdateHero_setvx:
    mov [hero_vx], ax

    ; ---- jump ----
    cmp byte [key_table + KEY_JUMP], 0
    jne UpdateHero_jheld
    mov byte [jump_latched], 0  ; Space released
    cmp word [hero_vy], JUMP_CUT
    jge UpdateHero_grav
    mov word [hero_vy], JUMP_CUT    ; variable jump height
    jmp UpdateHero_grav
UpdateHero_jheld:
    cmp byte [on_ground], 0     ; only from the ground (no double jump)
    je UpdateHero_grav
    cmp byte [jump_latched], 0  ; Space must be released between jumps
    jne UpdateHero_grav
    mov word [hero_vy], JUMP_VEL
    mov byte [on_ground], 0
    mov byte [jump_latched], 1

    ; ---- gravity ----
UpdateHero_grav:
    mov ax, [hero_vy]
    add ax, GRAVITY
    cmp ax, MAX_FALL
    jle UpdateHero_gok
    mov ax, MAX_FALL
UpdateHero_gok:
    mov [hero_vy], ax

    call MoveHeroX              ; first horizontally ...
    call MoveHeroY              ; ... then vertically
    call ScanHeroTiles          ; coins and flag pole

    pop bx
    pop ax
    ret

; ---------------------------------------------------------------
; Name     : MoveHeroX
; Purpose  : x += vx (8.8), level ends, wall collision
; Inputs   : none (hero data)
; Outputs  : [hero_x], [hero_xf], [hero_vx]
; Registers changed: none
; ---------------------------------------------------------------
MoveHeroX:
    push ax

    mov ax, [hero_vx]
    add [hero_xf], al           ; fraction, carry goes on
    mov al, ah
    cbw                         ; whole part (signed)
    adc ax, 0
    add [hero_x], ax

    cmp word [hero_x], 0        ; left end of the level
    jge MoveHeroX_lok
    mov word [hero_x], 0
    mov byte [hero_xf], 0
    mov word [hero_vx], 0
MoveHeroX_lok:
    cmp word [hero_x], LEVEL_WIDTH - SPRITE_WIDTH
    jle MoveHeroX_rok
    mov word [hero_x], LEVEL_WIDTH - SPRITE_WIDTH
    mov byte [hero_xf], 0
    mov word [hero_vx], 0
MoveHeroX_rok:
    cmp word [hero_vx], 0
    jg MoveHeroX_right
    jl MoveHeroX_left
    jmp MoveHeroX_done

MoveHeroX_right:                         ; right side of the hit box = x + 13
    mov ax, [hero_x]
    add ax, 13
    push ax
    call SideBlocked
    jnc MoveHeroX_done
    and ax, 0FFF0h              ; left x of the wall tile
    sub ax, 14
    mov [hero_x], ax
    mov byte [hero_xf], 0
    mov word [hero_vx], 0
    jmp MoveHeroX_done

MoveHeroX_left:                          ; left side of the hit box = x + 2
    mov ax, [hero_x]
    add ax, 2
    push ax
    call SideBlocked
    jnc MoveHeroX_done
    and ax, 0FFF0h
    add ax, 14                  ; (tile left + 16) - 2
    mov [hero_x], ax
    mov byte [hero_xf], 0
    mov word [hero_vx], 0
MoveHeroX_done:
    pop ax
    ret

; ---------------------------------------------------------------
; Name     : IntegrateY
; Purpose  : y += vy (8.8), no collision
; Inputs   : none (hero data)
; Outputs  : [hero_y], [hero_yf]
; Registers changed: none
; ---------------------------------------------------------------
IntegrateY:
    push ax
    mov ax, [hero_vy]
    add [hero_yf], al
    mov al, ah
    cbw
    adc ax, 0
    add [hero_y], ax
    pop ax
    ret

; ---------------------------------------------------------------
; Name     : Bounce
; Purpose  : Mario bounces up after a stomp (higher with Space held)
; Inputs   : none
; Outputs  : [hero_vy], [on_ground]
; Registers changed: none
; ---------------------------------------------------------------
Bounce:
    mov word [hero_vy], BOUNCE_VEL
    cmp byte [key_table + KEY_JUMP], 0
    je Bounce_b
    mov word [hero_vy], BOUNCE_HIGH
Bounce_b:
    mov byte [on_ground], 0
    ret

; ---------------------------------------------------------------
; Name     : SetForm
; Purpose  : Small / Super with the feet kept in place
;            (y_top = y_feet - height); HP = 1 or 2
; Inputs   : stack: new form
; Outputs  : [form], [hp], [hero_h], [hero_y]
; Registers changed: none
; ---------------------------------------------------------------
SetForm:
    push bp
    mov bp, sp
    push ax
    mov ax, [bp+4]
    mov [form], al
    mov ax, [hero_y]
    add ax, [hero_h]            ; AX = feet
    mov word [hero_h], 16
    mov byte [hp], HP_SMALL
    cmp byte [form], FORM_SUPER
    jne SetForm_set
    mov word [hero_h], 32
    mov byte [hp], HP_SUPER
SetForm_set:
    sub ax, [hero_h]
    mov [hero_y], ax
    pop ax
    pop bp
    ret 2

; ---------------------------------------------------------------
; Name     : DrawHero2
; Purpose  : Draws Mario: Small / Super, stand / run / jump pose,
;            mirrored when facing left, blinking while invulnerable
; Inputs   : none (hero data, camera_x)
; Outputs  : sprite drawn
; Registers changed: none
; ---------------------------------------------------------------
DrawHero2:
    push ax
    push bx
    push dx
    cmp byte [hero_hidden], 0
    jne DrawHero2_out

    mov ax, [hero_x]
    sub ax, [camera_x]
    push ax                     ; x
    push word [hero_y]          ; y

    xor dx, dx
    mov dl, [hero_direction]    ; flags: 1 = mirror
    cmp byte [invuln_timer], 0
    je DrawHero2_noblink
    or dx, SPRITE_BLINK         ; drawn only on alternate frames
DrawHero2_noblink:
    xor bx, bx                  ; 0 = stand, 2 = run, 4 = jump
    cmp byte [on_ground], 0
    jne DrawHero2_ground
    mov bx, 4
    jmp DrawHero2_pick
DrawHero2_ground:
    cmp byte [hero_moving], 0
    je DrawHero2_pick
    test word [clock_ticks], 2  ; walking animation
    jz DrawHero2_pick
    mov bx, 2
DrawHero2_pick:
    cmp byte [form], FORM_SUPER
    jne DrawHero2_small
    mov ax, [super_sprites + bx]
    or dx, SPRITE_SUPER
    jmp DrawHero2_go
DrawHero2_small:
    mov ax, [small_sprites + bx]
DrawHero2_go:
    push ax                     ; sprite
    push dx                     ; flags
    call DrawSprite
DrawHero2_out:
    pop dx
    pop bx
    pop ax
    ret

; =====================================================================
; MODULE 10 - COLLISION DETECTION
; =====================================================================

; --- Variables ---
flag_hit        db 0
flag_row        dw 0
res_falling     db 0
st_row          dw 0
st_row1         dw 0
st_col0         dw 0
st_col1         dw 0

; ---------------------------------------------------------------
; Name     : SolidAt
; Purpose  : Is the tile at this level pixel solid? Uses GetTile.
;            Solid = ground, brick, ? blocks, empty block, pipes,
;            stairs (codes 1..10). Left/right of the level = wall,
;            above / below the map = air
; Inputs   : stack: px, py
; Outputs  : CF = 1 if solid
; Registers changed: flags
; ---------------------------------------------------------------
SolidAt:
    push bp
    mov bp, sp
    push ax
    push dx
    mov ax, [bp+6]              ; px
    mov dx, [bp+4]              ; py
    cmp dx, 0
    jl SolidAt_no
    cmp dx, MAP_HEIGHT * 16
    jge SolidAt_no
    cmp ax, 0
    jl SolidAt_yes
    cmp ax, LEVEL_WIDTH
    jge SolidAt_yes
    push ax
    push dx
    call GetTile                ; AL = tile code
    cmp al, TILE_GROUND
    jb SolidAt_no
    cmp al, TILE_STAIR
    ja SolidAt_no
SolidAt_yes:
    stc
    jmp SolidAt_out
SolidAt_no:
    clc
SolidAt_out:
    pop dx
    pop ax
    pop bp
    ret 4

; ---------------------------------------------------------------
; Name     : SideBlocked
; Purpose  : Tests one column of pixels from Mario's head to his feet
;            (every 15 pixels, so no tile is skipped)
; Inputs   : stack: px
; Outputs  : CF = 1 if a wall is there
; Registers changed: flags
; ---------------------------------------------------------------
SideBlocked:
    push bp
    mov bp, sp
    push bx
    push dx
    mov dx, [hero_y]
    mov bx, dx
    add bx, [hero_h]
    dec bx                      ; BX = lowest pixel of Mario
SideBlocked_l:
    push word [bp+4]
    push dx
    call SolidAt
    jc SideBlocked_hit
    cmp dx, bx
    jge SideBlocked_free
    add dx, 15
    cmp dx, bx
    jle SideBlocked_l
    mov dx, bx
    jmp SideBlocked_l
SideBlocked_free:
    clc
    jmp SideBlocked_out
SideBlocked_hit:
    stc
SideBlocked_out:
    pop dx
    pop bx
    pop bp
    ret 2

; ---------------------------------------------------------------
; Name     : MoveHeroY
; Purpose  : Vertical move. Feet reach a solid tile -> stand on it,
;            vy = 0, on_ground = 1, stomp chain = 0. Head hits a solid
;            tile -> vy = 0 and the tile under the centre of the head
;            is triggered (BlockHit)
; Inputs   : none (hero data)
; Outputs  : [hero_y], [hero_vy], [on_ground], [stomp_chain]
; Registers changed: none
; ---------------------------------------------------------------
MoveHeroY:
    push ax
    push dx

    call IntegrateY
    mov byte [on_ground], 0
    cmp word [hero_vy], 0
    jl MoveHeroY_up

    ; ---- falling or standing: tile one pixel below the feet ----
    mov dx, [hero_y]
    add dx, [hero_h]
    mov ax, [hero_x]
    add ax, 3
    push ax
    push dx
    call SolidAt
    jc MoveHeroY_land
    add ax, 9                   ; x + 12
    push ax
    push dx
    call SolidAt
    jnc MoveHeroY_done
MoveHeroY_land:
    and dx, 0FFF0h              ; top of that tile
    sub dx, [hero_h]
    mov [hero_y], dx
    mov byte [hero_yf], 0
    mov word [hero_vy], 0
    mov byte [on_ground], 1
    mov byte [stomp_chain], 0   ; landing resets the stomp chain
    jmp MoveHeroY_done

    ; ---- rising: tile at the head ----
MoveHeroY_up:
    mov dx, [hero_y]
    mov ax, [hero_x]
    add ax, 3
    push ax
    push dx
    call SolidAt
    jc MoveHeroY_head
    add ax, 9
    push ax
    push dx
    call SolidAt
    jnc MoveHeroY_done
MoveHeroY_head:
    mov ax, dx                  ; put Mario just below the tile
    and ax, 0FFF0h
    add ax, 16
    mov [hero_y], ax
    mov byte [hero_yf], 0
    mov word [hero_vy], 0       ; he starts falling
    mov ax, [hero_x]
    add ax, 8                   ; horizontal centre of the head
    push ax
    push dx
    call BlockHit
MoveHeroY_done:
    pop dx
    pop ax
    ret

; ---------------------------------------------------------------
; Name     : RectOverlap
; Purpose  : Rectangle overlap test (entity collision)
; Inputs   : stack: ax, ay, aw, ah, bx, by, bw, bh
; Outputs  : CF = 1 if the rectangles overlap
; Registers changed: flags
; ---------------------------------------------------------------
RectOverlap:
    push bp
    mov bp, sp
    push ax
    mov ax, [bp+18]             ; a.left + a.w > b.left ?
    add ax, [bp+14]
    cmp ax, [bp+10]
    jle RectOverlap_no
    mov ax, [bp+10]             ; b.left + b.w > a.left ?
    add ax, [bp+6]
    cmp ax, [bp+18]
    jle RectOverlap_no
    mov ax, [bp+16]             ; a.top + a.h > b.top ?
    add ax, [bp+12]
    cmp ax, [bp+8]
    jle RectOverlap_no
    mov ax, [bp+8]              ; b.top + b.h > a.top ?
    add ax, [bp+4]
    cmp ax, [bp+16]
    jle RectOverlap_no
    stc
    jmp RectOverlap_out
RectOverlap_no:
    clc
RectOverlap_out:
    pop ax
    pop bp
    ret 16

; ---------------------------------------------------------------
; Name     : ScanHeroTiles
; Purpose  : Every tile Mario overlaps: coin -> collected (+200,
;            coins + 1, tile becomes sky); flag pole -> flag_hit and
;            the map row of Mario's feet
; Inputs   : none (hero data)
; Outputs  : working_map, [flag_hit], [flag_row]
; Registers changed: none
; ---------------------------------------------------------------
ScanHeroTiles:
    push ax
    push bx
    push cx
    push dx
    push si

    mov ax, [hero_y]            ; row of the feet
    add ax, [hero_h]
    dec ax
    js ScanHeroTiles_exit
    shr ax, 4
    cmp ax, MAP_HEIGHT - 1
    jbe ScanHeroTiles_r1
    mov ax, MAP_HEIGHT - 1
ScanHeroTiles_r1:
    mov [st_row1], ax

    mov ax, [hero_y]            ; row of the head
    cmp ax, 0
    jge ScanHeroTiles_r0
    xor ax, ax
ScanHeroTiles_r0:
    shr ax, 4
    mov [st_row], ax
    cmp ax, [st_row1]
    ja ScanHeroTiles_exit

    mov ax, [hero_x]
    add ax, 2
    shr ax, 4
    mov [st_col0], ax
    mov ax, [hero_x]
    add ax, 13
    shr ax, 4
    mov [st_col1], ax

ScanHeroTiles_rowloop:
    mov ax, [st_row]
    mov bx, MAP_WIDTH
    mul bx
    add ax, [st_col0]
    mov si, ax
    add si, working_map
    mov cx, [st_col1]
    sub cx, [st_col0]
    inc cx
ScanHeroTiles_colloop:
    mov al, [si]
    cmp al, TILE_COIN
    jne ScanHeroTiles_notcoin
    mov byte [si], TILE_SKY
    call AddCoin
    push word SCORE_COIN
    call AddScore
    jmp ScanHeroTiles_nextcol
ScanHeroTiles_notcoin:
    cmp al, TILE_FLAG
    jne ScanHeroTiles_nextcol
    cmp byte [flag_hit], 0
    jne ScanHeroTiles_nextcol
    mov byte [flag_hit], 1
    mov ax, [st_row1]
    mov [flag_row], ax
ScanHeroTiles_nextcol:
    inc si
    loop ScanHeroTiles_colloop
    inc word [st_row]
    mov ax, [st_row]
    cmp ax, [st_row1]
    jbe ScanHeroTiles_rowloop
ScanHeroTiles_exit:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; ---------------------------------------------------------------
; Name     : ResolveCollisions
; Purpose  : Step 5 of the frame: Mario against enemies (stomp,
;            kick, hurt) and against mushrooms (collect)
; Inputs   : none
; Outputs  : enemies, mushrooms, hero, score
; Registers changed: none
; ---------------------------------------------------------------
ResolveCollisions:
    push ax
    push bx
    push cx

    mov byte [res_falling], 0   ; was Mario moving down this frame?
    cmp word [hero_vy], 0
    jle ResolveCollisions_enemies
    mov byte [res_falling], 1

ResolveCollisions_enemies:
    mov bx, enemies
    mov cx, MAX_ENEMIES
ResolveCollisions_l:
    mov al, [bx + E_STATE]
    cmp al, ES_WALK
    je ResolveCollisions_t
    cmp al, ES_SHELL
    je ResolveCollisions_t
    cmp al, ES_SLIDE
    jne ResolveCollisions_n
ResolveCollisions_t:
    cmp byte [bx + E_GRACE], 0  ; shell ignores Mario for 8 frames
    jne ResolveCollisions_n
    mov ax, [hero_x]
    add ax, 2
    push ax
    push word [hero_y]
    push word 12
    push word [hero_h]
    mov ax, [bx + E_X]
    add ax, 2
    push ax
    mov ax, [bx + E_Y]
    add ax, 2
    push ax
    push word 12
    push word 14
    call RectOverlap
    jnc ResolveCollisions_n
    push bx
    call HeroTouchesEnemy
ResolveCollisions_n:
    add bx, E_SIZE
    loop ResolveCollisions_l

    mov bx, mushrooms
    mov cx, MAX_MUSH
ResolveCollisions_m:
    cmp byte [bx + E_STATE], ES_NONE
    je ResolveCollisions_mn
    mov ax, [hero_x]
    add ax, 2
    push ax
    push word [hero_y]
    push word 12
    push word [hero_h]
    mov ax, [bx + E_X]
    add ax, 2
    push ax
    mov ax, [bx + E_Y]
    add ax, 2
    push ax
    push word 12
    push word 14
    call RectOverlap
    jnc ResolveCollisions_mn
    mov byte [bx + E_STATE], ES_NONE
    push word SCORE_MUSH
    call AddScore
    cmp byte [form], FORM_SMALL
    jne ResolveCollisions_mn                     ; already Super: points only
    push word FORM_SUPER
    call SetForm                ; Small -> Super, HP 2
ResolveCollisions_mn:
    add bx, E_SIZE
    loop ResolveCollisions_m

    pop cx
    pop bx
    pop ax
    ret

; ---------------------------------------------------------------
; Name     : HeroTouchesEnemy
; Purpose  : Decides the outcome of Mario touching an enemy
;            (Section 5.6): stomp = moving down and the feet were
;            above the upper half of the enemy in the previous frame.
;            Stationary shell -> kick (+400). Otherwise hurt
; Inputs   : stack: enemy record address
; Outputs  : enemy state, hero data, score
; Registers changed: none
; ---------------------------------------------------------------
HeroTouchesEnemy:
    push bp
    mov bp, sp
    push ax
    push bx
    push dx
    mov bx, [bp+4]

    xor dl, dl                  ; DL = 1 -> stomp
    cmp byte [res_falling], 0
    je HeroTouchesEnemy_tested
    mov ax, [bx + E_Y]
    add ax, 8                   ; upper half of the enemy
    cmp [hero_prev_feet], ax
    jg HeroTouchesEnemy_tested
    mov dl, 1
HeroTouchesEnemy_tested:

    cmp byte [bx + E_STATE], ES_SHELL
    jne HeroTouchesEnemy_notstill
    ; ---- stationary shell: kick, +400, slides away from Mario ----
    push word SCORE_KICK
    call AddScore
    mov byte [bx + E_DIR], 0
    mov ax, [hero_x]
    cmp ax, [bx + E_X]
    jl HeroTouchesEnemy_kdir
    mov byte [bx + E_DIR], 1
HeroTouchesEnemy_kdir:
    mov byte [bx + E_STATE], ES_SLIDE
    mov word [bx + E_SPEED], SHELL_SPEED
    mov byte [bx + E_XF], 0
    mov byte [bx + E_GRACE], KICK_GRACE
    cmp dl, 0
    je HeroTouchesEnemy_out
    call Bounce
    jmp HeroTouchesEnemy_out

HeroTouchesEnemy_notstill:
    cmp dl, 0
    je HeroTouchesEnemy_side
    ; ---- stomp: chain points, bounce ----
    call StompScore
    call Bounce
    cmp byte [bx + E_STATE], ES_SLIDE
    je HeroTouchesEnemy_to_shell                ; stomping a sliding shell stops it
    cmp byte [bx + E_TYPE], ENEMY_GOOMBA
    jne HeroTouchesEnemy_to_shell               ; Koopa -> shell
    mov byte [bx + E_STATE], ES_FLAT
    mov byte [bx + E_TIMER], FLAT_TIME
    mov word [bx + E_SPEED], 0
    jmp HeroTouchesEnemy_out
HeroTouchesEnemy_to_shell:
    mov byte [bx + E_STATE], ES_SHELL
    mov word [bx + E_SPEED], 0
    mov byte [bx + E_GRACE], KICK_GRACE
    jmp HeroTouchesEnemy_out

HeroTouchesEnemy_side:
    call Hurt                   ; walking enemy or sliding shell
HeroTouchesEnemy_out:
    pop dx
    pop bx
    pop ax
    pop bp
    ret 2

; ---------------------------------------------------------------
; Name     : Hurt
; Purpose  : Damage (Section 5.7): Super -> Small (HP 1) and 2 s
;            invulnerable; Small -> dies. Nothing while invulnerable
; Inputs   : none
; Outputs  : form, hp, invuln_timer or [death_pending]
; Registers changed: none
; ---------------------------------------------------------------
Hurt:
    cmp byte [invuln_timer], 0
    jne Hurt_out
    cmp byte [death_pending], 0
    jne Hurt_out
    cmp byte [form], FORM_SUPER
    jne Hurt_die
    push word FORM_SMALL
    call SetForm
    mov byte [invuln_timer], INVULN_FRAMES
    ret
Hurt_die:
    mov byte [death_pending], DEATH_ENEMY
Hurt_out:
    ret
; =====================================================================
; MODULE 11 - ENEMIES AND SHELLS
; =====================================================================

; --- Data ---
enemies         times MAX_ENEMIES * E_SIZE db 0
enemy_x         dw 240, 448, 560, 720, 352, 656
enemy_y         dw 144, 144, 144, 144, 144, 144
enemy_type      db ENEMY_GOOMBA, ENEMY_GOOMBA, ENEMY_GOOMBA, ENEMY_GOOMBA, ENEMY_KOOPA, ENEMY_KOOPA

; ---------------------------------------------------------------
; Name     : InitEnemies
; Purpose  : Builds the enemy records from the start tables
;            enemy_x / enemy_y / enemy_type (indexed addressing)
; Inputs   : none
; Outputs  : enemies[]
; Registers changed: none
; ---------------------------------------------------------------
InitEnemies:
    push ax
    push bx
    push cx
    push si
    push di
    mov bx, enemies
    xor di, di
    mov cx, MAX_ENEMIES
InitEnemies_l:
    mov si, di
    shl si, 1                   ; word tables: index * 2
    mov al, [enemy_type + di]
    mov [bx + E_TYPE], al
    mov byte [bx + E_STATE], ES_WAIT
    mov ax, [enemy_x + si]
    mov [bx + E_X], ax
    mov byte [bx + E_XF], 0
    mov byte [bx + E_DIR], 1    ; they start walking left
    mov ax, [enemy_y + si]
    mov [bx + E_Y], ax
    mov word [bx + E_VY], 0
    mov ax, GOOMBA_SPEED
    cmp byte [bx + E_TYPE], ENEMY_GOOMBA
    je InitEnemies_sp
    mov ax, KOOPA_SPEED
InitEnemies_sp:
    mov [bx + E_SPEED], ax
    mov byte [bx + E_TIMER], 0
    mov byte [bx + E_GRACE], 0
    add bx, E_SIZE
    inc di
    loop InitEnemies_l
    pop di
    pop si
    pop cx
    pop bx
    pop ax
    ret

; ---------------------------------------------------------------
; Name     : EnemyAhead
; Purpose  : Is another walking enemy or stationary shell touching
;            this entity in the direction it is walking?
; Inputs   : stack: record address
; Outputs  : CF = 1 if yes (the entity must turn around)
; Registers changed: flags
; ---------------------------------------------------------------
EnemyAhead:
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push si
    mov bx, [bp+4]
    mov si, enemies
    mov cx, MAX_ENEMIES
EnemyAhead_l:
    cmp si, bx
    je EnemyAhead_next
    mov al, [si + E_STATE]
    cmp al, ES_WALK
    je EnemyAhead_test
    cmp al, ES_SHELL
    jne EnemyAhead_next
EnemyAhead_test:
    mov ax, [si + E_X]
    cmp byte [bx + E_DIR], 0
    jne EnemyAhead_lft
    cmp ax, [bx + E_X]          ; walking right: other must be right
    jle EnemyAhead_next
    jmp EnemyAhead_ov
EnemyAhead_lft:
    cmp ax, [bx + E_X]          ; walking left: other must be left
    jge EnemyAhead_next
EnemyAhead_ov:
    push word [bx + E_X]
    push word [bx + E_Y]
    push word 16
    push word 16
    push word [si + E_X]
    push word [si + E_Y]
    push word 16
    push word 16
    call RectOverlap
    jc EnemyAhead_yes
EnemyAhead_next:
    add si, E_SIZE
    loop EnemyAhead_l
    clc
    jmp EnemyAhead_out
EnemyAhead_yes:
    stc
EnemyAhead_out:
    pop si
    pop cx
    pop bx
    pop ax
    pop bp
    ret 2

; ---------------------------------------------------------------
; Name     : EntityMove
; Purpose  : Moves an enemy, shell or mushroom: horizontal speed
;            (8.8), turns at walls (and, with the flags, at platform
;            edges and other enemies), gravity, lands on solid tiles
; Inputs   : stack: record address, flags (EM_EDGE / EM_ENEMY)
; Outputs  : record updated, CF = 1 if it fell below the map
; Registers changed: flags
; ---------------------------------------------------------------
EntityMove:
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push dx
    push si

    mov bx, [bp+6]
    mov ax, [bx + E_SPEED]
    or ax, ax
    jz EntityMove_vert                    ; stationary (shell): gravity only
    cmp byte [bx + E_DIR], 0
    je EntityMove_fw
    neg ax
EntityMove_fw:
    mov cx, [bx + E_X]          ; remember the old position
    mov dl, [bx + E_XF]
    add [bx + E_XF], al
    mov al, ah
    cbw
    adc ax, 0
    add [bx + E_X], ax

    mov ax, [bx + E_X]          ; level ends
    cmp ax, 0
    jl EntityMove_turn
    cmp ax, LEVEL_WIDTH - 16
    jg EntityMove_turn
    cmp byte [bx + E_DIR], 0
    jne EntityMove_lead
    add ax, 15                  ; right edge when walking right
EntityMove_lead:
    push ax
    mov si, [bx + E_Y]
    add si, 8
    push si
    call SolidAt                ; wall in front?
    jc EntityMove_turn

    test word [bp+4], EM_EDGE
    jz EntityMove_chk_ent
    cmp word [bx + E_VY], 0     ; only when standing on something
    jne EntityMove_chk_ent
    mov ax, [bx + E_X]
    add ax, 3
    cmp byte [bx + E_DIR], 0
    jne EntityMove_edge_x
    add ax, 9
EntityMove_edge_x:
    push ax
    mov si, [bx + E_Y]
    add si, 16
    push si
    call SolidAt                ; ground under the front foot?
    jnc EntityMove_turn

EntityMove_chk_ent:
    test word [bp+4], EM_ENEMY
    jz EntityMove_vert
    push bx
    call EnemyAhead
    jnc EntityMove_vert
EntityMove_turn:
    mov [bx + E_X], cx          ; back to the old position, turn round
    mov [bx + E_XF], dl
    xor byte [bx + E_DIR], 1

EntityMove_vert:
    mov ax, [bx + E_VY]
    inc ax                      ; gravity
    cmp ax, ENT_MAXFALL
    jle EntityMove_vy
    mov ax, ENT_MAXFALL
EntityMove_vy:
    mov [bx + E_VY], ax
    add [bx + E_Y], ax
    mov dx, [bx + E_Y]
    add dx, 16                  ; one pixel below the feet
    mov ax, [bx + E_X]
    add ax, 3
    push ax
    push dx
    call SolidAt
    jc EntityMove_land
    add ax, 9
    push ax
    push dx
    call SolidAt
    jnc EntityMove_air
EntityMove_land:
    and dx, 0FFF0h
    sub dx, 16
    mov [bx + E_Y], dx
    mov word [bx + E_VY], 0
EntityMove_air:
    cmp word [bx + E_Y], PIT_Y
    jge EntityMove_fell
    clc
    jmp EntityMove_out
EntityMove_fell:
    stc
EntityMove_out:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 4

; ---------------------------------------------------------------
; Name     : UpdateEnemies
; Purpose  : Calls UpdateEnemy for every record
; Inputs   : none
; Outputs  : enemies[] updated
; Registers changed: none
; ---------------------------------------------------------------
UpdateEnemies:
    push bx
    push cx
    mov bx, enemies
    mov cx, MAX_ENEMIES
UpdateEnemies_l:
    push bx
    call UpdateEnemy
    add bx, E_SIZE
    loop UpdateEnemies_l
    pop cx
    pop bx
    ret

; ---------------------------------------------------------------
; Name     : UpdateEnemy
; Purpose  : One enemy: activation (within one tile of the screen),
;            removal (far left / below the map), walking (Goomba walks
;            off ledges, Koopa turns at edges), flat timer, shells
; Inputs   : stack: record address
; Outputs  : record updated
; Registers changed: none
; ---------------------------------------------------------------
UpdateEnemy:
    push bp
    mov bp, sp
    push ax
    push bx
    mov bx, [bp+4]

    cmp byte [bx + E_STATE], ES_NONE
    je UpdateEnemy_out
    mov ax, [bx + E_X]
    sub ax, [camera_x]          ; AX = screen x
    cmp byte [bx + E_STATE], ES_WAIT
    jne UpdateEnemy_active
    cmp ax, ACTIVATE_X
    jge UpdateEnemy_out
    mov byte [bx + E_STATE], ES_WALK
    jmp UpdateEnemy_out

UpdateEnemy_active:
    cmp ax, REMOVE_X
    jl UpdateEnemy_remove
    cmp byte [bx + E_GRACE], 0
    je UpdateEnemy_ng
    dec byte [bx + E_GRACE]
UpdateEnemy_ng:
    mov al, [bx + E_STATE]
    cmp al, ES_WALK
    je UpdateEnemy_walk
    cmp al, ES_FLAT
    je UpdateEnemy_flat
    cmp al, ES_SHELL
    je UpdateEnemy_shell

    ; ---- sliding shell: bounces off walls, kills enemies ----
    push bx
    push word 0
    call EntityMove
    jc UpdateEnemy_remove
    push bx
    call ShellKills
    jmp UpdateEnemy_out

UpdateEnemy_walk:
    mov ax, EM_ENEMY
    cmp byte [bx + E_TYPE], ENEMY_KOOPA
    jne UpdateEnemy_wf
    or ax, EM_EDGE              ; Koopa also turns at platform edges
UpdateEnemy_wf:
    push bx
    push ax
    call EntityMove
    jc UpdateEnemy_remove
    jmp UpdateEnemy_out

UpdateEnemy_flat:                          ; flattened Goomba, removed after 1 s
    dec byte [bx + E_TIMER]
    jnz UpdateEnemy_out
    jmp UpdateEnemy_remove

UpdateEnemy_shell:                         ; stationary shell: gravity only
    push bx
    push word 0
    call EntityMove
    jc UpdateEnemy_remove
    jmp UpdateEnemy_out

UpdateEnemy_remove:
    mov byte [bx + E_STATE], ES_NONE
UpdateEnemy_out:
    pop bx
    pop ax
    pop bp
    ret 2

; ---------------------------------------------------------------
; Name     : ShellKills
; Purpose  : A sliding shell removes every Goomba / Koopa it touches
;            (+500 each)
; Inputs   : stack: shell record address
; Outputs  : enemies[], score
; Registers changed: none
; ---------------------------------------------------------------
ShellKills:
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push si
    mov bx, [bp+4]
    mov si, enemies
    mov cx, MAX_ENEMIES
ShellKills_l:
    cmp si, bx
    je ShellKills_next
    mov al, [si + E_STATE]
    cmp al, ES_WALK
    je ShellKills_test
    cmp al, ES_SHELL
    je ShellKills_test
    cmp al, ES_SLIDE
    jne ShellKills_next
ShellKills_test:
    mov ax, [bx + E_X]
    add ax, 2
    push ax
    mov ax, [bx + E_Y]
    add ax, 2
    push ax
    push word 12
    push word 14
    mov ax, [si + E_X]
    add ax, 2
    push ax
    mov ax, [si + E_Y]
    add ax, 2
    push ax
    push word 12
    push word 14
    call RectOverlap
    jnc ShellKills_next
    mov byte [si + E_STATE], ES_NONE
    push word SCORE_SHELL
    call AddScore
ShellKills_next:
    add si, E_SIZE
    loop ShellKills_l
    pop si
    pop cx
    pop bx
    pop ax
    pop bp
    ret 2

; ---------------------------------------------------------------
; Name     : DrawEnemies2
; Purpose  : Draws visible enemies with the sprite for their state
;            (Goomba walk / flat, Koopa walk, shell)
; Inputs   : none
; Outputs  : sprites drawn
; Registers changed: none
; ---------------------------------------------------------------
DrawEnemies2:
    push ax
    push bx
    push cx
    push dx
    mov bx, enemies
    mov cx, MAX_ENEMIES
DrawEnemies2_l:
    mov al, [bx + E_STATE]
    cmp al, ES_NONE
    je DrawEnemies2_next
    mov dx, [bx + E_X]
    sub dx, [camera_x]          ; screen x
    cmp dx, -SPRITE_WIDTH
    jle DrawEnemies2_next
    cmp dx, SCREEN_WIDTH
    jge DrawEnemies2_next

    push dx                     ; x
    push word [bx + E_Y]        ; y
    cmp byte [bx + E_TYPE], ENEMY_GOOMBA
    jne DrawEnemies2_koopa

    mov ax, sprite_goomba_walk  ; ---- Goomba ----
    cmp byte [bx + E_STATE], ES_FLAT
    jne DrawEnemies2_g_anim
    mov ax, sprite_goomba_flat
    push ax
    push word SPRITE_NORMAL
    jmp DrawEnemies2_draw
DrawEnemies2_g_anim:
    push ax
    xor ax, ax                  ; walking animation: mirror every 8 frames
    test word [clock_ticks], 8
    jz DrawEnemies2_g_flag
    inc ax
DrawEnemies2_g_flag:
    push ax
    jmp DrawEnemies2_draw

DrawEnemies2_koopa:                         ; ---- Koopa ----
    mov ax, sprite_koopa_walk
    cmp byte [bx + E_STATE], ES_WALK
    je DrawEnemies2_k_flags
    cmp byte [bx + E_STATE], ES_WAIT
    je DrawEnemies2_k_flags
    mov ax, sprite_koopa_shell
DrawEnemies2_k_flags:
    push ax
    xor ax, ax
    mov al, [bx + E_DIR]        ; 1 = facing left = mirror
    push ax
DrawEnemies2_draw:
    call DrawSprite
DrawEnemies2_next:
    add bx, E_SIZE
    loop DrawEnemies2_l
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; =====================================================================
; MODULE 12 - BLOCKS, COINS, POWER-UPS
; =====================================================================

; --- Data ---
mushrooms       times MAX_MUSH * E_SIZE db 0

; ---------------------------------------------------------------
; Name     : BlockHit
; Purpose  : Head hit from below (Section 5.9): brick (Super breaks it,
;            +50), ? coin (+200, coins + 1), ? mushroom (mushroom
;            appears). Changes only the WORKING map
; Inputs   : stack: px, py (pixel under the centre of the head)
; Outputs  : working_map, score, coins, mushrooms
; Registers changed: none
; ---------------------------------------------------------------
BlockHit:
    push bp
    mov bp, sp
    push ax
    push dx
    push si

    mov ax, [bp+4]              ; row = py / 16
    shr ax, 4
    mov dx, MAP_WIDTH
    mul dx                      ; AX = row * 60
    mov si, [bp+6]              ; column = px / 16
    shr si, 4
    add si, ax
    add si, working_map
    mov al, [si]

    cmp al, TILE_BRICK
    je BlockHit_brick
    cmp al, TILE_Q_COIN
    je BlockHit_qcoin
    cmp al, TILE_Q_MUSHROOM
    je BlockHit_qmush
    jmp BlockHit_out                    ; empty block etc.: nothing

BlockHit_brick:
    cmp byte [form], FORM_SUPER
    jne BlockHit_out                    ; Small Mario: the brick stays
    mov byte [si], TILE_SKY
    push word SCORE_BRICK
    call AddScore
    jmp BlockHit_out

BlockHit_qcoin:
    mov byte [si], TILE_EMPTY_BLOCK
    call AddCoin
    push word SCORE_COIN
    call AddScore
    jmp BlockHit_out

BlockHit_qmush:
    mov byte [si], TILE_EMPTY_BLOCK
    mov ax, [bp+6]
    shr ax, 4
    push ax                     ; column
    mov ax, [bp+4]
    shr ax, 4
    push ax                     ; row
    call SpawnMushroom
BlockHit_out:
    pop si
    pop dx
    pop ax
    pop bp
    ret 4

; ---------------------------------------------------------------
; Name     : ClearMushrooms
; Purpose  : Removes all mushrooms (REP STOSB)
; Inputs   : none
; Outputs  : mushrooms[] = 0
; Registers changed: none
; ---------------------------------------------------------------
ClearMushrooms:
    push ax
    push cx
    push di
    push es
    push ds
    pop es
    mov di, mushrooms
    mov cx, MAX_MUSH * E_SIZE
    xor al, al
    cld
    rep stosb
    pop es
    pop di
    pop cx
    pop ax
    ret

; ---------------------------------------------------------------
; Name     : SpawnMushroom
; Purpose  : A mushroom appears on top of the hit block and starts
;            moving right at 1 px/frame
; Inputs   : stack: block column, block row
; Outputs  : mushrooms[]
; Registers changed: none
; ---------------------------------------------------------------
SpawnMushroom:
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    mov bx, mushrooms
    mov cx, MAX_MUSH
SpawnMushroom_f:
    cmp byte [bx + E_STATE], ES_NONE
    je SpawnMushroom_got
    add bx, E_SIZE
    loop SpawnMushroom_f
    jmp SpawnMushroom_out                    ; no free slot
SpawnMushroom_got:
    mov byte [bx + E_TYPE], ENT_MUSHROOM
    mov byte [bx + E_STATE], ES_WALK
    mov ax, [bp+6]
    shl ax, 4
    mov [bx + E_X], ax
    mov byte [bx + E_XF], 0
    mov ax, [bp+4]
    dec ax                      ; one row above the block
    shl ax, 4
    mov [bx + E_Y], ax
    mov word [bx + E_VY], 0
    mov byte [bx + E_DIR], 0    ; to the right
    mov word [bx + E_SPEED], MUSH_SPEED
    mov byte [bx + E_TIMER], 0
    mov byte [bx + E_GRACE], 0
SpawnMushroom_out:
    pop cx
    pop bx
    pop ax
    pop bp
    ret 4

; ---------------------------------------------------------------
; Name     : UpdateMushrooms
; Purpose  : Mushrooms move, fall, turn at walls; removed in a pit or
;            when they leave the screen on the left
; Inputs   : none
; Outputs  : mushrooms[]
; Registers changed: none
; ---------------------------------------------------------------
UpdateMushrooms:
    push ax
    push bx
    push cx
    mov bx, mushrooms
    mov cx, MAX_MUSH
UpdateMushrooms_l:
    cmp byte [bx + E_STATE], ES_NONE
    je UpdateMushrooms_next
    push bx
    push word 0
    call EntityMove
    jc UpdateMushrooms_gone
    mov ax, [bx + E_X]
    sub ax, [camera_x]
    cmp ax, -SPRITE_WIDTH
    jg UpdateMushrooms_next
UpdateMushrooms_gone:
    mov byte [bx + E_STATE], ES_NONE
UpdateMushrooms_next:
    add bx, E_SIZE
    loop UpdateMushrooms_l
    pop cx
    pop bx
    pop ax
    ret

; ---------------------------------------------------------------
; Name     : DrawMushrooms
; Purpose  : Draws the visible mushrooms (-16 < screen_x < 320)
; Inputs   : none
; Outputs  : sprites drawn
; Registers changed: none
; ---------------------------------------------------------------
DrawMushrooms:
    push ax
    push bx
    push cx
    mov bx, mushrooms
    mov cx, MAX_MUSH
DrawMushrooms_l:
    cmp byte [bx + E_STATE], ES_NONE
    je DrawMushrooms_next
    mov ax, [bx + E_X]
    sub ax, [camera_x]
    cmp ax, -SPRITE_WIDTH
    jle DrawMushrooms_next
    cmp ax, SCREEN_WIDTH
    jge DrawMushrooms_next
    push ax
    push word [bx + E_Y]
    push word sprite_mushroom
    push word SPRITE_NORMAL
    call DrawSprite
DrawMushrooms_next:
    add bx, E_SIZE
    loop DrawMushrooms_l
    pop cx
    pop bx
    pop ax
    ret


; =====================================================================
; MODULE 13 - SCORE, HEALTH, LIVES, HUD & TEXT RENDERING
; =====================================================================

; --- Constants ---
LIVES_CAP       EQU 99
TIME_START      EQU 300
SCORE_COIN      EQU 200
SCORE_BRICK     EQU 50
SCORE_KICK      EQU 400
SCORE_SHELL     EQU 500
SCORE_MUSH      EQU 1000
SCORE_TIME      EQU 50          ; per second left

; --- Data ---
score_lo        dw 0
score_hi        dw 0
coins           db 0
time_left       dw TIME_START
bonus_time      dw 0
bonus_points    dw 0

font_seg        dw 0
font_off        dw 0

stomp_points    dw 100, 200, 400, 500, 800, 1000, 2000, 4000, 5000, 8000
STOMP_TABLE_LEN EQU ($ - stomp_points) / 2
flag_points     dw 5000, 5000, 5000, 5000, 2000, 800, 400, 400, 100, 100, 100, 100

heart_bmp:                      ; 8x8 heart
    db 01100110b
    db 11111111b
    db 11111111b
    db 11111111b
    db 01111110b
    db 00111100b
    db 00011000b
    db 00000000b

str_score       db 'SCORE', 0
str_coins       db 'COINS', 0
str_world       db 'WORLD', 0
str_world_no    db '1-1', 0
str_time        db 'TIME', 0
str_lives       db 'LIVES', 0

; --- Font & Drawing Helpers ---
InitFont:
    push ax
    push bx
    push cx
    push dx
    push es
    push bp
    mov ax, 1130h
    mov bh, 03h                 ; 8x8 font, characters 0-127
    int 10h                     ; ES:BP = font table
    mov [font_seg], es
    mov [font_off], bp
    pop bp
    pop es
    pop dx
    pop cx
    pop bx
    pop ax
    ret

DrawGlyph:
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push ds

    mov ax, [bp+6]              ; y
    mov bx, SCREEN_WIDTH
    mul bx                      ; AX = y * 320
    add ax, [bp+8]              ; + x
    mov di, ax
    mov cl, [bp+4]              ; colour
    mov si, [bp+10]             ; glyph offset
    mov ds, [bp+12]             ; glyph segment
    cld
    mov dx, 8
DrawGlyph_row:
    lodsb                       ; 8 pixels of this row
    mov ah, al
    mov bl, 80h
    push di
DrawGlyph_px:
    test ah, bl
    jz DrawGlyph_skip
    mov [es:di], cl
DrawGlyph_skip:
    inc di
    shr bl, 1
    jnz DrawGlyph_px
    pop di
    add di, SCREEN_WIDTH
    dec dx
    jnz DrawGlyph_row

    pop ds
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 10

DrawChar:
    push bp
    mov bp, sp
    push ax
    push word [font_seg]
    mov ax, [bp+10]
    and ax, 7Fh
    shl ax, 3                   ; character * 8 bytes
    add ax, [font_off]
    push ax
    push word [bp+8]
    push word [bp+6]
    push word [bp+4]
    call DrawGlyph
    pop ax
    pop bp
    ret 8

DrawString:
    push bp
    mov bp, sp
    push ax
    push bx
    push si
    mov si, [bp+10]
    mov bx, [bp+8]
    cld
DrawString_n:
    lodsb
    or al, al
    jz DrawString_done
    xor ah, ah
    push ax
    push bx
    push word [bp+6]
    push word [bp+4]
    call DrawChar
    add bx, 8
    jmp DrawString_n
DrawString_done:
    pop si
    pop bx
    pop ax
    pop bp
    ret 8

DrawNum:
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov di, [bp+14]             ; DI = low word
    mov si, [bp+12]             ; SI = high word
    mov cx, [bp+10]             ; digits
    mov bx, 10
DrawNum_conv:
    mov ax, si                  ; (high:low) / 10
    xor dx, dx
    div bx
    mov si, ax
    mov ax, di
    div bx                      ; DX = remainder (the digit)
    mov di, ax
    push dx
    loop DrawNum_conv

    mov cx, [bp+10]
    mov bx, [bp+8]              ; x
DrawNum_out:
    pop ax                      ; most significant digit first
    add ax, '0'
    push ax
    push bx
    push word [bp+6]
    push word [bp+4]
    call DrawChar
    add bx, 8
    loop DrawNum_out

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 12

DrawHeart:
    push bp
    mov bp, sp
    push cs
    push word heart_bmp
    push word [bp+8]
    push word [bp+6]
    push word [bp+4]
    call DrawGlyph
    pop bp
    ret 6

DrawBox:
    push bp
    mov bp, sp
    push ax
    push word [bp+12]
    push word [bp+10]
    push word [bp+8]
    push word [bp+6]
    push word COL_TEXT
    call FillRect
    mov ax, [bp+12]
    add ax, 2
    push ax
    mov ax, [bp+10]
    add ax, 2
    push ax
    mov ax, [bp+8]
    sub ax, 4
    push ax
    mov ax, [bp+6]
    sub ax, 4
    push ax
    push word [bp+4]
    call FillRect
    pop ax
    pop bp
    ret 10

; --- Scoring, Coins, Lives, HUD ---
AddScore:
    push bp
    mov bp, sp
    push ax
    mov ax, [bp+4]
    add [score_lo], ax
    adc word [score_hi], 0
    cmp word [score_hi], 0Fh    ; 999999 = 000F423Fh
    jb AddScore_ok
    ja AddScore_cap
    cmp word [score_lo], 423Fh
    jbe AddScore_ok
AddScore_cap:
    mov word [score_hi], 0Fh
    mov word [score_lo], 423Fh
AddScore_ok:
    pop ax
    pop bp
    ret 2

AddLife:
    cmp byte [hero_lives], LIVES_CAP
    jae AddLife_ok
    inc byte [hero_lives]
AddLife_ok:
    ret

AddCoin:
    inc byte [coins]
    cmp byte [coins], 100
    jb AddCoin_ok
    mov byte [coins], 0
    call AddLife
AddCoin_ok:
    ret

StompScore:
    push bx
    xor bh, bh
    mov bl, [stomp_chain]
    cmp bl, STOMP_TABLE_LEN
    jae StompScore_oneup
    shl bx, 1
    push word [stomp_points + bx]
    call AddScore
    jmp StompScore_next
StompScore_oneup:
    call AddLife
StompScore_next:
    cmp byte [stomp_chain], 250
    jae StompScore_out
    inc byte [stomp_chain]
StompScore_out:
    pop bx
    ret

DrawHUD:
    push ax

    push word 0
    push word 0
    push word SCREEN_WIDTH
    push word 16
    push word COL_HUD
    call FillRect

    ; labels (first line)
    push word str_score
    push word 8
    push word 0
    push word COL_TEXT
    call DrawString
    push word str_coins
    push word 72
    push word 0
    push word COL_TEXT
    call DrawString
    push word str_world
    push word 128
    push word 0
    push word COL_TEXT
    call DrawString
    push word str_time
    push word 184
    push word 0
    push word COL_TEXT
    call DrawString
    push word str_lives
    push word 224
    push word 0
    push word COL_TEXT
    call DrawString

    ; values (second line)
    push word [score_lo]
    push word [score_hi]
    push word 6
    push word 8
    push word 8
    push word COLOR_YELLOW
    call DrawNum

    push word 'x'
    push word 72
    push word 8
    push word COLOR_YELLOW
    call DrawChar
    xor ax, ax
    mov al, [coins]
    push ax
    push word 0
    push word 2
    push word 80
    push word 8
    push word COLOR_YELLOW
    call DrawNum

    push word str_world_no
    push word 136
    push word 8
    push word COLOR_YELLOW
    call DrawString

    mov ax, COLOR_YELLOW        ; "hurry" blink below 100 seconds (bonus)
    cmp word [time_left], 100
    jae DrawHUD_tcol
    test word [clock_ticks], 8
    jz DrawHUD_tcol
    mov ax, COLOR_LIGHTRED
DrawHUD_tcol:
    push word [time_left]
    push word 0
    push word 3
    push word 188
    push word 8
    push ax
    call DrawNum

    push word 'x'
    push word 228
    push word 8
    push word COLOR_YELLOW
    call DrawChar
    xor ax, ax
    mov al, [hero_lives]
    push ax
    push word 0
    mov ax, 1
    cmp byte [hero_lives], 10
    jb DrawHUD_ld
    mov ax, 2
DrawHUD_ld:
    push ax
    push word 236
    push word 8
    push word COLOR_YELLOW
    call DrawNum

    ; health hearts: HP 1 = one filled, HP 2 = two filled
    push word 280
    push word 4
    mov ax, COLOR_DARKGRAY
    cmp byte [hp], 1
    jb DrawHUD_h1
    mov ax, COLOR_LIGHTRED
DrawHUD_h1:
    push ax
    call DrawHeart
    push word 296
    push word 4
    mov ax, COLOR_DARKGRAY
    cmp byte [hp], 2
    jb DrawHUD_h2
    mov ax, COLOR_LIGHTRED
DrawHUD_h2:
    push ax
    call DrawHeart

    pop ax
    ret
; =====================================================================
; MODULE 14 - GAME STATES, SCREENS, MENUS
; =====================================================================

; --- Constants ---
STATE_TITLE     EQU 0
STATE_PLAYING   EQU 1
STATE_PAUSED    EQU 2
STATE_DYING     EQU 3
STATE_LIFELOST  EQU 4
STATE_WINSEQ    EQU 5
STATE_LEVELDONE EQU 6
STATE_GAMEOVER  EQU 7
STATE_EXIT      EQU 8

; --- Data ---
game_state      db 0
state_timer     dw 0
win_phase       db 0
quit_flag       db 0
menu_sel        db 0

state_table:
    dw TitleState, PlayingState, PausedState, DyingState
    dw LifeLostState, WinSeqState, LevelDoneState, GameOverState
    dw ExitState

str_world_full  db 'WORLD 1-1', 0
str_title       db 'SUPER MARIO ENGINE', 0
str_start       db 'START GAME', 0
str_exit        db 'EXIT', 0
str_team1       db 'TEAM: Kashifa(25F-0623)', 0
str_team2       db 'Hibba(25F-0604),Hiba(25F-0596)', 0
str_keys1       db 'ARROWS MOVE  SPACE JUMP', 0
str_keys2       db 'SHIFT RUN  P PAUSE  ESC', 0
str_paused      db 'PAUSED', 0
str_resume      db 'P = RESUME', 0
str_esc_title   db 'ESC = TITLE', 0
str_ready       db 'LIVES LEFT', 0
str_complete    db 'LEVEL COMPLETE', 0
str_timeleft    db 'TIME LEFT', 0
str_bonus       db 'TIME BONUS', 0
str_enter       db 'PRESS ENTER', 0
str_gameover    db 'GAME OVER', 0
str_final       db 'FINAL SCORE', 0
str_go_coins    db 'COINS:', 0
str_go_time     db 'TIME:', 0
str_k_keys      db 'KEYS:', 0
str_k_left      db '<-', 0
str_k_right     db '->', 0
str_k_shift     db 'SHIFT', 0
str_k_space     db 'SPACE', 0

; --- Procedures ---
RenderPlaying:
    push word COL_SKY
    call ClearScreen
    push word [camera_x]
    call DrawMapScrolled
    push word 0                 ; bottom 8 pixels stay black (A.1)
    push word 192
    push word SCREEN_WIDTH
    push word 8
    push word COLOR_BLACK
    call FillRect
    call DrawMushrooms
    call DrawEnemies2
    call DrawHero2
    call DrawHUD
    ret

SetState:
    push bp
    mov bp, sp
    push ax
    push cx
    push di
    push es
    mov ax, [bp+4]
    mov [game_state], al
    cmp al, STATE_PLAYING
    jne SetState_keys
    mov ax, [real_seconds]
    mov [last_sec], ax
SetState_keys:
    push ds
    pop es
    mov di, key_edge
    mov cx, 64
    xor ax, ax
    cld
    rep stosw
    pop es
    pop di
    pop cx
    pop ax
    pop bp
    ret 2

GameMain:
    push ax
    push bx
    push es
    mov ax, [frame_buffer_segment]
    mov es, ax                  ; ES = frame buffer
    call InitFont
    call InstallKbd             ; Module 7
    call InstallTimer           ; Module 8
    mov ax, [tick_count]
    mov [last_frame_tick], ax
    mov byte [quit_flag], 0
    mov byte [menu_sel], 0
    push word STATE_TITLE
    call SetState

GameMain_loop:
    call WaitFrame              ; 1. wait for the timer
    inc word [clock_ticks]      ; frame counter (blink / animation)
    mov bl, [game_state]
    xor bh, bh
    shl bx, 1
    call [state_table + bx]     ; jump table
    cmp byte [quit_flag], 0
    jne GameMain_exit
    call ShowFrame              ; 10. frame buffer -> video memory
    jmp GameMain_loop
GameMain_exit:
    call ShutdownHardware       ; INT 08h, INT 09h, timer rate
    pop es
    pop bx
    pop ax
    ret

TitleState:
    push ax

    push word KEY_UP
    call ConsumeEdge
    jnc TitleState_d
    mov byte [menu_sel], 0
TitleState_d:
    push word KEY_DOWN
    call ConsumeEdge
    jnc TitleState_draw
    mov byte [menu_sel], 1

TitleState_draw:
    push word COL_SKY
    call ClearScreen
    push word 0                 ; ground
    push word GROUND_Y
    push word SCREEN_WIDTH
    push word 40
    push word COL_GROUND
    call FillRect

    push word 30
    push word 10
    push word 260
    push word 132
    push word COL_HUD
    call DrawBox

    push word str_title
    push word 88
    push word 20
    push word COLOR_YELLOW
    call DrawString

    ; menu: the highlighted item is yellow with an arrow
    mov ax, COLOR_DARKGRAY
    cmp byte [menu_sel], 0
    jne TitleState_m1
    mov ax, COLOR_YELLOW
TitleState_m1:
    push word str_start
    push word 120
    push word 52
    push ax
    call DrawString
    mov ax, COLOR_DARKGRAY
    cmp byte [menu_sel], 1
    jne TitleState_m2
    mov ax, COLOR_YELLOW
TitleState_m2:
    push word str_exit
    push word 120
    push word 64
    push ax
    call DrawString
    push word '>'
    push word 104
    mov ax, 52
    cmp byte [menu_sel], 0
    je TitleState_arrow
    mov ax, 64
TitleState_arrow:
    push ax
    push word COLOR_YELLOW
    call DrawChar

    push word str_team1
    push word 40
    push word 82
    push word COLOR_LIGHTCYAN
    call DrawString
    push word str_team2
    push word 40
    push word 92
    push word COLOR_LIGHTCYAN
    call DrawString
    push word str_keys1
    push word 40
    push word 110
    push word COL_TEXT
    call DrawString
    push word str_keys2
    push word 40
    push word 122
    push word COL_TEXT
    call DrawString

    push word 60                ; decoration
    push word 144
    push word sprite_mario_stand
    push word SPRITE_NORMAL
    call DrawSprite
    push word 150
    push word 144
    push word sprite_mushroom
    push word SPRITE_NORMAL
    call DrawSprite
    push word 240
    push word 144
    push word sprite_goomba_walk
    push word SPRITE_NORMAL
    call DrawSprite

    call DrawKeyDebug

    push word SC_ENTER
    call ConsumeEdge
    jnc TitleState_chk_esc
    cmp byte [menu_sel], 0
    jne TitleState_exit
    call NewGame                ; START GAME
    push word STATE_PLAYING
    call SetState
    jmp TitleState_out
TitleState_chk_esc:
    push word KEY_ESCAPE
    call ConsumeEdge
    jnc TitleState_out
TitleState_exit:
    push word STATE_EXIT
    call SetState
TitleState_out:
    pop ax
    ret

DrawKeyDebug:
    push word 56
    push word 172
    push word 208
    push word 20
    push word COL_HUD
    call DrawBox
    push word str_k_keys
    push word 64
    push word 178
    push word COL_TEXT
    call DrawString

    push word KEY_LEFT
    push word KEY_LEFT
    push word str_k_left
    push word 112
    call KeyLabel
    push word KEY_RIGHT
    push word KEY_RIGHT
    push word str_k_right
    push word 136
    call KeyLabel
    push word SC_LSHIFT
    push word SC_RSHIFT
    push word str_k_shift
    push word 160
    call KeyLabel
    push word KEY_JUMP
    push word KEY_JUMP
    push word str_k_space
    push word 208
    call KeyLabel
    ret

KeyLabel:
    push bp
    mov bp, sp
    push ax
    push bx
    mov ax, COLOR_LIGHTGREEN
    mov bx, [bp+10]
    and bx, 7Fh
    cmp byte [key_table + bx], 0
    jne KeyLabel_draw
    mov bx, [bp+8]
    and bx, 7Fh
    cmp byte [key_table + bx], 0
    jne KeyLabel_draw
    mov ax, COLOR_DARKGRAY
KeyLabel_draw:
    push word [bp+6]
    push word [bp+4]
    push word 178
    push ax
    call DrawString
    pop bx
    pop ax
    pop bp
    ret 8

PlayingState:
    push word KEY_P
    call ConsumeEdge
    jnc PlayingState_nop
    push word STATE_PAUSED
    call SetState
    call RenderPlaying
    ret
PlayingState_nop:
    push word KEY_ESCAPE
    call ConsumeEdge
    jnc PlayingState_play
    push word STATE_TITLE
    call SetState
    call RenderPlaying
    ret

PlayingState_play:                          ; (1. wait for the tick: GameMain)
    call DebugKeys              ; F1 / F2 / F3 (listed in the README)
    call UpdateHero             ; 2-3. key table, Mario, tile collision
    call UpdateEnemies          ; 4. enemies and shells
    call UpdateMushrooms        ; 4. mushrooms
    call ResolveCollisions      ; 5. stomp, damage, kick, collect
    call UpdateTimers           ; 6. clock and invulnerability
    call CheckDeathAndFlag      ; 7. death and flag pole
    cmp byte [game_state], STATE_PLAYING
    jne PlayingState_render
    call UpdateCamera           ; 8. camera (Section 5.3)
PlayingState_render:
    call RenderPlaying          ; 9. draw (10. copy: GameMain)
    ret

DebugKeys:
    push cx
    push word SC_F1
    call ConsumeEdge
    jnc DebugKeys_f2
    cmp word [time_left], 5
    jbe DebugKeys_f2
    mov word [time_left], 5
DebugKeys_f2:
    push word SC_F2
    call ConsumeEdge
    jnc DebugKeys_f3
    mov cx, 99
DebugKeys_coin:
    call AddCoin                ; same rule as a real coin (100 -> +1 life)
    loop DebugKeys_coin
DebugKeys_f3:
    push word SC_F3
    call ConsumeEdge
    jnc DebugKeys_out
    cmp byte [form], FORM_SMALL
    jne DebugKeys_out
    push word FORM_SUPER
    call SetForm
DebugKeys_out:
    pop cx
    ret

UpdateTimers:
    push ax
    mov ax, [real_seconds]
    cmp ax, [last_sec]
    je UpdateTimers_inv
    mov [last_sec], ax
    cmp word [time_left], 0
    je UpdateTimers_inv
    dec word [time_left]
    jnz UpdateTimers_inv
    cmp byte [death_pending], 0
    jne UpdateTimers_inv
    mov byte [death_pending], DEATH_ENEMY   ; time up: dies with the hop
UpdateTimers_inv:
    cmp byte [invuln_timer], 0
    je UpdateTimers_out
    dec byte [invuln_timer]
UpdateTimers_out:
    pop ax
    ret

CheckDeathAndFlag:
    cmp word [hero_y], PIT_Y
    jl CheckDeathAndFlag_nopit
    mov byte [death_pending], DEATH_PIT     ; pits kill at any health
CheckDeathAndFlag_nopit:
    cmp byte [death_pending], 0
    je CheckDeathAndFlag_flag
    push word [death_pending]   ; (high byte ignored)
    mov byte [death_pending], 0
    call KillHero
    ret
CheckDeathAndFlag_flag:
    cmp byte [flag_hit], 0
    je CheckDeathAndFlag_out
    call StartWin
CheckDeathAndFlag_out:
    ret

PausedState:
    call RenderPlaying
    push word 96
    push word 74
    push word 128
    push word 52
    push word COL_HUD
    call DrawBox
    push word str_paused
    push word 136
    push word 82
    push word COLOR_YELLOW
    call DrawString
    push word str_resume
    push word 120
    push word 96
    push word COL_TEXT
    call DrawString
    push word str_esc_title
    push word 116
    push word 108
    push word COL_TEXT
    call DrawString

    push word KEY_P
    call ConsumeEdge
    jnc PausedState_esc
    push word STATE_PLAYING
    call SetState
    ret
PausedState_esc:
    push word KEY_ESCAPE
    call ConsumeEdge
    jnc PausedState_ret
    push word STATE_TITLE
    call SetState
PausedState_ret:
    ret
; =====================================================================
; MODULE 15 - WIN, LOSE, RESTART & CLEAN EXIT
; =====================================================================

KillHero:
    push bp
    mov bp, sp
    push ax
    mov ax, [bp+4]
    mov [death_kind], al
    mov word [hero_vx], 0
    mov byte [hero_moving], 0
    mov byte [on_ground], 0     ; jumping pose
    mov byte [invuln_timer], 0
    mov word [dying_timer], 0
    mov word [dying_freeze], 0
    cmp al, DEATH_PIT
    je KillHero_pit                     ; pit: he simply keeps falling
    mov word [hero_vy], 0
    mov word [dying_freeze], DEATH_FREEZE
KillHero_pit:
    push word STATE_DYING
    call SetState
    pop ax
    pop bp
    ret 2

DyingState:
    push ax
    call RenderPlaying          ; enemies and clock are frozen
    inc word [dying_timer]
    cmp word [dying_freeze], 0
    je DyingState_fall
    dec word [dying_freeze]
    jnz DyingState_out
    mov word [hero_vy], DEATH_HOP
    jmp DyingState_out
DyingState_fall:
    mov ax, [hero_vy]
    add ax, DEATH_GRAVITY
    cmp ax, DEATH_MAXFALL
    jle DyingState_vok
    mov ax, DEATH_MAXFALL
DyingState_vok:
    mov [hero_vy], ax
    cmp word [hero_y], DEATH_END_Y
    jge DyingState_below
    call IntegrateY
    jmp DyingState_out
DyingState_below:
    cmp word [dying_timer], DYING_MIN
    jb DyingState_out
    dec byte [hero_lives]
    jz DyingState_over
    mov word [state_timer], LIFELOST_FRAMES
    push word STATE_LIFELOST
    call SetState
    jmp DyingState_out
DyingState_over:
    push word STATE_GAMEOVER
    call SetState
DyingState_out:
    pop ax
    ret

LifeLostState:
    push ax
    push word COLOR_BLACK
    call ClearScreen
    push word 90
    push word 56
    push word 140
    push word 88
    push word COLOR_BLUE
    call DrawBox
    push word str_world_full
    push word 124
    push word 68
    push word COL_TEXT
    call DrawString
    push word 132
    push word 88
    push word sprite_mario_stand
    push word SPRITE_NORMAL
    call DrawSprite
    push word 'x'
    push word 156
    push word 94
    push word COL_TEXT
    call DrawChar
    xor ax, ax
    mov al, [hero_lives]
    push ax
    push word 0
    push word 2
    push word 172
    push word 94
    push word COLOR_YELLOW
    call DrawNum
    push word str_ready
    push word 120
    push word 120
    push word COL_TEXT
    call DrawString

    dec word [state_timer]
    jnz LifeLostState_out
    call ResetLevel             ; score, coins, lives are kept
    push word STATE_PLAYING
    call SetState
LifeLostState_out:
    pop ax
    ret

StartWin:
    push bx
    mov bx, [flag_row]
    cmp bx, MAP_HEIGHT - 1
    jbe StartWin_r
    mov bx, MAP_HEIGHT - 1
StartWin_r:
    shl bx, 1
    push word [flag_points + bx]
    call AddScore
    mov word [hero_x], FLAG_X - 10  ; hands on the pole
    mov byte [hero_xf], 0
    mov word [hero_vx], 0
    mov word [hero_vy], 0
    mov byte [hero_moving], 0
    mov byte [on_ground], 0
    mov byte [invuln_timer], 0
    mov byte [hero_direction], 0
    mov byte [win_phase], 0
    mov byte [hero_hidden], 0
    push word STATE_WINSEQ
    call SetState
    pop bx
    ret

WinSeqState:
    push ax
    push bx
    push dx
    call UpdateCamera
    call RenderPlaying
    cmp byte [win_phase], 0
    jne WinSeqState_walk

    add word [hero_y], WIN_SLIDE    ; slide down
    mov ax, [hero_y]
    add ax, [hero_h]
    cmp ax, BASE_Y
    jl WinSeqState_out
    mov word [hero_x], FLAG_X + 16  ; step off at the base, on the ground
    mov ax, GROUND_Y
    sub ax, [hero_h]
    mov [hero_y], ax
    mov byte [on_ground], 1
    mov byte [win_phase], 1
    mov word [state_timer], WIN_WALK_FRAMES
    jmp WinSeqState_out

WinSeqState_walk:
    mov byte [hero_moving], 1
    cmp word [hero_x], LEVEL_WIDTH - SPRITE_WIDTH
    jge WinSeqState_wt
    inc word [hero_x]
WinSeqState_wt:
    dec word [state_timer]
    jnz WinSeqState_out
    mov byte [hero_hidden], 1   ; through the castle door
    mov ax, [time_left]         ; time bonus = time left x 50
    mov [bonus_time], ax
    mov bx, SCORE_TIME
    mul bx
    mov [bonus_points], ax
    push ax
    call AddScore
    push word STATE_LEVELDONE
    call SetState
WinSeqState_out:
    pop dx
    pop bx
    pop ax
    ret

LevelDoneState:
    push ax
    call RenderPlaying
    push word 60
    push word 36
    push word 200
    push word 124
    push word COL_HUD
    call DrawBox
    push word str_complete
    push word 104
    push word 48
    push word COLOR_YELLOW
    call DrawString

    push word str_coins
    push word 80
    push word 70
    push word COL_TEXT
    call DrawString
    push word 'x'
    push word 192
    push word 70
    push word COLOR_YELLOW
    call DrawChar
    xor ax, ax
    mov al, [coins]
    push ax
    push word 0
    push word 2
    push word 200
    push word 70
    push word COLOR_YELLOW
    call DrawNum

    push word str_timeleft
    push word 80
    push word 84
    push word COL_TEXT
    call DrawString
    push word [bonus_time]
    push word 0
    push word 3
    push word 192
    push word 84
    push word COLOR_YELLOW
    call DrawNum

    push word str_bonus
    push word 80
    push word 98
    push word COL_TEXT
    call DrawString
    push word [bonus_points]
    push word 0
    push word 5
    push word 192
    push word 98
    push word COLOR_YELLOW
    call DrawNum

    push word str_final
    push word 80
    push word 112
    push word COL_TEXT
    call DrawString
    push word [score_lo]
    push word [score_hi]
    push word 6
    push word 184
    push word 112
    push word COLOR_YELLOW
    call DrawNum

    test word [clock_ticks], 16
    jz LevelDoneState_noblink
    push word str_enter
    push word 116
    push word 138
    push word COLOR_LIGHTGREEN
    call DrawString
LevelDoneState_noblink:
    push word SC_ENTER
    call ConsumeEdge
    jnc LevelDoneState_out
    push word STATE_TITLE
    call SetState
LevelDoneState_out:
    pop ax
    ret

GameOverState:
    push ax
    push word COLOR_BLACK
    call ClearScreen
    push word 56
    push word 40
    push word 208
    push word 120
    push word COLOR_RED
    call DrawBox
    push word str_gameover
    push word 124
    push word 54
    push word COLOR_YELLOW
    call DrawString
    push word str_final
    push word 88
    push word 78
    push word COL_TEXT
    call DrawString
    push word [score_lo]
    push word [score_hi]
    push word 6
    push word 184
    push word 78
    push word COLOR_YELLOW
    call DrawNum
    push word str_go_coins
    push word 80
    push word 100
    push word COLOR_YELLOW
    call DrawString
    xor ax, ax
    mov al, [coins]
    push ax
    push word 0
    push word 2
    push word 136
    push word 100
    push word COLOR_YELLOW
    call DrawNum
    push word str_go_time
    push word 172
    push word 100
    push word COLOR_YELLOW
    call DrawString
    push word [time_left]
    push word 0
    push word 3
    push word 220
    push word 100
    push word COLOR_YELLOW
    call DrawNum
    test word [clock_ticks], 16
    jz GameOverState_noblink
    push word str_enter
    push word 116
    push word 134
    push word COLOR_LIGHTGREEN
    call DrawString
GameOverState_noblink:
    push word SC_ENTER
    call ConsumeEdge
    jnc GameOverState_out
    push word STATE_TITLE
    call SetState
GameOverState_out:
    pop ax
    ret

ExitState:
    mov byte [quit_flag], 1
    ret

ResetLevel:
    push ax
    call ResetMap               ; working_map = original_map (REP MOVSB)
    call InitEnemies
    call ClearMushrooms
    call ResetCamera

    mov word [hero_x], HERO_START_X
    mov word [hero_y], HERO_START_Y
    mov byte [hero_xf], 0
    mov byte [hero_yf], 0
    mov word [hero_vx], 0
    mov word [hero_vy], 0
    mov word [hero_h], 16
    mov byte [form], FORM_SMALL
    mov byte [hp], HP_SMALL
    mov byte [invuln_timer], 0
    mov byte [stomp_chain], 0
    mov byte [on_ground], 0
    mov byte [jump_latched], 1  ; Space still held -> no instant jump
    mov byte [hero_direction], 0
    mov byte [hero_moving], 0
    mov byte [hero_hidden], 0
    mov byte [flag_hit], 0
    mov byte [death_pending], 0
    mov byte [win_phase], 0

    mov word [time_left], TIME_START
    mov ax, [real_seconds]
    mov [last_sec], ax
    pop ax
    ret

NewGame:
    mov byte [hero_lives], MAX_LIVES
    mov word [score_lo], 0
    mov word [score_hi], 0
    mov byte [coins], 0
    call ResetLevel
    ret

program_end:
    mov ax, 0x4c00
    int 0x21
