Scriptname SLP_fcts_parasiteLivingArmor extends Quest  

zadLibs Property libs Auto
SLP_fcts_parasites_devious Property fctDevious  Auto

SLP_fcts_utils Property fctUtils  Auto

Quest Property KynesBlessingQuest  Auto 
Quest Property QueenOfChaurusQuest  Auto 

Keyword Property _SLP_ParasiteLivingArmor  Auto  

GlobalVariable Property _SLP_GV_numInfections  Auto 
GlobalVariable Property _SLP_GV_numLivingArmorInfections  Auto 

Armor Property SLP_harnessLivingArmorRendered Auto         ; Internal Device
Armor Property SLP_harnessLivingArmorInventory Auto        	       ; Inventory Device

ReferenceAlias Property LivingArmorInfectedAlias  Auto  
ObjectReference Property DummyAlias  Auto  

Sound Property CritterFX  Auto
Sound Property WetFX  Auto

;------------------------------------------------------------------------------
Armor Function getParasiteByString(String deviousKeyword = ""  )
	Armor thisArmor = None

	if (deviousKeyword == "LivingArmor" )  
		thisArmor = SLP_harnessLivingArmorInventory

	EndIf

	return thisArmor
EndFunction

Armor Function getParasiteRenderedByString(String deviousKeyword = ""  )
	Armor thisArmor = None

	if (deviousKeyword == "LivingArmor" )  
		thisArmor = SLP_harnessLivingArmorRendered

	EndIf

	return thisArmor
EndFunction

Keyword Function getDeviousKeywordByString(String deviousKeyword = ""  )
	Keyword thisKeyword = None
 
	if (deviousKeyword == "LivingArmor" )  
		thisKeyword = _SLP_ParasiteLivingArmor
		
	else
		thisKeyword = fctDevious.getDeviousDeviceKeywordByString( deviousKeyword  )
	endIf

	return thisKeyword
EndFunction

Bool Function infectLivingArmor( Actor kActor  )
 	Actor PlayerActor = Game.GetPlayer()

 	; Setting toggle back to 0 in case equip fails - the 'apply' function sets it to 1 if it succeeds
	; StorageUtil.SetIntValue(kActor, "_SLP_toggleLivingArmor", 0 )
 
  	if (kActor == None)
  		kActor = PlayerActor
  	endIf
 
	If (StorageUtil.GetFloatValue(PlayerActor, "_SLP_chanceLivingArmor" )==0.0)
		Debug.Trace("[SLP]	Parasite disabled - Aborting")
		Return False
	Endif 

	If (fctDevious.ActorHasKeywordByString( kActor, "Harness"  ) || (fctDevious.ActorHasKeywordByString( kActor, "Corset"  )))
		Debug.Trace("[SLP]	Already wearing a corset - Aborting")
		Return False
	Endif

	If (!fctUtils.isFemale( kActor))
		Debug.Trace("[SLP]	Actor is not female - Aborting")
		Return False
	Endif
	

	equipParasiteNPCByString (kActor, "LivingArmor")

	Return true ; Return applyLivingArmor( kActor  )
EndFunction

Bool Function applyLivingArmor( Actor kActor  )
 	Actor PlayerActor = Game.GetPlayer()
 
	If (kActor == PlayerActor)
		LivingArmorInfectedAlias.ForceRefTo(PlayerActor)
	endIf

	If !StorageUtil.HasIntValue(kActor, "_SLP_iLivingArmorInfections")
			StorageUtil.SetIntValue(kActor, "_SLP_iLivingArmorInfections",  0)
	EndIf

	StorageUtil.SetIntValue(kActor, "_SLP_toggleLivingArmor", 1 )
	StorageUtil.SetIntValue(kActor, "_SLP_iLivingArmorDate", Game.QueryStat("Days Passed"))
	StorageUtil.SetIntValue(kActor, "_SLP_iInfections",  StorageUtil.GetIntValue(kActor, "_SLP_iInfections") + 1)
	StorageUtil.SetIntValue(kActor, "_SLP_iLivingArmorInfections",  StorageUtil.GetIntValue(kActor, "_SLP_iLivingArmorInfections") + 1)

	If (kActor == PlayerActor)
		_SLP_GV_numInfections.SetValue(StorageUtil.GetIntValue(kActor, "_SLP_iInfections"))
		_SLP_GV_numLivingArmorInfections.SetValue(StorageUtil.GetIntValue(kActor, "_SLP_iLivingArmorInfections"))
	endIf

	Sound.SetInstanceVolume(WetFX.Play(PlayerActor), 1.0)
	Utility.Wait(1.0)
	Sound.SetInstanceVolume(CritterFX.Play(PlayerActor), 1.0)
	Utility.Wait(1.0)
 
	SendModEvent("SLPLivingArmorInfection")

	if (!KynesBlessingQuest.GetStageDone(20)) && (kActor == PlayerActor)
		KynesBlessingQuest.SetStage(20)
	endif
	
	Return True
EndFunction

Int Property LIVING_ARMOR_GROWTH_DAYS = 10 AutoReadOnly

; Breasts grow linearly with the infection duration, up to the configured max
Function applyLivingArmorBreast( Actor kActor )
	Float fBreastMax = StorageUtil.GetFloatValue(Game.GetPlayer(), "_SLP_breastMaxLivingArmor" )
	Int iParasiteDuration = Game.QueryStat("Days Passed") - StorageUtil.GetIntValue(kActor, "_SLP_iLivingArmorDate")

	fctUtils.ApplyBodyChange( kActor, "LivingArmor", "Breast", fctUtils.GetLinearNodeScale(fBreastMax, (iParasiteDuration as Float) / (LIVING_ARMOR_GROWTH_DAYS as Float)), fBreastMax )
EndFunction

Function cureLivingArmor( Actor kActor, Bool bHarvestParasite = False   )
 	Actor PlayerActor = Game.GetPlayer()
 
  	if (kActor == None)
  		kActor = PlayerActor
  	endIf
 
	If (isInfectedByString( kActor,  "LivingArmor" ))
		StorageUtil.SetIntValue(kActor, "_SLP_toggleLivingArmor", 0 )
		clearParasiteNPCByString (kActor, "LivingArmor")
		fctUtils.ClearBodyChange( kActor, "LivingArmor", "Breast" )

		If (bHarvestParasite)
			PlayerActor.AddItem(SLP_harnessLivingArmorInventory,1)
		Endif

		If (kActor == PlayerActor)
			LivingArmorInfectedAlias.ForceRefTo(DummyAlias)
		endIf
	Else
		; Reset variables if called after device is removed
		StorageUtil.SetIntValue(kActor, "_SLP_toggleLivingArmor", 0)
	EndIf
EndFunction

Function refreshParasite(Actor kActor, String sParasite)
 	Actor PlayerActor = Game.GetPlayer()

	If (sParasite == "LivingArmor")
		If (isInfectedByString( kActor,  "LivingArmor" )) 
			StorageUtil.SetIntValue(kActor, "_SLP_toggleLivingArmor", 1)
			equipParasiteNPCByString (kActor, "LivingArmor")

			If (kActor == PlayerActor) 
				; Debug.Notification("[SLP]	Spriggan Alias attached")
				Debug.Trace("[SLP]	LivingArmor Alias attached")
				LivingArmorInfectedAlias.ForceRefTo(PlayerActor)
			endIf
		Else
			StorageUtil.SetIntValue(kActor, "_SLP_toggleLivingArmor", 0)
			clearParasiteNPCByString (kActor, "LivingArmor")

			If (kActor == PlayerActor) 
				; Debug.Notification("[SLP]	Spriggan Alias attached")
				Debug.Trace("[SLP]	LivingArmor Alias cleared")
				LivingArmorInfectedAlias.ForceRefTo(DummyAlias)	
			endif		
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
				ParasiteMessage = "The tentacles keep slithering between my legs as I ride!"
			elseif (rollMessage >= 20)
				ParasiteMessage = "The armor tightens around my waist with every stride!"
			else
				ParasiteMessage = "Riding makes the armor squeeze my breasts!"
			endIf

		elseif (iSexLabValidateActor <= 0)
			if (rollMessage >= 120)
				ParasiteMessage = "The armor's tentacles are joining in!"
			elseif (rollMessage >= 90)
				ParasiteMessage = "The armor pulses with every thrust!"
			else
				ParasiteMessage = "The tentacles are caressing me all over!"
			endIf

		elseif	kParasiteHost.IsRunning() || kParasiteHost.IsSprinting() 
			if (rollMessage >= 90)
				ParasiteMessage = "The armor keeps rubbing all over my skin as I run."
			elseif (rollMessage >= 50)
				ParasiteMessage = "Running makes the tentacles squeeze me tighter!"
			else
				ParasiteMessage = "The armor's slime is making me so slippery..."
			endIf

		elseif	kParasiteHost.IsInCombat() 
			if (rollMessage >= 90)
				ParasiteMessage = "The armor hardens to protect me!"
			elseif (rollMessage >= 70)
				ParasiteMessage = "The tentacles lash out at my enemies!"
			else
				ParasiteMessage = "This armor protects me better than steel!"
			endIf

		else
			if (rollMessage >= 118)
				ParasiteMessage = "The armor keeps caressing my skin."
			elseif (rollMessage >= 6)
				ParasiteMessage = "The tentacles keep exploring my body..."
			else
				ParasiteMessage = "This armor is never going to let me go, is it?"
			endIf
		endIf

	else
		; Third person thought
		if kParasiteHost.IsOnMount() 
			if (rollMessage >= 120)
				ParasiteMessage = "The tentacles slither between your legs as you ride."
			elseif (rollMessage >= 20)
				ParasiteMessage = "The armor tightens around your waist with every stride!"
			else
				ParasiteMessage = "Riding makes the armor squeeze your breasts!"
			endIf

		elseif (iSexLabValidateActor <= 0)
			if (rollMessage >= 120)
				ParasiteMessage = "The armor's tentacles join in!"
			elseif (rollMessage >= 90)
				ParasiteMessage = "The armor pulses with every thrust."
			else
				ParasiteMessage = "The tentacles caress you all over."
			endIf

		elseif	kParasiteHost.IsRunning() || kParasiteHost.IsSprinting() 
			if (rollMessage >= 90)
				ParasiteMessage = "The armor rubs all over your skin as you run."
			elseif (rollMessage >= 50)
				ParasiteMessage = "Running makes the tentacles squeeze you tighter!"
			else
				ParasiteMessage = "The armor's slime makes you so slippery..."
			endIf

		elseif	kParasiteHost.IsInCombat() 
			if (rollMessage >= 90)
				ParasiteMessage = "The armor hardens to protect you!"
			elseif (rollMessage >= 70)
				ParasiteMessage = "The tentacles lash out at your enemies!"
			else
				ParasiteMessage = "The armor shrugs off blows better than steel."
			endIf

		else
			if (rollMessage >= 118)
				ParasiteMessage = "The armor keeps caressing your skin."
			elseif (rollMessage >= 6)
				ParasiteMessage = "The tentacles keep exploring your body..."
			else
				ParasiteMessage = "The armor has no intention of letting you go."
			endIf
		endIf
	endIf

	Debug.Notification(ParasiteMessage) ;temp messages
endfunction
