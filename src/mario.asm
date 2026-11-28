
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
