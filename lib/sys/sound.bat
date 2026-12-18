rem @module   sys/sound
rem @scratch  #7
rem @requires core/atlas
rem @kind     script
rem @provides fxDir fxStop sfxDir $fxVol @playFx @setFxVol @musicState @musicVol @preview @stopFx
rem
rem  call lib\sys\sound.bat init <appId> <sfxDir> [volume]
rem       <rtn> fxDir fxStop sfxDir $fxVol and the macros below
rem
rem  call lib\sys\sound.bat preload "name=file.wav" ["name2=file2.wav" ...]
rem       paths resolve relative to <sfxDir>.  Include a pair named
rem       "preview" if you want %@preview% to do anything.
rem
rem  <appId> namespaces the control directory, so two programs using this
rem  module at the same time do not sweep away each other's players.
rem
rem  Every macro is a file write, because the player is a separate process
rem  and a file is the cheapest thing a batch loop can hand it.  Playing a
rem  sound is one zero byte file; the player deletes it and rewinds a buffer
rem  it decoded at startup.
rem
rem      %@playFx:?=click%       play the effect registered as "click"
rem      %@setFxVol:?=70%        effect volume, 0-100
rem      %@musicState:?=0%       1 playing, 0 paused
rem      %@musicVol:?=40%        music volume, 0-100
rem      %@preview:?=70%         play the "preview" effect at that level
rem      %@stopFx%               retire the player and remove the control dir

if /i "%~1"=="preload" goto :_preload

set "#70=%~2"
if not defined #70 set "#70=audio"

set "sfxDir=%~f3"
set "$fxVol=%~4"
if not defined $fxVol set "$fxVol=100"

rem  reap anything a previous run of this app left behind.  audio.wsf shuts
rem  itself down when its control directory disappears, so this doubles as
rem  the reaper for a player orphaned by a hard kill.
for /d %%d in ("%temp%\%#70%fx_*") do rd /s /q "%%~d" 2>nul
del /f /q "%temp%\%#70%fx_*.stop" 2>nul

set "fxDir=%temp%\%#70%fx_%random%%random%"
set "fxStop=%fxDir%.stop"
md "%fxDir%" 2>nul

rem  ------------------------------------------------------------------------

set "@playFx=break>"%fxDir%\?""

set "@setFxVol=>"%fxDir%\_vol" echo ?"

set "@musicState=>"%fxDir%\_mstate" echo ?"
set "@musicVol=>"%fxDir%\_mvol" echo ?"

set "@preview=>"%fxDir%\preview" echo ?"

set "@stopFx=(break>"%fxStop%") & rd /s /q "%fxDir%" 2>nul"

set "#70="
exit /b 0



:_preload
rem  %* still carries the literal "preload", so skip it on the way past.
set "#71="
for %%a in (%*) do (
	set "#72=%%~a"
	if /i not "!#72!"=="preload" (
		rem  tokens=1,2 hands back %%k AND %%l -- consecutive letters, not a
		rem  name of our choosing.  %%v is never defined, so it survives into
		rem  the string as the literal text %v, every path fails FileExists
		rem  inside audio.wsf, and the job preloads nothing while reporting
		rem  nothing.  Silence with no error anywhere.
		for /f "tokens=1,2 delims==" %%k in ("!#72!") do set "#71=!#71! "%%k=!sfxDir!\%%l""
	)
)

start "" /B cscript //NOLOGO //B "%~dp0audio.wsf" //JOB:Sfx ^
	"%fxDir%" "%$fxVol%" "%fxStop%" %#71%

set "#71="
set "#72="
exit /b 0
