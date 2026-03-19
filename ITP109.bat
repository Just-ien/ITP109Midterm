@echo off
cls
setlocal enabledelayedexpansion
color 03

:showMenu
echo ======== PAGE REPLACEMENT ALGORITHM ========
echo.
echo [1]: FIFO (First In First Out)
echo [2]: LRU (Least Recently Used)
echo [3]: MRU (Most Recently Used)
echo [4]: Compare All Algorithms
echo [5]: Exit
echo.
rem set initial value to 5 for invalid input
set choice=5
set /p choice=Enter Choice: 
if !choice! EQU 1 (
  echo.
  echo ======== First In First Out ========
  call :getInput
  call :simulateFIFO
  goto :showMenu
) else if !choice! EQU 2 (
  echo.
  echo ======== Least Recently Used ========
  call :getInput
  call :simulateLRU
  goto :showMenu
) else if !choice! EQU 3 (
  echo.
  echo ======== Most Recently Used ========
  call :getInput
  call :simulateMRU
  goto :showMenu
) else if !choice! EQU 4 (
  echo.
  echo ======== Compare All Algorithms ========
  call :getInput
  call :simulateFIFO
  call :simulateLRU
  call :simulateMRU
  echo.
  echo ============================================
  echo        ALGORITHM COMPARISON TABLE
  echo ============================================
  echo  Algorithm ^|  Page Faults ^|  Page Hits
  echo -----------+--------------+----------
  echo  FIFO      ^|      !fifo_faults!         ^|     !fifo_hits!
  echo  LRU       ^|      !lru_faults!         ^|     !lru_hits!
  echo  MRU       ^|      !mru_faults!         ^|     !mru_hits!
  echo ============================================
  echo.
  goto :showMenu
) else if !choice! EQU 5 (
  echo.
  color 07
  echo Closing Program....
  echo Program terminated.
  exit /b
) else (
  echo.
  echo ==== INVALID CHOICE ====
  echo Please enter a valid one.
  echo.
  goto :showMenu
)


rem ─────────────────────────────────────────────
rem  :getInput
rem ─────────────────────────────────────────────
:getInput
echo.
echo ==== INPUT SECTION ====
echo.

:askFrames
set framesInput=0
set /p framesInput=Enter number of frames: 
for /f "delims=0123456789" %%i IN ("!framesInput!") DO (
  echo.
  echo ==== Error ====
  echo Non numeric values are not acceptable.
  echo.
  goto :askFrames
)
if "!framesInput!"=="" (
  echo.
  echo Invalid Input. Please prevent from entering non numeric characters.
  echo.
  goto :askFrames
)
if !framesInput! LSS 1 (
  echo.
  echo Invalid Number of frames. Must be greater than 0.
  echo.
  goto :askFrames
)

:askRef
set referenceString=abc
set /p referenceString=Enter reference string (space-separated): 
set "referenceString=!referenceString:,= !"

set /a charCount=0
for %%p in (!referenceString!) do (
  set "tok=%%p"
  set "tokOk=1"
  for /f "delims=0123456789" %%x in ("!tok!") do set "tokOk=0"
  if "!tokOk!"=="0" (
    echo.
    echo ==== Error: Use non-negative integers only ====
    echo.
    goto :askRef
  )
  set "charArr[!charCount!]=!tok!"
  set /a charCount+=1
)

if !charCount! LSS 1 (
  echo.
  echo Invalid reference string. Please enter at least one page number.
  echo.
  goto :askRef
)

rem pre-compute bounds to avoid inline arithmetic inside loops
set /a charArrLength=charCount-1
set /a frames=framesInput-1

echo.
echo ==== USER INPUT ====
echo.
for /l %%i IN (0, 1, !charArrLength!) DO (
  echo   Page: !charArr[%%i]!
)
echo.
echo ==== END OF INPUT ====
echo.
exit /b


rem ─────────────────────────────────────────────
rem  :simulateFIFO
rem ─────────────────────────────────────────────
:simulateFIFO
echo.
echo ============================================
echo   FIFO  (First In First Out)
echo ============================================
echo.

set /a pageFaults=0
set /a hits=0
set /a qHead=0
set /a qLen=0

rem initialise frames to EMPTY
for /l %%i IN (0, 1, %frames%) DO (
  set "frameArr[%%i]=EMPTY"
)

set /a fifoArrLength=-1

for /l %%i IN (0, 1, !charArrLength!) DO (
  set "page=!charArr[%%i]!"
  set "exists=false"
  set "placed=false"

  echo Frame Reference Status #%%i
  echo Current Page: !page!

  rem ── CHECK HIT ──────────────────────────────
  for /l %%j IN (0, 1, %frames%) DO (
    if "!frameArr[%%j]!"=="!page!" (
      set "exists=true"
    )
  )

  if "!exists!"=="true" (
    set /a hits+=1
    echo ==== HIT ====
  )

  rem ── MISS: try empty slot first ──────────────
  if "!exists!"=="false" (
    set /a pageFaults+=1

    for /l %%j IN (0, 1, %frames%) DO (
      if "!placed!"=="false" (
        if "!frameArr[%%j]!"=="EMPTY" (
          set "frameArr[%%j]=!page!"
          set /a fifoArrLength+=1
          set "fifoArr[!fifoArrLength!]=!page!"
          set "placed=true"
        )
      )
    )

    rem ── MISS: no empty slot — evict oldest (FIFO) ──
    if "!placed!"=="false" (
      set "outerCounter=%%i"
      call :sortFIFO !outerCounter!
    )

    echo ==== MISS ====
  )

  rem ── PRINT FRAMES ────────────────────────────
  set "state=Frames: [ "
  for /l %%j IN (0, 1, %frames%) DO (
    set "state=!state!!frameArr[%%j]! "
  )
  echo !state!]
  echo.
)

echo.
echo ==== SUMMARY ====
echo Hits:        !hits!
echo Page Faults: !pageFaults!
echo ==== END OF SUMMARY ====
echo.
set /a fifo_hits=hits
set /a fifo_faults=pageFaults
exit /b


rem ─────────────────────────────────────────────
rem  :sortFIFO  — evicts oldest page, shifts queue
rem ─────────────────────────────────────────────
:sortFIFO
set "replacedValue=!fifoArr[0]!"
set /a fifoArrLengthMinus=fifoArrLength-1

rem shift queue left by one
for /l %%i IN (0, 1, !fifoArrLengthMinus!) DO (
  set /a next=%%i+1
  call set "fifoArr[%%i]=%%fifoArr[!next!]%%"
)

rem put new page at end of queue
set "fifoArr[!fifoArrLength!]=!charArr[%1]!"

rem replace evicted page in frameArr
for /l %%i IN (0, 1, %frames%) DO (
  if "!frameArr[%%i]!"=="!replacedValue!" (
    set "frameArr[%%i]=!charArr[%1]!"
  )
)
exit /b


rem ─────────────────────────────────────────────
rem  :simulateLRU
rem ─────────────────────────────────────────────
:simulateLRU
echo.
echo ============================================
echo   LRU  (Least Recently Used)
echo ============================================
echo.

set /a pageFaults=0
set /a hits=0

for /l %%i IN (0, 1, %frames%) DO (
  set "frameArr[%%i]=EMPTY"
  set "lruTime[%%i]=0"
)

for /l %%i IN (0, 1, !charArrLength!) DO (
  set "page=!charArr[%%i]!"
  set /a time=%%i+1
  set "exists=false"
  set "placed=false"

  echo Frame Reference Status #%%i
  echo Current Page: !page!

  rem ── CHECK HIT ──────────────────────────────
  for /l %%j IN (0, 1, %frames%) DO (
    if "!frameArr[%%j]!"=="!page!" (
      set "exists=true"
      set "lruTime[%%j]=!time!"
    )
  )

  if "!exists!"=="true" (
    set /a hits+=1
    echo ==== HIT ====
  )

  rem ── MISS: try empty slot first ──────────────
  if "!exists!"=="false" (
    set /a pageFaults+=1

    for /l %%j IN (0, 1, %frames%) DO (
      if "!placed!"=="false" (
        if "!frameArr[%%j]!"=="EMPTY" (
          set "frameArr[%%j]=!page!"
          set "lruTime[%%j]=!time!"
          set "placed=true"
        )
      )
    )

    rem ── MISS: no empty slot — evict LRU (smallest timestamp) ──
    if "!placed!"=="false" (
      set /a lruMin=lruTime[0]
      set /a lruIdx=0
      for /l %%j IN (1, 1, %frames%) DO (
        if !lruTime[%%j]! LSS !lruMin! (
          set /a lruMin=lruTime[%%j]
          set /a lruIdx=%%j
        )
      )
      set "frameArr[!lruIdx!]=!page!"
      set "lruTime[!lruIdx!]=!time!"
    )

    echo ==== MISS ====
  )

  rem ── PRINT FRAMES ────────────────────────────
  set "state=Frames: [ "
  for /l %%j IN (0, 1, %frames%) DO (
    set "state=!state!!frameArr[%%j]! "
  )
  echo !state!]
  echo.
)

echo.
echo ==== SUMMARY ====
echo Hits:        !hits!
echo Page Faults: !pageFaults!
echo ==== END OF SUMMARY ====
echo.
set /a lru_hits=hits
set /a lru_faults=pageFaults
exit /b


rem ─────────────────────────────────────────────
rem  :simulateMRU
rem ─────────────────────────────────────────────
:simulateMRU
echo.
echo ============================================
echo   MRU  (Most Recently Used)
echo ============================================
echo.

set /a pageFaults=0
set /a hits=0

for /l %%i IN (0, 1, %frames%) DO (
  set "frameArr[%%i]=EMPTY"
  set "mruTime[%%i]=0"
)

for /l %%i IN (0, 1, !charArrLength!) DO (
  set "page=!charArr[%%i]!"
  set /a time=%%i+1
  set "exists=false"
  set "placed=false"

  echo Frame Reference Status #%%i
  echo Current Page: !page!

  rem ── CHECK HIT ──────────────────────────────
  for /l %%j IN (0, 1, %frames%) DO (
    if "!frameArr[%%j]!"=="!page!" (
      set "exists=true"
      set "mruTime[%%j]=!time!"
    )
  )

  if "!exists!"=="true" (
    set /a hits+=1
    echo ==== HIT ====
  )

  rem ── MISS: try empty slot first ──────────────
  if "!exists!"=="false" (
    set /a pageFaults+=1

    for /l %%j IN (0, 1, %frames%) DO (
      if "!placed!"=="false" (
        if "!frameArr[%%j]!"=="EMPTY" (
          set "frameArr[%%j]=!page!"
          set "mruTime[%%j]=!time!"
          set "placed=true"
        )
      )
    )

    rem ── MISS: no empty slot — evict MRU (largest timestamp) ──
    if "!placed!"=="false" (
      set /a mruMax=mruTime[0]
      set /a mruIdx=0
      for /l %%j IN (1, 1, %frames%) DO (
        if !mruTime[%%j]! GTR !mruMax! (
          set /a mruMax=mruTime[%%j]
          set /a mruIdx=%%j
        )
      )
      set "frameArr[!mruIdx!]=!page!"
      set "mruTime[!mruIdx!]=!time!"
    )

    echo ==== MISS ====
  )

  rem ── PRINT FRAMES ────────────────────────────
  set "state=Frames: [ "
  for /l %%j IN (0, 1, %frames%) DO (
    set "state=!state!!frameArr[%%j]! "
  )
  echo !state!]
  echo.
)

echo.
echo ==== SUMMARY ====
echo Hits:        !hits!
echo Page Faults: !pageFaults!
echo ==== END OF SUMMARY ====
echo.
set /a mru_hits=hits
set /a mru_faults=pageFaults
exit /b