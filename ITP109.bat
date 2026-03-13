 
@echo off

cls

setlocal enabledelayedexpansion

color 03

set insideCounter=-1

:showMenu
echo ======== PAGE REPLACEMENT ALGORITHM ========
echo.
echo [1]: FIFO (First In First Out)
echo [2]: LRU (Least Recently Used)
echo [3]: MRU (Most Recently Used)
echo [4]: Exit
echo.
rem set initial value to 5 for invalid input
set choice=5
set /p choice=Enter Choice: 
if %choice% EQU 1 (
  set "simulate=simulateFIFO"
  echo.
  echo ======== First IN First Out ========
  goto :getInput
) else if %choice% EQU 2 (
  set "simulate=simulateLRU"
  echo.
  echo ======== Least Recently Used ========
  goto :getInput
) else if %choice% EQU 3 (
  set "simulate=simulateMRU"
  echo.
  echo ======== Most Recently Used ========
  goto :getInput
) else if %choice% EQU 4 (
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




:getInput
echo.
echo ==== INPUT SECTION ====
echo.
rem set initial to zero
set framesInput=0
set /p framesInput=Enter number of frames: 
rem set delimeters to digits, loop runs when non numeric values are present
for /f "delims=0123456789" %%i IN ("!framesInput!") DO (
  echo.
  echo ==== Error ====
  echo Non numeric values are not acceptable.
  echo.
  goto :getInput
)
if !framesInput! LSS 1 (
  echo.
  echo Invalid Number of frames. Must be greater than 0.
  echo.
  goto :getInput
) else if "!framesInput!"=="" (
  echo.
  echo Invalid Input. Please prevent from entering non numeric characters.
  echo.
  goto :getInput
)
rem set a default value
set referenceString=abc
set /p referenceString=Enter reference string: 
for /l %%i IN (0, 1, 100) DO ( 
  rem split the reference string
  set currentChar=!referenceString:~%%i, 1!

  if "!currentChar!"=="" (
    goto :display
  ) else (
    rem create an array for each of the characters in the referenceString
    set charArr[%%i]=!currentChar!
    set count=%%i	
  )
)

:display
echo.
echo ==== USER INPUT ====
echo.
set charArrLength=-1
for /l %%i IN (0, 1, !count!) DO (
  echo !charArr[%%i]!
  set /a charArrLength=!charArrLength! + 1
)
echo.
echo ==== END OF INPUT ====
echo.
goto %simulate%



:simulateFIFO
set pageFaults=0
set hits=0
set /a frames= !framesInput! - 1
rem create the page capacity array first based on the number of frames given by the user
for /l %%i IN (0, 1, %frames%) DO (
  set frameArr[%%i]=EMPTY
)
rem show the frames
set fifoArrLength=-1
for /l %%i IN (0, 1, !charArrLength!) DO (
  rem set a flag to check if the current char is already inside an empty frame
  set flag=-1
  set exists=false
  echo Frame Reference Status#%%i
  echo Current Character: !charArr[%%i]!

  rem check hits
  for /l %%j IN (0, 1, %frames%) DO (
    if "!frameArr[%%j]!"=="!charArr[%%i]!" (
      set flag=1
      set /a hits=!hits! + 1
      set exists=true
      set insideCounter=%%j
      set outerCounter=%%i
      call :sortFIFO !insideCounter! !outerCounter!
      echo ==== HIT ====
    )
  )

  rem check for empty slots in the frames
  if !flag! EQU -1 (
    for /l %%j IN (0, 1, %frames%) DO (
      if !flag! EQU -1 (
        set insideCounter=%%j
        set outerCounter=%%i
        if "!frameArr[%%j]!"=="EMPTY" (
          set frameArr[%%j]=!charArr[%%i]!
          set flag=1
          set /a pageFaults=!pageFaults! + 1
          set /a fifoArrLength=!fifoArrLength! + 1
          set "fifoArr[!fifoArrLength!]=!charArr[%%i]!"
          rem when there's an empty frame available
        ) else if !fifoArrLength! EQU %frames% (
          set exists=false
          call :sortFIFO !insideCounter! !outerCounter!
          set flag=1
          rem call when there are no identical values, and no available space in the frames.
        )
      )
    )
    echo ==== MISS ====
  )
  rem print the current set of frames
  for /l %%j IN (0, 1, %frames%) DO (
    echo !frameArr[%%j]!
  )
  echo.
)
echo.
echo ==== SUMMARY ====
echo Hits: %hits%
echo Page Faults: %pageFaults%
echo ==== END OF SUMMARY ====
echo.
goto :showMenu




:sortFIFO
set /a fifoArrLengthMinus=!fifoArrLength!-1
if "!exists!"=="true" (
    rem do nothing
) else (
    set /a pageFaults=!pageFaults! + 1
    set replacedValue=!fifoArr[0]!
    rem shift to the everything left
    for /l %%i IN (0, 1, !fifoArrLengthMinus!) DO (
        set /a next=%%i + 1
        call set "fifoArr[%%i]=%%fifoArr[!next!]%%"
    )

    rem put the new value at the end (after swapping, the oldest value should be at the end, to be replaced by the newest one)
    set "fifoArr[!fifoArrLength!]=!charArr[%2]!"
    
    rem track the oldest (always index 0) so you can replace it in frameArr
    set "oldestValue=!fifoArr[0]!"
    

    rem update frameArr to show the latest values.
    for /l %%i IN (0, 1, %frames%) DO (
      set current=!frameArr[%%i]!
      if "!current!"=="!replacedValue!" (
        set frameArr[%%i]=!charArr[%2]!
      )
    )
    
)
exit /b


:simulateLRU
rem add functionalities
goto :showMenu

:simulateMRU
rem add functionalities
goto :showMenu

