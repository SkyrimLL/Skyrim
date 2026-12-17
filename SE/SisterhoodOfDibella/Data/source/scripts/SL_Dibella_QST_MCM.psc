Scriptname SL_Dibella_QST_MCM extends SKI_ConfigBase
{MCM menu for Sisterhood of Dibella. Replaces the in-game config activators SL_Dibella_TRG_sexchangeConfig and SL_Dibella_TRG_LightControl.}

; SCRIPT VERSION ----------------------------------------------------------------------------------

int function GetVersion()
	return 4
endFunction

; PROPERTIES --------------------------------------------------------------------------------------

; Blessings and quests (from SL_Dibella_TRG_sexchangeConfig)
GlobalVariable Property _SLSD_HormonesSexChange  		Auto
GlobalVariable Property _SLSD_TempleSweatON  			Auto
GlobalVariable Property _SLSD_GV_BardsCollegeQuestON  	Auto
GlobalVariable Property _SLSD_GV_MaraLoveQuestON  		Auto

; Temple lights (from SL_Dibella_TRG_LightControl)
ObjectReference Property _SLSD_NaturalLightsMarker 		Auto
ObjectReference Property _SLSD_DaedricLightsMarker 		Auto
GlobalVariable Property _SLSD_TempleNaturalLightsON 	Auto
GlobalVariable Property _SLSD_TempleDaedricLightsON 	Auto

; CONSTANTS ---------------------------------------------------------------------------------------

string Property DEFAULT_MOD_NAME = "Sisterhood of Dibella" AutoReadOnly

string Property PAGE_GENERAL = "$SLSD_pGeneral" AutoReadOnly
string Property PAGE_TEMPLE  = "$SLSD_pTemple" AutoReadOnly

; Path is relative to Data\Interface. 512x512 image centered in the MCM panel:
; X = 376 - (width / 2), Y = 223 - (height / 2), clamped to 0
string Property LOGO_PATH = "SexLab_DibellaCult/logo.dds" AutoReadOnly
float  Property LOGO_X    = 120.0 AutoReadOnly
float  Property LOGO_Y    = 0.0 AutoReadOnly

string Property KEY_PERK_POINTS       = "_SLSD_iTogglePerkPoints" AutoReadOnly
string Property KEY_GENDER_RESTRICTION = "_SLSD_iSexGenderRestriction" AutoReadOnly

; Default values match the GLOB records in SexLab_DibellaCult.esp
bool Property DEFAULT_SEX_CHANGE      = false AutoReadOnly
bool Property DEFAULT_TEMPLE_SWEAT    = false AutoReadOnly
bool Property DEFAULT_BARDS_COLLEGE   = true AutoReadOnly
bool Property DEFAULT_MARA_LOVE       = true AutoReadOnly
bool Property DEFAULT_PERK_POINTS     = false AutoReadOnly
bool Property DEFAULT_NATURAL_LIGHTS  = true AutoReadOnly
bool Property DEFAULT_DAEDRIC_LIGHTS  = false AutoReadOnly
int  Property DEFAULT_GENDER_RESTRICTION = 0 AutoReadOnly

; PRIVATE VARIABLES -------------------------------------------------------------------------------

string[] _genderRestrictionOptions

; INITIALIZATION ----------------------------------------------------------------------------------

; @overrides SKI_ConfigBase
event OnConfigInit()
	EnsureModName()
	InitPages()
	InitMenuOptions()
endEvent

; @implements SKI_QuestBase
event OnVersionUpdate(int a_version)
	Debug.Trace(self + ": Updating script to version " + a_version)
	EnsureModName()
	InitPages()
	InitMenuOptions()
endEvent

; MCM registration is keyed on ModName and silently fails when it is empty
function EnsureModName()
	if (ModName == "")
		ModName = DEFAULT_MOD_NAME
	endIf
endFunction

function InitPages()
	Pages = new string[2]
	Pages[0] = PAGE_GENERAL
	Pages[1] = PAGE_TEMPLE
endFunction

; Order matches the values stored in _SLSD_iSexGenderRestriction (0-3)
function InitMenuOptions()
	_genderRestrictionOptions = new string[4]
	_genderRestrictionOptions[0] = "$SLSD_mGENDER_BOTH"
	_genderRestrictionOptions[1] = "$SLSD_mGENDER_SAME"
	_genderRestrictionOptions[2] = "$SLSD_mGENDER_OPPOSITE"
	_genderRestrictionOptions[3] = "$SLSD_mGENDER_SEXLAB"
endFunction

; EVENTS ------------------------------------------------------------------------------------------

; @implements SKI_ConfigBase
event OnPageReset(string a_page)
	if (_genderRestrictionOptions.Length == 0)
		InitMenuOptions()
	endIf

	; The landing page (mod title selected, no page yet) shows the logo
	if (a_page == "")
		LoadCustomContent(LOGO_PATH, LOGO_X, LOGO_Y)
		return
	endIf
	UnloadCustomContent()

	SetCursorFillMode(TOP_TO_BOTTOM)

	if (a_page == PAGE_GENERAL)
		AddHeaderOption("$SLSD_hBlessings")
		AddToggleOptionST("STATE_SEX_CHANGE", "$SLSD_bSEX_CHANGE", IsGlobalOn(_SLSD_HormonesSexChange))
		AddToggleOptionST("STATE_PERK_POINTS", "$SLSD_bPERK_POINTS", GetPerkPointsEnabled())

		SetCursorPosition(1)
		AddHeaderOption("$SLSD_hQuests")
		AddToggleOptionST("STATE_BARDS_COLLEGE", "$SLSD_bBARDS_COLLEGE", IsGlobalOn(_SLSD_GV_BardsCollegeQuestON))
		AddToggleOptionST("STATE_MARA_LOVE", "$SLSD_bMARA_LOVE", IsGlobalOn(_SLSD_GV_MaraLoveQuestON))

	elseIf (a_page == PAGE_TEMPLE)
		AddHeaderOption("$SLSD_hTempleAmbiance")
		AddToggleOptionST("STATE_NATURAL_LIGHTS", "$SLSD_bNATURAL_LIGHTS", IsGlobalOn(_SLSD_TempleNaturalLightsON))
		AddToggleOptionST("STATE_DAEDRIC_LIGHTS", "$SLSD_bDAEDRIC_LIGHTS", IsGlobalOn(_SLSD_TempleDaedricLightsON))
		AddToggleOptionST("STATE_TEMPLE_SWEAT", "$SLSD_bTEMPLE_SWEAT", IsGlobalOn(_SLSD_TempleSweatON))

		SetCursorPosition(1)
		AddHeaderOption("$SLSD_hDonations")
		AddMenuOptionST("STATE_GENDER_RESTRICTION", "$SLSD_mGENDER_RESTRICTION", _genderRestrictionOptions[GetGenderRestriction()])
	endIf
endEvent

; SETTINGS ACCESS ---------------------------------------------------------------------------------

bool function IsGlobalOn(GlobalVariable akGlobal)
	return akGlobal.GetValue() != 0
endFunction

function SetGlobalOn(GlobalVariable akGlobal, bool abOn)
	akGlobal.SetValue(abOn as Int)
endFunction

bool function GetPerkPointsEnabled()
	return StorageUtil.GetIntValue(Game.GetPlayer(), KEY_PERK_POINTS) != 0
endFunction

function SetPerkPointsEnabled(bool abOn)
	StorageUtil.SetIntValue(Game.GetPlayer(), KEY_PERK_POINTS, abOn as Int)
endFunction

int function GetGenderRestriction()
	int value = StorageUtil.GetIntValue(Game.GetPlayer(), KEY_GENDER_RESTRICTION)
	if (value < 0 || value >= _genderRestrictionOptions.Length)
		return DEFAULT_GENDER_RESTRICTION
	endIf
	return value
endFunction

function SetGenderRestriction(int aiValue)
	StorageUtil.SetIntValue(Game.GetPlayer(), KEY_GENDER_RESTRICTION, aiValue)
endFunction

; Keeps the light marker in sync with its global
function SetTempleLights(GlobalVariable akGlobal, ObjectReference akMarker, bool abOn)
	SetGlobalOn(akGlobal, abOn)
	if (!akMarker)
		Debug.Trace(self + ": Missing temple light marker for " + akGlobal)
		return
	endIf
	if (abOn)
		akMarker.Enable()
	else
		akMarker.Disable()
	endIf
endFunction

; TOGGLE STATES -----------------------------------------------------------------------------------

state STATE_SEX_CHANGE ; TOGGLE
	event OnSelectST()
		bool newValue = !IsGlobalOn(_SLSD_HormonesSexChange)
		SetGlobalOn(_SLSD_HormonesSexChange, newValue)
		SetToggleOptionValueST(newValue)
	endEvent

	event OnDefaultST()
		SetGlobalOn(_SLSD_HormonesSexChange, DEFAULT_SEX_CHANGE)
		SetToggleOptionValueST(DEFAULT_SEX_CHANGE)
	endEvent

	event OnHighlightST()
		SetInfoText("$SLSD_bSEX_CHANGE_DESC")
	endEvent
endState

state STATE_PERK_POINTS ; TOGGLE
	event OnSelectST()
		bool newValue = !GetPerkPointsEnabled()
		SetPerkPointsEnabled(newValue)
		SetToggleOptionValueST(newValue)
	endEvent

	event OnDefaultST()
		SetPerkPointsEnabled(DEFAULT_PERK_POINTS)
		SetToggleOptionValueST(DEFAULT_PERK_POINTS)
	endEvent

	event OnHighlightST()
		SetInfoText("$SLSD_bPERK_POINTS_DESC")
	endEvent
endState

state STATE_BARDS_COLLEGE ; TOGGLE
	event OnSelectST()
		bool newValue = !IsGlobalOn(_SLSD_GV_BardsCollegeQuestON)
		SetGlobalOn(_SLSD_GV_BardsCollegeQuestON, newValue)
		SetToggleOptionValueST(newValue)
	endEvent

	event OnDefaultST()
		SetGlobalOn(_SLSD_GV_BardsCollegeQuestON, DEFAULT_BARDS_COLLEGE)
		SetToggleOptionValueST(DEFAULT_BARDS_COLLEGE)
	endEvent

	event OnHighlightST()
		SetInfoText("$SLSD_bBARDS_COLLEGE_DESC")
	endEvent
endState

state STATE_MARA_LOVE ; TOGGLE
	event OnSelectST()
		bool newValue = !IsGlobalOn(_SLSD_GV_MaraLoveQuestON)
		SetGlobalOn(_SLSD_GV_MaraLoveQuestON, newValue)
		SetToggleOptionValueST(newValue)
	endEvent

	event OnDefaultST()
		SetGlobalOn(_SLSD_GV_MaraLoveQuestON, DEFAULT_MARA_LOVE)
		SetToggleOptionValueST(DEFAULT_MARA_LOVE)
	endEvent

	event OnHighlightST()
		SetInfoText("$SLSD_bMARA_LOVE_DESC")
	endEvent
endState

state STATE_NATURAL_LIGHTS ; TOGGLE
	event OnSelectST()
		bool newValue = !IsGlobalOn(_SLSD_TempleNaturalLightsON)
		SetTempleLights(_SLSD_TempleNaturalLightsON, _SLSD_NaturalLightsMarker, newValue)
		SetToggleOptionValueST(newValue)
	endEvent

	event OnDefaultST()
		SetTempleLights(_SLSD_TempleNaturalLightsON, _SLSD_NaturalLightsMarker, DEFAULT_NATURAL_LIGHTS)
		SetToggleOptionValueST(DEFAULT_NATURAL_LIGHTS)
	endEvent

	event OnHighlightST()
		SetInfoText("$SLSD_bNATURAL_LIGHTS_DESC")
	endEvent
endState

state STATE_DAEDRIC_LIGHTS ; TOGGLE
	event OnSelectST()
		bool newValue = !IsGlobalOn(_SLSD_TempleDaedricLightsON)
		SetTempleLights(_SLSD_TempleDaedricLightsON, _SLSD_DaedricLightsMarker, newValue)
		SetToggleOptionValueST(newValue)
	endEvent

	event OnDefaultST()
		SetTempleLights(_SLSD_TempleDaedricLightsON, _SLSD_DaedricLightsMarker, DEFAULT_DAEDRIC_LIGHTS)
		SetToggleOptionValueST(DEFAULT_DAEDRIC_LIGHTS)
	endEvent

	event OnHighlightST()
		SetInfoText("$SLSD_bDAEDRIC_LIGHTS_DESC")
	endEvent
endState

state STATE_TEMPLE_SWEAT ; TOGGLE
	event OnSelectST()
		bool newValue = !IsGlobalOn(_SLSD_TempleSweatON)
		SetGlobalOn(_SLSD_TempleSweatON, newValue)
		SetToggleOptionValueST(newValue)
	endEvent

	event OnDefaultST()
		SetGlobalOn(_SLSD_TempleSweatON, DEFAULT_TEMPLE_SWEAT)
		SetToggleOptionValueST(DEFAULT_TEMPLE_SWEAT)
	endEvent

	event OnHighlightST()
		SetInfoText("$SLSD_bTEMPLE_SWEAT_DESC")
	endEvent
endState

; MENU STATES -------------------------------------------------------------------------------------

state STATE_GENDER_RESTRICTION ; MENU
	event OnMenuOpenST()
		SetMenuDialogOptions(_genderRestrictionOptions)
		SetMenuDialogStartIndex(GetGenderRestriction())
		SetMenuDialogDefaultIndex(DEFAULT_GENDER_RESTRICTION)
	endEvent

	event OnMenuAcceptST(int a_index)
		if (a_index < 0 || a_index >= _genderRestrictionOptions.Length)
			return
		endIf
		SetGenderRestriction(a_index)
		SetMenuOptionValueST(_genderRestrictionOptions[a_index])
	endEvent

	event OnDefaultST()
		SetGenderRestriction(DEFAULT_GENDER_RESTRICTION)
		SetMenuOptionValueST(_genderRestrictionOptions[DEFAULT_GENDER_RESTRICTION])
	endEvent

	event OnHighlightST()
		SetInfoText("$SLSD_mGENDER_RESTRICTION_DESC")
	endEvent
endState
