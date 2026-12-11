
; MASM x86 + Irvine32 + Windows GDI

.386
option casemap:none

INCLUDE Irvine32.inc
INCLUDE Common.inc

; Shared state is defined by Main.asm.
EXTERN gScreen:DWORD
EXTERN gLevel:DWORD
EXTERN gCar:DWORD
EXTERN gLap:DWORD
EXTERN gScore:DWORD
EXTERN gCoinsCollected:DWORD
EXTERN gPenaltyPoints:DWORD
EXTERN gCollisionCount:DWORD
EXTERN gBoundaryHitCount:DWORD
EXTERN gHighScore:DWORD
EXTERN gHighScoreName:BYTE
EXTERN gPlayerX:DWORD
EXTERN gPlayerY:DWORD
EXTERN gPlayerSpeed:DWORD
EXTERN gPlayerSpeedExtra:DWORD
EXTERN gPaused:DWORD
EXTERN gRaceTicks:DWORD
EXTERN gBoostTicks:DWORD
EXTERN gRandomSeed:DWORD
EXTERN gOpponentX:DWORD
EXTERN gOpponentY:DWORD
EXTERN gOpponentScore:DWORD
EXTERN gOpponentSpeed:DWORD
EXTERN gOpponentLane:DWORD
EXTERN gOpponentTargetX:DWORD
EXTERN gOpponentLaneCooldown:DWORD
EXTERN gOpponentSpeedCooldown:DWORD
EXTERN gOpponentCruiseSpeed:DWORD
EXTERN gOpponentSlowTicks:DWORD
EXTERN gOpponentBoostTicks:DWORD
EXTERN gCoinX:DWORD
EXTERN gCoinY:DWORD
EXTERN gCoinActive:DWORD
EXTERN gObstacleX:DWORD
EXTERN gObstacleY:DWORD
EXTERN gObstacleActive:DWORD
EXTERN gBoosterX:DWORD
EXTERN gBoosterY:DWORD
EXTERN gBoosterActive:DWORD
EXTERN gRaceOver:DWORD
EXTERN gKeyW:DWORD
EXTERN gKeyA:DWORD
EXTERN gKeyS:DWORD
EXTERN gKeyD:DWORD
EXTERN gMusicStarted:DWORD
EXTERN gPoster:DWORD
EXTERN gWindow:DWORD
EXTERN gCarSelectionBitmap:DWORD
EXTERN gTrackSelectionBitmap:DWORD
EXTERN gGrassTrackBitmap:DWORD
EXTERN gDesertTrackBitmap:DWORD
EXTERN gCarSpriteHandles:DWORD
EXTERN gOpponentCar:DWORD
EXTERN gRoadOffset:DWORD
EXTERN gSceneryOffset:DWORD
EXTERN gDriverName:BYTE
EXTERN gSortedScores:DWORD
EXTERN gSortedNames:DWORD
EXTERN gMenuChoice:DWORD
EXTERN gResultsChoice:DWORD
EXTERN gCountdownTicks:DWORD
EXTERN gPlayerProgress:DWORD
EXTERN gOpponentProgress:DWORD
EXTERN gOpponentLap:DWORD
EXTERN gPlayerFinished:DWORD
EXTERN gOpponentFinished:DWORD
EXTERN gFinishCount:DWORD
EXTERN gRoadLeft:DWORD
EXTERN gRoadRight:DWORD
EXTERN gLapDistance:DWORD
EXTERN gRaceDistance:DWORD
EXTERN gCoinCount:DWORD
EXTERN gObstacleCount:DWORD
EXTERN gBoosterCount:DWORD
EXTERN gPlayerSlowTicks:DWORD
EXTERN gPlayerPosition:DWORD
EXTERN gBoundaryCooldown:DWORD
EXTERN gOpponentHitCooldown:DWORD
EXTERN carTopSpeedKmh:DWORD

; Windows GDI functions
CreateSolidBrush PROTO STDCALL :DWORD
GetStockObject PROTO STDCALL :DWORD
SetDCBrushColor PROTO STDCALL :DWORD,:DWORD
SelectObject PROTO STDCALL :DWORD,:DWORD
DeleteObject PROTO STDCALL :DWORD
Rectangle PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD,:DWORD
Ellipse PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD,:DWORD
Polygon PROTO STDCALL :DWORD,:DWORD,:DWORD
TextOutA PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD,:DWORD
SetBkMode PROTO STDCALL :DWORD,:DWORD
GetModuleHandleA PROTO STDCALL :DWORD
GetProcAddress PROTO STDCALL :DWORD,:DWORD
CreateCompatibleDC PROTO STDCALL :DWORD
DeleteDC PROTO STDCALL :DWORD
StretchBlt PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD
TransparentBlt PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD
SetStretchBltMode PROTO STDCALL :DWORD,:DWORD
SetBrushOrgEx PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD
DrawCheckeredFinishLine PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD
DrawCoinSprite PROTO STDCALL :DWORD,:DWORD,:DWORD
DrawObstacleSprite PROTO STDCALL :DWORD,:DWORD,:DWORD
DrawBoosterSprite PROTO STDCALL :DWORD,:DWORD,:DWORD

TRANSPARENT_MODE EQU 1
SRCCOPY EQU 00CC0020h
HALFTONE_MODE EQU 4
COLORONCOLOR_MODE EQU 3
SPRITE_KEY_MAGENTA EQU 00FF00FFh
DC_BRUSH EQU 18
CAR_SPRITE_SOURCE_WIDTH EQU 1154
CAR_SPRITE_SOURCE_HEIGHT EQU 1363
CHARGER_SOURCE_X EQU 298
CHARGER_SOURCE_Y EQU 78
CHARGER_SOURCE_WIDTH EQU 592
CHARGER_SOURCE_HEIGHT EQU 1124
TRACK_SOURCE_WIDTH EQU 512
TRACK_SOURCE_HEIGHT EQU 1536
CAR_SELECTION_SOURCE_WIDTH EQU 1774
CAR_SELECTION_SOURCE_HEIGHT EQU 887
TRACK_SELECTION_SOURCE_WIDTH EQU 2048
TRACK_SELECTION_SOURCE_HEIGHT EQU 1143
BITMAP_CACHE_SIZE EQU 16

.data

cachedBitmapHandles DWORD BITMAP_CACHE_SIZE DUP(0)
cachedBitmapDCs DWORD BITMAP_CACHE_SIZE DUP(0)
cachedBitmapOldObjects DWORD BITMAP_CACHE_SIZE DUP(0)

gdiName BYTE "gdi32.dll",0
setTextColorName BYTE "SetTextColor",0
setTextColorAddress DWORD 0

textBuffer BYTE 32 DUP(0)

menuTitle BYTE "FAST & FURIOUS",0
menuSubtitle BYTE "2D STREET RACING",0
menuStart BYTE "START RACE",0
menuHelp BYTE "INSTRUCTIONS",0
menuExit BYTE "EXIT GAME",0
menuArrow BYTE "> ",0
highScoreLabel BYTE "HIGH SCORE:",0
highScoreValueLabel BYTE "SCORE:",0

levelTitle BYTE "SELECT YOUR TRACK",0
grassText BYTE "GRASSLAND",0
desertText BYTE "DESERT",0
selectText BYTE "LEFT / RIGHT TO SELECT - ENTER TO CONFIRM",0
backText BYTE "ESC: BACK",0
nameEntryTitle BYTE "DRIVER NAME",0
nameEntryPrompt BYTE "ENTER YOUR NAME BEFORE THE RACE",0
nameEntryPlaceholder BYTE "TYPE HERE...",0
nameEntryContinue BYTE "ENTER: CONTINUE   ESC: BACK",0

carTitle BYTE "SELECT YOUR CAR",0
maxSpeedLabel BYTE "BOOSTED TOP SPEED:",0
car1 BYTE "NISSAN SKYLINE GT-R R34",0
car2 BYTE "DODGE CHARGER R/T 1970",0
car3 BYTE "TOYOTA SUPRA MK4",0
car4 BYTE "MITSUBISHI ECLIPSE GSX",0
car5 BYTE "MAZDA RX-7 FD",0
carModelLabels DWORD OFFSET car1, OFFSET car2, OFFSET car3, \
                     OFFSET car4, OFFSET car5

raceTitle BYTE "FAST & FURIOUS RACING",0
levelOneText BYTE "LEVEL 1",0
levelTwoText BYTE "LEVEL 2",0
lapText BYTE "LAP:",0
scoreText BYTE "SCORE:",0
speedText BYTE "SPEED:",0
timeText BYTE "TIME:",0
speedUnit BYTE "KM/H",0
secondsUnit BYTE "SEC",0
lapSuffix BYTE "/3",0
musicPlayingText BYTE "SOUNDTRACK: PLAYING",0
musicUnavailableText BYTE "SOUNDTRACK: UNAVAILABLE",0

pauseTitle BYTE "RACE PAUSED",0
pauseInstruction BYTE "P / ENTER / ESC: BACK TO RACE",0
quitInstruction BYTE "X: EXIT TO MAIN MENU",0

resultTitle BYTE "RACE RESULTS",0
positionText BYTE "POSITION:",0
ofFiveText BYTE "OF 5",0
resultDriverLabel BYTE "DRIVER:",0
resultLevelLabel BYTE "LEVEL COMPLETED:",0
resultPlaceColumn BYTE "PLACE",0
resultRacerColumn BYTE "RACER",0
resultScoreColumn BYTE "SCORE",0
resultFinalScore BYTE "FINAL SCORE:",0
resultCoinsCollected BYTE "COINS COLLECTED:",0
resultPenaltyPoints BYTE "PENALTY POINTS:",0
resultCollisionCount BYTE "COLLISIONS:",0
resultBoundaryHits BYTE "BOUNDARY HITS:",0
resultNextLevel BYTE "NEXT LEVEL",0
resultRaceAgain BYTE "RACE AGAIN",0
resultCancel BYTE "CANCEL",0
resultBack BYTE "BACK TO CAR SELECTION",0
resultControls BYTE "UP / DOWN: SELECT   ENTER: CONFIRM   ESC: BACK",0
resultOptionsLevel1 DWORD OFFSET resultNextLevel, OFFSET resultRaceAgain, \
    OFFSET resultCancel, OFFSET resultBack
resultOptionsLevel2 DWORD OFFSET resultRaceAgain, OFFSET resultCancel, \
    OFFSET resultBack

helpTitle BYTE "HOW TO PLAY",0
help1 BYTE "W: ACCELERATE   S: STOP IMMEDIATELY",0
help2 BYTE "A / D: STEER WHILE HOLDING W",0
help3 BYTE "P: PAUSE   X: EXIT TO MAIN MENU",0
help4 BYTE "RELEASE W TO COAST; COMPLETE THREE LAPS",0
helpScoreTitle BYTE "SCORING RULES",0
help5 BYTE "COIN +10   LAP +50   BOOSTER +5",0
help6 BYTE "OPPONENT COLLISION -15   OBSTACLE -10",0
help7 BYTE "BOUNDARY HIT -5 EACH TIME",0
help8 BYTE "FINISH: 1ST +200   2ND +150   3RD +100",0
help9 BYTE "4TH +50   5TH +0",0
helpBack BYTE "ENTER / ESC: BACK TO MAIN MENU",0

countThree BYTE "3",0
countTwo BYTE "2",0
countOne BYTE "1",0
goText BYTE "GO!",0

playerLabel BYTE "YOU",0
boosterTrianglePoints DWORD 6 DUP(0)

.CODE

; =========================================================
; SetDrawingColor

SetDrawingColor PROC STDCALL USES eax, hdc:DWORD, color:DWORD

    mov eax, setTextColorAddress
    cmp eax, 0
    jne setColorReady

    INVOKE GetModuleHandleA, ADDR gdiName
    test eax, eax
    jz setColorDone

    INVOKE GetProcAddress, eax, ADDR setTextColorName
    mov setTextColorAddress, eax
    test eax, eax
    jz setColorDone

setColorReady:
    push color
    push hdc
    call eax

setColorDone:
    ret

SetDrawingColor ENDP

; =========================================================
; DrawTextAt

DrawTextAt PROC STDCALL USES eax ecx, \
    hdc:DWORD, xpos:DWORD, ypos:DWORD, \
    textAddress:DWORD, textColor:DWORD

    INVOKE SetDrawingColor, hdc, textColor
    INVOKE SetBkMode, hdc, TRANSPARENT_MODE

    mov eax, textAddress
    xor ecx, ecx

textLengthLoop:
    cmp BYTE PTR [eax+ecx], 0
    je textLengthDone
    inc ecx
    jmp textLengthLoop

textLengthDone:
    INVOKE TextOutA, hdc, xpos, ypos, textAddress, ecx
    ret

DrawTextAt ENDP

; Keep each source bitmap selected in a memory DC between frames.
GetCachedBitmapDC PROC STDCALL USES ebx esi, sourceHdc:DWORD, bitmapHandle:DWORD

    LOCAL newDC:DWORD
    LOCAL oldBitmap:DWORD

    xor esi, esi
cachedBitmapScan:
    cmp esi, BITMAP_CACHE_SIZE
    jge cachedBitmapUnavailable
    mov eax, DWORD PTR [cachedBitmapHandles+esi*4]
    cmp eax, bitmapHandle
    je cachedBitmapFound
    test eax, eax
    jz cachedBitmapSlotReady
    inc esi
    jmp cachedBitmapScan

cachedBitmapSlotReady:
    INVOKE CreateCompatibleDC, sourceHdc
    mov newDC, eax
    test eax, eax
    jz cachedBitmapUnavailable
    INVOKE SelectObject, newDC, bitmapHandle
    mov oldBitmap, eax
    test eax, eax
    jz cachedBitmapCreateFailed
    mov eax, bitmapHandle
    mov DWORD PTR [cachedBitmapHandles+esi*4], eax
    mov eax, newDC
    mov DWORD PTR [cachedBitmapDCs+esi*4], eax
    mov eax, oldBitmap
    mov DWORD PTR [cachedBitmapOldObjects+esi*4], eax
    mov eax, newDC
    ret

cachedBitmapCreateFailed:
    INVOKE DeleteDC, newDC
cachedBitmapUnavailable:
    xor eax, eax
    ret

cachedBitmapFound:
    mov eax, DWORD PTR [cachedBitmapDCs+esi*4]
    ret

GetCachedBitmapDC ENDP

CleanupBitmapCache PROC STDCALL USES ebx esi

    xor esi, esi
cleanupBitmapCacheLoop:
    cmp esi, BITMAP_CACHE_SIZE
    jge cleanupBitmapCacheDone
    mov ebx, DWORD PTR [cachedBitmapDCs+esi*4]
    test ebx, ebx
    jz cleanupBitmapCacheNext
    INVOKE SelectObject, ebx, DWORD PTR [cachedBitmapOldObjects+esi*4]
    INVOKE DeleteDC, ebx

cleanupBitmapCacheNext:
    mov DWORD PTR [cachedBitmapHandles+esi*4], 0
    mov DWORD PTR [cachedBitmapDCs+esi*4], 0
    mov DWORD PTR [cachedBitmapOldObjects+esi*4], 0
    inc esi
    jmp cleanupBitmapCacheLoop

cleanupBitmapCacheDone:
    ret

CleanupBitmapCache ENDP

; =========================================================
; DrawFilledRectangle
; Uses the stock DC_BRUSH so race frames do not allocate hundreds of brushes.

DrawFilledRectangle PROC STDCALL USES eax ebx, \
    hdc:DWORD, leftX:DWORD, topY:DWORD, \
    rightX:DWORD, bottomY:DWORD, fillColor:DWORD

    LOCAL oldBrush:DWORD

    INVOKE GetStockObject, DC_BRUSH
    mov ebx, eax
    INVOKE SelectObject, hdc, ebx
    mov oldBrush, eax
    INVOKE SetDCBrushColor, hdc, fillColor

    INVOKE Rectangle, hdc, leftX, topY, rightX, bottomY

    INVOKE SelectObject, hdc, oldBrush

    ret

DrawFilledRectangle ENDP

; =========================================================
; DrawRelativeRectangle
; Draws a box using offsets from a base position.

DrawRelativeRectangle PROC STDCALL USES eax, \
    hdc:DWORD, baseX:DWORD, baseY:DWORD, \
    leftOffset:DWORD, topOffset:DWORD, \
    rightOffset:DWORD, bottomOffset:DWORD, fillColor:DWORD

    LOCAL x1:DWORD
    LOCAL y1:DWORD
    LOCAL x2:DWORD
    LOCAL y2:DWORD

    mov eax, baseX
    add eax, leftOffset
    mov x1, eax
    mov eax, baseY
    add eax, topOffset
    mov y1, eax
    mov eax, baseX
    add eax, rightOffset
    mov x2, eax
    mov eax, baseY
    add eax, bottomOffset
    mov y2, eax

    INVOKE DrawFilledRectangle, hdc, x1, y1, x2, y2, fillColor
    ret

DrawRelativeRectangle ENDP

; =========================================================
; DrawCenteredRectangle

DrawCenteredRectangle PROC STDCALL USES eax, \
    hdc:DWORD, centerX:DWORD, centerY:DWORD, radiusX:DWORD, \
    radiusY:DWORD, fillColor:DWORD

    LOCAL x1:DWORD
    LOCAL y1:DWORD
    LOCAL x2:DWORD
    LOCAL y2:DWORD

    mov eax, centerX
    sub eax, radiusX
    mov x1, eax
    mov eax, centerY
    sub eax, radiusY
    mov y1, eax
    mov eax, centerX
    add eax, radiusX
    mov x2, eax
    mov eax, centerY
    add eax, radiusY
    mov y2, eax

    INVOKE DrawFilledRectangle, hdc, x1, y1, x2, y2, fillColor
    ret

DrawCenteredRectangle ENDP

; =========================================================
; DrawFilledEllipse

DrawFilledEllipse PROC STDCALL USES eax ebx, \
    hdc:DWORD, leftX:DWORD, topY:DWORD, \
    rightX:DWORD, bottomY:DWORD, fillColor:DWORD

    LOCAL oldBrush:DWORD

    INVOKE GetStockObject, DC_BRUSH
    mov ebx, eax
    INVOKE SelectObject, hdc, ebx
    mov oldBrush, eax
    INVOKE SetDCBrushColor, hdc, fillColor

    INVOKE Ellipse, hdc, leftX, topY, rightX, bottomY

    INVOKE SelectObject, hdc, oldBrush

    ret

DrawFilledEllipse ENDP

; =========================================================
; DrawCenteredEllipse

DrawCenteredEllipse PROC STDCALL USES eax, \
    hdc:DWORD, centerX:DWORD, centerY:DWORD, radius:DWORD, fillColor:DWORD

    LOCAL x1:DWORD
    LOCAL y1:DWORD
    LOCAL x2:DWORD
    LOCAL y2:DWORD

    mov eax, centerX
    sub eax, radius
    mov x1, eax
    mov eax, centerY
    sub eax, radius
    mov y1, eax
    mov eax, centerX
    add eax, radius
    mov x2, eax
    mov eax, centerY
    add eax, radius
    mov y2, eax

    INVOKE DrawFilledEllipse, hdc, x1, y1, x2, y2, fillColor
    ret

DrawCenteredEllipse ENDP

; =========================================================
; DrawCar

DrawCar PROC STDCALL USES eax ebx, \
    hdc:DWORD, xpos:DWORD, ypos:DWORD, \
    carColor:DWORD, isPlayer:DWORD

    LOCAL labelY:DWORD

    INVOKE DrawRelativeRectangle, hdc, xpos, ypos, 2, 8, 9, 35, 00101010h
    INVOKE DrawRelativeRectangle, hdc, xpos, ypos, 31, 8, 40, 35, 00101010h
    INVOKE DrawRelativeRectangle, hdc, xpos, ypos, 5, 0, 35, 42, carColor
    INVOKE DrawRelativeRectangle, hdc, xpos, ypos, 10, 9, 30, 19, 00B8D8F0h
    INVOKE DrawRelativeRectangle, hdc, xpos, ypos, 10, 23, 30, 30, 00808080h
    INVOKE DrawRelativeRectangle, hdc, xpos, ypos, 7, 0, 13, 4, 00FFFFFFh
    INVOKE DrawRelativeRectangle, hdc, xpos, ypos, 27, 0, 33, 4, 00FFFFFFh

    cmp isPlayer, 0
    je carDrawDone

    mov eax, ypos
    add eax, 45
    mov labelY, eax
    INVOKE DrawTextAt, hdc, xpos, labelY, OFFSET playerLabel, 00FFFFFFh

carDrawDone:
    ret

DrawCar ENDP

; =========================================================
; DrawCarAtCenter

DrawCarAtCenter PROC STDCALL USES eax, \
    hdc:DWORD, centerX:DWORD, ypos:DWORD, carColor:DWORD, isPlayer:DWORD

    LOCAL carLeft:DWORD

    mov eax, centerX
    sub eax, 20
    mov carLeft, eax
    INVOKE DrawCar, hdc, carLeft, ypos, carColor, isPlayer
    ret

DrawCarAtCenter ENDP

; =========================================================
; DrawBitmapScaled
; Draws an image directly with GDI. Sprite BMPs use the magenta key.

DrawBitmapScaled PROC STDCALL USES eax ebx, \
    hdc:DWORD, bitmapHandle:DWORD, destX:DWORD, destY:DWORD, \
    destWidth:DWORD, destHeight:DWORD, sourceWidth:DWORD, \
    sourceHeight:DWORD, useColorKey:DWORD

    LOCAL memoryDC:DWORD
    LOCAL oldStretchMode:DWORD

    mov eax, bitmapHandle
    test eax, eax
    jz bitmapScaledDone

    INVOKE GetCachedBitmapDC, hdc, bitmapHandle
    mov memoryDC, eax
    test eax, eax
    jz bitmapScaledDone

    cmp useColorKey, 0
    jne drawColorKeyBitmap

    INVOKE SetStretchBltMode, hdc, HALFTONE_MODE
    mov oldStretchMode, eax
    INVOKE SetBrushOrgEx, hdc, 0, 0, 0
    INVOKE StretchBlt, hdc, destX, destY, destWidth, destHeight, \
        memoryDC, 0, 0, sourceWidth, sourceHeight, SRCCOPY
    cmp oldStretchMode, 0
    jle restoreBitmapSelection
    INVOKE SetStretchBltMode, hdc, oldStretchMode
    jmp restoreBitmapSelection

drawColorKeyBitmap:
    mov eax, DWORD PTR [gCarSpriteHandles+4]
    cmp bitmapHandle, eax
    jne drawFullColorKeySprite
    ; The black Charger artwork has wide transparent margins. Crop them at
    ; render time so the body is large and visible against the dark road.
    INVOKE TransparentBlt, hdc, destX, destY, destWidth, destHeight, \
        memoryDC, CHARGER_SOURCE_X, CHARGER_SOURCE_Y, \
        CHARGER_SOURCE_WIDTH, CHARGER_SOURCE_HEIGHT, SPRITE_KEY_MAGENTA
    jmp restoreBitmapSelection

drawFullColorKeySprite:
    INVOKE TransparentBlt, hdc, destX, destY, destWidth, destHeight, \
        memoryDC, 0, 0, sourceWidth, sourceHeight, SPRITE_KEY_MAGENTA

restoreBitmapSelection:
bitmapScaledDone:
    ret

DrawBitmapScaled ENDP

DrawCarSpriteAtCenter PROC STDCALL USES eax, \
    hdc:DWORD, centerX:DWORD, centerY:DWORD, spriteHandle:DWORD

    LOCAL spriteLeft:DWORD
    LOCAL spriteTop:DWORD

    mov eax, centerX
    mov edx, spriteHandle
    cmp edx, DWORD PTR [gCarSpriteHandles+4]
    jne standardCarSpriteWidth
    sub eax, 21
    mov spriteLeft, eax
    mov eax, centerY
    sub eax, 37
    mov spriteTop, eax
    INVOKE DrawBitmapScaled, hdc, spriteHandle, spriteLeft, spriteTop, \
        42, 74, CAR_SPRITE_SOURCE_WIDTH, CAR_SPRITE_SOURCE_HEIGHT, 1
    ret

standardCarSpriteWidth:
    mov eax, centerX
    sub eax, 38
    mov spriteLeft, eax
    mov eax, centerY
    sub eax, 43
    mov spriteTop, eax
    INVOKE DrawBitmapScaled, hdc, spriteHandle, spriteLeft, spriteTop, \
        76, 86, CAR_SPRITE_SOURCE_WIDTH, CAR_SPRITE_SOURCE_HEIGHT, 1
    ret

DrawCarSpriteAtCenter ENDP

DrawPoster PROC STDCALL USES eax, hdc:DWORD

    INVOKE DrawFilledRectangle, hdc, 0, 0, 1000, 700, 00101010h
    INVOKE DrawBitmapScaled, hdc, gPoster, 0, 71, 1000, 558, \
        2048, 1143, 0

    ret

DrawPoster ENDP

DrawScrollingTrack PROC STDCALL USES eax, hdc:DWORD

    LOCAL memoryDC:DWORD
    LOCAL bitmapHandle:DWORD
    LOCAL firstHeight:DWORD
    LOCAL secondHeight:DWORD
    LOCAL sourceY:DWORD
    LOCAL oldStretchMode:DWORD

    cmp gLevel, 0
    jne selectDesertBitmap
    mov eax, gGrassTrackBitmap
    mov bitmapHandle, eax
    jmp trackBitmapReady
selectDesertBitmap:
    mov eax, gDesertTrackBitmap
    mov bitmapHandle, eax
trackBitmapReady:
    cmp bitmapHandle, 0
    jne createTrackMemoryDC
    INVOKE DrawFilledRectangle, hdc, 0, 0, 1000, 700, 008CB4D2h
    INVOKE DrawFilledRectangle, hdc, gRoadLeft, 0, gRoadRight, 700, 00303030h
    ret

createTrackMemoryDC:
    INVOKE GetCachedBitmapDC, hdc, bitmapHandle
    mov memoryDC, eax
    test eax, eax
    jz trackBitmapDone

    INVOKE SetStretchBltMode, hdc, COLORONCOLOR_MODE
    mov oldStretchMode, eax
    ; Increasing scenery progress makes scenery move down-screen like the
    ; road dashes. Read the source bitmap in the reverse, wrapped direction.
    mov eax, TRACK_SOURCE_HEIGHT
    sub eax, gSceneryOffset
    cmp eax, TRACK_SOURCE_HEIGHT
    jb trackSourceOffsetReady
    xor eax, eax
trackSourceOffsetReady:
    mov sourceY, eax
    mov eax, TRACK_SOURCE_HEIGHT
    sub eax, sourceY
    cmp eax, 700
    jle trackBitmapWrap
    mov eax, 700
    mov firstHeight, eax
    mov secondHeight, 0
    jmp trackFirstSegmentReady

trackBitmapWrap:
    mov firstHeight, eax
    mov edx, 700
    sub edx, eax
    mov secondHeight, edx
    jmp trackFirstSegmentReady

trackFirstSegmentReady:
    INVOKE StretchBlt, hdc, 0, 0, 1000, firstHeight, \
        memoryDC, 0, sourceY, TRACK_SOURCE_WIDTH, firstHeight, SRCCOPY
    cmp secondHeight, 0
    je restoreTrackBitmap
    mov eax, firstHeight
    INVOKE StretchBlt, hdc, 0, firstHeight, 1000, secondHeight, \
        memoryDC, 0, 0, TRACK_SOURCE_WIDTH, secondHeight, SRCCOPY

restoreTrackBitmap:
    cmp oldStretchMode, 0
    jle restoreTrackSelection
    INVOKE SetStretchBltMode, hdc, oldStretchMode
restoreTrackSelection:
trackBitmapDone:
    ret

DrawScrollingTrack ENDP

; =========================================================
; DrawTrack

DrawTrack PROC STDCALL USES eax ebx ecx edx, hdc:DWORD

    LOCAL laneTop:DWORD
    LOCAL laneBottom:DWORD
    LOCAL laneCenter:DWORD
    LOCAL laneLeft:DWORD
    LOCAL laneRight:DWORD
    LOCAL finishDistance:DWORD

    ; The selected pixel-art track bitmap contains the road and both shoulders.
    INVOKE DrawScrollingTrack, hdc

    ; Lay the gameplay road and its moving center dashes over the scenery.
    INVOKE DrawFilledRectangle, hdc, 250, 0, 750, 700, 00303030h
    mov eax, gRoadLeft
    add eax, 8
    INVOKE DrawFilledRectangle, hdc, gRoadLeft, 0, eax, 700, 00FFFFFFh
    mov eax, gRoadRight
    sub eax, 8
    INVOKE DrawFilledRectangle, hdc, eax, 0, gRoadRight, 700, 00FFFFFFh

    mov eax, gRoadLeft
    add eax, gRoadRight
    shr eax, 1
    mov laneCenter, eax
    mov eax, laneCenter
    sub eax, 5
    mov laneLeft, eax
    mov eax, laneCenter
    add eax, 5
    mov laneRight, eax
    mov eax, gRoadOffset
    mov laneTop, eax

drawMovingRoadDashes:
    cmp laneTop, 700
    jge roadDashesDone
    mov eax, laneTop
    add eax, 30
    mov laneBottom, eax
    INVOKE DrawFilledRectangle, hdc, laneLeft, laneTop, \
        laneRight, laneBottom, 00FFFFFFh
    add laneTop, 55
    jmp drawMovingRoadDashes

roadDashesDone:

    cmp gCountdownTicks, 0
    je drawLapFinishStripe
    ; During the countdown, keep every car completely below the starting
    ; stripe. Its first movement after GO continues from this same position.
    mov eax, START_GRID_LINE_Y
    INVOKE DrawCheckeredFinishLine, hdc, gRoadLeft, gRoadRight, eax
    ret

drawLapFinishStripe:
    ; The finish is fixed at the end of the lap in track coordinates. As the
    ; road scrolls one pixel per progress unit, move the stripe by the same
    ; amount. Let the starting stripe scroll off-screen after GO, then bring
    ; the next lap's finish stripe in from the top near the lap endpoint.
    cmp gLap, 1
    jne drawUpcomingFinishStripe
    mov eax, 700
    sub eax, START_GRID_LINE_Y
    cmp gPlayerProgress, eax
    jae drawUpcomingFinishStripe
    mov eax, START_GRID_LINE_Y
    add eax, gPlayerProgress
    INVOKE DrawCheckeredFinishLine, hdc, gRoadLeft, gRoadRight, eax
    ret

drawUpcomingFinishStripe:
    mov eax, gPlayerProgress
    xor edx, edx
    div gLapDistance
    mov eax, gLapDistance
    sub eax, edx
    mov finishDistance, eax
    cmp finishDistance, FINISH_LINE_CROSS_Y
    ja finishStripeDone
    mov eax, FINISH_LINE_CROSS_Y
    sub eax, finishDistance
    INVOKE DrawCheckeredFinishLine, hdc, gRoadLeft, gRoadRight, eax
    ret

finishStripeDone:
    ret

DrawTrack ENDP

; =========================================================
; DrawCheckeredFinishLine

DrawCheckeredFinishLine PROC STDCALL USES eax ebx ecx edx esi, \
    hdc:DWORD, roadLeft:DWORD, roadRight:DWORD, lineY:DWORD

    LOCAL rowIndex:DWORD
    LOCAL columnIndex:DWORD
    LOCAL cellLeft:DWORD
    LOCAL cellRight:DWORD
    LOCAL rowTop:DWORD
    LOCAL rowBottom:DWORD

    mov eax, lineY
    add eax, 20
    INVOKE DrawFilledRectangle, hdc, roadLeft, lineY, roadRight, eax, 00000000h

    mov rowIndex, 0
checkRowLoop:
    cmp rowIndex, 2
    jge checkLineDone

    mov eax, lineY
    mov edx, rowIndex
    imul edx, 10
    add eax, edx
    mov rowTop, eax
    add eax, 10
    mov rowBottom, eax

    mov eax, roadLeft
    mov cellLeft, eax
    mov columnIndex, 0

checkCellLoop:
    mov eax, cellLeft
    cmp eax, roadRight
    jge checkRowNext

    mov eax, columnIndex
    add eax, rowIndex
    and eax, 1
    jne checkCellBlack

    mov eax, cellLeft
    add eax, 20
    cmp eax, roadRight
    jle checkCellRightReady
    mov eax, roadRight

checkCellRightReady:
    mov cellRight, eax
    INVOKE DrawFilledRectangle, hdc, cellLeft, rowTop, cellRight, rowBottom, 00FFFFFFh

checkCellBlack:
    mov eax, cellLeft
    add eax, 20
    cmp eax, roadRight
    jle checkCellStepReady
    mov eax, roadRight

checkCellStepReady:
    mov cellLeft, eax
    inc columnIndex
    jmp checkCellLoop

checkRowNext:
    inc rowIndex
    jmp checkRowLoop

checkLineDone:
    ret

DrawCheckeredFinishLine ENDP

; =========================================================
; DrawCars

DrawCars PROC STDCALL USES eax ebx esi, hdc:DWORD

    xor esi, esi
drawOpponentSpriteLoop:
    cmp esi, MAX_OPPONENTS
    jge drawPlayerSprite
    mov eax, DWORD PTR [gOpponentCar + esi*4]
    mov ebx, DWORD PTR [gCarSpriteHandles + eax*4]
    INVOKE DrawCarSpriteAtCenter, hdc, \
        DWORD PTR [gOpponentX + esi*4], \
        DWORD PTR [gOpponentY + esi*4], ebx
    inc esi
    jmp drawOpponentSpriteLoop

drawPlayerSprite:
    mov eax, gCar
    mov ebx, DWORD PTR [gCarSpriteHandles + eax*4]
    INVOKE DrawCarSpriteAtCenter, hdc, gPlayerX, gPlayerY, ebx

    ret

DrawCars ENDP

; =========================================================
; DrawCoins

DrawCoins PROC STDCALL USES eax ebx esi, hdc:DWORD

    mov esi, 0

coinLoop:
    cmp esi, gCoinCount
    jge coinsDone

    cmp gCoinActive[esi*4], 0
    je coinNext

    mov eax, DWORD PTR [gCoinX + esi*4]
    mov ebx, DWORD PTR [gCoinY + esi*4]
    INVOKE DrawCoinSprite, hdc, eax, ebx

coinNext:
    inc esi
    jmp coinLoop

coinsDone:
    ret

DrawCoins ENDP

; Layered GDI coin icon with an outer rim, gold face, and bright glint.
DrawCoinSprite PROC STDCALL USES eax, hdc:DWORD, centerX:DWORD, centerY:DWORD

    INVOKE DrawCenteredEllipse, hdc, centerX, centerY, 13, 000040B0h
    INVOKE DrawCenteredEllipse, hdc, centerX, centerY, 10, 000080C0h
    INVOKE DrawCenteredEllipse, hdc, centerX, centerY, 7, 0000BFFFh
    mov eax, centerX
    sub eax, 3
    mov edx, centerY
    sub edx, 4
    INVOKE DrawCenteredEllipse, hdc, eax, edx, 2, 00FFFFFFh
    ret

DrawCoinSprite ENDP

; =========================================================
; DrawObstacles

DrawObstacles PROC STDCALL USES eax ebx esi, hdc:DWORD

    mov esi, 0

obstacleLoop:
    cmp esi, gObstacleCount
    jge obstaclesDone

    cmp gObstacleActive[esi*4], 0
    je obstacleNext

    mov eax, DWORD PTR [gObstacleX + esi*4]
    mov ebx, DWORD PTR [gObstacleY + esi*4]
    INVOKE DrawObstacleSprite, hdc, eax, ebx

obstacleNext:
    inc esi
    jmp obstacleLoop

obstaclesDone:
    ret

DrawObstacles ENDP

; Rectangular road-hazard sprite: dark frame, amber body, and warning bars.
DrawObstacleSprite PROC STDCALL USES eax, hdc:DWORD, centerX:DWORD, centerY:DWORD

    INVOKE DrawCenteredRectangle, hdc, centerX, centerY, 20, 13, 00000000h
    INVOKE DrawCenteredRectangle, hdc, centerX, centerY, 17, 10, 000080C0h
    INVOKE DrawCenteredRectangle, hdc, centerX, centerY, 14, 7, 0000C0FFh
    mov eax, centerY
    sub eax, 4
    INVOKE DrawCenteredRectangle, hdc, centerX, eax, 13, 2, 00000000h
    mov eax, centerY
    add eax, 4
    INVOKE DrawCenteredRectangle, hdc, centerX, eax, 13, 2, 00000000h
    ret

DrawObstacleSprite ENDP

; =========================================================
; DrawBoosters

DrawFilledTriangle PROC STDCALL USES eax ebx ecx, \
    hdc:DWORD, centerX:DWORD, centerY:DWORD, radius:DWORD, fillColor:DWORD

    LOCAL oldBrush:DWORD

    mov eax, centerX
    mov boosterTrianglePoints, eax
    mov eax, centerY
    sub eax, radius
    mov boosterTrianglePoints+4, eax

    mov eax, centerX
    sub eax, radius
    mov boosterTrianglePoints+8, eax
    mov eax, centerY
    add eax, radius
    mov boosterTrianglePoints+12, eax

    mov eax, centerX
    add eax, radius
    mov boosterTrianglePoints+16, eax
    mov eax, centerY
    add eax, radius
    mov boosterTrianglePoints+20, eax

    INVOKE GetStockObject, DC_BRUSH
    mov ebx, eax
    INVOKE SelectObject, hdc, ebx
    mov oldBrush, eax
    INVOKE SetDCBrushColor, hdc, fillColor
    INVOKE Polygon, hdc, ADDR boosterTrianglePoints, 3
    INVOKE SelectObject, hdc, oldBrush
    ret

DrawFilledTriangle ENDP

; Layered triangular speed icon with a light center and short exhaust trail.
DrawBoosterSprite PROC STDCALL USES eax, hdc:DWORD, centerX:DWORD, centerY:DWORD

    INVOKE DrawFilledTriangle, hdc, centerX, centerY, 15, 00004000h
    INVOKE DrawFilledTriangle, hdc, centerX, centerY, 12, 0000A000h
    INVOKE DrawFilledTriangle, hdc, centerX, centerY, 9, 0000FF00h
    INVOKE DrawFilledTriangle, hdc, centerX, centerY, 5, 0000FFFFh
    mov eax, centerY
    add eax, 13
    INVOKE DrawCenteredRectangle, hdc, centerX, eax, 3, 5, 00FFFFFFh
    ret

DrawBoosterSprite ENDP

DrawBoosters PROC STDCALL USES eax ebx esi, hdc:DWORD

    mov esi, 0

boosterLoop:
    cmp esi, gBoosterCount
    jge boostersDone

    cmp gBoosterActive[esi*4], 0
    je boosterNext

    mov eax, DWORD PTR [gBoosterX + esi*4]
    mov ebx, DWORD PTR [gBoosterY + esi*4]
    INVOKE DrawBoosterSprite, hdc, eax, ebx

boosterNext:
    inc esi
    jmp boosterLoop

boostersDone:
    ret

DrawBoosters ENDP

; =========================================================
; ConvertIntegerToText
; Input: EAX

ConvertIntegerToText PROC STDCALL USES eax ebx ecx edx esi edi

    mov ebx, 10
    mov esi, OFFSET textBuffer+30

    mov BYTE PTR [esi], 0

convertLoop:
    xor edx, edx
    div ebx

    add dl, '0'
    dec esi
    mov BYTE PTR [esi], dl

    test eax, eax
    jnz convertLoop

    mov edi, OFFSET textBuffer
    mov ecx, 31

copyLoop:
    mov al, BYTE PTR [esi]
    mov BYTE PTR [edi], al

    inc esi
    inc edi

    cmp al, 0
    je convertDone

    loop copyLoop

convertDone:
    ret

ConvertIntegerToText ENDP

; =========================================================
; DrawRaceHUD

DrawRaceHUD PROC STDCALL USES eax, hdc:DWORD

    INVOKE DrawTextAt, hdc, 20, 20, OFFSET gDriverName, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 220, 20, \
        OFFSET raceTitle, 00FFFFFFh

    cmp gLevel, 0
    jne hudLevelTwo
    INVOKE DrawTextAt, hdc, 820, 20, OFFSET levelOneText, 00FFFFFFh
    jmp hudLevelDone
hudLevelTwo:
    INVOKE DrawTextAt, hdc, 820, 20, OFFSET levelTwoText, 00FFFFFFh
hudLevelDone:

    INVOKE DrawTextAt, hdc, 20, 55, \
        OFFSET lapText, 00FFFFFFh

    mov eax, gLap
    add eax, '0'
    mov BYTE PTR textBuffer, al
    mov BYTE PTR textBuffer+1, 0

    INVOKE DrawTextAt, hdc, 100, 55, \
        OFFSET textBuffer, 0000FFFFh

    INVOKE DrawTextAt, hdc, 112, 55, OFFSET lapSuffix, 0000FFFFh

    INVOKE DrawTextAt, hdc, 230, 55, \
        OFFSET scoreText, 00FFFFFFh

    mov eax, gScore
    INVOKE ConvertIntegerToText

    INVOKE DrawTextAt, hdc, 320, 55, \
        OFFSET textBuffer, 0000FFFFh

    INVOKE DrawTextAt, hdc, 460, 55, \
        OFFSET speedText, 00FFFFFFh

    mov eax, gPlayerSpeed
    imul eax, 15
    add eax, gPlayerSpeedExtra
    mov edx, gCar
    cmp eax, DWORD PTR [carTopSpeedKmh + edx*4]
    jbe hudSpeedReady
    mov eax, DWORD PTR [carTopSpeedKmh + edx*4]
hudSpeedReady:
    INVOKE ConvertIntegerToText

    INVOKE DrawTextAt, hdc, 550, 55, \
        OFFSET textBuffer, 0000FFFFh

    INVOKE DrawTextAt, hdc, 610, 55, \
        OFFSET speedUnit, 0000FFFFh

    INVOKE DrawTextAt, hdc, 690, 55, \
        OFFSET timeText, 00FFFFFFh

    mov eax, gRaceTicks
    imul eax, RACE_TICK_MS
    xor edx, edx
    mov ecx, 1000
    div ecx
    INVOKE ConvertIntegerToText

    INVOKE DrawTextAt, hdc, 750, 55, \
        OFFSET textBuffer, 0000FFFFh

    INVOKE DrawTextAt, hdc, 800, 55, \
        OFFSET secondsUnit, 0000FFFFh

    ret

DrawRaceHUD ENDP

; =========================================================
; DrawCountdown

DrawCountdown PROC STDCALL USES eax, hdc:DWORD

    cmp gCountdownTicks, 0
    je countdownDone

    cmp gCountdownTicks, 150
    ja showThree

    cmp gCountdownTicks, 90
    ja showTwo

    cmp gCountdownTicks, 30
    ja showOne

    INVOKE DrawTextAt, hdc, 470, 260, OFFSET goText, 0000FF00h
    ret

showOne:
    INVOKE DrawTextAt, hdc, 470, 260, \
        OFFSET countOne, 00FFFFFFh

    ret

showThree:
    INVOKE DrawTextAt, hdc, 470, 260, \
        OFFSET countThree, 00FFFFFFh
    ret

showTwo:
    INVOKE DrawTextAt, hdc, 470, 260, \
        OFFSET countTwo, 00FFFFFFh

countdownDone:
    ret

DrawCountdown ENDP

; =========================================================
; DrawMenu

DrawMenu PROC STDCALL USES eax, hdc:DWORD

    INVOKE DrawPoster, hdc
    INVOKE DrawFilledRectangle, hdc, 280, 250, \
        720, 555, 00101010h

    INVOKE DrawTextAt, hdc, 390, 275, \
        OFFSET menuTitle, 00FFFFFFh

    INVOKE DrawTextAt, hdc, 390, 315, \
        OFFSET menuSubtitle, 0000FFFFh

    INVOKE DrawTextAt, hdc, 390, 360, \
        OFFSET menuStart, 00FFFFFFh

    INVOKE DrawTextAt, hdc, 390, 400, \
        OFFSET menuHelp, 00FFFFFFh

    INVOKE DrawTextAt, hdc, 390, 440, \
        OFFSET menuExit, 00FFFFFFh

    INVOKE DrawTextAt, hdc, 305, 465, \
        OFFSET highScoreLabel, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 425, 465, \
        OFFSET gHighScoreName, 0000FFFFh
    mov eax, gHighScore
    INVOKE ConvertIntegerToText
    INVOKE DrawTextAt, hdc, 305, 488, \
        OFFSET highScoreValueLabel, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 370, 488, \
        OFFSET textBuffer, 0000FFFFh

    cmp gMusicStarted, 0
    je menuMusicUnavailable
    INVOKE DrawTextAt, hdc, 390, 520, \
        OFFSET musicPlayingText, 0000FF00h
    jmp menuMusicDone

menuMusicUnavailable:
    INVOKE DrawTextAt, hdc, 390, 520, \
        OFFSET musicUnavailableText, 000080FFh

menuMusicDone:

    mov eax, gMenuChoice

    cmp eax, 0
    je menuArrowStart
    cmp eax, 1
    je menuArrowHelp

    INVOKE DrawTextAt, hdc, 350, 440, \
        OFFSET menuArrow, 0000FFFFh
    ret

menuArrowStart:
    INVOKE DrawTextAt, hdc, 350, 360, \
        OFFSET menuArrow, 0000FFFFh
    ret

menuArrowHelp:
    INVOKE DrawTextAt, hdc, 350, 400, \
        OFFSET menuArrow, 0000FFFFh
    ret

DrawMenu ENDP

; =========================================================
; DrawLevelSelection

DrawOutlineBox PROC STDCALL USES eax, \
    hdc:DWORD, leftX:DWORD, topY:DWORD, rightX:DWORD, \
    bottomY:DWORD, thickness:DWORD, lineColor:DWORD

    LOCAL topInner:DWORD
    LOCAL bottomInner:DWORD
    LOCAL leftInner:DWORD
    LOCAL rightInner:DWORD

    mov eax, topY
    add eax, thickness
    mov topInner, eax
    mov eax, bottomY
    sub eax, thickness
    mov bottomInner, eax
    mov eax, leftX
    add eax, thickness
    mov leftInner, eax
    mov eax, rightX
    sub eax, thickness
    mov rightInner, eax

    INVOKE DrawFilledRectangle, hdc, leftX, topY, rightX, topInner, lineColor
    INVOKE DrawFilledRectangle, hdc, leftX, bottomInner, rightX, bottomY, lineColor
    INVOKE DrawFilledRectangle, hdc, leftX, topInner, leftInner, bottomInner, lineColor
    INVOKE DrawFilledRectangle, hdc, rightInner, topInner, rightX, bottomInner, lineColor
    ret

DrawOutlineBox ENDP

DrawLevelSelection PROC STDCALL USES eax, hdc:DWORD

    INVOKE DrawFilledRectangle, hdc, 0, 0, 1000, 700, 00000000h
    INVOKE DrawBitmapScaled, hdc, gTrackSelectionBitmap, 0, 71, \
        1000, 558, TRACK_SELECTION_SOURCE_WIDTH, \
        TRACK_SELECTION_SOURCE_HEIGHT, 0

    cmp gLevel, 0
    jne highlightDesertChoice
    INVOKE DrawOutlineBox, hdc, 24, 258, 492, 510, 5, 0000FFFFh
    jmp trackSelectionDone

highlightDesertChoice:
    INVOKE DrawOutlineBox, hdc, 510, 258, 980, 510, 5, 000080FFh

trackSelectionDone:
    ret

DrawLevelSelection ENDP

; =========================================================
; DrawNameEntry

DrawNameEntry PROC STDCALL USES eax, hdc:DWORD

    INVOKE DrawPoster, hdc
    INVOKE DrawFilledRectangle, hdc, 280, 250, 720, 540, \
        00101010h

    INVOKE DrawTextAt, hdc, 390, 275, \
        OFFSET nameEntryTitle, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 335, 330, \
        OFFSET nameEntryPrompt, 00FFFFFFh

    cmp BYTE PTR [gDriverName], 0
    jne nameEntryShowTyped
    INVOKE DrawTextAt, hdc, 390, 385, \
        OFFSET nameEntryPlaceholder, 00808080h
    jmp nameEntryShowControls

nameEntryShowTyped:
    INVOKE DrawTextAt, hdc, 390, 385, \
        OFFSET gDriverName, 0000FFFFh

nameEntryShowControls:
    INVOKE DrawTextAt, hdc, 330, 485, \
        OFFSET nameEntryContinue, 00FFFFFFh
    ret

DrawNameEntry ENDP

; =========================================================
; DrawCarSelection

DrawCarSelection PROC STDCALL USES eax ebx, hdc:DWORD

    INVOKE DrawFilledRectangle, hdc, 0, 0, 1000, 700, 00000000h
    INVOKE DrawBitmapScaled, hdc, gCarSelectionBitmap, 0, 100, \
        1000, 500, CAR_SELECTION_SOURCE_WIDTH, \
        CAR_SELECTION_SOURCE_HEIGHT, 0

    mov eax, gCar
    cmp eax, 0
    je highlightCarSkyline
    cmp eax, 1
    je highlightCarCharger
    cmp eax, 2
    je highlightCarSupra
    cmp eax, 3
    je highlightCarEclipse
    jmp highlightCarRx7

highlightCarSkyline:
    INVOKE DrawOutlineBox, hdc, 14, 216, 210, 534, 5, 00FFFF00h
    jmp drawSelectedCarDetails
highlightCarCharger:
    INVOKE DrawOutlineBox, hdc, 212, 216, 402, 534, 5, 00FFFFFFh
    jmp drawSelectedCarDetails
highlightCarSupra:
    INVOKE DrawOutlineBox, hdc, 406, 216, 596, 534, 5, 000080FFh
    jmp drawSelectedCarDetails
highlightCarEclipse:
    INVOKE DrawOutlineBox, hdc, 596, 216, 792, 534, 5, 0000FF00h
    jmp drawSelectedCarDetails
highlightCarRx7:
    INVOKE DrawOutlineBox, hdc, 796, 216, 988, 534, 5, 000000FFh

drawSelectedCarDetails:
    ret

DrawCarSelection ENDP

; =========================================================
; DrawPause

DrawPause PROC STDCALL USES eax, hdc:DWORD

    INVOKE DrawFilledRectangle, hdc, 200, 220, 800, 480, \
        00101010h

    INVOKE DrawTextAt, hdc, 400, 270, \
        OFFSET pauseTitle, 00FFFFFFh

    INVOKE DrawTextAt, hdc, 300, 340, \
        OFFSET pauseInstruction, 0000FFFFh

    INVOKE DrawTextAt, hdc, 300, 390, \
        OFFSET quitInstruction, 00FFFFFFh

    ret

DrawPause ENDP

; =========================================================
; DrawHelp

DrawHelp PROC STDCALL USES eax, hdc:DWORD

    INVOKE DrawPoster, hdc
    INVOKE DrawFilledRectangle, hdc, 280, 250, 720, 555, \
        00101010h

    INVOKE DrawTextAt, hdc, 390, 265, OFFSET helpTitle, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 300, 294, OFFSET help1, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 300, 315, OFFSET help2, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 300, 336, OFFSET help3, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 300, 357, OFFSET help4, 00FFFFFFh

    INVOKE DrawTextAt, hdc, 360, 382, OFFSET helpScoreTitle, 0000FFFFh
    INVOKE DrawTextAt, hdc, 300, 402, OFFSET help5, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 300, 422, OFFSET help6, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 300, 442, OFFSET help7, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 300, 462, OFFSET help8, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 300, 482, OFFSET help9, 00FFFFFFh

    INVOKE DrawTextAt, hdc, 340, 530, OFFSET helpBack, 0000FFFFh
    ret

DrawHelp ENDP

; =========================================================
; DrawResults

DrawResults PROC STDCALL USES eax ebx ecx esi edi, hdc:DWORD

    INVOKE DrawFilledRectangle, hdc, 0, 0, 1000, 700, \
        00101010h

    INVOKE DrawTextAt, hdc, 390, 35, OFFSET resultTitle, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 100, 75, OFFSET resultDriverLabel, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 205, 75, OFFSET gDriverName, 0000FFFFh
    INVOKE DrawTextAt, hdc, 600, 75, OFFSET resultLevelLabel, 00FFFFFFh
    mov eax, gLevel
    inc eax
    INVOKE ConvertIntegerToText
    INVOKE DrawTextAt, hdc, 825, 75, OFFSET textBuffer, 0000FFFFh

    INVOKE DrawTextAt, hdc, 100, 105, OFFSET positionText, 00FFFFFFh
    mov eax, gPlayerPosition
    INVOKE ConvertIntegerToText
    INVOKE DrawTextAt, hdc, 215, 105, OFFSET textBuffer, 0000FFFFh
    INVOKE DrawTextAt, hdc, 255, 105, OFFSET ofFiveText, 0000FFFFh

    INVOKE DrawTextAt, hdc, 520, 105, OFFSET timeText, 00FFFFFFh
    mov eax, gRaceTicks
    imul eax, RACE_TICK_MS
    xor edx, edx
    mov ecx, 1000
    div ecx
    INVOKE ConvertIntegerToText
    INVOKE DrawTextAt, hdc, 580, 105, OFFSET textBuffer, 0000FFFFh
    INVOKE DrawTextAt, hdc, 625, 105, OFFSET secondsUnit, 0000FFFFh

    INVOKE DrawTextAt, hdc, 100, 150, OFFSET resultPlaceColumn, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 230, 150, OFFSET resultRacerColumn, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 640, 150, OFFSET resultScoreColumn, 00FFFFFFh

    mov esi, 0
    mov ebx, 178
resultLoop:
    cmp esi, TOTAL_CARS
    jge resultsTableDone

    mov eax, esi
    inc eax
    INVOKE ConvertIntegerToText
    INVOKE DrawTextAt, hdc, 100, ebx, OFFSET textBuffer, 0000FFFFh

    mov eax, DWORD PTR [gSortedNames + esi*4]
    INVOKE DrawTextAt, hdc, 230, ebx, eax, 00FFFFFFh

    mov eax, DWORD PTR [gSortedScores + esi*4]
    INVOKE ConvertIntegerToText
    INVOKE DrawTextAt, hdc, 640, ebx, OFFSET textBuffer, 0000FFFFh

    add ebx, 28
    inc esi
    jmp resultLoop

resultsTableDone:
    INVOKE DrawTextAt, hdc, 70, 330, OFFSET resultFinalScore, 00FFFFFFh
    mov eax, gScore
    INVOKE ConvertIntegerToText
    INVOKE DrawTextAt, hdc, 70, 353, OFFSET textBuffer, 0000FFFFh

    INVOKE DrawTextAt, hdc, 350, 330, OFFSET resultCoinsCollected, 00FFFFFFh
    mov eax, gCoinsCollected
    INVOKE ConvertIntegerToText
    INVOKE DrawTextAt, hdc, 350, 353, OFFSET textBuffer, 0000FFFFh

    INVOKE DrawTextAt, hdc, 700, 330, OFFSET resultPenaltyPoints, 00FFFFFFh
    mov eax, gPenaltyPoints
    INVOKE ConvertIntegerToText
    INVOKE DrawTextAt, hdc, 700, 353, OFFSET textBuffer, 0000FFFFh

    INVOKE DrawTextAt, hdc, 70, 385, OFFSET resultCollisionCount, 00FFFFFFh
    mov eax, gCollisionCount
    INVOKE ConvertIntegerToText
    INVOKE DrawTextAt, hdc, 70, 408, OFFSET textBuffer, 0000FFFFh

    INVOKE DrawTextAt, hdc, 350, 385, OFFSET resultBoundaryHits, 00FFFFFFh
    mov eax, gBoundaryHitCount
    INVOKE ConvertIntegerToText
    INVOKE DrawTextAt, hdc, 350, 408, OFFSET textBuffer, 0000FFFFh

    INVOKE DrawTextAt, hdc, 70, 435, OFFSET highScoreLabel, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 205, 435, OFFSET gHighScoreName, 0000FFFFh
    mov eax, gHighScore
    INVOKE ConvertIntegerToText
    INVOKE DrawTextAt, hdc, 700, 435, OFFSET highScoreValueLabel, 00FFFFFFh
    INVOKE DrawTextAt, hdc, 765, 435, OFFSET textBuffer, 0000FFFFh

    cmp gLevel, 0
    jne resultsLevelTwoOptions
    mov edi, OFFSET resultOptionsLevel1
    mov ecx, 4
    jmp resultsOptionsReady
resultsLevelTwoOptions:
    mov edi, OFFSET resultOptionsLevel2
    mov ecx, 3

resultsOptionsReady:
    mov esi, 0
    mov ebx, 475
resultsOptionLoop:
    cmp esi, ecx
    jge resultsOptionsDone

    mov eax, DWORD PTR [edi + esi*4]
    INVOKE DrawTextAt, hdc, 325, ebx, eax, 00FFFFFFh

    cmp esi, gResultsChoice
    jne resultsOptionNext
    INVOKE DrawTextAt, hdc, 285, ebx, OFFSET menuArrow, 0000FFFFh
    mov eax, DWORD PTR [edi + esi*4]
    INVOKE DrawTextAt, hdc, 325, ebx, eax, 0000FFFFh

resultsOptionNext:
    add ebx, 32
    inc esi
    jmp resultsOptionLoop

resultsOptionsDone:
    INVOKE DrawTextAt, hdc, 250, 620, \
        OFFSET resultControls, 00FFFFFFh

    ret

DrawResults ENDP

; =========================================================
; DrawScene

DrawScene PROC STDCALL USES eax, hdc:DWORD

    cmp gScreen, SCREEN_MENU
    je sceneMenu

    cmp gScreen, SCREEN_NAME
    je sceneNameEntry

    cmp gScreen, SCREEN_LEVEL
    je sceneLevel

    cmp gScreen, SCREEN_CAR
    je sceneCar

    cmp gScreen, SCREEN_RACE
    je sceneRace

    cmp gScreen, SCREEN_PAUSE
    je scenePause

    cmp gScreen, SCREEN_HELP
    je sceneHelp

    cmp gScreen, SCREEN_RESULTS
    je sceneResults

    ret

sceneMenu:
    INVOKE DrawMenu, hdc
    ret

sceneNameEntry:
    INVOKE DrawNameEntry, hdc
    ret

sceneLevel:
    INVOKE DrawLevelSelection, hdc
    ret

sceneCar:
    INVOKE DrawCarSelection, hdc
    ret

sceneRace:
    INVOKE DrawTrack, hdc
    INVOKE DrawCoins, hdc
    INVOKE DrawObstacles, hdc
    INVOKE DrawBoosters, hdc
    INVOKE DrawCars, hdc
    INVOKE DrawRaceHUD, hdc
    INVOKE DrawCountdown, hdc
    cmp gPaused, 0
    je raceSceneDone
    INVOKE DrawPause, hdc

raceSceneDone:
    ret

scenePause:
    INVOKE DrawTrack, hdc
    INVOKE DrawCars, hdc
    INVOKE DrawPause, hdc
    ret

sceneHelp:
    INVOKE DrawHelp, hdc
    ret

sceneResults:
    INVOKE DrawResults, hdc
    ret

DrawScene ENDP
END