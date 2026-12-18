rem @module   core/atlas
rem @scratch  #c
rem @provides \n \e $32b wid hei @getDim while endWhile @frame runtime getFPS getLPS @timestamp @delay @sleep

if defined _loaded.core.atlas (
	if "%~2" neq "" (
		set /a "wid=width=%~1", "hei=height=%~2 - 1"
		mode %~1,%~2
	) 2>nul
	goto :eof
)

rem Atlas is where all dependencies are for all other libraries
for /f "tokens=4-6 delims=. " %%i in ('ver') do set "winVERSION=%%i"
	
if %winversion% lss 10 (
	echo=This library must be run on windows versions 10 or later.
	echo=Some features may not work as intended
	pause
)



rem Empty environment, but keep some essentials.
rem _loaded.* are the module guards -- wiping those makes load.bat
rem re-call everything that was already in place.
for /f "tokens=1 delims==" %%a in ('set') do (
	set "#c0=true"
	set "#c1=%%a"
	if /i "!#c1:~0,8!" equ "_loaded." set "#c0="
	for %%b in (cd Path ComSpec SystemRoot temp windir systemDrive) do (
		if /i "%%a" equ "%%b" set "#c0="
	)
	if defined #c0 set "%%~a="
)
set "#c1="
set "_loaded.core.atlas=1"
set "#c0="




rem create characters \n and \e
(set \n=^^^
%= This creates an escaped Line Feed - DO NOT ALTER       \n =%
)

for /f %%a in ('echo prompt $E^| cmd') do set "\e=%%a" %= \e =%

:_@getDim
set  @getDim=(%\n%
	set "wid=" ^& set "hei=" ^& set "width=" ^& set "height="%\n%
	for /f "tokens=2 delims=: " %%a in ('mode') do ( 2^>nul set /a "0/%%a" ^&^& (%\n%
		if defined hei ( set /a "wid=width=%%a" ) else ( set /a "hei=height=%%a" )%\n%
	))%\n%
)

rem grab the default wid,hei
%@getDim%
REM if specified, define wid,hei
if "%~2" neq "" (
	set /a "wid=width=%~1", "hei=height=%~2 - 1"
	mode %~1,%~2
) 2>nul

rem 2147483647   or   0x7FFFFFFF
set /a "$32b=(1<<31)-1"




:_while 
rem %while% ( condition %endwhile% )
REM maximum number of iterations: 16*16*16*16*16 = 1,048,576
set "while=for /l %%i in (1 1 16)do if defined do.while"
set "while=set do.while=1&!while! !while! !while! !while! !while! "
set "endWhile=set "do.while=""


:_frame
rem %@frame%   <rtn> $frameCS $frameCount $totalTicks $totalTime
set /a "$frameCS=0, $frameCount=0, $totalTicks=0, $totalTime=0"
for /f "tokens=1-4 delims=:.," %%a in ("!time: =0!") do set /a "#c2=(((1%%a*60)+1%%b)*60+1%%c)*100+1%%d-36610100"

set @frame=(%\n%
	for /f "tokens=1-4 delims=:.," %%a in ("^!time: =0^!") do set /a "#c3=(((1%%a*60)+1%%b)*60+1%%c)*100+1%%d-36610100"%\n%
	set /a "$frameCS=#c3-#c2, $frameCS+=($frameCS>>31&1)*8640000, #c2=#c3, $frameCount+=1, $totalTicks+=$frameCS, $totalTime=($totalTime + $frameCS) %% $32b"%\n%
	if ^^!$totalTicks^^! gtr 500 set /a "$frameCount/=2, $totalTicks/=2"%\n%
)

rem set /a "%runtime%"   <rtn> $hr $min $sec $cec
set "runtime=($cec=$totalTime %% 100, $sec=$totalTime / 100 %% 60, $min=$totalTime / 6000 %% 60, $hr=$totalTime / 360000)"

rem set /a "%getLPS%"   <rtn> $lps $lpsi $lpsf     x100 fixed point
set "getLPS=($lps=($frameCount*10000 + $totalTicks/2)/($totalTicks + ((~(($totalTicks|-$totalTicks)>>31))&1)), $lpsi=$lps/100, $lpsf=$lps %% 100)"

rem set /a "%getFPS%"   <rtn> $fps $fpsi $fpsf     x100 fixed point 5000 -> 50.00.
set "getFPS=($fps=(10000 + $frameCS/2)/($frameCS + ((~(($frameCS|-$frameCS)>>31))&1)), $fpsi=$fps/100, $fpsf=$fps %% 100)"


:_timestamp
rem %timestamp:?=t1% set /a "dt=t2-t1"
set @timestamp=for /f "tokens=1-4 delims=:.," %%a in ("^!time: =0^!") do set /a "?=(((1%%a*60)+1%%b)*60+1%%c)*100+1%%d-36610100"


:_delay
REM %@delay:x=10%
set "@delay=for /l %%# in (1,x,1000000) do rem"


:_sleep
rem %@sleep% 100
set @sleep=for %%# in (1 2) do if %%#==2 ( for /f "tokens=1" %%1 in ("^!args^!") do (%\n%
	^!@timestamp:?=_t0^!%\n%
	^!while^! (%\n%
		^!@timestamp:?=_t1^!%\n%
		set /a "_el=_t1-_t0"%\n%
		if ^^!_el^^! geq %%~1 %endwhile%%\n%
		if ^^!_el^^! lss 0 %endwhile%%\n%
	)%\n%
)) else set args=

chcp 65001>nul
rem hide cursor, cls, set cursor to 0,0
echo %\e%[2J%\e%[H%\e%[?25l%\e%[?7l
exit /b
