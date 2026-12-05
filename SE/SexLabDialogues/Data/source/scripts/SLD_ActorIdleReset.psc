Scriptname SLD_ActorIdleReset Hidden
{ Forces an actor out of a lingering animation pose (e.g. creature stuck after a SexLab scene). }

; Clears leftover SexLab locks, then sends the default-idle graph events.
; Creature events mirror sslActorAlias.SendDefaultAnimEvent since IdleForceDefaultState does not apply to them.
Function ResetActorIdle(Actor akActor) global
	If (akActor == None) || akActor.IsDead()
		Return
	EndIf

	; 1. Force Havok graph variables back to AI control
	akActor.SetAnimationVariableBool("bAnimationDriven", False)
	akActor.SetAnimationVariableInt("IsInScene", 0)

	; 2. Send standard reset events
	SendDefaultIdleEvents(akActor)

	UnlockActor(akActor)

	; 3. Graph events alone do not release some creatures - reloading the 3D rebuilds the behavior graph
	If akActor.Is3DLoaded()
		Reload3D(akActor)
	EndIf

	akActor.EvaluatePackage()
EndFunction

; Disable/Enable while flagging the actor so Sanguine Debauchery (_sdqs_fcts_slavery.IsActorDisabled)
; does not treat a briefly disabled master as gone and free the player.
Function Reload3D(Actor akActor) global
	StorageUtil.SetFloatValue(akActor, "_SD_fRefreshing3DRealTime", Utility.GetCurrentRealTime())
	StorageUtil.SetIntValue(akActor, "_SD_iRefreshing3D", 1)

	akActor.Disable()
	Utility.Wait(0.1)
	akActor.Enable()

	Int iTries = 0
	While !akActor.Is3DLoaded() && (iTries < 30)
		Utility.Wait(0.1)
		iTries += 1
	EndWhile

	StorageUtil.UnsetIntValue(akActor, "_SD_iRefreshing3D")
	StorageUtil.UnsetFloatValue(akActor, "_SD_fRefreshing3DRealTime")
EndFunction

Function UnlockActor(Actor akActor) global
	akActor.StopTranslation()
	akActor.SetVehicle(None)
	akActor.SetRestrained(False)
	akActor.SetDontMove(False)
EndFunction

Function SendDefaultIdleEvents(Actor akActor) global
	Debug.SendAnimationEvent(akActor, "AnimObjectUnequip")

	If akActor.HasKeywordString("ActorTypeNPC")
		Debug.SendAnimationEvent(akActor, "IdleForceDefaultState")
		Return
	EndIf

	String sRaceKey = sslCreatureAnimationSlots.GetRaceKey(akActor.GetRace())
	Debug.Trace("[SLD] 	Debug - Resetting idle for actor: " + akActor + " with race key: " + sRaceKey + " and current package: " + akActor.GetCurrentPackage())

	If sRaceKey == "Dragons"
		Debug.SendAnimationEvent(akActor, "FlyStopDefault")
		Utility.Wait(0.1)
		Debug.SendAnimationEvent(akActor, "Reset")
	ElseIf sRaceKey == "Hagravens"
		Debug.SendAnimationEvent(akActor, "ReturnToDefault")
		Utility.Wait(0.1)
		Debug.SendAnimationEvent(akActor, "Reset")
	ElseIf sRaceKey == "Falmers"
		Debug.SendAnimationEvent(akActor, "ReturnToDefault")
		Utility.Wait(0.1)
		Debug.SendAnimationEvent(akActor, "Reset")
	ElseIf sRaceKey == "Chaurus" || sRaceKey == "ChaurusReapers"
		Debug.SendAnimationEvent(akActor, "FNISDefault")
	ElseIf sRaceKey == "DwarvenSpiders"
		Debug.SendAnimationEvent(akActor, "ReturnToDefault")
	ElseIf sRaceKey == "Draugrs" || sRaceKey == "Seekers" || sRaceKey == "DwarvenBallistas" || sRaceKey == "DwarvenSpheres" || sRaceKey == "DwarvenCenturions"
		Debug.SendAnimationEvent(akActor, "ForceFurnExit")
	ElseIf sRaceKey == "Trolls"
		Debug.SendAnimationEvent(akActor, "ReturnToDefault")
		Utility.Wait(0.1)
		Debug.SendAnimationEvent(akActor, "ForceFurnExit")
	ElseIf sRaceKey == "Chickens" || sRaceKey == "Rabbits" || sRaceKey == "Slaughterfishes"
		Debug.SendAnimationEvent(akActor, "ReturnDefaultState")
		Utility.Wait(0.1)
		Debug.SendAnimationEvent(akActor, "ReturnToDefault")
	ElseIf sRaceKey == "Werewolves" || sRaceKey == "VampireLords"
		Debug.SendAnimationEvent(akActor, "IdleReturnToDefault")
	ElseIf sRaceKey != ""
		Debug.SendAnimationEvent(akActor, "ReturnToDefault")
	Else
		; Unknown creature race - send every known reset event
		Debug.SendAnimationEvent(akActor, "ReturnDefaultState")
		Debug.SendAnimationEvent(akActor, "ReturnToDefault")
		Debug.SendAnimationEvent(akActor, "FNISDefault")
		Debug.SendAnimationEvent(akActor, "IdleReturnToDefault")
		Debug.SendAnimationEvent(akActor, "ForceFurnExit")
		Debug.SendAnimationEvent(akActor, "Reset")
	EndIf
EndFunction
