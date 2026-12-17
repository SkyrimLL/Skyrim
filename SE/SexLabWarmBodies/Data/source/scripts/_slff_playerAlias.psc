Scriptname _slff_playerAlias extends ReferenceAlias  

import FrostUtil
SexLabFramework property SexLab                 auto
GlobalVariable Property _baseRate  Auto  

Bool bFrostFallInit = false
Actor kPlayer
Actor kMaster
ObjectReference kPlayerStorageRef = None
ObjectReference kPlayerRef = None
Float frostfallColdLimit = 70.0 ; Too cold to be comfortable

GlobalVariable  property exposurePoints = none  auto hidden
float           property exposureDelta = 0.0    auto hidden
float           property exposureMax = 120.0    autoreadonly
float           property exposureAdjust = -2.0  autoreadonly

Spell Property _heal  Auto
float playersHealth 
float fMasterDistance


Float fRFSU = 0.1
int iGameDateLastCheck
int daysSinceEnslavement
int iDaysSinceLastCheck = -1
int iDaysPassed

Int iDaysInYear = 365
Int iDaysCount = -1
Int iSeason
Float fLastHourlyCheck = 0.0



Event OnInit()
	; 0.0 - 19.9 = Warm
	; 20.0 - 39.9 = Comfortable
	; 40.0 - 59.9 = Cold
	; 60.0 - 79.9 = Very Cold
	; 80.0 - 99.9 = Freezing
	; 100.0 - 120.0 = Freezing to Death
 
	maintenance()

EndEvent


event OnPlayerLoadGame()
	exposurePoints = none
	kPlayer        = Game.GetPlayer() as Actor
	kPlayerRef = Game.GetPlayer() 
	kPlayerStorageRef = StorageUtil.GetFormValue( kPlayerRef, "_SD_iSanguinePlayerStorage") as ObjectReference

	maintenance()
 

endEvent


function maintenance()

	Utility.Wait(3)

	kPlayerRef = Game.GetPlayer()
	kPlayer = kPlayerRef as Actor

	If (FrostUtil.GetAPIVersion() > 0) && !bFrostFallInit
		; exposurePoints.SetValue( FrostUtil.GetPlayerExposure() )
		bFrostFallInit = true
		Debug.Notification("[SLFF] Frostfall 3.0 update detected" )
		Debug.Trace("[SLFF] FrostFall exposure points found")
	elseIf bFrostFallInit
		Debug.Trace("[SLFF] FrostFall already initialized")
	else
		Debug.Trace("[SLFF] FrostFall exposure points NOT found")
	Endif

	RegisterForModEvent("AnimationEnd",   "OnSexLabEnd")
	RegisterForModEvent("StageStart", "stageStart")
 	RegisterForModEvent("SIPSetDaysInYear",   "OnSetDaysInYearEvent")
 	RegisterForModEvent("SIPSetDaysCount",   "OnSetDaysCountEvent") 

	RegisterForModEvent("SLFFModExposure", "OnSLFFModExposure")

	debugTrace("maintenance - Frostfall API: " + FrostUtil.GetAPIVersion() + " init: " + bFrostFallInit + " exposure: " + FrostUtil.GetPlayerExposure() + " temperature: " + FrostUtil.GetCurrentTemperature() + " baseRate: " + _baseRate.GetValue())

	updateExposure()

    RegisterForSingleUpdate( fRFSU * 5 ) ;performance
endFunction

Event OnSetDaysInYearEvent(String _eventName, String _args, Float _argc = 1.0, Form _sender)
 	Actor kActor = _sender as Actor
 
 	iDaysInYear = _argc as Int

 	Debug.Trace("[SLFF] Received OnSetDaysInYearEvent - Set iDaysInYear to " + _argc as Int) 
endEvent

Event OnSetDaysCountEvent(String _eventName, String _args, Float _argc = 1.0, Form _sender)
 	Actor kActor = _sender as Actor
 
 	iDaysCount = _argc as Int

 	Debug.Trace("[SLFF] Received OnSetDaysInYearEvent - Set iDaysCount to " + _argc as Int) 
endEvent 

event OnSLFFModExposure(String _eventName, String _args, Float _argc = 1.0, Form _sender)
 	Actor kActor = _sender as Actor
 	Actor PlayerActor = Game.GetPlayer()

 	If (kActor == None)
 		kActor = PlayerActor
 	Endif

	if bFrostFallInit && (StorageUtil.GetFloatValue(kActor, "_SLH_fHormoneSexDrive") >= 20)
 	    updateExposure()

		debugTrace("Receiving event 'Mod exposure' - argc: " + _argc + " args: " + _args)
		if (_args != "") 
			debug.notification(_args)
		endIf
		modExposure( (-1.0 * _argc * _baseRate.GetValue()) * 0.1, "Heat from SLFFModExposure event" )
	else
		debugTrace("Ignoring event 'Mod exposure' - init: " + bFrostFallInit + " sex drive: " + StorageUtil.GetFloatValue(kActor, "_SLH_fHormoneSexDrive"))
	endIf
endEvent

;how much gold hypnosis victim earns each day
Event OnLocationChange(Location akOldLoc, Location akNewLoc)
	float _SLH_fHormonePigmentationToken = StorageUtil.GetFloatValue(kPlayer, "_SLH_fHormonePigmentationToken") 
	Int iDaysInSeasonTotal
	Float fSeasonalExposure 
	Int iThisHour = GetCurrentHourOfDay() 
 
 	kPlayerRef = Game.GetPlayer() 
	kPlayer        = kPlayerRef as Actor
	; Debug.Notification("[SLFF] Changing location - Exposure: " + FrostUtil.GetPlayerExposure())

	; Base bonus for changing location
	debugTrace("Changing location - interior: " + kPlayerRef.IsInInterior() + " hour: " + iThisHour + " exposure: " + FrostUtil.GetPlayerExposure())

	if (FrostUtil.GetPlayerExposure() >= (frostfallColdLimit / 4))
		modExposure( -0.2 * _baseRate.GetValue(), "Heat from changing location" )
	endIf

	if kPlayerRef.IsInInterior()
		StorageUtil.SetFloatValue(kPlayer, "_SLH_fHormonePigmentationToken", _SLH_fHormonePigmentationToken - 0.1)
	else
		StorageUtil.SetFloatValue(kPlayer, "_SLH_fHormonePigmentationToken", _SLH_fHormonePigmentationToken + 0.1)

		if (iDaysCount != -1)
			; Seasonal weather compatibility
			iDaysInSeasonTotal = (iDaysInYear / 4)
			iSeason = iDaysCount / iDaysInSeasonTotal

			; seasonal adjustment 
			if (iSeason == 0) ; Spring
				fSeasonalExposure = 4.0 * (2.0 - Utility.RandomFloat(0.0,2.5) )
			elseif (iSeason == 1) ; Summer
				fSeasonalExposure = 6.0 * (1.0 - Utility.RandomFloat(0.0,2.5) )
			elseif (iSeason == 2) ; Fall
				fSeasonalExposure = 4.0 * (1.0 - Utility.RandomFloat(0.0,1.5) )
			elseif (iSeason == 3) ; Winter
				fSeasonalExposure = 6.0 * (3.0 - Utility.RandomFloat(0.0,2.0) ) 
			endif

			; day / night adjustment
			if ( (iThisHour < 8) || (iThisHour >= 20) ) ; night
				if (iSeason == 0) ; Spring
					fSeasonalExposure =  1.2 * fSeasonalExposure 
				elseif (iSeason == 1) ; Summer
					fSeasonalExposure = 0.5 * fSeasonalExposure  
				elseif (iSeason == 2) ; Fall
					fSeasonalExposure = 1.2 * fSeasonalExposure   
				elseif (iSeason == 3) ; Winter
					fSeasonalExposure = 1.5 * fSeasonalExposure  
				endif
			endif

			modExposure( fSeasonalExposure * _baseRate.GetValue(), "Seasonal exposure (season " + iSeason + ", day " + iDaysCount + "/" + iDaysInYear + ")" )
		endif

	endif

	; Game time is in days; compare elapsed hours so the check survives midnight rollover
	float fNow = Utility.GetCurrentGameTime()
	if ((fNow - fLastHourlyCheck) * 24.0 >= 1.0) 
		updateExposure()
		fLastHourlyCheck = fNow
	endif


	debugTrace("Changing location - _SLH_fHormonePigmentationToken: " + StorageUtil.GetFloatValue(kPlayer, "_SLH_fHormonePigmentationToken")) 
endEvent

Event OnHit(ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked)

	If (akAggressor != None) && bFrostFallInit && (FrostUtil.GetPlayerExposure() >= frostfallColdLimit)
		; exposureDelta = exposureMax - FrostUtil.GetPlayerExposure()

		; exposurePoints.Mod( minFloat( 1.0, exposureDelta) )
		modExposure( _baseRate.GetValue(), "Combat hit" )

	EndIf

	If (akAggressor != None) 
		float _SLH_fHormoneMetabolismToken = StorageUtil.GetFloatValue(kPlayer, "_SLH_fHormoneMetabolismToken") 
		StorageUtil.SetFloatValue(kPlayer, "_SLH_fHormoneMetabolismToken", _SLH_fHormoneMetabolismToken + 0.1)
		debugTrace("Metabolism from combat - _SLH_fHormoneMetabolismToken: " + StorageUtil.GetFloatValue(kPlayer, "_SLH_fHormoneMetabolismToken")) 	
	EndIf
EndEvent

event stageStart(string eventName, string argString, float argNum, form sender)
	if bFrostFallInit && SexLab.HookActors(argString).Find(kPlayer) >= 0
 	    updateExposure()

		if (FrostUtil.GetPlayerExposure() >= (frostfallColdLimit/2)) && (FrostUtil.GetCurrentTemperature() < 10) ; it's cold
			; exposurePoints.Mod( minFloat(exposureAdjust, exposureDelta) ) 
			modExposure( exposureAdjust * _baseRate.GetValue(), "Heat from sex stage - cold temp" )

		elseif (FrostUtil.GetPlayerExposure() >= (frostfallColdLimit / 2) )
			modExposure( exposureAdjust * _baseRate.GetValue(), "Heat from sex stage - warm temp" )
		else
			debugTrace("Sex stage - not cold enough for heat, exposure: " + FrostUtil.GetPlayerExposure())
		endIf
	endIf
endEvent

event OnSexLabEnd(string eventName, string argString, float argNum, form sender)
	if bFrostFallInit && SexLab.HookActors(argString).Find(kPlayer) >= 0
   		updateExposure()

		if (FrostUtil.GetPlayerExposure() >= (frostfallColdLimit/2)) && (FrostUtil.GetCurrentTemperature() < 10) ; it's cold
			; exposurePoints.Mod( minFloat(exposureAdjust, exposureDelta) ) 
			modExposure( (exposureAdjust * _baseRate.GetValue()) / 2, "Heat from sex end - cold temp" )

		elseif (FrostUtil.GetPlayerExposure() >= (frostfallColdLimit / 2) )
			modExposure( (exposureAdjust * _baseRate.GetValue()) / 2, "Heat from sex end - warm temp" )
		else
			debugTrace("Sex end - not cold enough for heat, exposure: " + FrostUtil.GetPlayerExposure())
		endIf
	endIf
endEvent


Event OnUpdate()
	Int iExposureMod = 1 

	debugTrace("OnUpdate" )

    iDaysPassed = Game.QueryStat("Days Passed")


    ; StorageUtil.SetIntValue(BimboActor, "_SLH_bimboTransformGameDays", iDaysPassed - (StorageUtil.GetIntValue(BimboActor, "_SLH_bimboTransformDate") as Int ))    
    ; daysSinceEnslavement = StorageUtil.GetIntValue(BimboActor, "_SLH_bimboTransformGameDays")


    if (iGameDateLastCheck == -1)
        iGameDateLastCheck = iDaysPassed
    EndIf

    iDaysSinceLastCheck = (iDaysPassed - iGameDateLastCheck ) as Int
       
    updateExposure()

	if (StorageUtil.GetIntValue(kPlayer, "_SD_iEnslaved") == 1)
		kMaster = StorageUtil.GetFormValue(kPlayer, "_SD_CurrentOwner") as Actor
		if (kMaster != None)
			fMasterDistance = kPlayer.GetDistance( kMaster )
			debugTrace("Enslaved - master distance: " + fMasterDistance)

			if (fMasterDistance < 80) && (FrostUtil.GetPlayerExposure() >= 40 ) ; Cold and very close to master
				modExposure( -10.0 * _baseRate.GetValue(), "Master heat" )

			elseif (fMasterDistance < 150) && (FrostUtil.GetPlayerExposure() >= 40 ) ; Cold and close to master
				modExposure( -5.0 * _baseRate.GetValue(), "Master warmth" )

			endIf
		else
			debugTrace("Enslaved but no master found (_SD_CurrentOwner is None)")
		endIf
	endif

	If (StorageUtil.GetIntValue( kPlayer, "_SD_iFrostfallMortality")==1)
		If (FrostUtil.GetPlayerExposure() >= 100 )
		;	Game.GetPlayer().EndDeferredKill()

			If (StorageUtil.GetIntValue( kPlayer, "_SD_iSanguineBlessings") >= 1) && (kPlayerStorageRef != None) && (kPlayerRef.GetParentCell() != kPlayerStorageRef.GetParentCell())

				debugTrace("Frostfall mortality: Sending SD Dreamworld event, exposure: " + FrostUtil.GetPlayerExposure())
				Debug.MessageBox("You collapse after nearly freezing to death and wake up back into Sanguine's lap." )
				SendModEvent("SDDreamworldPull")

			EndIf
		ElseIf (FrostUtil.GetPlayerExposure() >= 80 ) && (Utility.RandomInt(0,100)>90)
			Debug.Notification("You are numb from the cold." )

		Else
		;	Game.GetPlayer().StartDeferredKill()
		EndIf

	EndIf

    ; Parasites integration 
    If (StorageUtil.GetIntValue(kPlayer, "_SD_iSprigganInfected")==1) || (StorageUtil.GetIntValue(kPlayer, "_SLP_toggleSprigganRoot")==1)
		modExposure( exposureAdjust * 2, "Heat from spriggan infection", 10 )
		playersHealth = kPlayer.GetActorValuePercentage("health")
		if ((playersHealth < 0.8) && (FrostUtil.GetPlayerWetnessLevel()>=1))
		  	; debugTrace("The player has over half their health left")
			_heal.RemoteCast(kPlayer, kPlayer, kPlayer)
		endIf
	endif

    If ( (StorageUtil.GetIntValue(kPlayer, "_SLP_toggleLivingArmor")==1) || (StorageUtil.GetIntValue(kPlayer, "_SLP_toggleTentacleMonster")==1) )
		modExposure( exposureAdjust * 2, "Heat from living armor / tentacle monster", 10 )
		playersHealth = kPlayer.GetActorValuePercentage("health")
		if ((playersHealth < 0.8) && (FrostUtil.GetPlayerWetnessLevel()>=1))
		  	; debugTrace("The player has over half their health left")
			_heal.RemoteCast(kPlayer, kPlayer, kPlayer)
		endIf
	endif

    If (StorageUtil.GetIntValue(kPlayer, "_SLP_toggleChaurusQueenArmor")==1) || (StorageUtil.GetIntValue(kPlayer, "_SLP_toggleChaurusQueenBody")==1)
		modExposure( exposureAdjust * 1.5, "Heat from chaurus queen", 10 )
		playersHealth = kPlayer.GetActorValuePercentage("health")
	endif
			
    ; Hormones Succubus/Bimbo integration
    If (StorageUtil.GetIntValue(kPlayer, "_SLH_iSuccubus")==1) 
		modExposure( (exposureAdjust * 2), "Heat from succubus", StorageUtil.GetFloatValue(kPlayer, "_SLH_fHormoneSuccubus") as Int )
	endif

    If (StorageUtil.GetIntValue(kPlayer, "_SLH_iBimbo")==1) 
		modExposure( exposureAdjust, "Heat from bimbo", (StorageUtil.GetFloatValue(kPlayer, "_SLH_fHormoneSexDrive") as Int) / 4 )
	endif

    ; SexLab Stories integration
    If (StorageUtil.GetIntValue(none, "_SLS_iPlayerStartNordQueen")==1)

		If (StorageUtil.GetIntValue(kPlayer, "_SLSL_iNordQueenPolymorphStage")<=3)
			modExposure( (exposureAdjust * _baseRate.GetValue()) * 10, "Heat from Nord Queen start" )
		endIf

    ElseIf (StorageUtil.GetIntValue(none, "_SLS_iPlayerStartSexbot")==1)

		modExposure( (exposureAdjust * _baseRate.GetValue()) * 10, "Heat from Sexbot start" )

	endif


    ;RegisterForSingleUpdate( fRFSU )
    RegisterForSingleUpdate( fRFSU * 30 ) ;performance
	debugTrace("OnUpdate done - exposure: " + FrostUtil.GetPlayerExposure() + " temperature: " + FrostUtil.GetCurrentTemperature() + " wetness level: " + FrostUtil.GetPlayerWetnessLevel())
EndEvent


function updateExposure()
	; Hormones compatibility - High metabolism = Better cold resistance
	float _SLH_fHormoneMetabolismToken = StorageUtil.GetFloatValue(kPlayer, "_SLH_fHormoneMetabolismToken") 
	float fMetabolismRate = 0.1 + (StorageUtil.GetFloatValue(kPlayer, "_SLH_fHormoneMetabolism") / 100.0)

	If (FrostUtil.GetAPIVersion() > 0) && !bFrostFallInit
		; exposurePoints.SetValue( FrostUtil.GetPlayerExposure() )
		Debug.Notification("[SLFF] Frostfall 3.0 update detected" )
		bFrostFallInit = true
	endIf

	debugTrace("updateExposure - init: " + bFrostFallInit + " exposure: " + FrostUtil.GetPlayerExposure() + " cold limit: " + frostfallColdLimit + " metabolism rate: " + fMetabolismRate)

	If (  !StorageUtil.HasFloatValue(kPlayer, "_SLFF_fBaseRate" )  )
		StorageUtil.SetFloatValue(kPlayer, "_SLFF_fBaseRate",  _baseRate.GetValue() )
	Endif


	If (  StorageUtil.GetFloatValue(kPlayer, "_SLFF_fBaseRate" ) != _baseRate.GetValue() )
		_baseRate.SetValue(StorageUtil.GetFloatValue(kPlayer, "_SLFF_fBaseRate" ))
	Endif

	if bFrostFallInit && (FrostUtil.GetPlayerExposure() >= frostfallColdLimit)
		if (kPlayer.IsOnMount())
			; exposureDelta = exposureMax - FrostUtil.GetPlayerExposure()

			; exposurePoints.Mod( minFloat(exposureAdjust + 5.0, exposureDelta) )
			modExposure( (-1.0 * exposureAdjust * _baseRate.GetValue()) - 10.0, "Heat from horse" )

		elseif (kPlayer.IsSprinting() )
			; exposurePoints.Mod( minFloat(exposureAdjust, exposureDelta) )
			modExposure( (-1.0 * _baseRate.GetValue()) * (fMetabolismRate * 2.0), "Heat from sprinting" )

		elseif (kPlayer.IsRunning() )
			; exposurePoints.Mod( minFloat(exposureAdjust / 2.0, exposureDelta) )
			modExposure( (-1.0 * _baseRate.GetValue()) * fMetabolismRate, "Heat from running" )

		else 
			; exposurePoints.Mod( minFloat(1.0, exposureDelta) )
			modExposure( (-1.0 * _baseRate.GetValue()) * (fMetabolismRate / 2.0), "Heat from idle metabolism" )

		endif

		if ((kPlayer.GetEquippedItemType(0)==11) || (kPlayer.GetEquippedItemType(1)==11))
			; exposurePoints.Mod( minFloat(exposureAdjust / 2.0, exposureDelta) )
			modExposure( (-1.0 * exposureAdjust * _baseRate.GetValue()) - 3.0, "Heat from holding a torch" )
		endif
	endIf

	if (kPlayer.IsSprinting() )
		StorageUtil.SetFloatValue(kPlayer, "_SLH_fHormoneMetabolismToken", _SLH_fHormoneMetabolismToken + 0.2)
		debugTrace("Metabolism from sprinting - _SLH_fHormoneMetabolismToken: " + StorageUtil.GetFloatValue(kPlayer, "_SLH_fHormoneMetabolismToken")) 	

	elseif (kPlayer.IsRunning() )
		StorageUtil.SetFloatValue(kPlayer, "_SLH_fHormoneMetabolismToken", _SLH_fHormoneMetabolismToken + 0.1)
		debugTrace("Metabolism from running - _SLH_fHormoneMetabolismToken: " + StorageUtil.GetFloatValue(kPlayer, "_SLH_fHormoneMetabolismToken")) 	
	endif

endfunction

float function minFloat(float afA, float afB)
	if afA < afB
		return afA
	else
		return afB
	endIf
endFunction


; Single entry point for Frostfall exposure changes, so every change is traced with its cause.
function modExposure(float afAmount, string asReason, float afLimit = -1.0)
	float fBefore = FrostUtil.GetPlayerExposure()
	FrostUtil.ModPlayerExposure(afAmount, afLimit)
	debugTrace(asReason + " - amount: " + afAmount + " limit: " + afLimit + " exposure: " + fBefore + " -> " + FrostUtil.GetPlayerExposure())
endFunction

Function debugTrace(string traceMsg)
	Debug.Trace("[SLFF] " + traceMsg)
endFunction


Int Function GetCurrentHourOfDay() 
 
	float Time = Utility.GetCurrentGameTime()
	Time -= Math.Floor(Time) ; Remove "previous in-game days passed" bit
	Time *= 24 ; Convert from fraction of a day to number of hours
	Return (Time as Int)
 
EndFunction