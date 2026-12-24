Scriptname SLP_fcts_utils extends Quest  

Import Utility
Import SKSE
zadLibs Property libs Auto
SexLabFrameWork Property SexLab Auto
slaUtilScr Property slaUtil  Auto  

Faction Property _SLP_ChaurusFriendlyFaction  Auto
Faction Property _SLP_SpiderFriendlyFaction  Auto
Faction Property _SLP_SprigganFriendlyFaction  Auto
Faction Property ChaurusFaction  Auto
Faction Property SpiderFaction  Auto
Faction Property SprigganFaction  Auto

Race Property ChaurusRace  Auto
Race Property ChaurusReaperRace  Auto  
Race Property SpiderRace  Auto
Race Property SpiderLargeRace  Auto
Race Property SprigganRace  Auto
Race Property SprigganMatronRace  Auto
Race Property SprigganEarthMotherRace  Auto
Race Property SprigganSwarmRace  Auto
Race Property SprigganBurntRace  Auto

Keyword Property _SLP_Parasite  Auto  

ImageSpaceModifier Property FalmerBlueImod  Auto  

; String                   Property NINODE_SCHLONG	 	= "NPC Genitals01 [Gen01]" AutoReadOnly
string                   Property SLH_KEY               = "SexLab-Parasites.esp" AutoReadOnly
String                   Property NINODE_SCHLONG	 			= "NPC GenitalsBase [GenBase]" AutoReadOnly
String                   Property NINODE_LEFT_BREAST    = "NPC L Breast" AutoReadOnly
String                   Property NINODE_LEFT_BREAST01  = "NPC L Breast01" AutoReadOnly
String                   Property NINODE_LEFT_BUTT      = "NPC L Butt" AutoReadOnly
String                   Property NINODE_RIGHT_BREAST   = "NPC R Breast" AutoReadOnly
String                   Property NINODE_RIGHT_BREAST01 = "NPC R Breast01" AutoReadOnly
String                   Property NINODE_RIGHT_BUTT     = "NPC R Butt" AutoReadOnly
String                   Property NINODE_SKIRT02        = "SkirtBBone02" AutoReadOnly
String                   Property NINODE_SKIRT03        = "SkirtBBone03" AutoReadOnly
String                   Property NINODE_BELLY          = "NPC Belly" AutoReadOnly
Float                    Property NINODE_MAX_SCALE      = 4.0 AutoReadOnly
Float                    Property NINODE_MIN_SCALE      = 0.1 AutoReadOnly

int                      Property SKEE_VERSION  = 1 AutoReadOnly


; NiOverride version data
int                      Property NIOVERRIDE_VERSION    = 4 AutoReadOnly
int                      Property NIOVERRIDE_SCRIPT_VERSION = 4 AutoReadOnly

; XPMSE version data
float                    Property XPMSE_VERSION         = 3.0 AutoReadOnly
float                    Property XPMSELIB_VERSION      = 3.0 AutoReadOnly


int Property MAX_PRESETS = 4 AutoReadOnly
int Property MAX_MORPHS = 19 AutoReadOnly

Bool Property isNiOInstalled Auto
Bool Property isSlifInstalled Auto


;------------------------------------------------------------------------------
Bool Function isInfected( Actor akActor )
	Bool isInfected = False

	; By order of complexity

	if (akActor && akActor.WornHasKeyword(_SLP_Parasite) )
		isInfected = True
	Endif

	Return isInfected
EndFunction


;------------------------------------------------------------------------------
; Linear growth shared by all parasites: 1.0 (no effect) at fProgress 0.0 up to fValueMax at fProgress 1.0
Float Function GetLinearNodeScale(Float fValueMax, Float fProgress)
	If (fValueMax <= 1.0) || (fProgress <= 0.0)
		Return 1.0
	ElseIf (fProgress > 1.0)
		fProgress = 1.0
	EndIf

	Return 1.0 + (fValueMax - 1.0) * fProgress
EndFunction

; Removes the parasite's own layer from the node (1.0 removes the NiOverride key)
Function ClearBodyChange(Actor kActor, String sParasite, String sBodyPart)
	ApplyBodyChange(kActor, sParasite, sBodyPart, 1.0, 1.0)
EndFunction

;------------------------------------------------------------------------------
Function ApplyBodyChange(Actor kActor, String sParasite, String sBodyPart, Float fValue=1.0, Float fValueMax=1.0)
  ActorBase pActorBase = kActor.GetActorBase()
 	Actor PlayerActor = Game.GetPlayer()
  String NiOString = "SLP_" + sParasite

	  
	Debug.Trace("[SLP]Receiving body change: " + sBodyPart)
	Debug.Trace("[SLP] 	Node string: " + sParasite)
	Debug.Trace("[SLP] 	Value: " + fValue)
	Debug.Trace("[SLP] 	Max node: " + fValueMax)

	if ( StorageUtil.GetIntValue(none, "_SLH_SlifON") == 0  )
		if (fValue < 1.0)
			fValue = 1.0     ; NiO node is reset with value of 1.0 - not 0.0!
		Endif		

		; A max below 1.0 means the setting is not initialized - clamping would shrink the node to nothing
		if (fValueMax >= 1.0) && (fValue > fValueMax)
			fValue = fValueMax
		Endif
	Endif

	; Parasites applies its own keyed layer on top of Hormones (NiOverride combines keys) instead of overwriting the shared Hormones value.
	; Defer to Hormones only when no layered backend is available (e.g. BodyMorphs only setups).
	Bool bLayeredBackendAvailable = (StorageUtil.GetIntValue(none, "_SLH_SlifON") == 1) || (StorageUtil.GetIntValue(none, "_SLH_NiNodeOverrideON") == 1)
	Bool bDeferToHormones = (!bLayeredBackendAvailable) && (StorageUtil.GetIntValue(none, "_SLH_iHormones")==1) && (kActor == PlayerActor)

	recordBodyChange(kActor, sParasite, sBodyPart, fValue, getBodyChangeBackend(kActor, sBodyPart, bDeferToHormones))

	If (bDeferToHormones)
		Debug.Trace("[SLP]    No layered backend - deferring to Hormones")

		if ( sBodyPart == "Breast"  )
			; StorageUtil.SetFloatValue(kActor, "_SLH_fBreast", fValue )  
			kActor.SendModEvent("SLHSetNiNode","Breast", fValue )  

		elseif ( sBodyPart == "Belly"  )
			; StorageUtil.SetFloatValue(kActor, "_SLH_fBelly", fValue ) 
			kActor.SendModEvent("SLHSetNiNode","Belly", fValue ) 

		elseif ( sBodyPart == "Butt"  )
			; StorageUtil.SetFloatValue(kActor, "_SLH_fButt", fValue )
			kActor.SendModEvent("SLHSetNiNode","Butt", fValue )
			  
		elseif ( sBodyPart == "Schlong"  )
			; StorageUtil.SetFloatValue(kActor, "_SLH_fSchlong", fValue )  
			kActor.SendModEvent("SLHSetNiNode","Schlong", fValue )
		endif

		; kActor.SendModEvent("SLHRefresh")

	else

		if (( sBodyPart == "Breast"  ) && (pActorBase.GetSex()==1)) ; Female change
			Debug.Trace("[SLP]    Applying breast change: " + NiOString)
			Debug.Trace("[SLP]    Value: " + fValue)

			if ( StorageUtil.GetIntValue(none, "_SLH_SlifON") == 1  )  
				SLIF_inflateMax(kActor, "slif_breast", fValue, fValueMax, NiOString)

			elseif ( StorageUtil.GetIntValue(none, "_SLH_NiNodeOverrideON") == 1  )
				XPMSELib.SetNodeScale(kActor, true, NINODE_LEFT_BREAST, fValue, NiOString)
				XPMSELib.SetNodeScale(kActor, true, NINODE_RIGHT_BREAST, fValue, NiOString)
			Endif

		Elseif (( sBodyPart == "Belly"  ) && (pActorBase.GetSex()==1)) ; Female change
			Debug.Trace("[SLP]    Applying belly change: " + NiOString)
			Debug.Trace("[SLP]    Value: " + fValue)

			if ( StorageUtil.GetIntValue(none, "_SLH_SlifON") == 1  )  
				SLIF_inflateMax(kActor, "slif_belly", fValue, fValueMax, NiOString)

			elseif ( StorageUtil.GetIntValue(none, "_SLH_NiNodeOverrideON") == 1  )
				XPMSELib.SetNodeScale(kActor, true, NINODE_BELLY, fValue, NiOString)
			Endif


		Elseif (( sBodyPart == "Butt"  )) 
			Debug.Trace("[SLP]    Applying butt change: " + NiOString)
			Debug.Trace("[SLP]    Value: " + fValue)

			if ( StorageUtil.GetIntValue(none, "_SLH_SlifON") == 1  )  
				SLIF_inflateMax(kActor, "slif_butt", fValue, fValueMax, NiOString)

			elseif ( StorageUtil.GetIntValue(none, "_SLH_NiNodeOverrideON") == 1  )
				XPMSELib.SetNodeScale(kActor, pActorBase.GetSex(), NINODE_LEFT_BUTT, fValue, NiOString)
				XPMSELib.SetNodeScale(kActor, pActorBase.GetSex(), NINODE_RIGHT_BUTT, fValue, NiOString)
			Endif


		Elseif (( sBodyPart == "Schlong"  ) ) 
			Debug.Trace("[SLP]    Applying schlong change: " + NiOString)
			Debug.Trace("[SLP]    Value: " + fValue)

			if ( StorageUtil.GetIntValue(none, "_SLH_SlifON") == 1  )  
				SLIF_inflateMax(kActor, "slif_schlong", fValue, fValueMax, NiOString)

			elseif ( StorageUtil.GetIntValue(none, "_SLH_NiNodeOverrideON") == 1  )
				XPMSELib.SetNodeScale(kActor, pActorBase.GetSex(), NINODE_SCHLONG, fValue, NiOString)
			Endif

		Endif
	endif

EndFunction

;------------------------------------------------------------------------------
; Body change registry - debug record of the layers each parasite applied (one entry per "Parasite:BodyPart")
String Property BODY_CHANGE_LIST = "_SLP_BodyChangeLayers" AutoReadOnly

; Mirrors the backend selection in ApplyBodyChange
String Function getBodyChangeBackend(Actor kActor, String sBodyPart, Bool bDeferToHormones)
	If (bDeferToHormones)
		Return "Hormones"
	ElseIf ((sBodyPart == "Breast") || (sBodyPart == "Belly")) && (kActor.GetActorBase().GetSex() != 1)
		Return "None (male)"
	ElseIf (StorageUtil.GetIntValue(none, "_SLH_SlifON") == 1)
		Return "SLIF"
	ElseIf (StorageUtil.GetIntValue(none, "_SLH_NiNodeOverrideON") == 1)
		Return "NiOverride"
	EndIf

	Return "None"
EndFunction

Function recordBodyChange(Actor kActor, String sParasite, String sBodyPart, Float fValue, String sBackend)
	String sEntry = sParasite + ":" + sBodyPart

	If (fValue == 1.0)
		StorageUtil.StringListRemove(kActor, BODY_CHANGE_LIST, sEntry, true)
		StorageUtil.UnsetFloatValue(kActor, BODY_CHANGE_LIST + "_value_" + sEntry)
		StorageUtil.UnsetStringValue(kActor, BODY_CHANGE_LIST + "_backend_" + sEntry)
	Else
		StorageUtil.StringListAdd(kActor, BODY_CHANGE_LIST, sEntry, false)
		StorageUtil.SetFloatValue(kActor, BODY_CHANGE_LIST + "_value_" + sEntry, fValue)
		StorageUtil.SetStringValue(kActor, BODY_CHANGE_LIST + "_backend_" + sEntry, sBackend)
	EndIf
EndFunction

Int Function getBodyChangeCount(Actor kActor)
	Return StorageUtil.StringListCount(kActor, BODY_CHANGE_LIST)
EndFunction

Bool Function hasBodyChange(Actor kActor, String sEntry)
	Return StorageUtil.StringListFind(kActor, BODY_CHANGE_LIST, sEntry) >= 0
EndFunction

; "Parasite - BodyPart"
String Function getBodyChangeLabel(Actor kActor, Int iIndex)
	String sEntry = StorageUtil.StringListGet(kActor, BODY_CHANGE_LIST, iIndex)
	Int iSeparator = StringUtil.Find(sEntry, ":")

	Return StringUtil.Substring(sEntry, 0, iSeparator) + " - " + StringUtil.Substring(sEntry, iSeparator + 1)
EndFunction

; Applied scale and backend, with the live NiOverride scale to confirm the layer is really on the skeleton
String Function getBodyChangeValue(Actor kActor, Int iIndex)
	String sEntry = StorageUtil.StringListGet(kActor, BODY_CHANGE_LIST, iIndex)
	Int iSeparator = StringUtil.Find(sEntry, ":")
	String sParasite = StringUtil.Substring(sEntry, 0, iSeparator)
	String sBodyPart = StringUtil.Substring(sEntry, iSeparator + 1)
	String sBackend = StorageUtil.GetStringValue(kActor, BODY_CHANGE_LIST + "_backend_" + sEntry)
	String sValue = formatDecimal(StorageUtil.GetFloatValue(kActor, BODY_CHANGE_LIST + "_value_" + sEntry)) + " " + sBackend

	If (sBackend == "NiOverride")
		String sNode = getBodyPartNode(sBodyPart)
		Bool bIsFemale = (sBodyPart == "Breast") || (sBodyPart == "Belly") || (kActor.GetActorBase().GetSex() == 1)

		If (NiOverride.HasNodeTransformScale(kActor, false, bIsFemale, sNode, "SLP_" + sParasite))
			sValue += " (live " + formatDecimal(NiOverride.GetNodeTransformScale(kActor, false, bIsFemale, sNode, "SLP_" + sParasite)) + ")"
		Else
			sValue += " (live MISSING)"
		EndIf
	EndIf

	Return sValue
EndFunction

; Two decimals - enough to read node scales and chances
String Function formatDecimal(Float fValue)
	Int iHundredths = Math.Floor(fValue * 100.0 + 0.5)
	String sDecimals = (iHundredths % 100) as String

	If (iHundredths % 100 < 10)
		sDecimals = "0" + sDecimals
	EndIf

	Return (iHundredths / 100) + "." + sDecimals
EndFunction

String Function getBodyPartNode(String sBodyPart)
	If (sBodyPart == "Breast")
		Return NINODE_RIGHT_BREAST
	ElseIf (sBodyPart == "Belly")
		Return NINODE_BELLY
	ElseIf (sBodyPart == "Butt")
		Return NINODE_RIGHT_BUTT
	ElseIf (sBodyPart == "Schlong")
		Return NINODE_SCHLONG
	EndIf

	Return ""
EndFunction

; -------------------------------------------------------
Bool Function checkIfSpider ( Actor akActor )
	Bool bIsSpider = False
	ActorBase akActorBase = akActor.GetLeveledActorBase() as ActorBase
	Race actorRace = akActorBase.GetRace()
	Actor kPlayer = Game.GetPlayer()
	; Race _SD_Race_FalmerFrozen = StorageUtil.GetFormValue(None, "_SD_Race_FalmerFrozen") as Race

	if (akActor) && (akActor != kPlayer)
		if (StorageUtil.GetIntValue( akActor, "_SLP_iDateSpiderRaceChecked")==0)
			StorageUtil.SetIntValue( akActor, "_SLP_iDateSpiderRaceChecked", Game.QueryStat("Days Passed"))

			Debug.Trace("[SLP]       actorRace.GetName(): " + actorRace.GetName())
			Debug.Trace("[SLP]       actorRace.GetName(): " + actorRace.GetName())

			bIsSpider = (actorRace == SpiderRace ) || (actorRace == SpiderLargeRace ) || (StringUtil.Find(actorRace.GetName(),"Spider")!= -1)

			StorageUtil.SetIntValue( akActor, "_SD_bIsSpider", bIsSpider as Int) 
		else
			bIsSpider = StorageUtil.GetIntValue( akActor, "_SD_bIsSpider") as Bool
		endIf
	EndIf
	
	Return bIsSpider
EndFunction

Bool Function checkIfChaurus ( Actor akActor )
	Bool bIsChaurus = False
	ActorBase akActorBase = akActor.GetLeveledActorBase() as ActorBase
	Race actorRace = akActorBase.GetRace()
	Actor kPlayer = Game.GetPlayer()
	; Race _SD_Race_FalmerFrozen = StorageUtil.GetFormValue(None, "_SD_Race_FalmerFrozen") as Race

	if (akActor) && (akActor != kPlayer)
		if (StorageUtil.GetIntValue( akActor, "_SLP_iDateChaurusRaceChecked")==0)
			StorageUtil.SetIntValue( akActor, "_SLP_iDateChaurusRaceChecked", Game.QueryStat("Days Passed"))

			Debug.Trace("[SLP]       actorRace.GetName(): " + actorRace.GetName())

			bIsChaurus = (actorRace == ChaurusRace ) || (actorRace == ChaurusReaperRace ) || (StringUtil.Find(actorRace.GetName(), "Chaurus")!= -1)

			StorageUtil.SetIntValue( akActor, "_SD_bIsChaurus", bIsChaurus as Int) 
		else
			bIsChaurus = StorageUtil.GetIntValue( akActor, "_SD_bIsChaurus") as Bool
		endIf
	EndIf
	
	Return bIsChaurus
EndFunction

Bool Function checkIfSpriggan ( Actor akActor )
	Bool bIsSpriggan = False
	ActorBase akActorBase = akActor.GetLeveledActorBase() as ActorBase
	Race actorRace = akActorBase.GetRace()
	Actor kPlayer = Game.GetPlayer()

	if (akActor)  && (akActor != kPlayer)
		if (StorageUtil.GetIntValue( akActor, "_SLP_iDateSprigganRaceChecked")==0)
			StorageUtil.SetIntValue( akActor, "_SLP_iDateSprigganRaceChecked", Game.QueryStat("Days Passed"))

			Debug.Trace("[SLP]       actorRace.GetName(): " + actorRace.GetName())

			bIsSpriggan = ( (akActor.GetRace() == SprigganRace) || (akActor.GetRace() == SprigganMatronRace) || (akActor.GetRace() == SprigganEarthMotherRace) || (akActor.GetRace() == SprigganSwarmRace) || (akActor.GetRace() == SprigganBurntRace) || (StringUtil.Find(actorRace.GetName(), "Spriggan")!= -1) )

			StorageUtil.SetIntValue( akActor, "_SD_bIsSpriggan", bIsSpriggan as Int) 
		else
			bIsSpriggan = StorageUtil.GetIntValue( akActor, "_SD_bIsSpriggan") as Bool
		endIf
	EndIf
	
	Return bIsSpriggan
EndFunction

Bool Function checkIfFriendlyFaction ( Actor akActor, String sFaction )
		Bool bSuccess = False
		
		if (sFaction == "Spider")
			bSuccess = akActor.IsInFaction(_SLP_SpiderFriendlyFaction)

		elseif (sFaction == "Chaurus")
			bSuccess = akActor.IsInFaction(_SLP_ChaurusFriendlyFaction)

		elseif (sFaction == "Spriggan")
			bSuccess = akActor.IsInFaction(_SLP_SprigganFriendlyFaction)

		endif

		return bSuccess
EndFunction

Function addToFriendlyFaction ( Actor akActor, String sFaction )
	
		if (sFaction == "Spider")
			akActor.AddToFaction(_SLP_SpiderFriendlyFaction)

		elseif (sFaction == "Chaurus")
			akActor.AddToFaction(_SLP_ChaurusFriendlyFaction)

		elseif (sFaction == "Spriggan")
			akActor.AddToFaction(_SLP_SprigganFriendlyFaction)

		endif

EndFunction

Function removeFromFriendlyFaction ( Actor akActor, String sFaction )
	
		if (sFaction == "Spider")
			akActor.RemoveFromFaction(_SLP_SpiderFriendlyFaction)

		elseif (sFaction == "Chaurus")
			akActor.RemoveFromFaction(_SLP_ChaurusFriendlyFaction)

		elseif (sFaction == "Spriggan")
			akActor.RemoveFromFaction(_SLP_SprigganFriendlyFaction)

		endif

EndFunction


;------------------------------------------------------------------------------

Bool function isFemale(actor kActor)
	return (kActor.GetActorBase().GetSex() == 1)
EndFunction

Bool function isMale(actor kActor)
	return !isFemale(kActor)
EndFunction

;------------------------------------------------------------------------------
bool function isPregnantByEstrusChaurus(actor kActor)
  spell  ChaurusBreeder 
  if (StorageUtil.GetIntValue(none, "_SLS_isEstrusChaurusON") ==  1) 
  	ChaurusBreeder = StorageUtil.GetFormValue(none, "_SLS_getEstrusChaurusBreederSpell") as Spell
  	if (ChaurusBreeder != none)
    	return kActor.HasSpell(ChaurusBreeder)
    endif
  endIf
  return false
endFunction

bool function isEstrusChaurusON()
	if (StorageUtil.GetFormValue(none, "_SLS_getEstrusChaurusBreederSpell")!=none)
		return true
	else
		return false
	endif
endFunction

; True when SexLab has at least one registered animation tagged 'Estrus' for the
; given actor count. Estrus Chaurus aborts with a fatal thread error when none exist.
Bool Function hasEstrusAnimations(Int iActorCount = 1)
	If (SexLab == None)
		Return False
	EndIf

	sslBaseAnimation[] anims = SexLab.GetAnimationsByTags(iActorCount, "Estrus")

	Return (anims && anims.Length > 0)
EndFunction

; True when Estrus Chaurus is detected and SexLab has 'Estrus' animations registered,
; i.e. Estrus attacks can play instead of falling back.
Bool Function isEstrusChaurusReady()
	Return isEstrusChaurusON() && hasEstrusAnimations(1)
EndFunction

; True when SexLab has at least one registered animation tagged 'Furo', i.e. the furo
; tub monster animations registered by the Zaz Animation Pack.
Bool Function hasFuroTubAnimations(Int iActorCount = 1)
	If (SexLab == None)
		Return False
	EndIf

	sslBaseAnimation[] anims = SexLab.GetAnimationsByTags(iActorCount, "Furo")

	Return (anims && anims.Length > 0)
EndFunction

; Starts the ZAP furo tub SexLab animation on kActor, optionally aligned on kCenterOn.
; Returns False when SexLab or the ZAP furo animations are unavailable, or when the actor
; cannot take part in a SexLab scene - callers can then use their own fallback.
Bool Function playFuroTubAnimation(Actor kActor, ObjectReference kCenterOn = None)
	If (kActor == None) || (SexLab == None)
		Return False
	EndIf

	sslBaseAnimation[] anims = SexLab.GetAnimationsByTags(1, "Furo")

	If (!anims) || (anims.Length == 0)
		Debug.Trace("[SLP] No SexLab animation registered with the 'Furo' tag - skipping furo tub animation")
		Return False
	EndIf

	If (SexLab.ValidateActor(kActor) <= 0)
		Debug.Trace("[SLP] Actor not ready - skipping furo tub animation")
		Return False
	EndIf

	Actor[] sexActors = new Actor[1]
	sexActors[0] = kActor

	Return (SexLab.StartSex(sexActors, anims, Victim = kActor, CenterOn = kCenterOn, AllowBed = False) >= 0)
EndFunction

;------------------------------------------------------------------------------
function SLIF_inflate(Actor kActor, String sKey, float value, String NiOString)
	int SLIF_event = ModEvent.Create("SLIF_inflate")
	If (SLIF_event)
		ModEvent.PushForm(SLIF_event, kActor)
		ModEvent.PushString(SLIF_event, "SexLab Parasites")
		ModEvent.PushString(SLIF_event, sKey)
		ModEvent.PushFloat(SLIF_event, value)
		ModEvent.PushString(SLIF_event, NiOString)
		ModEvent.Send(SLIF_event)
	EndIf
endFunction

function SLIF_setMax(Actor kActor, String sKey, float maximum)
	int SLIF_event = ModEvent.Create("SLIF_setMax")
	If (SLIF_event)
		ModEvent.PushForm(SLIF_event, kActor)
		ModEvent.PushString(SLIF_event, "SexLab Parasites")
		ModEvent.PushString(SLIF_event, sKey)
		ModEvent.PushFloat(SLIF_event, maximum)
		ModEvent.Send(SLIF_event)
	EndIf	
endFunction

function SLIF_inflateMax(Actor kActor, String sKey, float value, float maximum, String NiOString)
	SLIF_setMax(kActor, sKey, maximum)
	SLIF_inflate(kActor, sKey, value, NiOString)
endFunction


;------------------------------------------------------------------------------
Function FalmerBlue(Actor kActor, Actor kTarget)
	Actor PlayerActor = Game.GetPlayer()

	If (StorageUtil.GetIntValue(none, "_SLH_iHormones")==1)
		Int iFalmerSkinColor = Math.LeftShift(255, 24) + Math.LeftShift(100, 16) + Math.LeftShift(200, 8) + 255
		Float breastMod = 0.05
		Float weightMod = 2.0

		FalmerBlueImod.Apply( )

		If (Utility.RandomInt(0,100)>60)
			Int randomNum = Utility.RandomInt(0,100)
			If (randomNum>80)
				Debug.MessageBox("Glowing fluids spread from the Falmer's skin across yours like quicksilver, making your nipples stiffen and tingle painfully with poisonous throbs. ")
				breastMod = 0.5
				weightMod = 15.0
				if (StorageUtil.GetIntValue(PlayerActor, "_SLP_toggleHairloss" )==1)
					StorageUtil.SetIntValue(none, "_SLH_iForcedHairLoss", 1)
					kTarget.SendModEvent("SLHShaveHead")
				endif

			ElseIf (randomNum>60)
				Debug.MessageBox("The purpose of the glowing substance is clear to you now, fattening you up for breeding and turning you into an irresistible beacon for the Falmers and their pets.")
				breastMod = 0.25
				weightMod = 10.0
				if (StorageUtil.GetIntValue(PlayerActor, "_SLP_toggleHairloss" )==1)
					StorageUtil.SetIntValue(none, "_SLH_iForcedHairLoss", 1)
					kTarget.SendModEvent("SLHShaveHead")
				endif

			ElseIf (randomNum>40)
				Debug.Notification("Your skin burns under glowing droplets.")
				breastMod = 0.1
				weightMod = 5.0

			ElseIf (randomNum>20)
				Debug.Notification("The tingling over your skin is driving you mad.")
				breastMod = 0.25
				weightMod = 2.0

			EndIf

		EndIf

		if (StorageUtil.GetIntValue(PlayerActor, "_SLP_toggleSkinColorChanges" )==1)
			StorageUtil.SetIntValue(kTarget, "_SLH_iSkinColor", iFalmerSkinColor ) 
			; StorageUtil.SetFloatValue(kTarget, "_SLH_fBreast", StorageUtil.GetFloatValue(kTarget, "_SLH_fBreast" ) + breastMod ) 
			kTarget.SendModEvent("SLHSetNiNode","Breast", StorageUtil.GetFloatValue(kTarget, "_SLH_fBreast" ) + breastMod )  
			StorageUtil.SetFloatValue(kTarget, "_SLH_fWeight", StorageUtil.GetFloatValue(kTarget, "_SLH_fWeight" ) + weightMod ) 
			kTarget.SendModEvent("SLHRefresh")
			kTarget.SendModEvent("SLHRefreshColors")
		endif


		if (Utility.RandomInt(0,100)>90)
			SendModEvent("SLHModHormoneRandom", "Chaurus", 1.0)
		else
			SendModEvent("SLHModHormone", "Growth", 5.0)
			SendModEvent("SLHModHormone", "Female", 10.0)
			SendModEvent("SLHModHormone", "Male", -5.0)

			if (isFemale(kTarget))
				SendModEvent("SLHModHormone", "Metabolism", -15.0)
				SendModEvent("SLHModHormone", "Lactation", 5.0)
				SendModEvent("SLHModHormone", "Fertility", 5.0)
			else
				SendModEvent("SLHModHormone", "Metabolism", 15.0)
			endif
		endif
	Endif	
EndFunction

;------------------------------------------------------------------------------
int Function GetCurrentHourOfDay() 
 
	Float fCurrentHourOfDay = Utility.GetCurrentGameTime()
	fCurrentHourOfDay -= Math.Floor(fCurrentHourOfDay) ; Remove "previous in-game days passed" bit
	fCurrentHourOfDay *= 24 ; Convert from fraction of a day to number of hours
	Return fCurrentHourOfDay as Int
 
EndFunction

;------------------------------------------------------------------------------
; Wrapper functions for Arousal
Float Function GetActorArousal(Actor kActor)
	return slaUtil.GetActorArousal(kActor)
endFunction
;------------------------------------------------------------------------------

bool Function CheckXPMSERequirements(Actor akActor, bool isFemale)
    if (SKSE.GetPluginVersion("SKEE") >= SKEE_VERSION) ; SKEE detected - Skyrim SE
        return XPMSELib.CheckXPMSEVersion(akActor, isFemale, XPMSE_VERSION, true) && XPMSELib.CheckXPMSELibVersion(XPMSELIB_VERSION) && SKSE.GetPluginVersion("SKEE") >= SKEE_VERSION
    else
        return XPMSELib.CheckXPMSEVersion(akActor, isFemale, XPMSE_VERSION, true) && XPMSELib.CheckXPMSELibVersion(XPMSELIB_VERSION) && SKSE.GetPluginVersion("NiOverride") >= NIOVERRIDE_VERSION && NiOverride.GetScriptVersion() >= NIOVERRIDE_SCRIPT_VERSION
    endif
EndFunction

Function _resetParasiteSettings()
	Actor kPlayer = Game.GetPlayer()

	StorageUtil.SetIntValue(kPlayer, "_SLP_toggleSpiderEgg", 0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceSpiderEgg", 50.0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_bellyMaxSpiderEgg", 2.0 )

	StorageUtil.SetIntValue(kPlayer, "_SLP_toggleSpiderPenis", 0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceSpiderPenis", 10.0 )

	StorageUtil.SetIntValue(kPlayer, "_SLP_toggleChaurusWorm", 0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceChaurusWorm", 10.0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_buttMaxChaurusWorm", 2.0 )

	StorageUtil.SetIntValue(kPlayer, "_SLP_toggleChaurusWormVag", 0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceChaurusWormVag", 10.0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_bellyMaxChaurusWormVag", 2.0 )

	StorageUtil.SetIntValue(kPlayer, "_SLP_toggleEstrusTentacles", 0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceEstrusTentacles", 10.0 )

	StorageUtil.SetIntValue(kPlayer, "_SLP_toggleTentacleMonster", 0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceTentacleMonster", 30.0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_breastMaxTentacleMonster", 2.0 )

	StorageUtil.SetIntValue(kPlayer, "_SLP_toggleEstrusSlime", 0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceEstrusSlime", 10.0 )

	StorageUtil.SetIntValue(kPlayer, "_SLP_toggleEstrusOoze", 0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceEstrusOoze", 10.0 )

	StorageUtil.SetIntValue(kPlayer, "_SLP_toggleLivingArmor", 0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceLivingArmor", 30.0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_breastMaxLivingArmor", 2.0 )

	StorageUtil.SetIntValue(kPlayer, "_SLP_toggleFaceHugger", 0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceFaceHugger", 30.0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceFaceHuggerGag", 30.0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_bellyMaxFaceHugger", 2.0 )

	StorageUtil.SetIntValue(kPlayer, "_SLP_toggleBarnacles", 0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceBarnacles", 30.0 )

	StorageUtil.SetIntValue(kPlayer, "_SLP_toggleSprigganRootGag", 0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceSprigganRootGag", 10.0 )
	StorageUtil.SetIntValue(kPlayer, "_SLP_toggleSprigganRootArms", 0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceSprigganRootArms", 20.0 )
	StorageUtil.SetIntValue(kPlayer, "_SLP_toggleSprigganRootFeet", 0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceSprigganRootFeet", 30.0 )
	StorageUtil.SetIntValue(kPlayer, "_SLP_toggleSprigganRootBody", 0 )
	StorageUtil.SetFloatValue(kPlayer, "_SLP_chanceSprigganRootBody", 50.0 )

	SLP_fcts_flares.ResetFlareChanceDefaults(kPlayer)
EndFunction


