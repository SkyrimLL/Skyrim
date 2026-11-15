Scriptname MOMM_MenuRestrictionBypass extends Quest
{Abstract base for a single menu-restriction mod compatibility handler.

Some mods (e.g. "It Helps to Have a Map") gate a menu behind a condition and
only expose a way to lift it through console commands or global variables.
To support such a mod, extend this script and override EnableBypass() /
DisableBypass() with the mod-specific logic, attach the derived script to a
bare Quest form in the Creation Kit, and add that Quest to a
MOMM_MapMenuController's Bypasses[] property. No other script needs to
change to add support for a new restriction mod.}

; Called right before the restricted menu is opened. Override to lift the
; target mod's restriction.
Function EnableBypass()
	; Intentionally empty - override in derived scripts.
EndFunction

; Called once the restricted menu has closed. Override to restore the
; target mod's restriction to its normal (enabled) state.
Function DisableBypass()
	; Intentionally empty - override in derived scripts.
EndFunction
