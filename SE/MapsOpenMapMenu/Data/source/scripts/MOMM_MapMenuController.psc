Scriptname MOMM_MapMenuController extends ReferenceAlias
{Opens the map menu while temporarily lifting any registered menu-restriction
mods' checks, then restores them once the map menu closes.

Attach this script to a ReferenceAlias filled with the player in a
"Start Game Enabled" quest. To support an additional restriction mod, add a
Quest running a script that extends MOMM_MenuRestrictionBypass to the
Bypasses[] property - this script never needs to change.}

Import UI

MOMM_MenuRestrictionBypass[] Property Bypasses Auto

Event OnInit()
	RegisterForMenu("MapMenu")
EndEvent

Event OnPlayerLoadGame()
	; Menu registrations do not persist across game loads, so refresh them.
	RegisterForMenu("MapMenu")
EndEvent

Event OnMenuClose(String MenuName)
	If MenuName == "MapMenu"
		DisableBypasses()
	EndIf
EndEvent

; Callers (e.g. an activator) should call this instead of invoking the map
; menu directly, so every registered bypass gets a chance to lift its mod's
; restriction first.
Function RequestOpenMapMenu()
	EnableBypasses()
	InvokeString("HUD Menu", "_global.skse.OpenMenu", "MapMenu")
EndFunction

Function EnableBypasses()
	Int i = 0
	While i < Bypasses.Length
		If Bypasses[i]
			Bypasses[i].EnableBypass()
		EndIf
		i += 1
	EndWhile
EndFunction

Function DisableBypasses()
	Int i = 0
	While i < Bypasses.Length
		If Bypasses[i]
			Bypasses[i].DisableBypass()
		EndIf
		i += 1
	EndWhile
EndFunction
