Scriptname SLP_MEF_CharmChaurus extends activemagiceffect  

Faction Property ChaurusFaction Auto

Event OnEffectStart(Actor Target, Actor Caster)
 	Actor kPlayer = Game.GetPlayer()

	Debug.Trace("Chaurus pheromones ON")
	; Debug.Notification("Chaurus pheromones ON")
 	StorageUtil.SetIntValue(kPlayer, "_SLP_iChaurusPheromoneON", 1)
 	StorageUtil.SetIntValue(kPlayer, "_SLP_iChaurusCharmON", 0)
 	kPlayer.AddToFaction(ChaurusFaction)

 	PacifyChaurus(Target, kPlayer)
 	
EndEvent

Function PacifyChaurus(Actor akTarget, Actor akPlayer)
	If (akTarget == None) || (akTarget == akPlayer) || !akTarget.IsInFaction(ChaurusFaction)
		Return
	EndIf

	Debug.Trace("[SLP] Charm Chaurus - pacifying " + akTarget)
	akTarget.StopCombat()
	akTarget.StopCombatAlarm()
EndFunction

Event OnEffectFinish(Actor akTarget, Actor akCaster)        
 	Actor kPlayer = Game.GetPlayer()

	Debug.Trace("Chaurus pheromones OFF")
	; Debug.Notification("Chaurus pheromones OFF")
 	; StorageUtil.SetIntValue(kPlayer, "_SLP_iChaurusPheromoneON", 0)
	; StorageUtil.SetIntValue(kPlayer, "_SLP_iChaurusCharmON", 0)
 	; kPlayer.RemoveFromFaction(ChaurusFaction)

EndEvent