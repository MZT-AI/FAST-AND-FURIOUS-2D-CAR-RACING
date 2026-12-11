
.386
option casemap:none

INCLUDE Irvine32.inc

INCLUDE Common.inc

; ---------------------------------------------------------
; Windows API declarations

GetModuleHandleA PROTO STDCALL :DWORD
RegisterClassExA PROTO STDCALL :DWORD

CreateWindowExA PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD, \
    :DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD

ShowWindow PROTO STDCALL :DWORD,:DWORD
UpdateWindow PROTO STDCALL :DWORD
GetMessageA PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD
TranslateMessage PROTO STDCALL :DWORD
DispatchMessageA PROTO STDCALL :DWORD

DefWindowProcA PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD

BeginPaint PROTO STDCALL :DWORD,:DWORD
EndPaint PROTO STDCALL :DWORD,:DWORD
GetClientRect PROTO STDCALL :DWORD,:DWORD
CreateCompatibleDC PROTO STDCALL :DWORD
CreateCompatibleBitmap PROTO STDCALL :DWORD,:DWORD,:DWORD
SelectObject PROTO STDCALL :DWORD,:DWORD
DeleteDC PROTO STDCALL :DWORD
BitBlt PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD
StretchBlt PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD
SetStretchBltMode PROTO STDCALL :DWORD,:DWORD
PatBlt PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD
SetProcessDPIAware PROTO STDCALL

SetTimer PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD
KillTimer PROTO STDCALL :DWORD,:DWORD
InvalidateRect PROTO STDCALL :DWORD,:DWORD,:DWORD

PlaySoundA PROTO STDCALL :DWORD,:DWORD,:DWORD
GetTickCount PROTO STDCALL
LoadImageA PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD
DeleteObject PROTO STDCALL :DWORD


; ---------------------------------------------------------
; Constants

WS_OVERLAPPEDWINDOW EQU 00CF0000h
CW_USEDEFAULT       EQU 80000000h
SW_SHOW             EQU 5
SW_MAXIMIZE         EQU 3
COLOR_WINDOW        EQU 5
IMAGE_BITMAP        EQU 0
LR_LOADFROMFILE      EQU 0010h
LR_CREATEDIBSECTION  EQU 2000h
SRCCOPY EQU 00CC0020h
BLACKNESS EQU 00000042h
HALFTONE_MODE EQU 4
COLORONCOLOR_MODE EQU 3

ID_TIMER            EQU 1
TIMER_INTERVAL      EQU RACE_TICK_MS
SND_ASYNC           EQU 0001h
SND_LOOP            EQU 0008h
SND_FILENAME        EQU 20000h

; ---------------------------------------------------------
; Fixed x86 Win32 buffer sizes and field offsets

WNDCLASSEX_SIZE          EQU 48
WNDCLASSEX_CBSIZE        EQU 0
WNDCLASSEX_STYLE         EQU 4
WNDCLASSEX_WNDPROC       EQU 8
WNDCLASSEX_CBCLSEXTRA    EQU 12
WNDCLASSEX_CBWNDEXTRA    EQU 16
WNDCLASSEX_HINSTANCE     EQU 20
WNDCLASSEX_HICON         EQU 24
WNDCLASSEX_HCURSOR       EQU 28
WNDCLASSEX_HBRBACKGROUND EQU 32
WNDCLASSEX_MENUNAME      EQU 36
WNDCLASSEX_CLASSNAME     EQU 40
WNDCLASSEX_HICONSM       EQU 44

MESSAGE_BUFFER_SIZE     EQU 28
RECT_BUFFER_SIZE        EQU 16
RECT_LEFT_OFFSET        EQU 0
RECT_TOP_OFFSET         EQU 4
RECT_RIGHT_OFFSET       EQU 8
RECT_BOTTOM_OFFSET      EQU 12
PAINT_BUFFER_SIZE       EQU 64

; ---------------------------------------------------------
; Data

.data

className BYTE "FastFurious2DWindow",0
windowTitle BYTE "FAST & FURIOUS - 2D RACING",0

musicFile BYTE "Songs\Vicetone_Nevada_Slowed_Reverb.wav",0
posterPath BYTE "Assets\poster.bmp",0
carSelectionPath BYTE "Assets\menu_car_select.bmp",0
trackSelectionPath BYTE "Assets\menu_track_select.bmp",0
grassTrackPath BYTE "Assets\track_grassland.bmp",0
desertTrackPath BYTE "Assets\track_desert.bmp",0
skylineSpritePath BYTE "Assets\sprite_skyline.bmp",0
chargerSpritePath BYTE "Assets\sprite_charger.bmp",0
supraSpritePath BYTE "Assets\sprite_supra.bmp",0
eclipseSpritePath BYTE "Assets\sprite_eclipse.bmp",0
rx7SpritePath BYTE "Assets\sprite_rx7.bmp",0

ALIGN 4
wc BYTE WNDCLASSEX_SIZE DUP(0)
msg BYTE MESSAGE_BUFFER_SIZE DUP(0)
ps BYTE PAINT_BUFFER_SIZE DUP(0)
clientRectBuffer BYTE RECT_BUFFER_SIZE DUP(0)

hInstance DWORD 0
hWndMain DWORD 0

; ---------------------------------------------------------
; Shared game state

gScreen DWORD SCREEN_MENU
gLevel DWORD 0
gCar DWORD 0
gLap DWORD 1
gScore DWORD 0
gCoinsCollected DWORD 0
gPenaltyPoints DWORD 0
gCollisionCount DWORD 0
gBoundaryHitCount DWORD 0
gHighScore DWORD 0

gPlayerX DWORD PLAYER_START_X
gPlayerY DWORD PLAYER_START_Y
gPlayerSpeed DWORD 0
gPlayerSpeedExtra DWORD 0
gPlayerSlowTicks DWORD 0

gPaused DWORD 0
gRaceTicks DWORD 0
gLastUpdateTick DWORD 0
gRaceTimeAccumulator DWORD 0
gBoostTicks DWORD 0
gRandomSeed DWORD 1234567

gRaceOver DWORD 0

gKeyW DWORD 0
gKeyA DWORD 0
gKeyS DWORD 0
gKeyD DWORD 0

gMusicStarted DWORD 0
gPoster DWORD 0
gWindow DWORD 0
gLogicalBufferDC DWORD 0
gLogicalBufferBitmap DWORD 0
gLogicalBufferOldBitmap DWORD 0
gPresentBufferDC DWORD 0
gPresentBufferBitmap DWORD 0
gPresentBufferOldBitmap DWORD 0
gPresentBufferWidth DWORD 0
gPresentBufferHeight DWORD 0
gCarSelectionBitmap DWORD 0
gTrackSelectionBitmap DWORD 0
gGrassTrackBitmap DWORD 0
gDesertTrackBitmap DWORD 0
gCarSpriteHandles DWORD 0,0,0,0,0
gDriverName BYTE MAX_DRIVER_NAME+1 DUP(0)
gHighScoreName BYTE MAX_DRIVER_NAME+1 DUP(0)

; Four opponents
gOpponentX DWORD 350,430,550,640
gOpponentY DWORD PLAYER_START_Y,PLAYER_START_Y,PLAYER_START_Y,PLAYER_START_Y
gOpponentScore DWORD 0,0,0,0
gOpponentSpeed DWORD 11,12,13,14
gOpponentLane DWORD 0,1,3,4
gOpponentTargetX DWORD 350,430,550,640
gOpponentLaneCooldown DWORD 0,0,0,0
gOpponentSpeedCooldown DWORD 0,0,0,0
gOpponentCruiseSpeed DWORD 11,12,13,14
gOpponentSlowTicks DWORD 0,0,0,0
gOpponentBoostTicks DWORD 0,0,0,0
gOpponentCar DWORD 1,2,3,4

; Maximum level capacity: fourteen coins.
gCoinX DWORD MAX_COINS DUP(0)
gCoinY DWORD MAX_COINS DUP(0)
gCoinActive DWORD MAX_COINS DUP(0)

; Maximum level capacity: ten obstacles for the desert track.
gObstacleX DWORD MAX_OBSTACLES DUP(0)
gObstacleY DWORD MAX_OBSTACLES DUP(0)
gObstacleActive DWORD MAX_OBSTACLES DUP(0)

; Two speed boosters per lap.
gBoosterX DWORD MAX_BOOSTERS DUP(0)
gBoosterY DWORD MAX_BOOSTERS DUP(0)
gBoosterActive DWORD MAX_BOOSTERS DUP(0)

; Sorted result values
gSortedScores DWORD 0,0,0,0,0
gSortedNames DWORD 0,0,0,0,0

gMenuChoice DWORD 0
gResultsChoice DWORD 0
gCountdownTicks DWORD 0
gPlayerProgress DWORD 0
gOpponentProgress DWORD 0,0,0,0
gOpponentLap DWORD 0,0,0,0
gPlayerFinished DWORD 0
gOpponentFinished DWORD 0,0,0,0
gFinishCount DWORD 0
gRoadOffset DWORD 0
gSceneryOffset DWORD 0
gRoadLeft DWORD ROAD_LEFT
gRoadRight DWORD ROAD_RIGHT
gLapDistance DWORD LEVEL1_LAP_DISTANCE
gRaceDistance DWORD 0
gCoinCount DWORD 8
gObstacleCount DWORD 3
gBoosterCount DWORD 2
gPlayerPosition DWORD 0
gBoundaryCooldown DWORD 0
gOpponentHitCooldown DWORD 0,0,0,0

; ---------------------------------------------------------
; Code

.code

PUBLIC main

PUBLIC gScreen
PUBLIC gLevel
PUBLIC gCar
PUBLIC gLap
PUBLIC gScore
PUBLIC gCoinsCollected
PUBLIC gPenaltyPoints
PUBLIC gCollisionCount
PUBLIC gBoundaryHitCount
PUBLIC gHighScore
PUBLIC gHighScoreName
PUBLIC gPlayerX
PUBLIC gPlayerY
PUBLIC gPlayerSpeed
PUBLIC gPlayerSpeedExtra
PUBLIC gPlayerSlowTicks
PUBLIC gPaused
PUBLIC gRaceTicks
PUBLIC gLastUpdateTick
PUBLIC gRaceTimeAccumulator
PUBLIC gBoostTicks
PUBLIC gRandomSeed
PUBLIC gOpponentX
PUBLIC gOpponentY
PUBLIC gOpponentScore
PUBLIC gOpponentSpeed
PUBLIC gOpponentLane
PUBLIC gOpponentTargetX
PUBLIC gOpponentLaneCooldown
PUBLIC gOpponentSpeedCooldown
PUBLIC gOpponentCruiseSpeed
PUBLIC gOpponentSlowTicks
PUBLIC gOpponentBoostTicks
PUBLIC gCoinX
PUBLIC gCoinY
PUBLIC gCoinActive
PUBLIC gObstacleX
PUBLIC gObstacleY
PUBLIC gObstacleActive
PUBLIC gBoosterX
PUBLIC gBoosterY
PUBLIC gBoosterActive
PUBLIC gRaceOver
PUBLIC gKeyW
PUBLIC gKeyA
PUBLIC gKeyS
PUBLIC gKeyD
PUBLIC gMusicStarted
PUBLIC gPoster
PUBLIC gWindow
PUBLIC gCarSelectionBitmap
PUBLIC gTrackSelectionBitmap
PUBLIC gGrassTrackBitmap
PUBLIC gDesertTrackBitmap
PUBLIC gCarSpriteHandles
PUBLIC gDriverName
PUBLIC gSortedScores
PUBLIC gSortedNames
PUBLIC gMenuChoice
PUBLIC gResultsChoice
PUBLIC gCountdownTicks
PUBLIC gPlayerProgress
PUBLIC gOpponentProgress
PUBLIC gOpponentLap
PUBLIC gPlayerFinished
PUBLIC gOpponentFinished
PUBLIC gFinishCount
PUBLIC gRoadOffset
PUBLIC gRoadLeft
PUBLIC gRoadRight
PUBLIC gLapDistance
PUBLIC gRaceDistance
PUBLIC gCoinCount
PUBLIC gObstacleCount
PUBLIC gBoosterCount
PUBLIC gPlayerPosition
PUBLIC gBoundaryCooldown
PUBLIC gOpponentHitCooldown
PUBLIC gOpponentCar
PUBLIC gSceneryOffset

; ---------------------------------------------------------
; Window procedure

ReleaseBitmapHandle PROC STDCALL USES eax, bitmapHandle:DWORD

    mov eax, bitmapHandle
    test eax, eax
    jz releaseBitmapDone
    INVOKE DeleteObject, eax

releaseBitmapDone:
    ret

ReleaseBitmapHandle ENDP

CleanupArtAssets PROC STDCALL USES eax

    LOCAL spriteIndex:DWORD

    INVOKE ReleaseBitmapHandle, gPoster
    mov gPoster, 0
    INVOKE ReleaseBitmapHandle, gCarSelectionBitmap
    mov gCarSelectionBitmap, 0
    INVOKE ReleaseBitmapHandle, gTrackSelectionBitmap
    mov gTrackSelectionBitmap, 0
    INVOKE ReleaseBitmapHandle, gGrassTrackBitmap
    mov gGrassTrackBitmap, 0
    INVOKE ReleaseBitmapHandle, gDesertTrackBitmap
    mov gDesertTrackBitmap, 0

    mov spriteIndex, 0
cleanupSprites:
    cmp spriteIndex, 5
    jge cleanupArtDone
    mov eax, spriteIndex
    mov eax, DWORD PTR [gCarSpriteHandles + eax*4]
    INVOKE ReleaseBitmapHandle, eax
    mov eax, spriteIndex
    mov DWORD PTR [gCarSpriteHandles + eax*4], 0
    inc spriteIndex
    jmp cleanupSprites

cleanupArtDone:
    ret

CleanupArtAssets ENDP

ReleasePresentBuffer PROC STDCALL USES ebx

    cmp gPresentBufferDC, 0
    je releasePresentReset
    mov ebx, gPresentBufferDC
    INVOKE SelectObject, ebx, gPresentBufferOldBitmap
    INVOKE DeleteObject, gPresentBufferBitmap
    INVOKE DeleteDC, ebx

releasePresentReset:
    mov gPresentBufferDC, 0
    mov gPresentBufferBitmap, 0
    mov gPresentBufferOldBitmap, 0
    mov gPresentBufferWidth, 0
    mov gPresentBufferHeight, 0
    ret

ReleasePresentBuffer ENDP

ReleaseFrameBuffers PROC STDCALL USES ebx

    INVOKE ReleasePresentBuffer
    cmp gLogicalBufferDC, 0
    je releaseLogicalReset
    mov ebx, gLogicalBufferDC
    INVOKE SelectObject, ebx, gLogicalBufferOldBitmap
    INVOKE DeleteObject, gLogicalBufferBitmap
    INVOKE DeleteDC, ebx

releaseLogicalReset:
    mov gLogicalBufferDC, 0
    mov gLogicalBufferBitmap, 0
    mov gLogicalBufferOldBitmap, 0
    ret

ReleaseFrameBuffers ENDP

EnsureFrameBuffers PROC STDCALL USES ebx,
    sourceHdc:DWORD, targetWidth:DWORD, targetHeight:DWORD

    LOCAL newDC:DWORD
    LOCAL newBitmap:DWORD
    LOCAL oldBitmap:DWORD

    cmp gLogicalBufferDC, 0
    jne ensurePresentBuffer

    INVOKE CreateCompatibleDC, sourceHdc
    mov newDC, eax
    test eax, eax
    jz ensureBuffersFailed
    INVOKE CreateCompatibleBitmap, sourceHdc, 1000, 700
    mov newBitmap, eax
    test eax, eax
    jz ensureDeleteLogicalDC
    INVOKE SelectObject, newDC, newBitmap
    mov oldBitmap, eax
    test eax, eax
    jz ensureDeleteLogicalBitmap
    mov eax, newDC
    mov gLogicalBufferDC, eax
    mov eax, newBitmap
    mov gLogicalBufferBitmap, eax
    mov eax, oldBitmap
    mov gLogicalBufferOldBitmap, eax

ensurePresentBuffer:
    cmp gPresentBufferDC, 0
    je ensureCreatePresentBuffer
    mov eax, targetWidth
    cmp eax, gPresentBufferWidth
    jne ensureResizePresentBuffer
    mov eax, targetHeight
    cmp eax, gPresentBufferHeight
    je ensureBuffersReady

ensureResizePresentBuffer:
    INVOKE ReleasePresentBuffer

ensureCreatePresentBuffer:
    INVOKE CreateCompatibleDC, sourceHdc
    mov newDC, eax
    test eax, eax
    jz ensureBuffersFailed
    INVOKE CreateCompatibleBitmap, sourceHdc, targetWidth, targetHeight
    mov newBitmap, eax
    test eax, eax
    jz ensureDeletePresentDC
    INVOKE SelectObject, newDC, newBitmap
    mov oldBitmap, eax
    test eax, eax
    jz ensureDeletePresentBitmap
    mov eax, newDC
    mov gPresentBufferDC, eax
    mov eax, newBitmap
    mov gPresentBufferBitmap, eax
    mov eax, oldBitmap
    mov gPresentBufferOldBitmap, eax
    mov eax, targetWidth
    mov gPresentBufferWidth, eax
    mov eax, targetHeight
    mov gPresentBufferHeight, eax

ensureBuffersReady:
    mov eax, 1
    ret

ensureDeletePresentBitmap:
    INVOKE DeleteObject, newBitmap
ensureDeletePresentDC:
    INVOKE DeleteDC, newDC
    jmp ensureBuffersFailed

ensureDeleteLogicalBitmap:
    INVOKE DeleteObject, newBitmap
ensureDeleteLogicalDC:
    INVOKE DeleteDC, newDC
ensureBuffersFailed:
    xor eax, eax
    ret

EnsureFrameBuffers ENDP

WndProc PROC STDCALL USES ebx, hWnd:DWORD, uMsg:DWORD, wParam:DWORD, lParam:DWORD

    LOCAL hdc:DWORD
    LOCAL paintWidth:DWORD
    LOCAL paintHeight:DWORD
    LOCAL renderWidth:DWORD
    LOCAL renderHeight:DWORD
    LOCAL renderLeft:DWORD
    LOCAL renderTop:DWORD
    LOCAL oldStretchMode:DWORD
    LOCAL timerNow:DWORD

    cmp uMsg, WM_ERASEBKGND
    je windowEraseBackground

    cmp uMsg, WM_PAINT
    je windowPaint

    cmp uMsg, WM_TIMER
    je windowTimer

    cmp uMsg, WM_KEYDOWN
    je windowKeyDown

    cmp uMsg, WM_CHAR
    je windowChar

    cmp uMsg, WM_KEYUP
    je windowKeyUp

    cmp uMsg, WM_DESTROY
    je windowDestroy

    INVOKE DefWindowProcA, hWnd, uMsg, wParam, lParam
    ret

windowPaint:

    INVOKE BeginPaint, hWnd, ADDR ps
    mov hdc, eax

    INVOKE GetClientRect, hWnd, ADDR clientRectBuffer
    test eax, eax
    jz paintDirect

    mov eax, DWORD PTR [clientRectBuffer + RECT_RIGHT_OFFSET]
    sub eax, DWORD PTR [clientRectBuffer + RECT_LEFT_OFFSET]
    mov paintWidth, eax
    mov eax, DWORD PTR [clientRectBuffer + RECT_BOTTOM_OFFSET]
    sub eax, DWORD PTR [clientRectBuffer + RECT_TOP_OFFSET]
    mov paintHeight, eax
    cmp paintWidth, 0
    jle paintDirect
    cmp paintHeight, 0
    jle paintDirect

    ; Keep both compatible bitmaps between frames. Recreating a pair of
    ; full-window surfaces on every 16 ms timer tick caused visible hitching.
    INVOKE EnsureFrameBuffers, hdc, paintWidth, paintHeight
    test eax, eax
    jz paintDirect

    INVOKE DrawScene, gLogicalBufferDC

    ; Fit the logical 10:7 canvas while preserving its aspect ratio.
    mov eax, paintWidth
    imul eax, 700
    mov ebx, paintHeight
    imul ebx, 1000
    cmp eax, ebx
    jg paintFitByHeight

    mov eax, paintWidth
    mov renderWidth, eax
    imul eax, 700
    xor edx, edx
    mov ebx, 1000
    div ebx
    mov renderHeight, eax
    jmp paintCenterRender

paintFitByHeight:
    mov eax, paintHeight
    mov renderHeight, eax
    imul eax, 1000
    xor edx, edx
    mov ebx, 700
    div ebx
    mov renderWidth, eax

paintCenterRender:
    mov eax, paintWidth
    sub eax, renderWidth
    shr eax, 1
    mov renderLeft, eax
    mov eax, paintHeight
    sub eax, renderHeight
    shr eax, 1
    mov renderTop, eax

    ; Compose the letterbox and scaled frame offscreen, then present it.
    INVOKE PatBlt, gPresentBufferDC, 0, 0, \
        paintWidth, paintHeight, BLACKNESS
    ; Use smooth resampling for static photo/menu art. The animated pixel-art
    ; race stays on the faster nearest-color path.
    cmp gScreen, SCREEN_RACE
    jne paintHighQualityScale
    cmp gPaused, 0
    jne paintHighQualityScale
    INVOKE SetStretchBltMode, gPresentBufferDC, COLORONCOLOR_MODE
    jmp paintScaleModeReady

paintHighQualityScale:
    INVOKE SetStretchBltMode, gPresentBufferDC, HALFTONE_MODE

paintScaleModeReady:
    mov oldStretchMode, eax
    INVOKE StretchBlt, gPresentBufferDC, renderLeft, renderTop, \
        renderWidth, renderHeight, gLogicalBufferDC, 0, 0, 1000, 700, SRCCOPY
    cmp oldStretchMode, 0
    jle paintPresentFrame
    INVOKE SetStretchBltMode, gPresentBufferDC, oldStretchMode

paintPresentFrame:
    INVOKE BitBlt, hdc, 0, 0, paintWidth, paintHeight, \
        gPresentBufferDC, 0, 0, SRCCOPY
    jmp paintComplete

paintDirect:
    INVOKE DrawScene, hdc

paintComplete:

    INVOKE EndPaint, hWnd, ADDR ps

    xor eax, eax
    ret

windowEraseBackground:
    mov eax, 1
    ret

windowTimer:

    ; A WM_TIMER can be delayed by Windows while GDI paints. Use elapsed time
    ; to catch up a few fixed simulation steps instead of slowing the race.
    cmp gScreen, SCREEN_RACE
    je timerRaceScreen
    mov gLastUpdateTick, 0
    mov gRaceTimeAccumulator, 0
    jmp timerDone

timerRaceScreen:
    cmp gPaused, 0
    je timerRaceActive
    INVOKE GetTickCount
    mov gLastUpdateTick, eax
    mov gRaceTimeAccumulator, 0
    jmp timerDone

timerRaceActive:
    INVOKE GetTickCount
    mov timerNow, eax
    mov eax, gLastUpdateTick
    test eax, eax
    jnz timerComputeElapsed
    mov eax, timerNow
    mov gLastUpdateTick, eax
    jmp timerDone

timerComputeElapsed:
    mov ebx, timerNow
    sub ebx, eax
    mov eax, timerNow
    mov gLastUpdateTick, eax
    mov eax, gRaceTimeAccumulator
    add eax, ebx
    cmp eax, 64
    jbe timerStoreElapsed
    mov eax, 64
timerStoreElapsed:
    mov gRaceTimeAccumulator, eax
    xor ebx, ebx

timerCatchUpLoop:
    cmp gRaceTimeAccumulator, RACE_TICK_MS
    jb timerCatchUpDone
    INVOKE UpdateGame
    sub gRaceTimeAccumulator, RACE_TICK_MS
    inc ebx
    cmp ebx, 4
    jge timerCatchUpDone
    cmp gScreen, SCREEN_RACE
    jne timerCatchUpDone
    cmp gPaused, 0
    je timerCatchUpLoop

timerCatchUpDone:
    test ebx, ebx
    jz timerDone
    INVOKE InvalidateRect, hWnd, 0, 0

timerDone:
    xor eax, eax
    ret

windowKeyDown:

    ; W/A/S/D are car controls ONLY during a race.
    cmp gScreen, SCREEN_RACE
    jne handleMenuKeys

    cmp wParam, VK_W
    jne raceKeyA
    mov gKeyW, 1
    jmp keyDone

raceKeyA:
    cmp wParam, VK_A
    jne raceKeyS
    mov gKeyA, 1
    jmp keyDone

raceKeyS:
    cmp wParam, VK_S
    jne raceKeyD
    mov gKeyS, 1
    mov gPlayerSpeed, 0
    mov gPlayerSpeedExtra, 0
    jmp keyDone

raceKeyD:
    cmp wParam, VK_D
    jne handleRaceOtherKeys
    mov gKeyD, 1
    jmp keyDone

handleRaceOtherKeys:
    INVOKE HandleGameKey, wParam
    jmp keyDone

handleMenuKeys:
    INVOKE HandleGameKey, wParam

keyDone:
    INVOKE InvalidateRect, hWnd, 0, 0
    xor eax, eax
    ret

windowChar:
    cmp gScreen, SCREEN_NAME
    jne windowCharDone
    INVOKE HandleNameChar, wParam
    INVOKE InvalidateRect, hWnd, 0, 0
windowCharDone:
    xor eax, eax
    ret

windowKeyUp:

    INVOKE HandleKeyUp, wParam

    xor eax, eax
    ret

windowDestroy:

    INVOKE KillTimer, hWnd, ID_TIMER

    INVOKE PlaySoundA, 0, 0, 0
    INVOKE ReleaseFrameBuffers
    INVOKE CleanupBitmapCache
    INVOKE CleanupArtAssets

    INVOKE PostQuitMessage, 0

    xor eax, eax
    ret

WndProc ENDP

; ---------------------------------------------------------
; Main

main PROC

    ; Prevent Windows display scaling from clipping the fixed-coordinate UI.
    INVOKE SetProcessDPIAware

    ; Set initial random seed
    INVOKE GetTickCount
    mov gRandomSeed, eax
    INVOKE LoadHighScore

    INVOKE GetModuleHandleA, 0
    mov hInstance, eax

    ; Register window class
    mov DWORD PTR [wc + WNDCLASSEX_CBSIZE], WNDCLASSEX_SIZE
    mov DWORD PTR [wc + WNDCLASSEX_STYLE], 0
    mov DWORD PTR [wc + WNDCLASSEX_WNDPROC], OFFSET WndProc
    mov DWORD PTR [wc + WNDCLASSEX_CBCLSEXTRA], 0
    mov DWORD PTR [wc + WNDCLASSEX_CBWNDEXTRA], 0
    mov eax, hInstance
    mov DWORD PTR [wc + WNDCLASSEX_HINSTANCE], eax
    mov DWORD PTR [wc + WNDCLASSEX_HICON], 0
    mov DWORD PTR [wc + WNDCLASSEX_HCURSOR], 0
    mov DWORD PTR [wc + WNDCLASSEX_HBRBACKGROUND], COLOR_WINDOW + 1
    mov DWORD PTR [wc + WNDCLASSEX_MENUNAME], 0
    mov DWORD PTR [wc + WNDCLASSEX_CLASSNAME], OFFSET className
    mov DWORD PTR [wc + WNDCLASSEX_HICONSM], 0

    INVOKE RegisterClassExA, ADDR wc

    ; Create window
    INVOKE CreateWindowExA, 0, ADDR className, ADDR windowTitle, \
        WS_OVERLAPPEDWINDOW, CW_USEDEFAULT, CW_USEDEFAULT, \
        1016, 739, 0, 0, hInstance, 0

    mov hWndMain, eax
    mov gWindow, eax

    cmp eax, 0
    je mainExit

    ; Load menu, track, and car art as GDI-compatible BMP assets.
    INVOKE LoadImageA, 0, ADDR posterPath, IMAGE_BITMAP, 0, 0, \
        LR_LOADFROMFILE OR LR_CREATEDIBSECTION
    mov gPoster, eax

    INVOKE LoadImageA, 0, ADDR carSelectionPath, IMAGE_BITMAP, 0, 0, \
        LR_LOADFROMFILE OR LR_CREATEDIBSECTION
    mov gCarSelectionBitmap, eax

    INVOKE LoadImageA, 0, ADDR trackSelectionPath, IMAGE_BITMAP, 0, 0, \
        LR_LOADFROMFILE OR LR_CREATEDIBSECTION
    mov gTrackSelectionBitmap, eax

    INVOKE LoadImageA, 0, ADDR grassTrackPath, IMAGE_BITMAP, 0, 0, \
        LR_LOADFROMFILE OR LR_CREATEDIBSECTION
    mov gGrassTrackBitmap, eax

    INVOKE LoadImageA, 0, ADDR desertTrackPath, IMAGE_BITMAP, 0, 0, \
        LR_LOADFROMFILE OR LR_CREATEDIBSECTION
    mov gDesertTrackBitmap, eax

    INVOKE LoadImageA, 0, ADDR skylineSpritePath, IMAGE_BITMAP, 0, 0, \
        LR_LOADFROMFILE OR LR_CREATEDIBSECTION
    mov gCarSpriteHandles, eax

    INVOKE LoadImageA, 0, ADDR chargerSpritePath, IMAGE_BITMAP, 0, 0, \
        LR_LOADFROMFILE OR LR_CREATEDIBSECTION
    mov gCarSpriteHandles+4, eax

    INVOKE LoadImageA, 0, ADDR supraSpritePath, IMAGE_BITMAP, 0, 0, \
        LR_LOADFROMFILE OR LR_CREATEDIBSECTION
    mov gCarSpriteHandles+8, eax

    INVOKE LoadImageA, 0, ADDR eclipseSpritePath, IMAGE_BITMAP, 0, 0, \
        LR_LOADFROMFILE OR LR_CREATEDIBSECTION
    mov gCarSpriteHandles+12, eax

    INVOKE LoadImageA, 0, ADDR rx7SpritePath, IMAGE_BITMAP, 0, 0, \
        LR_LOADFROMFILE OR LR_CREATEDIBSECTION
    mov gCarSpriteHandles+16, eax

    ; Start looping the soundtrack before the first menu paint.
    INVOKE PlaySoundA, ADDR musicFile, 0, \
        SND_FILENAME OR SND_ASYNC OR SND_LOOP
    test eax, eax
    jz musicFailed
    mov gMusicStarted, 1
    jmp musicDone

musicFailed:
    mov gMusicStarted, 0

musicDone:
    INVOKE ShowWindow, hWndMain, SW_MAXIMIZE
    INVOKE UpdateWindow, hWndMain

    ; Start timer
    INVOKE SetTimer, hWndMain, ID_TIMER, TIMER_INTERVAL, 0

messageLoop:
    INVOKE GetMessageA, ADDR msg, 0, 0, 0

    cmp eax, 0
    jle mainExit

    INVOKE TranslateMessage, ADDR msg
    INVOKE DispatchMessageA, ADDR msg
    jmp messageLoop

mainExit:
    exit

main ENDP
END main