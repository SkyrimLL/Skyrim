Scriptname SLS_SexBotAlias extends ReferenceAlias  
 
SLS_QST_SexBot Property SexBotControlQuest  Auto

ReferenceAlias Property SexBotAlias  Auto  
SexLabFramework Property SexLab  Auto  

GlobalVariable Property SLS_SexBotOnOff  Auto  
GlobalVariable Property SLS_SexBotMemory  Auto  

GlobalVariable Property SLS_SexBotBody  Auto  

Faction Property DwemerFaction  Auto  


Event OnLocationChange(Location akOldLoc, Location akNewLoc)
    Form SexBotForm = StorageUtil.GetFormValue(none, "_SLS_fSexBot")
    Actor SexBotActor = SexBotForm as Actor
    
    int iDaysPassed = Game.QueryStat("Days Passed")
    int iGameDateLastCheck = StorageUtil.GetIntValue(SexBotActor, "_SLS_LastSexDate")
    int iDaysSinceLastCheck = (iDaysPassed - iGameDateLastCheck )  

    ; Cancel temporary friendly status with dwarven automata
    SexBotActor.RemoveFromFaction(DwemerFaction)

    ; debug.notification("[SLS_SexBotAlias] changing location")
    ; Debug.notification("[SLS_SexBotAlias] Days since sex - " + iDaysSinceLastCheck)

    ; Exit conditions
    If (iDaysSinceLastCheck >= 1) ; && (SLS_SexBotOnOff.GetValue() == 1)
        ; debug.notification("[SLS_SexBotAlias] time to update energy levels")
            StorageUtil.SetIntValue(SexBotActor, "_SLS_SexBotEnergyLevel", StorageUtil.GetIntValue(SexBotActor, "_SLS_SexBotEnergyLevel") - (iDaysSinceLastCheck * 2))
            int iEnergyLevel = StorageUtil.GetIntValue(SexBotActor, "_SLS_SexBotEnergyLevel")

            if (iEnergyLevel <= 0) 
                StorageUtil.SetIntValue(SexBotActor, "_SLS_SexBotEnergyLevel", 0)
            endif

            SexBotControlQuest.UpdateSexBotState()

            iGameDateLastCheck = iDaysPassed
            StorageUtil.SetIntValue(SexBotActor, "_SLS_LastSexDate", iGameDateLastCheck)

            if (StorageUtil.GetIntValue(SexBotActor, "_SLS_SexBotEnergyLevel")<=0)
    			Debug.Notification("E.L.L.E needs to be recharged.")
    			; SLS_SexBotOnOff.SetValue(0)

                ; ELLE is depleted - set Confidence to Coward
                SexBotActor.ForceAV("Aggression", 0 )
                SexBotActor.ForceAV("Confidence", 0 )
    			SexBotActor.EvaluatePackage()
    			Utility.Wait(1.0)
            endif
	EndIf

    ; Debug.notification("[SLS_SexBotAlias] _SLS_SexBotEnergyLevel: " + StorageUtil.GetIntValue(SexBotActor, "_SLS_SexBotEnergyLevel"))

EndEvent

Event OnHit(ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked)
    Form SexBotForm = StorageUtil.GetFormValue(none, "_SLS_fSexBot")
    Actor SexBotActor = SexBotForm as Actor
    Actor kPlayer = Game.GetPlayer()
    Actor akAggressorActor = akAggressor as Actor

    if (akAggressor == kPlayer) && _IsShockSpell(akSource)
        _RechargeFromShock(SexBotActor)
        return
    endif

    if !SexBotActor.IsInFaction(DwemerFaction) && akAggressorActor.IsInFaction(DwemerFaction)  
        If (akAggressor != None) && (akAggressor != Game.GetPlayer())
            ;  Debug.Trace("We were hit by " + akAggressor)

            If (Utility.RandomInt(0,100)>60) && akAggressorActor.IsInFaction(DwemerFaction) 
                Debug.Notification( "Non Standard Animonculus detected - hostile posture canceled.") 

                SexBotActor.AddToFaction(DwemerFaction)
            EndIf
        EndIf
    Endif

EndEvent

; ---------------------------------------------------------------------------
; Alternate recharge sources
; ---------------------------------------------------------------------------

Int Property DwemerCoreEnergy = 10 AutoReadOnly
Int Property ShockSpellEnergy = 1 AutoReadOnly
Float Property ShockRechargeCooldown = 0.0417 AutoReadOnly ; 1 game hour

Event OnItemAdded(Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
    Actor kPlayer = Game.GetPlayer()

    if (akSourceContainer != kPlayer) || (aiItemCount <= 0) || !SexBotControlQuest.CanRecharge()
        return
    endif

    if (akBaseItem == _GetDwemerCore())
        _RechargeFromDwemerCores(aiItemCount)
    elseif (akBaseItem as SoulGem)
        _RechargeFromSoulGems(akBaseItem as SoulGem, aiItemCount)
    endif
EndEvent

Function _RechargeFromDwemerCores(Int aiCount)
    if SexBotControlQuest.RechargeSexBot(aiCount * DwemerCoreEnergy, "dwemer core")
        GetReference().RemoveItem(_GetDwemerCore(), aiCount, true)
    endif
EndFunction

Function _RechargeFromSoulGems(SoulGem akGem, Int aiCount)
    ObjectReference SexBotREF = GetReference()
    Actor kPlayer = Game.GetPlayer()

    ; Never consume Azura's Star / Black Star
    if akGem.HasKeywordString("ReusableSoulGem")
        SexBotREF.RemoveItem(akGem, aiCount, true, kPlayer)
        Debug.Notification("E.L.L.E cannot drain a reusable soul gem.")
        return
    endif

    ; Pre-filled soul gems carry their soul on the base form
    Int iBaseSoulSize = akGem.GetSoulSize()
    if (iBaseSoulSize > 0)
        if SexBotControlQuest.RechargeSexBot(aiCount * iBaseSoulSize, "soul gem")
            SexBotREF.RemoveItem(akGem, aiCount, true)
        endif
        return
    endif

    ; Gems filled by the player keep the soul as extra data on the item instance,
    ; which can only be read from a world reference (requires Papyrus Extender)
    if (PO3_SKSEFunctions.GetPapyrusExtenderVersion().Length == 0)
        SexBotREF.RemoveItem(akGem, aiCount, true, kPlayer)
        Debug.Notification("E.L.L.E cannot sense a soul in this gem.")
        return
    endif

    Int iTotalEnergy = 0
    Int iReturned = 0
    Int i = 0
    ObjectReference kGemRef
    Int iSoulSize

    while (i < aiCount)
        kGemRef = SexBotREF.DropObject(akGem, 1)
        if kGemRef
            iSoulSize = PO3_SKSEFunctions.GetStoredSoulSize(kGemRef)
            if (iSoulSize > 0)
                iTotalEnergy += iSoulSize
                kGemRef.Disable()
                kGemRef.Delete()
            else
                kPlayer.AddItem(kGemRef, 1, true)
                iReturned += 1
            endif
        endif
        i += 1
    endwhile

    if (iReturned > 0)
        Debug.Notification("E.L.L.E returns " + iReturned + " empty soul gem(s).")
    endif

    SexBotControlQuest.RechargeSexBot(iTotalEnergy, "soul gem")
EndFunction

Function _RechargeFromShock(Actor SexBotActor)
    Float fNow = Utility.GetCurrentGameTime()
    Float fLast = StorageUtil.GetFloatValue(SexBotActor, "_SLS_SexBotLastShockRecharge", -1.0)

    ; Concentration spells (Sparks) hit many times per second
    if (fLast >= 0.0) && ((fNow - fLast) < ShockRechargeCooldown)
        return
    endif

    if SexBotControlQuest.CanRecharge()
        StorageUtil.SetFloatValue(SexBotActor, "_SLS_SexBotLastShockRecharge", fNow)
        SexBotControlQuest.RechargeSexBot(ShockSpellEnergy, "shock spell")
    endif
EndFunction

Bool Function _IsShockSpell(Form akSource)
    Spell kSpell = akSource as Spell
    if !kSpell
        return false
    endif

    Int iNumEffects = kSpell.GetNumEffects()
    Int i = 0
    MagicEffect kEffect

    while (i < iNumEffects)
        kEffect = kSpell.GetNthEffectMagicEffect(i)
        if kEffect && (kEffect.HasKeywordString("MagicDamageShock") || (kEffect.GetResistance() == "ElectricResist"))
            return true
        endif
        i += 1
    endwhile

    return false
EndFunction

Form Function _GetDwemerCore()
    ; DwarvenCenturionDynamo (Centurion Dynamo Core)
    return Game.GetFormFromFile(0x000F4983, "Skyrim.esm")
EndFunction
 