
; MASM x86 + Irvine32 + Win32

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
EXTERN gLastUpdateTick:DWORD
EXTERN gRaceTimeAccumulator:DWORD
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
EXTERN gOpponentCar:DWORD
EXTERN gRoadOffset:DWORD
EXTERN gSceneryOffset:DWORD

.data

; Player speed uses 15 km/h steps plus a fractional remainder for exact caps.
; Boosters add 60 km/h to these normal-speed ceilings.
playerSpeedLimitsKmh DWORD 220,230,210,220,210
carTopSpeedKmh DWORD 280,290,270,280,270
carSteeringSteps DWORD 9,6,8,10,9
; AI cruise speeds use the same internal 15 km/h units as the race progress.
cpuCarBaseSpeeds DWORD 11,8,10,7,12
cpuStartLanes DWORD 0,1,3,4

; Internal race state.
finishProgress DWORD TOTAL_CARS DUP(0)
itemLayoutSeed DWORD 0
playerDistanceRemainder DWORD 0
playerDistanceStep DWORD 0
carriedLevelScore DWORD 0
highScoreFileName BYTE "HighScore.txt",0
legacyHighScoreFileName BYTE "HighScore.dat",0
highScoreNamePrefix BYTE "NAME=",0
highScoreScorePrefix BYTE "SCORE=",0
noHighScoreName BYTE "NONE",0
highScoreRecord DWORD 0
highScoreNameRecord BYTE MAX_DRIVER_NAME+1 DUP(0)
highScoreTextBuffer BYTE 64 DUP(0)
highScoreDigitBuffer BYTE 12 DUP(0)
highScoreBytesRead DWORD 0
highScoreTextLength DWORD 0
highScoreHandle DWORD 0

; Finish order: 0 = player, 1..4 = opponents.
finishOrder DWORD 5 DUP(0)

opponentName1 BYTE "NISSAN GT-R",0
opponentName2 BYTE "DODGE CHARGER",0
opponentName3 BYTE "TOYOTA SUPRA",0
opponentName4 BYTE "MITSUBISHI ECLIPSE",0
opponentName5 BYTE "MAZDA RX-7",0

namePointers DWORD OFFSET gDriverName
             DWORD OFFSET opponentName1
             DWORD OFFSET opponentName2
             DWORD OFFSET opponentName3
             DWORD OFFSET opponentName4
             DWORD OFFSET opponentName5

carNamePointers DWORD OFFSET opponentName1, OFFSET opponentName2, \
                 OFFSET opponentName3, OFFSET opponentName4, \
                 OFFSET opponentName5

.code

PUBLIC UpdateGame
PUBLIC HandleGameKey
PUBLIC HandleKeyUp
PUBLIC HandleNameChar
PUBLIC ClearDriverName
PUBLIC InitializeRace
PUBLIC FinishRace
PUBLIC LoadHighScore
PUBLIC carTopSpeedKmh

; RandomNumber
; Input: maximum
; Output: EAX = random number from 0 to maximum-1

RandomNumber PROC USES ebx edx, maximum:DWORD
    mov eax, gRandomSeed
    imul eax, 214013
    add eax, 2531011
    mov gRandomSeed, eax

    shr eax, 16
    and eax, 7FFFh

    xor edx, edx
    mov ebx, maximum

    test ebx, ebx
    jz randomDone

    div ebx
    mov eax, edx

randomDone:
    ret

RandomNumber ENDP

; =========================================================
; SaveHighScoreText
; Writes a readable NAME=... , SCORE=... , record to HighScore.txt.

SaveHighScoreText PROC USES eax ebx ecx edx esi edi

    mov edi, OFFSET highScoreTextBuffer

    mov esi, OFFSET highScoreNamePrefix
saveNamePrefixLoop:
    mov al, BYTE PTR [esi]
    test al, al
    jz saveNameValueStart
    mov BYTE PTR [edi], al
    inc esi
    inc edi
    jmp saveNamePrefixLoop

saveNameValueStart:
    mov esi, OFFSET gHighScoreName
saveNameValueLoop:
    mov al, BYTE PTR [esi]
    test al, al
    jz saveNameLineEnd
    mov BYTE PTR [edi], al
    inc esi
    inc edi
    jmp saveNameValueLoop

saveNameLineEnd:
    mov BYTE PTR [edi], 0Dh
    inc edi
    mov BYTE PTR [edi], 0Ah
    inc edi

    mov esi, OFFSET highScoreScorePrefix
saveScorePrefixLoop:
    mov al, BYTE PTR [esi]
    test al, al
    jz saveScoreDigitsStart
    mov BYTE PTR [edi], al
    inc esi
    inc edi
    jmp saveScorePrefixLoop

saveScoreDigitsStart:
    mov esi, OFFSET highScoreDigitBuffer+11
    mov BYTE PTR [esi], 0
    mov eax, gHighScore
    mov ebx, 10
saveScoreDigitLoop:
    xor edx, edx
    div ebx
    add dl, '0'
    dec esi
    mov BYTE PTR [esi], dl
    test eax, eax
    jnz saveScoreDigitLoop

saveScoreCopyLoop:
    mov al, BYTE PTR [esi]
    test al, al
    jz saveScoreLineEnd
    mov BYTE PTR [edi], al
    inc esi
    inc edi
    jmp saveScoreCopyLoop

saveScoreLineEnd:
    mov BYTE PTR [edi], 0Dh
    inc edi
    mov BYTE PTR [edi], 0Ah
    inc edi
    mov eax, edi
    sub eax, OFFSET highScoreTextBuffer
    mov highScoreTextLength, eax

    mov edx, OFFSET highScoreFileName
    call CreateOutputFile
    cmp eax, -1
    je saveHighScoreTextDone

    mov highScoreHandle, eax
    mov eax, highScoreHandle
    mov edx, OFFSET highScoreTextBuffer
    mov ecx, highScoreTextLength
    call WriteToFile
    mov eax, highScoreHandle
    call CloseFile

saveHighScoreTextDone:
    ret

SaveHighScoreText ENDP

; =========================================================
; AdoptLegacyHighScore
; Converts the previous fixed binary record to the text format.

AdoptLegacyHighScore PROC USES eax ecx esi edi

    mov eax, DWORD PTR highScoreRecord
    mov gHighScore, eax
    mov esi, OFFSET highScoreNameRecord
    mov edi, OFFSET gHighScoreName
    mov ecx, MAX_DRIVER_NAME+1
    cld
    rep movsb
    mov BYTE PTR [gHighScoreName+MAX_DRIVER_NAME], 0
    call SaveHighScoreText
    ret

AdoptLegacyHighScore ENDP

; =========================================================
; ParseHighScoreText
; Reads the two-line NAME=... , SCORE=... ,text representation.
; EAX = 1 on success, 0 for an invalid file.

ParseHighScoreText PROC USES ebx ecx edx esi edi

    mov esi, OFFSET highScoreTextBuffer
    cmp BYTE PTR [esi], 'N'
    jne parseHighScoreInvalid
    cmp BYTE PTR [esi+1], 'A'
    jne parseHighScoreInvalid
    cmp BYTE PTR [esi+2], 'M'
    jne parseHighScoreInvalid
    cmp BYTE PTR [esi+3], 'E'
    jne parseHighScoreInvalid
    cmp BYTE PTR [esi+4], '='
    jne parseHighScoreInvalid
    add esi, 5

    mov edi, OFFSET highScoreNameRecord
    mov ecx, MAX_DRIVER_NAME+1
    xor eax, eax
    cld
    rep stosb
    xor ebx, ebx

parseHighScoreName:
    mov al, BYTE PTR [esi]
    test al, al
    jz parseHighScoreInvalid
    cmp al, 0Dh
    je parseHighScoreNameCR
    cmp al, 0Ah
    je parseHighScoreNameLF
    cmp ebx, MAX_DRIVER_NAME
    jae parseHighScoreInvalid
    mov BYTE PTR [highScoreNameRecord+ebx], al
    inc ebx
    inc esi
    jmp parseHighScoreName

parseHighScoreNameCR:
    inc esi
    cmp BYTE PTR [esi], 0Ah
    jne parseHighScoreScorePrefix
    inc esi
    jmp parseHighScoreScorePrefix

parseHighScoreNameLF:
    inc esi

parseHighScoreScorePrefix:
    test ebx, ebx
    jz parseHighScoreInvalid
    cmp BYTE PTR [esi], 'S'
    jne parseHighScoreInvalid
    cmp BYTE PTR [esi+1], 'C'
    jne parseHighScoreInvalid
    cmp BYTE PTR [esi+2], 'O'
    jne parseHighScoreInvalid
    cmp BYTE PTR [esi+3], 'R'
    jne parseHighScoreInvalid
    cmp BYTE PTR [esi+4], 'E'
    jne parseHighScoreInvalid
    cmp BYTE PTR [esi+5], '='
    jne parseHighScoreInvalid
    add esi, 6

    xor eax, eax
    xor ebx, ebx
parseHighScoreDigits:
    mov dl, BYTE PTR [esi]
    test dl, dl
    jz parseHighScoreDigitsDone
    cmp dl, 0Dh
    je parseHighScoreDigitsDone
    cmp dl, 0Ah
    je parseHighScoreDigitsDone
    cmp dl, '0'
    jb parseHighScoreInvalid
    cmp dl, '9'
    ja parseHighScoreInvalid
    imul eax, 10
    movzx edx, dl
    sub edx, '0'
    add eax, edx
    inc ebx
    inc esi
    jmp parseHighScoreDigits

parseHighScoreDigitsDone:
    test ebx, ebx
    jz parseHighScoreInvalid
    mov gHighScore, eax
    mov esi, OFFSET highScoreNameRecord
    mov edi, OFFSET gHighScoreName
    mov ecx, MAX_DRIVER_NAME+1
    cld
    rep movsb
    mov BYTE PTR [gHighScoreName+MAX_DRIVER_NAME], 0
    mov eax, 1
    ret

parseHighScoreInvalid:
    xor eax, eax
    ret

ParseHighScoreText ENDP

; =========================================================
; LoadHighScore
; Reads text first, then imports a legacy HighScore.dat if present.

LoadHighScore PROC USES eax ecx edx esi edi
    mov gHighScore, 0
    mov esi, OFFSET noHighScoreName
    mov edi, OFFSET gHighScoreName
    mov ecx, 5
    cld
    rep movsb

    mov edx, OFFSET highScoreFileName
    call OpenInputFile
    cmp eax, -1
    je loadHighScoreLegacyFile

    mov highScoreHandle, eax
    mov eax, highScoreHandle
    mov edx, OFFSET highScoreTextBuffer
    mov ecx, 63
    call ReadFromFile
    jc loadHighScoreTextCloseLegacy
    mov highScoreBytesRead, eax
    mov BYTE PTR [highScoreTextBuffer+eax], 0
    call ParseHighScoreText
    cmp eax, 1
    je loadHighScoreTextCloseDone

    ; Accept a renamed old binary file and convert it to readable text.
    cmp highScoreBytesRead, HIGH_SCORE_RECORD_SIZE
    jne loadHighScoreTextCloseLegacy
    mov eax, DWORD PTR [highScoreTextBuffer]
    mov DWORD PTR highScoreRecord, eax
    mov esi, OFFSET highScoreTextBuffer+4
    mov edi, OFFSET highScoreNameRecord
    mov ecx, MAX_DRIVER_NAME+1
    cld
    rep movsb
    mov eax, highScoreHandle
    call CloseFile
    call AdoptLegacyHighScore
    ret

loadHighScoreTextCloseLegacy:
    mov eax, highScoreHandle
    call CloseFile
    jmp loadHighScoreLegacyFile

loadHighScoreTextCloseDone:
    mov eax, highScoreHandle
    call CloseFile
    ret

loadHighScoreLegacyFile:
    mov edx, OFFSET legacyHighScoreFileName
    call OpenInputFile
    cmp eax, -1
    je loadHighScoreDone
    mov highScoreHandle, eax
    mov eax, highScoreHandle
    mov edx, OFFSET highScoreRecord
    mov ecx, HIGH_SCORE_RECORD_SIZE
    call ReadFromFile
    jc loadHighScoreLegacyClose
    cmp eax, HIGH_SCORE_RECORD_SIZE
    jne loadHighScoreLegacyClose
    mov esi, OFFSET highScoreRecord+4
    mov edi, OFFSET highScoreNameRecord
    mov ecx, MAX_DRIVER_NAME+1
    cld
    rep movsb
    mov eax, highScoreHandle
    call CloseFile
    call AdoptLegacyHighScore
    ret

loadHighScoreLegacyClose:
    mov eax, highScoreHandle
    call CloseFile

loadHighScoreDone:
    ret

LoadHighScore ENDP

; =========================================================
; UpdateHighScore
; Saves only a new record to the readable HighScore.txt file.

UpdateHighScore PROC USES eax ecx edx esi edi
    mov eax, gScore
    cmp eax, gHighScore
    jbe updateHighScoreDone

    mov gHighScore, eax
    mov edi, OFFSET gHighScoreName
    mov ecx, MAX_DRIVER_NAME+1
    xor eax, eax
    cld
    rep stosb

    mov esi, OFFSET gDriverName
    mov edi, OFFSET gHighScoreName
    mov ecx, MAX_DRIVER_NAME+1
    cld
    rep movsb
    call SaveHighScoreText

updateHighScoreDone:
    ret

UpdateHighScore ENDP

; =========================================================
; GetLaneCenter
; EAX = center X for lane 0..4 within the selected road.

GetLaneCenter PROC STDCALL USES ebx ecx edx, laneIndex:DWORD

    mov eax, gRoadRight
    sub eax, gRoadLeft
    mov ebx, 5
    xor edx, edx
    div ebx
    mov ecx, eax

    mov eax, laneIndex
    imul eax, ecx
    add eax, gRoadLeft
    shr ecx, 1
    add eax, ecx
    ret

GetLaneCenter ENDP

; =========================================================
; RandomTrackX
; EAX = random point inside the road, with car-sized margins.

RandomTrackX PROC USES ecx
    mov eax, gRoadRight
    sub eax, gRoadLeft
    sub eax, 40
    INVOKE RandomNumber, eax
    add eax, gRoadLeft
    add eax, 20
    ret

RandomTrackX ENDP

; =========================================================
; InitializeLapItems
; Places the document's per-lap item counts across the lap distance.
; Items are collected once and do not respawn until the next lap.

InitializeLapItems PROC USES eax ebx ecx
    LOCAL savedRandomSeed:DWORD

    ; Rebuild the same track-item layout each lap without rewinding CPU AI RNG.
    mov eax, gRandomSeed
    mov savedRandomSeed, eax
    mov eax, itemLayoutSeed
    mov gRandomSeed, eax

    mov ecx, MAX_COINS
    xor ebx, ebx
lapCoinLoop:
    cmp ebx, gCoinCount
    jae clearCoinEntry
    INVOKE RandomTrackX
    mov DWORD PTR [gCoinX + ebx*4], eax
    INVOKE RandomNumber, gLapDistance
    neg eax
    sub eax, 40
    mov DWORD PTR [gCoinY + ebx*4], eax
    mov DWORD PTR [gCoinActive + ebx*4], 1
    jmp lapCoinNext
clearCoinEntry:
    mov DWORD PTR [gCoinActive + ebx*4], 0
lapCoinNext:
    inc ebx
    loop lapCoinLoop

    mov ecx, MAX_OBSTACLES
    xor ebx, ebx
lapObstacleLoop:
    cmp ebx, gObstacleCount
    jae clearObstacleEntry
    INVOKE RandomTrackX
    mov DWORD PTR [gObstacleX + ebx*4], eax
    INVOKE RandomNumber, gLapDistance
    neg eax
    sub eax, 80
    mov DWORD PTR [gObstacleY + ebx*4], eax
    mov DWORD PTR [gObstacleActive + ebx*4], 1
    jmp lapObstacleNext
clearObstacleEntry:
    mov DWORD PTR [gObstacleActive + ebx*4], 0
lapObstacleNext:
    inc ebx
    loop lapObstacleLoop

    mov ecx, MAX_BOOSTERS
    xor ebx, ebx
lapBoosterLoop:
    cmp ebx, gBoosterCount
    jae clearBoosterEntry
    INVOKE RandomTrackX
    mov DWORD PTR [gBoosterX + ebx*4], eax
    INVOKE RandomNumber, gLapDistance
    neg eax
    sub eax, 120
    mov DWORD PTR [gBoosterY + ebx*4], eax
    mov DWORD PTR [gBoosterActive + ebx*4], 1
    jmp lapBoosterNext
clearBoosterEntry:
    mov DWORD PTR [gBoosterActive + ebx*4], 0
lapBoosterNext:
    inc ebx
    loop lapBoosterLoop

    mov eax, savedRandomSeed
    mov gRandomSeed, eax
    ret

InitializeLapItems ENDP

; =========================================================
; OpponentLaneSafe
; EAX = 1 if a proposed CPU lane is clear, otherwise 0.

OpponentLaneSafe PROC STDCALL USES ebx ecx edx esi, \
    opponentIndex:DWORD, laneIndex:DWORD

    LOCAL candidateX:DWORD
    LOCAL candidateY:DWORD

    INVOKE GetLaneCenter, laneIndex
    mov candidateX, eax
    mov ebx, opponentIndex
    mov eax, DWORD PTR [gOpponentY + ebx*4]
    mov candidateY, eax

    ; Do not switch into the player's immediate space.
    mov eax, candidateY
    sub eax, gPlayerY
    cmp eax, -70
    jl laneCheckOtherCars
    cmp eax, 70
    jg laneCheckOtherCars
    mov eax, candidateX
    sub eax, gPlayerX
    cmp eax, -60
    jl laneCheckOtherCars
    cmp eax, 60
    jle laneUnsafe

laneCheckOtherCars:
    xor esi, esi
laneOtherLoop:
    cmp esi, MAX_OPPONENTS
    jge laneSafe
    cmp esi, opponentIndex
    je laneOtherNext

    mov eax, candidateY
    sub eax, DWORD PTR [gOpponentY + esi*4]
    cmp eax, -70
    jl laneOtherNext
    cmp eax, 70
    jg laneOtherNext
    mov eax, candidateX
    sub eax, DWORD PTR [gOpponentX + esi*4]
    cmp eax, -60
    jl laneOtherNext
    cmp eax, 60
    jle laneUnsafe

laneOtherNext:
    inc esi
    jmp laneOtherLoop

laneUnsafe:
    xor eax, eax
    ret
laneSafe:
    mov eax, 1
    ret

OpponentLaneSafe ENDP

; =========================================================
; ApplyOpponentPenalty

ApplyOpponentPenalty PROC STDCALL USES eax ebx, opponentIndex:DWORD, amount:DWORD
    mov ebx, opponentIndex
    mov eax, DWORD PTR [gOpponentScore + ebx*4]
    cmp eax, amount
    jb cpuPenaltyFloor
    sub eax, amount
    mov DWORD PTR [gOpponentScore + ebx*4], eax
    ret
cpuPenaltyFloor:
    mov ebx, opponentIndex
    mov DWORD PTR [gOpponentScore + ebx*4], 0
    ret

ApplyOpponentPenalty ENDP

; =========================================================
; ReducePlayerSpeed / ReduceOpponentSpeed
; Applies collision or braking losses without underflow.

ReducePlayerSpeed PROC STDCALL USES eax ecx edx, amount:DWORD
    mov eax, gPlayerSpeed
    imul eax, 15
    add eax, gPlayerSpeedExtra
    mov ecx, amount
    imul ecx, 15
    cmp eax, ecx
    jbe reducePlayerToZero
    sub eax, ecx
    xor edx, edx
    mov ecx, 15
    div ecx
    mov gPlayerSpeed, eax
    mov gPlayerSpeedExtra, edx
    ret
reducePlayerToZero:
    mov gPlayerSpeed, 0
    mov gPlayerSpeedExtra, 0
    ret

ReducePlayerSpeed ENDP

ReduceOpponentSpeed PROC STDCALL USES eax ebx, \
    opponentIndex:DWORD, amount:DWORD

    mov ebx, opponentIndex
    mov eax, DWORD PTR [gOpponentSpeed + ebx*4]
    cmp eax, amount
    jbe reduceOpponentToMinimum
    sub eax, amount
    cmp eax, 3
    jae storeReducedOpponentSpeed
reduceOpponentToMinimum:
    mov eax, 3
storeReducedOpponentSpeed:
    mov DWORD PTR [gOpponentSpeed + ebx*4], eax
    ret

ReduceOpponentSpeed ENDP

; =========================================================
; InitializeRace

InitializeRace PROC USES eax ebx ecx edx
    ; Guard array indices if a stale or malformed game state reaches setup.
    cmp gCar, TOTAL_CARS
    jb initializeCarIndexReady
    mov gCar, 0
initializeCarIndexReady:
    cmp gLevel, 1
    jbe initializeLevelReady
    mov gLevel, 0
initializeLevelReady:

    ; The supplied project brief defines the road and item counts by level.
    cmp gLevel, 0
    jne initializeDesert
    mov gRoadLeft, 280
    mov gRoadRight, 720
    mov gLapDistance, LEVEL1_LAP_DISTANCE
    mov gCoinCount, 8
    mov gObstacleCount, 3
    mov gBoosterCount, 2
    jmp initializeRoadReady
initializeDesert:
    mov gRoadLeft, 340
    mov gRoadRight, 660
    mov gLapDistance, LEVEL2_LAP_DISTANCE
    mov gCoinCount, 14
    mov gObstacleCount, 10
    mov gBoosterCount, 2
initializeRoadReady:
    mov eax, gLapDistance
    imul eax, TOTAL_LAPS
    mov gRaceDistance, eax

    mov gLap, 1
    mov gScore, 0
    mov gCoinsCollected, 0
    mov gPenaltyPoints, 0
    mov gCollisionCount, 0
    mov gBoundaryHitCount, 0
    mov gRaceTicks, 0
    mov gLastUpdateTick, 0
    mov gRaceTimeAccumulator, 0
    mov gPlayerX, PLAYER_START_X
    mov gPlayerY, PLAYER_START_Y
    mov gPlayerSpeed, 0
    mov gPlayerSpeedExtra, 0
    mov playerDistanceRemainder, 0
    mov playerDistanceStep, 0
    mov gPlayerSlowTicks, 0
    mov gPaused, 0
    mov gBoostTicks, 0
    mov gRaceOver, 0
    mov gKeyW, 0
    mov gKeyA, 0
    mov gKeyS, 0
    mov gKeyD, 0
    mov gCountdownTicks, 210
    mov gPlayerProgress, 0
    mov gPlayerFinished, 0
    mov gPlayerPosition, 0
    mov gResultsChoice, 0
    mov gFinishCount, 0
    mov gBoundaryCooldown, 0
    mov gRoadOffset, 0
    mov gSceneryOffset, 0

    mov ecx, TOTAL_CARS
    xor ebx, ebx
clearFinishEntries:
    mov DWORD PTR [finishOrder + ebx*4], 0
    mov DWORD PTR [finishProgress + ebx*4], 0
    inc ebx
    loop clearFinishEntries

    ; Keep the player's selected car and use the remaining four models for CPU.
    xor ebx, ebx
    xor edx, edx
assignOpponentModels:
    cmp ebx, MAX_OPPONENTS
    jge opponentModelsReady
    cmp edx, gCar
    je nextOpponentModel
    mov DWORD PTR [gOpponentCar + ebx*4], edx
    mov eax, DWORD PTR [carNamePointers + edx*4]
    mov DWORD PTR [namePointers + ebx*4 + 4], eax
    inc ebx
nextOpponentModel:
    inc edx
    cmp edx, TOTAL_CARS
    jl assignOpponentModels
opponentModelsReady:

    mov ecx, MAX_OPPONENTS
    xor ebx, ebx
clearOpponentEntries:
    mov DWORD PTR [gOpponentProgress + ebx*4], 0
    mov DWORD PTR [gOpponentFinished + ebx*4], 0
    mov DWORD PTR [gOpponentHitCooldown + ebx*4], 0
    mov DWORD PTR [gOpponentLaneCooldown + ebx*4], 0
    mov DWORD PTR [gOpponentSpeedCooldown + ebx*4], 0
    mov DWORD PTR [gOpponentSlowTicks + ebx*4], 0
    mov DWORD PTR [gOpponentBoostTicks + ebx*4], 0
    mov DWORD PTR [gOpponentScore + ebx*4], 0
    mov DWORD PTR [gOpponentLap + ebx*4], 1
    mov DWORD PTR [gOpponentY + ebx*4], PLAYER_START_Y
    mov eax, DWORD PTR [gOpponentCar + ebx*4]
    mov eax, DWORD PTR [cpuCarBaseSpeeds + eax*4]
    mov DWORD PTR [gOpponentSpeed + ebx*4], eax
    mov DWORD PTR [gOpponentCruiseSpeed + ebx*4], eax
    mov eax, DWORD PTR [cpuStartLanes + ebx*4]
    mov DWORD PTR [gOpponentLane + ebx*4], eax
    INVOKE GetLaneCenter, eax
    mov DWORD PTR [gOpponentX + ebx*4], eax
    mov DWORD PTR [gOpponentTargetX + ebx*4], eax
    inc ebx
    dec ecx
    jz clearOpponentEntriesDone
    jmp clearOpponentEntries
clearOpponentEntriesDone:

    ; Advance the pseudorandom stream before each race so item placements
    ; differ between races, while InitializeLapItems reuses this seed each lap.
    mov eax, gRandomSeed
    imul eax, 214013
    add eax, 2531011
    mov gRandomSeed, eax
    mov itemLayoutSeed, eax
    INVOKE InitializeLapItems

    mov gScreen, SCREEN_RACE
    ret

InitializeRace ENDP

; =========================================================
; HandleGameKey

ClearDriverName PROC STDCALL USES eax ecx edi
    mov edi, OFFSET gDriverName
    mov ecx, MAX_DRIVER_NAME+1
    xor eax, eax
    rep stosb
    ret

ClearDriverName ENDP

HandleGameKey PROC USES eax, key:DWORD
    mov eax, key
    ; ---------------- DRIVER NAME ENTRY ----------------

    cmp gScreen, SCREEN_NAME
    jne checkMainMenu

    cmp eax, VK_RETURN
    je nameEntryComplete
    cmp eax, VK_ESCAPE
    je nameEntryCancel
    ret

nameEntryComplete:
    cmp BYTE PTR [gDriverName], 0
    jne nameEntryContinue
    mov BYTE PTR [gDriverName], 'P'
    mov BYTE PTR [gDriverName+1], 'L'
    mov BYTE PTR [gDriverName+2], 'A'
    mov BYTE PTR [gDriverName+3], 'Y'
    mov BYTE PTR [gDriverName+4], 'E'
    mov BYTE PTR [gDriverName+5], 'R'
    mov BYTE PTR [gDriverName+6], 0
nameEntryContinue:
    mov gScreen, SCREEN_LEVEL
    ret

nameEntryCancel:
    mov gScreen, SCREEN_MENU
    ret

checkMainMenu:
    ; ---------------- MENU ----------------

    cmp gScreen, SCREEN_MENU
    jne checkLevelKeys

    cmp eax, VK_UP
    jne menuDown

    dec gMenuChoice
    cmp gMenuChoice, 0
    jge menuDone
    mov gMenuChoice, 2
    ret

menuDown:
    cmp eax, VK_DOWN
    jne menuEnter

    inc gMenuChoice
    cmp gMenuChoice, 3
    jl menuDone
    mov gMenuChoice, 0
    ret

menuEnter:
    cmp eax, VK_RETURN
    jne menuHelp

    cmp gMenuChoice, 0
    je menuStart

    cmp gMenuChoice, 1
    je menuShowHelp

    ; Let WM_DESTROY perform timer, music and bitmap cleanup.
    INVOKE DestroyWindow, gWindow
    ret

menuStart:
    INVOKE ClearDriverName
    mov gScreen, SCREEN_NAME
    ret

menuShowHelp:
    mov gScreen, SCREEN_HELP
    ret

menuHelp:
    cmp eax, 49h                 ; I key
    jne menuDone

    mov gScreen, SCREEN_HELP

menuDone:
    ret
    ; ---------------- TRACK SELECTION ----------------

checkLevelKeys:
    cmp gScreen, SCREEN_LEVEL
    jne checkCarKeys

    cmp eax, VK_LEFT
    jne levelRight

    mov gLevel, 0
    ret

levelRight:
    cmp eax, VK_RIGHT
    jne levelEnter

    mov gLevel, 1
    ret

levelEnter:
    cmp eax, VK_RETURN
    jne levelEscape

    mov gScreen, SCREEN_CAR
    ret

levelEscape:
    cmp eax, VK_ESCAPE
    jne keyDone

    mov gScreen, SCREEN_NAME
    ret
    ; ---------------- CAR SELECTION ----------------

checkCarKeys:
    cmp gScreen, SCREEN_CAR
    jne checkRaceKeys

    cmp eax, VK_LEFT
    jne carRight

    dec gCar
    cmp gCar, 0
    jge keyDone

    mov gCar, 4
    ret

carRight:
    cmp eax, VK_RIGHT
    jne carEnter

    inc gCar
    cmp gCar, 5
    jl keyDone

    mov gCar, 0
    ret

carEnter:
    cmp eax, VK_RETURN
    jne carEscape

    INVOKE InitializeRace
    ret

carEscape:
    cmp eax, VK_ESCAPE
    jne keyDone

    mov gScreen, SCREEN_LEVEL
    ret
    ; ---------------- RACE ----------------

checkRaceKeys:
    cmp gScreen, SCREEN_RACE
    jne checkHelpKeys

    cmp gPaused, 0
    jne pausedRaceKeys

    cmp eax, VK_P
    je pauseRace
    cmp eax, VK_ESCAPE
    je pauseRace
    jmp raceQuit

pauseRace:
    mov gPaused, 1
    ret

pausedRaceKeys:
    cmp eax, VK_RETURN
    je resumeRace
    cmp eax, VK_P
    je resumeRace
    cmp eax, VK_ESCAPE
    je resumeRace
    cmp eax, VK_X
    jne keyDone
    jmp raceQuitNow

raceQuit:
    cmp eax, VK_X
    jne keyDone

raceQuitNow:
    mov gKeyW, 0
    mov gKeyA, 0
    mov gKeyS, 0
    mov gKeyD, 0
    mov gPaused, 0
    mov gRaceOver, 1
    mov gScreen, SCREEN_MENU
    ret

resumeRace:
    mov gPaused, 0
    ret
    ; ---------------- HELP ----------------

checkHelpKeys:
    cmp gScreen, SCREEN_HELP
    jne checkResultsKeys

    cmp eax, VK_ESCAPE
    je helpBack

    cmp eax, VK_RETURN
    jne keyDone

helpBack:
    mov gScreen, SCREEN_MENU
    ret
    ; ---------------- RESULTS ----------------

checkResultsKeys:
    cmp gScreen, SCREEN_RESULTS
    jne keyDone

    cmp eax, VK_UP
    jne resultsDown
    dec gResultsChoice
    cmp gLevel, 0
    jne resultsUpLevelTwo
    cmp gResultsChoice, 0
    jge keyDone
    mov gResultsChoice, 3
    ret

resultsUpLevelTwo:
    cmp gResultsChoice, 0
    jge keyDone
    mov gResultsChoice, 2
    ret

resultsDown:
    cmp eax, VK_DOWN
    jne resultsEnter
    inc gResultsChoice
    cmp gLevel, 0
    jne resultsDownLevelTwo
    cmp gResultsChoice, 4
    jl keyDone
    mov gResultsChoice, 0
    ret

resultsDownLevelTwo:
    cmp gResultsChoice, 3
    jl keyDone
    mov gResultsChoice, 0
    ret

resultsEnter:
    cmp eax, VK_RETURN
    jne resultsEscape

    cmp gLevel, 0
    jne resultsLevelTwoEnter
    cmp gResultsChoice, 0
    je resultsNextLevel
    cmp gResultsChoice, 1
    je resultsRaceAgain
    cmp gResultsChoice, 2
    je resultsCancel
    jmp resultsBack

resultsLevelTwoEnter:
    cmp gResultsChoice, 0
    je resultsRaceAgain
    cmp gResultsChoice, 1
    je resultsCancel
    jmp resultsBack

resultsNextLevel:
    mov eax, gScore
    mov carriedLevelScore, eax
    mov gLevel, 1
    INVOKE InitializeRace
    mov eax, carriedLevelScore
    mov gScore, eax
    ret

resultsRaceAgain:
    mov gLevel, 0
    INVOKE InitializeRace
    ret

resultsCancel:
    mov gMenuChoice, 0
    mov gScreen, SCREEN_MENU
    ret

resultsBack:
    mov gScreen, SCREEN_CAR
    ret

resultsEscape:
    cmp eax, VK_ESCAPE
    jne keyDone

    mov gScreen, SCREEN_CAR

keyDone:
    ret

HandleGameKey ENDP

; =========================================================
; HandleNameChar
; Accepts printable ASCII and Backspace while entering the driver name.

HandleNameChar PROC STDCALL USES eax ecx esi, charValue:DWORD

    cmp gScreen, SCREEN_NAME
    jne nameCharDone

    mov eax, charValue
    cmp eax, 8
    je nameCharBackspace
    cmp eax, 32
    jb nameCharDone
    cmp eax, 126
    ja nameCharDone

    mov esi, OFFSET gDriverName
    xor ecx, ecx
nameCharLengthLoop:
    cmp BYTE PTR [esi+ecx], 0
    je nameCharAppend
    inc ecx
    cmp ecx, MAX_DRIVER_NAME
    jb nameCharLengthLoop
    jmp nameCharDone

nameCharAppend:
    cmp ecx, MAX_DRIVER_NAME
    jae nameCharDone
    mov BYTE PTR [esi+ecx], al
    inc ecx
    mov BYTE PTR [esi+ecx], 0
    jmp nameCharDone

nameCharBackspace:
    mov esi, OFFSET gDriverName
    xor ecx, ecx
nameCharBackspaceScan:
    cmp BYTE PTR [esi+ecx], 0
    je nameCharBackspaceReady
    inc ecx
    cmp ecx, MAX_DRIVER_NAME
    jb nameCharBackspaceScan
nameCharBackspaceReady:
    test ecx, ecx
    jz nameCharDone
    dec ecx
    mov BYTE PTR [esi+ecx], 0

nameCharDone:
    ret

HandleNameChar ENDP

; =========================================================
; HandleKeyUp

HandleKeyUp PROC, key:DWORD

    mov eax, key

    cmp eax, VK_W
    jne keyUpA

    mov gKeyW, 0
    ret

keyUpA:
    cmp eax, VK_A
    jne keyUpS
    mov gKeyA, 0
    ret

keyUpS:
    cmp eax, VK_S
    jne keyUpD

    mov gKeyS, 0
    ret

keyUpD:
    cmp eax, VK_D
    jne keyUpDone
    mov gKeyD, 0

keyUpDone:
    ret

HandleKeyUp ENDP

; =========================================================
; ApplyPenalty
; Keeps the visible race score at zero or above.

ApplyPenalty PROC STDCALL USES eax, amount:DWORD
    mov eax, amount
    add gPenaltyPoints, eax
    mov eax, gScore
    cmp eax, amount
    jb penaltyFloor
    sub eax, amount
    mov gScore, eax
    ret

penaltyFloor:
    mov gScore, 0
    ret

ApplyPenalty ENDP

; =========================================================
; UpdateTrackItems
; Moves items with the player and resolves player collection/hits.

UpdateTrackItems PROC USES eax ebx ecx edx esi
    xor esi, esi
playerCoinLoop:
    cmp esi, gCoinCount
    jge playerObstacleStart
    cmp DWORD PTR [gCoinActive + esi*4], 0
    je playerCoinNext
    mov eax, playerDistanceStep
    add DWORD PTR [gCoinY + esi*4], eax
    mov eax, DWORD PTR [gCoinY + esi*4]
    sub eax, gPlayerY
    cmp eax, -35
    jl playerCoinExpire
    cmp eax, 35
    jg playerCoinExpire
    mov eax, DWORD PTR [gCoinX + esi*4]
    sub eax, gPlayerX
    cmp eax, -35
    jl playerCoinNext
    cmp eax, 35
    jg playerCoinNext
    add gScore, COIN_REWARD
    inc gCoinsCollected
    mov DWORD PTR [gCoinActive + esi*4], 0
    jmp playerCoinNext
playerCoinExpire:
    cmp DWORD PTR [gCoinY + esi*4], 720
    jle playerCoinNext
    mov DWORD PTR [gCoinActive + esi*4], 0
playerCoinNext:
    inc esi
    jmp playerCoinLoop

playerObstacleStart:
    xor esi, esi
playerObstacleLoop:
    cmp esi, gObstacleCount
    jge playerBoosterStart
    cmp DWORD PTR [gObstacleActive + esi*4], 0
    je playerObstacleNext
    mov eax, playerDistanceStep
    add DWORD PTR [gObstacleY + esi*4], eax
    mov eax, DWORD PTR [gObstacleY + esi*4]
    sub eax, gPlayerY
    cmp eax, -15
    jl playerObstacleExpire
    cmp eax, 55
    jg playerObstacleExpire
    mov eax, DWORD PTR [gObstacleX + esi*4]
    sub eax, gPlayerX
    cmp eax, -38
    jl playerObstacleNext
    cmp eax, 38
    jg playerObstacleNext
    INVOKE ApplyPenalty, OBSTACLE_PENALTY
    inc gCollisionCount
    mov DWORD PTR [gObstacleActive + esi*4], 0
    mov eax, DWORD PTR [gObstacleY + esi*4]
    sub eax, gPlayerY
    cmp eax, 10
    jg playerObstacleSideHit

    ; A front hit knocks the car back along the lap and on screen.
    mov eax, gPlayerProgress
    cmp eax, 160
    jbe playerFrontProgressFloor
    sub eax, 160
    mov gPlayerProgress, eax
    jmp playerFrontPosition
playerFrontProgressFloor:
    mov gPlayerProgress, 0
playerFrontPosition:
    mov eax, gPlayerY
    add eax, 12
    cmp eax, PLAYER_START_Y+24
    jle playerFrontPositionReady
    mov eax, PLAYER_START_Y+24
playerFrontPositionReady:
    mov gPlayerY, eax
    INVOKE ReducePlayerSpeed, 4
    mov gPlayerSlowTicks, 45
    jmp playerObstacleNext

playerObstacleSideHit:
    ; A side hit nudges the car away from the obstacle.
    mov eax, DWORD PTR [gObstacleX + esi*4]
    cmp eax, gPlayerX
    jge playerSideObstacleOnRight
    add gPlayerX, 10
    jmp playerSideObstacleClamp
playerSideObstacleOnRight:
    sub gPlayerX, 10
playerSideObstacleClamp:
    mov eax, gRoadLeft
    add eax, 20
    cmp gPlayerX, eax
    jge playerSideCheckRight
    mov gPlayerX, eax
playerSideCheckRight:
    mov eax, gRoadRight
    sub eax, 20
    cmp gPlayerX, eax
    jle playerSideSpeedLoss
    mov gPlayerX, eax
playerSideSpeedLoss:
    INVOKE ReducePlayerSpeed, 2
    mov gPlayerSlowTicks, 25
    jmp playerObstacleNext
playerObstacleExpire:
    cmp DWORD PTR [gObstacleY + esi*4], 720
    jle playerObstacleNext
    mov DWORD PTR [gObstacleActive + esi*4], 0
playerObstacleNext:
    inc esi
    jmp playerObstacleLoop

playerBoosterStart:
    xor esi, esi
playerBoosterLoop:
    cmp esi, gBoosterCount
    jge updateItemsDone
    cmp DWORD PTR [gBoosterActive + esi*4], 0
    je playerBoosterNext
    mov eax, playerDistanceStep
    add DWORD PTR [gBoosterY + esi*4], eax
    mov eax, DWORD PTR [gBoosterY + esi*4]
    sub eax, gPlayerY
    cmp eax, -35
    jl playerBoosterExpire
    cmp eax, 35
    jg playerBoosterExpire
    mov eax, DWORD PTR [gBoosterX + esi*4]
    sub eax, gPlayerX
    cmp eax, -35
    jl playerBoosterNext
    cmp eax, 35
    jg playerBoosterNext
    mov gBoostTicks, 150
    add gScore, BOOST_REWARD
    mov DWORD PTR [gBoosterActive + esi*4], 0
    jmp playerBoosterNext
playerBoosterExpire:
    cmp DWORD PTR [gBoosterY + esi*4], 720
    jle playerBoosterNext
    mov DWORD PTR [gBoosterActive + esi*4], 0
playerBoosterNext:
    inc esi
    jmp playerBoosterLoop

updateItemsDone:
    ret

UpdateTrackItems ENDP

; =========================================================
; UpdateOpponents
; CPU cars adjust speed, avoid nearby cars and change lanes in desert.

UpdateOpponents PROC USES eax ebx ecx edx esi
    LOCAL candidateLane:DWORD
    LOCAL opponentSpeedCeiling:DWORD

    xor esi, esi
cpuUpdateLoop:
    cmp esi, MAX_OPPONENTS
    jge cpuUpdateDone

    cmp DWORD PTR [gOpponentHitCooldown + esi*4], 0
    jle cpuHitCooldownDone
    dec DWORD PTR [gOpponentHitCooldown + esi*4]
cpuHitCooldownDone:

    cmp DWORD PTR [gOpponentSpeedCooldown + esi*4], 0
    jg cpuKeepCruiseSpeed
    INVOKE RandomNumber, 3
    dec eax
    mov ebx, DWORD PTR [gOpponentCar + esi*4]
    add eax, DWORD PTR [cpuCarBaseSpeeds + ebx*4]
    cmp eax, 6
    jge cpuSpeedMinReady
    mov eax, 6
cpuSpeedMinReady:
    cmp eax, 15
    jle cpuSpeedMaxReady
    mov eax, 15
cpuSpeedMaxReady:
    mov DWORD PTR [gOpponentCruiseSpeed + esi*4], eax
    INVOKE RandomNumber, 80
    add eax, 40
    mov DWORD PTR [gOpponentSpeedCooldown + esi*4], eax
    jmp cpuLaneLogic
cpuKeepCruiseSpeed:
    dec DWORD PTR [gOpponentSpeedCooldown + esi*4]

cpuLaneLogic:
    cmp gLevel, 1
    jne cpuMoveToLane
    cmp DWORD PTR [gOpponentLaneCooldown + esi*4], 0
    jg cpuLaneCooldown
    mov eax, DWORD PTR [gOpponentLane + esi*4]
    mov candidateLane, eax
    INVOKE RandomNumber, 2
    test eax, eax
    jz cpuTryLaneLeft
    mov eax, candidateLane
    cmp eax, 4
    jge cpuLaneAtEdge
    inc eax
    jmp cpuLaneCandidateReady
cpuTryLaneLeft:
    mov eax, candidateLane
    cmp eax, 0
    jle cpuLaneAtEdge
    dec eax
    jmp cpuLaneCandidateReady
cpuLaneCandidateReady:
    mov candidateLane, eax
    INVOKE OpponentLaneSafe, esi, candidateLane
    test eax, eax
    jz cpuLaneRetry
    mov eax, candidateLane
    mov DWORD PTR [gOpponentLane + esi*4], eax
    INVOKE GetLaneCenter, candidateLane
    mov DWORD PTR [gOpponentTargetX + esi*4], eax
    INVOKE RandomNumber, 70
    add eax, 45
    mov DWORD PTR [gOpponentLaneCooldown + esi*4], eax
    jmp cpuMoveToLane
cpuLaneRetry:
    mov DWORD PTR [gOpponentLaneCooldown + esi*4], 12
    jmp cpuMoveToLane
cpuLaneAtEdge:
    ; Do not wrap to the opposite side or reverse automatically at an edge.
    mov DWORD PTR [gOpponentLaneCooldown + esi*4], 12
    jmp cpuMoveToLane
cpuLaneCooldown:
    dec DWORD PTR [gOpponentLaneCooldown + esi*4]

cpuMoveToLane:
    mov eax, DWORD PTR [gOpponentX + esi*4]
    mov ebx, DWORD PTR [gOpponentTargetX + esi*4]
    cmp eax, ebx
    je cpuSpeedLogic
    jl cpuSteerRight
    sub eax, ebx
    cmp eax, 4
    jle cpuSnapToTarget
    sub DWORD PTR [gOpponentX + esi*4], 4
    jmp cpuSpeedLogic
cpuSteerRight:
    mov edx, ebx
    sub edx, eax
    cmp edx, 4
    jle cpuSnapToTarget
    add DWORD PTR [gOpponentX + esi*4], 4
    jmp cpuSpeedLogic
cpuSnapToTarget:
    mov DWORD PTR [gOpponentX + esi*4], ebx

cpuSpeedLogic:
    ; Keep the full car sprite inside the selected road even during lane changes.
    mov eax, gRoadLeft
    add eax, 20
    cmp DWORD PTR [gOpponentX + esi*4], eax
    jge cpuCheckRightEdge
    mov DWORD PTR [gOpponentX + esi*4], eax
cpuCheckRightEdge:
    mov eax, gRoadRight
    sub eax, 20
    cmp DWORD PTR [gOpponentX + esi*4], eax
    jle cpuApplySpeedEffects
    mov DWORD PTR [gOpponentX + esi*4], eax
cpuApplySpeedEffects:
    cmp DWORD PTR [gOpponentSlowTicks + esi*4], 0
    jle cpuSlowDone
    dec DWORD PTR [gOpponentSlowTicks + esi*4]
cpuSlowDone:
    cmp DWORD PTR [gOpponentBoostTicks + esi*4], 0
    jle cpuBoostDone
    dec DWORD PTR [gOpponentBoostTicks + esi*4]
cpuBoostDone:
    mov eax, DWORD PTR [gOpponentCruiseSpeed + esi*4]
    cmp DWORD PTR [gOpponentSlowTicks + esi*4], 0
    jle cpuNoSlow
    sub eax, 3
cpuNoSlow:
    cmp DWORD PTR [gOpponentBoostTicks + esi*4], 0
    jle cpuNoBoost
    add eax, 4
cpuNoBoost:
    cmp eax, 3
    jge cpuMinSpeedReady
    mov eax, 3
cpuMinSpeedReady:
    ; Each CPU uses its own car limit and remains at least 30 km/h below
    ; the selected player's boosted maximum.
    mov ebx, DWORD PTR [gOpponentCar + esi*4]
    mov eax, DWORD PTR [carTopSpeedKmh + ebx*4]
    sub eax, 30
    xor edx, edx
    mov ecx, 15
    div ecx
    mov opponentSpeedCeiling, eax

    mov ebx, gCar
    mov eax, DWORD PTR [carTopSpeedKmh + ebx*4]
    sub eax, 30
    xor edx, edx
    mov ecx, 15
    div ecx
    mov edx, opponentSpeedCeiling
    cmp eax, edx
    jle cpuCeilingReady
    mov eax, edx
cpuCeilingReady:
    mov edx, eax
    mov eax, DWORD PTR [gOpponentCruiseSpeed + esi*4]
    cmp eax, edx
    jle cpuMaxSpeedReady
    mov eax, edx
cpuMaxSpeedReady:
    mov DWORD PTR [gOpponentSpeed + esi*4], eax
    add DWORD PTR [gOpponentProgress + esi*4], eax

    mov eax, DWORD PTR [gOpponentProgress + esi*4]
    xor edx, edx
    div gLapDistance
    inc eax
    cmp eax, TOTAL_LAPS
    jle cpuLapReady
    mov eax, TOTAL_LAPS
cpuLapReady:
    mov DWORD PTR [gOpponentLap + esi*4], eax

    mov eax, DWORD PTR [gOpponentProgress + esi*4]
    sub eax, gPlayerProgress
    cdq
    mov ecx, 8
    idiv ecx
    mov edx, gPlayerY
    sub edx, eax
    mov DWORD PTR [gOpponentY + esi*4], edx

    inc esi
    jmp cpuUpdateLoop

cpuUpdateDone:
    ret

UpdateOpponents ENDP

; =========================================================
; UpdateCpuItems
; CPU cars can collect the same coins/boosters or hit obstacles.

UpdateCpuItems PROC USES eax ebx ecx edx esi edi
    xor edi, edi
cpuItemCarLoop:
    cmp edi, MAX_OPPONENTS
    jge cpuItemsDone

    xor esi, esi
cpuCoinCheckLoop:
    cmp esi, gCoinCount
    jge cpuObstacleCheckStart
    cmp DWORD PTR [gCoinActive + esi*4], 0
    je cpuCoinCheckNext
    mov eax, DWORD PTR [gCoinY + esi*4]
    sub eax, DWORD PTR [gOpponentY + edi*4]
    cmp eax, -38
    jl cpuCoinCheckNext
    cmp eax, 38
    jg cpuCoinCheckNext
    mov eax, DWORD PTR [gCoinX + esi*4]
    sub eax, DWORD PTR [gOpponentX + edi*4]
    cmp eax, -38
    jl cpuCoinCheckNext
    cmp eax, 38
    jg cpuCoinCheckNext
    add DWORD PTR [gOpponentScore + edi*4], COIN_REWARD
    mov DWORD PTR [gCoinActive + esi*4], 0
cpuCoinCheckNext:
    inc esi
    jmp cpuCoinCheckLoop

cpuObstacleCheckStart:
    xor esi, esi
cpuObstacleCheckLoop:
    cmp esi, gObstacleCount
    jge cpuBoosterCheckStart
    cmp DWORD PTR [gObstacleActive + esi*4], 0
    je cpuObstacleCheckNext
    mov eax, DWORD PTR [gObstacleY + esi*4]
    sub eax, DWORD PTR [gOpponentY + edi*4]
    cmp eax, -15
    jl cpuObstacleCheckNext
    cmp eax, 55
    jg cpuObstacleCheckNext
    mov eax, DWORD PTR [gObstacleX + esi*4]
    sub eax, DWORD PTR [gOpponentX + edi*4]
    cmp eax, -38
    jl cpuObstacleCheckNext
    cmp eax, 38
    jg cpuObstacleCheckNext
    INVOKE ApplyOpponentPenalty, edi, OBSTACLE_PENALTY
    mov DWORD PTR [gObstacleActive + esi*4], 0
    mov eax, DWORD PTR [gObstacleY + esi*4]
    sub eax, DWORD PTR [gOpponentY + edi*4]
    cmp eax, 10
    jg cpuObstacleSideHit

    ; A front hit moves the CPU backward and reduces its speed.
    mov eax, DWORD PTR [gOpponentProgress + edi*4]
    cmp eax, 160
    jbe cpuFrontProgressFloor
    sub eax, 160
    mov DWORD PTR [gOpponentProgress + edi*4], eax
    jmp cpuFrontPosition
cpuFrontProgressFloor:
    mov DWORD PTR [gOpponentProgress + edi*4], 0
cpuFrontPosition:
    add DWORD PTR [gOpponentY + edi*4], 20
    INVOKE ReduceOpponentSpeed, edi, 4
    mov DWORD PTR [gOpponentSlowTicks + edi*4], 45
    jmp cpuObstacleCheckNext

cpuObstacleSideHit:
    ; A side hit separates the CPU car from the obstacle.
    mov eax, DWORD PTR [gObstacleX + esi*4]
    cmp eax, DWORD PTR [gOpponentX + edi*4]
    jge cpuSideObstacleOnRight
    add DWORD PTR [gOpponentX + edi*4], 10
    jmp cpuSideObstacleClamp
cpuSideObstacleOnRight:
    sub DWORD PTR [gOpponentX + edi*4], 10
cpuSideObstacleClamp:
    mov eax, gRoadLeft
    add eax, 20
    cmp DWORD PTR [gOpponentX + edi*4], eax
    jge cpuSideCheckRight
    mov DWORD PTR [gOpponentX + edi*4], eax
cpuSideCheckRight:
    mov eax, gRoadRight
    sub eax, 20
    cmp DWORD PTR [gOpponentX + edi*4], eax
    jle cpuSideTargetReady
    mov DWORD PTR [gOpponentX + edi*4], eax
cpuSideTargetReady:
    mov eax, DWORD PTR [gOpponentX + edi*4]
    mov DWORD PTR [gOpponentTargetX + edi*4], eax
    INVOKE ReduceOpponentSpeed, edi, 2
    mov DWORD PTR [gOpponentSlowTicks + edi*4], 25
cpuObstacleCheckNext:
    inc esi
    jmp cpuObstacleCheckLoop

cpuBoosterCheckStart:
    xor esi, esi
cpuBoosterCheckLoop:
    cmp esi, gBoosterCount
    jge cpuItemCarNext
    cmp DWORD PTR [gBoosterActive + esi*4], 0
    je cpuBoosterCheckNext
    mov eax, DWORD PTR [gBoosterY + esi*4]
    sub eax, DWORD PTR [gOpponentY + edi*4]
    cmp eax, -38
    jl cpuBoosterCheckNext
    cmp eax, 38
    jg cpuBoosterCheckNext
    mov eax, DWORD PTR [gBoosterX + esi*4]
    sub eax, DWORD PTR [gOpponentX + edi*4]
    cmp eax, -38
    jl cpuBoosterCheckNext
    cmp eax, 38
    jg cpuBoosterCheckNext
    mov DWORD PTR [gOpponentBoostTicks + edi*4], 150
    add DWORD PTR [gOpponentScore + edi*4], BOOST_REWARD
    mov DWORD PTR [gBoosterActive + esi*4], 0
cpuBoosterCheckNext:
    inc esi
    jmp cpuBoosterCheckLoop

cpuItemCarNext:
    inc edi
    jmp cpuItemCarLoop

cpuItemsDone:
    ret

UpdateCpuItems ENDP

; =========================================================
; CheckCarCollisions
; Resolves player/CPU and CPU/CPU contact.

CheckCarCollisions PROC USES eax ebx ecx edx esi edi
    xor esi, esi
playerCpuLoop:
    cmp esi, MAX_OPPONENTS
    jge cpuCpuCollisionStart
    cmp DWORD PTR [gOpponentHitCooldown + esi*4], 0
    jne playerCpuNext
    mov eax, DWORD PTR [gOpponentY + esi*4]
    sub eax, gPlayerY
    cmp eax, -48
    jl playerCpuNext
    cmp eax, 48
    jg playerCpuNext
    mov eax, DWORD PTR [gOpponentX + esi*4]
    sub eax, gPlayerX
    cmp eax, -44
    jl playerCpuNext
    cmp eax, 44
    jg playerCpuNext
    INVOKE ApplyPenalty, OPPONENT_PENALTY
    inc gCollisionCount
    INVOKE ApplyOpponentPenalty, esi, OPPONENT_PENALTY
    INVOKE ReducePlayerSpeed, 3
    INVOKE ReduceOpponentSpeed, esi, 3
    mov gPlayerSlowTicks, 30
    mov DWORD PTR [gOpponentSlowTicks + esi*4], 30
    mov DWORD PTR [gOpponentHitCooldown + esi*4], 60

    ; Push both cars a short distance apart and give the player a small bump.
    mov eax, DWORD PTR [gOpponentX + esi*4]
    cmp eax, gPlayerX
    jge playerCpuCpuOnRight
    add gPlayerX, 12
    sub DWORD PTR [gOpponentX + esi*4], 12
    jmp playerCpuClamp
playerCpuCpuOnRight:
    sub gPlayerX, 12
    add DWORD PTR [gOpponentX + esi*4], 12
playerCpuClamp:
    mov eax, gRoadLeft
    add eax, 20
    cmp gPlayerX, eax
    jge playerCpuClampPlayerRight
    mov gPlayerX, eax
playerCpuClampPlayerRight:
    mov eax, gRoadRight
    sub eax, 20
    cmp gPlayerX, eax
    jle playerCpuClampOpponent
    mov gPlayerX, eax
playerCpuClampOpponent:
    mov eax, gRoadLeft
    add eax, 20
    cmp DWORD PTR [gOpponentX + esi*4], eax
    jge playerCpuClampOpponentRight
    mov DWORD PTR [gOpponentX + esi*4], eax
playerCpuClampOpponentRight:
    mov eax, gRoadRight
    sub eax, 20
    cmp DWORD PTR [gOpponentX + esi*4], eax
    jle playerCpuPositionReady
    mov DWORD PTR [gOpponentX + esi*4], eax
playerCpuPositionReady:
    mov eax, DWORD PTR [gOpponentX + esi*4]
    mov DWORD PTR [gOpponentTargetX + esi*4], eax
    add gPlayerY, 6
    cmp gPlayerY, PLAYER_START_Y+24
    jle playerCpuYReady
    mov gPlayerY, PLAYER_START_Y+24
playerCpuYReady:
    mov eax, DWORD PTR [gOpponentProgress + esi*4]
    cmp eax, 160
    jbe playerCpuProgressFloor
    sub eax, 160
    mov DWORD PTR [gOpponentProgress + esi*4], eax
    add DWORD PTR [gOpponentY + esi*4], 20
    jmp playerCpuNext
playerCpuProgressFloor:
    mov DWORD PTR [gOpponentProgress + esi*4], 0
    add DWORD PTR [gOpponentY + esi*4], 20
playerCpuNext:
    inc esi
    jmp playerCpuLoop

cpuCpuCollisionStart:
    xor esi, esi
cpuCpuOuterLoop:
    cmp esi, MAX_OPPONENTS-1
    jge carCollisionDone
    mov edi, esi
    inc edi
cpuCpuInnerLoop:
    cmp edi, MAX_OPPONENTS
    jge cpuCpuOuterNext
    cmp DWORD PTR [gOpponentHitCooldown + esi*4], 0
    jne cpuCpuInnerNext
    cmp DWORD PTR [gOpponentHitCooldown + edi*4], 0
    jne cpuCpuInnerNext
    mov eax, DWORD PTR [gOpponentY + esi*4]
    sub eax, DWORD PTR [gOpponentY + edi*4]
    cmp eax, -48
    jl cpuCpuInnerNext
    cmp eax, 48
    jg cpuCpuInnerNext
    mov eax, DWORD PTR [gOpponentX + esi*4]
    sub eax, DWORD PTR [gOpponentX + edi*4]
    cmp eax, -44
    jl cpuCpuInnerNext
    cmp eax, 44
    jg cpuCpuInnerNext
    INVOKE ApplyOpponentPenalty, esi, OPPONENT_PENALTY
    INVOKE ApplyOpponentPenalty, edi, OPPONENT_PENALTY
    INVOKE ReduceOpponentSpeed, esi, 3
    INVOKE ReduceOpponentSpeed, edi, 3
    mov DWORD PTR [gOpponentSlowTicks + esi*4], 30
    mov DWORD PTR [gOpponentSlowTicks + edi*4], 30
    mov DWORD PTR [gOpponentHitCooldown + esi*4], 60
    mov DWORD PTR [gOpponentHitCooldown + edi*4], 60

    ; Give both CPU cars a short lateral separation.
    mov eax, DWORD PTR [gOpponentX + esi*4]
    cmp eax, DWORD PTR [gOpponentX + edi*4]
    jle cpuCpuFirstOnLeft
    add DWORD PTR [gOpponentX + esi*4], 12
    sub DWORD PTR [gOpponentX + edi*4], 12
    jmp cpuCpuClampCars
cpuCpuFirstOnLeft:
    sub DWORD PTR [gOpponentX + esi*4], 12
    add DWORD PTR [gOpponentX + edi*4], 12
cpuCpuClampCars:
    mov eax, gRoadLeft
    add eax, 20
    cmp DWORD PTR [gOpponentX + esi*4], eax
    jge cpuCpuClampFirstRight
    mov DWORD PTR [gOpponentX + esi*4], eax
cpuCpuClampFirstRight:
    mov eax, gRoadRight
    sub eax, 20
    cmp DWORD PTR [gOpponentX + esi*4], eax
    jle cpuCpuClampSecondLeft
    mov DWORD PTR [gOpponentX + esi*4], eax
cpuCpuClampSecondLeft:
    mov eax, gRoadLeft
    add eax, 20
    cmp DWORD PTR [gOpponentX + edi*4], eax
    jge cpuCpuClampSecondRight
    mov DWORD PTR [gOpponentX + edi*4], eax
cpuCpuClampSecondRight:
    mov eax, gRoadRight
    sub eax, 20
    cmp DWORD PTR [gOpponentX + edi*4], eax
    jle cpuCpuTargetsReady
    mov DWORD PTR [gOpponentX + edi*4], eax
cpuCpuTargetsReady:
    mov eax, DWORD PTR [gOpponentX + esi*4]
    mov DWORD PTR [gOpponentTargetX + esi*4], eax
    mov eax, DWORD PTR [gOpponentX + edi*4]
    mov DWORD PTR [gOpponentTargetX + edi*4], eax
cpuCpuInnerNext:
    inc edi
    jmp cpuCpuInnerLoop
cpuCpuOuterNext:
    inc esi
    jmp cpuCpuOuterLoop

carCollisionDone:
    ret

CheckCarCollisions ENDP

; =========================================================
; BuildFinishOrder
; Sorts the five racers by progress and stores the player's place.

BuildFinishOrder PROC USES eax ebx ecx edx esi
    mov eax, gPlayerProgress
    mov finishProgress[0], eax
    mov eax, DWORD PTR [gOpponentProgress]
    mov finishProgress[4], eax
    mov eax, DWORD PTR [gOpponentProgress + 4]
    mov finishProgress[8], eax
    mov eax, DWORD PTR [gOpponentProgress + 8]
    mov finishProgress[12], eax
    mov eax, DWORD PTR [gOpponentProgress + 12]
    mov finishProgress[16], eax
    mov DWORD PTR [finishOrder], 0
    mov DWORD PTR [finishOrder + 4], 1
    mov DWORD PTR [finishOrder + 8], 2
    mov DWORD PTR [finishOrder + 12], 3
    mov DWORD PTR [finishOrder + 16], 4

    mov ecx, 4
finishSortOuter:
    xor esi, esi
finishSortInner:
    mov eax, DWORD PTR [finishOrder + esi*4]
    mov edx, DWORD PTR [finishProgress + eax*4]
    mov ebx, DWORD PTR [finishOrder + esi*4 + 4]
    cmp edx, DWORD PTR [finishProgress + ebx*4]
    jae finishSortNoSwap
    mov DWORD PTR [finishOrder + esi*4], ebx
    mov DWORD PTR [finishOrder + esi*4 + 4], eax
finishSortNoSwap:
    inc esi
    cmp esi, ecx
    jl finishSortInner
    loop finishSortOuter

    mov esi, 0
findPlayerPlace:
    cmp esi, TOTAL_CARS
    jge playerPlaceFallback
    cmp DWORD PTR [finishOrder + esi*4], 0
    je playerPlaceFound
    inc esi
    jmp findPlayerPlace
playerPlaceFound:
    lea eax, [esi+1]
    mov gPlayerPosition, eax
    jmp finishPlaceDone
playerPlaceFallback:
    mov gPlayerPosition, TOTAL_CARS
finishPlaceDone:
    mov gFinishCount, TOTAL_CARS
    ret

BuildFinishOrder ENDP

; =========================================================
; UpdateGame

UpdateGame PROC USES eax ebx ecx edx esi edi
    LOCAL playerSpeedCapKmh:DWORD

    cmp gScreen, SCREEN_RACE
    jne updateDone
    cmp gPaused, 0
    jne updateDone
    cmp gRaceOver, 0
    jne updateDone
    cmp gCountdownTicks, 0
    jle raceActive
    dec gCountdownTicks
    jmp animateRoad

raceActive:
    inc gRaceTicks
    cmp gBoundaryCooldown, 0
    jle boundaryCooldownDone
    dec gBoundaryCooldown
boundaryCooldownDone:

    ; Let a knocked-back player car settle back onto its grid line.
    cmp gPlayerY, PLAYER_START_Y
    jle playerPositionRecoveryDone
    dec gPlayerY
playerPositionRecoveryDone:

    ; Selected car handling and speed, modified by hits and boosters.
    mov ebx, gCar
    mov eax, DWORD PTR [playerSpeedLimitsKmh + ebx*4]
    cmp gPlayerSlowTicks, 0
    jle playerSlowDone
    dec gPlayerSlowTicks
    sub eax, 45
playerSlowDone:
    cmp gBoostTicks, 0
    jle playerBoostDone
    dec gBoostTicks
    add eax, 60
playerBoostDone:
    mov playerSpeedCapKmh, eax
    ; W accelerates gradually; S stops immediately; coasting slows to zero.
    cmp gKeyS, 0
    jne playerBrakeInput
    cmp gKeyW, 0
    je playerCoast
    inc gPlayerSpeed
    jmp playerSpeedLimit
playerBrakeInput:
    mov gPlayerSpeed, 0
    mov gPlayerSpeedExtra, 0
    mov playerDistanceRemainder, 0
    jmp playerSpeedLimit
playerCoast:
    INVOKE ReducePlayerSpeed, 1
playerSpeedLimit:
    mov eax, gPlayerSpeed
    imul eax, 15
    add eax, gPlayerSpeedExtra
    cmp eax, playerSpeedCapKmh
    jle playerSteering
    mov eax, playerSpeedCapKmh
    xor edx, edx
    mov ecx, 15
    div ecx
    mov gPlayerSpeed, eax
    mov gPlayerSpeedExtra, edx

playerSteering:
    ; Steering only works while accelerating with W (and not braking with S).
    cmp gKeyW, 0
    je playerRoadBounds
    cmp gKeyS, 0
    jne playerRoadBounds
    mov ebx, gCar
    mov ecx, DWORD PTR [carSteeringSteps + ebx*4]
    cmp gKeyA, 0
    je playerTurnRight
    sub gPlayerX, ecx
playerTurnRight:
    cmp gKeyD, 0
    je playerRoadBounds
    add gPlayerX, ecx

playerRoadBounds:
    mov eax, gRoadLeft
    add eax, 20
    cmp gPlayerX, eax
    jge playerCheckRight
    mov gPlayerX, eax
    cmp gBoundaryCooldown, 0
    jne playerCheckRight
    INVOKE ApplyPenalty, BOUNDARY_PENALTY
    inc gBoundaryHitCount
    INVOKE ReducePlayerSpeed, BOUNDARY_SPEED_LOSS
    mov gPlayerSlowTicks, BOUNDARY_SLOW_TICKS
    mov gBoundaryCooldown, BOUNDARY_COOLDOWN_TICKS
playerCheckRight:
    mov eax, gRoadRight
    sub eax, 20
    cmp gPlayerX, eax
    jle playerAdvance
    mov gPlayerX, eax
    cmp gBoundaryCooldown, 0
    jne playerAdvance
    INVOKE ApplyPenalty, BOUNDARY_PENALTY
    inc gBoundaryHitCount
    INVOKE ReducePlayerSpeed, BOUNDARY_SPEED_LOSS
    mov gPlayerSlowTicks, BOUNDARY_SLOW_TICKS
    mov gBoundaryCooldown, BOUNDARY_COOLDOWN_TICKS

playerAdvance:
    mov eax, gPlayerSpeed
    mov playerDistanceStep, eax
    mov eax, playerDistanceRemainder
    add eax, gPlayerSpeedExtra
    cmp eax, 15
    jb playerDistanceReady
    sub eax, 15
    inc playerDistanceStep
playerDistanceReady:
    mov playerDistanceRemainder, eax
    mov eax, playerDistanceStep
    add gPlayerProgress, eax
    INVOKE UpdateTrackItems
    INVOKE UpdateOpponents
    INVOKE UpdateCpuItems
    INVOKE CheckCarCollisions

    ; Award a lap bonus at each crossing and rebuild that lap's item field.
    mov eax, gLap
    imul eax, gLapDistance
    cmp gPlayerProgress, eax
    jb animateRoad
    add gScore, LAP_REWARD
    cmp gLap, TOTAL_LAPS
    jge playerRaceFinished
    inc gLap
    INVOKE InitializeLapItems
    jmp animateRoad

playerRaceFinished:
    mov gPlayerFinished, 1
    mov gPlayerSpeed, 0
    mov gPlayerSpeedExtra, 0
    mov gRaceOver, 1
    INVOKE BuildFinishOrder
    INVOKE FinishRace
    jmp updateDone

animateRoad:
    cmp gCountdownTicks, 0
    jg updateDone
    cmp gPlayerSpeed, 0
    jle updateDone
    mov eax, playerDistanceStep
    shr eax, 2
    jnz sceneryScrollReady
    mov eax, 1
sceneryScrollReady:
    add gSceneryOffset, eax
    cmp gSceneryOffset, 1536
    jl sceneryOffsetReady
    sub gSceneryOffset, 1536
sceneryOffsetReady:
    mov eax, playerDistanceStep
    add gRoadOffset, eax
    cmp gRoadOffset, 55
    jl updateDone
    sub gRoadOffset, 55
updateDone:
    ret

UpdateGame ENDP

; =========================================================
; FinishRace
; Adds placement bonuses and sorts final scores.

FinishRace PROC USES eax ebx ecx edx esi edi
    ; Placement bonuses:
    ; 1st = 200, 2nd = 150, 3rd = 100,
    ; 4th = 50, 5th = 0.

    mov ecx, 5
    xor esi, esi

placementLoop:
    mov eax, DWORD PTR [finishOrder + esi*4]

    cmp eax, 0
    je playerPlacement

    dec eax
    mov ebx, eax

    mov eax, 4
    sub eax, esi
    imul eax, 50

    add DWORD PTR [gOpponentScore + ebx*4], eax
    jmp placementNext

playerPlacement:
    mov eax, 4
    sub eax, esi
    imul eax, 50

    add gScore, eax

placementNext:
    inc esi
    loop placementLoop

    call UpdateHighScore

    ; Present all five racers in actual finish order with final scores.
    xor esi, esi
finishDisplayLoop:
    cmp esi, TOTAL_CARS
    jge finishDisplayDone
    mov ebx, DWORD PTR [finishOrder + esi*4]
    mov edx, DWORD PTR [namePointers + ebx*4]
    mov DWORD PTR [gSortedNames + esi*4], edx
    test ebx, ebx
    jz finishDisplayPlayerScore
    dec ebx
    mov eax, DWORD PTR [gOpponentScore + ebx*4]
    jmp finishDisplayStoreScore
finishDisplayPlayerScore:
    mov eax, gScore
finishDisplayStoreScore:
    mov DWORD PTR [gSortedScores + esi*4], eax
    inc esi
    jmp finishDisplayLoop

finishDisplayDone:
    mov gScreen, SCREEN_RESULTS
    mov gResultsChoice, 0
    ret
FinishRace ENDP
END