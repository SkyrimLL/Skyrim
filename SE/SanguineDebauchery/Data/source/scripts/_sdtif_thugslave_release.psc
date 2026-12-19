;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
;NEXT FRAGMENT INDEX 1
Scriptname _sdtif_thugslave_release Extends TopicInfo Hidden

;BEGIN FRAGMENT Fragment_0
Function Fragment_0(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN CODE
ReleasePlayer(akSpeaker)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment

Quest Property kQuest  Auto
Faction Property _SDFP_wiplayerenemy  Auto
GlobalVariable Property _SDGVP_inTransit  Auto

; NOTE: Probably a remnant from an older dialogue. Currently not implemented in the plugin.

; Thug master lets the player go mid-transit instead of delivering/selling them.
; Mirrors the teardown of _sdqfs_thugslave_01 stages 20/25/26 without a new owner,
; then hands off to stage 50 for alias/actor cleanup.
Function ReleasePlayer(Actor akSpeaker)
	Game.EnablePlayerControls( abMovement = true )
	Game.SetPlayerAIDriven( False )

	ClearHostility(akSpeaker)
	ClearHostility(GetAliasActor("_SDRA_master"))
	ClearHostility(GetAliasActor("_SDRA_thug_1"))
	ClearHostility(GetAliasActor("_SDRA_thug_2"))

	Actor kChrister = GetAliasActor("_SDRA_mistwatch_christer")
	If ( kChrister )
		kChrister.Enable()
	EndIf

	Debug.Trace("[_sd_thugslave] Released by thugs")

	SendModEvent("PCSubFree")

	_SDGVP_inTransit.SetValue(0)
	SendModEvent("SDThugTransitStop")
	SendModEvent("SDMasterTransitStop")

	Debug.Notification("Your captors cut your bonds and leave you to fend for yourself.")

	kQuest.SetStage(50)
EndFunction

Function ClearHostility(Actor akActor)
	If ( akActor )
		akActor.RemoveFromFaction( _SDFP_wiplayerenemy )
		akActor.StopCombat()
		akActor.EvaluatePackage()
	EndIf
EndFunction

Actor Function GetAliasActor(String asAliasName)
	ReferenceAlias kAlias = kQuest.GetAliasByName(asAliasName) as ReferenceAlias
	If ( kAlias )
		Return kAlias.GetActorReference()
	EndIf
	Return None
EndFunction
