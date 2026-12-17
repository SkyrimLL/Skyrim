Scriptname SLP_fcts_parasiteFaceHugger extends Quest  

zadLibs Property libs Auto

SLP_fcts_utils Property fctUtils  Auto
SLP_fcts_parasites_devious Property fctDevious  Auto

Quest Property KynesBlessingQuest  Auto 
Quest Property QueenOfChaurusQuest  Auto 

Keyword Property _SLP_ParasiteFaceHugger  Auto  
Keyword Property _SLP_ParasiteFaceHuggerGag  Auto  

GlobalVariable Property _SLP_GV_numInfections  Auto 
GlobalVariable Property _SLP_GV_numFaceHuggerInfections  Auto 

Armor Property SLP_harnessFaceHuggerRendered Auto         ; Internal Device
Armor Property SLP_harnessFaceHuggerInventory Auto        	       ; Inventory Device
Armor Property SLP_harnessFaceHuggerGagRendered Auto         ; Internal Device
Armor Property SLP_harnessFaceHuggerGagInventory Auto        	       ; Inventory Device

ReferenceAlias Property FaceHuggerInfectedAlias  Auto  
ObjectReference Property DummyAlias  Auto  

Sound Property CritterFX  Auto
Sound Property WetFX  Auto

;------------------------------------------------------------------------------
Armor Function getParasiteByString(String deviousKeyword = ""  )
	Armor thisArmor = None

	if (deviousKeyword == "FaceHugger" ) 
		thisArmor = SLP_harnessFaceHuggerInventory

	Elseif (deviousKeyword == "FaceHuggerGag" ) 
		thisArmor = SLP_harnessFaceHuggerGagInventory

	EndIf

	return thisArmor
EndFunction

Armor Function getParasiteRenderedByString(String deviousKeyword = ""  )
	Armor thisArmor = None

	if (deviousKeyword == "FaceHugger" ) 
		thisArmor = SLP_harnessFaceHuggerRendered

	Elseif (deviousKeyword == "FaceHuggerGag" ) 
		thisArmor = SLP_harnessFaceHuggerGagRendered

	EndIf

	return thisArmor
EndFunction

Keyword Function getDeviousKeywordByString(String deviousKeyword = ""  )
	Keyword thisKeyword = None
 
	if (deviousKeyword == "FaceHugger" )  
		thisKeyword = _SLP_ParasiteFaceHugger
		
	elseif (deviousKeyword == "FaceHuggerGag" )  
		thisKeyword = _SLP_ParasiteFaceHuggerGag
		
	else
		thisKeyword = fctDevious.getDeviousDeviceKeywordByString( deviousKeyword  )
	endIf

	return thisKeyword
EndFunction

Bool Function infectFaceHugger( Actor kActor  )
 	Actor PlayerActor = Game.GetPlayer()

 	; Setting toggle back to 0 in case equip fails - the 'apply' function sets it to 1 if it succeeds
	; StorageUtil.SetIntValue(kActor, "_SLP_toggleFaceHugger", 0 )

  	if (kActor == None)
  		kActor = PlayerActor
  	endIf
 
	If (StorageUtil.GetFloatValue(PlayerActor, "_SLP_chanceFaceHugger" )==0.0)
		Debug.Trace("[SLP]	Parasite disabled - Aborting")
		Return False
	Endif

	If (fctDevious.ActorHasKeywordByString( kActor, "Belt"  )) || (fctDevious.ActorHasKeywordByString( kActor, "Harness"  ))
		Debug.Trace("[SLP]	Already wearing a belt - Aborting")
		Return False
	Endif

	If (!fctUtils.isFemale( kActor))
		Debug.Trace("[SLP]	Actor is not female - Aborting")
		Return False
	Endif

	equipParasiteNPCByString (kActor, "FaceHugger")

	Return true ; Return applyFaceHugger( kActor  )
EndFunction

Bool Function applyFaceHugger( Actor kActor  )
 	Actor PlayerActor = Game.GetPlayer()

	If (kActor == PlayerActor)
		FaceHuggerInfectedAlias.ForceRefTo(PlayerActor)
	endIf

	If !StorageUtil.HasIntValue(kActor, "_SLP_iFaceHuggerInfections")
			StorageUtil.SetIntValue(kActor, "_SLP_iFaceHuggerInfections",  0)
	EndIf

	StorageUtil.SetIntValue(kActor, "_SLP_toggleFaceHugger", 1 )
	StorageUtil.SetIntValue(kActor, "_SLP_iFaceHuggerDate", Game.QueryStat("Days Passed"))
	SLP_fcts_flares.HoldUntilTomorrow(kActor, "FaceHugger")
	StorageUtil.SetIntValue(kActor, "_SLP_iInfections",  StorageUtil.GetIntValue(kActor, "_SLP_iInfections") + 1)
	StorageUtil.SetIntValue(kActor, "_SLP_iFaceHuggerInfections",  StorageUtil.GetIntValue(kActor, "_SLP_iFaceHuggerInfections") + 1)

	If (kActor == PlayerActor)
		_SLP_GV_numInfections.SetValue(StorageUtil.GetIntValue(kActor, "_SLP_iInfections"))
		_SLP_GV_numFaceHuggerInfections.SetValue(StorageUtil.GetIntValue(kActor, "_SLP_iFaceHuggerInfections"))
	endIf

	Sound.SetInstanceVolume(WetFX.Play(PlayerActor), 1.0)
	Utility.Wait(1.0)
	Sound.SetInstanceVolume(CritterFX.Play(PlayerActor), 1.0)
	Utility.Wait(1.0)
 
	SendModEvent("SLPFaceHuggerInfection")

	if (!KynesBlessingQuest.GetStageDone(20)) && (kActor == PlayerActor)
		KynesBlessingQuest.SetStage(20)
	endif
	
	Return True
EndFunction

Int Property FACE_HUGGER_GROWTH_DAYS = 5 AutoReadOnly

; Belly fills linearly with the days since the last expulsion, up to the configured max.
; The belly layer is shared by the critter and the gag critter.
Function applyFaceHuggerBelly( Actor kActor )
	Float fBellyMax = StorageUtil.GetFloatValue(Game.GetPlayer(), "_SLP_bellyMaxFaceHugger" )
	Int iParasiteDuration = Game.QueryStat("Days Passed") - StorageUtil.GetIntValue(kActor, "_SLP_iFaceHuggerDate")

	fctUtils.ApplyBodyChange( kActor, "FaceHugger", "Belly", fctUtils.GetLinearNodeScale(fBellyMax, ((iParasiteDuration + 1) as Float) / (FACE_HUGGER_GROWTH_DAYS as Float)), fBellyMax )
EndFunction

Function clearFaceHuggerBelly( Actor kActor )
	fctUtils.ClearBodyChange( kActor, "FaceHugger", "Belly" )
EndFunction

Function cureFaceHugger( Actor kActor, Bool bHarvestParasite = False   )
 	Actor PlayerActor = Game.GetPlayer()
 
  	if (kActor == None)
  		kActor = PlayerActor
  	endIf
 
	If (isInfectedByString( kActor,  "FaceHugger" ))
		StorageUtil.SetIntValue(kActor, "_SLP_toggleFaceHugger", 0 )
		clearParasiteNPCByString (kActor, "FaceHugger")
		If !(isInfectedByString( kActor,  "FaceHuggerGag" ))
			clearFaceHuggerBelly( kActor )
		EndIf

		If (bHarvestParasite)
			PlayerActor.AddItem(SLP_harnessFaceHuggerInventory,1)
		Endif

		If (kActor == PlayerActor) && !(isInfectedByString( kActor,  "FaceHuggerGag" ))
			FaceHuggerInfectedAlias.ForceRefTo(DummyAlias)
		endIf

	Else
		; Reset variables if called after device is removed
		StorageUtil.SetIntValue(kActor, "_SLP_toggleFaceHugger", 0)
	EndIf
EndFunction

;------------------------------------------------------------------------------
Bool Function infectFaceHuggerGag( Actor kActor  )
 	Actor PlayerActor = Game.GetPlayer()

 	; Setting toggle back to 0 in case equip fails - the 'apply' function sets it to 1 if it succeeds
	; StorageUtil.SetIntValue(kActor, "_SLP_toggleFaceHuggerGag", 0 )

  	if (kActor == None)
  		kActor = PlayerActor
  	endIf
 
	If (StorageUtil.GetFloatValue(PlayerActor, "_SLP_chanceFaceHuggerGag" )==0.0)
		Debug.Trace("[SLP]	Parasite disabled - Aborting")
		Return False
	Endif

	If (isInfectedByString( kActor,  "FaceHuggerGag" ))
		Debug.Trace("[SLP]	Already infected - Aborting")
		Return False
	Endif

	If (fctDevious.ActorHasKeywordByString( kActor, "Gag"  ))
		Debug.Trace("[SLP]	Already wearing a gag - Aborting")
		Return False
	Endif

	equipParasiteNPCByString (kActor, "FaceHuggerGag")

	Return  applyFaceHuggerGag( kActor )
EndFunction

Bool Function applyFaceHuggerGag( Actor kActor  )
 	Actor PlayerActor = Game.GetPlayer()

	If (kActor == PlayerActor)
		FaceHuggerInfectedAlias.ForceRefTo(PlayerActor)
	endIf

	If !StorageUtil.HasIntValue(kActor, "_SLP_iFaceHuggerInfections")
			StorageUtil.SetIntValue(kActor, "_SLP_iFaceHuggerInfections",  0)
	EndIf

	StorageUtil.SetIntValue(kActor, "_SLP_toggleFaceHuggerGag", 1 )
	StorageUtil.SetIntValue(kActor, "_SLP_iFaceHuggerGagDate", Game.QueryStat("Days Passed"))
	SLP_fcts_flares.HoldUntilTomorrow(kActor, "FaceHuggerGag")
	StorageUtil.SetIntValue(kActor, "_SLP_iInfections",  StorageUtil.GetIntValue(kActor, "_SLP_iInfections") + 1)
	StorageUtil.SetIntValue(kActor, "_SLP_iFaceHuggerGagInfections",  StorageUtil.GetIntValue(kActor, "_SLP_iFaceHuggerGagInfections") + 1)

	If (kActor == PlayerActor)
		_SLP_GV_numInfections.SetValue(StorageUtil.GetIntValue(kActor, "_SLP_iInfections"))
		_SLP_GV_numFaceHuggerInfections.SetValue(StorageUtil.GetIntValue(kActor, "_SLP_iFaceHuggerGagInfections"))
	endIf

	Sound.SetInstanceVolume(WetFX.Play(PlayerActor), 1.0)
	Utility.Wait(1.0)
	Sound.SetInstanceVolume(CritterFX.Play(PlayerActor), 1.0)
	Utility.Wait(1.0)
 
	SendModEvent("SLPFaceHuggerGagInfection")

	if (!KynesBlessingQuest.GetStageDone(20)) && (kActor == PlayerActor)
		KynesBlessingQuest.SetStage(20)
	endif
	
	Return True
EndFunction

Function cureFaceHuggerGag( Actor kActor, Bool bHarvestParasite = False   )
 	Actor PlayerActor = Game.GetPlayer()
 
  	if (kActor == None)
  		kActor = PlayerActor
  	endIf
  	
	If (isInfectedByString( kActor,  "FaceHuggerGag" ))
		StorageUtil.SetIntValue(kActor, "_SLP_toggleFaceHuggerGag", 0 )
		clearParasiteNPCByString (kActor, "FaceHuggerGag")
		If !(isInfectedByString( kActor,  "FaceHugger" ))
			clearFaceHuggerBelly( kActor )
		EndIf

		If (bHarvestParasite)
			PlayerActor.AddItem(SLP_harnessFaceHuggerGagInventory,1)
		Endif

		If (kActor == PlayerActor) && !(isInfectedByString( kActor,  "FaceHugger" ))
			FaceHuggerInfectedAlias.ForceRefTo(DummyAlias)
		endIf


	Else
		; Reset variables if called after device is removed
		StorageUtil.SetIntValue(kActor, "_SLP_toggleFaceHuggerGag", 0)
	EndIf
EndFunction

Function refreshParasite(Actor kActor, String sParasite)

	If (sParasite == "FaceHugger")
		If (isInfectedByString( kActor,  "FaceHugger" ))  
			StorageUtil.SetIntValue(kActor, "_SLP_toggleFaceHugger", 1)
			equipParasiteNPCByString (kActor, "FaceHugger")

		Else
			StorageUtil.SetIntValue(kActor, "_SLP_toggleFaceHugger", 0)
			clearParasiteNPCByString (kActor, "FaceHugger")
		Endif

	ElseIf (sParasite == "FaceHuggerGag")
		If (isInfectedByString( kActor,  "FaceHuggerGag" ))  
			StorageUtil.SetIntValue(kActor, "_SLP_toggleFaceHuggerGag", 1)
			equipParasiteNPCByString (kActor, "FaceHuggerGag")

		Else
			StorageUtil.SetIntValue(kActor, "_SLP_toggleFaceHuggerGag", 0)
			clearParasiteNPCByString (kActor, "FaceHuggerGag")
		Endif

	Endif

EndFunction
;------------------------------------------------------------------------------
Bool Function isInfectedByString( Actor akActor,  String sParasite  )
	Bool isInfected = False

	; By order of complexity

	if (akActor && sParasite && (StorageUtil.GetIntValue(akActor, "_SLP_toggle" + sParasite)==1) )
		isInfected = True

	elseif (akActor && sParasite && (StorageUtil.GetIntValue(akActor, "_SLP_iHiddenParasite_" + sParasite)==1) )
		isInfected = True

	elseif (akActor && sParasite && akActor.WornHasKeyword(getDeviousKeywordByString(sParasite)) )
		isInfected = True
	Endif

	Return isInfected
EndFunction

Function equipParasiteNPCByString(Actor kActor, String sParasite)
	fctDevious.equipParasiteNPC (kActor, sParasite,getDeviousKeywordByString(sParasite),getParasiteByString(sParasite), getParasiteRenderedByString(sParasite) ) 
EndFunction

Function clearParasiteNPCByString(Actor kActor, String sParasite)
	fctDevious.clearParasiteNPC (kActor, sParasite,getDeviousKeywordByString(sParasite),getParasiteByString(sParasite), true, true)
EndFunction

Bool Function ActorHasKeywordByString(actor akActor, String deviousKeyword = "")
	return libs.ActorHasKeyword(akActor, getDeviousKeywordByString( deviousKeyword ))
EndFunction

; ------- Parasite thoughts

function parasiteRandomThoughts(actor kParasiteHost, Int iSexLabValidateActor = 1)
	Int rollMessage 
	Int rollFirstPerson 
	String ParasiteMessage = ""
	Float fHormoneParasite = StorageUtil.GetFloatValue(kParasiteHost, "_SLH_fHormonePheromones" ) 	 

	rollMessage = Utility.RandomInt(0,140)
	rollFirstPerson = Utility.RandomInt(0,100)

	If (StorageUtil.GetFloatValue(kParasiteHost, "_SLP_thoughtsDelay")==0)
		Return
	Endif

	If (rollFirstPerson <= (fHormoneParasite as Int))
		; First person thought
		if kParasiteHost.IsOnMount() 
			if (rollMessage >= 120)
				ParasiteMessage = "The hugger squeezes tighter with every stride!"
			elseif (rollMessage >= 20)
				ParasiteMessage = "Riding makes the hugger's tail flick against me!"
			else
				ParasiteMessage = "The hugger's legs are digging into my skin!"
			endIf

		elseif (iSexLabValidateActor <= 0)
			if (rollMessage >= 120)
				ParasiteMessage = "The hugger is grinding against me as well!"
			elseif (rollMessage >= 90)
				ParasiteMessage = "The hugger's legs tighten when I'm aroused..."
			else
				ParasiteMessage = "I swear the hugger is feeding on my pleasure!"
			endIf

		elseif	kParasiteHost.IsRunning() || kParasiteHost.IsSprinting() 
			if (rollMessage >= 90)
				ParasiteMessage = "The hugger clings tighter as I run."
			elseif (rollMessage >= 50)
				ParasiteMessage = "Running makes the hugger's tail lash around!"
			else
				ParasiteMessage = "Gosh, the hugger keeps twitching with every step..."
			endIf

		elseif	kParasiteHost.IsInCombat() 
			if (rollMessage >= 90)
				ParasiteMessage = "The hugger squeezes me tight, it's scared!"
			elseif (rollMessage >= 70)
				ParasiteMessage = "The hugger's grip is making it hard to fight!"
			else
				ParasiteMessage = "Don't let go now, little one!"
			endIf

		else
			if (rollMessage >= 118)
				ParasiteMessage = "The hugger's legs keep twitching against my skin."
			elseif (rollMessage >= 6)
				ParasiteMessage = "The hugger keeps pulsing gently against me..."
			else
				ParasiteMessage = "I think the hugger just pushed something inside me!"
			endIf
		endIf

	else
		; Third person thought
		if kParasiteHost.IsOnMount() 
			if (rollMessage >= 120)
				ParasiteMessage = "The hugger squeezes tighter with every stride."
			elseif (rollMessage >= 20)
				ParasiteMessage = "Riding makes the hugger's tail flick against you!"
			else
				ParasiteMessage = "The hugger's legs dig into your skin."
			endIf

		elseif (iSexLabValidateActor <= 0)
			if (rollMessage >= 120)
				ParasiteMessage = "The hugger grinds against you as well!"
			elseif (rollMessage >= 90)
				ParasiteMessage = "The hugger's legs tighten as you get aroused..."
			else
				ParasiteMessage = "The hugger seems to feed on your pleasure."
			endIf

		elseif	kParasiteHost.IsRunning() || kParasiteHost.IsSprinting() 
			if (rollMessage >= 90)
				ParasiteMessage = "The hugger clings tighter as you run."
			elseif (rollMessage >= 50)
				ParasiteMessage = "Running makes the hugger's tail lash around!"
			else
				ParasiteMessage = "The hugger twitches with every step..."
			endIf

		elseif	kParasiteHost.IsInCombat() 
			if (rollMessage >= 90)
				ParasiteMessage = "The hugger squeezes you tight in panic!"
			elseif (rollMessage >= 70)
				ParasiteMessage = "The hugger's grip makes it hard to fight!"
			else
				ParasiteMessage = "The hugger refuses to let go."
			endIf

		else
			if (rollMessage >= 118)
				ParasiteMessage = "The hugger's legs twitch against your skin."
			elseif (rollMessage >= 6)
				ParasiteMessage = "The hugger keeps pulsing gently against you..."
			else
				ParasiteMessage = "The hugger just pushed something inside you!"
			endIf
		endIf
	endIf

	Debug.Notification(ParasiteMessage) ;temp messages
endfunction
