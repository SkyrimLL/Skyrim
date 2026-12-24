Scriptname SLP_TRG_BroodCave extends ObjectReference  


Event OnTriggerEnter(ObjectReference akActionRef)
	int eggsCount = SLP_GV_ChaurusEggsLastelle.GetValue() as Int

    if (akActionRef == Game.GetPlayer()) 
		; Debug.Notification("Player walking through - Eggs: " + eggsCount)
		Debug.Trace("[SLP] Brood cave - Player walking through - Eggs: " + eggsCount)

		if (eggsCount>=20) 
			EggSack01.enable()
		endif

		if (eggsCount>=40) 
			EggSack02.enable()
		endif

		if (eggsCount>=60) 
			EggSack03.enable()
		endif

		if (eggsCount>=80) 
			EggSack04.enable()
		endif

		triggerLastelleEncounter()
	EndIf
EndEvent

; Lastelle (if alive and loaded) is taken by a nearby chaurus, or by Estrus tentacles if none is around.
Function triggerLastelleEncounter()
	Actor kLastelle = LastelleActor ; fctParasites.LastelleRef as Actor

	Debug.Trace("Broodcave: Checking scene for Lastelle: ")
	Debug.Trace("Broodcave: Lastelle: " + kLastelle as Actor)

	if kLastelle.IsDead() 
		Debug.Trace("Broodcave: Lastelle is dead ")
	endif

	if (kLastelle == None) || kLastelle.IsDead() || !kLastelle.Is3DLoaded()
		Return
	endif

	if (fctParasites == None)
		Debug.Trace("[SLP] Brood cave - ERROR: fctParasites property is not filled on the trigger - aborting")
		Debug.Notification("Broodcave: fctParasites property not filled in CK")
		Return
	endif

	Debug.Trace("Broodcave: Applying pregnant belly to Lastelle")
	applyLastellePregnantBelly(kLastelle)

	if (fctParasites.SexLab.IsActorActive(kLastelle))
		Debug.Trace("Broodcave: Aborting - Lastelle is already active in SexLab: " + kLastelle as Actor)
		Return
	endif

	Debug.Trace("Broodcave: Searching for nearby chaurus...")
	Actor kChaurus = findChaurusForLastelle(kLastelle)

	if (kChaurus != None)
		Debug.Trace("[SLP] Brood cave - Lastelle and chaurus: " + kChaurus)
		Debug.Trace("Broodcave: Found nearby chaurus: " + kChaurus)
		kChaurus.EvaluatePackage()
		fctParasites.ParasiteSex(kLastelle, kChaurus)
	else
		Debug.Trace("[SLP] Brood cave - No chaurus near Lastelle - Estrus tentacles attack")
		Debug.Trace("Broodcave: No nearby chaurus found, Estrus tentacles will attack")
		; Same path as the MCM 'Force Estrus Tentacles on Lastelle' debug option
		kLastelle.SendModEvent("SLPInfectEstrusTentacles", "Force")
	endif
EndFunction

; Chaurus studs (Lastelle's, then the player's chaurus follower) take priority over any chaurus found by race
Actor Function findChaurusForLastelle(Actor kLastelle)
	Actor kChaurus = getStudFromAlias(ChaurusStudLastelleAlias, kLastelle)

	if (kChaurus == None)
		kChaurus = getStudFromAlias(ChaurusFollowerAlias, kLastelle)
	endif

	if (kChaurus == None)
		kChaurus = findNearbyChaurus(kLastelle)
	endif

	Return kChaurus
EndFunction

; Stud aliases are parked on DummyMudcrabRef when unused, and stud races may not be detected by checkIfChaurus
Actor Function getStudFromAlias(ReferenceAlias kStudAlias, Actor kLastelle)
	if (kStudAlias == None)
		Return None
	endif

	Actor kStud = kStudAlias.GetReference() as Actor

	if (kStud == None) || (kStud as ObjectReference == DummyMudcrabRef)
		Debug.Trace("[SLP] Brood cave - Stud alias " + kStudAlias + " is empty")
		Return None
	endif

	if isAvailablePartner(kStud, kLastelle)
		Return kStud
	endif

	Return None
EndFunction

Actor Function findNearbyChaurus(Actor kCenter)
	Actor[] kNearbyActors = MiscUtil.ScanCellNPCs(kCenter as ObjectReference, ChaurusSearchRadius)
	Int iIndex = 0

	Debug.Trace("[SLP] Brood cave - Actors scanned near Lastelle: " + kNearbyActors.Length)

	while (iIndex < kNearbyActors.Length)
		Actor kCandidate = kNearbyActors[iIndex]

		if (kCandidate != None) && (kCandidate != kCenter) && fctParasites.fctUtils.checkIfChaurus(kCandidate) && isAvailablePartner(kCandidate, kCenter)
			Return kCandidate
		endif

		iIndex += 1
	endwhile

	Return None
EndFunction

Bool Function isAvailablePartner(Actor kChaurus, Actor kLastelle)
	if kChaurus.IsDead() || !kChaurus.Is3DLoaded()
		Debug.Trace("[SLP] Brood cave - Chaurus " + kChaurus + " is dead or not loaded")
		Return False
	endif

	Float fDistance = kChaurus.GetDistance(kLastelle)
	if (fDistance > ChaurusSearchRadius)
		Debug.Trace("[SLP] Brood cave - Chaurus " + kChaurus + " too far from Lastelle: " + fDistance)
		Return False
	endif

	Int iValidation = fctParasites.SexLab.ValidateActor(kChaurus)
	if (iValidation <= 0)
		Debug.Trace("[SLP] Brood cave - Chaurus " + kChaurus + " rejected by SexLab.ValidateActor: " + iValidation)
		Return False
	endif

	Return True
EndFunction

; Own keyed layer ("SLP_LastelleBrood") so it stacks with, and is not cleared by, other parasite belly changes
Function applyLastellePregnantBelly(Actor kLastelle)
	fctParasites.fctUtils.ApplyBodyChange(kLastelle, "LastelleBrood", "Belly", LastelleBellyScale, LastelleBellyScale)
EndFunction

SLP_fcts_parasites Property fctParasites  Auto
Float Property ChaurusSearchRadius = 2000.0 Auto
Float Property LastelleBellyScale = 2.0 Auto

ReferenceAlias Property ChaurusStudLastelleAlias  Auto
ReferenceAlias Property ChaurusFollowerAlias  Auto
ObjectReference Property DummyMudcrabRef  Auto

GlobalVariable Property SLP_GV_ChaurusEggsLastelle  Auto  

ObjectReference Property EggSack01 Auto
ObjectReference Property EggSack02 Auto
ObjectReference Property EggSack03 Auto
ObjectReference Property EggSack04 Auto

Actor Property LastelleActor Auto
