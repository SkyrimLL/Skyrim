Scriptname SLH_fctHairStyle Hidden

;===========================================================================
; Random hairstyles
; - Picks a random hair HeadPart from a JSON pool and applies it to an actor
; - Candidates are filtered by type (hair only), the actor's race and the
;   currently worn hair, then picked uniformly
; - Skipped when hair changes are disabled (_SLH_iUseHair) or when YPS
;   Fashion controls the hair (ypsHairControlEnabled)
;
; Pool file: SKSE/Plugins/StorageUtilData/SLHormones/Hairstyles.json
;   stringList "female" / "male"            default pools (HeadPart editor IDs)
;   stringList "<pool>_female" / "<pool>_male"  optional named pools,
;                                           falling back to the default pool
;===========================================================================

Int Function HeadPartTypeHair() Global
	Return 3
EndFunction

String Function HairstylesFile() Global
	Return "/SLHormones/Hairstyles"
EndFunction

Bool Function applyRandomHairstyle(Actor kActor, String sPool = "") Global
	If (kActor == None)
		Return False
	EndIf

	If (StorageUtil.GetIntValue(kActor, "_SLH_iUseHair") != 1)
		debugTrace(" Random hairstyle skipped - hair change disabled for " + kActor)
		Return False
	EndIf

	If (StorageUtil.GetIntValue(none, "ypsHairControlEnabled") == 1)
		debugTrace(" Random hairstyle skipped - YPS Fashion controls the hair")
		Return False
	EndIf

	HeadPart hpNew = pickRandomHairstyle(kActor, sPool)

	If (hpNew == None)
		debugTrace(" Random hairstyle skipped - no valid hairstyle found for " + kActor + " (pool: '" + sPool + "')")
		Return False
	EndIf

	kActor.ChangeHeadPart(hpNew)
	StorageUtil.SetIntValue(kActor, "_SLH_iShavedHead", 0)
	debugTrace(" Random hairstyle applied to " + kActor + ": " + hpNew.GetPartName())

	Return True
EndFunction

HeadPart Function pickRandomHairstyle(Actor kActor, String sPool = "") Global
	String sFile = HairstylesFile()

	If (!JsonUtil.JsonExists(sFile))
		debugTrace(" Hairstyles file missing: " + sFile)
		Return None
	EndIf

	String sListKey = resolvePoolKey(sFile, kActor, sPool)
	Int iCount = JsonUtil.StringListCount(sFile, sListKey)
	Race kRace = kActor.GetRace()
	HeadPart hpCurrent = getCurrentHair(kActor)

	; Reservoir sampling: uniform pick among valid candidates in a single pass
	HeadPart hpChosen = None
	Int iValid = 0
	Int i = 0
	While (i < iCount)
		HeadPart hpCandidate = HeadPart.GetHeadPart(JsonUtil.StringListGet(sFile, sListKey, i))

		If isValidHairstyle(hpCandidate, kRace, hpCurrent)
			iValid += 1
			If (Utility.RandomInt(1, iValid) == 1)
				hpChosen = hpCandidate
			EndIf
		EndIf

		i += 1
	EndWhile

	Return hpChosen
EndFunction

String Function resolvePoolKey(String sFile, Actor kActor, String sPool) Global
	String sGender = "male"
	If (kActor.GetLeveledActorBase().GetSex() == 1)
		sGender = "female"
	EndIf

	If (sPool != "")
		String sPoolKey = sPool + "_" + sGender
		If (JsonUtil.StringListCount(sFile, sPoolKey) > 0)
			Return sPoolKey
		EndIf
	EndIf

	Return sGender
EndFunction

Bool Function isValidHairstyle(HeadPart hpCandidate, Race kRace, HeadPart hpCurrent) Global
	If (hpCandidate == None) || (hpCandidate == hpCurrent)
		Return False
	EndIf

	If (hpCandidate.GetType() != HeadPartTypeHair()) || hpCandidate.IsExtraPart()
		Return False
	EndIf

	FormList kValidRaces = hpCandidate.GetValidRaces()
	Return (kValidRaces == None) || kValidRaces.HasForm(kRace as Form)
EndFunction

HeadPart Function getCurrentHair(Actor kActor) Global
	ActorBase pLeveledActorBase = kActor.GetLeveledActorBase()
	Int iNumParts = pLeveledActorBase.GetNumHeadParts()
	Int i = 0
	While (i < iNumParts)
		HeadPart hpPart = pLeveledActorBase.GetNthHeadPart(i)
		If (hpPart != None) && (hpPart.GetType() == HeadPartTypeHair())
			Return hpPart
		EndIf
		i += 1
	EndWhile

	Return None
EndFunction

Function debugTrace(String traceMsg) Global
	If (StorageUtil.GetIntValue(none, "_SLH_debugTraceON") == 1)
		Debug.Trace("[SLH_fctHairStyle]" + traceMsg)
	EndIf
EndFunction
