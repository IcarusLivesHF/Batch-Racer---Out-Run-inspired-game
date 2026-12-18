rem @module   sys/radish
rem @scratch  #6
rem @requires core/atlas ui/input
rem @provides radish @radish endRadish @poll
if defined _loaded.sys.radish goto :eof
set "_loaded.sys.radish=1"

rem variable for direct call to tool
set "radish=%~dp0..\3rdParty\radish.exe"

set "equ=(~(((Rmeta-x)>>31)|((x-Rmeta)>>31)))&1"
rem Usage: %@radish% <no arguments> <rtn> !mouseX! !mouseY! !L_click! !R_click! !B_click! !scrollUp! !scrollDown! !keysPressed!
set @radish=(%\n%
	for /f "tokens=1-4 delims=." %%1 in ("^!CMDCMDLINE^!") do (%\n%
		set /a "mouseX=%%~1", "mouseY=%%~2", "Rmeta=%%~3", "L_click=%equ:x=1%", "R_click=%equ:x=2%", "B_click=%equ:x=3%", "scrollUp=%equ:x=6%", "scrollDown=%equ:x=-6%"%\n%
		set "keysPressed=%%~4"%\n%
	)%\n%
)
set "equ="

rem Usage: %endRadish%
set "endRadish=(taskkill /f /im "radish.exe")>nul"

rem 37 = Left Arrow
rem 38 = Up Arrow
rem 39 = Right Arrow
rem 40 = Down Arrow
rem 13 = Enter
rem 27 = Escape
rem 32 = Space
rem 65 = A
rem 68 = D
rem 78 = N
rem 83 = S
rem 87 = W
rem 89 = Y

rem pre define the list, but the dev can add to, remove, or make a new list
set "#pollList=13 27 32 37 38 39 40 65 68 78 83 87 89"

rem @poll%
set @poll=(%\n%
	^!@radish^!%\n%
	^!@frame^!%\n%
	set "k=_^!keysPressed^!"%\n%
	set "anyE="%\n%
	for %%e in (^^!#pollList^^!) do (%\n%
		set "kd_%%e=" ^& set "ke_%%e="%\n%
		if "^!k:-%%e-=^!" neq "^!k^!" (%\n%
			set "kd_%%e=1"%\n%
			if "^!pk:-%%e-=^!" equ "^!pk^!" set /a "ke_%%e=1, anyE=1"%\n%
		)%\n%
	)%\n%
	if "^!L_click^!^!last_l_click^!" equ "10" set "anyE=1"%\n%
	set /a "%saveLastClicks%", "fcs=$frameCS"%\n%
	set "pk=^!k^!"%\n%
	if ^^!fcs^^! gtr 10 set "fcs=10"%\n%
)


REM                 HEY DEV!
rem
rem
rem ##### COPY/PASTE ##### this code directly above your :main loop and remove the comments
REM ---------------------------------


	rem if "%~1" neq "" goto :%~1


	REM ( %radish% "%~nx0" radish_wait ) & exit
	REM :radish_wait
	REM ( %while% ( if exist "radish_ready" %endwhile% )) & del /f /q "radish_ready"
	
	
REM ------------------------------------------------------------------

rem  ui/input comes from @requires; this used to be a stale
rem  self-call to lib\mouseAndKeys, which the reorg renamed.
