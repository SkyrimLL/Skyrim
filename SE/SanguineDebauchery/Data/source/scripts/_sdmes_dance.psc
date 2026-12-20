Scriptname _SDMES_dance extends activemagiceffect  

Keyword Property _SDKP_sex  Auto  
GlobalVariable Property _SDGVP_dances  Auto
MiscObject Property Gold Auto

Event OnEffectStart(Actor akTarget, Actor akCaster)
	; _SDKP_sex.SendStoryEvent(akLoc = akCaster.GetCurrentLocation(), akRef1 = akTarget, akRef2 = akCaster, aiValue1 = 7, aiValue2 = 0 ) ; 1 + Utility.RandomInt( 0, _SDGVP_dances.GetValueInt() ) )
	;_SDKP_sex.SendStoryEvent(akLoc = akCaster.GetCurrentLocation(), akRef1 = akTarget, akRef2 = akCaster, aiValue1 = 0, aiValue2 = 6 )

	Debug.Trace("[_SDMES_dance] OnEffectStart - target: " + akTarget + " caster: " + akCaster)

	akTarget.SendModEvent("PCSubEntertain","Dance")
	Debug.Trace("[_SDMES_dance] Sent PCSubEntertain (Dance) from " + akTarget)
	Game.GetPlayer().AddItem(Gold, Utility.RandomInt(5,20))
EndEvent
