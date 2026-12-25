Scriptname SLH_fctBodyChangePacing Hidden

; Paces hormonal body changes on elapsed game time. Sleep, sex and the daily check all draw from the
; same budget, so the body progresses by at most one full step per in-game day no matter how many
; events trigger an update. A trigger receives the fraction of a step matching the time elapsed since
; the previous applied step.

Float Function getFullStepDays() global
	Return 1.0
EndFunction

; Steps smaller than this fraction are skipped and their time keeps accumulating for the next trigger
Float Function getMinStepScale() global
	Return 0.02
EndFunction

Float Function getStepScale(Actor kActor, Float fNow) global
	If !StorageUtil.HasFloatValue(kActor, "_SLH_fLastHormonalStepDate")
		Return 1.0
	EndIf

	Float fElapsedDays = fNow - StorageUtil.GetFloatValue(kActor, "_SLH_fLastHormonalStepDate")
	If (fElapsedDays < 0.0)
		; Game time moved backwards (console / external change) - restart the clock
		markStep(kActor, fNow)
		Return 0.0
	EndIf

	Float fScale = fElapsedDays / getFullStepDays()
	If (fScale > 1.0)
		Return 1.0
	EndIf
	Return fScale
EndFunction

Bool Function isStepDue(Float fStepScale) global
	Return (fStepScale >= getMinStepScale())
EndFunction

Function markStep(Actor kActor, Float fNow) global
	StorageUtil.SetFloatValue(kActor, "_SLH_fLastHormonalStepDate", fNow)
EndFunction
