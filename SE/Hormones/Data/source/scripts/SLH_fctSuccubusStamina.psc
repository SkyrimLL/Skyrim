Scriptname SLH_fctSuccubusStamina Hidden
{Succubus stamina rules - arousal lowers max stamina, sex restores stamina, orgasm restores full stamina and clears arousal.
Stateless global functions - the arousal framework is passed in by the caller.}

; Max stamina lost at 100 arousal, as a ratio of base stamina
Float Function arousalPenaltyRatio() Global
	Return 0.5
EndFunction

; Stamina restored per sex partner at the end of a scene, as a ratio of max stamina
Float Function sexRestoreRatio() Global
	Return 0.25
EndFunction

String Function penaltyKey() Global
	Return "_SLH_fSuccubusStaminaPenalty"
EndFunction

Bool Function isActive(Actor kActor) Global
	Return kActor && (StorageUtil.GetIntValue(kActor, "_SLH_isSuccubus") == 1)
EndFunction

; Keeps the max stamina penalty in sync with current arousal.
; The applied penalty is tracked so it can be adjusted or fully removed (e.g. when the corruption is cured).
Function updateArousalPenalty(Actor kActor, slaFrameworkScr sla) Global
	if !kActor
		Return
	EndIf

	Float fTarget = 0.0
	if isActive(kActor) && sla
		Float fArousal = sla.GetActorArousal(kActor) as Float
		if (fArousal < 0.0)
			fArousal = 0.0
		elseif (fArousal > 100.0)
			fArousal = 100.0
		EndIf
		fTarget = Math.Floor(kActor.GetBaseActorValue("Stamina") * arousalPenaltyRatio() * fArousal / 100.0) as Float
	EndIf

	Float fApplied = StorageUtil.GetFloatValue(kActor, penaltyKey())
	if (fTarget != fApplied)
		kActor.ModActorValue("Stamina", fApplied - fTarget)
		StorageUtil.SetFloatValue(kActor, penaltyKey(), fTarget)
	EndIf
EndFunction

Function onSexEnd(Actor kActor, Int iPartners, slaFrameworkScr sla) Global
	if !isActive(kActor)
		Return
	EndIf

	if (iPartners < 1)
		iPartners = 1
	EndIf

	updateArousalPenalty(kActor, sla)
	kActor.RestoreActorValue("Stamina", kActor.GetActorValueMax("Stamina") * sexRestoreRatio() * (iPartners as Float))
EndFunction

Function onOrgasm(Actor kActor, slaFrameworkScr sla) Global
	if !isActive(kActor)
		Return
	EndIf

	if sla
		sla.SetActorExposure(kActor, 0)
		sla.UpdateActorOrgasmDate(kActor)
	EndIf

	updateArousalPenalty(kActor, sla)
	kActor.RestoreActorValue("Stamina", kActor.GetActorValueMax("Stamina"))
EndFunction
