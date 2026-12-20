Scriptname _SDQS_fcts_leash Hidden
{ Adapter for the Leash Framework (Leash.esm) - soft dependency, every call is a no-op when the framework is not installed }

String Function GetModelPath() Global
	Return StorageUtil.GetStringValue(none, "_SD_sLeashModelPath", "Leash/hand_chain.nif")
EndFunction

Float Function GetMinLength() Global
	Return StorageUtil.GetFloatValue(none, "_SD_fLeashMinLength", 80.0)
EndFunction

Float Function GetMaxLength() Global
	Return StorageUtil.GetFloatValue(none, "_SD_fLeashMaxLength", 200.0)
EndFunction

Bool Function IsAvailable() Global
	Return (Game.GetModByName("Leash.esm") != 255)
EndFunction

Bool Function IsLeashedTo(Actor kHolder, Actor kLeashed) Global
	If (!IsAvailable()) || (kHolder == None) || (kLeashed == None)
		Return False
	EndIf
	Return LeashFramework.IsLeashed(kLeashed) && (LeashFramework.GetLeashHolder(kLeashed) == kHolder)
EndFunction

Bool Function Leash(Actor kHolder, Actor kLeashed) Global
	; The owner always holds the leash - never let the player become the holder
	If (!IsAvailable()) || (kHolder == None) || (kLeashed == None) || (kHolder == Game.GetPlayer())
		Return False
	EndIf
	If (!IsLeashedTo(kHolder, kLeashed))
		If (!LeashFramework.ApplyStandaloneLeash(kHolder, kLeashed, GetModelPath(), "NPC Neck [Neck]", "", "Leash1_", GetMinLength(), GetMaxLength(), True, True))
		; If (!LeashFramework.ApplyLeash(kHolder, kLeashed, "NPC Neck [Neck]", "Leash1_", GetMinLength(), GetMaxLength(), True))
			Return False
		EndIf
	EndIf
	EnforceHolderLeads(kLeashed)
	Return True
EndFunction

Function EnforceHolderLeads(Actor kLeashed) Global
	; Leashed actor follows the holder, and the holder is never held back by the leashed actor
	LeashFramework.SetLeashFollower(kLeashed, 0)
	LeashFramework.SetPreventOverstretchOverride(kLeashed, 0)
EndFunction

Bool Function Unleash(Actor kHolder, Actor kLeashed) Global
	; Only disconnects a leash held by kHolder - leashes applied by other mods are left alone
	If (!IsLeashedTo(kHolder, kLeashed))
		Return False
	EndIf
	Return LeashFramework.DisconnectLeash(kHolder, kLeashed)
EndFunction

Bool Function IsLeashed(Actor kLeashed) Global
	If (!IsAvailable()) || (kLeashed == None)
		Return False
	EndIf
	Return LeashFramework.IsLeashed(kLeashed)
EndFunction

Bool Function ForceUnleash(Actor kLeashed) Global
	; Emergency release - disconnects the leash whoever holds it (None holder = world-anchored leash)
	If (!IsLeashed(kLeashed))
		Return False
	EndIf
	Return LeashFramework.DisconnectLeash(LeashFramework.GetLeashHolder(kLeashed), kLeashed)
EndFunction
