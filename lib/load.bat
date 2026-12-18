rem @module   load
rem @provides (script) call lib\load.bat <module> [<module> ...]
rem
rem  call lib\load.bat gfx/primitives ui/toggle
rem
rem  Reads each module's "rem @requires" line, resolves depth first, and calls
rem  every module once.  The _loaded.* guards inside the modules do the actual
rem  deduplication, so naming the same thing twice costs nothing.
rem
rem  A module is a library unless its header says "rem @kind script".  A
rem  library is called with no arguments.  A script is one you call yourself
rem  with real arguments -- naming it here resolves its dependencies and stops,
rem  unless it also carries "rem @autoload <args>", which says how to call it
rem  when something else pulls it in.  math/trig is the case that needs it: it
rem  dispatches on a method name and nothing works until one is chosen.
rem
rem  Nothing here uses delayed expansion, because load.bat runs before
rem  core/atlas and cannot assume the caller turned it on.

if "%~1"=="" (
	echo(load: nothing to load. usage: call lib\load.bat ^<module^> [^<module^> ...]
	exit /b 1
)

rem  The library root travels as an argument, never as a variable.
rem  core/atlas.bat empties the environment, so anything stored here would
rem  be gone the moment the first module is called.  Call arguments live on
rem  the stack and survive it.
set "#L.dir=%~dp0"

:_arg
rem  Recompute the root every pass: core/atlas empties the environment, so
rem  #L.dir does not survive the first module.  And use shift /1 -- a bare
rem  shift moves %%0 too, which would make %%~dp0 resolve against the
rem  argument instead of this script.
if "%~1"=="" goto :_out
set "#L.dir=%~dp0"
call :_resolve "%~1" "%#L.dir%"
shift /1
goto :_arg

:_out
set "#L.dir="
set "#L.p="
set "#L.k="
set "#L.f="
set "#L.kind="
set "#L.args="
exit /b 0



:_resolve
set "#L.p=%~1"
set "#L.p=%#L.p:\=/%"
set "#L.k=%#L.p:/=.%"
if defined _loaded.%#L.k% exit /b 0
if defined _busy.%#L.k% (
	echo(load: circular dependency at %#L.p%
	exit /b 1
)
set "#L.f=%~2%#L.p:/=\%.bat"
if not exist "%#L.f%" (
	echo(load: no module %#L.p%
	exit /b 1
)
set "_busy.%#L.k%=1"

rem  dependencies first.  tokens 1 and 2 are "rem" and "@requires"
for /f "tokens=3*" %%a in ('findstr /b /c:"rem @requires" "%#L.f%" 2^>nul') do (
	for %%d in (%%a %%b) do call :_resolve "%%~d" "%~2"
)

rem  the recursion above reused these, and a module may have wiped the
rem  environment, so rebuild everything from the call arguments
set "#L.p=%~1"
set "#L.p=%#L.p:\=/%"
set "#L.k=%#L.p:/=.%"
set "#L.f=%~2%#L.p:/=\%.bat"

set "#L.kind=library"
for /f "tokens=3" %%a in ('findstr /b /c:"rem @kind" "%#L.f%" 2^>nul') do set "#L.kind=%%a"
rem  Presence of the line is the flag; its arguments are optional.  Testing
rem  only for arguments meant a bare "rem @autoload" never fired, because
rem  tokens=3* finds no token 3 and the for body never runs.
set "#L.auto="
findstr /b /c:"rem @autoload" "%#L.f%" >nul 2>&1 && set "#L.auto=1"
set "#L.args="
for /f "tokens=3*" %%a in ('findstr /b /c:"rem @autoload" "%#L.f%" 2^>nul') do set "#L.args=%%a %%b"

if /i "%#L.kind%" neq "script" (
	call "%#L.f%"
) else if defined #L.auto (
	call "%#L.f%" %#L.args%
)

set "_busy.%#L.k%="
exit /b 0
