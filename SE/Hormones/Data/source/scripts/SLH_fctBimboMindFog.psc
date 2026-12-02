Scriptname SLH_fctBimboMindFog Hidden

;===========================================================================
; Bimbo Glow - Mind fog (pink brain fog)
; - Gradually drains every skill except Speechcraft, every game hour
; - Higher bimbo intensity = faster drain
; - Sex clears the fog and restores skills to their unmodified levels
; - Orgasm postpones the drain until the start of the next game day
;
; The drain reaches its maximum after (24 / sexPerDay) fogged hours, where
; sexPerDay scales from 1 (lowest bimbo intensity) to the configured
; maximum (highest bimbo intensity).
;
; Config (StorageUtil on none):
;   _SLH_iBimboMindFogON            Int   (default 1)
;   _SLH_fBimboMindFogMaxDrain      Float (default 50.0, % of base skill)
;   _SLH_iBimboMindFogSexPerDayMax  Int   (default 3)
;===========================================================================

String Function ConfigEnabledKey() Global
	Return "_SLH_iBimboMindFogON"
EndFunction

String Function ConfigMaxDrainKey() Global
	Return "_SLH_fBimboMindFogMaxDrain"
EndFunction

String Function ConfigSexPerDayMaxKey() Global
	Return "_SLH_iBimboMindFogSexPerDayMax"
EndFunction

Bool Function isEnabled() Global
	Return StorageUtil.GetIntValue(none, ConfigEnabledKey(), 1) == 1
EndFunction

Float Function getMaxDrainPercent() Global
	Return StorageUtil.GetFloatValue(none, ConfigMaxDrainKey(), 50.0)
EndFunction

Int Function getSexPerDayMax() Global
	Return StorageUtil.GetIntValue(none, ConfigSexPerDayMaxKey(), 3)
EndFunction

String[] Function getAffectedSkills() Global
	String[] skills = new String[17]
	skills[0] = "OneHanded"
	skills[1] = "TwoHanded"
	skills[2] = "Marksman"
	skills[3] = "Block"
	skills[4] = "Smithing"
	skills[5] = "HeavyArmor"
	skills[6] = "LightArmor"
	skills[7] = "Pickpocket"
	skills[8] = "Lockpicking"
	skills[9] = "Sneak"
	skills[10] = "Alchemy"
	skills[11] = "Alteration"
	skills[12] = "Conjuration"
	skills[13] = "Destruction"
	skills[14] = "Illusion"
	skills[15] = "Restoration"
	skills[16] = "Enchanting"
	Return skills
EndFunction

;===========================================================================
; Hourly tick. Safe to call frequently: it only acts once a full game hour
; has elapsed since the previous tick (and catches up after sleep/wait).
; fBimboIntensity: 0.0 (start of the Bimbo Glow) to 1.0 (fully transformed)
;===========================================================================
Function updateFog(Actor kActor, Float fBimboIntensity) Global
	If !kActor
		Return
	EndIf

	Float fNow = Utility.GetCurrentGameTime()
	Float fLastUpdate = StorageUtil.GetFloatValue(kActor, "_SLH_fBimboFogLastUpdate", -1.0)

	If fLastUpdate < 0.0
		StorageUtil.SetFloatValue(kActor, "_SLH_fBimboFogLastUpdate", fNow)
		Return
	EndIf

	If ((fNow - fLastUpdate) * 24.0) < 1.0
		Return
	EndIf

	StorageUtil.SetFloatValue(kActor, "_SLH_fBimboFogLastUpdate", fNow)

	If !isEnabled()
		clearFog(kActor, False)
		Return
	EndIf

	; Only hours spent outside of the orgasm grace period count toward the fog
	Float fFogStart = fLastUpdate
	Float fGraceUntil = StorageUtil.GetFloatValue(kActor, "_SLH_fBimboFogGraceUntil", 0.0)
	If fGraceUntil > fFogStart
		fFogStart = fGraceUntil
	EndIf

	If fNow <= fFogStart
		Return
	EndIf

	Float fFogHours = StorageUtil.GetFloatValue(kActor, "_SLH_fBimboFogHours") + (fNow - fFogStart) * 24.0
	StorageUtil.SetFloatValue(kActor, "_SLH_fBimboFogHours", fFogHours)

	Float fMaxDrain = clampFloat(getMaxDrainPercent() / 100.0, 0.0, 1.0)
	Float fDrain = fMaxDrain * fFogHours / getHoursToMaxFog(fBimboIntensity)
	If fDrain > fMaxDrain
		fDrain = fMaxDrain
	EndIf

	applyDrain(kActor, fDrain)
	notifyFogProgress(kActor, fDrain, fMaxDrain)

	debugTrace(" Mind fog update - intensity: " + fBimboIntensity + " - fog hours: " + fFogHours + " - drain: " + fDrain)
EndFunction

; Sex: restore skills to their unmodified levels and restart the fog
Function clearFog(Actor kActor, Bool bNotify = True) Global
	If !kActor
		Return
	EndIf

	Bool bWasFogged = StorageUtil.GetIntValue(kActor, "_SLH_iBimboFogStage") > 0

	applyDrain(kActor, 0.0)
	StorageUtil.SetFloatValue(kActor, "_SLH_fBimboFogHours", 0.0)
	StorageUtil.SetIntValue(kActor, "_SLH_iBimboFogStage", 0)
	StorageUtil.SetFloatValue(kActor, "_SLH_fBimboFogLastUpdate", Utility.GetCurrentGameTime())

	If bWasFogged && bNotify
		showThought(kActor, "My head feels all clear and sparkly again! *giggle*", "The pink fog lifts from your mind. Your thoughts feel clear again.")
	EndIf
EndFunction

; Orgasm: no drain until the start of the next game day
Function postponeFog(Actor kActor) Global
	If !kActor || !isEnabled()
		Return
	EndIf

	Float fNextDay = Math.Floor(Utility.GetCurrentGameTime()) + 1.0
	If StorageUtil.GetFloatValue(kActor, "_SLH_fBimboFogGraceUntil", 0.0) >= fNextDay
		Return
	EndIf

	StorageUtil.SetFloatValue(kActor, "_SLH_fBimboFogGraceUntil", fNextDay)
	showThought(kActor, "Mmm... that glow will keep my head nice and clear all day.", "The afterglow of your orgasm keeps the pink fog at bay until tomorrow.")
EndFunction

; Bimbo Glow removed: restore skills and forget all fog state
Function resetFog(Actor kActor) Global
	If !kActor
		Return
	EndIf

	clearFog(kActor, False)
	StorageUtil.UnsetFloatValue(kActor, "_SLH_fBimboFogLastUpdate")
	StorageUtil.UnsetFloatValue(kActor, "_SLH_fBimboFogGraceUntil")
	StorageUtil.UnsetFloatValue(kActor, "_SLH_fBimboFogHours")
	StorageUtil.UnsetIntValue(kActor, "_SLH_iBimboFogStage")
EndFunction

;===========================================================================
; Internals
;===========================================================================
Float Function getHoursToMaxFog(Float fBimboIntensity) Global
	Float fSexPerDayMax = getSexPerDayMax() as Float
	If fSexPerDayMax < 1.0
		fSexPerDayMax = 1.0
	EndIf

	Float fSexPerDay = 1.0 + (fSexPerDayMax - 1.0) * clampFloat(fBimboIntensity, 0.0, 1.0)
	Return 24.0 / fSexPerDay
EndFunction

; Sets each skill penalty to fDrain (fraction of the base skill), using
; tracked modifiers so the exact amount can always be given back.
Function applyDrain(Actor kActor, Float fDrain) Global
	String[] skills = getAffectedSkills()
	Int i = 0
	While i < skills.Length
		String sKey = "_SLH_fBimboFogDrain_" + skills[i]
		Float fApplied = StorageUtil.GetFloatValue(kActor, sKey)
		Float fTarget = Math.Floor(kActor.GetBaseActorValue(skills[i]) * fDrain) as Float
		Float fDelta = fTarget - fApplied

		If fDelta != 0.0
			kActor.ModActorValue(skills[i], -fDelta)
			StorageUtil.SetFloatValue(kActor, sKey, fTarget)
		EndIf

		i += 1
	EndWhile
EndFunction

Function notifyFogProgress(Actor kActor, Float fDrain, Float fMaxDrain) Global
	Int iStage = 0
	If fMaxDrain > 0.0 && fDrain > 0.0
		Float fRatio = fDrain / fMaxDrain
		If fRatio >= 1.0
			iStage = 4
		ElseIf fRatio >= 0.66
			iStage = 3
		ElseIf fRatio >= 0.33
			iStage = 2
		Else
			iStage = 1
		EndIf
	EndIf

	If iStage <= StorageUtil.GetIntValue(kActor, "_SLH_iBimboFogStage")
		Return
	EndIf

	StorageUtil.SetIntValue(kActor, "_SLH_iBimboFogStage", iStage)

	If iStage == 1
		showThought(kActor, "Hmm... what was I doing again? *giggle*", "A faint pink haze creeps in at the edge of your thoughts.")
	ElseIf iStage == 2
		showThought(kActor, "Thinking is like, sooo hard right now... everything is all pink and fuzzy.", "A pink fog settles over your mind, making it hard to focus.")
	ElseIf iStage == 3
		showThought(kActor, "My head is full of pink fluff... I need a cock to clear it up.", "Thick pink fog clouds your mind. Your skills slip away like a forgotten dream.")
	Else
		showThought(kActor, "Like... um... what's a sword even for? *giggle*", "Your mind is drowning in a pink fog. Only sex can clear it now.")
	EndIf
EndFunction

; First person thought chance follows the bimbo hormone, like other bimbo messages
Function showThought(Actor kActor, String sFirstPerson, String sThirdPerson) Global
	If Utility.RandomInt(0, 100) <= (StorageUtil.GetFloatValue(kActor, "_SLH_fHormoneBimbo") as Int)
		Debug.Notification(sFirstPerson)
	Else
		Debug.Notification(sThirdPerson)
	EndIf
EndFunction

Float Function clampFloat(Float fValue, Float fMin, Float fMax) Global
	If fValue < fMin
		Return fMin
	ElseIf fValue > fMax
		Return fMax
	EndIf
	Return fValue
EndFunction

Function debugTrace(String traceMsg) Global
	If StorageUtil.GetIntValue(none, "_SLH_debugTraceON") == 1
		Debug.Trace("[SLH_fctBimboMindFog]" + traceMsg)
	EndIf
EndFunction
