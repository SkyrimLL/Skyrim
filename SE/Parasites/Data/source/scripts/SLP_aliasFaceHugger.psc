Scriptname SLP_aliasFaceHugger extends SLP_aliasThrottledHit  

; Effect
; Chance of removal if hit

SLP_fcts_parasites Property fctParasites  Auto

Sound Property CritterFX  Auto


Event OnCombatStateChanged(Actor akTarget, int aeCombatState)
	Actor kPlayer= Game.GetPlayer() as Actor

	If (akTarget == kPlayer)

		; 	debug.trace(self + "Dismissing follower because he is now attacking the player")

	    if (aeCombatState == 0)
	      	; Debug.Trace("We have left combat with the player!")

			If (Utility.RandomInt(0,100)>80)
				;

			EndIf
	    elseif (aeCombatState == 1)
	      	; Debug.Trace("We have entered combat with the player!")

			If (Utility.RandomInt(0,100)>20)
				; 

			EndIf

	    elseif (aeCombatState == 2)
	      	; Debug.Trace("We are searching for the player...")

			If (Utility.RandomInt(0,100)>50)
				; 

			EndIf

	    endIf

	EndIf


EndEvent

Bool Function HandleHit(ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked)
	Actor kPlayer = Game.GetPlayer()
	Actor kAgressor = akAggressor as Actor
	Bool bFlared = False



	If (akAggressor != None) && (kAgressor != kPlayer)

		;  Debug.Trace("We were hit by " + akAggressor)
		; Debug.Notification("." )
		if (!(fctParasites.isInfectedByString(kPlayer, "FaceHugger"  ))) && (!(fctParasites.isInfectedByString(kPlayer, "FaceHuggerGag"  ))) 
			Debug.Trace("[SLP_aliasFaceHugger] Defense failed - not infected" )
			return False
		endif

		Sound.SetInstanceVolume(CritterFX.Play(kPlayer), 1.0)
		Utility.Wait(1.0)

		If (Utility.RandomInt(0,100)>98)  
			Debug.Trace("[SLP_aliasFaceHugger] Cure Face or Hip Hugger" )
 
			if (fctParasites.isInfectedByString( kPlayer,  "FaceHugger" ))
				Debug.MessageBox("Startled by the violence of the attack, the creature releases its grip around your hips and scurries away, leaving your body on its own terms." ) 
 				fctParasites.cureParasiteByString(kPlayer, "FaceHugger")
				bFlared = True

			elseif (fctParasites.isInfectedByString( kPlayer,  "FaceHuggerGag" ))
				Debug.MessageBox("Startled by the violence of the attack, the creature releases its grip around your face and scurries away, leaving your body on its own terms." )
 				fctParasites.cureParasiteByString(kPlayer, "FaceHuggerGag")
				bFlared = True
			endif			
		endif
	EndIf

	Return bFlared
EndFunction