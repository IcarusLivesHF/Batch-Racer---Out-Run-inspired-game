rem @module   data/string
rem @scratch  #s
rem @requires core/atlas
rem @provides @getlen @toHex hex.list
if defined _loaded.data.string goto :eof
set "_loaded.data.string=1"

:_getLen
rem %getlen% var <rtn> $len
set "@getlen=for %%# in (1 2) do if %%#==2 ( for /f %%1 in ("^^!args^^!") do (set "#s0=A^^!%%~1^^!" & set "$len=" &  ( for %%] in (4096 2048 1024 512 256 128 64 32 16) do if "^^!#s0:~%%]^^!" NEQ "" set /a "$len+=%%]" & set "#s0=^^!#s0:~%%]^^!" ) & set "#s0=^^!#s0:~1^^!FEDCBA9876543210" & set /a $len+=0x^!#s0:~15,1^! ) ) else set args="


set "hex.list=0123456789ABCDEF"

:_toHex
REM %@toHex% INT <rtn> !$hex!
set "hex.list=0123456789ABCDEF"
set @toHex=for %%# in (1 2) do if %%#==2 ( for /f "tokens=1" %%1 in ("^!args^!") do (%\n%
	set /a "#s1=%%~1"%\n%
	set "$hex="%\n%
	for /L %%N in (1,1,8) do (%\n%
		set /a "#s2=#s1&15,#s1>>=4"%\n%
		for %%D in (^^!#s2^^!) do set "$hex=^!hex.list:~%%D,1^!^!$hex^!"%\n%
	)%\n%
)) else set args=
