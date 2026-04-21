#NoEnv
#UseHook
#InstallKeybdHook
#SingleInstance, force
#Persistent

;everything I do in here is assuming that the hotkeys for invoker are q for quas, w for wex, e for exort, r for invoke, d and f are the spell buttons to cast
;I recommend using quick casting in dota 2 for these to work faster
;7/5/17 UPDATE
;Added labels to all spells so they can be called with gosub to make easy combos

;LIKE COMMENT OR SUB <3 

;create a GUI
Gui, Font, cWhite
Gui, Add, Text, x10, Cold Snap: 1 
Gui, Add, Text, x10, Tornado: 2 
Gui, Add, Text, x10, Meteor: 3 
Gui, Add, Text, x10, Deafening Blast: 4 
Gui, Add, Text, x10, Alacrity: 5 
Gui, Add, Text, x10, Sunstrike: 6 
Gui, Add, Text, x10, Forged Spirits: 7 
Gui, Add, Text, x10, EMP: 8 
Gui, Add, Text, x10, Ice Wall: 9 
Gui, Add, Text, x10, Ghost Walk: f1 


Gui, +AlwaysOnTop
Gui, Color, Black
Gui, Show, w400 h300, Spell List 
return

#IfWinActive ahk_exe dota2.exe

;creating an exit button
^0::ExitApp ;control + 0 exits the program instantly (not pause) 


~1::
coldsnap:
SendInput, qqq
Sleep, 50
SendInput, r
return


~f1::
instantInvis:
SendInput, qqw
Sleep, 50
SendInput, r
Sleep, 50
SendInput, eee
Sleep, 300
SendInput, d
return


~9::
iceWall:
SendInput, qqe
Sleep, 50
SendInput, r
return

~8::
EMP:
SendInput, www
Sleep, 50
SendInput, r
return

~2::
tornado: 
SendInput, wwq
Sleep, 50
SendInput, r
return


~5::
alacrity:
SendInput, wwe
Sleep, 50
SendInput, r
Sleep, 100
SendInput, !d
return


~4::
deafeningBlast:
SendInput, qwe
Sleep, 50
SendInput, r
return


~6::
sunstrike:
SendInput, eee
Sleep, 50
SendInput, r
return


~7::
forgedSpirits:
SendInput, eeq
Sleep, 50
SendInput, r
return


~3::
chaosMeteor:
SendInput, eew
Sleep, 50
SendInput, r
return

;COMBOS

;im using m because i can rebind a mouse key to m 
~m::
eulsSunstrike:
SendInput, b
Sleep, 50
GoSub, sunstrike
Sleep, 1000
SendInput, d
return

;same with mouse wheel up
~WheelUp::
fullCombo:
;set up emp then tornado
;click 8, then 2 to set up the spells
SendInput, d
Sleep, 400
SendInput, f
Sleep, 2200
GoSub, chaosMeteor
Sleep, 150
SendInput, d
Sleep, 1900
GoSub, deafeningBlast
Sleep, 150
SendInput, d
;invoke meteor, then deafening blast
return

#IfWinActive


