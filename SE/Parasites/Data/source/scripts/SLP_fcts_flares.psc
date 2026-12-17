Scriptname SLP_fcts_flares Hidden
{Hourly parasite flare scheduling: game clock, per-parasite chance and daily hold-off.
Stateless global functions - all state is persisted with StorageUtil on the host actor.}

; Global Flare Frequency slider value that maps to a 1.0x multiplier
Float Function DefaultFlareFrequency() Global
	Return 5.0
EndFunction

; Parasites eligible for hourly flares (single source of truth for the update loop and MCM)
String[] Function GetFlareParasites() Global
	String[] sParasites = new String[9]
	sParasites[0] = "SpiderEgg"
	sParasites[1] = "SpiderPenis"
	sParasites[2] = "ChaurusWorm"
	sParasites[3] = "ChaurusWormVag"
	sParasites[4] = "TentacleMonster"
	sParasites[5] = "FaceHugger"
	sParasites[6] = "FaceHuggerGag"
	sParasites[7] = "SprigganRoot"
	sParasites[8] = "ChaurusQueen"
	Return sParasites
EndFunction

; Default % chance per hour, per day of infection
Float Function GetDefaultFlareChance(String sParasite) Global
	If (sParasite == "TentacleMonster") || (sParasite == "FaceHugger") || (sParasite == "FaceHuggerGag")
		Return 3.0
	ElseIf (sParasite == "SprigganRoot")
		; Only rolled while the host is wet
		Return 5.0
	EndIf
	Return 2.0
EndFunction

String Function FlareChanceKey(String sParasite) Global
	Return "_SLP_flareChance" + sParasite
EndFunction

String Function FlareHoldDayKey(String sParasite) Global
	Return "_SLP_iFlareHoldDay" + sParasite
EndFunction

Function InitFlareChanceDefaults(Actor kActor) Global
	String[] sParasites = GetFlareParasites()
	Int i = 0
	While (i < sParasites.Length)
		If (!StorageUtil.HasFloatValue(kActor, FlareChanceKey(sParasites[i])))
			StorageUtil.SetFloatValue(kActor, FlareChanceKey(sParasites[i]), GetDefaultFlareChance(sParasites[i]))
		EndIf
		i += 1
	EndWhile
EndFunction

Function ResetFlareChanceDefaults(Actor kActor) Global
	String[] sParasites = GetFlareParasites()
	Int i = 0
	While (i < sParasites.Length)
		StorageUtil.SetFloatValue(kActor, FlareChanceKey(sParasites[i]), GetDefaultFlareChance(sParasites[i]))
		i += 1
	EndWhile
EndFunction

; ------- Game clock

Int Function GetCurrentGameDay() Global
	Return Math.Floor(Utility.GetCurrentGameTime())
EndFunction

Int Function GetCurrentGameHour() Global
	Return Math.Floor(Utility.GetCurrentGameTime() * 24.0)
EndFunction

; Returns true once per new in-game hour. Several elapsed hours (wait, sleep, travel) count as a single tick.
Bool Function ConsumeHourTick(Actor kActor) Global
	Int iCurrentHour = GetCurrentGameHour()
	Int iLastHour = StorageUtil.GetIntValue(kActor, "_SLP_iLastHourlyCheck", -1)

	If (iCurrentHour == iLastHour)
		Return False
	EndIf

	StorageUtil.SetIntValue(kActor, "_SLP_iLastHourlyCheck", iCurrentHour)
	; First run after install or load: start the clock without firing
	Return (iLastHour != -1)
EndFunction

; Returns true at most once per in-game hour for sKey. Throttles rolls made from frequent polls or events.
Bool Function ConsumeHourlyRoll(Actor kActor, String sKey) Global
	Int iCurrentHour = GetCurrentGameHour()
	String sStorageKey = "_SLP_iLastHourlyRoll" + sKey

	If (StorageUtil.GetIntValue(kActor, sStorageKey, -1) == iCurrentHour)
		Return False
	EndIf

	StorageUtil.SetIntValue(kActor, sStorageKey, iCurrentHour)
	Return True
EndFunction

; ------- Daily hold-off

Bool Function IsOnHold(Actor kActor, String sParasite) Global
	Return StorageUtil.GetIntValue(kActor, FlareHoldDayKey(sParasite), -1) == GetCurrentGameDay()
EndFunction

Function HoldUntilTomorrow(Actor kActor, String sParasite) Global
	StorageUtil.SetIntValue(kActor, FlareHoldDayKey(sParasite), GetCurrentGameDay())
EndFunction

; ------- Hourly lock (at most one parasite event per in-game hour)

Bool Function IsHourLocked(Actor kActor) Global
	Return StorageUtil.GetIntValue(kActor, "_SLP_iEventLockHour", -1) == GetCurrentGameHour()
EndFunction

Function LockCurrentHour(Actor kActor) Global
	StorageUtil.SetIntValue(kActor, "_SLP_iEventLockHour", GetCurrentGameHour())
EndFunction

; ------- Chance

; Days with the parasite since its infection date (0 on the infection day)
Int Function GetDaysInfected(Actor kActor, String sParasite) Global
	String sDateKey = "_SLP_i" + sParasite + "Date"
	If (sParasite == "SprigganRoot")
		sDateKey = "_SLP_iSprigganRootArmsDate"
	EndIf
	Return Game.QueryStat("Days Passed") - StorageUtil.GetIntValue(kActor, sDateKey)
EndFunction

; Spriggan roots only flare while the host is wet
Bool Function IsHostWet(Actor kActor) Global
	Weather currentWeather = Weather.GetCurrentWeather()
	Return kActor.IsSwimming() || ((currentWeather != None) && (currentWeather.GetClassification() == 2))
EndFunction

; % chance for this hour = per-parasite chance x days with the parasite (infection day counts as 1) x global frequency
Float Function GetHourlyFlareChance(Actor kActor, String sParasite, Int iDaysInfected) Global
	Float fFrequency = StorageUtil.GetFloatValue(kActor, "_SLP_flareDelay")
	If (fFrequency <= 0.0)
		Return 0.0
	EndIf

	If (iDaysInfected < 0)
		iDaysInfected = 0
	EndIf

	Float fBaseChance = StorageUtil.GetFloatValue(kActor, FlareChanceKey(sParasite), GetDefaultFlareChance(sParasite))
	Float fChance = fBaseChance * ((iDaysInfected + 1) as Float) * (fFrequency / DefaultFlareFrequency())

	If (fChance > 100.0)
		fChance = 100.0
	EndIf
	Return fChance
EndFunction

; True when the parasite is not on hold today and this hour's roll succeeds
Bool Function RollHourlyFlare(Actor kActor, String sParasite, Int iDaysInfected) Global
	If (IsOnHold(kActor, sParasite))
		Return False
	EndIf

	Float fChance = GetHourlyFlareChance(kActor, sParasite, iDaysInfected)
	Bool bFire = (fChance > 0.0) && (Utility.RandomFloat(0.0, 100.0) < fChance)
	Debug.Trace("[SLP] Hourly flare check: " + sParasite + " - days: " + iDaysInfected + " - chance: " + fChance + " - fire: " + bFire)
	Return bFire
EndFunction
