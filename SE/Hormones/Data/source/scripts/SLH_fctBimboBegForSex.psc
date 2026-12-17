Scriptname SLH_fctBimboBegForSex Hidden

;===========================================================================
; Bimbo compulsion - Beg for sex
; Owns the 'Beg for sex' dialogue switch (_SLH_GV_hornyBegON) while bimbo
; compulsions are enabled and the player is an active bimbo:
; - Compulsions ON : begging is disabled by default, and only unlocked for a
;                    short window when a BIMBO_COMPULSION_BEGFORSEX thought
;                    is triggered (see SLH_fctUtil.bimboRandomThoughts), and
;                    locked again after sleep
; - Compulsions OFF or player no longer a bimbo: the MCM choice is restored
;
; State (StorageUtil on none):
;   _SLH_iBegForSexUserPref     Int    MCM choice, saved while compulsions own the switch
;   _SLH_fBimboBegForSexUntil   Float  game time when the compulsion window closes
;===========================================================================

String Function userPrefKey() Global
	Return "_SLH_iBegForSexUserPref"
EndFunction

String Function windowEndKey() Global
	Return "_SLH_fBimboBegForSexUntil"
EndFunction

Float Function windowHours() Global
	Return 2.0
EndFunction

; _SLH_GV_hornyBegON, looked up from the plugin so no property fill is needed
GlobalVariable Function getBegForSexGlobal() Global
	Return Game.GetFormFromFile(0x00024469, "SexLab_Hormones.esp") as GlobalVariable
EndFunction

Bool Function isCompulsionInControl() Global
	Return SLH_fctUtil.isBimboCompulsionEnabled() && (StorageUtil.GetIntValue(Game.GetPlayer(), "_SLH_iBimbo") == 1)
EndFunction

Bool Function isBegForSexEnabled() Global
	GlobalVariable kBegON = getBegForSexGlobal()
	Return kBegON && (kBegON.GetValueInt() == 1)
EndFunction

;---------------------------------------------------------------------------
; MCM - the player's choice, saved separately while compulsions control it.
;---------------------------------------------------------------------------
Bool Function getUserPreference() Global
	If StorageUtil.HasIntValue(none, userPrefKey())
		Return StorageUtil.GetIntValue(none, userPrefKey()) == 1
	EndIf

	Return isBegForSexEnabled()
EndFunction

Function setUserPreference(Bool bEnabled) Global
	refresh()
	If isCompulsionInControl()
		StorageUtil.SetIntValue(none, userPrefKey(), bEnabled as Int)
		Return
	EndIf

	setBegForSex(bEnabled)
EndFunction

; Call whenever the bimbo compulsions option changes
Function onCompulsionsToggled(Bool bEnabled) Global
	If bEnabled && isCompulsionInControl()
		takeControl()
	Else
		releaseControl()
	EndIf
EndFunction

;---------------------------------------------------------------------------
; Compulsion - unlock begging for a short window. Returns True if unlocked.
;---------------------------------------------------------------------------
Bool Function openWindow() Global
	If !isCompulsionInControl() || !getBegForSexGlobal()
		Return False
	EndIf

	refresh()
	StorageUtil.SetFloatValue(none, windowEndKey(), Utility.GetCurrentGameTime() + (windowHours() / 24.0))
	setBegForSex(True)
	Return True
EndFunction

Bool Function isWindowOpen() Global
	Return Utility.GetCurrentGameTime() < StorageUtil.GetFloatValue(none, windowEndKey(), 0.0)
EndFunction

; Ends the compulsion early (e.g. after sleep). The MCM choice is left untouched.
Function closeWindow() Global
	If !isCompulsionInControl()
		Return
	EndIf

	StorageUtil.UnsetFloatValue(none, windowEndKey())
	setBegForSex(False)
EndFunction

; Periodic sync (main update loop): closes expired windows and takes control
; when the player becomes a bimbo. Also restores preferences on existing saves.
Function refresh() Global
	If !isCompulsionInControl()
		releaseControl()
		Return
	EndIf

	If !StorageUtil.HasIntValue(none, userPrefKey())
		takeControl()
		Return
	EndIf

	If isWindowOpen()
		Return
	EndIf

	StorageUtil.UnsetFloatValue(none, windowEndKey())
	setBegForSex(False)
EndFunction

;---------------------------------------------------------------------------
; Internals
;---------------------------------------------------------------------------
Function takeControl() Global
	GlobalVariable kBegON = getBegForSexGlobal()
	If !kBegON
		Return
	EndIf

	If !StorageUtil.HasIntValue(none, userPrefKey())
		StorageUtil.SetIntValue(none, userPrefKey(), kBegON.GetValueInt())
	EndIf
	StorageUtil.UnsetFloatValue(none, windowEndKey())
	kBegON.SetValueInt(0)
EndFunction

Function releaseControl() Global
	StorageUtil.UnsetFloatValue(none, windowEndKey())
	If !StorageUtil.HasIntValue(none, userPrefKey())
		Return
	EndIf

	setBegForSex(StorageUtil.GetIntValue(none, userPrefKey()) == 1)
	StorageUtil.UnsetIntValue(none, userPrefKey())
EndFunction

Function setBegForSex(Bool bEnabled) Global
	GlobalVariable kBegON = getBegForSexGlobal()
	If kBegON && (kBegON.GetValueInt() != (bEnabled as Int))
		kBegON.SetValueInt(bEnabled as Int)
	EndIf
EndFunction
