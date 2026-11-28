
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


; COLOUR TABLES
game_colour_table:
    db COL_SKY, COL_GROUND, COL_BRICK, COL_PIPE
    db COL_HERO, COL_ENEMY, COL_TEXT, COL_HUD
 
color_table:
    db COLOR_BLACK, COLOR_BLUE, COLOR_GREEN, COLOR_CYAN
    db COLOR_RED, COLOR_MAGENTA, COLOR_BROWN, COLOR_LIGHTGRAY
    db COLOR_DARKGRAY, COLOR_LIGHTBLUE, COLOR_LIGHTGREEN, COLOR_LIGHTCYAN
    db COLOR_LIGHTRED, COLOR_PINK, COLOR_YELLOW, COLOR_WHITE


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
    ; Level layout (Section 5.15), tile codes of Appendix A.2:
    ;   pits: cols 22-24 (3 wide) and 48-49 (2 wide)
    ;   pipes: cols 30-31 (2 high), cols 46-47 (3 high)
    ;   "?" coin: (5,8) (6,16) (6,26)   "?" mushroom: (6,14) early, (6,38)
    ;   bricks: row 7 cols 8-10, row 6 cols 40-42
    ;   11 coins (some above both pits and high on the blocks)
    ;   4 stair steps cols 50-53, flag pole col 57 rows 2-8 + base block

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
