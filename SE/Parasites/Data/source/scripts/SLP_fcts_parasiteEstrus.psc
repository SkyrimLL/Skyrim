Scriptname SLP_fcts_parasiteEstrus extends Quest  

zadLibs Property libs Auto

SLP_fcts_utils Property fctUtils  Auto
SLP_fcts_parasites_devious Property fctDevious  Auto
SLP_fcts_parasiteTentacleMonster Property fctParasiteTentacleMonster  Auto
SLP_fcts_parasiteLivingArmor Property fctParasiteLivingArmor  Auto

Quest Property KynesBlessingQuest  Auto 
Quest Property QueenOfChaurusQuest  Auto 

ObjectReference Property DummyAlias  Auto  

GlobalVariable Property _SLP_GV_numInfections  Auto 
GlobalVariable Property _SLP_GV_numEstrusTentaclesInfections  Auto 
GlobalVariable Property _SLP_GV_numEstrusSlimeInfections  Auto 
GlobalVariable Property _SLP_GV_numEstrusOozeInfections  Auto 
GlobalVariable Property _SLP_GV_ZAPFuroTubOn  Auto  

Sound Property CritterFX  Auto
Sound Property WetFX  Auto

Ingredient  Property IngredientChaurusWorm Auto
Ingredient  Property SmallSpiderEgg Auto
Ingredient  Property BarnaclesCluster Auto
Ingredient  Property ChaurusEgg  Auto 

;------------------------------------------------------------------------------
Keyword Function getDeviousKeywordByString(String deviousKeyword = ""  )
	Keyword thisKeyword = None
 
	thisKeyword = fctDevious.getDeviousDeviceKeywordByString( deviousKeyword  )

	return thisKeyword
EndFunction

;------------------------------------------------------------------------------
; Sends the Estrus Chaurus "ECStartAnimation" event.
; iAnimation: -1 = Impregnation only with No Animation, 0 = Tentacles, 1 = Machines, 2 = Slime, 3 = Ooze
; Returns False when Estrus Chaurus is unavailable, or when an animation is requested
; while SexLab has no registered animation tagged 'Estrus' (which would make the EC
; thread fail with "Unable to find valid default animations").
Bool Function _sendEstrusChaurusAnimation( Actor kActor, Int iAnimation )
  	Actor PlayerActor = Game.GetPlayer()

	If (iAnimation >= 0) && (!fctUtils.hasEstrusAnimations())
		Debug.Trace("[SLP] No SexLab animation registered with the 'Estrus' tag - skipping Estrus Chaurus animation")
		Debug.MessageBox("The ground shakes as tentacles emerge and prepare to attack! (No SexLab animations registered in the Estrus menu)")
		Return False
	EndIf

	Int ECTrap = ModEvent.Create("ECStartAnimation")  ; Int  Does not have to be named "ECTrap" any name would do

	If (!ECTrap)
		Return False
	EndIf

	ModEvent.PushForm(ECTrap, PlayerActor)  ; Form (Some SendModEvent scripting "black magic" - required)
	ModEvent.PushForm(ECTrap, kActor)       ; Form The animation target
	ModEvent.PushInt(ECTrap, iAnimation)    ; Int The animation required -1 = Impregnation only with No Animation,
                                            ; 0 = Tentacles, 1 = Machines 2 = Slime 3 = Ooze
	ModEvent.PushBool(ECTrap, true)         ; Bool Apply the linked EC effect (Ovipostion for Tentacles, Exhaustion for Machine)
	ModEvent.PushInt(ECTrap, 500)           ; Int  Alarm radius in units (0 to disable)
	ModEvent.PushBool(ECTrap, true)         ; Bool Use EC (basic) crowd control on hostiles
	ModEvent.Send(ECTrap)

	Return True
EndFunction

;------------------------------------------------------------------------------
; bForce skips the 'chance of attack' setting (debug / scripted encounters).
Bool Function infectEstrusTentacles( Actor kActor, Bool bForce = False  )
  	Actor PlayerActor = Game.GetPlayer()
 
  	if (kActor == None)
  		kActor = PlayerActor
  	endIf
 
	If (!bForce) && (StorageUtil.GetFloatValue(PlayerActor, "_SLP_chanceEstrusTentacles" )==0.0)
		Debug.Trace("[SLP]	infectEstrusTentacles - Parasite disabled - Aborting")
		Return False
	Endif

	If (!fctUtils.isFemale( kActor))
		Debug.Trace("[SLP]	infectEstrusTentacles - Actor is not female - Aborting")
		Return False
	Endif
	

	If (!fctDevious.ActorHasKeywordByString(kActor,  "PlugVaginal")) && (!fctDevious.ActorHasKeywordByString(kActor,  "Harness")) && (Utility.RandomInt(1,100)<= (1 + StorageUtil.GetFloatValue(PlayerActor, "_SLP_chanceTentacleMonster" )))
			; PlayerActor.SendModEvent("SLPInfectTentacleMonster")
			fctParasiteTentacleMonster.infectTentacleMonster(kActor)

			if (kActor==PlayerActor)
				Debug.MessageBox("The ground shakes around you as tentacles shoot around your body and a slimy, sticky creature attaches itself around your back.")
			else
				Debug.MessageBox("The ground shakes as slimy tentacles shoot up.")
			endif
	Else
		Debug.Trace("[SLP] Estrust Tentacles / Tentacle Monster infection failed")
		Debug.Trace("[SLP]  Vaginal Plug: " + fctDevious.ActorHasKeywordByString(kActor,  "PlugVaginal")) 
		Debug.Trace("[SLP]  Harness: " + fctDevious.ActorHasKeywordByString(kActor,  "Harness")) 
		Debug.Trace("[SLP]  Chance infection: " + StorageUtil.GetFloatValue(PlayerActor, "_SLP_chanceTentacleMonster" ))
	EndIf

	if (_sendEstrusChaurusAnimation( kActor, 0 ))
		Debug.Trace("[SLP] Estrus Chaurus Tentacles infection sent")
	else
		triggerFuroTub( PlayerActor, "")

		Debug.Trace("[SLP] Estrus Chaurus Tentacles infection failed - Furo tub fallback used")
	endif

	Return applyEstrusTentacles( kActor  )
EndFunction

Bool Function applyEstrusTentacles( Actor kActor  )
  	Actor PlayerActor = Game.GetPlayer()
 
	If !StorageUtil.HasIntValue(kActor, "_SLP_iEstrusTentaclesInfections")
			StorageUtil.SetIntValue(kActor, "_SLP_iEstrusTentaclesInfections",  0)
	EndIf

	; StorageUtil.SetIntValue(kActor, "_SLP_toggleEstrusTentacle", 1 )
	StorageUtil.SetIntValue(kActor, "_SLP_iEstrusTentaclesDate", Game.QueryStat("Days Passed"))
	StorageUtil.SetIntValue(kActor, "_SLP_iInfections",  StorageUtil.GetIntValue(kActor, "_SLP_iInfections") + 1)
	StorageUtil.SetIntValue(kActor, "_SLP_iEstrusTentaclesInfections",  StorageUtil.GetIntValue(kActor, "_SLP_iEstrusTentaclesInfections") + 1)

	If (kActor == PlayerActor)
		_SLP_GV_numInfections.SetValue(StorageUtil.GetIntValue(kActor, "_SLP_iInfections"))
		_SLP_GV_numEstrusTentaclesInfections.SetValue(StorageUtil.GetIntValue(kActor, "_SLP_iEstrusTentaclesInfections"))
	endIf

	Sound.SetInstanceVolume(WetFX.Play(PlayerActor), 1.0)
	Utility.Wait(1.0)
	Sound.SetInstanceVolume(CritterFX.Play(PlayerActor), 1.0)
	Utility.Wait(1.0)
 
	SendModEvent("SLPEstrusTentaclesInfection")


	if (!KynesBlessingQuest.GetStageDone(20)) && (kActor == PlayerActor)
		KynesBlessingQuest.SetStage(20)
	endif
	
	Return True
EndFunction

;------------------------------------------------------------------------------
Bool Function infectEstrusSlime( Actor kActor, Bool bForce = False  )
  	Actor PlayerActor = Game.GetPlayer()
 
  	if (kActor == None)
  		kActor = PlayerActor
  	endIf
 
	If (!bForce) && (StorageUtil.GetFloatValue(PlayerActor, "_SLP_chanceEstrusSlime" )==0.0)
		Debug.Trace("[SLP]	infectEstrusSlime - Parasite disabled - Aborting")
		Return False
	Endif

	If (!fctUtils.isFemale( kActor))
		Debug.Trace("[SLP]	infectEstrusSlime - Actor is not female - Aborting")
		Return False
	Endif
	

	If (!fctDevious.ActorHasKeywordByString(kActor,  "Harness")) && (Utility.RandomInt(1,100)<= (1 + StorageUtil.GetFloatValue(PlayerActor, "_SLP_chanceLivingArmor" )))
			; PlayerActor.SendModEvent("SLPInfectLivingArmor")
			fctParasiteLivingArmor.infectLivingArmor(kActor)
			if (kActor==PlayerActor)
				Debug.MessageBox("What looked like creepy clusters suddenly extends tentacles around your skin and strips you of your clothes. A deep shudder ripples down your spine as sharp hooks burry deep into the back of your neck.")
			else
				Debug.MessageBox("What looked like creepy clusters suddenly extends tentacles around.")
			endif
	Else
		Debug.Trace("[SLP] Estrust Slime infection failed")
		Debug.Trace("[SLP]  Harness: " + fctDevious.ActorHasKeywordByString(kActor,  "Harness")) 
		Debug.Trace("[SLP]  Chance infection: " + StorageUtil.GetFloatValue(PlayerActor, "_SLP_chanceLivingArmor" ))
	EndIf

	if (_sendEstrusChaurusAnimation( kActor, 2 ))
		Debug.Trace("[SLP] Estrus Slime infection sent")
	else
		triggerFuroTub( PlayerActor, "")

		Debug.Trace("[SLP] Estrus Slime infection failed - Furo tub fallback used")
	endif

	Return applyEstrusSlime( kActor  )
EndFunction

Bool Function applyEstrusSlime( Actor kActor  )
	Return _applyEstrusSlimeInfection( kActor, "EstrusSlime", _SLP_GV_numEstrusSlimeInfections )
EndFunction

;------------------------------------------------------------------------------
Bool Function infectEstrusOoze( Actor kActor, Bool bForce = False  )
  	Actor PlayerActor = Game.GetPlayer()
 
  	if (kActor == None)
  		kActor = PlayerActor
  	endIf
 
	If (!bForce) && (StorageUtil.GetFloatValue(PlayerActor, "_SLP_chanceEstrusOoze" )==0.0)
		Debug.Trace("[SLP]	infectEstrusOoze - Parasite disabled - Aborting")
		Return False
	Endif

	If (!fctUtils.isFemale( kActor))
		Debug.Trace("[SLP]	infectEstrusOoze - Actor is not female - Aborting")
		Return False
	Endif
	

	If (!fctDevious.ActorHasKeywordByString(kActor,  "Harness")) && (Utility.RandomInt(1,100)<= (1 + StorageUtil.GetFloatValue(PlayerActor, "_SLP_chanceLivingArmor" )))
			fctParasiteLivingArmor.infectLivingArmor(kActor)
			if (kActor==PlayerActor)
				Debug.MessageBox("A puddle of thick ooze surges up your legs and strips you of your clothes. A deep shudder ripples down your spine as sharp hooks burry deep into the back of your neck.")
			else
				Debug.MessageBox("A puddle of thick ooze suddenly surges up.")
			endif
	Else
		Debug.Trace("[SLP] Estrus Ooze / Living Armor infection failed")
		Debug.Trace("[SLP]  Harness: " + fctDevious.ActorHasKeywordByString(kActor,  "Harness")) 
		Debug.Trace("[SLP]  Chance infection: " + StorageUtil.GetFloatValue(PlayerActor, "_SLP_chanceLivingArmor" ))
	EndIf

	if (_sendEstrusChaurusAnimation( kActor, 3 ))
		Debug.Trace("[SLP] Estrus Ooze infection sent")
	else
		triggerFuroTub( PlayerActor, "")

		Debug.Trace("[SLP] Estrus Ooze infection failed - Furo tub fallback used")
	endif

	Return applyEstrusOoze( kActor  )
EndFunction

Bool Function applyEstrusOoze( Actor kActor  )
	Return _applyEstrusSlimeInfection( kActor, "EstrusOoze", _SLP_GV_numEstrusOozeInfections )
EndFunction

;------------------------------------------------------------------------------
; Shared bookkeeping for slime-type Estrus encounters (Slime, Ooze).
; sParasite drives the StorageUtil keys (_SLP_i<sParasite>Date / _SLP_i<sParasite>Infections)
; and the outgoing mod event (SLP<sParasite>Infection).
Bool Function _applyEstrusSlimeInfection( Actor kActor, String sParasite, GlobalVariable gvNumInfections )
  	Actor PlayerActor = Game.GetPlayer()
	String sInfectionsKey = "_SLP_i" + sParasite + "Infections"
 
	If !StorageUtil.HasIntValue(kActor, sInfectionsKey)
			StorageUtil.SetIntValue(kActor, sInfectionsKey,  0)
	EndIf

	StorageUtil.SetIntValue(kActor, "_SLP_i" + sParasite + "Date", Game.QueryStat("Days Passed"))
	StorageUtil.SetIntValue(kActor, "_SLP_iInfections",  StorageUtil.GetIntValue(kActor, "_SLP_iInfections") + 1)
	StorageUtil.SetIntValue(kActor, sInfectionsKey,  StorageUtil.GetIntValue(kActor, sInfectionsKey) + 1)

	If (kActor == PlayerActor)
		_SLP_GV_numInfections.SetValue(StorageUtil.GetIntValue(kActor, "_SLP_iInfections"))
		; Optional until the global is created and filled in the plugin
		If (gvNumInfections)
			gvNumInfections.SetValue(StorageUtil.GetIntValue(kActor, sInfectionsKey))
		EndIf
	endIf

	Sound.SetInstanceVolume(WetFX.Play(PlayerActor), 1.0)
	Utility.Wait(1.0)
	Sound.SetInstanceVolume(CritterFX.Play(PlayerActor), 1.0)
	Utility.Wait(1.0)
 
	SendModEvent("SLP" + sParasite + "Infection")

	if (!KynesBlessingQuest.GetStageDone(20)) && (kActor == PlayerActor)
		KynesBlessingQuest.SetStage(20)
	endif
	
	Return True
EndFunction


;------------------------------------------------------------------------------
Bool Function infectEstrusChaurusEgg( Actor kActor )
  	Actor PlayerActor = Game.GetPlayer()
  	Int iAnimation = 0

  	if (kActor == None)
  		kActor = PlayerActor
  	endIf

	If (!fctUtils.isFemale( kActor))
		Debug.Trace("[SLP]	infectEstrusChaurusEgg - Actor is not female - Aborting")
		Return False
	Endif

	; If (StorageUtil.GetFloatValue(PlayerActor, "_SLP_chanceEstrusChaurusEgg" )==0.0)
	;	Debug.Trace("		Parasite disabled - Aborting")
	;	Return
	; Endif

	if (_sendEstrusChaurusAnimation( kActor, iAnimation ))
		Debug.Trace("[SLP] Estrus Chaurus Egg infection sent")
	Else
		Debug.Trace("[SLP] Estrus Chaurus Egg infection failed - Furo tub fallback used")
		triggerFuroTub( PlayerActor, "")
	endif

	Return applyEstrusChaurusEgg( kActor  )

EndFunction

Bool Function infectEstrusChaurusEggSilent( Actor kActor )
  	Actor PlayerActor = Game.GetPlayer()
  	Int iAnimation = -1

  	if (kActor == None)
  		kActor = PlayerActor
  	endIf

	If (!fctUtils.isFemale( kActor))
		Debug.Trace("[SLP]	infectEstrusChaurusEggSilent - Actor is not female - Aborting")
		Return False
	Endif

	; If (StorageUtil.GetFloatValue(PlayerActor, "_SLP_chanceEstrusChaurusEgg" )==0.0)
	;	Debug.Trace("		Parasite disabled - Aborting")
	;	Return
	; Endif

	if (_sendEstrusChaurusAnimation( kActor, iAnimation ))
		Debug.Trace("[SLP] Estrus Chaurus Silent Egg infection sent")
	Else
		Debug.Trace("[SLP] Estrus Chaurus Silent Egg infection failed - Furo tub fallback used")
		triggerFuroTub( PlayerActor, "")
	endif

	Return applyEstrusChaurusEgg( kActor  )

EndFunction


Bool Function applyEstrusChaurusEgg( Actor kActor  )
  	Actor PlayerActor = Game.GetPlayer()

	If !StorageUtil.HasIntValue(kActor, "_SLP_iEstrusChaurusEggInfections")
			StorageUtil.SetIntValue(kActor, "_SLP_iEstrusChaurusEggInfections",  0)
	EndIf
 
	StorageUtil.SetIntValue(kActor, "_SLP_iEstrusChaurusEggDate", Game.QueryStat("Days Passed"))
	StorageUtil.SetIntValue(kActor, "_SLP_iInfections",  StorageUtil.GetIntValue(kActor, "_SLP_iInfections") + 1)
	StorageUtil.SetIntValue(kActor, "_SLP_iEstrusChaurusEggInfections",  StorageUtil.GetIntValue(kActor, "_SLP_iEstrusChaurusEggInfections") + 1)

	If (kActor == PlayerActor)
		_SLP_GV_numInfections.SetValue(StorageUtil.GetIntValue(kActor, "_SLP_iInfections"))
	endIf

	; _SLP_GV_numEstrusChaurusEggInfections.SetValue(StorageUtil.GetIntValue(kActor, "_SLP_iEstrusChaurusEggInfections"))

	SendModEvent("SLPEstrusChaurusEggInfection")

	if (!KynesBlessingQuest.GetStageDone(20)) && (kActor == PlayerActor)
		KynesBlessingQuest.SetStage(20)
	endif

	Return True
EndFunction



;------------------------------------------------------------------------------
Function triggerEstrusChaurusBirth( Actor kActor, String  sParasite, Int iBirthItemCount  )
  	ObjectReference PlayerRef = Game.GetPlayer()
  	Actor PlayerActor = PlayerRef as Actor
  	Form fBirthItem = None

  	if (kActor == None)
  		kActor = PlayerActor
  	endIf
 
	; If (StorageUtil.GetFloatValue(PlayerActor, "_SLP_chanceEstrusChaurusEgg" )==0.0)
	;	Debug.Trace("		Parasite disabled - Aborting")
	;	Return
	; Endif 

	If (fctDevious.ActorHasKeywordByString( kActor, "Belt"  ))
		Debug.MessageBox("The cramps are in vain as your body tries to expel the parasites in spite of the material covering your holes.")
		Debug.Trace("[SLP]	Already wearing a belt - Aborting")
        Debug.SendAnimationEvent(PlayerRef, "bleedOutStart")
        utility.wait(4)
        Debug.SendAnimationEvent(PlayerRef, "IdleForceDefaultState")
		Return 
	Endif

	If (sParasite == "SpiderEgg")
		fBirthItem = SmallSpiderEgg as Form

	ElseIf (sParasite == "ChaurusEgg")
		fBirthItem = ChaurusEgg as Form

	ElseIf (sParasite == "ChaurusWorm")
		fBirthItem = IngredientChaurusWorm as Form

	ElseIf (sParasite == "ChaurusWormVag")
		fBirthItem = IngredientChaurusWorm as Form

	ElseIf (sParasite == "Barnacles")
		fBirthItem = BarnaclesCluster as Form

	Endif

	Debug.Trace("[SLP] triggerEstrusChaurusBirth - Actor: " + kActor)
	Debug.Trace("[SLP] 		sParasite: " + sParasite)
	Debug.Trace("[SLP] 		fBirthItem: " + fBirthItem)
	Debug.Trace("[SLP] 		iBirthItemCount: " + iBirthItemCount)

	If (fBirthItem != None)
		; Testing EC birth event
		;To call an EC Birth event use the following code:
		;
		int ECBirth = ModEvent.Create("ECGiveBirth") ; Int          Int does not have to be named "ECBirth" any name would do
		if (ECBirth) && (!(fctUtils.isPregnantByEstrusChaurus( kActor)))
			Debug.Trace("[SLP] 		EC event detected - ECBirth")
		    ModEvent.PushForm(ECBirth, self)         ; Form         Pass the calling form to the event

		    ModEvent.PushForm(ECBirth, kActor)      ; Form         The Actor to give birth
		    ModEvent.PushForm(ECBirth, fBirthItem) ; Form    The Item to give birth to - if push None births Chaurus eg
		    ModEvent.PushInt(ECBirth, iBirthItemCount)            ; Int    The number of Items to give birth too
		    ModEvent.Send(ECBirth)
		else
			Debug.Trace("[SLP] 		Fallback animation")
		    ;EC is not installed
            Debug.SendAnimationEvent(kActor, "bleedOutStart")
            utility.wait(4)
            Debug.SendAnimationEvent(kActor, "IdleForceDefaultState")
		    kActor.PlaceAtMe(fBirthItem, iBirthItemCount)
		endIf
		;
		;   **NB** The birth event will not fire if the actor is already infected with the Chaurus Parasite effect
		;               This birth event is unaware of calling mods effects on Breast/Belly/Butt nodes - Any changes to
		;               inflation of these nodes at birth must be handled by the calling mod.
	Endif

EndFunction

;------------------------------------------------------------------------------
; Plays the ZAP furo tub scene on kActor, using the SexLab animation registered by the
; Zaz Animation Pack. Falls back to the furo tub AI package when that animation is not
; registered (ZAP missing or its SexLab registration disabled).
Function triggerFuroTub( Actor kActor, String  sParasite)
  	Actor PlayerActor = Game.GetPlayer()

  	if (kActor == None)
  		kActor = PlayerActor
  	endIf

	If (fctUtils.playFuroTubAnimation( kActor ))
		Debug.Trace("[SLP] ZAP furo tub SexLab animation started")
		Return
	EndIf

	Debug.Trace("[SLP] ZAP furo tub SexLab animation unavailable - make sure to register ZAP animations with SexLab")

	; Debug.Trace("[SLP] ZAP furo tub SexLab animation unavailable - using furo tub package")
	; _SLP_GV_ZAPFuroTubOn.SetValue(1)
	; kActor.EvaluatePackage()
	; Utility.Wait(10.0)
	;_SLP_GV_ZAPFuroTubOn.SetValue(0)

	Utility.Wait(2)

	int ECTrap = ModEvent.Create("ECStartAnimation")  ; Int  Does not have to be named "ECTrap" any name would do

	if (ECTrap) 
	    ModEvent.PushForm(ECTrap, kActor)             ; Form (Some SendModEvent scripting "black magic" - required)
	    ModEvent.PushForm(ECTrap, kActor)  ; Form The animation target
	    ModEvent.PushInt(ECTrap, Utility.randomInt(3,4))    	; Int The animation required -1 = Impregnation only with No Animation,
                                                ; 0 = Tentacles, 1 = Machines 2 = Slime 3 = Ooze
	    ModEvent.PushBool(ECTrap, true)         ; Bool Apply the linked EC effect (Ovipostion for Tentacles, Exhaustion for Machine) 
	    ModEvent.Pushint(ECTrap, 500)           ; Int  Alarm radius in units (0 to disable) 
	    ModEvent.PushBool(ECTrap, true)         ; Bool Use EC (basic) crowd control on hostiles 
	    ModEvent.Send(ECtrap)
	endif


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
				ParasiteMessage = "I'm still sore from those tentacles, riding is torture!"
			elseif (rollMessage >= 20)
				ParasiteMessage = "Every stride reminds me of those tentacles..."
			else
				ParasiteMessage = "I'm still dripping slime on the saddle!"
			endIf

		elseif (iSexLabValidateActor <= 0)
			if (rollMessage >= 120)
				ParasiteMessage = "This reminds me of those tentacles..."
			elseif (rollMessage >= 90)
				ParasiteMessage = "It's not quite as filling as those tentacles!"
			else
				ParasiteMessage = "I keep thinking about those tentacles..."
			endIf

		elseif	kParasiteHost.IsRunning() || kParasiteHost.IsSprinting() 
			if (rollMessage >= 90)
				ParasiteMessage = "I'm still dripping slime as I run."
			elseif (rollMessage >= 50)
				ParasiteMessage = "Running makes me remember those tentacles..."
			else
				ParasiteMessage = "My legs are still shaking from those tentacles..."
			endIf

		elseif	kParasiteHost.IsInCombat() 
			if (rollMessage >= 90)
				ParasiteMessage = "I hope those tentacles don't come back now!"
			elseif (rollMessage >= 70)
				ParasiteMessage = "Nothing compares to the grip of those tentacles."
			else
				ParasiteMessage = "Watch out for more tentacles!"
			endIf

		else
			if (rollMessage >= 118)
				ParasiteMessage = "I can still feel the slime all over me."
			elseif (rollMessage >= 6)
				ParasiteMessage = "I can't stop thinking about those tentacles..."
			else
				ParasiteMessage = "What if the tentacles come back?"
			endIf
		endIf

	else
		; Third person thought
		if kParasiteHost.IsOnMount() 
			if (rollMessage >= 120)
				ParasiteMessage = "You are still sore from the tentacles, riding is torture!"
			elseif (rollMessage >= 20)
				ParasiteMessage = "Every stride reminds you of the tentacles..."
			else
				ParasiteMessage = "You are still dripping slime on the saddle."
			endIf

		elseif (iSexLabValidateActor <= 0)
			if (rollMessage >= 120)
				ParasiteMessage = "This reminds you of the tentacles..."
			elseif (rollMessage >= 90)
				ParasiteMessage = "It's not quite as filling as the tentacles."
			else
				ParasiteMessage = "You can't stop thinking about the tentacles..."
			endIf

		elseif	kParasiteHost.IsRunning() || kParasiteHost.IsSprinting() 
			if (rollMessage >= 90)
				ParasiteMessage = "You are still dripping slime as you run."
			elseif (rollMessage >= 50)
				ParasiteMessage = "Running reminds you of the tentacles..."
			else
				ParasiteMessage = "Your legs are still shaking from the tentacles..."
			endIf

		elseif	kParasiteHost.IsInCombat() 
			if (rollMessage >= 90)
				ParasiteMessage = "More tentacles could burst out at any moment!"
			elseif (rollMessage >= 70)
				ParasiteMessage = "Nothing compares to the grip of the tentacles."
			else
				ParasiteMessage = "You keep an eye out for more tentacles."
			endIf

		else
			if (rollMessage >= 118)
				ParasiteMessage = "You can still feel the slime all over you."
			elseif (rollMessage >= 6)
				ParasiteMessage = "You can't stop thinking about the tentacles..."
			else
				ParasiteMessage = "The tentacles might come back..."
			endIf
		endIf
	endIf

	Debug.Notification(ParasiteMessage) ;temp messages
endfunction
