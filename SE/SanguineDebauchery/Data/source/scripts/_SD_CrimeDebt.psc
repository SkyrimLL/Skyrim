Scriptname _SD_CrimeDebt Hidden
{ Settles the player's outstanding crime debts (bounties) out of gold earned while enslaved, before the owner gets anything. }

; Vanilla hold crime factions (Skyrim.esm) - bounties here are what lands the player in jail
Faction[] Function GetHoldCrimeFactions() Global
	Faction[] kFactions = new Faction[9]
	kFactions[0] = Game.GetFormFromFile(0x000267EA, "Skyrim.esm") as Faction ; Whiterun
	kFactions[1] = Game.GetFormFromFile(0x00029DB0, "Skyrim.esm") as Faction ; Haafingar
	kFactions[2] = Game.GetFormFromFile(0x000267E3, "Skyrim.esm") as Faction ; Eastmarch
	kFactions[3] = Game.GetFormFromFile(0x0002816B, "Skyrim.esm") as Faction ; Rift
	kFactions[4] = Game.GetFormFromFile(0x0002816C, "Skyrim.esm") as Faction ; Reach
	kFactions[5] = Game.GetFormFromFile(0x00028170, "Skyrim.esm") as Faction ; Falkreath
	kFactions[6] = Game.GetFormFromFile(0x0002816D, "Skyrim.esm") as Faction ; Hjaalmarch
	kFactions[7] = Game.GetFormFromFile(0x0002816E, "Skyrim.esm") as Faction ; Pale
	kFactions[8] = Game.GetFormFromFile(0x0002816F, "Skyrim.esm") as Faction ; Winterhold
	Return kFactions
EndFunction

; Pays as much of a single faction's bounty as aiGold allows (violent crimes first). Returns the gold spent.
Int Function PayFactionBounty(Faction akFaction, Int aiGold) Global
	If (akFaction == None) || (aiGold <= 0)
		Return 0
	EndIf

	Int iPaid = 0

	Int iViolent = akFaction.GetCrimeGoldViolent()
	If (iViolent > 0)
		Int iPay = iViolent
		If (iPay > aiGold)
			iPay = aiGold
		EndIf
		akFaction.SetCrimeGoldViolent(iViolent - iPay)
		iPaid += iPay
	EndIf

	Int iNonViolent = akFaction.GetCrimeGoldNonViolent()
	If (iNonViolent > 0) && (iPaid < aiGold)
		Int iPay = iNonViolent
		If (iPay > (aiGold - iPaid))
			iPay = aiGold - iPaid
		EndIf
		akFaction.SetCrimeGold(iNonViolent - iPay)
		iPaid += iPay
	EndIf

	Return iPaid
EndFunction

; Applies aiGold to the player's bounties - the owner's hold first, then every other hold.
; Returns the gold spent on crime debts; the caller keeps (aiGold - result) for the owner.
Int Function PayCrimeDebts(Int aiGold, Actor akMaster = None) Global
	If (aiGold <= 0)
		Return 0
	EndIf

	Int iPaid = 0

	If (akMaster != None)
		iPaid += PayFactionBounty(akMaster.GetCrimeFaction(), aiGold)
	EndIf

	Faction[] kHolds = GetHoldCrimeFactions()
	Int iIndex = 0
	While (iIndex < kHolds.Length) && (iPaid < aiGold)
		iPaid += PayFactionBounty(kHolds[iIndex], aiGold - iPaid)
		iIndex += 1
	EndWhile

	If (iPaid > 0)
		Debug.Notification(iPaid + " gold goes toward your outstanding bounties.")
		Debug.Trace("[_SD_CrimeDebt] Paid " + iPaid + " / " + aiGold + " gold toward crime debts")
	EndIf

	Return iPaid
EndFunction

; Hands all of the slave's gold to akRecipient once bounties are paid. Returns the gold akRecipient received.
; The caller is responsible for crediting that amount (the owner's gift handling is told to skip it).
Int Function HandOverGold(Actor akSlave, Actor akRecipient, Form akGold) Global
	Int iGold = akSlave.GetItemCount(akGold)

	Int iCrimePaid = PayCrimeDebts(iGold, akRecipient)
	If (iCrimePaid > 0)
		akSlave.RemoveItem(akGold, iCrimePaid, True)
		iGold -= iCrimePaid
	EndIf

	If (iGold > 0)
		If (akRecipient == StorageUtil.GetFormValue(akSlave, "_SD_CurrentOwner") as Actor)
			StorageUtil.SetIntValue(akSlave, "_SD_iConfiscationOn", StorageUtil.GetIntValue(akSlave, "_SD_iConfiscationOn") + 1)
		EndIf
		akSlave.RemoveItem(akGold, iGold, False, akRecipient)
	EndIf

	Return iGold
EndFunction
