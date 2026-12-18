@echo off & setlocal enableDelayedExpansion

cd /d "%~dp0"
if "%~1" neq "_" if "%~1" neq "" goto :%~1

set /a ".gridCols=256, .gridRows=117"
if "%~1"=="" call lib\sys\display.bat font
if not defined $fontSize set "$fontSize=8"
call :Set_Font "consolas" !$fontSize! nomax %1 || exit

call lib\core\atlas.bat 256 117
call lib\load.bat sys/radish data/string
call lib\sys\display.bat cell
call lib\sys\display.bat center
<nul set /p "=%\e%[2J%\e%[H%\e%[?25l%\e%[38;5;244m%\e%[58;112HLoading...%\e%[m"

set "@rnd=(#seed=(#seed*1103515245+12345)&2147483647, $rnd=(#seed>>13) %% #rnd)"

set /a "laps=3, traffic=1, circuit=1, sfxVol=60"
if exist "racer.cfg" for /f "usebackq eol=# tokens=1,2 delims==" %%a in ("racer.cfg") do (
	for %%v in (laps traffic circuit sfxVol) do if /i "%%a"=="%%v" set /a "%%v=%%b" 2>nul
	for /l %%c in (1,1,5) do if /i "%%a"=="best_%%c" set /a "best_%%c=%%b" 2>nul
)
if !laps! lss 1 set "laps=1"
if !laps! gtr 9 set "laps=9"
if !traffic! lss 0 set "traffic=0"
if !traffic! gtr 2 set "traffic=2"
if !circuit! lss 1 set "circuit=1"
if !circuit! gtr 5 set "circuit=5"
if !sfxVol! lss 0 set "sfxVol=0"
if !sfxVol! gtr 100 set "sfxVol=100"

call lib\sys\sound.bat init racer sfx !sfxVol!
call lib\sys\sound.bat preload "crash=blast.wav" "lap=bright_confirm.wav" "go=launch.wav" "click=hover_click.wav" "finish=city.wav" "deny=noFire.wav"

( "%radish%" "%~nx0" radish_wait ) & exit
:radish_wait
( %while% ( if exist "radish_ready" %endwhile% )) & del /f /q "radish_ready"

call :initGame
goto :menu

:newRace
set /a "camZ=0, camX=0, spd=0, lap=1, raceCS=0, lapCS=0, bestThis=0, lean=0, hudTick=0"
set /a "nCar=5+traffic*4"
set "sprL=" & set "pk="
for /l %%c in (0,1,!nCar!) do set "occ_%%c="
for /l %%s in (0,1,!nSeg!) do set "occ_%%s="

set /a "#nm=nCar-1"
for /l %%c in (0,1,!#nm!) do (
	set /a "#rnd=4, %@rnd%"
	for %%l in (!$rnd!) do set /a "tx_%%c=laneX_%%l"
	set /a "#gap=trackLen/nCar", "tz_%%c=(%%c+2)*#gap %% trackLen", "#rnd=130, %@rnd%", "tv_%%c=190+$rnd", "#rnd=4, %@rnd%", "col_%%c=1+$rnd", "#sg=tz_%%c/SEGL"
	for %%s in (!#sg!) do set "occ_%%s=%%c"
)

set "#s=!skyCol!"
for /l %%r in (6,1,%HORIZON%) do set "#s=!#s!%\e%[%%r;1H%\e%[256X"
set "#bg=%\e%[48;5;146m%\e%[32;37H%\e%[14X%\e%[33;1H%\e%[9X%\e%[33;24H%\e%[34X%\e%[34;1H%\e%[62X%\e%[34;105H%\e%[14X%\e%[35;1H%\e%[67X%\e%[35;97H%\e%[30X%\e%[36;1H%\e%[20X%\e%[36;23H%\e%[51X%\e%[36;90H%\e%[45X%\e%[37;1H%\e%[9X%\e%[37;31H%\e%[134X%\e%[38;34H%\e%[137X%\e%[39;37H%\e%[110X%\e%[39;167H%\e%[8X%\e%[40;40H%\e%[27X%\e%[40;70H%\e%[40X%\e%[40;132H%\e%[5X%\e%[41;43H%\e%[18X%\e%[41;81H%\e%[7X%\e%[41;97H%\e%[9X%\e%[42;47H%\e%[10X%\e%[48;5;103m%\e%[36;21H%\e%[2X%\e%[36;196H%\e%[13X%\e%[37;10H%\e%[21X%\e%[37;191H%\e%[24X%\e%[38;1H%\e%[33X%\e%[38;187H%\e%[34X%\e%[39;1H%\e%[36X%\e%[39;147H%\e%[20X%\e%[39;181H%\e%[55X%\e%[40;1H%\e%[39X%\e%[40;110H%\e%[22X%\e%[40;137H%\e%[81X%\e%[40;225H%\e%[18X%\e%[41;1H%\e%[42X%\e%[41;106H%\e%[107X%\e%[41;233H%\e%[15X%\e%[42;1H%\e%[46X%\e%[42;104H%\e%[19X%\e%[42;134H%\e%[75X%\e%[43;7H%\e%[45X%\e%[43;144H%\e%[4X%\e%[43;158H%\e%[45X%\e%[44;12H%\e%[24X%\e%[44;164H%\e%[23X%\e%[45;17H%\e%[10X%\e%[45;169H%\e%[12X%\e%[48;5;60m%\e%[40;67H%\e%[3X%\e%[40;218H%\e%[7X%\e%[41;61H%\e%[20X%\e%[41;88H%\e%[9X%\e%[41;213H%\e%[20X%\e%[42;57H%\e%[47X%\e%[42;123H%\e%[11X%\e%[42;209H%\e%[48X%\e%[43;1H%\e%[6X%\e%[43;52H%\e%[92X%\e%[43;148H%\e%[10X%\e%[43;203H%\e%[54X%\e%[44;1H%\e%[11X%\e%[44;36H%\e%[128X%\e%[44;187H%\e%[70X%\e%[45;1H%\e%[16X%\e%[45;27H%\e%[142X%\e%[45;181H%\e%[76X%\e%[46;1H%\e%[256X%\e%[48;5;153m%\e%[11;157H%\e%[29X%\e%[12;162H%\e%[19X%\e%[13;26H%\e%[43X%\e%[14;22H%\e%[51X%\e%[15;29H%\e%[37X%\e%[16;36H%\e%[23X%\e%[20;97H%\e%[33X%\e%[21;98H%\e%[31X%\e%[22;104H%\e%[19X%\e%[24;214H%\e%[39X%\e%[25;216H%\e%[35X%\e%[26;222H%\e%[23X%\e%[27;7H%\e%[25X%\e%[28;12H%\e%[15X%\e%[48;5;195m%\e%[10;163H%\e%[17X%\e%[12;32H%\e%[31X%\e%[19;103H%\e%[21X%\e%[23;221H%\e%[25X%\e%[26;12H%\e%[15X%\e%[48;5;222m%\e%[13;200H%\e%[9X%\e%[14;198H%\e%[13X%\e%[15;197H%\e%[4X%\e%[15;208H%\e%[4X%\e%[16;196H%\e%[4X%\e%[16;209H%\e%[4X%\e%[17;196H%\e%[4X%\e%[17;209H%\e%[4X%\e%[18;196H%\e%[4X%\e%[18;209H%\e%[4X%\e%[19;197H%\e%[4X%\e%[19;208H%\e%[4X%\e%[20;198H%\e%[13X%\e%[21;200H%\e%[9X%\e%[48;5;229m%\e%[15;201H%\e%[7X%\e%[16;200H%\e%[9X%\e%[17;200H%\e%[9X%\e%[18;200H%\e%[9X%\e%[19;201H%\e%[7X"
set "#s=!#s!!#bg!"
set "#bg="
set "#s=!#s!!g_0!"
for /l %%r in (%HORIZ1%,1,117) do set "#s=!#s!%\e%[%%r;1H%\e%[256X"
<nul set /p "=!#s!%\e%[m"
set "#s="
set /a "prevCeil=H+1"
set "cdPend=1"

:race
%while% (
	%@poll%
	set /a "base=(camZ/SEGL) %% nSeg"
	set "lean=0"
	
	if defined kd_38 ( set /a "spd+=(accRate*fcs*(maxSpd+accHead-spd)+maxSpd-1)/maxSpd"
	) else if defined kd_87 ( set /a "spd+=(accRate*fcs*(maxSpd+accHead-spd)+maxSpd-1)/maxSpd"
	) else set /a "spd-=decRate*fcs"
	if defined kd_40 set /a "spd-=brkRate*fcs"
	if defined kd_83 set /a "spd-=brkRate*fcs"
	if !spd! gtr !maxSpd! set /a "spd=maxSpd"
	if !spd! lss 0 set "spd=0"

	set /a "#st=steerK*spd/maxSpd*fcs"
	if defined kd_37 set /a "camX-=#st" & set "lean=-2"
	if defined kd_65 set /a "camX-=#st" & set "lean=-2"
	if defined kd_39 set /a "camX+=#st" & set "lean=2"
	if defined kd_68 set /a "camX+=#st" & set "lean=2"

	for %%g in (!base!) do set /a "camX-=((sg_%%g&127)-40)*spd*fcs/centK"

	set /a "#edge=ROADW+300"
	set /a "#ax=camX, #ax-=(#ax+#ax)&(#ax>>31)"
	if !#ax! gtr !#edge! if !spd! gtr !offMax! set /a "spd-=offDec*fcs"
	set /a "#lim=ROADW*2"
	if !camX! gtr !#lim! set /a "camX=#lim"
	if !camX! lss -!#lim! set /a "camX=-#lim"
	
	set /a "#nm=nCar-1, #hiZ=1300+spd*fcs"
	for /l %%f in (0,1,!#nm!) do (
		set /a "#os=tz_%%f/SEGL, tz_%%f+=tv_%%f*fcs"
		if !tz_%%f! geq !trackLen! set /a "tz_%%f-=trackLen"
		set /a "#ns=tz_%%f/SEGL"
		if !#ns! neq !#os! (
			for %%s in (!#os!) do set "occ_%%s="
			for %%s in (!#ns!) do set "occ_%%s=%%f"
		)
		set /a "#rel=tz_%%f-camZ"
		if !#rel! lss -!halfLen! set /a "#rel+=trackLen"
		if !#rel! gtr !halfLen! set /a "#rel-=trackLen"
		if !#rel! lss !#hiZ! (
			set /a "#loZ=tv_%%f*fcs-700, #dxc=camX-tx_%%f, #adx=#dxc, #adx-=(#adx+#adx)&(#adx>>31)"
			if !#rel! gtr !#loZ! if !#adx! lss !hitW! (
				set /a "spd=tv_%%f"
				if !#dxc! geq 0 ( set /a "camX+=420" ) else set /a "camX-=420"
				set /a "tz_%%f-=900"
				if !tz_%%f! lss 0 set /a "tz_%%f+=trackLen"
				%@playFx:?=crash%
			)
		)
	)
	set /a "camZ+=spd*fcs, raceCS+=fcs, lapCS+=fcs"
	if !camZ! geq !trackLen! (
		set /a "camZ-=trackLen"
		call :lapDone
	)
	set /a "base=(camZ/SEGL) %% nSeg, offz=camZ %% SEGL"
	for %%g in (!base!) do set /a "camY=(sg_%%g>>7)-32768+CAMH"
	set /a "#x=0, #dx=0, ceil=H+1, #i=0, #sp=1, #nr=0"
	set "out=" & set "outA=" & set "spr=" & set "sprL=" & set "#havePrev="

	for /l %%j in (0,1,24) do if !ceil! gtr 6 (
		set /a "#k=(base+#i) %% nSeg, #z=#i*SEGL-offz+SEGL"
		if !#z! lss 512 set "#z=512"
		set /a "#sc=K64/#z, #sx=128+#sc*((#x-camX)/64)/1024, #sw=#sc*ROADW/65536"
		for %%k in (!#k!) do set /a "#sg=sg_%%k"
		set /a "#sy=HORIZON+#sc*(camY-(#sg>>7)+32768)/131072"

		if defined #havePrev (
			set /a "#dy=#py-#sy"
			if !#dy! gtr 0 (
				set /a "#top=#sy+1, #bot=#py, #cl=ceil-1"
				if !#top! lss 6 set "#top=6"
				if !#bot! gtr !#cl! set /a "#bot=#cl"
				if !#bot! gtr %H% set /a "#bot=%H%"
				if !#bot! geq !#top! (
					for %%g in (!#pb!) do set "gc=!g_%%g!" & set "rc=!r_%%g!" & set "dc=!d_%%g!"
					set /a "#lnOn=(#pb&1)&~(#pb>>1)"
					for /l %%r in (!#top!,1,!#bot!) do (
						set /a "#t=(#py-%%r)*1024/#dy, #xc=#px+(#sx-#px)*#t/1024, #ww=#pw+(#sw-#pw)*#t/1024, #rw=#ww+#ww/8+1, #e1=#xc-#rw, #e2=#xc-#ww, #a1=1+(#e1&~(#e1>>31)), #b1=1+(#e2&~(#e2>>31)), #wr=#xc+#rw+2-#a1, #wd=#xc+#ww+1-#b1, #lw=#ww/24, #e3=#xc-#lw, #lc=1+(#e3&~(#e3>>31)), #lz=#lw*2*#lnOn, #lz-=(#lz-22)&~((#lz-22)>>31), #nr+=1"
						for %%t in (!#lz!) do set "out=!out!%\e%[%%r;1H!gc!%\e%[256X%\e%[!#a1!G!rc!%\e%[!#wr!X%\e%[!#b1!G!dc!%\e%[!#wd!X%\e%[!#lc!G!ln_%%t!"
					)
					if !#top! lss !ceil! set /a "ceil=#top"
					if not defined outA (
						if !#nr! geq 10 ( set "outA=!out!" & set "out=" & set "#nr=0" )
					) else if !#nr! geq 30 ( <nul set /p "=!out!" & set "out=" & set "#nr=0" )
				)
			)
		)

		if !#sp! equ 1 for %%k in (!#k!) do if defined occ_%%k for %%z in (!occ_%%k!) do (
			set /a "#cz=tz_%%z-camZ"
			if !#cz! lss 0 set /a "#cz+=trackLen"
			if !#cz! lss 512 set "#cz=512"
			set /a "#csc=K64/#cz, #ccx=128+#csc*((#x+tx_%%z-camX)/64)/1024, #cry=HORIZON+#csc*(camY-(#sg>>7)+32768)/131072, #cw=#csc*CARW/65536"
			if !#cw! gtr 40 set "#cw=40"
			for %%y in (!#cw!) do for %%v in (!siz_%%y!) do set "sprL=!#cry!.!#ccx!.%%v.!col_%%z! !sprL!"
		)

		set "#havePrev=1"
		set /a "#px=#sx, #py=#sy, #pw=#sw, #pb=(((#k>>2)&1)&~((#k-4)>>31))|((3-(#k&1))&((#k-4)>>31)), #dx+=((#sg&127)-40)*#sp, #x+=#dx*#sp, #i+=#sp"
		if !#i! geq 10 set "#sp=3"
	)

	if !ceil! gtr !prevCeil! (
		set /a "#cl=ceil-1, #e1=#cl"
		if !#e1! gtr %HORIZON% set "#e1=%HORIZON%"
		if !prevCeil! leq !#e1! (
			set "out=!out!!skyCol!"
			for /l %%r in (!prevCeil!,1,!#e1!) do set "out=!out!%\e%[%%r;1H%\e%[256X"
		)
		set /a "#s1=prevCeil"
		if !#s1! lss %HORIZ1% set "#s1=%HORIZ1%"
		if !#s1! leq !#cl! (
			set "out=!out!!g_0!"
			for /l %%r in (!#s1!,1,!#cl!) do set "out=!out!%\e%[%%r;1H%\e%[256X"
		)
	)
	set "prevCeil=!ceil!"

	for %%s in (!sprL!) do for /f "tokens=1-4 delims=." %%m in ("%%s") do (
		set /a "#lx=%%n-sizeW_%%o/2, #ty=%%m-sizeH_%%o+1, #rx=#lx+sizeW_%%o-1"
		if !#lx! geq 1 if !#rx! leq 256 if !#ty! gtr 6 if %%m geq !ceil! for %%v in (!colRGB_%%p!) do set "spr=!spr!%\e%[!#ty!;!#lx!H!tpl_%%o:@B@=%%v!"
	)
	set /a "#lx=109+lean, #ty=H-sizeH_7+1"
	for %%v in (!colRGB_0!) do set "spr=!spr!%\e%[!#ty!;!#lx!H!tpl_7:@B@=%%v!"
	<nul set /p "=!out!!outA!!spr!%\e%[m"
	set /a "hudTick+=1"
	if !hudTick! geq 4 (
		set "hudTick=0"
		set /a "#kmh=spd*kmhN/kmhD"
		set /a "#cs=lapCS, #m=#cs/6000, #s2=(#cs/100) %% 60+100, #h=#cs %% 100+100"
		set "#t1=!#m!:!#s2:~1!.!#h:~1!"
		set "#bl=--:--.--"
		if !bestThis! gtr 0 (
			set /a "#cs=bestThis, #m=#cs/6000, #s2=(#cs/100) %% 60+100, #h=#cs %% 100+100"
			set "#bl=!#m!:!#s2:~1!.!#h:~1!"
		)
		set /a "#bar=spd*40/maxSpd"
		if !#bar! lss 1 set "#bar=1"
		set "#s=!hudCol!"
		for /l %%r in (1,1,5) do set "#s=!#s!%\e%[%%r;1H%\e%[256X"
		set "#s=!#s!%\e%[38;2;255;190;60m%\e%[2;4HSPEED%\e%[38;2;255;255;255m%\e%[3;4H!#kmh! km/h  "
		set "#s=!#s!%\e%[3;20H%\e%[48;5;77m%\e%[!#bar!X%\e%[48;5;234m"
		set "#s=!#s!%\e%[38;2;255;190;60m%\e%[2;70HLAP%\e%[38;2;255;255;255m%\e%[3;70H!lap! / !laps!  "
		set "#s=!#s!%\e%[38;2;255;190;60m%\e%[2;100HTHIS LAP%\e%[38;2;255;255;255m%\e%[3;100H!#t1!"
		set "#s=!#s!%\e%[38;2;255;190;60m%\e%[2;130HBEST%\e%[38;2;255;255;255m%\e%[3;130H!#bl!"
		if defined flashCS (
			set /a "flashCS-=fcs"
			if !flashCS! leq 0 ( set "flashCS=" ) else set "#s=!#s!%\e%[38;2;255;220;90m%\e%[3;170H!flashMsg!"
		)
		<nul set /p "=!#s!%\e%[m"
		set /a "#tk=$totalTicks-(($totalTicks-1)>>31), #fps=($frameCount*1000+#tk/2)/#tk, #fi=#fps/10, #ff=#fps %% 10"
		title Racer  -  !#fi!.!#ff! fps
	)
	if defined cdPend (
		set "cdPend="
		call :countdown
	)
	if defined ke_27 call :confirmQuit
	if !lap! gtr !laps! %endwhile%
)
goto :results

:initGame
title Racer
set /a "W=256, H=117, HUD=5, HORIZON=46, SEGL=2048, ROADW=2200, CAMH=1500"
set /a "K64=15097856, DRAW=100, DRAWM=DRAW-1, CARW=1700"
set /a "maxSpd=620, accRate=2, accHead=100, decRate=1, brkRate=3, offMax=200, offDec=4"
set /a "steerK=115, centK=500, kmhN=1, kmhD=2"
set /a "hitW=260"
set "hudBg=16;16;24"
set "hudCol=%\e%[48;5;234m"
set /a "laneX_0=-1450, laneX_1=-520, laneX_2=520, laneX_3=1450"
set "flashCS=" & set "flashMsg="

set "g_0=%\e%[48;5;22m"
set "g_1=%\e%[48;5;28m"
set "r_0=%\e%[48;5;231m"
set "r_1=%\e%[48;5;160m"
set "d_0=%\e%[48;5;238m"
set "d_1=%\e%[48;5;239m"
set "lnCol=%\e%[48;5;255m"
set "g_2=%\e%[48;5;22m"
set "g_3=%\e%[48;5;28m"
set "r_2=%\e%[48;5;231m"
set "r_3=%\e%[48;5;160m"
set "d_2=%\e%[48;5;231m"
set "d_3=%\e%[48;5;232m"
set "skyCol=%\e%[48;5;68m"

set "ln_0="
for /l %%n in (1,1,22) do set "ln_%%n=!lnCol!%\e%[%%nX"
set /a "HORIZ1=HORIZON+1"

set "sizeW_0=3"  & set "sizeH_0=2"
set "sizeW_1=5"  & set "sizeH_1=2"
set "sizeW_2=7"  & set "sizeH_2=2"
set "sizeW_3=11" & set "sizeH_3=3"
set "sizeW_4=15" & set "sizeH_4=4"
set "sizeW_5=21" & set "sizeH_5=5"
set "sizeW_6=29" & set "sizeH_6=7"
set "sizeW_7=39" & set "sizeH_7=10"
set /a "#s=0"
for /l %%p in (0,1,40) do (
	for /l %%q in (0,1,7) do if %%p geq !sizeW_%%q! set "#s=%%q"
	set "siz_%%p=!#s!"
)

set "tpl_0=%\e%[1C%\e%[48;5;@B@m%\e%[2X%\e%[2C%\e%[B%\e%[3D%\e%[1C%\e%[48;5;@B@m%\e%[2X%\e%[2C"
set "tpl_1=%\e%[2C%\e%[48;5;@B@m%\e%[2X%\e%[2C%\e%[1C%\e%[B%\e%[5D%\e%[1C%\e%[48;5;203m%\e%[1X%\e%[1C%\e%[48;5;@B@m%\e%[2X%\e%[2C%\e%[48;5;203m%\e%[1X%\e%[1C"
set "tpl_2=%\e%[2C%\e%[48;5;@B@m%\e%[4X%\e%[4C%\e%[1C%\e%[B%\e%[7D%\e%[1C%\e%[48;5;@B@m%\e%[5X%\e%[5C%\e%[48;5;203m%\e%[1X%\e%[1C"
set "tpl_3=%\e%[3C%\e%[48;5;@B@m%\e%[6X%\e%[6C%\e%[2C%\e%[B%\e%[11D%\e%[1C%\e%[48;5;@B@m%\e%[10X%\e%[10C%\e%[B%\e%[11D%\e%[48;5;232m%\e%[2X%\e%[2C%\e%[48;5;@B@m%\e%[8X%\e%[8C%\e%[48;5;232m%\e%[1X%\e%[1C"
set "tpl_4=%\e%[4C%\e%[48;5;@B@m%\e%[7X%\e%[7C%\e%[4C%\e%[B%\e%[15D%\e%[2C%\e%[48;5;@B@m%\e%[2X%\e%[2C%\e%[48;5;236m%\e%[7X%\e%[7C%\e%[48;5;@B@m%\e%[2X%\e%[2C%\e%[2C%\e%[B%\e%[15D%\e%[1C%\e%[48;5;@B@m%\e%[2X%\e%[2C%\e%[48;5;203m%\e%[1X%\e%[1C%\e%[48;5;@B@m%\e%[8X%\e%[8C%\e%[48;5;203m%\e%[1X%\e%[1C%\e%[48;5;@B@m%\e%[1X%\e%[1C%\e%[1C%\e%[B%\e%[15D%\e%[48;5;232m%\e%[2X%\e%[2C%\e%[48;5;@B@m%\e%[11X%\e%[11C%\e%[48;5;232m%\e%[2X%\e%[2C"
set "tpl_5=%\e%[6C%\e%[48;5;@B@m%\e%[10X%\e%[10C%\e%[5C%\e%[B%\e%[21D%\e%[3C%\e%[48;5;@B@m%\e%[3X%\e%[3C%\e%[48;5;236m%\e%[10X%\e%[10C%\e%[48;5;@B@m%\e%[3X%\e%[3C%\e%[2C%\e%[B%\e%[21D%\e%[2C%\e%[48;5;@B@m%\e%[18X%\e%[18C%\e%[1C%\e%[B%\e%[21D%\e%[48;5;232m%\e%[3X%\e%[3C%\e%[48;5;@B@m%\e%[16X%\e%[16C%\e%[48;5;232m%\e%[2X%\e%[2C%\e%[B%\e%[21D%\e%[48;5;232m%\e%[3X%\e%[3C%\e%[48;5;@B@m%\e%[16X%\e%[16C%\e%[48;5;232m%\e%[2X%\e%[2C"
set "tpl_6=%\e%[8C%\e%[48;5;@B@m%\e%[14X%\e%[14C%\e%[7C%\e%[B%\e%[29D%\e%[4C%\e%[48;5;@B@m%\e%[4X%\e%[4C%\e%[48;5;236m%\e%[14X%\e%[14C%\e%[48;5;@B@m%\e%[4X%\e%[4C%\e%[3C%\e%[B%\e%[29D%\e%[2C%\e%[48;5;@B@m%\e%[26X%\e%[26C%\e%[1C%\e%[B%\e%[29D%\e%[2C%\e%[48;5;@B@m%\e%[4X%\e%[4C%\e%[48;5;203m%\e%[2X%\e%[2C%\e%[48;5;@B@m%\e%[16X%\e%[16C%\e%[48;5;203m%\e%[2X%\e%[2C%\e%[48;5;@B@m%\e%[2X%\e%[2C%\e%[1C%\e%[B%\e%[29D%\e%[48;5;232m%\e%[4X%\e%[4C%\e%[48;5;@B@m%\e%[22X%\e%[22C%\e%[48;5;232m%\e%[3X%\e%[3C%\e%[B%\e%[29D%\e%[48;5;232m%\e%[4X%\e%[4C%\e%[48;5;@B@m%\e%[22X%\e%[22C%\e%[48;5;232m%\e%[3X%\e%[3C%\e%[B%\e%[29D%\e%[2C%\e%[48;5;232m%\e%[6X%\e%[6C%\e%[14C%\e%[48;5;232m%\e%[6X%\e%[6C%\e%[1C"
set "tpl_7=%\e%[11C%\e%[48;5;@B@m%\e%[18X%\e%[18C%\e%[10C%\e%[B%\e%[39D%\e%[11C%\e%[48;5;@B@m%\e%[18X%\e%[18C%\e%[10C%\e%[B%\e%[39D%\e%[6C%\e%[48;5;@B@m%\e%[5X%\e%[5C%\e%[48;5;236m%\e%[18X%\e%[18C%\e%[48;5;@B@m%\e%[5X%\e%[5C%\e%[5C%\e%[B%\e%[39D%\e%[3C%\e%[48;5;@B@m%\e%[34X%\e%[34C%\e%[2C%\e%[B%\e%[39D%\e%[3C%\e%[48;5;@B@m%\e%[34X%\e%[34C%\e%[2C%\e%[B%\e%[39D%\e%[3C%\e%[48;5;@B@m%\e%[5X%\e%[5C%\e%[48;5;203m%\e%[3X%\e%[3C%\e%[48;5;@B@m%\e%[21X%\e%[21C%\e%[48;5;203m%\e%[2X%\e%[2C%\e%[48;5;@B@m%\e%[3X%\e%[3C%\e%[2C%\e%[B%\e%[39D%\e%[48;5;232m%\e%[6X%\e%[6C%\e%[48;5;@B@m%\e%[28X%\e%[28C%\e%[48;5;232m%\e%[5X%\e%[5C%\e%[B%\e%[39D%\e%[48;5;232m%\e%[6X%\e%[6C%\e%[48;5;@B@m%\e%[28X%\e%[28C%\e%[48;5;232m%\e%[5X%\e%[5C%\e%[B%\e%[39D%\e%[48;5;232m%\e%[6X%\e%[6C%\e%[48;5;@B@m%\e%[28X%\e%[28C%\e%[48;5;232m%\e%[5X%\e%[5C%\e%[B%\e%[39D%\e%[3C%\e%[48;5;232m%\e%[8X%\e%[8C%\e%[18C%\e%[48;5;232m%\e%[8X%\e%[8C%\e%[2C"

set "colRGB_0=196"
set "colRGB_1=27"
set "colRGB_2=220"
set "colRGB_3=231"
set "colRGB_4=35"

call :buildTrack
exit /b

:buildTrack
set "#seed=!circuit!"
for /l %%z in (1,1,7) do set /a "#seed=(#seed*1103515245+12345)&2147483647"
set /a "n=0, #y=0"
set "cvTab_0=-40" & set "cvTab_1=-28" & set "cvTab_2=-18" & set "cvTab_3=0"
set "cvTab_4=18"  & set "cvTab_5=28"  & set "cvTab_6=40"
set "hlTab_0=-40" & set "hlTab_1=-20" & set "hlTab_2=0" & set "hlTab_3=20"
set "hlTab_4=40"  & set "hlTab_5=60"

for /l %%q in (1,1,30) do (
	set /a "sg_!n!=32768*128+40, n+=1"
)
for /l %%p in (1,1,22) do (
	set /a "#rnd=25, %@rnd%", "#len=$rnd/2+10", "#rnd=7, %@rnd%"
	for %%t in (!$rnd!) do set /a "#cu=cvTab_%%t"
	set /a "#rnd=6, %@rnd%"
	for %%t in (!$rnd!) do set /a "#hl=hlTab_%%t*8"
	set /a "#e=#len-1"
	for /l %%q in (0,1,!#e!) do (
		set /a "sg_!n!=(#y+#hl*%%q/#len+32768)*128+#cu+40, n+=1"
	)
	set /a "#y+=#hl", "#rnd=10, %@rnd%", "#e=$rnd+7"
	for /l %%q in (0,1,!#e!) do (
		set /a "sg_!n!=(#y+32768)*128+40, n+=1"
	)
)
set /a "#tail=20, #t0=n-#tail"
for /l %%q in (0,1,19) do (
	set /a "#k=#t0+%%q, #w=#tail-%%q"
	for %%k in (!#k!) do set /a "sg_%%k=((sg_%%k>>7)-32768)*#w/#tail*128+32768*128+40"
)
set /a "nSeg=n, trackLen=nSeg*SEGL, halfLen=trackLen/2"
exit /b

:menu
title Racer
set /a "mSel=0, mMax=4"
call :menuDraw
%while% (
	%@poll%
	if defined anyE (
		if defined ke_27 (
			call :saveCfg
			%@stopFx%
			<nul set /p "=%\e%[m%\e%[2J%\e%[H%\e%[?25h"
		)
		if defined ke_38 set /a "mSel=(mSel+-1+mMax+1) %% (mMax+1)" & %@playFx:?=click%
		if defined ke_87 set /a "mSel=(mSel+-1+mMax+1) %% (mMax+1)" & %@playFx:?=click%
		if defined ke_40 set /a "mSel=(mSel+1+mMax+1) %% (mMax+1)" & %@playFx:?=click%
		if defined ke_83 set /a "mSel=(mSel+1+mMax+1) %% (mMax+1)" & %@playFx:?=click%
		if defined ke_37 call :menuChange -1
		if defined ke_65 call :menuChange -1
		if defined ke_39 call :menuChange 1
		if defined ke_68 call :menuChange 1
		if defined ke_13 %endwhile%
		if defined ke_32 %endwhile%
		call :menuDraw
	)
)
%@playFx:?=go%
goto :newRace

:menuChange
if !mSel! equ 0 set /a "laps+=%~1" & if !laps! lss 1 set "laps=9"
if !mSel! equ 0 if !laps! gtr 9 set "laps=1"
if !mSel! equ 1 set /a "traffic=(traffic+%~1+3) %% 3"
if !mSel! equ 2 (
	set /a "circuit+=%~1"
	if !circuit! lss 1 set "circuit=5"
	if !circuit! gtr 5 set "circuit=1"
	call :buildTrack
)
if !mSel! equ 3 (
	set /a "sfxVol+=%~1*10"
	if !sfxVol! lss 0 set "sfxVol=0"
	if !sfxVol! gtr 100 set "sfxVol=100"
	%@setFxVol:?=!sfxVol!%
)
%@playFx:?=click%
exit /b

:menuDraw
set "#s=%\e%[48;2;10;10;16m%\e%[2J"
set "#s=!#s!%\e%[38;2;255;190;60m%\e%[16;104HR A C E R"
set "#s=!#s!%\e%[38;5;244m%\e%[19;92Ha pseudo-3D arcade racer, in batch"
set "#tf=Light" & if !traffic! equ 1 set "#tf=Normal"
if !traffic! equ 2 set "#tf=Heavy"
set "#bl=--:--.--"
for %%c in (!circuit!) do if defined best_%%c (
	if !best_%%c! gtr 0 call :fmtTime !best_%%c! & set "#bl=!$time!"
)
set "#m0=Laps           !laps!"
set "#m1=Traffic        !#tf!"
set "#m2=Circuit        !circuit!"
set "#m3=Sound          !sfxVol!%%"
set "#m4=START"
for /l %%m in (0,1,4) do (
	set /a "#row=28+%%m*4"
	set "#c=%\e%[38;5;250m"
	set "#mk=  "
	if %%m equ !mSel! set "#c=%\e%[38;2;255;190;60m" & set "#mk=> "
	for %%r in (!#row!) do set "#s=!#s!!#c!%\e%[%%r;100H!#mk!!#m%%m!"
)
set "#s=!#s!%\e%[38;5;240m%\e%[52;96HBest lap on this circuit  !#bl!"
set "#s=!#s!%\e%[38;5;240m%\e%[58;84Harrows or WASD to choose, ENTER to start, ESC to quit"
set "#s=!#s!%\e%[38;5;240m%\e%[62;88Hin the race: UP accelerate, DOWN brake, LEFT and RIGHT steer"
<nul set /p "=!#s!%\e%[m"
exit /b

:lapDone
if !bestThis! equ 0 ( set /a "bestThis=lapCS"
) else if !lapCS! lss !bestThis! set /a "bestThis=lapCS"
set "flashMsg=LAP !lap!" & set "flashCS=150"
for %%c in (!circuit!) do (
	if not defined best_%%c set "best_%%c=0"
	if !best_%%c! equ 0 ( set /a "best_%%c=lapCS"
	) else if !lapCS! lss !best_%%c! set /a "best_%%c=lapCS" & set "flashMsg=RECORD^!^!"
)
set /a "lap+=1, lapCS=0"
%@playFx:?=lap%
exit /b

:countdown
for %%n in (3 2 1) do (
	<nul set /p "=%\e%[38;2;255;190;60m%\e%[56;126H%%n%\e%[m"
	%@playFx:?=click%
	%@sleep% 100
)
<nul set /p "=%\e%[38;2;120;240;140m%\e%[56;125HGO%\e%[m"
%@playFx:?=go%
%@sleep% 40
set /a "raceCS=0, lapCS=0, $frameCount=0, $totalTicks=0"
set "do.while=1"
exit /b

:results
%@playFx:?=finish%
call :fmtTime !raceCS!
set "#tot=!$time!"
set "#bl=--:--.--"
if !bestThis! gtr 0 call :fmtTime !bestThis! & set "#bl=!$time!"
set "#s=%\e%[48;2;10;10;16m%\e%[2J%\e%[38;2;255;190;60m%\e%[30;112HFINISHED%\e%[38;5;250m%\e%[38;112HTotal    !#tot!%\e%[38;5;250m%\e%[42;112HBest lap !#bl!%\e%[38;5;240m%\e%[52;106Hany key for the menu"
<nul set /p "=!#s!%\e%[m"
call :saveCfg
call :waitKey
goto :menu

:waitKey
set "pk="
%while% (
	%@poll%
	if defined anyE %endwhile%
)
exit /b

:confirmQuit
set "#s=%\e%[48;2;20;20;30m%\e%[38;2;255;220;90m%\e%[56;108HQuit the race?  Y / N"
<nul set /p "=!#s!%\e%[m"
set "#ans="
%while% (
	%@poll%
	if defined ke_89 set "#ans=y" & %endwhile%
	if defined ke_78 set "#ans=n" & %endwhile%
	if defined ke_27 set "#ans=n" & %endwhile%
)
if "!#ans!"=="y" ( call :saveCfg & goto :menu )
set "do.while=1"
exit /b

:fmtTime cs to m:ss.cc
set /a "#cs=%~1, #m=#cs/6000, #s2=(#cs/100) %% 60, #h=#cs %% 100"
set /a "#s2+=100, #h+=100"
set "$time=!#m!:!#s2:~1!.!#h:~1!"
exit /b

:saveCfg
>"racer.cfg" echo # racer settings
>>"racer.cfg" echo laps=!laps!
>>"racer.cfg" echo traffic=!traffic!
>>"racer.cfg" echo circuit=!circuit!
>>"racer.cfg" echo sfxVol=!sfxVol!
for /l %%c in (1,1,5) do if defined best_%%c >>"racer.cfg" echo best_%%c=!best_%%c!
exit /b

:Set_Font
if "%4"=="" (
	for /f "tokens=1,2 delims=x" %%a in ("%~2") do (
		if "%%b"=="" (set /a "FontSize=%~2*65536"
		) else        set /a "FontSize=%%a+%%b*65536")
	reg add "HKCU\Console\%~nx0" /v FontSize /t reg_dword /d !FontSize! /f
	reg add "HKCU\Console\%~nx0" /v FaceName /t reg_sz /d "%~1" /f
	set "m=" & if /I "%~3"=="max" set "m=/max"
	set "#conhost="
	if exist "%SystemRoot%\System32\conhost.exe" set "#conhost=%SystemRoot%\System32\conhost.exe"
	if defined #conhost (
		start "%~nx0" !m! "!#conhost!" "%ComSpec%" /c "%~f0" _
	) else start "%~nx0" !m! "%ComSpec%" /c "%~f0" _
	exit /b 1
) else ( >nul reg delete "HKCU\Console\%~nx0" /f )
goto:eof
