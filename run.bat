@echo off
set PATH=C:\Program Files\MKVToolNix;%PATH%
::	https://mkvtoolnix.download/doc/mkvpropedit.html

::	dir /b /a-d > list.txt
::		writes a list of files in a directory
REM set MKVmux=TRUE

goto START
::	placing videos at bottom as it may help avoid issues when commenting lines on and off

exit

:PROCcall <FOLD> <FILM> <BATCH>
call :VARclear

set fold=%~1
set film=%~2
set batch=%~3

IF NOT EXIST "%fold%\%film%" exit /b 0

pushd "%fold%"
call "%fold%\%batch%" "%fold%\%film%"

::	pulls %folder% from Batch script
if "%MKVmux%"=="TRUE" set foldMKV=EXT Change
if "%MKVmux%"=="TRUE" (
	CALL :FOLDcheck "%folder%\%foldMKV%"

	IF NOT EXIST "%folder%\%foldMKV%\%film%" (
		mkvmerge "%fold%\%folder%\%film%" -o "%folder%\%foldMKV%\%film%"
		)
	)

exit /B 0

:VARclear
::	to clear variables that may carry over from the previous script

set "crf="
set "preset="
set "SVTparam="
set "SVTconfig="
set "rate="
set "cHVS="
set "NOISENORM="
set "PSYRD="
set "TUNE="
set "NAF="
set "SPYRD="
set "QPscale="
set "QPlum="
set "CDEFscl="
set "VBS="
set "VO="
set "GRAIN="
set "PHOTON="
set "PHOSIZ="
set "PHOCHR="
set "DNR="
set "QMpsnr="
set "HQ="
set "TQ="
set "VBC="
set "rateOVER="
set "MISC="

exit /B 0

:TITLcall <FILE> <NAME>
set file=%~1
set name=%~2
if "%name%"=="" set name=%~n1

IF NOT EXIST "%file%" exit /b 0

mkvpropedit "%file%" --edit info --set "title=%name%"

::	for some reason it does not want to work with parantheses
if "%MKVmux%"=="TRUE" call set fileMKV=%%file:%folder%=%folder%\%foldMKV%%%
if "%MKVmux%"=="TRUE" mkvpropedit "%fileMKV%" --edit info --set "title=%name%"

exit /B 0


:nameAUDcall <FILE> <TRACK1> <TRACK2>...
set file=%~1

IF NOT EXIST "%file%" exit /b 0

set TAG=
set /a sID=0
CALL :COUNTaudio "%FILE%" COUNT
REM set /a COUNT+=1
:AUDloopNAME
set NAME="%~2"
IF %NAME%=="" call :CHANNELaudio "%file%" NAME %sID%
set /a sID+=1
set TAG=%TAG%--edit track:a%sID% --set name=%NAME% 

REM echo %TAG%
REM pause

shift
if %sID%==%COUNT% goto AUDendNAME
goto :AUDloopNAME

:AUDendNAME

REM mkvpropedit "%~1" --edit track:a1 --set name="test"

mkvpropedit "%file%" %TAG%

::	for some reason it does not want to work with parantheses
if "%MKVmux%"=="TRUE" call set fileMKV=%%file:%folder%=%folder%\%foldMKV%%%
if "%MKVmux%"=="TRUE" mkvpropedit "%fileMKV%" %TAG%

exit /B 0


:nameSUBcall <FILE> <TRACK1> <TRACK2>...
set file=%~1

IF NOT EXIST "%file%" exit /b 0

set TAG=
set /a sID=0
CALL :COUNTsubs "%FILE%" COUNT
REM set /a COUNT+=1
:SUBloopNAME
set NAME="%~2"
set /a sID+=1
IF %NAME%=="" goto :SUBloopEND
set TAG=%TAG%--edit track:s%sID% --set name=%NAME% 

REM echo %TAG%
REM pause

:SUBloopEND
shift
if %sID%==%COUNT% goto SUBendNAME
goto :SUBloopNAME

:SUBendNAME

REM mkvpropedit "%~1" --edit track:s1 --set name="test"

mkvpropedit "%file%" %TAG%

::	for some reason it does not want to work with parantheses
if "%MKVmux%"=="TRUE" call set fileMKV=%%file:%folder%=%folder%\%foldMKV%%%
if "%MKVmux%"=="TRUE" mkvpropedit "%fileMKV%" %TAG%

exit /B 0

:COUNTaudio <input> <variable>
for /f "tokens=*" %%I in ('ffprobe -v error -of default^=noprint_wrappers^=1:nokey^=1 -show_entries stream^=codec_type -select_streams a -i "%~1" ^| find /c /v ""') do set OUT=%%I
REM echo %OUT%
set /A "%~2=%OUT%"
exit /B 0

:COUNTsubs <input> <variable>
for /f "tokens=*" %%I in ('ffprobe -v error -of default^=noprint_wrappers^=1:nokey^=1 -show_entries stream^=index -select_streams s -i "%~1" ^| find /c /v ""') do set OUT=%%I
REM echo %OUT%
set /A "%~2=%OUT%"
exit /B 0

:CHANNELaudio <input> <variable> <stream>
set stream=%~3
if "%stream%"=="" set stream=0
for /f "tokens=*" %%I in ('ffprobe -v error -of default^=noprint_wrappers^=1:nokey^=1 -show_entries stream^=channel_layout -select_streams a:%stream% -i "%~1"') do set OUT=%%I

IF "%OUT%"=="5.1" SET OUT=Surround %OUT%
IF "%OUT%"=="7.1" SET OUT=Surround %OUT%

set upper=
set "str=%OUT:~0,1%"
for /f "skip=2 delims=" %%I in ('tree "\%str%"') do if not defined upper set "upper=%%~I"
set "upper=%upper:~3%"

REM echo %OUT%
REM set "%~2=%OUT%"
set "%~2="%upper%%OUT:~1%""
exit /B 0

:SUBlanguage <input> <variable> <stream>
set stream=%~3
if "%stream%"=="" set stream=0
for /f "tokens=*" %%I in ('ffprobe -v error -of default^=noprint_wrappers^=1:nokey^=1 -show_entries stream_tags^=language -select_streams s:%stream% -i "%~1"') do set OUT=%%I

set upper=
set "str=%OUT:~0,1%"
for /f "skip=2 delims=" %%I in ('tree "\%str%"') do if not defined upper set "upper=%%~I"
set "upper=%upper:~3%"

REM echo %OUT%
REM set "%~2=%OUT%"
set "%~2="%upper%%OUT:~1%""
exit /B 0


::	assumes SRT file names from Video name
REM call :muxSRTlist "%dirS%\Re-encode\" "%film%" "muxSRT\%film%"
:muxSRT <FOLD> <INPUT> <OUTPUT> <TRACKORDER>
set fold=%~1
IF NOT EXIST "%fold%\%~2" exit /b 0
set inFI=%~n2

set outF=%~n3
if "%outF%"=="" set outF=EXT Change\%inFI%
set trackORD=%~4
if NOT "%trackORD%"== "" set trackORD=--track-order %trackORD%

pushd "%fold%"

mkvmerge -o "%outF%.mkv" ^
--track-name 0:"Translations" --forced-display-flag 0:yes --language 0:en "%inFI%.en.forced.srt" ^
--track-name 0:"English" --language 0:en "%inFI%.en.srt" ^
 "%inFI%.mkv" %trackORDcmd%

exit \b 0

::	takes SRT names and reads name for language and forced flags
REM call :muxSRTlist "%dirS%\Re-encode\" "%film%" "%film%.en.forced.srt" "%film%.en.srt"
:muxSRTlist <FOLD> <inVID> <inSRT1> <inSRT2>...
set fold=%~1
IF NOT EXIST "%fold%\%~2" exit /b 0
set inFI=%~n2
set outF=EXT Change\%inFI%

pushd "%fold%"

set TAG=
:SRTloop
set SRT=%~3
set SRT=%SRT:.mkv=%
REM echo %SRT%

IF "%SRT%"=="" goto SRTloopEND
set TAG=%TAG% --track-name 0:

if not "%SRT%"=="%SRT:.en.forced=%"	(
	set TAG=%TAG% --track-name 0:"Translations" --forced-display-flag 0:yes --language 0:en "%SRT%"
	goto SRTloopEND
)
if not "%SRT%"=="%SRT:.en=%" (
	set TAG=%TAG% --track-name 0:"English" --language 0:en "%SRT%"
	goto SRTloopEND
)

set TAG=%TAG% "%SRT%"

:SRTloopEND
shift
if NOT "%~3"=="" goto SRTloop

mkvmerge -o "%outF%.mkv" %TAG% "%inFI%.mkv"

exit \b 0


:FOLDcheck <OUTfold>
if NOT EXIST "%~1" mkdir "%~1"
exit/B 0


:START


REM call :PROCcall "M:\MakeMKV\ASD" "ASD.mkv" "Re-encode - x265 + Opus - multi.bat"
REM call :PROCcall "M:\MakeMKV\ASD" "ASD.mkv" "Re-encode - SVT-AV1-HDR + Opus - multi.bat"
REM call :PROCcall "M:\MakeMKV\ASD" "ASD.mkv" "..\Re-encode - x265 + Opus - multi.bat"
REM call :PROCcall "M:\MakeMKV\ASD" "ASD.mkv" "..\Re-encode - SVT-AV1-HDR + Opus - multi.bat"

::	call :nameAUDcall "M:\MakeMKV\ASD\Re-encode\ASD.mkv" "" "Audio_2" "Audio_3"
::		if blank, "", it will write the channel layout (Mono, Stereo, Surround 5.1)
::	RegEx to find files with multiple audio tracks in "run - Volume Adjust"
::		.*" \d+ \d+.*
REM call :nameAUDcall "M:\MakeMKV\ASD\Re-encode\ASD.mkv" "" ""
REM call :nameSUBcall "M:\MakeMKV\ASD\Re-encode\ASD.mkv" "" ""

::	example with named-variable references
REM call :PROCcall "M:\MakeMKV\ASD" "ASD.mkv" "Re-encode - SVT-AV1-HDR + Opus - multi.bat"
REM call :TITLcall "%fold%\Re-encode\%film%" ""
REM call :nameAUDcall "%fold%\Re-encode\%film%" "" ""
REM call :nameSUBcall "%fold%\Re-encode\%film%" "" ""
::	when using %fold%, remember it is only good once, as then it changes

goto Blandings


:Blandings
call :PROCcall "M:\MakeMKV\Mr. Blandings Builds his Dream House [1948]" "Mr. Blandings Builds his Dream House [1948].mkv" "Re-encode - SVT-AV1-HDR + Opus.bat"
set dir=%fold%\extras
call :PROCcall "%dir%" "Lux Radio Theater.mkv" "..\Re-encode - SVT-AV1-HDR + Opus - scale.bat"
call :PROCcall "%dir%" "Screen Director's Playhouse.mkv" "..\Re-encode - SVT-AV1-HDR + Opus - scale.bat"
call :PROCcall "%dir%" "The House of Tomorrow.mkv" "..\Re-encode - SVT-AV1-HDR + Opus - extras.bat"
call :PROCcall "%dir%" "Theatrical Trailer.mkv" "..\Re-encode - SVT-AV1-HDR + Opus - scale.bat"


::pause
exit
