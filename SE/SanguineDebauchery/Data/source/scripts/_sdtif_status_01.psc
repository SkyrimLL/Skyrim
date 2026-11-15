;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
;NEXT FRAGMENT INDEX 1
Scriptname _sdtif_status_01 Extends TopicInfo Hidden

;BEGIN FRAGMENT Fragment_0
Function Fragment_0(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN CODE
; Satisfaction model - status report by a displeased master
Int iSatisfaction = StorageUtil.GetIntValue(akSpeaker, "_SD_iSatisfaction", 50)
Int iDebt = (_SDGVP_buyout.GetValue() as Int) - StorageUtil.GetIntValue(akSpeaker, "_SD_iDebtPaidTotal")
if (iDebt < 0)
	iDebt = 0
endif
String sStatus = "\n Satisfaction: " + iSatisfaction + "% \n Happy days: " + StorageUtil.GetIntValue(akSpeaker, "_SD_iHappyDays") + " - Unhappy days: " + StorageUtil.GetIntValue(akSpeaker, "_SD_iUnhappyDays") + "\n ( " + iDebt + " gold left to pay)"

if (iSatisfaction < 20)
	Debug.MessageBox("What am I going to do with you? (Furious)" + sStatus + "\n Now get me some gold!" ) 
Elseif (iSatisfaction < 40)
	Debug.MessageBox("Your defiance is futile... (Angry)" + sStatus + "\n Islands are not cheap, you still owe me." ) 
Else
	Debug.MessageBox("Don't make me regret not killing you! (Annoyed)" + sStatus + "\n Now make yourself useful." ) 
 
EndIf
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment

GlobalVariable Property _SDGVP_demerits  Auto  

GlobalVariable Property _SDGVP_buyout  Auto  

GlobalVariable Property _SDGVP_demerits_join  Auto  

GlobalVariable Property _SDGVP_config_verboseMerits  Auto  
