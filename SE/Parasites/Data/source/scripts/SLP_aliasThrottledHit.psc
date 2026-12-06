Scriptname SLP_aliasThrottledHit extends ReferenceAlias  
{Throttles OnHit reactions of parasite aliases so rapid hits (spell ticks, cloaks, flurries) do not stack effects.
Subclasses override HandleHit() instead of OnHit() and return True when a flare effect was triggered.}

Float Property HitCooldown = 2.0 Auto Hidden		; seconds during which hits are ignored after any processed hit
Float Property FlareCooldown = 15.0 Auto Hidden	; seconds during which hits are ignored after a flare effect

Float _fCooldownStart = 0.0
Float _fCooldownEnd = 0.0

; GotoState() is the first statement of every OnHit so the gate is set before any call that can yield the script lock.
Event OnHit(ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked)
	GotoState("Processing")
	ProcessHit(akAggressor, akSource, akProjectile, abPowerAttack, abSneakAttack, abBashAttack, abHitBlocked)
EndEvent

Bool Function HandleHit(ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked)
	Return False
EndFunction

Function ProcessHit(ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked)
	Float fCooldown = HitCooldown

	If HandleHit(akAggressor, akSource, akProjectile, abPowerAttack, abSneakAttack, abBashAttack, abHitBlocked)
		fCooldown = FlareCooldown
	EndIf

	_fCooldownStart = Utility.GetCurrentRealTime()
	_fCooldownEnd = _fCooldownStart + fCooldown
	GotoState("Cooldown")
EndFunction

State Processing
	Event OnHit(ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked)
	EndEvent
EndState

State Cooldown
	Event OnHit(ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked)
		GotoState("Processing")
		Float fNow = Utility.GetCurrentRealTime()

		; Real time restarts at 0 when the game is relaunched, so fNow < start also means the cooldown is over
		If (fNow >= _fCooldownEnd) || (fNow < _fCooldownStart)
			ProcessHit(akAggressor, akSource, akProjectile, abPowerAttack, abSneakAttack, abBashAttack, abHitBlocked)
		Else
			GotoState("Cooldown")
		EndIf
	EndEvent
EndState
