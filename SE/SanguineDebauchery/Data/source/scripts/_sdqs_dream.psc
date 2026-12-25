Scriptname _SDQS_dream extends Quest  Conditional

_SDQS_functions Property funct  Auto
_SDQS_fcts_outfit Property fctOutfit  Auto

ReferenceAlias Property _SDRAP_dreamer  Auto  
ReferenceAlias Property _SDRAP_enter  Auto  
ReferenceAlias Property _SDRAP_leave  Auto  
ReferenceAlias Property _SDRAP_naamah  Auto  
ReferenceAlias Property _SDRAP_meridiana  Auto  
ReferenceAlias Property _SDRAP_sanguine  Auto  
ReferenceAlias Property _SDRAP_sanguine_sam  Auto  
ReferenceAlias Property _SDRAP_sanguine_haelga  Auto  
ReferenceAlias Property _SDRAP_Sanguine_Svana  Auto  
ReferenceAlias Property _SDRAP_sanguine_m  Auto  
ReferenceAlias Property _SDRAP_sanguine_f Auto  
ReferenceAlias Property _SDRAP_nord_girl  Auto  
ReferenceAlias Property _SDRAP_imperial_man  Auto    
ReferenceAlias Property _SDRAP_eisheth  Auto  
ReferenceAlias Property _SDLA_safeHarbor  Auto  
ReferenceAlias Property _SDRAP_SuccubusPlayer  Auto  
ObjectReference Property _SD_SuccubusPlayerMarker  Auto  


Quest Property _SD_dream_destinations  Auto  
Quest Property SamQuest  Auto  
Quest Property HaelgaQuest  Auto  
Quest Property AliciaStartQuest Auto
_sdqs_dream_destinations property dreamDest Auto
SexLabFrameWork Property SexLab Auto

ObjectReference Property _SD_SafetyDest  Auto  
ObjectReference Property _SD_MoonshadowDest  Auto  

Outfit Property _SDO_sanguine_chosen  Auto  
Outfit Property _SDO_sanguine_gear  Auto  

Outfit Property _SDO_naked  Auto  

Armor Property _SDA_collar_blood  Auto  

Armor Property _SDA_bindings  Auto  

Armor Property _SDA_gag  Auto  

Armor Property _SDA_sanguine_chosen  Auto  


slaUtilScr Property slaUtil  Auto  
 
FormList Property _SD_sanguine_outfits  Auto  

Faction Property _SDP_BunkhouseFaction  Auto  

GlobalVariable Property _SDGVP_enslaved Auto
GlobalVariable Property _SDGVP_enslavedSpriggan Auto
GlobalVariable Property _SDGVP_gender_restrictions Auto
ObjectReference Property _SD_DremoraChallenger  Auto  
ObjectReference Property _SD_DremoraInvader  Auto  

ReferenceAlias Property _SDRAP_redguard_girl  Auto  

SPELL Property _SDSP_SanguineBound  Auto  

GlobalVariable Property _SDGVP_sanguine_blessing auto

ObjectReference[] Property MoonshadowRoseList  Auto  


Cell Property _SD_SanguineDreamworld  Auto  

; String                   Property NINODE_SCHLONG	 	= "NPC Genitals01 [Gen01]" AutoReadOnly
string                   Property SD_KEY               = "sanguinesDebauchery.esp" AutoReadOnly
String                   Property NINODE_SCHLONG	 	= "NPC GenitalsBase [GenBase]" AutoReadOnly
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


Int    iPlayerGender
Int    iSanguineGender
Actor kDreamer
ObjectReference kSafeHarbor 
ObjectReference kEnter
ObjectReference kLeave
Actor kNaamah
Actor kSanguine
Actor kSanguine_sam
Actor kSanguine_haelga
Actor kSanguine_svana
Actor kSanguine_m
Actor kSanguine_f
Actor kMeridiana
Actor kNordGirl
Actor kRedguardGirl
Actor kImperialMan
Actor kEisheth
Actor kSvana
Actor kHaelga
Actor kDremoraChallenger  
Actor kDremoraInvader
Actor kSuccubusPlayer
ObjectReference kSuccubusPlayerRef

Form fGagDevice = None
Bool bDeviousDeviceEquipped

Function sendDreamerBack( Int aiStage )
	Game.EnablePlayerControls( abMenu = True )

	While (SexLab.ValidateActor( SexLab.PlayerRef ) <= 0)
	;
	EndWhile

    Game.FadeOutGame(true, true, 5.0, 10.0)

	_relocateDreamer( aiStage )

	; Self.SetStage( aiStage )
	Utility.Wait( 5.0 )
EndFunction

; Defeat / abandonment ending: full fade to black, explicit message, then wake up at a random wilderness location.
; Blocks until the player is back in control at the new location.
Function leaveDreamerForDead( String asMessage )
	ImageSpaceModifier kFadeOut = Game.GetFormFromFile(0x000F756D, "Skyrim.esm") as ImageSpaceModifier ; FadeToBlackImod
	ImageSpaceModifier kFadeHold = Game.GetFormFromFile(0x000F756E, "Skyrim.esm") as ImageSpaceModifier ; FadeToBlackHoldImod
	ImageSpaceModifier kFadeBack = Game.GetFormFromFile(0x000F756F, "Skyrim.esm") as ImageSpaceModifier ; FadeToBlackBackImod

	; Wait for any running SexLab scene on the player to end
	While (SexLab.ValidateActor( SexLab.PlayerRef ) <= 0)
		Utility.Wait( 0.5 )
	EndWhile

	Debug.Trace("[_sdqs_dream] Left for dead - fading to black")
	Game.DisablePlayerControls(abMovement = True, abFighting = True, abCamSwitch = False, abLooking = True, abSneaking = True, abMenu = True, abActivate = True, abJournalTabs = False)
	kFadeOut.Apply()
	Utility.Wait( 2.5 )
	kFadeOut.PopTo( kFadeHold )

	_relocateDreamer( 50 ) ; 50 - random location
	Utility.Wait( 2.0 )

	; Utility.Wait does not advance while a menu is open, so this holds the black screen until the message is dismissed
	Debug.MessageBox( asMessage )
	Utility.Wait( 0.5 )

	Game.EnablePlayerControls()
	kFadeHold.PopTo( kFadeBack )
	Debug.Trace("[_sdqs_dream] Left for dead - fading back in")
EndFunction

Function _relocateDreamer( Int aiStage )
	kDreamer = Game.GetPlayer() as Actor
	kEnter = _SDRAP_enter.GetReference() as ObjectReference
	kLeave = _SDRAP_leave.GetReference() as ObjectReference

	StorageUtil.SetIntValue(none, "DN_ONOFF", 0)

	If ((aiStage == 10) || (aiStage == 15)) && (kEnter.GetDistance(kLeave)>200) && !(kLeave.getCurrentLocation().IsSameLocation(_SD_MoonshadowDest.getCurrentLocation())) ; sent back to where player started
		kDreamer.MoveTo( kLeave )
		Utility.Wait( 1.0 )
		kLeave.MoveTo( kEnter )
	ElseIf (aiStage == 25) || (aiStage == 99); safety destination from pulled chain
		kDreamer.MoveTo( _SD_SafetyDest )
		Utility.Wait( 1.0 )
		kLeave.MoveTo( kEnter )
	ElseIf (aiStage == 100); moonshadow soul garden
		initMoonshadow()
		kDreamer.MoveTo( _SD_MoonshadowDest )
		Utility.Wait( 1.0 )
		kLeave.MoveTo( kEnter )
	Else
		 _SD_dream_destinations.Start()
		dreamDest.getDestination()
		Utility.Wait( 1.0 )
	      _SD_dream_destinations.Stop()

		SendModEvent("SDDreamworldStop") 

		kSafeHarbor = _SDLA_safeHarbor.GetReference() as ObjectReference 

		Debug.Trace("[_sdqs_dream] Moving to safe harbor : " + kSafeHarbor)
		If (kSafeHarbor != None)
			Debug.Trace("[_sdqs_dream] Random pick : " + kSafeHarbor)
			kDreamer.MoveTo( kSafeHarbor )
			Utility.Wait( 1.0 )
			kLeave.MoveTo( kEnter )
		ElseIf (kEnter.GetDistance(kLeave)>2000)
			Debug.Trace("[_sdqs_dream] Last location : " + kSafeHarbor)
			kDreamer.MoveTo( kLeave )
			Utility.Wait( 1.0 )
			kLeave.MoveTo( kEnter )
		Else
			Debug.Trace("[_sdqs_dream] Safety dest - Honeybrew : " + kSafeHarbor)
			kDreamer.MoveTo( _SD_SafetyDest )
			Utility.Wait( 1.0 )
			kLeave.MoveTo( kEnter )
		EndIf

	EndIf
EndFunction

Event OnInit()
	Debug.Trace("[_SDRAS_dream] OnInit()")
	kDreamer = _SDRAP_dreamer.GetReference() as Actor
	kEnter = _SDRAP_enter.GetReference() as ObjectReference
	kLeave = _SDRAP_leave.GetReference() as ObjectReference
	kSanguine = _SDRAP_sanguine.GetReference() as Actor
	kNaamah = _SDRAP_naamah.GetReference() as Actor
	kMeridiana = _SDRAP_meridiana.GetReference() as Actor
	kNordGirl = _SDRAP_nord_girl.GetReference() as Actor
	kImperialMan = _SDRAP_imperial_man.GetReference() as Actor
	kEisheth = _SDRAP_eisheth.GetReference() as Actor
	kDremoraChallenger = _SD_DremoraChallenger as Actor
	kDremoraInvader = _SD_DremoraInvader as Actor
	kSuccubusPlayer = _SDRAP_SuccubusPlayer.GetReference() as Actor
EndEvent

Function positionVictims( Int aiStage )
	Int    iGenderRestrictions = _SDGVP_gender_restrictions.GetValue() as Int
	Int sanguineGenderMenu = StorageUtil.GetIntValue( kDreamer  , "_SD_iGenderSanguine" )

	; If (Game.GetPlayer().GetParentCell() == _SD_SanguineDreamworld)
	;	Debug.Trace("[_SDRAS_dream] Player already in Dreamworld - abort.")
	;	Return
	; Endif

	kDreamer = Game.GetPlayer() as Actor
	kEnter = _SDRAP_enter.GetReference() as ObjectReference
	kLeave = _SDRAP_leave.GetReference() as ObjectReference
	kNaamah = _SDRAP_naamah.GetReference() as Actor
	kMeridiana = _SDRAP_meridiana.GetReference() as Actor
	kNordGirl = _SDRAP_nord_girl.GetReference() as Actor
	kRedguardGirl = _SDRAP_redguard_girl.GetReference() as Actor
	kImperialMan = _SDRAP_imperial_man.GetReference() as Actor
	kEisheth = _SDRAP_eisheth.GetReference() as Actor
	kSanguine_m = _SDRAP_sanguine_m.GetReference() as Actor
	kSanguine_f = _SDRAP_sanguine_f.GetReference() as Actor
	kSanguine_sam = _SDRAP_sanguine_sam.GetReference() as Actor
	kSanguine_haelga = _SDRAP_sanguine_haelga.GetReference() as Actor
	kSanguine_svana = _SDRAP_sanguine_svana.GetReference() as Actor
	kDremoraChallenger = _SD_DremoraChallenger as Actor
	kDremoraInvader = _SD_DremoraInvader as Actor
	kSuccubusPlayer = _SDRAP_SuccubusPlayer.GetReference() as Actor
	kSuccubusPlayerRef=_SDRAP_SuccubusPlayer.GetReference()

	kDremoraChallenger.disable()
	kDremoraInvader.disable()

	If !(kSanguine_m as ObjectReference).IsDisabled()
		(kSanguine_m as ObjectReference).Disable()
	EndIf
	If !(kSanguine_f as ObjectReference).IsDisabled()
		(kSanguine_f as ObjectReference).Disable()
	EndIf
	If !(kSanguine_sam as ObjectReference).IsDisabled()
		(kSanguine_sam as ObjectReference).Disable()
	EndIf
	If !(kSanguine_haelga as ObjectReference).IsDisabled()
		(kSanguine_haelga as ObjectReference).Disable()
	EndIf
	; If !(kSanguine_svana as ObjectReference).IsDisabled() && (kSanguine_svana!=None)
	;	(kSanguine_svana as ObjectReference).Disable()
	; EndIf

	iPlayerGender  = kDreamer.GetLeveledActorBase().GetSex() as Int

	kSanguine = pickSanguineForm(sanguineGenderMenu, iGenderRestrictions, _SDRAP_sanguine.GetReference() as Actor)

	If (kSanguine == none)
		kSanguine = kSanguine_m
	Endif
	iSanguineGender  = kSanguine.GetLeveledActorBase().GetSex() as Int
	Debug.Trace("[_sdqs_dream] Sanguine form selected: " + kSanguine)

	_SDRAP_sanguine.ForceRefTo( kSanguine as ObjectReference )

	Utility.Wait(1.0)

	(kSanguine as ObjectReference).Enable()

	fctOutfit.setMasterGearByRace ( kSanguine, kDreamer  )
	StorageUtil.SetStringValue(kSanguine as Form, "_SD_sSlaveryTat", "Rose Stamp 1 (butt)" )
	StorageUtil.SetStringValue(kSanguine as Form, "_SD_sSlaveryTatType", "SD+" )
	fctOutfit.sendSlaveTatModEvent(kSanguine, "SD+","Rose Stamp 1 (butt)" )

	SendModEvent("SDInDreamworld") 
	SendModEvent("SDSanguineBlessingMod", "", 1)  

	kNaamah.EvaluatePackage()
	kMeridiana.EvaluatePackage()
	kEisheth.EvaluatePackage()
	kSanguine.EvaluatePackage()

	Utility.Wait(1.0)

	kMeridiana.MoveToMyEditorLocation()
	kEisheth.MoveToMyEditorLocation()
	kNordGirl.MoveToMyEditorLocation()
	kImperialMan.MoveToMyEditorLocation()
	kSanguine.MoveToMyEditorLocation()

	; if (Utility.RandomInt(0,100) > 95) && ( (_SDGVP_sanguine_blessing.GetValue() as Int) >10) 
	; 	kDremoraChallenger.MoveToMyEditorLocation()
	; 	kDremoraChallenger.enable()

	; 	if (kDremoraChallenger.IsDead() )
	; 		kDremoraChallenger.Resurrect()
	; 	EndIf
	; EndIf

	; if (Utility.RandomInt(0,100) > 95) && ( (_SDGVP_sanguine_blessing.GetValue() as Int) >5) 
	; 	kDremoraInvader.MoveToMyEditorLocation()
	; 	kDremoraInvader.enable()

	; 	if (kDremoraInvader.IsDead() )
	; 		kDremoraInvader.Resurrect()
	; 	EndIf
	; EndIf

	If (Self.GetStageDone(256))
		_SD_SuccubusPlayerMarker.enable()
		kSuccubusPlayerRef.MoveTo(_SD_SuccubusPlayerMarker)
		kSuccubusPlayer.SetOutfit(_SDO_sanguine_gear)
	Endif

	kDreamer.StopCombatAlarm()
	kDreamer.StopCombat()
	Utility.Wait(0.1)

	; Game.SetPlayerAIDriven(false)
	; Game.SetInCharGen(false, false, false)
	; Game.EnablePlayerControls() ; just in case	

	; Debug.SendAnimationEvent(Game.GetPlayer(), "IdleForceDefaultState")
	; Game.SetCameraTarget(Game.GetPlayer())

    ; Game.DisablePlayerControls(abMovement = false, abFighting = false, abCamSwitch = true, abMenu = false, abActivate = false, abJournalTabs = false, aiDisablePOVType = 1)
    ; Game.ForceThirdPerson()
    ; Game.ShowFirstPersonGeometry(false)
	; Utility.Wait(0.1)

    ; Game.EnablePlayerControls(abMovement = false, abFighting = false, abCamSwitch = true, abLooking = false, abSneaking = false, abMenu = false, abActivate = false, abJournalTabs = false, aiDisablePOVType = 1)
    ; Game.ShowFirstPersonGeometry(true)

	; Game.DisablePlayerControls( abMenu = True )
	SexLab.ActorLib.StripActor(kDreamer, DoAnimate= false)

	Utility.Wait(0.1)

	; kDreamer.resethealthandlimbs()
	_SDSP_SanguineBound.RemoteCast(kDreamer, kDreamer, kDreamer)

	; _SDSP_spent.Cast( kDreamer, kDreamer)

	StorageUtil.StringListAdd(kSanguine, "_DDR_DialogExclude", "SD+:Sanguine")
	StorageUtil.StringListAdd(kNordGirl, "_DDR_DialogExclude", "SD+:Sanguine")
	StorageUtil.StringListAdd(kRedguardGirl, "_DDR_DialogExclude", "SD+:Sanguine")

	Utility.Wait(1.0)

	kSanguine.StopCombatAlarm()
	kSanguine.StopCombat()
	Utility.Wait(0.1)

	slaUtil.SetActorExhibitionist(kSanguine, True)
      slaUtil.UpdateActorExposureRate(kSanguine, 10.0)
      slaUtil.UpdateActorExposureRate(kImperialMan, 10.0)

	Debug.SendAnimationEvent(kEisheth, "ZazAPCAO212")
	Debug.SendAnimationEvent(kImperialMan,  "ZazAPCAO004")
	Debug.SendAnimationEvent(kNordGirl,  "ZazAPFSA004")

	if !kDreamer.IsInFaction(_SDP_BunkhouseFaction)
  		kDreamer.AddToFaction(_SDP_BunkhouseFaction)
	endIf

 	If (AliciaStartQuest.GetStageDone(10)==0)
 		AliciaStartQuest.SetStage(10)
 	EndIf
 	
	; iFormIndex = _SD_sanguine_outfits.GetSize()
	; Outfit _SD_Sanguine_outfit = _SD_sanguine_outfits.GetAt(Utility.RandomInt(0,iFormIndex)) as Outfit
	; kSanguine.setoutfit( _SD_Sanguine_outfit )
	; Utility.Wait(1.0)

	; Node shape adjustments 

	; Attempt at changing weight of Sanguine randomly - issues with neck gap persist
	; Maybe an issue with it being attached to an Alias - Revisit later 
	
	; ActorBase sanguineActorBase = kSanguine.GetActorBase()
	; Float fWeightOrig = kSanguine.GetWeight()
	; Float fWeight = utility.RandomFloat(0.0, 100.0)
	; Float NeckDelta = (fWeightOrig / 100) - (fWeight / 100) ;Work out the neckdelta.
 
	; sanguineActorBase.SetWeight(fWeight) 
	; kSanguine.UpdateWeight(NeckDelta) ;Apply the changes.


	
	Float fBreast  = 0.0
	Float fSchlong = 0.0
	Bool bEnableBreast  = NetImmerse.HasNode(kSanguine, "NPC L Breast", false)
	Bool bEnableSchlong     = NetImmerse.HasNode(kSanguine, "NPC GenitalsBase [GenBase]", false)

	Bool bBreastEnabled     = ( bEnableBreast as bool )
	Bool bSchlongEnabled     = ( bEnableSchlong as bool )
	Bool isSanguineFemale = kSanguine.GetLeveledActorBase().GetSex()
	Bool isNiOInstalled = CheckXPMSERequirements(kSanguine, isSanguineFemale)

	if ( bBreastEnabled && isSanguineFemale && isNiOInstalled  ) && ( (	StorageUtil.GetStringValue(kDreamer, "_SD_sSanguineGender") == "Female" ) || (	StorageUtil.GetStringValue(kDreamer, "_SD_sSanguineGender") == "Both" ) )
		fBreast  = Utility.RandomFloat(0.5, 3.0) ; NetImmerse.GetNodeScale(kSanguine, "NPC L Breast", false)

		XPMSELib.SetNodeScale(kSanguine, true, NINODE_LEFT_BREAST, fBreast, SD_KEY)
		XPMSELib.SetNodeScale(kSanguine, true, NINODE_RIGHT_BREAST, fBreast, SD_KEY)

		; Attempt at randomly giving a schlong to female sanguine - abandonned for now
		; Issues with getting a schlong when sanguine is back in male form
		if (StorageUtil.GetIntValue(kDreamer, "_SLH_iTG")==1)
			if (Utility.RandomInt(0, 100)>80)
	            ; kSanguine.SendModEvent("SLHSetSchlong", "UNP Bimbo")
			elseif (Utility.RandomInt(0, 100)>80)
	            ; kSanguine.SendModEvent("SLHRemoveSchlong")
	        endIf
	    endif		
	EndIf

	if ( bSchlongEnabled && !isSanguineFemale && isNiOInstalled ) && ( (	StorageUtil.GetStringValue(kDreamer, "_SD_sSanguineGender") == "Male" ) || (	StorageUtil.GetStringValue(kDreamer, "_SD_sSanguineGender") == "Both" ) )
		fSchlong = Utility.RandomFloat(1.2, 2.0) ; NetImmerse.GetNodeScale(kSanguine, "NPC GenitalsBase [GenBase]", false)
		; kSanguine.SendModEvent("SLHSetSchlong", "")

		XPMSELib.SetNodeScale(kSanguine, false,  NINODE_SCHLONG, fSchlong, SD_KEY)  
	EndIf	


	if (self.GetStageDone(230)==1) && (StorageUtil.GetIntValue(kDreamer, "_SLH_iBimbo")==0)

		Int iAliciaHairColor = Math.LeftShift(60, 16) + Math.LeftShift(16, 8) + 13
		StorageUtil.SetIntValue(kDreamer, "_SD_iAliciaHair", 1 )  
		StorageUtil.SetIntValue(kDreamer, "_SLH_iHairColor", iAliciaHairColor )  
		StorageUtil.SetStringValue(kDreamer, "_SLH_sHairColorName", "Dark Red" ) 
		kDreamer.SendModEvent("SLHRefreshHairColor","Dye")

		
	elseif (self.GetStageDone(220)==1) 
		kDreamer.SendModEvent("SLHSetNiNode","Breast", StorageUtil.GetFloatValue(kDreamer, "_SLH_fBreast" ) + 0.5 )  
		kDreamer.SendModEvent("SLHRefresh")
		kDreamer.SendModEvent("SLHRefreshColors")
	endIf

	; Random welcome scene
	Int randomNum = Utility.RandomInt(0, 100)

	If (randomNum > 80)
		kSanguine.SendModEvent("PCSubPunish") ; Punishment
	ElseIf (randomNum > 70)
		kSanguine.SendModEvent("PCSubEntertain", "Gangbang") ; Gang Bang
	ElseIf (randomNum > 60)
		kSanguine.SendModEvent("PCSubSex") ; Sex
	EndIf

EndFunction

; Picks Sanguine's form for this visit from every allowed and unlocked form,
; avoiding the previous form whenever an alternative exists.
Actor Function pickSanguineForm(Int aiGenderMenu, Int aiGenderRestrictions, Actor akPrevious)
	Bool bAllowMale = True
	Bool bAllowFemale = True

	If (aiGenderMenu == 0)
		bAllowFemale = False
	ElseIf (aiGenderMenu == 1)
		bAllowMale = False
	Else
		; 1 = same gender as player, 2 = opposite gender, anything else = no restriction
		If (aiGenderRestrictions == 1)
			bAllowMale = (iPlayerGender == 0)
			bAllowFemale = (iPlayerGender == 1)
		ElseIf (aiGenderRestrictions == 2)
			bAllowMale = (iPlayerGender == 1)
			bAllowFemale = (iPlayerGender == 0)
		EndIf

		String sAllowedGender = StorageUtil.GetStringValue(kDreamer, "_SD_sSanguineGender")
		If (sAllowedGender == "Male")
			bAllowFemale = False
		ElseIf (sAllowedGender == "Female")
			bAllowMale = False
		EndIf

		; Restriction and Sanguine gender preference conflict - the explicit preference wins
		If (!bAllowMale && !bAllowFemale)
			bAllowMale = (sAllowedGender == "Male")
			bAllowFemale = (sAllowedGender == "Female")
		EndIf
	EndIf

	Actor[] kCandidates = New Actor[4]
	Int iCount = collectSanguineForms(kCandidates, bAllowMale, bAllowFemale, akPrevious)
	If (iCount == 0)
		iCount = collectSanguineForms(kCandidates, bAllowMale, bAllowFemale, None)
	EndIf
	If (iCount == 0)
		Return None
	EndIf

	Return kCandidates[Utility.RandomInt(0, iCount - 1)]
EndFunction

Int Function collectSanguineForms(Actor[] akCandidates, Bool abAllowMale, Bool abAllowFemale, Actor akExclude)
	Int iCount = 0
	If (abAllowMale)
		iCount = addSanguineCandidate(akCandidates, iCount, kSanguine_m, akExclude)
		If (SamQuest.IsCompleted())
			iCount = addSanguineCandidate(akCandidates, iCount, kSanguine_sam, akExclude)
		EndIf
	EndIf
	If (abAllowFemale)
		iCount = addSanguineCandidate(akCandidates, iCount, kSanguine_f, akExclude)
		If (HaelgaQuest.IsCompleted())
			iCount = addSanguineCandidate(akCandidates, iCount, kSanguine_svana, akExclude)
		EndIf
	EndIf
	Return iCount
EndFunction

Int Function addSanguineCandidate(Actor[] akCandidates, Int aiCount, Actor akCandidate, Actor akExclude)
	If (akCandidate == None) || (akCandidate == akExclude) || (aiCount >= akCandidates.Length)
		Return aiCount
	EndIf
	; Older saves may have variant aliases redirected to the base forms - skip duplicates
	If (akCandidates.Find(akCandidate) >= 0)
		Return aiCount
	EndIf
	akCandidates[aiCount] = akCandidate
	Return aiCount + 1
EndFunction
 
bool Function CheckXPMSERequirements(Actor akActor, bool isFemale)
    if (SKSE.GetPluginVersion("SKEE") >= SKEE_VERSION) ; SKEE detected - Skyrim SE
        return XPMSELib.CheckXPMSEVersion(akActor, isFemale, XPMSE_VERSION, true) && XPMSELib.CheckXPMSELibVersion(XPMSELIB_VERSION) && SKSE.GetPluginVersion("SKEE") >= SKEE_VERSION
    else
        return XPMSELib.CheckXPMSEVersion(akActor, isFemale, XPMSE_VERSION, true) && XPMSELib.CheckXPMSELibVersion(XPMSELIB_VERSION) && SKSE.GetPluginVersion("NiOverride") >= NIOVERRIDE_VERSION && NiOverride.GetScriptVersion() >= NIOVERRIDE_SCRIPT_VERSION
    endif
EndFunction

Function initMoonshadow()
	Int iRandomRose = Utility.RandomInt(0, MoonshadowRoseList.Length - 1)
	Int iIdx = 0
	While ( iIdx < MoonshadowRoseList.Length )
		if (iIdx == iRandomRose)
			StorageUtil.SetIntValue(MoonshadowRoseList[iIdx] as Form, "_SD_iRandomRose", 1)
		Else
			StorageUtil.SetIntValue(MoonshadowRoseList[iIdx] as Form, "_SD_iRandomRose", 0)
		Endif
		iIdx += 1
	EndWhile
EndFunction





