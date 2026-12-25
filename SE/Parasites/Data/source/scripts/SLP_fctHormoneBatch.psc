Scriptname SLP_fctHormoneBatch Hidden
{Collects hormone changes for SexLab Hormones and sends them as one SLHModHormoneBatch event.
 Falls back to one SLHModHormone event per change when the installed Hormones has no batch support.}

; Returns sBatch with one more "Hormone=Value" entry
String Function Add(String sBatch, String sHormone, Float fValue) global
	String sEntry = sHormone + "=" + fValue

	If (sBatch == "")
		Return sEntry
	EndIf

	Return sBatch + ";" + sEntry
EndFunction

Function Send(Actor kActor, String sBatch) global
	If (sBatch == "")
		Return
	EndIf

	If (StorageUtil.GetIntValue(none, "_SLH_iModHormoneBatch") == 1)
		kActor.SendModEvent("SLHModHormoneBatch", sBatch)
		Return
	EndIf

	String[] aEntries = StringUtil.Split(sBatch, ";")
	String[] aPair
	Int idx = 0

	While (idx < aEntries.Length)
		aPair = StringUtil.Split(aEntries[idx], "=")
		kActor.SendModEvent("SLHModHormone", aPair[0], aPair[1] as Float)
		idx += 1
	EndWhile
EndFunction
