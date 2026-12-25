Scriptname _SD_ConfigMenu extends SKI_ConfigBase

Import StringUtil

_SDQS_config Property config  Auto

GlobalVariable Property _SDGVP_config_essential  Auto
GlobalVariable Property _SDGVP_config_healthMult  Auto
GlobalVariable Property _SDGVP_config_healthThreshold  Auto
GlobalVariable Property _SDGVP_config_buyout  Auto
GlobalVariable Property _SDGVP_config_escape_radius  Auto
GlobalVariable Property _SDGVP_config_escape_timer  Auto
GlobalVariable Property _SDGVP_config_work_start  Auto
GlobalVariable Property _SDGVP_config_join_days  Auto
GlobalVariable Property _SDGVP_config_safeword  Auto
GlobalVariable Property _SDGVP_config_lust  Auto
GlobalVariable Property _SDGVP_config_auto_start  Auto
GlobalVariable Property _SDGVP_config_cbbe  Auto
GlobalVariable Property _SDGVP_config_custom_cloths  Auto
GlobalVariable Property _SDGVP_config_itemRemovalType  Auto
GlobalVariable Property _SDGVP_config_maleflacid  Auto
GlobalVariable Property _SDGVP_uninstall  Auto
GlobalVariable Property _SDGVP_enslaved  Auto
GlobalVariable Property _SDGVP_sprigganenslaved  Auto
GlobalVariable Property _SDGVP_config_genderRestrictions  Auto
GlobalVariable Property _SDGVP_config_genderSanguine  Auto
GlobalVariable Property _SDGVP_config_verboseMerits  Auto
GlobalVariable Property _SDGVP_state_mcm  Auto
GlobalVariable Property _SDGVP_config_enableTrainRun  Auto
GlobalVariable Property _SDGVP_config_blindnessLevel  Auto
GlobalVariable Property _SDGVP_config_hardcore  Auto

GlobalVariable Property _SDGVP_config_enable_beast_master  Auto
GlobalVariable Property _SDGVP_config_ArmbinderKnee  Auto
GlobalVariable Property _SDGVP_config_SlaveOnKnees  Auto
GlobalVariable Property _SDGVP_config_RemoveArmBinder  Auto
GlobalVariable Property _SDGVP_config_RemovePunishment  Auto  ; mapped to _SDGVP_config_enable_cages
GlobalVariable Property _SDGVP_config_GagType  Auto ; mapped to _SD_State_isCovetedEffectOn

GlobalVariable Property _SDGVP_config_min_slavery_level Auto
GlobalVariable Property _SDGVP_config_max_slavery_level Auto
GlobalVariable Property _SDGVP_config_slavery_level_mult Auto
GlobalVariable Property _SDGVP_config_disposition_threshold Auto

String[] Property _SDSP_config_genderRestrictions  Auto
String[] Property _SDSP_config_genderSanguine  Auto

Quest Property WIAddItem03  Auto  
ReferenceAlias Property pThug1  Auto  
ReferenceAlias Property pThug2  Auto  
ReferenceAlias Property pThug3  Auto  
Message Property _SDMP_wiadditem03  Auto  

Quest[] Property _SDQP_quests_primary  Auto
Bool[] Property _SDBP_quests_primary_running  Auto
Bool[] Property _SDBP_quests_primary_default  Auto
Quest[] Property _SDQP_quests_secondary  Auto
Bool[] Property _SDBP_quests_secondary_running  Auto
Bool[] Property _SDBP_quests_secondary_default  Auto
Quest[] Property _SDQP_quests_support  Auto
Bool[] Property _SDBP_quests_support_running  Auto
Bool[] Property _SDBP_quests_support_default  Auto
Quest[] Property _SDQP_quests_optional  Auto
Bool[] Property _SDBP_quests_optional_running  Auto
Bool[] Property _SDBP_quests_optional_default  Auto

Quest[] Property _SDQP_quests_addon  Auto
Int[] Property _SDBP_quests_addon_refid  Auto
String[] Property _SDSP_quests_addon_name  Auto
Int[] Property _SDSP_quests_addon_required  Auto
{ points to the idx of _SDBP_support_mods_installed }
Bool[] Property _SDBP_quests_addon_running  Auto
GlobalVariable[] Property _SDGVP_quests_addon_subToggle  Auto
String[] Property _SDGVP_quests_addon_subToggle_name  Auto

Int[] Property _SDIP_support_mods_refid  Auto
String[] Property _SDSP_support_mods_name  Auto
Bool[] Property _SDBP_support_mods_installed  Auto

; Index of the Frostfall entry in the addon arrays - the only addon displayed in the menu
Int Property FROSTFALL_ADDON_IDX = 2 AutoReadOnly


; PRIVATE VARIABLES -------------------------------------------------------------------------------

; Punished / leashed state satisfaction thresholds - each trigger stays below its matching clear threshold
Float _satPunishedDefault = 25.0
Float _satPardonDefault = 75.0
Float _satLeashedDefault = 10.0
Float _satUnleashDefault = 50.0
Float _satTriggerMin = 0.0
Float _satTriggerMax = 99.0
Float _satClearMin = 1.0
Float _satClearMax = 100.0
Float _satStateInc = 1.0

Bool _leashRequested

; Slave faction toggles - the list has a dynamic size, so these stay plain options (not state options)
; handled by OnOptionSelect / OnOptionHighlight - parallel arrays (option id -> faction)
Int[] _SDOID_factions
Form[] _SDFP_factions

; Internal
String[] s_config_T1_text
String[] s_config_T1_value
Int[] i_config_T1_flag
Int[] i_config_B2_flag
Int i_T1_action
Int idx
Bool bRunning
Quest fDawnGuardPatchQuest

_SD_ConfigQuests kQuests

Actor kPlayer

; PRIVATE FUNCTIONS -------------------------------------------------------------------------------
string Function decimalDaysToString( Float afDays )
	Return "$SD_CONCAT_{" + Math.Floor( afDays ) as String + "}DAYS_{" + (( afDays * 24.0 ) as Int % 24 ) as String  + "}HOURS"
EndFunction

; Simple C++ like sprintf
; %%    a percent sign
; %s    a string
; %d    a signed integer
; %f    a floating-point number
;
; @asSource String - The format string containing the % tokens
; @asReplacements String Array - The stack of replacements for the % tokens
String Function sPrintF(String asSource, String[] asReplacements )
	Int iStart = 0
	Int iEnd = 0
	Int iIndex  = 0
	String sReturn = ""
	String sOperator = ""
	
	iEnd = StringUtil.Find(asSource, "%", iStart)
	If ( iEnd == -1 )
		Debug.Trace( "You are passing an unformatted string into sprintf: " + asSource )
		Return asSource
	Else
		While ( iEnd != -1 && iIndex < asReplacements.Length )
			sOperator = getNthChar(asSource, iEnd + 1)

			If ( sOperator == "%" )
				sReturn += Substring(asSource, iStart, iEnd) + "%"
			ElseIf ( sOperator == "s" )
				sReturn += Substring(asSource, iStart, iEnd) + asReplacements[ iIndex ] as String
			ElseIf ( sOperator == "d" )
				sReturn += Substring(asSource, iStart, iEnd) + asReplacements[ iIndex ] as Int
			ElseIf ( sOperator == "f" )
				sReturn += Substring(asSource, iStart, iEnd) + asReplacements[ iIndex ] as Float
			Else
				Debug.Trace( "Improper format for sprintf: " + asSource )
				Return asSource
			EndIf

			iIndex += 1
			iStart = iEnd + 2
			iEnd = StringUtil.Find(asSource, "%", iStart)
		EndWhile

		sReturn += Substring(asSource, iStart)
	EndIf
	
	Return sReturn
EndFunction

string Function unitsToRealWorld( Float afUnits, Bool abMetric = False )
	If ( abMetric )
		Float fMeters = (afUnits * 0.9144)/ 64.0
		Float fFmeters = Math.Floor( fMeters ) as Int
		Float fCmeters = Math.Ceiling( fMeters ) as Int

		If ( fFmeters == fCmeters )
			Return "$SD_CONCAT_EXACTLY{" + fCmeters + "}METERS"
		Else
			Return "$SD_CONCAT_BETWEEN{" + fFmeters + "}AND{" + fCmeters + "}METERS"
		EndIf
	Else
		Float fYards = afUnits / 64.0
		Float fFyards = Math.Floor( fYards ) as Int
		Float fCyards = Math.Ceiling( fYards ) as Int

		If ( fFyards == fCyards )
			Return "$SD_CONCAT_EXACTLY{" + fCyards + "}YARDS"
		Else
			Return "$SD_CONCAT_BETWEEN{" + fFyards + "}AND{" + fCyards + "}YARDS"
		EndIf
	EndIf

EndFunction

Function ResetOptionIdArray(Int[] aiOptionIds)
	Int i = 0
	While (i < aiOptionIds.Length)
		aiOptionIds[i] = -1
		i += 1
	EndWhile
EndFunction

Int Function GetLeashToggleFlag()
	; Releasing is always allowed (emergency) - leashing needs Leash Framework and an active enslavement
	If ( _SDQS_fcts_leash.IsLeashed(kPlayer) ) || ( _SDQS_fcts_leash.IsAvailable() && (StorageUtil.GetIntValue(kPlayer, "_SD_iEnslaved") == 1) )
		Return OPTION_FLAG_NONE
	EndIf
	Return OPTION_FLAG_DISABLED
EndFunction

; Flips a boolean global and refreshes the toggle of the current state option
Bool Function ToggleGlobalOptionST( GlobalVariable akGlobal )
	akGlobal.SetValue( Math.LogicalXor( 1, akGlobal.GetValueInt() ) )
	SetToggleOptionValueST( akGlobal.GetValue() as Bool )
	Return akGlobal.GetValue() as Bool
EndFunction

; Asks the player to confirm a key already bound to another control
Bool Function ConfirmKeyConflict( String a_conflictControl, String a_conflictName )
	If ( a_conflictControl == "" )
		Return True
	EndIf

	String msg
	String[] replacements = New String[2]
	replacements[0] = a_conflictControl
	If (a_conflictName != "")
		replacements[1] = a_conflictName
		msg = sPrintF( "$This key is already mapped to '%s' (%s). Are you sure you want to continue?", replacements )
	Else
		msg = sPrintF( "$This key is already mapped to '%s'. Are you sure you want to continue?", replacements )
	EndIf

	Return ShowMessage(msg, True, "$SD_YES", "$SD_NO")
EndFunction

; Stores a remapped key for the current state option
Function RemapKeyST( Int aiKeyIndex, Int a_keyCode, String a_conflictControl, String a_conflictName )
	If ( ConfirmKeyConflict(a_conflictControl, a_conflictName) )
		config._SDUIP_keys[aiKeyIndex] = a_keyCode
		SetKeyMapOptionValueST(a_keyCode)
	EndIf
EndFunction

; Satisfaction state sliders (punished / leashed) share the same dialog and validation rules
Function OpenSatStateSliderDialog(String sThresholdKey, Float fDefault, Bool bIsTrigger)
	SetSliderDialogStartValue( StorageUtil.GetIntValue(none, sThresholdKey, fDefault as Int) as Float )
	SetSliderDialogDefaultValue( fDefault )
	If (bIsTrigger)
		SetSliderDialogRange( _satTriggerMin, _satTriggerMax )
	Else
		SetSliderDialogRange( _satClearMin, _satClearMax )
	EndIf
	SetSliderDialogInterval( _satStateInc )
EndFunction

Function AcceptSatTriggerSliderST(Float a_value, String sTriggerKey, String sClearKey, Float fClearDefault)
	; The state must be triggered below the satisfaction level that clears it
	Float fClear = StorageUtil.GetIntValue(none, sClearKey, fClearDefault as Int) as Float
	If ( a_value >= fClear )
		a_value = fClear - 1.0
	EndIf
	StorageUtil.SetIntValue(none, sTriggerKey, a_value as Int)
	SetSliderOptionValueST(a_value, "{0} %")
EndFunction

Function AcceptSatClearSliderST(Float a_value, String sClearKey, String sTriggerKey, Float fTriggerDefault)
	; The state must be cleared above the satisfaction level that triggers it
	Float fTrigger = StorageUtil.GetIntValue(none, sTriggerKey, fTriggerDefault as Int) as Float
	If ( a_value <= fTrigger )
		a_value = fTrigger + 1.0
	EndIf
	StorageUtil.SetIntValue(none, sClearKey, a_value as Int)
	SetSliderOptionValueST(a_value, "{0} %")
EndFunction

; SLAVE FACTIONS ----------------------------------------------------------------------------------
; Factions matching these rules are dropped silently instead of being listed
Bool Function IsSlaveFactionExpired( Faction akFaction, Int aiDaysJoined )
	String sFactionName = akFaction.GetName()
	Return ( aiDaysJoined > StorageUtil.GetIntValue( kPlayer, "_SD_iDaysMaxJoinedFaction") ) || (!kPlayer.IsInFaction( akFaction )) || (StringUtil.Find(sFactionName, "SexLab") != -1) || (StringUtil.Find(sFactionName, "SOS") != -1) || (StringUtil.Find(sFactionName, "Schlong") != -1) || (StringUtil.Find(sFactionName, "Dialogue Disable") != -1)
EndFunction

Function RemovePlayerFromSlaveFaction( Faction akFaction )
	Debug.Trace("[SD] Slave faction removed from MCM: " + akFaction.GetName())
	StorageUtil.SetIntValue( akFaction, "_SD_iDaysPassedJoinedFaction", -1 )
	kPlayer.RemoveFromFaction( akFaction )
EndFunction

; Renders one toggle per active slave faction (left column) with its age (right column)
Function AddSlaveFactionOptions()
	Debug.Trace("[SD] Expire Slave Factions")

	Int currentDaysPassed = Game.QueryStat("Days Passed")
	Int valueCount = StorageUtil.FormListCount(kPlayer, "_SD_lSlaveFactions")
	_SDOID_factions = Utility.CreateIntArray(valueCount, -1)
	_SDFP_factions = Utility.CreateFormArray(valueCount)

	Int iListed = 0
	Int i = 0
	Int daysJoined
	Faction slaveFaction

	While (i < valueCount)
		slaveFaction = StorageUtil.FormListGet(kPlayer, "_SD_lSlaveFactions", i) as Faction
		If (slaveFaction != None)
			daysJoined = currentDaysPassed - StorageUtil.GetIntValue( slaveFaction, "_SD_iDaysPassedJoinedFaction")

			If ( IsSlaveFactionExpired(slaveFaction, daysJoined) )
				kPlayer.RemoveFromFaction( slaveFaction )
			Else
				_SDOID_factions[i] = AddToggleOption(slaveFaction.GetName(), True)
				_SDFP_factions[i] = slaveFaction
				AddTextOption("$SD_TEXT_FACTION_DAYS_JOINED", daysJoined as String, OPTION_FLAG_DISABLED)
				iListed += 1
			EndIf
		EndIf
		i += 1
	EndWhile

	If (iListed == 0)
		AddTextOption("$SD_TEXT_FACTION_NONE", "", OPTION_FLAG_DISABLED)
	EndIf
EndFunction

Int Function FindSlaveFactionOption( Int a_option )
	If ( _SDOID_factions.Length == 0 )
		Return -1
	EndIf
	Return _SDOID_factions.Find( a_option )
EndFunction

Bool Function modInstalled( String asMod )
	; ugly patch to allow upgrades to Frostfall 3.0 while game is running
	if (asMod == "Chesko_Frostfall.esp")
		asMod = "Frostfall.esp"
	endIf

	Int thisIdx = _SDSP_support_mods_name.RFind(asMod)

	If ( thisIdx >= 0 )
		Return _SDBP_support_mods_installed[thisIdx]
	Else
		Return False
	EndIf
EndFunction

Bool Function requiredParentModInstalled( Int aiIdx )
	; uglier patch to allow upgrades to Frostfall 3.0 while game is running
	if (!_SDBP_support_mods_installed[3]) 
		if (Game.GetModByName("Frostfall.esp") != 255) || (Game.GetModByName("Chesko_Frostfall.esp") != 255)
			_SDBP_support_mods_installed[3] = true
		endif
	endif

	Return _SDBP_support_mods_installed[ _SDSP_quests_addon_required[aiIdx] ]
EndFunction

; SCRIPT VERSION ----------------------------------------------------------------------------------
;                 2147483647
Int _SD_mcm_ver = 20261120

int function GetVersion()
	; patch to fix a screw up
	_SD_mcm_ver = StorageUtil.GetIntValue( none, "_SD_version")

	If ( CurrentVersion == 2147483647 )
		CurrentVersion = _SD_mcm_ver
		initMod()

	EndIf

	return _SD_mcm_ver
endFunction

; INITIALIZATION ----------------------------------------------------------------------------------
Function initMod( Bool bResetGlobals = False )
	; Master satisfaction defaults (used by _sdqs_fcts_slavery satisfaction system)
	If (!StorageUtil.HasIntValue(none, "_SD_iSatHappyThreshold")) || (bResetGlobals)
		StorageUtil.SetIntValue(none, "_SD_iSatHappyThreshold", 80)
		StorageUtil.SetIntValue(none, "_SD_iSatUnhappyThreshold", 20)
		StorageUtil.SetIntValue(none, "_SD_iSatEvaluationDays", 10)
		StorageUtil.SetFloatValue(none, "_SD_fSatCheckpointHours", 2.0)
	EndIf
	If (!StorageUtil.HasIntValue(none, "_SD_iSatPunishedThreshold")) || (bResetGlobals)
		StorageUtil.SetIntValue(none, "_SD_iSatPunishedThreshold", _satPunishedDefault as Int)
		StorageUtil.SetIntValue(none, "_SD_iSatPardonThreshold", _satPardonDefault as Int)
		StorageUtil.SetIntValue(none, "_SD_iSatLeashedThreshold", _satLeashedDefault as Int)
		StorageUtil.SetIntValue(none, "_SD_iSatUnleashThreshold", _satUnleashDefault as Int)
	EndIf

	Debug.Trace("=============== _SD::START IGNORE: Testing loaded addons & mods. ==================")
	idx = 0
	While idx < _SDSP_quests_addon_name.Length
		Debug.Trace("[SD] Testing for: " + _SDSP_quests_addon_name[idx])
		_SDQP_quests_addon[idx] = None ; Game.GetFormFromFile(_SDBP_quests_addon_refid[idx], _SDSP_quests_addon_name[idx]) as Quest
		idx += 1
	EndWhile
	idx = 0
	While idx < _SDSP_support_mods_name.Length
		; Debug.Trace("Testing for: " + _SDSP_support_mods_name[idx])
		; _SDBP_support_mods_installed[idx] = Game.GetFormFromFile(_SDIP_support_mods_refid[idx], _SDSP_support_mods_name[idx]) as Bool
		if (idx==3) 
			Debug.Trace("[SD] Testing for: Frostfall.esp" )
			if (Game.GetModByName("Frostfall.esp") != 255)
				_SDSP_support_mods_name[3] = "Frostfall.esp"
				_SDBP_support_mods_installed[3] = true
			endif

		endif
		idx += 1
	EndWhile
	Debug.Trace("=============== _SD::END IGNORE: Testing loaded addons & mods. ====================")

	kQuests = ( Self as Quest ) as _SD_ConfigQuests
	
	If ( bResetGlobals )
		kQuests.resetGlobals()
	EndIf

	if (pThug1)
		pThug1.GetActorReference().Delete()
	EndIf
	if (pThug2)
		pThug2.GetActorReference().Delete()
	EndIf
	if (pThug3)
		pThug3.GetActorReference().Delete()
	EndIf
	WIAddItem03.Stop()

	InitPages()


	_SDSP_config_genderRestrictions = New String[4]
	_SDSP_config_genderRestrictions[0] = "$SD_GENDER_NO"
	_SDSP_config_genderRestrictions[1] = "$SD_GENDER_SAME"
	_SDSP_config_genderRestrictions[2] = "$SD_GENDER_OPPOSITE"
	_SDSP_config_genderRestrictions[3] = "SEXLAB"

	_SDSP_config_genderSanguine = New String[3]
	_SDSP_config_genderSanguine[0] = "$Male"
	_SDSP_config_genderSanguine[1] = "$Female"
	_SDSP_config_genderSanguine[2] = "$Use gender restriction"

	s_config_T1_text   = New String[5]
	s_config_T1_value  = New String[5]
	i_config_T1_flag   = New Int[5]
	i_config_B2_flag   = New Int[5]
	s_config_T1_text[0]   = "$SD_MOD_STATE_RUNNING"
	s_config_T1_text[1]   = "$SD_MOD_STATE_READY_TO_INSTALL"
	s_config_T1_text[2]   = "$SD_MOD_STATE_READY_TO_BEGIN"
	s_config_T1_text[3]   = "$SD_MOD_STATE_PREPARE_FOR_UNINSTALL"
	s_config_T1_text[4]   = "$SD_MOD_STATE_UNINSTALLED"
	s_config_T1_value[0]  = "$SD_MOD_STATE_LOCKED"
	s_config_T1_value[1]  = "$SD_MOD_STATE_INSTALL"
	s_config_T1_value[2]  = "$SD_MOD_STATE_BEGIN"
	s_config_T1_value[3]  = "$SD_MOD_STATE_UNINSTALL"
	s_config_T1_value[4]  = "$SD_MOD_STATE_RE_INSTALL"
	i_config_T1_flag[0]   = OPTION_FLAG_DISABLED
	i_config_T1_flag[1]   = OPTION_FLAG_NONE
	i_config_T1_flag[2]   = OPTION_FLAG_NONE
	i_config_T1_flag[3]   = OPTION_FLAG_NONE
	i_config_T1_flag[4]   = OPTION_FLAG_NONE
	i_config_B2_flag[0]   = OPTION_FLAG_DISABLED
	i_config_B2_flag[1]   = OPTION_FLAG_NONE
	i_config_B2_flag[2]   = OPTION_FLAG_NONE
	i_config_B2_flag[3]   = OPTION_FLAG_DISABLED
	i_config_B2_flag[4]   = OPTION_FLAG_DISABLED
EndFunction

Function InitPages()
	Pages = New String[6]
	Pages[0] = "$SD_PAGE_CONFIG"
	Pages[1] = "$SD_PAGE_STATUS"
	Pages[2] = "$SD_PAGE_FACTIONS"
	Pages[3] = "$SD_PAGE_CONTROL"
	Pages[4] = "$SD_PAGE_ADDONS"
	Pages[5] = "$SD_PAGE_HELP"
EndFunction

; @implements SKI_ConfigBase
event OnConfigInit()
	; {Called when this config menu is initialized}
	initMod()
endEvent

; @implements SKI_ConfigBase
event OnConfigOpen()
	; Existing saves keep the old page list until initMod runs again
	If ( Pages.Length != 6 )
		InitPages()
	EndIf
endEvent

; @implements SKI_QuestBase
event OnVersionUpdate(int a_version)
	; {Called when a version update of this script has been detected}
	If ( a_version != _SD_mcm_ver || CurrentVersion != _SD_mcm_ver )
		; Debug.Notification("[SD] Updating script to version " + _SD_mcm_ver)
		Debug.Trace("[SD] Updating script to version " + _SD_mcm_ver)
		initMod( True )
	EndIf
endEvent

; EVENTS ------------------------------------------------------------------------------------------

; @implements SKI_ConfigBase
event OnPageReset(string a_page)
	Debug.Trace("[SD] MCM OnPageReset: '" + a_page + "'")
	kPlayer = Game.GetPlayer()
	; Faction option IDs are only valid for the page that assigned them - a stale ID could match an option of another page
	ResetOptionIdArray(_SDOID_factions)

	; {Called when a new page is selected, including the initial empty page}
	; Load custom .swf for animated logo that's displayed when no page is selected yet.
	if (a_page == "" || !Self.IsRunning() )
		;SetTitleText( "$SD_CONCAT{" + CurrentVersion as String + "}VERSION" )
		SetTitleText( "Version: " + _SD_mcm_ver as String + "" )
		LoadCustomContent("_SD_/sanguine_rose.dds", 171, 97)
		return
	else
		UnloadCustomContent()
	endIf

	; Config overrides
	_SDGVP_config_RemovePunishment.SetValue(StorageUtil.GetIntValue(none, "_SD_bEnableCageScene"))

	; CONFIG
	If ( a_page == Pages[0] )
		SetCursorFillMode(TOP_TO_BOTTOM)
		AddHeaderOption("$SD_HEADER_P0_COMBAT")
		AddSliderOptionST("STATE_CHANCE_ENSLAVEMENT", "$Chance of enslavement", _SDGVP_config_healthThreshold.GetValue() as Float, "{1} %")
		AddSliderOptionST("STATE_CHANCE_SPRIGGAN", "$Chance of spriggan infection", _SDGVP_config_healthMult.GetValue() as Float, "{1} %")
		AddSliderOptionST("STATE_HEALTH_SUBMIT", "$Percent health to submit", StorageUtil.GetIntValue(kPlayer, "_SD_iPercentHealthSubmit" ) as Float, "{1} %")
		; AddToggleOptionST("STATE_ESSENTIAL", "$SD_OPTION_P0_ESSENTIAL_WHILE_WEAKENED", _SDGVP_config_essential.GetValue() as Bool, OPTION_FLAG_DISABLED)

		AddHeaderOption("$SD_HEADER_P0_ITEMS")
		AddToggleOptionST("STATE_LIMITED_REMOVAL", "$SD_OPTION_P0_LIMITED_REMOVAL", _SDGVP_config_itemRemovalType.GetValue() as Bool)

		AddHeaderOption("$SD_HEADER_P0_ORIENTATION")
		AddTextOptionST("STATE_GENDER_RESTRICTIONS", "$SD_OPTION_P0_GENDER_RESTRICTION", _SDSP_config_genderRestrictions[ _SDGVP_config_genderRestrictions.GetValueInt() ] as String )
		AddTextOptionST("STATE_SANGUINE_GENDER", "Sanguine gender", _SDSP_config_genderSanguine[ _SDGVP_config_genderSanguine.GetValueInt() ] as String )
		; AddHeaderOption("$SD_HEADER_P0_NOTIFICATION")
		; AddToggleOptionST("STATE_VERBOSE_MERITS", "$SD_OPTION_P0_SHOW_DEMERIT_CHANGES", _SDGVP_config_verboseMerits.GetValue() as Bool)
		AddSliderOptionST("STATE_CHANCE_DREAMWORLD", "$Chance of dreamworld visits", _SDGVP_config_blindnessLevel.GetValue() as Float, "{1} %")
		AddToggleOptionST("STATE_IMMERSIVE_STARTS", "$Immersive starts", _SDGVP_config_auto_start.GetValue() as Bool )

		AddHeaderOption("$SD_HEADER_P0_NPC_REACTION")
		AddToggleOptionST("STATE_TRAIN_RUN", "$SD_OPTION_P0_ENABLE_TRAIN_RUN", _SDGVP_config_enableTrainRun.GetValue() as Bool)

		AddHeaderOption("$Slave Options")
		AddToggleOptionST("STATE_ARMBINDER_KNEEL", "$Enable Armbinder Kneeling", _SDGVP_config_ArmbinderKnee.GetValue() as Bool)
		AddToggleOptionST("STATE_BEAST_MASTER", "$Enable Beast Enslavement", _SDGVP_config_enable_beast_master.GetValue() as Bool)
		AddToggleOptionST("STATE_CAGE_SCENES", "$Enable Cage scenes", _SDGVP_config_RemovePunishment.GetValue() as Bool)
		AddToggleOptionST("STATE_COVETED_EFFECT", "$Enable Coveted effect", _SDGVP_config_GagType.GetValue() as Bool)
		AddSliderOptionST("STATE_MIN_SLAVERY_LEVEL", "$Min slavery level", _SDGVP_config_min_slavery_level.GetValue() as Float)
		AddSliderOptionST("STATE_MAX_SLAVERY_LEVEL", "$Max slavery level", _SDGVP_config_max_slavery_level.GetValue() as Float)
		AddSliderOptionST("STATE_SLAVERY_LEVEL_MULT", "$Slavery exposure cooldown multiplier", _SDGVP_config_slavery_level_mult.GetValue() as Float, "{1}")

		AddHeaderOption("$Master Satisfaction")
		AddSliderOptionST("STATE_SAT_HAPPY", "$Happy day threshold", StorageUtil.GetIntValue(none, "_SD_iSatHappyThreshold", 80) as Float, "{0} %")
		AddSliderOptionST("STATE_SAT_UNHAPPY", "$Unhappy day threshold", StorageUtil.GetIntValue(none, "_SD_iSatUnhappyThreshold", 20) as Float, "{0} %")
		AddSliderOptionST("STATE_SAT_EVALUATION_DAYS", "$Evaluation period", StorageUtil.GetIntValue(none, "_SD_iSatEvaluationDays", 10) as Float, "$SD_DAYS")
		AddSliderOptionST("STATE_SAT_CHECKPOINT_HOURS", "$Checkpoint interval", StorageUtil.GetFloatValue(none, "_SD_fSatCheckpointHours", 2.0), "{1} hours")
		AddSliderOptionST("STATE_SAT_PUNISHED", "$SD_SLIDER_P0_SAT_PUNISHED", StorageUtil.GetIntValue(none, "_SD_iSatPunishedThreshold", 25) as Float, "{0} %")
		AddSliderOptionST("STATE_SAT_PARDON", "$SD_SLIDER_P0_SAT_PARDON", StorageUtil.GetIntValue(none, "_SD_iSatPardonThreshold", 75) as Float, "{0} %")
		AddSliderOptionST("STATE_SAT_LEASHED", "$SD_SLIDER_P0_SAT_LEASHED", StorageUtil.GetIntValue(none, "_SD_iSatLeashedThreshold", 10) as Float, "{0} %")
		AddSliderOptionST("STATE_SAT_UNLEASH", "$SD_SLIDER_P0_SAT_UNLEASH", StorageUtil.GetIntValue(none, "_SD_iSatUnleashThreshold", 50) as Float, "{0} %")

		SetCursorPosition(1)
		AddHeaderOption("$SD_HEADER_P0_BODY")
		AddToggleOptionST("STATE_CBBE", "$SD_OPTION_P0_USING_CBBE", _SDGVP_config_cbbe.GetValue() as Bool)
		AddToggleOptionST("STATE_CUSTOM_CLOTHING", "$SD_OPTION_P0_USE_CUSTOM_CLOTHING", _SDGVP_config_custom_cloths.GetValue() as Bool)
		; AddToggleOptionST("STATE_MALE_FLACID", "$SD_OPTION_P0_USE_MALE_ERRECT_BODYSUIT", _SDGVP_config_maleflacid.GetValue() as Bool)

		AddHeaderOption("$SD_HEADER_P0_ESCAPE")
		AddSliderOptionST("STATE_BUYOUT", "$SD_SLIDER_P0_BYOUT_AMOUNT", _SDGVP_config_buyout.GetValue() as Float, "$SD_GOLD")
		AddSliderOptionST("STATE_ESCAPE_RADIUS", "$SD_SLIDER_P0_ESCAPE_RADIUS", _SDGVP_config_escape_radius.GetValue() as Float, "$SD_UNITS")
		AddSliderOptionST("STATE_ESCAPE_TIMER", "$SD_SLIDER_P0_ESCAPE_TIMER", _SDGVP_config_escape_timer.GetValue() as Float, "$SD_SECONDS")
		AddSliderOptionST("STATE_DISPOSITION_THRESHOLD", "$Disposition threshold", _SDGVP_config_disposition_threshold.GetValue() as Float, "{1}")
		AddSliderOptionST("STATE_JOIN_DAYS", "$Min days to join", _SDGVP_config_join_days.GetValue() as Float, "$SD_DAYS")
		AddToggleOptionST("STATE_HARDCORE", "$SD_OPTION_P0_HARDCORE", _SDGVP_config_hardcore.GetValue() as Bool)
		; AddHeaderOption("$SD_HEADER_P0_EFFECTS")


	; STATUS
	ElseIf ( a_page == Pages[1] )
		SetCursorFillMode(TOP_TO_BOTTOM)
		AddHeaderOption( "$SD_HEADER_P1_PRIMARY_QUESTS" )
		idx = 0
		While idx < _SDQP_quests_primary.Length
			bRunning = ( _SDQP_quests_primary[idx].IsRunning() || _SDQP_quests_primary[idx].IsStarting() )
			_SDBP_quests_primary_running[idx] = bRunning
			AddToggleOption(_SDQP_quests_primary[idx].GetName(), bRunning, OPTION_FLAG_DISABLED)
			idx += 1
		EndWhile
		SetCursorPosition(1)
		AddHeaderOption( "$SD_HEADER_P1_SECONDARY_QUESTS" )
		idx = 0
		While idx < _SDQP_quests_secondary.Length
			bRunning = ( _SDQP_quests_secondary[idx].IsRunning() || _SDQP_quests_secondary[idx].IsStarting() )
			_SDBP_quests_secondary_running[idx] = bRunning
			AddToggleOption(_SDQP_quests_secondary[idx].GetName(), bRunning, OPTION_FLAG_DISABLED)
			idx += 1
		EndWhile
		idx = 0
		While idx < _SDQP_quests_support.Length
			bRunning = _SDQP_quests_support[idx].IsRunning() || _SDQP_quests_support[idx].IsStarting()
			_SDBP_quests_support_running[idx] = bRunning
			idx += 1
		EndWhile

		If( _SDQP_quests_primary[3].IsRunning() || _SDQP_quests_primary[4].IsRunning() )
			i_T1_action = 0
		ElseIf( !_SDQP_quests_primary[0].IsRunning() && !_SDQP_quests_primary[1].IsRunning() )
			i_T1_action = 1
		ElseIf( _SDQP_quests_primary[0].IsRunning() && !_SDQP_quests_primary[1].IsRunning() )
			i_T1_action = 2
		ElseIf( _SDQP_quests_primary[0].IsRunning() && _SDQP_quests_primary[1].IsRunning() )
			i_T1_action = 3
		Else
			i_T1_action = 4
		EndIf

		SetCursorPosition( _SDQP_quests_primary.Length * 2 + 4)
		;AddHeaderOption( "$SD_CONCAT{" + _SDGVP_state_mcm.GetValueInt() as String + "}STATUS" )
		AddHeaderOption( "$Update Status: {" + _SDGVP_state_mcm.GetValueInt() as String + "}" )
		If ( _SDGVP_state_mcm.GetValueInt() == 0 )
			AddTextOptionST("STATE_MOD_ACTION", s_config_T1_text[i_T1_action], s_config_T1_value[i_T1_action], i_config_T1_flag[i_T1_action])
			AddToggleOption("$SD_TOGGLE_P1_IS_PLAYER_ENSLAVED", _SDGVP_enslaved.GetValue() as Bool, OPTION_FLAG_DISABLED)
			AddToggleOptionST("STATE_SAFEWORD", "$SAFE WORD", False )
			_leashRequested = _SDQS_fcts_leash.IsLeashed(kPlayer)
			AddToggleOptionST("STATE_LEASH", "$SD_TOGGLE_P1_LEASH", _leashRequested, GetLeashToggleFlag())

			SetCursorPosition( _SDQP_quests_secondary.Length * 2 + 5)

			idx = 0
			While idx < _SDQP_quests_optional.Length
				bRunning = _SDQP_quests_optional[idx].IsRunning() || _SDQP_quests_optional[idx].IsStarting()
				_SDBP_quests_optional_running[idx] = bRunning
				idx += 1
			EndWhile

		Else
			AddTextOption("$SD_UPDATING_QUEST_MSG_LINE_1", "", OPTION_FLAG_DISABLED)
			AddTextOption("$SD_UPDATING_QUEST_MSG_LINE_2", "", OPTION_FLAG_DISABLED)
			AddTextOption("$SD_UPDATING_QUEST_MSG_LINE_3", "", OPTION_FLAG_DISABLED)
		EndIf

	; FACTIONS
	ElseIf ( a_page == Pages[2] )
		SetCursorFillMode(LEFT_TO_RIGHT)
		AddHeaderOption("$SD_HEADER_FACTIONS")
		AddHeaderOption("")
		AddSlaveFactionOptions()

	; CONTROLS
	ElseIf ( a_page == Pages[3] )
		SetCursorFillMode(TOP_TO_BOTTOM)
		AddHeaderOption("$SD_HEADER_P2_KEYS")
		AddKeyMapOptionST("STATE_KEY_POSITION_RESET", "$SD_KEYMAP_P2_POSITION_RESET", config._SDUIP_keys[0])
		AddKeyMapOptionST("STATE_KEY_UNSTICK", "$SD_KEYMAP_P2_UNSTICK", config._SDUIP_keys[1])
		AddKeyMapOptionST("STATE_KEY_MOVE_UP", "$SD_KEYMAP_P2_MOVE_UP", config._SDUIP_keys[2])
		; AddKeyMapOptionST("STATE_KEY_MOVE_CLOSER", "$SD_KEYMAP_P2_MOVE_CLOSER", config._SDUIP_keys[3], OPTION_FLAG_DISABLED)
		; AddKeyMapOptionST("STATE_KEY_MOVE_AWAY", "$SD_KEYMAP_P2_MOVE_AWAY", config._SDUIP_keys[4], OPTION_FLAG_DISABLED)
		AddKeyMapOptionST("STATE_KEY_MOVE_DOWN", "$SD_KEYMAP_P2_MOVE_DOWN", config._SDUIP_keys[5])
		AddKeyMapOptionST("STATE_KEY_SURRENDER", "$SD_KEYMAP_P2_SURRENDER", config._SDUIP_keys[6])

		SetCursorPosition(1) 
		AddHeaderOption("$SD_HEADER_P2_KEY_FUNCTIONS")
		AddTextOption("$SD_OPTION_P2_POSITION_RESET_EXPLAIN", "", OPTION_FLAG_DISABLED)
		AddTextOption("$SD_OPTION_P2_UNSTICK_EXPLAIN", "", OPTION_FLAG_DISABLED)
		AddTextOption("$SD_KEYMAP_P2_SURRENDER_desc", "", OPTION_FLAG_DISABLED)

	; ADDONS
	ElseIf ( a_page == Pages[4] )
		SetCursorFillMode(TOP_TO_BOTTOM)
		AddHeaderOption("$SD_HEADER_P3_ADDONS")
		If ( _SDGVP_state_mcm.GetValueInt() == 0 )
			; Only display Frostfall addon entry
			If ( FROSTFALL_ADDON_IDX < _SDQP_quests_addon.Length ) && ( requiredParentModInstalled(FROSTFALL_ADDON_IDX) ) && ( _SDGVP_quests_addon_subToggle[FROSTFALL_ADDON_IDX] != None )
				AddToggleOptionST("STATE_ADDON_FROSTFALL", "> " + _SDGVP_quests_addon_subToggle_name[FROSTFALL_ADDON_IDX], _SDGVP_quests_addon_subToggle[FROSTFALL_ADDON_IDX].GetValue() as Bool)
			EndIf
		Else
			AddTextOption("$SD_OPTION_P3_UPDATING_MUST_EXIT", "", OPTION_FLAG_DISABLED)
		EndIf

		SetCursorPosition(1)
		AddHeaderOption("$SD_HEADER_P3_MODS")
		idx = 0
		While idx < _SDSP_support_mods_name.Length
			; Only display Frostfall addon entry
			If (idx==3) 
				AddToggleOption( _SDSP_support_mods_name[idx], _SDBP_support_mods_installed[idx], OPTION_FLAG_DISABLED)
			Endif
			idx += 1
		EndWhile

	; HELP
	ElseIf ( a_page == Pages[5] )
		SetCursorFillMode(TOP_TO_BOTTOM)
		AddHeaderOption("$SD_HEADER_P4_HOWTO")
		AddTextOptionST("STATE_HELP_START", "$SD_TEXT_P4_START_HELP", "$SD_HELP")
		AddTextOptionST("STATE_HELP_STOP", "$SD_TEXT_P4_STOP_HELP", "$SD_HELP")
		AddTextOptionST("STATE_HELP_GET_ENSLAVED", "$SD_TEXT_P4_GET_ENSLAVED_HELP", "$SD_HELP")
		AddTextOptionST("STATE_HELP_ESCAPE", "$SD_TEXT_P4_ESCAPE_HELP", "$SD_HELP")

		AddHeaderOption("$SD_HEADER_P4_QUESTS")
		AddTextOptionST("STATE_HELP_THUGS", "$SD_TEXT_P4_THUGS_HELP", "$SD_HELP")
		AddTextOptionST("STATE_HELP_SPRIGGAN_ARMOR", "$SD_TEXT_P4_SPRIGGAN_ARMOR_HELP", "$SD_HELP")
		AddTextOptionST("STATE_HELP_ENSLAVEMENT_COMPLETED", "$SD_TEXT_P4_ENSLAVEMENT_COMPLETED_HELP", "$SD_HELP")

		AddHeaderOption("$SD_HEADER_P4_OTHER")
		AddTextOptionST("STATE_HELP_ARMOR_N_RACES", "$SD_TEXT_P4_ARMOR_N_RACES_HELP", "$SD_HELP")
	EndIf
endEvent

; Plain (non-state) options: only the dynamic slave faction list uses them

; @implements SKI_ConfigBase
event OnOptionHighlight(int a_option)
	If ( FindSlaveFactionOption( a_option ) >= 0 )
		SetInfoText("$SD_TEXT_FACTION_TOGGLE_desc")
	EndIf
endEvent

; @implements SKI_ConfigBase
event OnOptionSelect(int a_option)
	idx = FindSlaveFactionOption( a_option )
	If ( idx >= 0 )
		If ( ShowMessage("$SD_MSG_FACTION_REMOVE_CONFIRM", True, "$SD_YES", "$SD_NO") )
			kPlayer = Game.GetPlayer()
			RemovePlayerFromSlaveFaction( _SDFP_factions[idx] as Faction )
			ForcePageReset()
		EndIf
	EndIf
endEvent

; CONFIG PAGE - COMBAT ----------------------------------------------------------------------------

; AddSliderOptionST("STATE_CHANCE_ENSLAVEMENT", "$Chance of enslavement", _SDGVP_config_healthThreshold)
state STATE_CHANCE_ENSLAVEMENT ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( _SDGVP_config_healthThreshold.GetValue() as Float )
		SetSliderDialogDefaultValue( 70.0 )
		SetSliderDialogRange( 0.0, 100.0 )
		SetSliderDialogInterval( 5.0 )
	endEvent

	event OnSliderAcceptST(float value)
		_SDGVP_config_healthThreshold.SetValue( value )
		StorageUtil.SetIntValue(kPlayer, "_SD_iChanceEnslavement", _SDGVP_config_healthThreshold.GetValue() as Int )
		SetSliderOptionValueST( value, "{1} %" )
	endEvent

	event OnDefaultST()
		_SDGVP_config_healthThreshold.SetValue( 70.0 )
		StorageUtil.SetIntValue(kPlayer, "_SD_iChanceEnslavement", _SDGVP_config_healthThreshold.GetValue() as Int )
		SetSliderOptionValueST( _SDGVP_config_healthThreshold.GetValue() as Float, "{1} %" )
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_S2_desc")
	endEvent
endState

; AddSliderOptionST("STATE_CHANCE_SPRIGGAN", "$Chance of spriggan infection", _SDGVP_config_healthMult)
state STATE_CHANCE_SPRIGGAN ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( _SDGVP_config_healthMult.GetValue() as Float )
		SetSliderDialogDefaultValue( 80.0 )
		SetSliderDialogRange( 0.0, 100.0 )
		SetSliderDialogInterval( 5.0 )
	endEvent

	event OnSliderAcceptST(float value)
		_SDGVP_config_healthMult.SetValue( value )
		StorageUtil.SetIntValue(kPlayer, "_SD_iChanceSprigganInfection", _SDGVP_config_healthMult.GetValue() as Int )
		SetSliderOptionValueST( value, "{1} %" )
	endEvent

	event OnDefaultST()
		_SDGVP_config_healthMult.SetValue( 80.0 )
		StorageUtil.SetIntValue(kPlayer, "_SD_iChanceSprigganInfection", _SDGVP_config_healthMult.GetValue() as Int )
		SetSliderOptionValueST( _SDGVP_config_healthMult.GetValue() as Float, "{1} %" )
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_S1_desc")
	endEvent
endState

; AddSliderOptionST("STATE_HEALTH_SUBMIT", "$Percent health to submit", _SD_iPercentHealthSubmit)
state STATE_HEALTH_SUBMIT ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( StorageUtil.GetIntValue(kPlayer, "_SD_iPercentHealthSubmit" ) as Float )
		SetSliderDialogDefaultValue( 0.0 )
		SetSliderDialogRange( 0.0, 100.0 )
		SetSliderDialogInterval( 5.0 )
	endEvent

	event OnSliderAcceptST(float value)
		StorageUtil.SetIntValue(kPlayer, "_SD_iPercentHealthSubmit", value as Int)
		SetSliderOptionValueST( value, "{1} %" )
	endEvent

	event OnDefaultST()
		StorageUtil.SetIntValue(kPlayer, "_SD_iPercentHealthSubmit", 0 )
		SetSliderOptionValueST( 0.0, "{1} %" )
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_S12_desc")
	endEvent
endState

; AddToggleOptionST("STATE_ESSENTIAL", "$SD_OPTION_P0_ESSENTIAL_WHILE_WEAKENED", _SDGVP_config_essential) - currently hidden
state STATE_ESSENTIAL ; TOGGLE
	event OnSelectST()
		ToggleGlobalOptionST( _SDGVP_config_essential )
		ForcePageReset()
	endEvent

	event OnDefaultST()
		_SDGVP_config_essential.SetValue( 1 )
		SetToggleOptionValueST( _SDGVP_config_essential.GetValue() as Bool )
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_B1")
	endEvent
endState

; CONFIG PAGE - ITEMS / ORIENTATION ---------------------------------------------------------------

; AddToggleOptionST("STATE_LIMITED_REMOVAL", "$SD_OPTION_P0_LIMITED_REMOVAL", _SDGVP_config_itemRemovalType)
state STATE_LIMITED_REMOVAL ; TOGGLE
	event OnSelectST()
		ToggleGlobalOptionST( _SDGVP_config_itemRemovalType )
		ForcePageReset()
	endEvent

	event OnDefaultST()
		_SDGVP_config_itemRemovalType.SetValue( 0 )
		SetToggleOptionValueST( _SDGVP_config_itemRemovalType.GetValue() as Bool )
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_B3")
	endEvent
endState

; AddTextOptionST("STATE_GENDER_RESTRICTIONS", "$SD_OPTION_P0_GENDER_RESTRICTION", _SDSP_config_genderRestrictions[...])
state STATE_GENDER_RESTRICTIONS ; TEXT
	event OnSelectST()
		_SDGVP_config_genderRestrictions.SetValue( ( _SDGVP_config_genderRestrictions.GetValueInt() + 1 ) % _SDSP_config_genderRestrictions.Length )
		StorageUtil.SetIntValue( kPlayer, "_SD_iGenderRestrictions", _SDGVP_config_genderRestrictions.GetValueInt() )
		SetTextOptionValueST( _SDSP_config_genderRestrictions[ _SDGVP_config_genderRestrictions.GetValueInt() ] as String )
		ForcePageReset()
	endEvent

	event OnDefaultST()
		_SDGVP_config_genderRestrictions.SetValue( 0 )
		StorageUtil.SetIntValue( kPlayer, "_SD_iGenderRestrictions", 0 )
		SetTextOptionValueST( _SDSP_config_genderRestrictions[ _SDGVP_config_genderRestrictions.GetValueInt() ] as String )
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_T2")
	endEvent
endState

; AddTextOptionST("STATE_SANGUINE_GENDER", "Sanguine gender", _SDSP_config_genderSanguine[...])
state STATE_SANGUINE_GENDER ; TEXT
	event OnSelectST()
		_SDGVP_config_genderSanguine.SetValue( ( _SDGVP_config_genderSanguine.GetValueInt() + 1 ) % _SDSP_config_genderSanguine.Length )
		StorageUtil.SetIntValue( kPlayer, "_SD_iGenderSanguine", _SDGVP_config_genderSanguine.GetValueInt() )
		SetTextOptionValueST( _SDSP_config_genderSanguine[ _SDGVP_config_genderSanguine.GetValueInt() ] as String )
		ForcePageReset()
	endEvent

	event OnDefaultST()
		_SDGVP_config_genderSanguine.SetValue( 2 )
		StorageUtil.SetIntValue( kPlayer, "_SD_iGenderSanguine", 2 )
		SetTextOptionValueST( _SDSP_config_genderSanguine[ _SDGVP_config_genderSanguine.GetValueInt() ] as String )
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_T3_desc")
	endEvent
endState

; AddToggleOptionST("STATE_VERBOSE_MERITS", "$SD_OPTION_P0_SHOW_DEMERIT_CHANGES", _SDGVP_config_verboseMerits) - currently hidden
state STATE_VERBOSE_MERITS ; TOGGLE
	event OnSelectST()
		ToggleGlobalOptionST( _SDGVP_config_verboseMerits )
		ForcePageReset()
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_B6")
	endEvent
endState

; AddSliderOptionST("STATE_CHANCE_DREAMWORLD", "$Chance of dreamworld visits", _SDGVP_config_blindnessLevel)
state STATE_CHANCE_DREAMWORLD ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( _SDGVP_config_blindnessLevel.GetValue() as Float )
		StorageUtil.SetIntValue(kPlayer, "_SD_iChanceDreamworldOnSleep", _SDGVP_config_blindnessLevel.GetValue() as Int )
		SetSliderDialogDefaultValue( 20.0 )
		SetSliderDialogRange( 0.0, 100.0 )
		SetSliderDialogInterval( 1.0 )
	endEvent

	event OnSliderAcceptST(float value)
		_SDGVP_config_blindnessLevel.SetValue( value )
		StorageUtil.SetIntValue(kPlayer, "_SD_iChanceDreamworldOnSleep", _SDGVP_config_blindnessLevel.GetValue() as Int )
		SetSliderOptionValueST( value, "{1} %" )
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_S7_desc")
	endEvent
endState

; AddToggleOptionST("STATE_IMMERSIVE_STARTS", "$Immersive starts", _SDGVP_config_auto_start)
state STATE_IMMERSIVE_STARTS ; TOGGLE
	event OnSelectST()
		ToggleGlobalOptionST( _SDGVP_config_auto_start )
		ForcePageReset()
	endEvent

	event OnDefaultST()
		_SDGVP_config_auto_start.SetValue( 1 )
		SetToggleOptionValueST( _SDGVP_config_auto_start.GetValue() as Bool )
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_B14_desc")
	endEvent
endState

; CONFIG PAGE - NPC REACTION / SLAVE OPTIONS ------------------------------------------------------

; AddToggleOptionST("STATE_TRAIN_RUN", "$SD_OPTION_P0_ENABLE_TRAIN_RUN", _SDGVP_config_enableTrainRun)
state STATE_TRAIN_RUN ; TOGGLE
	event OnSelectST()
		ToggleGlobalOptionST( _SDGVP_config_enableTrainRun )
		ForcePageReset()
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_B8")
	endEvent
endState

; AddToggleOptionST("STATE_ARMBINDER_KNEEL", "$Enable Armbinder Kneeling", _SDGVP_config_ArmbinderKnee)
state STATE_ARMBINDER_KNEEL ; TOGGLE
	event OnSelectST()
		ToggleGlobalOptionST( _SDGVP_config_ArmbinderKnee )
		ForcePageReset()
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_B10_desc")
	endEvent
endState

; AddToggleOptionST("STATE_BEAST_MASTER", "$Enable Beast Enslavement", _SDGVP_config_enable_beast_master)
state STATE_BEAST_MASTER ; TOGGLE
	event OnSelectST()
		ToggleGlobalOptionST( _SDGVP_config_enable_beast_master )
		StorageUtil.SetIntValue(kPlayer, "_SD_iEnableBeastMaster", _SDGVP_config_enable_beast_master.GetValueInt() )
		ForcePageReset()
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_B11_desc")
	endEvent
endState

; AddToggleOptionST("STATE_CAGE_SCENES", "$Enable Cage scenes", _SDGVP_config_RemovePunishment)
state STATE_CAGE_SCENES ; TOGGLE
	event OnSelectST()
		ToggleGlobalOptionST( _SDGVP_config_RemovePunishment )
		StorageUtil.SetIntValue(none, "_SD_bEnableCageScene", _SDGVP_config_RemovePunishment.GetValue() as Int)
		ForcePageReset()
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_B12_desc")
	endEvent
endState

; AddToggleOptionST("STATE_COVETED_EFFECT", "$Enable Coveted effect", _SDGVP_config_GagType)
state STATE_COVETED_EFFECT ; TOGGLE
	event OnSelectST()
		ToggleGlobalOptionST( _SDGVP_config_GagType )
		ForcePageReset()
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_B13_desc")
	endEvent
endState

; AddSliderOptionST("STATE_MIN_SLAVERY_LEVEL", "$Min slavery level", _SDGVP_config_min_slavery_level)
state STATE_MIN_SLAVERY_LEVEL ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( _SDGVP_config_min_slavery_level.GetValue() as Float )
		SetSliderDialogDefaultValue( 0.0 )
		SetSliderDialogRange( 1.0, 6.0 )
		SetSliderDialogInterval( 1.0 )
	endEvent

	event OnSliderAcceptST(float value)
		; Min level can't exceed max level
		If ( value > (_SDGVP_config_max_slavery_level.GetValue() as Float) )
			value = _SDGVP_config_max_slavery_level.GetValue() as Float
		EndIf
		_SDGVP_config_min_slavery_level.SetValue( value )
		SetSliderOptionValueST( value )
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_S8_desc")
	endEvent
endState

; AddSliderOptionST("STATE_MAX_SLAVERY_LEVEL", "$Max slavery level", _SDGVP_config_max_slavery_level)
state STATE_MAX_SLAVERY_LEVEL ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( _SDGVP_config_max_slavery_level.GetValue() as Float )
		SetSliderDialogDefaultValue( 6.0 )
		SetSliderDialogRange( 1.0, 6.0 )
		SetSliderDialogInterval( 1.0 )
	endEvent

	event OnSliderAcceptST(float value)
		; Max level can't go below min level
		If ( value < (_SDGVP_config_min_slavery_level.GetValue() as Float) )
			value = _SDGVP_config_min_slavery_level.GetValue() as Float
		EndIf
		_SDGVP_config_max_slavery_level.SetValue( value )
		SetSliderOptionValueST( value )
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_S9_desc")
	endEvent
endState

; AddSliderOptionST("STATE_SLAVERY_LEVEL_MULT", "$Slavery exposure cooldown multiplier", _SDGVP_config_slavery_level_mult)
state STATE_SLAVERY_LEVEL_MULT ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( _SDGVP_config_slavery_level_mult.GetValue() as Float )
		SetSliderDialogDefaultValue( 0.8 )
		SetSliderDialogRange( 0.0, 2.0 )
		SetSliderDialogInterval( 0.1 )
	endEvent

	event OnSliderAcceptST(float value)
		_SDGVP_config_slavery_level_mult.SetValue( value )
		SetSliderOptionValueST( value, "{1}" )
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_S10_desc")
	endEvent
endState

; CONFIG PAGE - MASTER SATISFACTION ---------------------------------------------------------------

; AddSliderOptionST("STATE_SAT_HAPPY", "$Happy day threshold", _SD_iSatHappyThreshold)
state STATE_SAT_HAPPY ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( StorageUtil.GetIntValue(none, "_SD_iSatHappyThreshold", 80) as Float )
		SetSliderDialogDefaultValue( 80.0 )
		SetSliderDialogRange( 50.0, 100.0 )
		SetSliderDialogInterval( 1.0 )
	endEvent

	event OnSliderAcceptST(float value)
		; Happy threshold must stay above the unhappy threshold
		Float fUnhappy = StorageUtil.GetIntValue(none, "_SD_iSatUnhappyThreshold", 20) as Float
		If ( value <= fUnhappy )
			value = fUnhappy + 1.0
		EndIf
		StorageUtil.SetIntValue(none, "_SD_iSatHappyThreshold", value as Int)
		SetSliderOptionValueST( value, "{0} %" )
	endEvent

	event OnHighlightST()
		SetInfoText("$Daily satisfaction above this level counts as a happy day")
	endEvent
endState

; AddSliderOptionST("STATE_SAT_UNHAPPY", "$Unhappy day threshold", _SD_iSatUnhappyThreshold)
state STATE_SAT_UNHAPPY ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( StorageUtil.GetIntValue(none, "_SD_iSatUnhappyThreshold", 20) as Float )
		SetSliderDialogDefaultValue( 20.0 )
		SetSliderDialogRange( 0.0, 50.0 )
		SetSliderDialogInterval( 1.0 )
	endEvent

	event OnSliderAcceptST(float value)
		; Unhappy threshold must stay below the happy threshold
		Float fHappy = StorageUtil.GetIntValue(none, "_SD_iSatHappyThreshold", 80) as Float
		If ( value >= fHappy )
			value = fHappy - 1.0
		EndIf
		StorageUtil.SetIntValue(none, "_SD_iSatUnhappyThreshold", value as Int)
		SetSliderOptionValueST( value, "{0} %" )
	endEvent

	event OnHighlightST()
		SetInfoText("$Daily satisfaction below this level counts as an unhappy day")
	endEvent
endState

; AddSliderOptionST("STATE_SAT_EVALUATION_DAYS", "$Evaluation period", _SD_iSatEvaluationDays)
state STATE_SAT_EVALUATION_DAYS ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( StorageUtil.GetIntValue(none, "_SD_iSatEvaluationDays", 10) as Float )
		SetSliderDialogDefaultValue( 10.0 )
		SetSliderDialogRange( 1.0, 30.0 )
		SetSliderDialogInterval( 1.0 )
	endEvent

	event OnSliderAcceptST(float value)
		StorageUtil.SetIntValue(none, "_SD_iSatEvaluationDays", value as Int)
		SetSliderOptionValueST( value, "$SD_DAYS" )
	endEvent

	event OnHighlightST()
		SetInfoText("$Number of days before the master evaluates the slave for promotion or disposal")
	endEvent
endState

; AddSliderOptionST("STATE_SAT_CHECKPOINT_HOURS", "$Checkpoint interval", _SD_fSatCheckpointHours)
state STATE_SAT_CHECKPOINT_HOURS ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( StorageUtil.GetFloatValue(none, "_SD_fSatCheckpointHours", 2.0) )
		SetSliderDialogDefaultValue( 2.0 )
		SetSliderDialogRange( 1.0, 12.0 )
		SetSliderDialogInterval( 0.5 )
	endEvent

	event OnSliderAcceptST(float value)
		StorageUtil.SetFloatValue(none, "_SD_fSatCheckpointHours", value)
		SetSliderOptionValueST( value, "{1} hours" )
	endEvent

	event OnHighlightST()
		SetInfoText("$Game hours between timed slavery events (punishment, sex, tasks)")
	endEvent
endState

; AddSliderOptionST("STATE_SAT_PUNISHED", "$SD_SLIDER_P0_SAT_PUNISHED", _SD_iSatPunishedThreshold)
state STATE_SAT_PUNISHED ; SLIDER
	event OnSliderOpenST()
		OpenSatStateSliderDialog("_SD_iSatPunishedThreshold", _satPunishedDefault, True)
	endEvent

	event OnSliderAcceptST(float value)
		AcceptSatTriggerSliderST(value, "_SD_iSatPunishedThreshold", "_SD_iSatPardonThreshold", _satPardonDefault)
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_S17_desc")
	endEvent
endState

; AddSliderOptionST("STATE_SAT_PARDON", "$SD_SLIDER_P0_SAT_PARDON", _SD_iSatPardonThreshold)
state STATE_SAT_PARDON ; SLIDER
	event OnSliderOpenST()
		OpenSatStateSliderDialog("_SD_iSatPardonThreshold", _satPardonDefault, False)
	endEvent

	event OnSliderAcceptST(float value)
		AcceptSatClearSliderST(value, "_SD_iSatPardonThreshold", "_SD_iSatPunishedThreshold", _satPunishedDefault)
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_S18_desc")
	endEvent
endState

; AddSliderOptionST("STATE_SAT_LEASHED", "$SD_SLIDER_P0_SAT_LEASHED", _SD_iSatLeashedThreshold)
state STATE_SAT_LEASHED ; SLIDER
	event OnSliderOpenST()
		OpenSatStateSliderDialog("_SD_iSatLeashedThreshold", _satLeashedDefault, True)
	endEvent

	event OnSliderAcceptST(float value)
		AcceptSatTriggerSliderST(value, "_SD_iSatLeashedThreshold", "_SD_iSatUnleashThreshold", _satUnleashDefault)
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_S19_desc")
	endEvent
endState

; AddSliderOptionST("STATE_SAT_UNLEASH", "$SD_SLIDER_P0_SAT_UNLEASH", _SD_iSatUnleashThreshold)
state STATE_SAT_UNLEASH ; SLIDER
	event OnSliderOpenST()
		OpenSatStateSliderDialog("_SD_iSatUnleashThreshold", _satUnleashDefault, False)
	endEvent

	event OnSliderAcceptST(float value)
		AcceptSatClearSliderST(value, "_SD_iSatUnleashThreshold", "_SD_iSatLeashedThreshold", _satLeashedDefault)
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_S20_desc")
	endEvent
endState

; CONFIG PAGE - BODY ------------------------------------------------------------------------------

; AddToggleOptionST("STATE_CBBE", "$SD_OPTION_P0_USING_CBBE", _SDGVP_config_cbbe)
state STATE_CBBE ; TOGGLE
	event OnSelectST()
		ToggleGlobalOptionST( _SDGVP_config_cbbe )
		ForcePageReset()
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_B4")
	endEvent
endState

; AddToggleOptionST("STATE_CUSTOM_CLOTHING", "$SD_OPTION_P0_USE_CUSTOM_CLOTHING", _SDGVP_config_custom_cloths)
state STATE_CUSTOM_CLOTHING ; TOGGLE
	event OnSelectST()
		Bool bEnabled = ToggleGlobalOptionST( _SDGVP_config_custom_cloths )
		StorageUtil.SetIntValue( kPlayer, "_SD_iCustomSlaveRags", _SDGVP_config_custom_cloths.GetValueInt() )
		If ( bEnabled )
			ShowMessage("$_SDOID_config_B7_MSG", False, "$SD_OK")
		EndIf
		ForcePageReset()
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_B7")
	endEvent
endState

; AddToggleOptionST("STATE_MALE_FLACID", "$SD_OPTION_P0_USE_MALE_ERRECT_BODYSUIT", _SDGVP_config_maleflacid) - currently hidden
state STATE_MALE_FLACID ; TOGGLE
	event OnSelectST()
		ToggleGlobalOptionST( _SDGVP_config_maleflacid )
		ForcePageReset()
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_B5")
	endEvent
endState

; CONFIG PAGE - ESCAPE ----------------------------------------------------------------------------

; AddSliderOptionST("STATE_BUYOUT", "$SD_SLIDER_P0_BYOUT_AMOUNT", _SDGVP_config_buyout)
state STATE_BUYOUT ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( _SDGVP_config_buyout.GetValue() as Float )
		SetSliderDialogDefaultValue( 500.0 )
		SetSliderDialogRange( 250.0, 1500.0 )
		SetSliderDialogInterval( 10.0 )
	endEvent

	event OnSliderAcceptST(float value)
		_SDGVP_config_buyout.SetValue( value )
		SetSliderOptionValueST( value, "$SD_GOLD" )
	endEvent

	event OnDefaultST()
		_SDGVP_config_buyout.SetValue( 500.0 )
		SetSliderOptionValueST( 500.0, "$SD_GOLD" )
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_S3")
	endEvent
endState

; AddSliderOptionST("STATE_ESCAPE_RADIUS", "$SD_SLIDER_P0_ESCAPE_RADIUS", _SDGVP_config_escape_radius)
state STATE_ESCAPE_RADIUS ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( _SDGVP_config_escape_radius.GetValue() as Float )
		SetSliderDialogDefaultValue( 3072.0 )
		SetSliderDialogRange( 1536.0, 3072.0 )
		SetSliderDialogInterval( 32.0 )
	endEvent

	event OnSliderAcceptST(float value)
		_SDGVP_config_escape_radius.SetValue( value )
		SetSliderOptionValueST( value, "$SD_UNITS" )
	endEvent

	event OnDefaultST()
		_SDGVP_config_escape_radius.SetValue( 3072.0 )
		SetSliderOptionValueST( 3072.0, "$SD_UNITS" )
	endEvent

	event OnHighlightST()
		SetInfoText( unitsToRealWorld( _SDGVP_config_escape_radius.GetValue() as Float ) )
	endEvent
endState

; AddSliderOptionST("STATE_ESCAPE_TIMER", "$SD_SLIDER_P0_ESCAPE_TIMER", _SDGVP_config_escape_timer)
state STATE_ESCAPE_TIMER ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( _SDGVP_config_escape_timer.GetValue() as Float )
		SetSliderDialogDefaultValue( 300.0 )
		SetSliderDialogRange( 15.0, 600.0 )
		SetSliderDialogInterval( 5.0 )
	endEvent

	event OnSliderAcceptST(float value)
		_SDGVP_config_escape_timer.SetValue( value )
		SetSliderOptionValueST( value, "$SD_SECONDS" )
	endEvent

	event OnDefaultST()
		_SDGVP_config_escape_timer.SetValue( 300.0 )
		SetSliderOptionValueST( 300.0, "$SD_SECONDS" )
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_S5")
	endEvent
endState

; AddSliderOptionST("STATE_DISPOSITION_THRESHOLD", "$Disposition threshold", _SDGVP_config_disposition_threshold)
state STATE_DISPOSITION_THRESHOLD ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( _SDGVP_config_disposition_threshold.GetValue() as Float )
		SetSliderDialogDefaultValue( 5.0 )
		SetSliderDialogRange( 1.0, 20.0 )
		SetSliderDialogInterval( 1.0 )
	endEvent

	event OnSliderAcceptST(float value)
		_SDGVP_config_disposition_threshold.SetValue( value )
		SetSliderOptionValueST( value, "{1}" )
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_S11_desc")
	endEvent
endState

; AddSliderOptionST("STATE_JOIN_DAYS", "$Min days to join", _SDGVP_config_join_days)
state STATE_JOIN_DAYS ; SLIDER
	event OnSliderOpenST()
		SetSliderDialogStartValue( _SDGVP_config_join_days.GetValue() as Float )
		SetSliderDialogDefaultValue( 5.0 )
		SetSliderDialogRange( 0.0, 100.0 )
		SetSliderDialogInterval( 1.0 )
	endEvent

	event OnSliderAcceptST(float value)
		_SDGVP_config_join_days.SetValue( value )
		SetSliderOptionValueST( value, "$SD_DAYS" )
	endEvent

	event OnDefaultST()
		_SDGVP_config_join_days.SetValue( 5.0 )
		SetSliderOptionValueST( 5.0, "$SD_DAYS" )
	endEvent

	event OnHighlightST()
		SetInfoText( decimalDaysToString( _SDGVP_config_join_days.GetValue() as Float ) )
	endEvent
endState

; AddToggleOptionST("STATE_HARDCORE", "$SD_OPTION_P0_HARDCORE", _SDGVP_config_hardcore)
state STATE_HARDCORE ; TOGGLE
	event OnSelectST()
		ToggleGlobalOptionST( _SDGVP_config_hardcore )
		ForcePageReset()
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_B9")
	endEvent
endState

; STATUS PAGE -------------------------------------------------------------------------------------

; AddTextOptionST("STATE_MOD_ACTION", s_config_T1_text[i_T1_action], s_config_T1_value[i_T1_action])
state STATE_MOD_ACTION ; TEXT
	event OnSelectST()
		_SDGVP_state_mcm.SetValue( i_T1_action )
		ForcePageReset()
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_T1")
	endEvent
endState

; AddToggleOptionST("STATE_SAFEWORD", "$SAFE WORD", False)
state STATE_SAFEWORD ; TOGGLE
	event OnSelectST()
		If (StorageUtil.GetIntValue(kPlayer, "_SD_iEnslaved") == 1)
			_SDGVP_config_safeword.SetValue(1)
			Debug.MessageBox("FPOON! (Safe word. Quit this menu to cancel your enslavement.)")
		Else
			Debug.MessageBox("FPOON! (Safe word. Quit this menu to apply clean up events.)")
		Endif
		SendModEvent("SDClearSanguineDevices")
		ForcePageReset()
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_B21_desc")
	endEvent
endState

; AddToggleOptionST("STATE_LEASH", "$SD_TOGGLE_P1_LEASH", _leashRequested, GetLeashToggleFlag())
state STATE_LEASH ; TOGGLE
	event OnSelectST()
		; Send the requested state (not a blind toggle) and show it right away - the player alias applies it asynchronously
		_leashRequested = !_leashRequested
		SetToggleOptionValueST( _leashRequested )
		SendModEvent("SDToggleLeash", "", _leashRequested as Float)
	endEvent

	event OnHighlightST()
		SetInfoText("$_SDOID_config_B22_desc")
	endEvent
endState

; CONTROLS PAGE -----------------------------------------------------------------------------------

; AddKeyMapOptionST("STATE_KEY_POSITION_RESET", "$SD_KEYMAP_P2_POSITION_RESET", config._SDUIP_keys[0])
state STATE_KEY_POSITION_RESET ; KEYMAP
	event OnKeyMapChangeST(int keyCode, string conflictControl, string conflictName)
		RemapKeyST(0, keyCode, conflictControl, conflictName)
	endEvent
endState

; AddKeyMapOptionST("STATE_KEY_UNSTICK", "$SD_KEYMAP_P2_UNSTICK", config._SDUIP_keys[1])
state STATE_KEY_UNSTICK ; KEYMAP
	event OnKeyMapChangeST(int keyCode, string conflictControl, string conflictName)
		RemapKeyST(1, keyCode, conflictControl, conflictName)
	endEvent
endState

; AddKeyMapOptionST("STATE_KEY_MOVE_UP", "$SD_KEYMAP_P2_MOVE_UP", config._SDUIP_keys[2])
state STATE_KEY_MOVE_UP ; KEYMAP
	event OnKeyMapChangeST(int keyCode, string conflictControl, string conflictName)
		RemapKeyST(2, keyCode, conflictControl, conflictName)
	endEvent
endState

; AddKeyMapOptionST("STATE_KEY_MOVE_CLOSER", "$SD_KEYMAP_P2_MOVE_CLOSER", config._SDUIP_keys[3]) - currently hidden
state STATE_KEY_MOVE_CLOSER ; KEYMAP
	event OnKeyMapChangeST(int keyCode, string conflictControl, string conflictName)
		RemapKeyST(3, keyCode, conflictControl, conflictName)
	endEvent
endState

; AddKeyMapOptionST("STATE_KEY_MOVE_AWAY", "$SD_KEYMAP_P2_MOVE_AWAY", config._SDUIP_keys[4]) - currently hidden
state STATE_KEY_MOVE_AWAY ; KEYMAP
	event OnKeyMapChangeST(int keyCode, string conflictControl, string conflictName)
		RemapKeyST(4, keyCode, conflictControl, conflictName)
	endEvent
endState

; AddKeyMapOptionST("STATE_KEY_MOVE_DOWN", "$SD_KEYMAP_P2_MOVE_DOWN", config._SDUIP_keys[5])
state STATE_KEY_MOVE_DOWN ; KEYMAP
	event OnKeyMapChangeST(int keyCode, string conflictControl, string conflictName)
		RemapKeyST(5, keyCode, conflictControl, conflictName)
	endEvent
endState

; AddKeyMapOptionST("STATE_KEY_SURRENDER", "$SD_KEYMAP_P2_SURRENDER", config._SDUIP_keys[6])
state STATE_KEY_SURRENDER ; KEYMAP
	event OnKeyMapChangeST(int keyCode, string conflictControl, string conflictName)
		RemapKeyST(6, keyCode, conflictControl, conflictName)
	endEvent
endState

; ADDONS PAGE -------------------------------------------------------------------------------------

; AddToggleOptionST("STATE_ADDON_FROSTFALL", "> " + _SDGVP_quests_addon_subToggle_name[FROSTFALL_ADDON_IDX], ...)
state STATE_ADDON_FROSTFALL ; TOGGLE
	event OnSelectST()
		ToggleGlobalOptionST( _SDGVP_quests_addon_subToggle[FROSTFALL_ADDON_IDX] )
		ForcePageReset()
	endEvent
endState

; HELP PAGE ---------------------------------------------------------------------------------------

; AddTextOptionST("STATE_HELP_START", "$SD_TEXT_P4_START_HELP", "$SD_HELP")
state STATE_HELP_START ; TEXT
	event OnSelectST()
		ShowMessage("$_SDOID_help_T1_1", False, "$SD_OK")
	endEvent
endState

; AddTextOptionST("STATE_HELP_STOP", "$SD_TEXT_P4_STOP_HELP", "$SD_HELP")
state STATE_HELP_STOP ; TEXT
	event OnSelectST()
		ShowMessage("$_SDOID_help_T2_1", False, "$SD_OK")
	endEvent
endState

; AddTextOptionST("STATE_HELP_GET_ENSLAVED", "$SD_TEXT_P4_GET_ENSLAVED_HELP", "$SD_HELP")
state STATE_HELP_GET_ENSLAVED ; TEXT
	event OnSelectST()
		ShowMessage("$_SDOID_help_T3_1", False, "$SD_OK")
	endEvent
endState

; AddTextOptionST("STATE_HELP_ESCAPE", "$SD_TEXT_P4_ESCAPE_HELP", "$SD_HELP")
state STATE_HELP_ESCAPE ; TEXT
	event OnSelectST()
		ShowMessage("$_SDOID_help_T4_1", False, "$SD_OK")
	endEvent
endState

; AddTextOptionST("STATE_HELP_THUGS", "$SD_TEXT_P4_THUGS_HELP", "$SD_HELP")
state STATE_HELP_THUGS ; TEXT
	event OnSelectST()
		ShowMessage("$_SDOID_help_T5_1", False, "$SD_OK")
	endEvent
endState

; AddTextOptionST("STATE_HELP_SPRIGGAN_ARMOR", "$SD_TEXT_P4_SPRIGGAN_ARMOR_HELP", "$SD_HELP")
state STATE_HELP_SPRIGGAN_ARMOR ; TEXT
	event OnSelectST()
		ShowMessage("$_SDOID_help_T6_1", False, "$SD_OK")
	endEvent
endState

; AddTextOptionST("STATE_HELP_ENSLAVEMENT_COMPLETED", "$SD_TEXT_P4_ENSLAVEMENT_COMPLETED_HELP", "$SD_HELP")
state STATE_HELP_ENSLAVEMENT_COMPLETED ; TEXT
	event OnSelectST()
		ShowMessage("$_SDOID_help_T7_1", False, "$SD_OK")
	endEvent
endState

; AddTextOptionST("STATE_HELP_ARMOR_N_RACES", "$SD_TEXT_P4_ARMOR_N_RACES_HELP", "$SD_HELP")
state STATE_HELP_ARMOR_N_RACES ; TEXT
	event OnSelectST()
		ShowMessage("$_SDOID_help_T8_1", False, "$SD_OK")
	endEvent
endState
