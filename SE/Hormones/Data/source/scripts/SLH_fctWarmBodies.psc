Scriptname SLH_fctWarmBodies Hidden

;===========================================================================
; Warm Bodies integration (ported from SexLab Warm Bodies - _slff_playerAlias)
; - Activity tokens : running, sprinting and combat feed the metabolism token,
;                     time spent outdoors feeds the pigmentation token
;                     (both are converted into hormones after sleep)
; - Frostfall heat  : body heat from metabolism, activity, sex, masters,
;                     parasites, curses and seasons lowers Frostfall exposure
;
; Stateless global functions - no plugin property is needed:
; - state is kept in StorageUtil
; - the heal spell is looked up from Skyrim.esm
; - Frostfall is only called through FrostUtil once detected
; Everything is skipped while the standalone 'SexLab Warmbodies.esp' is
; loaded, so its effects are never applied twice, and the player is asked
; on each game load to disable it.
;
; State (StorageUtil):
;   none    _SLH_iWarmBodiesEnabled          Int    MCM toggle, enabled by default
;   none    _SLH_iWarmBodiesStandalone       Int    1 if the standalone plugin is loaded
;   none    _SLH_iWarmBodiesFrostfall        Int    1 once the Frostfall API is detected
;   none    _SLH_iWarmBodiesDaysInYear       Int    calendar length (SIPSetDaysInYear)
;   none    _SLH_iWarmBodiesDaysCount        Int    day of the year (SIPSetDaysCount), -1 if unknown
;   none    _SLH_fWarmBodiesLastHourlyCheck  Float  game time of the last hourly exposure update
;   player  _SLFF_fBaseRate                  Float  exposure rate multiplier (shared with Warm Bodies)
;===========================================================================

;---------------------------------------------------------------------------
; Settings
;---------------------------------------------------------------------------
String Function enabledConfigKey() Global
	Return "_SLH_iWarmBodiesEnabled"
EndFunction

Bool Function isEnabled() Global
	Return StorageUtil.GetIntValue(none, enabledConfigKey(), 1) == 1
EndFunction

Function setEnabled(Bool bEnabled) Global
	StorageUtil.SetIntValue(none, enabledConfigKey(), bEnabled as Int)
	debugTrace("Warm Bodies " + bEnabled)
EndFunction

String Function warmBodiesPlugin() Global
	Return "SexLab Warmbodies.esp"
EndFunction

String Function frostfallPlugin() Global
	Return "Frostfall.esp"
EndFunction

; Exposure above which the player is too cold to be comfortable
; 0-19.9 Warm / 20-39.9 Comfortable / 40-59.9 Cold / 60-79.9 Very Cold / 80-99.9 Freezing / 100-120 Freezing to Death
Float Function coldLimit() Global
	Return 70.0
EndFunction

Float Function exposureAdjust() Global
	Return -2.0
EndFunction

; Interval of the original Warm Bodies update loop - per tick changes are
; scaled to the caller's interval to keep the same rate over time
Float Function referenceTickSeconds() Global
	Return 3.0
EndFunction

; Vanilla 'Healing' spell
Spell Function healSpell() Global
	Return Game.GetFormFromFile(0x00012FCC, "Skyrim.esm") as Spell
EndFunction

Float Function baseRate(Actor kPlayer) Global
	If !StorageUtil.HasFloatValue(kPlayer, "_SLFF_fBaseRate")
		StorageUtil.SetFloatValue(kPlayer, "_SLFF_fBaseRate", 1.0)
	EndIf

	Return StorageUtil.GetFloatValue(kPlayer, "_SLFF_fBaseRate")
EndFunction

;---------------------------------------------------------------------------
; Detection
;---------------------------------------------------------------------------
; Call on game load
Function maintenance(Actor kPlayer) Global
	Bool bStandalone = Game.GetModByName(warmBodiesPlugin()) != 255
	StorageUtil.SetIntValue(none, "_SLH_iWarmBodiesStandalone", bStandalone as Int)
	StorageUtil.SetIntValue(none, "_SLH_iWarmBodiesFrostfall", 0)

	If bStandalone
		debugTrace("maintenance - standalone '" + warmBodiesPlugin() + "' detected, integration disabled")
		; Turning the option off is how the player keeps the standalone mod instead
		If isEnabled()
			warnStandaloneLoaded()
		EndIf
		Return
	EndIf

	debugTrace("maintenance - enabled: " + isEnabled() + " Frostfall: " + detectFrostfall() + " base rate: " + baseRate(kPlayer))
EndFunction

; Shown on every load until the standalone plugin is removed or the option is turned off
Function warnStandaloneLoaded() Global
	Debug.MessageBox("[Hormones] Warm Bodies is now built into SexLab Hormones.\n\nPlease disable '" + warmBodiesPlugin() + "' in your load order. Hormones' own Warm Bodies features stay off while it is loaded.\n\nTo keep using the standalone mod instead, turn off Warm Bodies in the Hormones MCM (Transformations page).")
EndFunction

Bool Function isStandaloneLoaded() Global
	Return StorageUtil.GetIntValue(none, "_SLH_iWarmBodiesStandalone") == 1
EndFunction

; Frostfall is only called once its plugin is found, to avoid unbound script errors
Bool Function detectFrostfall() Global
	If StorageUtil.GetIntValue(none, "_SLH_iWarmBodiesFrostfall") == 1
		Return True
	EndIf

	If (Game.GetModByName(frostfallPlugin()) == 255) || (FrostUtil.GetAPIVersion() <= 0.0)
		Return False
	EndIf

	StorageUtil.SetIntValue(none, "_SLH_iWarmBodiesFrostfall", 1)
	Debug.Trace("[SLH] Frostfall detected - Warm Bodies exposure enabled")
	Return True
EndFunction

Bool Function isTokenTrackingActive() Global
	Return isEnabled() && !isStandaloneLoaded()
EndFunction

Bool Function isExposureActive() Global
	Return isTokenTrackingActive() && detectFrostfall()
EndFunction

;---------------------------------------------------------------------------
; Frostfall adapter
;---------------------------------------------------------------------------
Float Function getExposure() Global
	Return FrostUtil.GetPlayerExposure()
EndFunction

; Single entry point for exposure changes, so every change is traced with its cause
Function modExposure(Float afAmount, String asReason, Float afLimit = -1.0) Global
	Float fBefore = FrostUtil.GetPlayerExposure()
	FrostUtil.ModPlayerExposure(afAmount, afLimit)
	debugTrace(asReason + " - amount: " + afAmount + " limit: " + afLimit + " exposure: " + fBefore + " -> " + FrostUtil.GetPlayerExposure())
EndFunction

;---------------------------------------------------------------------------
; Calendar (Skyrim Immersion Patch seasons)
;---------------------------------------------------------------------------
Function setDaysInYear(Int iDays) Global
	StorageUtil.SetIntValue(none, "_SLH_iWarmBodiesDaysInYear", iDays)
	debugTrace("Set days in year to " + iDays)
EndFunction

Function setDaysCount(Int iDays) Global
	StorageUtil.SetIntValue(none, "_SLH_iWarmBodiesDaysCount", iDays)
	debugTrace("Set days count to " + iDays)
EndFunction

Int Function getDaysInYear() Global
	Return StorageUtil.GetIntValue(none, "_SLH_iWarmBodiesDaysInYear", 365)
EndFunction

Int Function getDaysCount() Global
	Return StorageUtil.GetIntValue(none, "_SLH_iWarmBodiesDaysCount", -1)
EndFunction

;---------------------------------------------------------------------------
; Activity tokens
;---------------------------------------------------------------------------
Function modToken(Actor kPlayer, String asKey, Float fAmount, String asReason) Global
	StorageUtil.SetFloatValue(kPlayer, asKey, StorageUtil.GetFloatValue(kPlayer, asKey) + fAmount)
	debugTrace(asReason + " - " + asKey + ": " + StorageUtil.GetFloatValue(kPlayer, asKey))
EndFunction

Function updateActivityTokens(Actor kPlayer, Float fScale) Global
	If kPlayer.IsSprinting()
		modToken(kPlayer, "_SLH_fHormoneMetabolismToken", 0.2 * fScale, "Metabolism from sprinting")
	ElseIf kPlayer.IsRunning()
		modToken(kPlayer, "_SLH_fHormoneMetabolismToken", 0.1 * fScale, "Metabolism from running")
	EndIf
EndFunction

;---------------------------------------------------------------------------
; Body heat
;---------------------------------------------------------------------------
; Activity tokens, plus heat from metabolism and activity when cold
Function updateExposure(Actor kPlayer, Float fScale = 1.0) Global
	If !isTokenTrackingActive()
		Return
	EndIf

	updateActivityTokens(kPlayer, fScale)

	If isExposureActive() && (getExposure() >= coldLimit())
		applyMetabolicHeat(kPlayer, fScale)
	EndIf
EndFunction

; High metabolism = better cold resistance
Function applyMetabolicHeat(Actor kPlayer, Float fScale) Global
	Float fRate = baseRate(kPlayer)
	Float fMetabolismRate = 0.1 + (StorageUtil.GetFloatValue(kPlayer, "_SLH_fHormoneMetabolism") / 100.0)

	If kPlayer.IsOnMount()
		modExposure(((-1.0 * exposureAdjust() * fRate) - 10.0) * fScale, "Heat from horse")
	ElseIf kPlayer.IsSprinting()
		modExposure((-1.0 * fRate) * (fMetabolismRate * 2.0) * fScale, "Heat from sprinting")
	ElseIf kPlayer.IsRunning()
		modExposure((-1.0 * fRate) * fMetabolismRate * fScale, "Heat from running")
	Else
		modExposure((-1.0 * fRate) * (fMetabolismRate / 2.0) * fScale, "Heat from idle metabolism")
	EndIf

	If (kPlayer.GetEquippedItemType(0) == 11) || (kPlayer.GetEquippedItemType(1) == 11)
		modExposure(((-1.0 * exposureAdjust() * fRate) - 3.0) * fScale, "Heat from holding a torch")
	EndIf
EndFunction

Function applyMasterWarmth(Actor kPlayer, Float fScale) Global
	If StorageUtil.GetIntValue(kPlayer, "_SD_iEnslaved") != 1
		Return
	EndIf

	Actor kMaster = StorageUtil.GetFormValue(kPlayer, "_SD_CurrentOwner") as Actor
	If !kMaster
		debugTrace("Enslaved but no master found (_SD_CurrentOwner is None)")
		Return
	EndIf

	If getExposure() < 40.0
		Return
	EndIf

	Float fDistance = kPlayer.GetDistance(kMaster)
	If fDistance < 80.0
		modExposure(-10.0 * baseRate(kPlayer) * fScale, "Master heat")
	ElseIf fDistance < 150.0
		modExposure(-5.0 * baseRate(kPlayer) * fScale, "Master warmth")
	EndIf
EndFunction

; Sanguine Debauchery - freezing to death sends the player to the dreamworld
Function applyFrostfallMortality(Actor kPlayer) Global
	If StorageUtil.GetIntValue(kPlayer, "_SD_iFrostfallMortality") != 1
		Return
	EndIf

	Float fExposure = getExposure()
	If fExposure >= 100.0
		ObjectReference kStorage = StorageUtil.GetFormValue(kPlayer, "_SD_iSanguinePlayerStorage") as ObjectReference
		If (StorageUtil.GetIntValue(kPlayer, "_SD_iSanguineBlessings") >= 1) && kStorage && (kPlayer.GetParentCell() != kStorage.GetParentCell())
			debugTrace("Frostfall mortality: Sending SD Dreamworld event, exposure: " + fExposure)
			Debug.MessageBox("You collapse after nearly freezing to death and wake up back into Sanguine's lap.")
			kPlayer.SendModEvent("SDDreamworldPull")
		EndIf
	ElseIf (fExposure >= 80.0) && (Utility.RandomInt(0, 100) > 90)
		Debug.Notification("You are numb from the cold.")
	EndIf
EndFunction

; Parasites - infections and living armors keep their host warm
Function applyParasitesHeat(Actor kPlayer, Float fScale) Global
	If (StorageUtil.GetIntValue(kPlayer, "_SD_iSprigganInfected") == 1) || (StorageUtil.GetIntValue(kPlayer, "_SLP_toggleSprigganRoot") == 1)
		modExposure(exposureAdjust() * 2.0 * fScale, "Heat from spriggan infection", 10.0)
		healWhenWet(kPlayer)
	EndIf

	If (StorageUtil.GetIntValue(kPlayer, "_SLP_toggleLivingArmor") == 1) || (StorageUtil.GetIntValue(kPlayer, "_SLP_toggleTentacleMonster") == 1)
		modExposure(exposureAdjust() * 2.0 * fScale, "Heat from living armor / tentacle monster", 10.0)
		healWhenWet(kPlayer)
	EndIf

	If (StorageUtil.GetIntValue(kPlayer, "_SLP_toggleChaurusQueenArmor") == 1) || (StorageUtil.GetIntValue(kPlayer, "_SLP_toggleChaurusQueenBody") == 1)
		modExposure(exposureAdjust() * 1.5 * fScale, "Heat from chaurus queen", 10.0)
	EndIf
EndFunction

Function healWhenWet(Actor kPlayer) Global
	If (kPlayer.GetActorValuePercentage("health") < 0.8) && (FrostUtil.GetPlayerWetnessLevel() >= 1)
		Spell kHeal = healSpell()
		If kHeal
			kHeal.RemoteCast(kPlayer, kPlayer, kPlayer)
		EndIf
	EndIf
EndFunction

; Hormones - succubus and bimbo bodies run hot
Function applyCurseHeat(Actor kPlayer, Float fScale) Global
	If StorageUtil.GetIntValue(kPlayer, "_SLH_iSuccubus") == 1
		modExposure(exposureAdjust() * 2.0 * fScale, "Heat from succubus", (StorageUtil.GetFloatValue(kPlayer, "_SLH_fHormoneSuccubus") as Int) as Float)
	EndIf

	If StorageUtil.GetIntValue(kPlayer, "_SLH_iBimbo") == 1
		modExposure(exposureAdjust() * fScale, "Heat from bimbo", ((StorageUtil.GetFloatValue(kPlayer, "_SLH_fHormoneSexDrive") as Int) / 4) as Float)
	EndIf
EndFunction

; SexLab Stories - alternate starts
Function applyStoriesHeat(Actor kPlayer, Float fScale) Global
	Float fHeat = exposureAdjust() * baseRate(kPlayer) * 10.0 * fScale

	If StorageUtil.GetIntValue(none, "_SLS_iPlayerStartNordQueen") == 1
		If StorageUtil.GetIntValue(kPlayer, "_SLSL_iNordQueenPolymorphStage") <= 3
			modExposure(fHeat, "Heat from Nord Queen start")
		EndIf
	ElseIf StorageUtil.GetIntValue(none, "_SLS_iPlayerStartSexbot") == 1
		modExposure(fHeat, "Heat from Sexbot start")
	EndIf
EndFunction

Function applySexHeat(Actor kPlayer, Float fDivisor, String asPhase) Global
	If !isExposureActive()
		Return
	EndIf

	updateExposure(kPlayer)

	Float fExposure = getExposure()
	If fExposure < (coldLimit() / 2.0)
		debugTrace(asPhase + " - not cold enough for heat, exposure: " + fExposure)
		Return
	EndIf

	String sTemperature = " - warm temp"
	If FrostUtil.GetCurrentTemperature() < 10
		sTemperature = " - cold temp"
	EndIf

	modExposure((exposureAdjust() * baseRate(kPlayer)) / fDivisor, "Heat from " + asPhase + sTemperature)
EndFunction

Float Function getSeasonalExposure(Int iDaysInYear, Int iDaysCount, Int iHour) Global
	Int iDaysInSeason = iDaysInYear / 4
	If iDaysInSeason < 1
		Return 0.0
	EndIf

	Int iSeason = iDaysCount / iDaysInSeason
	Float fExposure = 0.0
	Float fNightMod = 1.0

	If iSeason == 0 ; Spring
		fExposure = 4.0 * (2.0 - Utility.RandomFloat(0.0, 2.5))
		fNightMod = 1.2
	ElseIf iSeason == 1 ; Summer
		fExposure = 6.0 * (1.0 - Utility.RandomFloat(0.0, 2.5))
		fNightMod = 0.5
	ElseIf iSeason == 2 ; Fall
		fExposure = 4.0 * (1.0 - Utility.RandomFloat(0.0, 1.5))
		fNightMod = 1.2
	ElseIf iSeason == 3 ; Winter
		fExposure = 6.0 * (3.0 - Utility.RandomFloat(0.0, 2.0))
		fNightMod = 1.5
	EndIf

	If (iHour < 8) || (iHour >= 20)
		fExposure *= fNightMod
	EndIf

	Return fExposure
EndFunction

;---------------------------------------------------------------------------
; Entry points
;---------------------------------------------------------------------------
; Main update loop - fElapsedSeconds is the caller's update interval
Function onUpdate(Actor kPlayer, Float fElapsedSeconds) Global
	If !kPlayer || !isTokenTrackingActive()
		Return
	EndIf

	Float fScale = fElapsedSeconds / referenceTickSeconds()

	updateExposure(kPlayer, fScale)

	If !isExposureActive()
		Return
	EndIf

	applyMasterWarmth(kPlayer, fScale)
	applyFrostfallMortality(kPlayer)
	applyParasitesHeat(kPlayer, fScale)
	applyCurseHeat(kPlayer, fScale)
	applyStoriesHeat(kPlayer, fScale)

	debugTrace("onUpdate done - exposure: " + getExposure() + " temperature: " + FrostUtil.GetCurrentTemperature() + " wetness level: " + FrostUtil.GetPlayerWetnessLevel())
EndFunction

Function onLocationChange(Actor kPlayer) Global
	If !kPlayer || !isTokenTrackingActive()
		Return
	EndIf

	Bool bInterior = kPlayer.IsInInterior()

	If bInterior
		modToken(kPlayer, "_SLH_fHormonePigmentationToken", -0.1, "Pigmentation from interior")
	Else
		modToken(kPlayer, "_SLH_fHormonePigmentationToken", 0.1, "Pigmentation from exterior")
	EndIf

	If !isExposureActive()
		Return
	EndIf

	Float fRate = baseRate(kPlayer)
	Int iHour = getCurrentHourOfDay()
	debugTrace("Changing location - interior: " + bInterior + " hour: " + iHour + " exposure: " + getExposure())

	; Base bonus for changing location
	If getExposure() >= (coldLimit() / 4.0)
		modExposure(-0.2 * fRate, "Heat from changing location")
	EndIf

	Int iDaysCount = getDaysCount()
	If !bInterior && (iDaysCount != -1)
		modExposure(getSeasonalExposure(getDaysInYear(), iDaysCount, iHour) * fRate, "Seasonal exposure (day " + iDaysCount + "/" + getDaysInYear() + ")")
	EndIf

	; Game time is in days - compare elapsed hours so the check survives midnight rollover
	Float fNow = Utility.GetCurrentGameTime()
	If ((fNow - StorageUtil.GetFloatValue(none, "_SLH_fWarmBodiesLastHourlyCheck")) * 24.0) >= 1.0
		updateExposure(kPlayer)
		StorageUtil.SetFloatValue(none, "_SLH_fWarmBodiesLastHourlyCheck", fNow)
	EndIf
EndFunction

Function onHit(Actor kPlayer, ObjectReference akAggressor) Global
	If !kPlayer || !akAggressor || !isTokenTrackingActive()
		Return
	EndIf

	If isExposureActive() && (getExposure() >= coldLimit())
		modExposure(baseRate(kPlayer), "Combat hit")
	EndIf

	modToken(kPlayer, "_SLH_fHormoneMetabolismToken", 0.1, "Metabolism from combat")
EndFunction

Function onSexStage(Actor kPlayer) Global
	applySexHeat(kPlayer, 1.0, "sex stage")
EndFunction

Function onSexEnd(Actor kPlayer) Global
	applySexHeat(kPlayer, 2.0, "sex end")
EndFunction

; SLFFModExposure mod event - external heat source, for aroused actors only
Function onModExposure(Actor kActor, String asMessage, Float afHeat) Global
	Actor kPlayer = Game.GetPlayer()
	If !kActor
		kActor = kPlayer
	EndIf

	If !isExposureActive() || (StorageUtil.GetFloatValue(kActor, "_SLH_fHormoneSexDrive") < 20.0)
		debugTrace("Ignoring 'Mod exposure' event - active: " + isExposureActive() + " sex drive: " + StorageUtil.GetFloatValue(kActor, "_SLH_fHormoneSexDrive"))
		Return
	EndIf

	updateExposure(kPlayer)

	debugTrace("Receiving 'Mod exposure' event - heat: " + afHeat + " message: " + asMessage)
	If asMessage != ""
		Debug.Notification(asMessage)
	EndIf

	modExposure((-1.0 * afHeat * baseRate(kPlayer)) * 0.1, "Heat from SLFFModExposure event")
EndFunction

;---------------------------------------------------------------------------
; Internals
;---------------------------------------------------------------------------
Int Function getCurrentHourOfDay() Global
	Float fTime = Utility.GetCurrentGameTime()
	fTime -= Math.Floor(fTime)
	Return (fTime * 24.0) as Int
EndFunction

Function debugTrace(String traceMsg) Global
	If StorageUtil.GetIntValue(none, "_SLH_debugTraceON") == 1
		Debug.Trace("[SLH_fctWarmBodies] " + traceMsg)
	EndIf
EndFunction
