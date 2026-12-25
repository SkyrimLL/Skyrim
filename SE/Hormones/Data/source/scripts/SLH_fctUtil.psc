Scriptname SLH_fctUtil extends Quest  

SLH_QST_HormoneGrowth Property SLH_Control Auto

GlobalVariable      Property GV_changeOverrideToggle	Auto

; SexLab Aroused
Int iOrigSLAExposureRank = -3
Faction  Property kfSLAExposure Auto
slaUtilScr Property slaUtil  Auto  
SexlabFramework Property SexLab Auto

GlobalVariable      Property GV_allowExhibitionist		Auto 
GlobalVariable      Property GV_isGagEquipped		Auto 
GlobalVariable      Property GV_isPlugEquipped		Auto 

bool property bIsPregnant = false auto
bool property bBeeingFemale = false auto
bool property bEstrusChaurus = false auto 

Int iCommentThrottle = 0

int function iMin(int a, int b)
	if (a<=b)
		return a
	else
		return b
	EndIf
EndFunction

int function iMax(int a, int b)
	if (a<b)
		return b
	else
		return a
	EndIf
EndFunction

int function iRange(int val, int minVal, int maxVal)
	return iMin( iMax( val, minVal), maxVal)
endFunction

float function fMin(float  a, float b)
	if (a<=b)
		return a
	else
		return b
	EndIf
EndFunction

float function fMax(float a, float b)
	if (a<b)
		return b
	else
		return a
	EndIf
EndFunction

float function fRange(float val, float minVal, float maxVal)
	return fMin( fMax( val, minVal), maxVal)
endFunction


int Function HexToInt(string HexVal)  ; converts a 6 digit ascii hex string to integer; returns -1 in case of error
	int count=0
	int sum=0
	int DigitVal
	int SingleVal
	while (count<=5)
		DigitVal = StringUtil.AsOrd(StringUtil.GetNthChar(Hexval,count))
		if DigitVal>= 97
			DigitVal -= 32  ; switch to capitals
		endif
		if (DigitVal>=65) && (DigitVal<=70) ; A..F
			SingleVal = DigitVal - 55
		elseif (DigitVal>=48) && (DigitVal<=57) ; 0..9
			SingleVal = DigitVal - 48
		else		
			return -1
		endif
		sum = SingleVal+16*sum
		count += 1
	endwhile
	return sum
endFunction

String function IntToHex (int dec)
	String hex = ""
	int rest = dec
	while (rest > 0)
		int m16 = rest % 16
		rest = rest / 16
		String temp = ""
		if (m16 == 1)
			temp = "1"
		elseif (m16 == 2)
			temp = "2"
		elseif (m16 == 3)
			temp = "3"
		elseif (m16 == 4)
			temp = "4"
		elseif (m16 == 5)
			temp = "5"
		elseif (m16 == 6)
			temp = "6"
		elseif (m16 == 7)
			temp = "7"
		elseif (m16 == 8)
			temp = "8"
		elseif (m16 == 9)
			temp = "9"
		elseif (m16 == 10)
			temp = "A"
		elseif (m16 == 11)
			temp = "B"
		elseif (m16 == 12)
			temp = "C"
		elseif (m16 == 13)
			temp = "D"
		elseif (m16 == 14)
			temp = "E"
		elseif (m16 == 15)
			temp = "F"
		else
			temp = "0"
		endif
		hex = temp + hex
	endWhile
	return hex
endFunction


String Function actorName(Actor _person)
	return _person.GetLeveledActorBase().GetName()
EndFunction

String function notify(String _text)
	; If config.bDebugMsg
		debug.Notification(_text)
	; EndIf
EndFunction

function castSpell(Actor[] _actors, Actor _skip, Spell _spell)
	int idx = 0
	
	While idx < _actors.Length
		if _actors[idx] && _actors[idx] != _skip
			notify("Spell:" + _spell.GetName() + "->" + actorName(_actors[idx]))
			_spell.RemoteCast(_actors[idx], _actors[idx], _actors[idx])
		endif
		idx += 1
	EndWhile
EndFunction

function castSpell1st(Actor[] _actors, Spell _spell)
	int idx = 0
	
	if _actors.Length > 0
		if _actors[idx]
			notify("Spell:" + _spell.GetName() + "->" + actorName(_actors[idx]))
			_spell.RemoteCast(_actors[idx], _actors[idx], _actors[idx])
		endif
	EndIf
EndFunction


function listActors(String _txt, Actor[] _actors)
	int idx = 0
	While idx < _actors.Length
		; Debug.Notification(_txt + actorName(_actors[idx]))
		idx += 1
	EndWhile
EndFunction


Bool function hasPlayer(Actor[] _actors)
	Actor PlayerREF= Game.GetPlayer()

	int idx = 0
	while idx < _actors.Length
		if _actors[idx] == PlayerRef
			return True
		endif
		idx += 1
	endwhile
	Return False
EndFunction

Bool function hasActor(Actor[] _actors, Actor thisActor)

	int idx = 0
	while idx < _actors.Length
		if _actors[idx] == thisActor as ObjectReference
			return True
		endif
		idx += 1
	endwhile
	Return False
EndFunction

Bool function hasFormKeyword(Actor[] _actors, Keyword thisKeyword)
	ActorBase aBase 
	Form kForm

	; debugTrace(" Keyword check:" + _actors.Length + " actors" )

	int idx = 0
	while idx < _actors.Length
		if (_actors[idx])
			kForm = _actors[idx] as Form

			; debugTrace(" Keyword check:" + thisKeyword + " / "  + kForm.HasKeyword(thisKeyword))
			
			if kForm.HasKeyword(thisKeyword)
				return True
			endif
		EndIf
		idx += 1
	endwhile
	Return False
EndFunction

Bool function hasRace(Actor[] _actors, Race thisRace)
	ActorBase aBase 
	Race aRace 

	; debugTrace(" Race check:" + _actors.Length + " actors" )

	int idx = 0
	while idx < _actors.Length
		if (_actors[idx])
			; aBase = _actors[idx].GetBaseObject() as ActorBase
			aRace = _actors[idx].GetRace()

			; debugTrace(" Race check:" + aRace + " / "  + thisRace)

			if aRace == thisRace
				return True
			endif
		EndIf
		idx += 1
	endwhile
	Return False
EndFunction

Actor function getRaceActor(Actor[] _actors, Race thisRace)
	ActorBase aBase 
	Race aRace 

	; debugTrace(" Race check:" + _actors.Length + " actors" )

	int idx = 0
	while idx < _actors.Length
		if (_actors[idx])
			; aBase = _actors[idx].GetBaseObject() as ActorBase
			aRace = _actors[idx].GetRace()

			; debugTrace(" Race check:" + aRace + " / "  + thisRace)

			if aRace == thisRace
				return _actors[idx]
			endif
		EndIf
		idx += 1
	endwhile
	Return None
EndFunction

function checkGender(actor kActor) 
	ActorBase kActorBase = kActor.GetActorBase()

	; Debug.Trace("[SLH] Sex from Actorbase:" + kActorBase.GetSex())
	; Debug.Trace("[SLH] Sex from Sexlab:" + Sexlab.GetGender(kActor))

	if (kActorBase.GetSex() == 1) ; female
		StorageUtil.SetIntValue(kActor, "_SLH_isFemale",  1) 
		StorageUtil.SetIntValue(kActor, "_SLH_isMale",  0) 
	Else
		StorageUtil.SetIntValue(kActor, "_SLH_isFemale",  0) 
		StorageUtil.SetIntValue(kActor, "_SLH_isMale",  1) 
	EndIf
 
EndFunction

Bool function isFemale(actor kActor)
	return (StorageUtil.GetIntValue(kActor, "_SLH_isFemale") as Bool)
EndFunction

Bool function isMale(actor kActor)
	return (StorageUtil.GetIntValue(kActor, "_SLH_isMale") as Bool)
EndFunction

Bool function isSameSex(actor kActor1, actor kActor2)
	Bool bIsSameSex = false

	bIsSameSex = (isFemale(kActor1) && isFemale(kActor2)) || (isMale(kActor1) && isMale(kActor2)) 

	return bIsSameSex
EndFunction

bool function isFHUCumFilledEnabled(actor kActor) 
  	return (StorageUtil.GetIntValue(kActor, "CI_CumInflation_ON") == 1) 

endFunction

bool function isPregnantBySoulGemOven(actor kActor) 
	bIsPregnant = False
  if kActor && kActor != none
		if (StorageUtil.GetIntValue(none, "_SLS_isSoulgemOvenON") ==  1) 
			spell SpellBellyEncumber = StorageUtil.GetFormValue(none, "_SLS_dcc_sgo_SpellBellyEncumber") as Spell
			spell SpellBellyBonus = StorageUtil.GetFormValue(none, "_SLS_dcc_sgo_SpellBellyBonus") as Spell
			spell SpellBreastInfluence = StorageUtil.GetFormValue(none, "_SLS_dcc_sgo_SpellBreastInfluence") as Spell
			if (SpellBellyEncumber != none)
				bIsPregnant = kActor.HasSpell(SpellBellyEncumber) || kActor.HasSpell(SpellBellyBonus) || kActor.HasSpell(SpellBreastInfluence)
			endif
		endIf
	endIf
	debugTrace(" Check Pregnant by Soul Gem Oven: " + bIsPregnant)
	return bIsPregnant
endFunction

bool function isPregnantBySimplePregnancy(actor kActor) 
	bIsPregnant = False
  bIsPregnant = StorageUtil.HasFloatValue(kActor, "SP_Visual")
	debugTrace(" Check Pregnant by Simple Pregnancy: " + bIsPregnant)
	return bIsPregnant

endFunction

bool function isPregnantByBeeingFemale(actor kActor)
	bIsPregnant = False
  if ( (StorageUtil.GetIntValue(none, "_SLS_isBeeingFemaleON")==1 ) &&  ( (StorageUtil.GetIntValue(kActor, "FW.CurrentState")>=4) && (StorageUtil.GetIntValue(kActor, "FW.CurrentState")<=8))  )
    bIsPregnant = true
  endIf
	debugTrace(" Check Pregnant by Beeing Female: " + bIsPregnant)
	return bIsPregnant
endFunction

bool function isPregnantByFertilityMode(actor kActor)
	bIsPregnant = False
	if kActor && kActor != none
		if (StorageUtil.GetIntValue(none, "_SLS_isFertilityModeON") ==  1) 
			if (StorageUtil.GetIntValue(none, "_SLS_isFertilityModePlusON") ==  1) 
				Faction FertilityModePregnancyFaction = StorageUtil.GetFormValue(none, "_SLS_getFertilityModePregnancyFaction") as Faction
				bIsPregnant = False

				if (FertilityModePregnancyFaction != None)
					if (kActor.IsInFaction(FertilityModePregnancyFaction))
						bIsPregnant = True
					endif
				else
					debugTrace("[SLH] Compatibility issue. Fertility Mode+ is detected but pergnancy faction is None.")
				endif

				debugTrace(" Check Pregnant by Fertility Mode Plus: " + bIsPregnant)

			else
				spell FertilityModePregnancySpell1 = StorageUtil.GetFormValue(none, "_SLS_getFertilityModePregnancySpell1") as Spell
				spell FertilityModePregnancySpell2 = StorageUtil.GetFormValue(none, "_SLS_getFertilityModePregnancySpell2") as Spell
				spell FertilityModePregnancySpell3 = StorageUtil.GetFormValue(none, "_SLS_getFertilityModePregnancySpell3") as Spell
				debugTrace(" Check FertilityModePregnancySpell1: " + kActor.HasSpell(FertilityModePregnancySpell1))
				debugTrace(" Check FertilityModePregnancySpell2: " + kActor.HasSpell(FertilityModePregnancySpell2))
				debugTrace(" Check FertilityModePregnancySpell3: " + kActor.HasSpell(FertilityModePregnancySpell3)) 
				if (FertilityModePregnancySpell1 != none)
					bIsPregnant = kActor.HasSpell(FertilityModePregnancySpell1)
				endif
				if (FertilityModePregnancySpell2 != none) && (!bIsPregnant)
					bIsPregnant = kActor.HasSpell(FertilityModePregnancySpell2)
				endif
				if (FertilityModePregnancySpell3 != none) && (!bIsPregnant)
					bIsPregnant = kActor.HasSpell(FertilityModePregnancySpell3)
				endif
				debugTrace(" Check Pregnant by Fertility Mode: " + bIsPregnant)
			endif

		endIf
	endIf
	return bIsPregnant
endFunction
 

bool function isPregnantByEstrusChaurus(actor kActor)
	bIsPregnant = False
	if kActor && kActor != none
		if (StorageUtil.GetIntValue(none, "_SLS_isEstrusChaurusON") ==  1) 
			spell ChaurusBreeder = StorageUtil.GetFormValue(none, "_SLS_getEstrusChaurusBreederSpell") as Spell
			if (ChaurusBreeder != none)
				bIsPregnant = kActor.HasSpell(ChaurusBreeder)
			endif
		endIf
	endIf
	debugTrace(" Check Pregnant by Estrus Chaurus: " + bIsPregnant)
	return bIsPregnant
endFunction

; Uses the daily cached result from updatePregnancyState(); falls back to a live check for actors never polled
bool function isPregnantByEstrusChaurusCached(actor kActor)
	if kActor && StorageUtil.HasIntValue(kActor, "_SLH_iPregnancyCheckDate")
		return StorageUtil.GetIntValue(kActor, "_SLH_isPregnantByChaurus") == 1
	endIf
	return isPregnantByEstrusChaurus(kActor)
endFunction

bool function isExternalChangeModActive(actor kActor)
	bIsPregnant = false
	bool bIsActorWeigth = false
	bool bIsExternalChanges = false
	Float fCurrentWeight
	Actor kPlayer = Game.GetPlayer()

	debugTrace(" == Check External Body Changes: " + kActor)

	if kActor && kActor != none
		ActorBase pActorBase = kActor.GetActorBase()
		fCurrentWeight = pActorBase.GetWeight()
		bIsPregnant = (StorageUtil.GetIntValue(kActor, "_SLH_isPregnant") == 1)
		bIsActorWeigth = ((fCurrentWeight!=StorageUtil.GetFloatValue(kActor, "_SLH_fWeight")) && (StorageUtil.GetFloatValue(kActor, "_SLH_fManualWeightChange") == -1))
	endIf

	bIsPregnant = bIsPregnant || ((StorageUtil.GetIntValue(kPlayer, "PSQ_SuccubusON") == 1) && (StorageUtil.GetIntValue(kPlayer, "PSQ_SoulGemPregnancyON") == 1))
	StorageUtil.SetIntValue(kActor, "_SLH_isPregnant", bIsPregnant as Int)

	bIsExternalChanges = bIsPregnant || (GV_changeOverrideToggle.GetValue() == 0) || bIsActorWeigth

	debugTrace(" bIsPregnant: " + bIsPregnant)
	debugTrace(" GV_changeOverrideToggle.GetValue(): " + GV_changeOverrideToggle.GetValue())
	debugTrace(" fCurrentWeight: " + fCurrentWeight)
	debugTrace(" _SLH_fWeight: " + StorageUtil.GetFloatValue(kActor, "_SLH_fWeight"))
	debugTrace(" _SLH_fManualWeightChange: " + StorageUtil.GetFloatValue(kActor, "_SLH_fManualWeightChange"))
	debugTrace(" bIsActorWeigth: " + bIsActorWeigth)
	debugTrace(" ==> External change flag: " + bIsExternalChanges)

	return bIsExternalChanges
endFunction

; YPS Fashion integration toggles (enabled unless explicitly turned off in the MCM)
String Function ypsMakeupConfigKey() Global
	Return "_SLH_iUseYpsMakeup"
EndFunction

String Function ypsHairColorConfigKey() Global
	Return "_SLH_iUseYpsHairColor"
EndFunction

Bool Function isYpsMakeupEnabled() Global
	Return StorageUtil.GetIntValue(none, ypsMakeupConfigKey(), 1) == 1
EndFunction

Bool Function isYpsHairColorEnabled() Global
	Return StorageUtil.GetIntValue(none, ypsHairColorConfigKey(), 1) == 1
EndFunction

; Bathing in Skyrim (Renewed) integration - removes dirt without a hard dependency.
; The event payload must match mzinBatheQuest.OnBiS_WashActor exactly or SKSE will not dispatch it:
; (Form akDirtyActor, Form akWashProp, Bool abDoShower, Bool abDoPlayerTeammates, Bool abDoAnimate, Bool abFullClean)
Bool Function washActorBiS(Actor kActor, Bool bAnimate = false, Bool bFullClean = true) Global
	If !kActor
		Return false
	EndIf

	Int iWashEvent = ModEvent.Create("BiS_WashActor")
	If !iWashEvent
		Debug.Trace("[SLH] BiS_WashActor event could not be created for " + kActor)
		Return false
	EndIf

	ModEvent.PushForm(iWashEvent, kActor as Form)
	ModEvent.PushForm(iWashEvent, None) ; no wash prop (soap)
	ModEvent.PushBool(iWashEvent, false) ; shower
	ModEvent.PushBool(iWashEvent, false) ; player teammates
	ModEvent.PushBool(iWashEvent, bAnimate)
	ModEvent.PushBool(iWashEvent, bFullClean)
	Return ModEvent.Send(iWashEvent)
EndFunction

function manageSexLabAroused(Actor kActor, int aiModRank = -1)
	if !kActor || kActor == none
		Return
	endIf
	
	Float fLibido = StorageUtil.GetFloatValue(kActor, "_SLH_fLibido" )  
	Float fSexDrive = StorageUtil.GetFloatValue(kActor, "_SLH_fHormoneSexDrive" ) / 11.0 ; between 0 and 9.0
	Float fArousalRateMod 
		
	If (GV_allowExhibitionist.GetValue() == 1)
		slaUtil.SetActorExhibitionist(kActor, False)
	endif
	
	; Base arousal modifier - reduced if no sex for a while
	; Libido an accumulation of sex drive hormones over time - regular sex means high libido / infrequent sex means low libido
	If (fLibido > 0)
		fArousalRateMod = fMin( fMax( fSexDrive , 0.1), 5.0)

		; Exhibitionist state is easier if player is in bimbo, succubus or pregnant state
		If (GV_allowExhibitionist.GetValue() == 1) && ((StorageUtil.GetIntValue(kActor, "_SLH_isPregnant") == 1) || (StorageUtil.GetIntValue(kActor, "_SLH_iBimbo") == 1) || (StorageUtil.GetIntValue(kActor, "_SLH_isSuccubus") == 1))
			If (fSexDrive >= 50)
				slaUtil.SetActorExhibitionist(kActor, True)
			EndIf
		else
			If (fSexDrive >= 80)
				slaUtil.SetActorExhibitionist(kActor, True)
			EndIf
		EndIf
	else
		fArousalRateMod = fMin( fMax( fSexDrive , 0.1), 1.0)

	EndIf

	; Special arousal rates for bimbo, succubus and pregnant states
	if (StorageUtil.GetIntValue(kActor, "_SLH_isSuccubus") == 1)
		fArousalRateMod = fMin( fMax( fSexDrive , 2.5), 9.0)
	EndIf

	if (StorageUtil.GetIntValue(kActor, "_SLH_isPregnant") == 1)
		fArousalRateMod = fMin( fMax( fSexDrive * 1.2, 1.1), 3.0)
	EndIf

	if ( StorageUtil.GetIntValue(kActor, "_SLH_isDrugged") == 1)
		fArousalRateMod = fMin( fMax( fSexDrive * 1.5, 1.1), 2.0)
	EndIf

	if (StorageUtil.GetIntValue(kActor, "_SLH_iBimbo") == 1) && ((GV_isGagEquipped.GetValue()==1) || (GV_isPlugEquipped.GetValue()==1))
		fArousalRateMod = fMin( fMax( fSexDrive * 4.0, 1.1), 5.0)

	Elseif (StorageUtil.GetIntValue(kActor, "_SLH_iBimbo") == 1)
		fArousalRateMod = fMin( fMax( fSexDrive * 2.0 , 1.1), 5.0)
	EndIf

	; Arousal modifier is modulated by Libido 
	fArousalRateMod = fArousalRateMod * (fLibido / 100.0)

	; Block arousal mod with max value set in MCM
	if (fArousalRateMod > StorageUtil.GetFloatValue(none, "_SLH_fArousalModMax"))
		fArousalRateMod = StorageUtil.GetFloatValue(none, "_SLH_fArousalModMax")
	Endif

	; Debug.Notification("[SLH] UpdateActorExposureRate:" + fArousalRateMod)
	Debug.Trace("[SLH] >>> UpdateActorExposureRate:" + fArousalRateMod)
	Debug.Trace("[SLH] >>> 		fLibido:" + fLibido)
	Debug.Trace("[SLH] >>> 		SexDrive:" + StorageUtil.GetFloatValue(kActor, "_SLH_fHormoneSexDrive" ))

	slaUtil.SetActorExposureRate(kActor, fArousalRateMod)
	
	cacheArousalStatus(kActor, slaUtil)

endFunction

; Snapshot current arousal (same value as the SLA/OSL HUD widget, not raw exposure) for status displays
function cacheArousalStatus(Actor kActor, slaFrameworkScr sla) global
	if !kActor || !sla
		Return
	endIf

	StorageUtil.SetIntValue(kActor, "_SLH_iArousal", sla.GetActorArousal(kActor))
	StorageUtil.SetFloatValue(kActor, "_SLH_fArousalRate", sla.GetActorExposureRate(kActor))
endFunction

function updateSexLabArousedExposure(Actor kActor, int iExposure)
	if !kActor || kActor == none
		Return
	endIf
	
	slaUtil.UpdateActorExposure(kActor, iExposure, " Updated from SL Hormones")
endFunction


int Function GetCurrentHourOfDay() 
 
	Float fCurrentHourOfDay = Utility.GetCurrentGameTime()
	fCurrentHourOfDay -= Math.Floor(fCurrentHourOfDay) ; Remove "previous in-game days passed" bit
	fCurrentHourOfDay *= 24 ; Convert from fraction of a day to number of hours
	Return fCurrentHourOfDay as Int
 
EndFunction

; ------- Bimbo thoughts


function tryRandomBimboThoughts(String sTag)
 	Actor PlayerActor = Game.GetPlayer()
	Float fClumsyMod = StorageUtil.GetFloatValue(PlayerActor, "_SLH_fBimboClumsyMod" ) 
	float bimboArousal = slaUtil.GetActorArousal(PlayerActor) as float
	Int iBimboThreshold ; = ((bimboArousal * fClumsyMod) as Int)
	Int iBimboThrottle = StorageUtil.GetIntValue(PlayerActor, "_SLH_iBimboThoughtsDelay")
	Int iHoursSinceLastSex

	if (iBimboThreshold < 10)
		iBimboThreshold = 10
	endif

	iHoursSinceLastSex = GetCurrentHourOfDay() - StorageUtil.GetIntValue(PlayerActor, "_SLH_iHourOfDaySinceLastSex") 
	iBimboThreshold = (iHoursSinceLastSex * ((10.0 * fClumsyMod) as Int)) 
	; Debug.Trace("[SLH] >>> iHoursSinceLastSex:" + iHoursSinceLastSex)
	; Debug.Trace("[SLH] >>> fClumsyMod:" + fClumsyMod)
	; Debug.Trace("[SLH] >>> chance of bimbo thoughts:" + iBimboThreshold)

	if (iCommentThrottle > iBimboThrottle) || (sTag == "now")
		if (Utility.RandomInt(0,100) < iBimboThreshold ) 
			; Debug.Trace("[SLH] Bimbo Thoughts:")
			; Debug.Trace("[SLH] fClumsyMod:" + fClumsyMod)
			; Debug.Trace("[SLH] bimboArousal:" + bimboArousal)
			; Debug.Trace("[SLH] iBimboThreshold:" + iBimboThreshold)
			; Debug.Notification("[SLH] iCommentThrottle:" + iCommentThrottle)

			bimboRandomThoughts(PlayerActor)
			iCommentThrottle = 0   
		else
			; debug.notification("X")	
		endif
	else
	    ; debug.notification("Bimbo arousal:" + bimboArousal)
	    ; debug.notification(".")
		iCommentThrottle = iCommentThrottle + 1
	endif
endfunction


function bimboForcedThoughts(actor bimbo, String sFirstPersonMessage, String sThirdPersonMessage)
	Int rollMessage 
	Int rollFirstPerson 
	String bimboMessage = ""
	Float fHormoneBimbo = StorageUtil.GetFloatValue(bimbo, "_SLH_fHormoneBimbo" ) 	
	Float fHormoneMetabolism = StorageUtil.GetFloatValue(bimbo, "_SLH_fHormoneMetabolism" ) 

	rollMessage = Utility.RandomInt(0,140)
	rollFirstPerson = Utility.RandomInt(0,100)

	;wait a little to show the messages, because on ragdoll the hud is hidden
	; Utility.Wait(2.0)

	If (StorageUtil.GetIntValue(bimbo, "_SLH_iShowStatus")==0)
		Return
	Endif

	; Under 50.0, no effect
	if (fHormoneBimbo<50.0)
		Return
	Endif

	SLH_Control.playRandomSound(bimbo)

	; Under 80.0, only play bimbo giggle
	if (fHormoneBimbo<80.0)
		Return
	Endif

	; Debug.Notification("[SLH] Bimbo First Person Roll: " + rollFirstPerson)
	; Debug.Notification("[SLH] Bimbo First Person: " + (StorageUtil.GetFloatValue(bimbo, "_SLH_fHormoneBimbo") as Int))

	If (rollFirstPerson <= (StorageUtil.GetFloatValue(bimbo, "_SLH_fHormoneBimbo") as Int))
		bimboMessage = sFirstPersonMessage
	else
		bimboMessage = sThirdPersonMessage
	endIf

	Debug.Notification(bimboMessage) ;temp messages

endfunction


function bimboRandomThoughts(actor bimbo)
	Int rollMessage 
	Int rollFirstPerson 
	String bimboMessage = ""
	String sCompulsion = "" ; Compulsive action tied to the selected thought (BIMBO_COMPULSION_*)
	Float fHormoneBimbo = StorageUtil.GetFloatValue(bimbo, "_SLH_fHormoneBimbo" ) 	
	Float fHormoneMetabolism = StorageUtil.GetFloatValue(bimbo, "_SLH_fHormoneMetabolism" ) 

	rollMessage = Utility.RandomInt(0,140)
	rollFirstPerson = Utility.RandomInt(0,100)

	SLH_Control.playRandomSound(bimbo)

	;wait a little to show the messages, because on ragdoll the hud is hidden
	; Utility.Wait(2.0)

	If (StorageUtil.GetIntValue(bimbo, "_SLH_iShowStatus")==0)
		Return
	Endif

	; Under 50.0, only play a moaning sound
	if (fHormoneBimbo<50.0)
		Return
	Endif

	; Debug.Notification("[SLH] Bimbo First Person Roll: " + rollFirstPerson)
	; Debug.Notification("[SLH] Bimbo First Person: " + (StorageUtil.GetFloatValue(bimbo, "_SLH_fHormoneBimbo") as Int))

	If (rollFirstPerson <= (StorageUtil.GetFloatValue(bimbo, "_SLH_fHormoneBimbo") as Int))
		; First person thought
		if bimbo.IsOnMount() 
			if (rollMessage >= 120)
				bimboMessage = "My tits are so bouncy!"
			elseif (rollMessage >= 110)
				bimboMessage = "Riding is making me jiggle!"
			elseif (rollMessage >= 100)
				bimboMessage = "All this riding is making me horny..."
			elseif (rollMessage >= 90)
				bimboMessage = "I wish my tits were even bigger..."
			elseif (rollMessage >= 80)
				bimboMessage = "Gotta keep my tits out, and my legs open!"
			elseif (rollMessage >= 70)
				bimboMessage = "I'd love to be riding someone's cock right now."
			elseif (rollMessage >= 60)
				bimboMessage = "My boobies are bouncing! *Giggle*"
			elseif (rollMessage >= 50)
				bimboMessage = "Riding is making me tingle!"
			elseif (rollMessage >= 40)
				bimboMessage = "Rub myself"
			elseif (rollMessage >= 30)
				bimboMessage = "Bounce more"
			elseif (rollMessage >= 20)
				bimboMessage = "Tits out, legs open. Good girl."
			elseif (rollMessage >= 10)
				bimboMessage = "I wanna ride a cock."
			else 
				bimboMessage = "*Giggle*"
			endIf

		elseif (SexLab.ValidateActor( bimbo) <= 0)
			if (rollMessage >= 120)
				bimboMessage = "I, like, love being a slut!"
			elseif (rollMessage >= 115)
				bimboMessage = "Pleasure is all that matters"
			elseif (rollMessage >= 110)
				bimboMessage = "I'm totally getting my brains fucked out."
			elseif (rollMessage >= 109)
				bimboMessage = "My mouth is for sucking, not for talking."
			elseif (rollMessage >= 107)
				bimboMessage = "My tits are for grabbing, not hiding."
			elseif (rollMessage >= 105)
				bimboMessage = "Always wet, always horny."
			elseif (rollMessage >= 100)
				bimboMessage = "Think less. Suck more."
			elseif (rollMessage >= 90)
				bimboMessage = "Good girls fuck! I'm a good girl."
			elseif (rollMessage >= 80)
				bimboMessage = "I'm, like, such a little slut!"
			elseif (rollMessage >= 70)
				bimboMessage = "I could fuck all day long!"
			elseif (rollMessage >= 60)
				bimboMessage = "I wish they'd fuck me harder!"
			elseif (rollMessage >= 50)
				bimboMessage = "Blondes really do have more fun!"
			elseif (rollMessage >= 40)
				bimboMessage = "I'm such a little flirt!"
			elseif (rollMessage >= 30)
				bimboMessage = "Good girls always put out!"
			elseif (rollMessage >= 20)
				bimboMessage = "I totally love being a sex toy!"
			else 
				bimboMessage = "I totally love being a fuck puppet."
			endIf


		elseif	bimbo.IsRunning() || bimbo.IsSprinting() 
			if (rollMessage >= 90)
				bimboMessage = "Gotta jiggle my tits, just like this!"
			elseif (rollMessage >= 50)
				bimboMessage = "Is running around like this wrecking my hair?"
				sCompulsion = BIMBO_COMPULSION_SLOWDOWN
			else 
				bimboMessage = "Gosh, I'm horny..."
			endIf

		elseif	bimbo.IsInCombat() 
			if (rollMessage >= 90)
				bimboMessage = "Maybe I'll get fucked if I surrender."
				sCompulsion = BIMBO_COMPULSION_SURRENDER
			elseif (rollMessage >= 70)
				bimboMessage = "I need to be fucked."
			elseif (rollMessage >=30) 
				bimboMessage = "I need a good pounding."
			else 
				bimboMessage = "*Giggle*"
			endIf
			
		elseif	bimbo.IsWeaponDrawn() 
			if (rollMessage >= 90)
				bimboMessage = "I would rather hold a dildo."
			elseif (rollMessage >= 70)
				bimboMessage = "I would rather hold a cock."
			elseif (rollMessage >= 40) 
				bimboMessage = "I would rather fuck someone."
			else
				bimboMessage = "*Giggle*"
			endIf

		elseif (StorageUtil.GetIntValue(bimbo, "_SD_iEnslaved") == 1) 
			if (rollMessage >= 90)
				bimboMessage = "Obedience is pleasure."
				sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 80)
				bimboMessage = "Obedience makes me free."
			elseif (rollMessage >= 70)
				bimboMessage = "Obedience is bliss."
				sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 60)
				bimboMessage = "Surrender."
			elseif (rollMessage >= 50)
				bimboMessage = "Obey."
			elseif (rollMessage >= 40)
				bimboMessage = "Good girls obey."
			else 
				bimboMessage = "Stop resisting."
			endIf

		else
			if (rollmessage >= 118)
				bimboMessage = "I don't want to think, I'm just a girl!"		
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 117)
				bimboMessage = "I'm just a sexy little toy!"
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 116)
				bimboMessage = "I just wanna flirt with all the boys!"
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 115)
				bimboMessage = "Thinking is like, totally hard..."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 114)
				bimboMessage = "I'm, like, just TOO cute in pink!"
			elseif (rollMessage >= 113)
				bimboMessage = "I'm such a little airhead!"
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 112)
				bimboMessage = "I could go for some yummy cock..."
				sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 111)
				bimboMessage = "Good girls always put out!"
				sCompulsion = BIMBO_COMPULSION_STRIP
			elseif (rollMessage >= 110)
				bimboMessage = "Good girls always swallow!"
				sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 109)
				bimboMessage = "Oh my gosh, this makeup is just TOO cute!"
			elseif (rollMessage >= 108)
				bimboMessage = "There's nothing better than being a giggly little slut!"
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 107)
				bimboMessage = "Giggling gets me so hot..."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 106)
				bimboMessage = "Being smart is, like, so totally boring!"
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 105)
				bimboMessage = "Should I do my hair?"
				sCompulsion = BIMBO_COMPULSION_HEADWEAR
			elseif (rollMessage >= 104)
				bimboMessage = "Please, somebody say I'm a good girl..."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 103)
				bimboMessage = "Would boys like me better if I giggled more?"
			elseif (rollMessage >= 102)
				bimboMessage = "Boys like dumb blondes!"
			elseif (rollMessage >= 101)
				bimboMessage = "I love being such a sexy little tramp!"
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 100)
                bimboMessage = "Show off my body, turn off my brain."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 99)
                bimboMessage = "I'm a Good Girl."                
            elseif (rollMessage >= 98)
                bimboMessage = "*Giggle*  Like, whatever he wants."
				sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 97)
                bimboMessage = "I love being a Good Girl."
				sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 96)
                bimboMessage = "I should, like, go make a guy happy."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 95)
                bimboMessage = "Who, like, wants to fuck me?"
                sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 94)
                bimboMessage = "Suck more cock."
				sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 93)
                bimboMessage = "Lick more pussy."
				sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 92)
                bimboMessage = "Think less, suck more."
				sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 91)
                bimboMessage = "I love being on my knees."
				sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 90)
                bimboMessage = "Spreading my legs is what I'm good for."
				sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 89)
                bimboMessage = "I'm a fuck toy."
				sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 88)
                bimboMessage = "I'm a fuck doll."
				sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 87)
                bimboMessage = "I'm a slut."
				sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 86)
                bimboMessage = "I'm a mindless toy."
				sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 85)
                bimboMessage = "Good Girls want cock."
				sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 84)
                bimboMessage = "Good Girls want pussy."
				sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 83)
                bimboMessage = "Good Girls want sex."
				sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 82)
                bimboMessage = "I love my huge tits."
				sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 81)
                bimboMessage = "My ass is jiggling.  I hope someone's looking."
				sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 80)
                bimboMessage = "I totally love my tan"
				sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 79)
                bimboMessage = "I love the way my heels make my butt sway."
            elseif (rollMessage >= 78)
                bimboMessage = "Good Girls have hot bodies like mine."
				sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 77)
                bimboMessage = "Blondes have more fun."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 76)
                bimboMessage = "I, like, need to check my hair."
                sCompulsion = BIMBO_COMPULSION_HEADWEAR
            elseif (rollMessage >= 75)
                bimboMessage = "Blondes are dumber."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 74)
                bimboMessage = "I love being blonde and stupid."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 73)
                bimboMessage = "I, like, need to check my makeup."
            elseif (rollMessage >= 72)
                bimboMessage = "I need more lipstick."
            elseif (rollMessage >= 71)
                bimboMessage = "I need more eye liner"
            elseif (rollMessage >= 70)
                bimboMessage = "I need to polish my nails."
                sCompulsion = BIMBO_COMPULSION_GLOVES
            elseif (rollMessage >= 69)
                bimboMessage = "I need to shave my pussy."
            elseif (rollMessage >= 68)
                bimboMessage = "Men love blondes"
            elseif (rollMessage >= 67)
                bimboMessage = "Wearing makeup makes me dumber."
            elseif (rollMessage >= 66)
                bimboMessage = "Shave my pussy, empty my mind."
            elseif (rollMessage >= 65)
                bimboMessage = "The smell of nail polish makes me dumber."
            elseif (rollMessage >= 64)
                bimboMessage = "The smell of nail polish makes me horny."
            elseif (rollMessage >= 63)
                bimboMessage = "Buy more makeup."
            elseif (rollMessage >= 62)
                bimboMessage = "Good Girls wear makeup."
            elseif (rollMessage >= 61)
                bimboMessage = "Good Girls keep their pussies shaved."
            elseif (rollMessage >= 60)
                bimboMessage = "Dumber is better."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 59)
                bimboMessage = "Thinking with my pussy."
				sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 58)
                bimboMessage = "Don't think."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 57)
                bimboMessage = "Good Girl."
            elseif (rollMessage >= 56)
                bimboMessage = "Giggles make my mind empty."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 55)
                bimboMessage = "Thinking, like, makes my head hurt."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 54)
                bimboMessage = "Good Girls don't think."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 53)
                bimboMessage = "Thoughts are just noise."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 52)
                bimboMessage = "Dumber is sexier."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 51)
                bimboMessage = "Men like dumb girls."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 50)
                bimboMessage = "I've fucked my mind away, and I love it."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 49)
                bimboMessage = "Think Pink."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 48)
                bimboMessage = "Wear Pink."
            elseif (rollMessage >= 47)
                bimboMessage = "Pink makes me dumber. I love it!"
            elseif (rollMessage >= 46)
                bimboMessage = "Pink is sexy."
            elseif (rollMessage >= 45)
                bimboMessage = "Pink is my favorite color."
            elseif (rollMessage >= 44)
                bimboMessage = "Pink makes me horny."
            elseif (rollMessage >= 43)
                bimboMessage = "Pink is a slutty color."
            elseif (rollMessage >= 42)
                bimboMessage = "Good Girls wear pink."
            elseif (rollMessage >= 41)
                bimboMessage = "Spread my legs."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 40)
                bimboMessage = "My pussy wants cock."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 39)
                bimboMessage = "I want a cock up my ass."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 38)
                bimboMessage = "Sexy is better."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 37)
                bimboMessage = "I wanna suck a cock."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 36)
                bimboMessage = "My pussy is free to use."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 35)
                bimboMessage = "My mouth is for cocksucking."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 34)
                bimboMessage = "I exist for pleasure."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 33)
                bimboMessage = "I'm a slut."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 32)
                bimboMessage = "Good Girls are sluts."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 31)
                bimboMessage = "Show off my body."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 30)
                bimboMessage = "Turn off my brain."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 29)
                bimboMessage = "Why do I have all this heavy armor?"
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 28)
                bimboMessage = "I need to be seen."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 27)
                bimboMessage = "Show more skin."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 26)
                bimboMessage = "I love being naked in public."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 25)
                bimboMessage = "Wear lingere...or nothing."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 24)
                bimboMessage = "Good Girls show off."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 23)
                bimboMessage = "Wear less."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 22)
                bimboMessage = "Skimpy clothes make my mind empty."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 21)
                bimboMessage = "I need high heels."
                sCompulsion = BIMBO_COMPULSION_SHOES
            elseif (rollMessage >= 20)
                bimboMessage = "My clothes show just how much of a slut I am."
            elseif (rollMessage >= 19)
                bimboMessage = "Thinking, like, makes my head hurt."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 18)
                bimboMessage = "Good Girls don't need to think."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 17)
                bimboMessage = "I want to obey."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 16)
                bimboMessage = "Men are like, so smart."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 15)
                bimboMessage = "I wanna listen to men."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 14)
                bimboMessage = "I'm not smart enough to decide."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 13)
                bimboMessage = "I love being a bimbo."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 12)
                bimboMessage = "I can't resist a man's voice."
                sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 11)
                bimboMessage = "Giggles make me horny."
                sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 10)
                bimboMessage = "Giggle more, think less."
                sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 9)
                bimboMessage = "Giggles are pretty."
                sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 8)
                bimboMessage = "Good Girls Giggle."
            elseif (rollMessage >= 7)
                bimboMessage = "*Giggle* Giggle my mind away. *Giggle*"
            elseif (rollMessage >= 6)
                bimboMessage = "I'd look good in a slave collar."
			else
				bimboMessage = "*Giggle*"
			endIf
		endif

	else
		; Third person thought
		If (SexLab.ValidateActor( bimbo) <= 0)
			if (rollMessage >= 90)
				bimboMessage = "You love being a slut."
			elseif (rollMessage >= 80)
				bimboMessage = "Pleasure is all you care about."
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 70)
				bimboMessage = "You want them to fuck you harder."
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 60)
				bimboMessage = "You are always horny."
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 50)
				bimboMessage = "You need to think less and suck more."
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 40)
				bimboMessage = "You desperately want to be a good girl."
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 30)
				bimboMessage = "You were made for sex."
                sCompulsion = BIMBO_COMPULSION_SEX
			else 
				bimboMessage = "Good girl.  You are a fuck puppet."
                sCompulsion = BIMBO_COMPULSION_SEX
			endIf

		elseif bimbo.IsOnMount() 
			if (rollMessage >= 120)
				bimboMessage = "You love watching your tits bounce."
			elseif (rollMessage >= 110)
				bimboMessage = "Riding is making you horny."
			elseif (rollMessage >= 100)
				bimboMessage = "The heat between your legs is becoming unbearable..."
			elseif (rollMessage >= 90)
				bimboMessage = "You wish your tits were even bigger."
			elseif (rollMessage >= 80)
				bimboMessage = "Always remember: tits out, legs open."
			elseif (rollMessage >= 70)
				bimboMessage = "You want to ride somebody's cock."
			elseif (rollMessage >= 60)
				bimboMessage = "Your boobies are bouncing!  Good Girl."
			elseif (rollMessage >= 50)
				bimboMessage = "Riding is making me tingle!"
			elseif (rollMessage >= 40)
				bimboMessage = "Rub yourself"
			elseif (rollMessage >= 30)
				bimboMessage = "Bounce more"
			elseif (rollMessage >= 20)
				bimboMessage = "Tits out, legs open. Good girl."
			else 
				bimboMessage = "You need to ride a cock."
			endIf

		elseif	bimbo.IsRunning() || bimbo.IsSprinting() 
			if (rollMessage >= 100)
				bimboMessage = "Remember to jiggle your tits just like this."
			elseif (rollMessage >= 80)
				bimboMessage = "Running will ruin your hairdo. You don't want that, do you?"
				sCompulsion = BIMBO_COMPULSION_SLOWDOWN
			elseif (rollMessage >= 50)
				bimboMessage = "You're just always so horny..."
			elseif (rollMessage >= 40)
				bimboMessage = "Jiggle your tits, just like this."
			elseif (rollMessage >= 20)
				bimboMessage = "Running is ruining your hair.  You should stop."
				sCompulsion = BIMBO_COMPULSION_SLOWDOWN
			else 
				bimboMessage = "You're so horny."
			endIf

		elseif	bimbo.IsInCombat() 
			if (rollMessage >= 120)
				bimboMessage = "You want to give up and hope that they will fuck you."
				sCompulsion = BIMBO_COMPULSION_SURRENDER
			elseif (rollMessage >= 100)
				bimboMessage = "You would rather be their submissive toy."
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 80) 
				bimboMessage = "You would rather let them have their way with you."
				sCompulsion = BIMBO_COMPULSION_SURRENDER
			elseif (rollMessage >= 60) 
				bimboMessage = "Maybe you will get fucked if you surrender."
				sCompulsion = BIMBO_COMPULSION_SURRENDER
			elseif (rollMessage >= 40)
				bimboMessage = "You need to be fucked."
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 20) 
				bimboMessage = "You need a good pounding."
                sCompulsion = BIMBO_COMPULSION_SEX
			else 
				bimboMessage = "*Giggle*"
			endIf
			
		elseif	bimbo.IsWeaponDrawn() 
			if (rollMessage >= 110)
				bimboMessage = "You would rather use both hands to cup your massive tits."
			elseif (rollMessage >= 100)
				bimboMessage = "You would rather be stroking a man's cock."
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 80) 
				bimboMessage = "Oh my gods... do Reguards have curved cocks too?"
			elseif (rollMessage >= 60) 
				bimboMessage = "You would rather hold a dildo."
			elseif (rollMessage >= 40)
				bimboMessage = "You would rather hold a cock."
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 20) 
				bimboMessage = "You would rather fuck someone."
                sCompulsion = BIMBO_COMPULSION_SEX
			else
				bimboMessage = "*Giggle*"
			endIf

		elseif (StorageUtil.GetIntValue(bimbo, "_SD_iEnslaved") == 1) 
			if (rollMessage >= 90)
				bimboMessage = "Obedience is pleasure."
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 80)
				bimboMessage = "Obedience makes you free."
			elseif (rollMessage >= 70)
				bimboMessage = "Obedience is bliss."
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 60)
				bimboMessage = "Surrender."
			elseif (rollMessage >= 50)
				bimboMessage = "Obey."
			elseif (rollMessage >= 40)
				bimboMessage = "Good girls obey."
			else 
				bimboMessage = "Stop resisting."
			endIf

		else
			if (rollmessage >= 136) 
				bimboMessage = "Giggles are pretty"
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 135)
				bimboMessage = "Thoughts are just noise"
                sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 134)
				bimboMessage = "Suck cock"
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 133)
				bimboMessage = "You are a mindless toy"
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 132)
				bimboMessage = "You are a cocksucker"
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 131)
				bimboMessage = "Good girls need cock"
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 130)
				bimboMessage = "Good girls suck"
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 129)
				bimboMessage = "You need to check your make up."
			elseif (rollMessage >= 128)
				bimboMessage = "Giggling makes you horny."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 127)
				bimboMessage = "Giggles make your mind empty"
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 126)
				bimboMessage = "Brains are for boys"
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 125)
				bimboMessage = "You need to check your hair."
				sCompulsion = BIMBO_COMPULSION_HEADWEAR
			elseif (rollMessage >= 124)
				bimboMessage = "You are a good girl."
			elseif (rollMessage >= 123)
				bimboMessage = "Giggle more"
			elseif (rollMessage >= 122)
				bimboMessage = "Dumber is better"
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 121)
				bimboMessage = "Sexy is better"
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 120)
                bimboMessage = "Show off your body, turn off your brain."
                sCompulsion = BIMBO_COMPULSION_STRIP
			elseif (rollMessage >= 119)
				bimboMessage = "You don't want to think, because you're just a girl."		
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 118)
				bimboMessage = "You are just a plaything."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 117)
				bimboMessage = "Boys will like you better if you giggle."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 116)
				bimboMessage = "Trying to think is hard and confusing."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 115)
				bimboMessage = "You look so much prettier in pink."
			elseif (rollMessage >= 114)
				bimboMessage = "You are nothing but an airhead."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 113)
				bimboMessage = "You want nothing more than to suck someone's cock."
				sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 112)
				bimboMessage = "You are just a walking, talking sex toy."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 111)
				bimboMessage = "Good girls know their place."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 110)
				bimboMessage = "You always want your makeup to be perfect."
			elseif (rollMessage >= 109)
				bimboMessage = "Giggling makes you horny."
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 108)
				bimboMessage = "You want to be somebody's submissive toy."
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 107)
				bimboMessage = "Thinking is for boys."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 106)
				bimboMessage = "Remember that blondes have more fun."
			elseif (rollMessage >= 105)
				bimboMessage = "You want to be a good girl."
			elseif (rollMessage >= 104)
				bimboMessage = "You want to flirt with every man you see."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
			elseif (rollMessage >= 103)
				bimboMessage = "Remember: boys don't like girls who are too smart."
			elseif (rollMessage >= 102)
				bimboMessage = "You want to be sexy for all the boys."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 101)
                bimboMessage = "You are a Good Girl."                
            elseif (rollMessage >= 100)
                bimboMessage = "Just giggle and nod."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 99)
                bimboMessage = "You love being a Good Girl."
                sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 98)
                bimboMessage = "Just giggle and beg for sex."
                sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 97)
                bimboMessage = "Stop adventuring, start fucking."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 96)
                bimboMessage = "Suck more cock."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 95)
                bimboMessage = "Lick more pussy."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 94)
                bimboMessage = "Think less, suck more."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 93)
                bimboMessage = "You like being on your knees."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 92)
                bimboMessage = "Spreading your legs is what you're good for."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 91)
                bimboMessage = "You are a fuck toy."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 90)
                bimboMessage = "You are a fuck doll."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 89)
                bimboMessage = "You are a slut."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 88)
                bimboMessage = "You are a mindless toy."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 87)
                bimboMessage = "Good Girls want cock."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 86)
                bimboMessage = "Good Girls want pussy."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 85)
                bimboMessage = "Good Girls want sex."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 84)
                bimboMessage = "You need bigger tits."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 83)
                bimboMessage = "Your ass should jiggle when you walk."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 82)
                bimboMessage = "You love your tan"
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 81)
                bimboMessage = "You love the way your heels make your butt sway."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 80)
                bimboMessage = "Good Girls have hot bodies like yours."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 79)
                bimboMessage = "Blondes have more fun."
            elseif (rollMessage >= 78)
                bimboMessage = "You need to check your hair."
                sCompulsion = BIMBO_COMPULSION_HEADWEAR
            elseif (rollMessage >= 77)
                bimboMessage = "Blondes are dumber."
            elseif (rollMessage >= 76)
                bimboMessage = "You love being blonde."
            elseif (rollMessage >= 75)
                bimboMessage = "You need to check your makeup."
            elseif (rollMessage >= 74)
                bimboMessage = "You need more lipstick."
            elseif (rollMessage >= 73)
                bimboMessage = "You need more eye liner"
            elseif (rollMessage >= 72)
                bimboMessage = "You need to polish your nails."
                sCompulsion = BIMBO_COMPULSION_GLOVES
            elseif (rollMessage >= 71)
                bimboMessage = "You need to shave your pussy."
            elseif (rollMessage >= 70)
                bimboMessage = "Men love blondes"
            elseif (rollMessage >= 69)
                bimboMessage = "Wearing makeup makes you dumber."
            elseif (rollMessage >= 68)
                bimboMessage = "Shave your pussy, empty your mind."
            elseif (rollMessage >= 67)
                bimboMessage = "The smell of nail polish makes you dumber."
            elseif (rollMessage >= 66)
                bimboMessage = "The smell of nail polish makes you horny."
            elseif (rollMessage >= 65)
                bimboMessage = "Buy more makeup."
            elseif (rollMessage >= 64)
                bimboMessage = "Good Girls wear makeup."
            elseif (rollMessage >= 63)
                bimboMessage = "Good Girls keep their pussies shaved."
            elseif (rollMessage >= 62)
                bimboMessage = "Dumber is better."
            elseif (rollMessage >= 61)
                bimboMessage = "Think with your pussy."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 60)
                bimboMessage = "Don't think."
            elseif (rollMessage >= 59)
                bimboMessage = "Good Girl."
            elseif (rollMessage >= 58)
                bimboMessage = "Giggles make your mind empty."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 57)
                bimboMessage = "You don't need to think."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 56)
                bimboMessage = "Good Girls don't think."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 55)
                bimboMessage = "Thoughts are just noise."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 54)
                bimboMessage = "Dumber is sexier."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 53)
                bimboMessage = "Men like dumb girls."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 52)
                bimboMessage = "Go fuck your mind away."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 51)
                bimboMessage = "Think Pink."
            elseif (rollMessage >= 50)
                bimboMessage = "Wear Pink."
            elseif (rollMessage >= 49)
                bimboMessage = "Pink makes you dumber."
            elseif (rollMessage >= 48)
                bimboMessage = "Pink is sexy."
            elseif (rollMessage >= 47)
                bimboMessage = "Pink is your favorite color."
            elseif (rollMessage >= 46)
                bimboMessage = "Pink makes you horny."
            elseif (rollMessage >= 45)
                bimboMessage = "Pink is a slutty color."
            elseif (rollMessage >= 44)
                bimboMessage = "Good Girls wear pink."
            elseif (rollMessage >= 43)
                bimboMessage = "Spread your legs."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 42)
                bimboMessage = "Your pussy wants cock."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 41)
                bimboMessage = "You want a cock up your ass."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 40)
                bimboMessage = "Sexy is better."
            elseif (rollMessage >= 39)
                bimboMessage = "You should be sucking a cock."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 38)
                bimboMessage = "Your pussy is free to use."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 37)
                bimboMessage = "Your mouth is for cocksucking."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 36)
                bimboMessage = "You exist for pleasure."
                sCompulsion = BIMBO_COMPULSION_SEX
            elseif (rollMessage >= 35)
                bimboMessage = "You're a slut."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 34)
                bimboMessage = "Good Girls are sluts."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 33)
                bimboMessage = "Show off your body."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 32)
                bimboMessage = "Turn off your brain."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 31)
                bimboMessage = "Get rid of your armor."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 30)
                bimboMessage = "You need to be seen."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 29)
                bimboMessage = "Show more skin."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 28)
                bimboMessage = "You love being naked in public."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 27)
                bimboMessage = "Wear lingerie...or nothing."
            elseif (rollMessage >= 26)
                bimboMessage = "Good Girls show off."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 25)
                bimboMessage = "Wear less."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 24)
                bimboMessage = "Skimpy clothes are best."
                sCompulsion = BIMBO_COMPULSION_STRIP
            elseif (rollMessage >= 23)
                bimboMessage = "You need high heels."
                sCompulsion = BIMBO_COMPULSION_SHOES
            elseif (rollMessage >= 22)
                bimboMessage = "You are such a slut in these clothes."
            elseif (rollMessage >= 21)
                bimboMessage = "Thinking makes your head hurt."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 20)
                bimboMessage = "Good Girls don't need to think."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 19)
                bimboMessage = "You need to obey."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 18)
                bimboMessage = "Listen to men."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 17)
                bimboMessage = "Men will think for you."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 16)
                bimboMessage = "You're not smart enough to decide."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 15)
                bimboMessage = "You can't resist a man's voice."
                sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 14)
                bimboMessage = "Giggles make you horny."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 13)
                bimboMessage = "Giggle more, think less."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 12)
                bimboMessage = "Giggles are pretty."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 11)
                bimboMessage = "Good Girls Giggle."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 10)
                bimboMessage = "Giggle your mind away."
				sCompulsion = BIMBO_COMPULSION_BEGFORSEX
            elseif (rollMessage >= 9)                
				bimboMessage = "It's fun to be a slut"
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 8)
				bimboMessage = "Pleasure is all that matters"
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 7)
				bimboMessage = "Get your brain fucked out now"
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 6)
				bimboMessage = "Keep yourself wet"
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 5)
				bimboMessage = "Think less. Suck more."
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 4)
				bimboMessage = "Good girls fuck!"
                sCompulsion = BIMBO_COMPULSION_SEX
			elseif (rollMessage >= 3)				
				bimboMessage = "Pink is for girls, brains are for boys."		
			elseif (rollMessage >= 2)
				bimboMessage = "You are a fuck doll"
                sCompulsion = BIMBO_COMPULSION_SEX
			else
				bimboMessage = "*Giggle*"
			endIf
		endif
	endIf

	Debug.Notification(bimboMessage) ;temp messages

	If sCompulsion != ""
		tryBimboCompulsion(bimbo, sCompulsion)
	EndIf
endfunction


;===========================================================================
; ------- Bimbo compulsions
; Selected bimbo thoughts carry a compulsive action that is triggered when the
; thought appears (see sCompulsion in bimboRandomThoughts, and sHandsCompulsion
; in SLH_QST_BimboAlias.randomBimboHandsMessage):
; - BIMBO_COMPULSION_STRIP      go topless
; - BIMBO_COMPULSION_SEX        beg the nearest valid NPC for sex
; - BIMBO_COMPULSION_SURRENDER  sheathe weapon and surrender to the aggressor (combat)
; - BIMBO_COMPULSION_SLOWDOWN   short movement debuff (running)
; - BIMBO_COMPULSION_BEGFORSEX  unlock the 'Beg for sex' dialogues for a while
;                               (see SLH_fctBimboBegForSex)
; - BIMBO_COMPULSION_GLOVES     remove gloves (nails)
; - BIMBO_COMPULSION_SHOES      remove shoes (heels)
; - BIMBO_COMPULSION_HEADWEAR   remove hats or helmets (hair)
;
; tryBimboCompulsion only applies safeguards (config, busy state, anti-spam).
; BIMBO_COMPULSION_BEGFORSEX only toggles a dialogue option, so it skips the
; busy state and anti-spam checks.
;
; Config (StorageUtil on none):
;   _SLH_iBimboCompulsionON   Int   (default 0)
;
; Mod event sent on surrender (sender = bimbo): SLHBimboSurrender
;===========================================================================

String Property BIMBO_COMPULSION_STRIP = "Strip" AutoReadOnly Hidden
String Property BIMBO_COMPULSION_SEX = "BegForSex" AutoReadOnly Hidden
String Property BIMBO_COMPULSION_SURRENDER = "Surrender" AutoReadOnly Hidden
String Property BIMBO_COMPULSION_SLOWDOWN = "StopRunning" AutoReadOnly Hidden
String Property BIMBO_COMPULSION_BEGFORSEX = "BegForSexDialogue" AutoReadOnly Hidden
String Property BIMBO_COMPULSION_GLOVES = "RemoveGloves" AutoReadOnly Hidden
String Property BIMBO_COMPULSION_SHOES = "RemoveShoes" AutoReadOnly Hidden
String Property BIMBO_COMPULSION_HEADWEAR = "RemoveHeadwear" AutoReadOnly Hidden

Float Property BIMBO_COMPULSION_MIN_HORMONE = 50.0 AutoReadOnly Hidden
Float Property BIMBO_COMPULSION_COOLDOWN_HOURS = 1.0 AutoReadOnly Hidden
Float Property BIMBO_COMPULSION_PARTNER_RADIUS = 2000.0 AutoReadOnly Hidden
Float Property BIMBO_COMPULSION_AGGRESSOR_RADIUS = 2000.0 AutoReadOnly Hidden
Float Property BIMBO_COMPULSION_SLOWDOWN_SPEED = 50.0 AutoReadOnly Hidden
Float Property BIMBO_COMPULSION_SLOWDOWN_SECONDS = 6.0 AutoReadOnly Hidden

Bool bBimboCompulsionActive = False

String Function bimboCompulsionConfigKey() Global
	Return "_SLH_iBimboCompulsionON"
EndFunction

Bool Function isBimboCompulsionEnabled() Global
	Return StorageUtil.GetIntValue(none, bimboCompulsionConfigKey(), 0) == 1
EndFunction

; Safeguards around the compulsion attached to a bimbo thought
function tryBimboCompulsion(Actor bimbo, String sCompulsion)
	If !bimbo || (sCompulsion == "")
		Return
	EndIf

	; Safety net in case a previous slowdown was interrupted (save/load, crash)
	If !bBimboCompulsionActive
		restoreBimboCompulsionSlowdown(bimbo)
	EndIf

	If !isBimboCompulsionEnabled() || (StorageUtil.GetIntValue(bimbo, "_SLH_iBimbo") != 1)
		Return
	EndIf

	If StorageUtil.GetFloatValue(bimbo, "_SLH_fHormoneBimbo") < BIMBO_COMPULSION_MIN_HORMONE
		Return
	EndIf

	; Only toggles a dialogue option: allowed in any situation, and kept out of the anti-spam cooldown
	If sCompulsion == BIMBO_COMPULSION_BEGFORSEX
		If bimboCompulsionUnlockBegForSex(bimbo)
			SLH_Control.playGiggle(bimbo)
		EndIf
		Return
	EndIf

	If isBimboBusy(bimbo)
		debugTrace(" Bimbo compulsion aborted (busy): " + sCompulsion)
		Return
	EndIf

	; Anti-spam: one compulsion at a time, then a cooldown
	Float fNow = Utility.GetCurrentGameTime()
	Float fLast = StorageUtil.GetFloatValue(bimbo, "_SLH_fBimboCompulsionLast", -1.0)
	If bBimboCompulsionActive || ((fLast >= 0.0) && (((fNow - fLast) * 24.0) < BIMBO_COMPULSION_COOLDOWN_HOURS))
		debugTrace(" Bimbo compulsion aborted (cooldown): " + sCompulsion)
		Return
	EndIf

	bBimboCompulsionActive = True
	If bimboCompulsion(bimbo, sCompulsion)
		StorageUtil.SetFloatValue(bimbo, "_SLH_fBimboCompulsionLast", fNow)
		SLH_Control.playGiggle(bimbo)
	EndIf
	bBimboCompulsionActive = False
endFunction

; Riding, in a SexLab scene, in furniture/animation, scripted scene, in dialogue, or player controls locked
Bool function isBimboBusy(Actor bimbo)
	If bimbo.IsDead() || bimbo.IsOnMount() || bimbo.IsBleedingOut() || bimbo.IsInKillMove()
		Return True
	EndIf

	If SexLab.IsActorActive(bimbo) || (SexLab.ValidateActor(bimbo) <= 0)
		Return True
	EndIf

	If (bimbo.GetSitState() != 0) || (bimbo.GetCurrentScene() != None) || Utility.IsInMenuMode()
		Return True
	EndIf

	; The Dialogue Menu does not pause the game, so IsInMenuMode() misses it
	If UI.IsMenuOpen("Dialogue Menu") || bimbo.IsInDialogueWithPlayer()
		Return True
	EndIf

	If (bimbo == Game.GetPlayer()) && !Game.IsMovementControlsEnabled()
		Return True
	EndIf

	Return False
endFunction

; Performs the compulsion attached to a thought. Returns True if an action was performed.
Bool function bimboCompulsion(Actor bimbo, String sCompulsion)
	If sCompulsion == BIMBO_COMPULSION_STRIP
		Return bimboCompulsionStrip(bimbo)
	ElseIf sCompulsion == BIMBO_COMPULSION_SEX
		Return bimboCompulsionBegForSex(bimbo)
	ElseIf sCompulsion == BIMBO_COMPULSION_SURRENDER
		Return bimboCompulsionSurrender(bimbo)
	ElseIf sCompulsion == BIMBO_COMPULSION_SLOWDOWN
		Return bimboCompulsionStopRunning(bimbo)
	ElseIf sCompulsion == BIMBO_COMPULSION_BEGFORSEX
		Return bimboCompulsionUnlockBegForSex(bimbo)
	ElseIf sCompulsion == BIMBO_COMPULSION_GLOVES
		Return bimboCompulsionRemoveGloves(bimbo)
	ElseIf sCompulsion == BIMBO_COMPULSION_SHOES
		Return bimboCompulsionRemoveShoes(bimbo)
	ElseIf sCompulsion == BIMBO_COMPULSION_HEADWEAR
		Return bimboCompulsionRemoveHeadwear(bimbo)
	EndIf

	debugTrace(" Unknown bimbo compulsion: " + sCompulsion)
	Return False
endFunction

; Go topless - remove body armor (slot 32) and chest undergarment (slot 56)
Bool function bimboCompulsionStrip(Actor bimbo)
	If bimbo.IsInCombat()
		Return False
	EndIf

	Bool bStripped = False

	If unequipBimboSlot(bimbo, 0x00000004)
		bStripped = True
	EndIf
	If unequipBimboSlot(bimbo, 0x04000000)
		bStripped = True
	EndIf

	If bStripped
		SLH_fctBimboMindFog.showThought(bimbo, "Ugh, this is, like, way too much clothing! Tits out! *giggle*", "An irresistible urge makes you pull off your top and show off your body.")
		debugTrace(" Bimbo compulsion: strip")
	EndIf

	Return bStripped
endFunction

; Remove gloves (slot 33) to check on the nails
Bool function bimboCompulsionRemoveGloves(Actor bimbo)
	If bimbo.IsInCombat() || !unequipBimboSlot(bimbo, 0x00000008)
		Return False
	EndIf

	SLH_fctBimboMindFog.showThought(bimbo, "Ew, these gloves are, like, totally hiding my pretty nails!", "You can't help but pull off your gloves to check on your nails.")
	debugTrace(" Bimbo compulsion: remove gloves")
	Return True
endFunction

; Remove shoes (slot 37) - a bimbo only wants heels
Bool function bimboCompulsionRemoveShoes(Actor bimbo)
	If bimbo.IsInCombat() || !unequipBimboSlot(bimbo, 0x00000080)
		Return False
	EndIf

	SLH_fctBimboMindFog.showThought(bimbo, "Ugh, these shoes are, like, so not cute! Where are my heels?", "These shoes are so unflattering. You kick them off without a second thought.")
	debugTrace(" Bimbo compulsion: remove shoes")
	Return True
endFunction

; Remove hats or helmets (slots 30 and 31) to show off the hair.
; Keyword check so wigs and hair-slot cosmetics are never removed.
Bool function bimboCompulsionRemoveHeadwear(Actor bimbo)
	If bimbo.IsInCombat()
		Return False
	EndIf

	Bool bRemoved = False

	If unequipBimboHeadwear(bimbo, 0x00000001)
		bRemoved = True
	EndIf
	If unequipBimboHeadwear(bimbo, 0x00000002)
		bRemoved = True
	EndIf

	If bRemoved
		SLH_fctBimboMindFog.showThought(bimbo, "This, like, totally squashes my hair! Off it goes!", "You can't stand hiding your hair and pull off your headwear.")
		debugTrace(" Bimbo compulsion: remove headwear")
	EndIf

	Return bRemoved
endFunction

Bool function unequipBimboHeadwear(Actor bimbo, Int iSlotMask)
	Armor kItem = bimbo.GetWornForm(iSlotMask) as Armor
	If !kItem || !(formHasKeywordNamed(kItem, "ArmorHelmet") || formHasKeywordNamed(kItem, "ClothingHead"))
		Return False
	EndIf

	Return unequipBimboSlot(bimbo, iSlotMask)
endFunction

; Beg the nearest valid NPC for sex
Bool function bimboCompulsionBegForSex(Actor bimbo)
	If bimbo.IsInCombat()
		Return False
	EndIf

	Actor kPartner = SexLab.FindAvailableActor(bimbo as ObjectReference, BIMBO_COMPULSION_PARTNER_RADIUS, -1, bimbo)

	If !kPartner || kPartner.IsDead() || kPartner.IsHostileToActor(bimbo) || (SexLab.ValidateActor(kPartner) <= 0)
		debugTrace(" Bimbo compulsion aborted (no partner): beg for sex - found: " + kPartner)
		Return False
	EndIf

	SLH_fctBimboMindFog.showThought(bimbo, "I, like, totally need a cock right now... pretty please?", "You can't help yourself and beg " + kPartner.GetLeveledActorBase().GetName() + " for sex.")
	debugTrace(" Bimbo compulsion: beg for sex - partner: " + kPartner)

	Return SexLab.QuickStart(bimbo, kPartner) != None
endFunction

; Unlock the 'Beg for sex' dialogues for a while (dialogues are player only)
Bool function bimboCompulsionUnlockBegForSex(Actor bimbo)
	If (bimbo != Game.GetPlayer()) || !SLH_fctBimboBegForSex.openWindow()
		Return False
	EndIf

	SLH_fctBimboMindFog.showThought(bimbo, "I, like, totally have to ask the next cutie I talk to for a good fucking... *giggle*", "An irresistible urge makes you want to beg the next person you talk to for sex.")
	debugTrace(" Bimbo compulsion: beg for sex dialogues unlocked")
	Return True
endFunction

; Sheathe weapon and surrender to the aggressor
Bool function bimboCompulsionSurrender(Actor bimbo)
	If !bimbo.IsInCombat()
		Return False
	EndIf

	If bimbo.IsWeaponDrawn()
		bimbo.SheatheWeapon()
	EndIf

	SLH_fctBimboMindFog.showThought(bimbo, "Fighting is, like, so not sexy... maybe they'll fuck me if I give up?", "Your will to fight melts away. You lower your weapon and surrender.")

	Actor kAggressor = findBimboAggressor(bimbo)
	debugTrace(" Bimbo compulsion: surrender - aggressor: " + kAggressor)

	; Sanguine Debauchery+ surrender hook (sender = new master)
	If kAggressor
		kAggressor.SendModEvent("PCSubSurrender")
	EndIf

	bimbo.SendModEvent("SLHBimboSurrender")
	Return True
endFunction

; Short movement debuff
Bool function bimboCompulsionStopRunning(Actor bimbo)
	If !(bimbo.IsRunning() || bimbo.IsSprinting())
		Return False
	EndIf

	restoreBimboCompulsionSlowdown(bimbo)

	StorageUtil.SetFloatValue(bimbo, "_SLH_fBimboCompulsionSlowdown", BIMBO_COMPULSION_SLOWDOWN_SPEED)
	bimbo.ModActorValue("SpeedMult", -BIMBO_COMPULSION_SLOWDOWN_SPEED)
	refreshMovementSpeed(bimbo)

	SLH_fctBimboMindFog.showThought(bimbo, "Running is, like, totally ruining my hair! Slow down...", "Running will ruin your hairdo. You can't help but slow down.")
	debugTrace(" Bimbo compulsion: stop running")

	Utility.Wait(BIMBO_COMPULSION_SLOWDOWN_SECONDS)
	restoreBimboCompulsionSlowdown(bimbo)
	Return True
endFunction

function restoreBimboCompulsionSlowdown(Actor bimbo)
	Float fSlowdown = StorageUtil.GetFloatValue(bimbo, "_SLH_fBimboCompulsionSlowdown")
	If fSlowdown == 0.0
		Return
	EndIf

	bimbo.ModActorValue("SpeedMult", fSlowdown)
	StorageUtil.UnsetFloatValue(bimbo, "_SLH_fBimboCompulsionSlowdown")
	refreshMovementSpeed(bimbo)
endFunction

; SpeedMult changes only apply after a carry weight update
function refreshMovementSpeed(Actor kActor)
	kActor.ModActorValue("CarryWeight", 0.1)
	kActor.ModActorValue("CarryWeight", -0.1)
endFunction

Bool function unequipBimboSlot(Actor bimbo, Int iSlotMask)
	Armor kItem = bimbo.GetWornForm(iSlotMask) as Armor
	If !kItem || !canBimboStripItem(kItem)
		Return False
	EndIf

	bimbo.UnequipItem(kItem, False, True)
	Return True
endFunction

; Never strip items flagged as non-strippable or locked devices
Bool function canBimboStripItem(Armor kItem)
	Return !formHasKeywordNamed(kItem, "SexLabNoStrip") && !formHasKeywordNamed(kItem, "zad_Lockable") && !formHasKeywordNamed(kItem, "zad_QuestItem")
endFunction

Bool function formHasKeywordNamed(Form kForm, String sKeyword)
	Keyword kKeyword = Keyword.GetKeyword(sKeyword)
	Return kKeyword && kForm.HasKeyword(kKeyword)
endFunction

; GetCombatTarget() is unreliable for the player, so fall back to nearby actors targeting the bimbo
Actor function findBimboAggressor(Actor bimbo)
	Actor kAggressor = bimbo.GetCombatTarget()
	If kAggressor && !kAggressor.IsDead()
		Return kAggressor
	EndIf

	Int i = 0
	While i < 10
		kAggressor = Game.FindRandomActorFromRef(bimbo, BIMBO_COMPULSION_AGGRESSOR_RADIUS)
		If kAggressor && (kAggressor != bimbo) && !kAggressor.IsDead() && (kAggressor.GetCombatTarget() == bimbo)
			Return kAggressor
		EndIf
		i += 1
	EndWhile

	Return None
endFunction


; -------

Function debugTrace(string traceMsg)
	if (StorageUtil.GetIntValue(none, "_SLH_debugTraceON")==1)
		Debug.Trace("[SLH_fctUtil]" + traceMsg)
	endif
endFunction

