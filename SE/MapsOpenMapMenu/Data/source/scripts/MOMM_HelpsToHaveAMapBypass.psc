Scriptname MOMM_HelpsToHaveAMapBypass extends MOMM_MenuRestrictionBypass
{Bypass handler for "It Helps to Have a Map".

That mod's ANDR_MapReqs_Effects_Script/ANDR_MapReqs_NoMap_Effects_Script
scripts close the map menu again on OnMenuOpen unless the MapReqsDisabled
and MapEquipmentReqEnabled globals are set, and it only exposes those
globals through console `set` commands. Enabling the bypass lifts the
requirement so the map menu can be opened; disabling it restores the
requirement so the mod keeps behaving normally afterwards.}

Function EnableBypass()
	ConsoleUtil.ExecuteCommand("set mapreqsdisabled to 1")
	ConsoleUtil.ExecuteCommand("set MapEquipmentReqEnabled to 0")
EndFunction

Function DisableBypass()
	ConsoleUtil.ExecuteCommand("set mapreqsdisabled to 0")
	ConsoleUtil.ExecuteCommand("set MapEquipmentReqEnabled to 1")
EndFunction
