Scriptname _sdqs_fcts_inventory extends Quest  
{ USED }
Import Utility
Import SKSE
SexLabFrameWork Property SexLab Auto
_SDQS_fcts_slavery Property fctSlavery  Auto
_SDQS_fcts_outfit Property fctOutfit  Auto

Keyword Property _SDKP_food  Auto  
Keyword Property _SDKP_food_raw  Auto  

MiscObject Property Gold  Auto  
MiscObject Property Firewood  Auto  

Quest Property _SDQP_enslavement Auto

GlobalVariable Property _SDGVP_HardcoreMode  Auto   
GlobalVariable Property _SDGVP_buyout  Auto  
GlobalVariable Property _SDGVP_buyoutEarned  Auto  

ObjectReference Property _SDRAP_playerStorageRef  Auto  
ObjectReference Property _SDRAP_playerStorageKeys  Auto  
FormList Property _SDFLP_ignore_items  Auto


Float fGoldEarned
Int iuType


Function transferInventory(Actor kMaster, Actor kSlave, Bool bLimitedRemoval = False)
	; Hardcore variable became 'Limited Removal' over time - meaning is INVERTED! False means Hardcore
	; Bool bLimitedRemoval = _SDGVP_LimitedRemoval.GetValue() as Bool

	debug.trace("[_sdqs_fcts_inventory] _SDGVP_HardcoreMode: " + _SDGVP_HardcoreMode.GetValue() as int)
	debug.trace("[_sdqs_fcts_inventory] bLimitedRemoval: " + bLimitedRemoval as Bool)

	; If(aiValue2 == 0 )
	If(bLimitedRemoval )
		debug.trace("[_sdqs_fcts_inventory] transferInventory - Simple")
		StorageUtil.SetIntValue(kSlave, "_SD_iSlaveryLimitNudity", 1)
		; fctInventory.limitedRemoveAllKeys(kSlave, _SDRAP_playerStorageKeys, True, None )

	Else
		debug.trace("[_sdqs_fcts_inventory] transferInventory - Hardcore")
		; Testing use of limitedRemove for all cases to allow for detection of Devious Devices, SoS underwear and other exceptions
		; fctInventory.limitedRemoveAllItems(kSlave, kMaster, True )
		; kSlave.RemoveAllItems(akTransferTo = kMaster, abKeepOwnership = True)

		; Disabled for now
		; Try a different approach to prevent issues with Devious Items being forcibly removed just as they are added


		StorageUtil.SetIntValue(kSlave, "_SD_iSlaveryLimitNudity", 0)

		debug.trace("[_sdqs_fcts_inventory] transferInventory - Player storage: " + _SDRAP_playerStorageRef)
		; SexLab.ActorLib.StripActor( SexLab.PlayerRef, DoAnimate= false)
		; kSlave.RemoveAllItems(akTransferTo = _SDRAP_playerStorageRef, abKeepOwnership = True, abRemoveQuestItems = false)

		; Treat differently Humanoid vs Beast Master - only humanoid masters take the gold
		Actor kGoldRecipient = None
		if (kMaster != None) && (StorageUtil.GetIntValue(kMaster, "_SD_iMasterIsCreature") == 0)
			kGoldRecipient = kMaster
		endif

		confiscateSlaveInventory(kSlave, kGoldRecipient)

		; Ideas
		; - Remove only weapons when first enslaved?
		; - Player as pack-mule for Master

	EndIf

	Utility.Wait(1.0)

	; EndIf
EndFunction

; Rewrite remove items
; Pass filter as parameter
; Remove weapons by default
; Transfer gold to Master
; Display message on type of items removed

; Single inventory pass used on enslavement. Equivalent to the former sequence of
; filteredRemoveAllItems calls (Weapon + strip, Ammo, Gold, Key, Misc) without rescanning the inventory each time.
Function confiscateSlaveInventory(Actor kSlave, Actor kGoldRecipient = None)
	FormList akIgnored = _SDFLP_ignore_items
	ObjectReference kStorage = _SDRAP_playerStorageRef
	Bool bDebug = (StorageUtil.GetIntValue(none, "_SD_debugTraceON") == 1)
	Form kForm
	Int iType
	Int iCount

	; Other mods (ex: Shadow of Skyrim gear tracking) may be moving the whole inventory on the same defeat event.
	; Running at the same time doubles the OnItemAdded/OnItemRemoved event flood on every player listener.
	waitForInventoryToSettle(kSlave)

	stripEquipmentToStorage(kSlave, kStorage)

	; Gold goes to the master - otherwise it is caught below with Misc items and sent to storage
	if (kGoldRecipient != None)
		Int iNumGold = kSlave.GetItemCount( Gold )
		kSlave.RemoveItem(Gold, iNumGold, True)
		kGoldRecipient.AddItem(Gold, iNumGold, True)
		debug.notification("Your owner takes away your gold.")
	endif

	; Single snapshot instead of GetNumItems/GetNthForm: one native call, and indexes cannot shift
	; if another mod adds/removes items while this loop runs.
	Form[] kInventory = kSlave.GetContainerForms()
	Int iFormIndex = kInventory.Length

	if (bDebug)
		debug.trace("[SD] confiscateSlaveInventory - scanning " + iFormIndex + " items")
	endif

	While (iFormIndex > 0)
		iFormIndex -= 1
		kForm = kInventory[iFormIndex]

		If (kForm)
			iType = kForm.GetType()

			If (iType == 45) ; Keys - send to default key storage (Crassius Curio)
				iCount = kSlave.GetItemCount( kForm )
				If (iCount > 0)
					kSlave.RemoveItem(kForm, iCount, True, _SDRAP_playerStorageKeys)
				EndIf

			ElseIf (iType == 41) || (iType == 42) || (iType == 32) ; Weapons, Ammo, Misc (lockpicks) - send to default storage
				If (akIgnored && akIgnored.HasForm( kForm )) || kForm.HasKeywordString("VendorNoSale") || kForm.HasKeywordString("MagicDisallowEnchanting")
					if (bDebug)
						debug.trace("[SD] 		confiscateSlaveInventory - keeping : " + kForm.GetName())
					endif
				Else
					iCount = kSlave.GetItemCount( kForm )
					If (iCount > 0)
						if (bDebug)
							debug.trace("[SD] 		confiscateSlaveInventory - removing : " + kForm.GetName())
						endif
						kSlave.RemoveItem(kForm, iCount, True, kStorage)
					EndIf
				EndIf
			EndIf
		EndIf
	EndWhile
EndFunction

; Waits until the item count is stable across two samples (bounded), so confiscation does not
; overlap with another mod's bulk inventory transfer.
Function waitForInventoryToSettle(Actor kActor, Float fInterval = 0.5, Int iMaxSamples = 10)
	Int iPrevious = kActor.GetNumItems()
	Int iSample = 0
	Int iCurrent

	While (iSample < iMaxSamples)
		Utility.Wait(fInterval)
		iCurrent = kActor.GetNumItems()
		If (iCurrent == iPrevious)
			Return
		EndIf
		iPrevious = iCurrent
		iSample += 1
	EndWhile

	debug.trace("[SD] waitForInventoryToSettle - inventory still changing after " + (fInterval * iMaxSamples) + "s, proceeding")
EndFunction

; Limited removal of equipped items according to SexLab Consensual settings
Function stripEquipmentToStorage(Actor kActor, ObjectReference akTransferTo)
	FormList akIgnored = _SDFLP_ignore_items
	Bool bDeviousDeviceEquipped = False
	Form kForm

	Int[] uiTypes = New Int[12]
	uiTypes[0] = 23; kScrollItem = 23
	uiTypes[1] = 26; kArmor = 26
	uiTypes[2] = 27; kBook = 27
	uiTypes[3] = 30; kIngredient = 30
	uiTypes[4] = 32; kMisc = 32
	uiTypes[6] = 41; kWeapon = 41
	uiTypes[7] = 42; kAmmo = 42
	uiTypes[8] = 45; kKey = 45
	uiTypes[9] = 46; kPotion = 46
	uiTypes[10] = 48; kNote = 48
	uiTypes[11] = 52; kSoulGem = 52

	; Collected before stripping so equipped quest items are included
	Form[] kQuestItems = getQuestItems(kActor)

	form[] slaveEquipment = SexLab.StripActor(kActor, DoAnimate= false)

	Int iFormIndex = slaveEquipment.Length
	Int iCount

	While(iFormIndex > 0 )
		iFormIndex -= 1
		kForm = slaveEquipment[iFormIndex]

		If(!kForm || (akIgnored && akIgnored.HasForm( kForm )) || (kQuestItems.Find( kForm ) > -1) )
			; Reserved or quest item - leave it in the actor's inventory
		ElseIf(uiTypes.Find( kForm.GetType() ) > -1 && !kForm.HasKeywordString("VendorNoSale") && !kForm.HasKeywordString("MagicDisallowEnchanting")  && !kForm.HasKeywordString("SOS_Underwear")  && !kForm.HasKeywordString("SOS_Genitals") && !kForm.HasKeywordString("_SLMC_MCDevice"))
			; Only gags need the (frame-synced) IsEquipped / devious lock check - skip it for everything else
			bDeviousDeviceEquipped = False
			If (kForm.HasKeywordString("zad_DeviousGag") && kActor.IsEquipped(kForm))
				bDeviousDeviceEquipped = !SexLab.IsStrippable(kForm) || kForm.HasKeywordString("zad_Lockable") || kForm.HasKeywordString("zad_deviousplug") || kForm.HasKeywordString("zad_DeviousArmbinder")
			EndIf

			If (!bDeviousDeviceEquipped)
				iCount = kActor.GetItemCount( kForm )
				If (iCount > 0)
					kActor.RemoveItem(kForm, iCount, True, akTransferTo)
				EndIf
			EndIf
		EndIf
	EndWhile
EndFunction

; Vanilla Papyrus cannot tell if an inventory item is a quest item - requires powerofthree's Papyrus Extender (soft dependency)
Form[] Function getQuestItems(ObjectReference akRef)
	If (SKSE.GetPluginVersion("powerofthree's Papyrus Extender") > 0)
		Form[] kQuestItems = PO3_SKSEFunctions.GetQuestItems(akRef, abNoEquipped = false, abNoFavorited = false)
		If (kQuestItems)
			Return kQuestItems
		EndIf
	Else
		debug.trace("[SD] getQuestItems - powerofthree's Papyrus Extender not detected, quest items cannot be protected")
	EndIf

	Form[] kNone = new Form[1]
	Return kNone
EndFunction


Function limitedRemoveAllItems(ObjectReference akContainer, ObjectReference akTransferTo = None, Bool abSilent = True, FormList akIgnored = None )
	Int iFormIndex = 0
	Bool bDeviousDeviceEquipped = False
	Actor kPlayer = Game.GetPlayer()
	Actor kActor = akContainer as Actor

	Int[] uiTypes = New Int[12]
	uiTypes[0] = 23; kScrollItem = 23
	uiTypes[1] = 26; kArmor = 26
	uiTypes[2] = 27; kBook = 27
	uiTypes[3] = 30; kIngredient = 30
	uiTypes[4] = 32; kMisc = 32
	uiTypes[6] = 41; kWeapon = 41
	uiTypes[7] = 42; kAmmo = 42
	uiTypes[8] = 45; kKey = 45
	uiTypes[9] = 46; kPotion = 46
	uiTypes[10] = 48; kNote = 48
	uiTypes[11] = 52; kSoulGem = 52

	; First - limited removal of equipped items according to SexLab Consensual settings

	form[] slaveEquipment = SexLab.StripActor(kActor, DoAnimate= false)

	iFormIndex = slaveEquipment.Length

	While(iFormIndex > 0 )
		iFormIndex -= 1
		Form kForm = slaveEquipment[iFormIndex]

		bDeviousDeviceEquipped =(kActor.isEquipped(kForm) && (!SexLab.IsStrippable(kForm) || kForm.hasKeywordString("zad_Lockable") || kForm.hasKeywordString("zad_deviousplug") || kForm.hasKeywordString("zad_DeviousArmbinder")) )

		If(kForm && akIgnored && akIgnored.HasForm( kForm ) )
			; continue
		ElseIf(kForm &&  !kForm.HasKeywordString("VendorNoSale") && !kForm.HasKeywordString("MagicDisallowEnchanting")  && !kForm.HasKeywordString("SOS_Underwear")  && !kForm.HasKeywordString("SOS_Genitals") && !kForm.HasKeywordString("_SLMC_MCDevice") &&(!bDeviousDeviceEquipped || !( kActor.isEquipped(kForm) && kForm.hasKeywordString("zad_DeviousGag")) ) ) 
			; akContainer.RemoveItem(kForm, akContainer.GetItemCount( kForm ), abSilent, akTransferTo)
			akTransferTo.AddItem(kForm, akContainer.GetItemCount( kForm ))
		EndIf
	EndWhile

	; Send all items in Equipment to akTransferTo 

	; iFormIndex = 0 ; Secondary loop disabled for now - undress only ;  akContainer.GetNumItems()
	iFormIndex = akContainer.GetNumItems()

	While(iFormIndex > 0 )
		iFormIndex -= 1
		Form kForm = akContainer.GetNthForm(iFormIndex)

		bDeviousDeviceEquipped =(kActor.isEquipped(kForm) && (!SexLab.IsStrippable(kForm) || kForm.hasKeywordString("zad_Lockable") || kForm.hasKeywordString("zad_deviousplug") || kForm.hasKeywordString("zad_DeviousArmbinder")) )

		If(kForm && akIgnored && akIgnored.HasForm( kForm ) ) || (uiTypes.Find( kForm.GetType() ) == 26)
			; continue
		ElseIf(kForm &&  uiTypes.Find( kForm.GetType() ) > -1 && !kForm.HasKeywordString("VendorNoSale") && !kForm.HasKeywordString("MagicDisallowEnchanting")  && !kForm.HasKeywordString("_SLMC_MCDevice")  && !kForm.HasKeywordString("SOS_Underwear")  && !kForm.HasKeywordString("SOS_Genitals") &&(!bDeviousDeviceEquipped || !( kActor.isEquipped(kForm) && kForm.hasKeywordString("zad_DeviousGag")) ) ) 
			akContainer.RemoveItem(kForm, akContainer.GetItemCount( kForm ), abSilent, akTransferTo)
		EndIf
	EndWhile
EndFunction

Function safeRemoveAllItems(ObjectReference akContainer, ObjectReference akTransferTo = None)
	Int iFormIndex = 0
	Bool bIgnoreItem = False
	Actor kPlayer = Game.GetPlayer()
	Actor kActor = akContainer as Actor

	; form[] slaveEquipment = SexLab.StripActor(kActor)
	; iFormIndex = slaveEquipment.Length

	iFormIndex = akContainer.GetNumItems()

	While(iFormIndex > 0 )
		iFormIndex -= 1
		; Form kForm = slaveEquipment[iFormIndex]
		Form kForm = akContainer.GetNthForm(iFormIndex)

		If(kForm )
			bIgnoreItem =(kActor.isEquipped(kForm) && (!SexLab.IsStrippable(kForm)) && !kForm.hasKeywordString("zad_BlockGeneric") && !kForm.hasKeywordString("VendorNoSale") && !kForm.hasKeywordString("SexLabNoStrip") && !kForm.HasKeywordString("MagicDisallowEnchanting")  && !kForm.HasKeywordString("SOS_Underwear")  && !kForm.HasKeywordString("SOS_Genitals") && !kForm.HasKeywordString("_SLMC_MCDevice") ) 

			If(!bIgnoreItem  ) 
				akContainer.RemoveItem(kForm, akContainer.GetItemCount( kForm ), True, akTransferTo)
				; akTransferTo.AddItem(kForm, akContainer.GetItemCount( kForm ))
			EndIf
		Endif
	EndWhile

EndFunction


Function filteredRemoveAllItems(ObjectReference akContainer,  Actor kMaster, String sFilter, Bool bStripPlayer )
	Int iFormIndex = 0
	Bool bDeviousDeviceEquipped = False
	Actor kPlayer = Game.GetPlayer()
	Actor kActor = akContainer as Actor
	FormList akIgnored = _SDFLP_ignore_items
	Form kForm
	Bool abSilent = True
	ObjectReference akTransferTo = _SDRAP_playerStorageRef
	Int iFilteredType = -1


	Int[] uiTypes = New Int[12]
	uiTypes[0] = 23; kScrollItem = 23
	uiTypes[1] = 26; kArmor = 26
	uiTypes[2] = 27; kBook = 27
	uiTypes[3] = 30; kIngredient = 30
	uiTypes[4] = 32; kMisc = 32
	uiTypes[6] = 41; kWeapon = 41
	uiTypes[7] = 42; kAmmo = 42
	uiTypes[8] = 45; kKey = 45
	uiTypes[9] = 46; kPotion = 46
	uiTypes[10] = 48; kNote = 48
	uiTypes[11] = 52; kSoulGem = 52

	; debug.notification("[SD] filteredRemoveAllItems - " + sFilter)
	debug.trace("[SD] filteredRemoveAllItems - filter : " + sFilter)

	if (bStripPlayer)
		stripEquipmentToStorage(kActor, akTransferTo)
	endif

	if (kMaster != None)
		akTransferTo = kMaster as ObjectReference
	endif


	if (sFilter == "Key")
		limitedRemoveAllKeys(kActor, _SDRAP_playerStorageKeys, True, None )
		; debug.notification("Keys sent to " + _SDRAP_playerStorageKeys)

	elseif (sFilter == "Gold") || (sFilter == "gold")
		kForm = Gold as Form
		Int iNumItem = akContainer.GetItemCount( kForm )
		akContainer.RemoveItem(kForm, iNumItem, abSilent)
		akTransferTo.AddItem(kForm, iNumItem, abSilent)
		; debug.notification("Gold sent to " + akTransferTo)
		debug.notification("Your owner takes away your gold.")

	else
		debug.trace("[SD] 		filteredRemoveAllItems " + sFilter + " sent to " + akTransferTo)

		if (sFilter == "Weapon") || (sFilter == "WEAPON")
			iFilteredType = 41

		elseif (sFilter == "Armor")
			iFilteredType = 26

		elseif (sFilter == "Scroll")
			iFilteredType = 23

		elseif (sFilter == "Book")
			iFilteredType = 27

		elseif (sFilter == "Ingredient")
			iFilteredType = 30

		elseif (sFilter == "Misc")
			iFilteredType = 32

		elseif (sFilter == "Ammo")
			iFilteredType = 42

		elseif (sFilter == "Potion")
			iFilteredType = 46

		elseif (sFilter == "SoulGem")
			iFilteredType = 52

		endif


		; iFormIndex = 0 ; Secondary loop disabled for now - undress only ;  akContainer.GetNumItems()
		iFormIndex = akContainer.GetNumItems()
		Int iNumberItems = iFormIndex
		Int iFormTypeIndex = -1
		Int iFormType = -1
		Bool bRemoveItem = False

		debug.trace("[SD] 		filteredRemoveAllItems "+iFormIndex+" / "+iNumberItems+" - scanning "+iNumberItems+" items" )

		While(iFormIndex > 0 )
			iFormIndex -= 1
			kForm = akContainer.GetNthForm(iFormIndex)
			iFormTypeIndex = uiTypes.Find( kForm.GetType() )
			bRemoveItem = True

			if (iFormTypeIndex != -1)
				iFormType = uiTypes[iFormTypeIndex]
			else
				debug.trace("[SD] 		filteredRemoveAllItems - for type not found "+kForm.GetType())

			endif


			; debug.trace("[SD] 		filteredRemoveAllItems - scanning "+kForm.GetName()+" - iFormType : " + iFormType)

			If (iFormType == iFilteredType) 

				If(akIgnored && akIgnored.HasForm( kForm ) )  || kForm.HasKeywordString("VendorNoSale") || kForm.HasKeywordString("MagicDisallowEnchanting") 
					; continue if known ignored item
					bRemoveItem = False
				Else
					; Special checks for armors only - skip these checks for anything else
					if (iFilteredType == 26) 
						bDeviousDeviceEquipped =(kActor.isEquipped(kForm) && (!SexLab.IsStrippable(kForm) || kForm.hasKeywordString("zad_Lockable") || kForm.hasKeywordString("zad_deviousplug") || kForm.hasKeywordString("zad_DeviousArmbinder") || kForm.hasKeywordString("zad_DeviousGag")) )

						if(kForm.HasKeywordString("SOS_Underwear")  || kForm.HasKeywordString("SOS_Genitals") || kForm.HasKeywordString("_SLMC_MCDevice") || bDeviousDeviceEquipped )
							bRemoveItem = False
						endif
					endif

				endif

				if (bRemoveItem)
					debug.trace("[SD] 		filteredRemoveAllItems - removing : " + kForm.GetName())
					akContainer.RemoveItem(kForm, akContainer.GetItemCount( kForm ), abSilent, akTransferTo)
				else
					debug.trace("[SD] 		filteredRemoveAllItems - keeping : " + kForm.GetName())

				EndIf

			else
			;	debug.trace("[SD] 		filteredRemoveAllItems - skipping : " + kForm.GetName())
			Endif





		EndWhile

	endif

EndFunction


Weapon Function getRealEquippedWeapon(Actor kActor, Bool abLeftHand = False)
	; GetEquippedWeapon() can return the engine's Unarmed weapon (0x000001F4) when nothing is
	; equipped - e.g. while Devious Devices bound animations are active. It cannot be unequipped
	; or confiscated, so treat it as no weapon.
	Weapon kWeapon = kActor.GetEquippedWeapon( abLeftHand )

	If (kWeapon == None) || (kWeapon == Game.GetForm(0x000001F4) as Weapon)
		Return None
	EndIf

	Return kWeapon
EndFunction

Bool Function hasRealWeaponEquipped(Actor kActor)
	Return (getRealEquippedWeapon(kActor) != None) || (getRealEquippedWeapon(kActor, True) != None)
EndFunction

Function confiscateEquippedWeapons(Actor kMaster, Actor kSlave)
	; Take equipped weapons away from the slave and move them into the Master's inventory.
	; Simply unequipping them leaves the weapons in the slave's inventory, which makes the
	; Master's weapon detection loop forever (unequip / re-equip cycle).
	; Weapons are sent to the default storage if there is no Master to receive them.

	Weapon krHand = getRealEquippedWeapon( kSlave )
	Weapon klHand = getRealEquippedWeapon( kSlave, True )
	ObjectReference akTransferTo = _SDRAP_playerStorageRef

	if (kMaster != None)
		akTransferTo = kMaster as ObjectReference
	endif

	If ( krHand )
		kSlave.UnequipItem( krHand )
		kSlave.RemoveItem( krHand, kSlave.GetItemCount( krHand ), False, akTransferTo )
	EndIf
	If ( klHand ) && ( klHand != krHand )
		kSlave.UnequipItem( klHand )
		kSlave.RemoveItem( klHand, kSlave.GetItemCount( klHand ), False, akTransferTo )
	EndIf
EndFunction

Function flagConfiscatedTransfer(Actor kSlave)
	; Each slave -> master transfer flagged here is skipped by the master's gift processing (OnItemAdded)
	StorageUtil.SetIntValue(kSlave, "_SD_iConfiscationOn", StorageUtil.GetIntValue(kSlave, "_SD_iConfiscationOn") + 1)
EndFunction

Int Function confiscateAllWeapons(Actor kMaster, Actor kSlave)
	; Move every weapon carried by the slave (equipped or not) into the Master's inventory.
	; Ignored items, quest items and unsellable items are kept. Returns the number of weapon stacks taken.
	FormList akIgnored = _SDFLP_ignore_items
	Form kUnarmed = Game.GetForm(0x000001F4)
	Int iTaken = 0
	Form kForm

	If (kMaster == None) || (kSlave == None)
		Return 0
	EndIf

	If (kSlave.IsWeaponDrawn())
		kSlave.SheatheWeapon()
		Utility.Wait(1.0)
	EndIf

	Int iFormIndex = kSlave.GetNumItems()

	While (iFormIndex > 0)
		iFormIndex -= 1
		kForm = kSlave.GetNthForm(iFormIndex)

		If (kForm) && (kForm.GetType() == 41) && (kForm != kUnarmed)
			If (akIgnored && akIgnored.HasForm( kForm )) || kForm.HasKeywordString("VendorNoSale") || kForm.HasKeywordString("MagicDisallowEnchanting")
				; keep
			Else
				kSlave.UnequipItem( kForm, False, True )
				flagConfiscatedTransfer(kSlave)
				kSlave.RemoveItem( kForm, kSlave.GetItemCount( kForm ), True, kMaster as ObjectReference )
				iTaken += 1
			EndIf
		EndIf
	EndWhile

	Return iTaken
EndFunction


Function limitedRemoveAllKeys(ObjectReference akContainer, ObjectReference akTransferTo = None, Bool abSilent = True, FormList akIgnored = None )
	Int iFormIndex = 0
	Bool bDeviousDeviceEquipped = False
	Actor kPlayer = Game.GetPlayer()
	Actor kActor = akContainer as Actor

	; Send all items in Equipment to akTransferTo

	Int[] uiTypes = New Int[12]
	uiTypes[0] = 23; kScrollItem = 23
	uiTypes[1] = 26; kArmor = 26
	uiTypes[2] = 27; kBook = 27
	uiTypes[3] = 30; kIngredient = 30
	uiTypes[4] = 32; kMisc = 32
	uiTypes[6] = 41; kWeapon = 41
	uiTypes[7] = 42; kAmmo = 42
	uiTypes[8] = 45; kKey = 45
	uiTypes[9] = 46; kPotion = 46
	uiTypes[10] = 48; kNote = 48
	uiTypes[11] = 52; kSoulGem = 52

	iFormIndex = akContainer.GetNumItems()

	While(iFormIndex > 0 )
		iFormIndex -= 1
		Form kForm = akContainer.GetNthForm(iFormIndex)

		If(kForm && akIgnored && akIgnored.HasForm( kForm ) ) || (uiTypes.Find( kForm.GetType() ) == 26)
			; continue
		ElseIf(kForm &&  uiTypes.Find( kForm.GetType() ) > -1 ) 
			if (kForm.GetType()==45) ; keys only
				akContainer.RemoveItem(kForm, akContainer.GetItemCount( kForm ), abSilent, akTransferTo)
			endif
		EndIf
	EndWhile
EndFunction

Function stashStolenGoods( Actor akThief, ObjectReference akContainer )
	ActorBase kThiefBase = akThief.GetActorBase()
	Int iFormIndex =(akThief as ObjectReference ).GetNumItems()

	Int[] stashTypes = new Int[6]
	stashTypes[0] = 26 ;kArmo
	stashTypes[1] = 27 ;kBook
	stashTypes[2] = 30 ;kIngredient
	stashTypes[3] = 41 ;kWeapon
	stashTypes[4] = 46 ;kPotion
	stashTypes[5] = 48 ;kNote

	While(iFormIndex > 0 )
		iFormIndex -= 1
		Form nthForm =(akThief as ObjectReference ).GetNthForm(iFormIndex)
		If(nthForm && stashTypes.Find( nthForm.GetType() ) &&(nthForm as ObjectReference ).GetActorOwner() != kThiefBase )
			akThief.RemoveItem(nthForm, akThief.GetItemCount(nthForm), True, akContainer)
		EndIf
	EndWhile
EndFunction

Function stashAllStolenGoods( Actor akThief, ObjectReference akContainer )
	ActorBase kThiefBase = akThief.GetActorBase()
	Int iFormIndex =(akThief as ObjectReference ).GetNumItems()

	Int[] stashTypes = new Int[6]
	stashTypes[0] = 26 ;kArmo
	stashTypes[1] = 27 ;kBook
	stashTypes[2] = 30 ;kIngredient
	stashTypes[3] = 41 ;kWeapon
	stashTypes[4] = 46 ;kPotion
	stashTypes[5] = 48 ;kNote

	While(iFormIndex > 0 )
		iFormIndex -= 1
		Form nthForm =(akThief as ObjectReference ).GetNthForm(iFormIndex)
		If(nthForm   )
			akThief.RemoveItem(nthForm, akThief.GetItemCount(nthForm), True, akContainer)
		EndIf
	EndWhile
EndFunction

Function ProcessGoldEarned(Actor kMaster, Actor kSlave, Float fGoldAmount, Bool bGiftSatisfaction = True )

	If (StorageUtil.GetIntValue(kMaster, "_SD_iMasterIsCreature") == 0)

		If (fGoldAmount > 0)
			fctSlavery.UpdateSlaveStatus( kSlave, "_SD_iGoalGold", modValue = fGoldAmount as Int)
			StorageUtil.SetIntValue(kMaster, "_SD_iGoldCountTotal", StorageUtil.GetIntValue(kMaster, "_SD_iGoldCountTotal") + (fGoldAmount as Int))

			; Every gift counts towards reducing the debt
			fctSlavery.ApplyGiftToDebt(kMaster, kSlave, fGoldAmount as Int)

			; _SDQP_enslavement.ModObjectiveGlobal( afModValue = fGoldAmount,  aModGlobal = _SDGVP_buyoutEarned, aiObjectiveID = 6, afTargetValue = _SDGVP_buyout.GetValue() as Float)
			
			if (fGoldAmount>100)
				if (bGiftSatisfaction)
					fctSlavery.ModMasterSatisfaction( kMaster, 5, "generous gift")
				endif
			else
				if (bGiftSatisfaction)
					fctSlavery.ModMasterSatisfaction( kMaster, 2, "gift")
				endif
			endif

			fctSlavery.ModSlaveryTask(kSlave, "Bring gold", fGoldAmount as Int) 


			If(StorageUtil.GetIntValue(kSlave, "_SD_iSlaveryLevel") >= 2 )
				Debug.Notification("$Good slave... keep it coming.")


			Else
				Debug.Notification("$That's right.")

			Endif

		ElseIf (fGoldAmount == 0)
			Debug.Notification("$What is this junk!?.")

		Endif

	EndIf
EndFunction

Function ProcessGoldAdded(Actor kMaster, Actor kSlave)
	If (kMaster == None)
		Return
	Endif


	fGoldEarned = 0.0

	Debug.Trace( "[SD] Master receives gold from player" )

	If (StorageUtil.GetIntValue(kMaster, "_SD_iMasterIsCreature") == 0)
		Debug.Notification( "$Good slave." )

		Float fGoldCoins = kSlave.GetItemCount(Gold) as Float
		kSlave.RemoveItem(Gold, fGoldCoins as Int)

		; Crime debts (bounties) are settled before the owner sees any of it
		Int iCrimePaid = _SD_CrimeDebt.PayCrimeDebts(fGoldCoins as Int, kMaster)
		fGoldCoins -= iCrimePaid as Float

		If (iCrimePaid == 0) || (fGoldCoins > 0)
			ProcessGoldEarned( kMaster,  kSlave, fGoldCoins )
		EndIf

	else
		Debug.Notification( "$Your owner is disinterested." )
	endif

EndFunction

Function ProcessGoldCoinsAdded(Actor kMaster, Actor kSlave, Int aiCoins)
	; Coins already handed to the master (gift menu) - outstanding bounties are paid out of them first
	Int iCrimePaid = _SD_CrimeDebt.PayCrimeDebts(aiCoins, kMaster)
	If (iCrimePaid > 0)
		kMaster.RemoveItem(Gold, iCrimePaid, True)
	EndIf

	If (iCrimePaid == 0) || (aiCoins > iCrimePaid)
		Debug.Notification( "$Good slave." )
		ProcessGoldEarned( kMaster,  kSlave, (aiCoins - iCrimePaid) as Float )
	EndIf
EndFunction

Function ProcessItemAdded(Actor kMaster, Actor kSlave, Form akBaseItem)
	Bool bIsMasterCreature = StorageUtil.GetIntValue(kMaster, "_SD_iMasterIsCreature") as Bool
	iuType = akBaseItem.GetType()

	; Every gift counts towards reducing the debt - at full value
	fGoldEarned = akBaseItem.GetGoldValue()

	Debug.Trace( "[SD] Master receives an item from player" )

	If (!bIsMasterCreature)
		Debug.Notification( "$Good slave." )
	else
		Debug.Notification( "$Your owner seems pleased." )
	endif

	If(akBaseItem.HasKeyword( _SDKP_food ) || akBaseItem.HasKeyword( _SDKP_food_raw ) || (iuType == 46) ) ; food or potion
		; Master receives Food
		fctSlavery.UpdateSlaveStatus( kSlave, "_SD_iGoalFood", modValue = 1)
		fctSlavery.ModMasterSatisfaction( kMaster, 2, "food")
		fctSlavery.ModSlaveryTask( kSlave, "Bring food", 1)

		If(StorageUtil.GetIntValue(kSlave, "_SD_iSlaveryLevel") >= 2 ) && (!bIsMasterCreature)
			Debug.Notification("$Mmm.. that should hit the spot.")
		ElseIf (!bIsMasterCreature)
				Debug.Notification("$Well? What are you waiting for?.")
				Debug.Notification("$Get back to work slave!")
		Else
				Debug.Notification("$Your master groans happily.")
		EndIf

		ProcessGoldEarned( kMaster,  kSlave, fGoldEarned, bGiftSatisfaction = False )

		If (Utility.RandomInt(0,100)<20)
			kMaster.EquipItem(akBaseItem, True, True)
		Endif

	; ElseIf(iuType == 26 || iuType == 41 || iuType == 42 )
		; Weapon
	ElseIf(iuType == 30 || iuType == 46 || iuType == 32 || iuType == 52 )
		; Creatures can accept natural ingredients

		If (akBaseItem == (Firewood as Form))
			fctSlavery.ModSlaveryTask( kSlave, "Bring firewood", 1)
		Else
			fctSlavery.ModSlaveryTask( kSlave, "Bring ingredient", 1)
		Endif

		if (fGoldEarned>100)
			fctSlavery.ModMasterSatisfaction( kMaster, 2, "valuable gift")
		else
			fctSlavery.ModMasterSatisfaction( kMaster, 1, "gift")
		endif

		ProcessGoldEarned( kMaster,  kSlave, fGoldEarned, bGiftSatisfaction = False )

		; TO DO - Master reaction if slave reaches buyout amount
		If (!akBaseItem.hasKeywordString("zad_Lockable"))
			If (Utility.RandomInt(0,100)<80) && (fGoldEarned>100)
				kMaster.EquipItem(akBaseItem, True, True)
			ElseIf (Utility.RandomInt(0,100)<40)
				kMaster.EquipItem(akBaseItem, True, True)
			Endif
		Endif
			
		Debug.Notification("$(seems pleased)")


	ElseIf ((!bIsMasterCreature) || (StorageUtil.GetIntValue(kSlave, "_SD_iSlaveryPunishmentOn")==1) )
		; Add code to match received items against Master's needs
		; Update Master's mood and trust

		If(iuType == 27 )
			fctSlavery.ModSlaveryTask(kSlave, "Bring book", 1)
		ElseIf(iuType == 26 )
			fctSlavery.ModSlaveryTask(kSlave, "Bring armor", 1)
		Elseif (iuType == 41 || iuType == 42 )
			fctSlavery.ModSlaveryTask(kSlave, "Bring weapon", 1)
		Endif

		if (fGoldEarned>100)
			fctSlavery.ModMasterSatisfaction( kMaster, 2, "valuable gift")
		else
			fctSlavery.ModMasterSatisfaction( kMaster, 1, "gift")
		endif

		ProcessGoldEarned( kMaster,  kSlave, fGoldEarned, bGiftSatisfaction = False )

		; TO DO - Master reaction if slave reaches buyout amount
		If (Utility.RandomInt(0,100)<80) && (fGoldEarned>100)
			kMaster.EquipItem(akBaseItem, True, True)
		ElseIf (Utility.RandomInt(0,100)<40)
			kMaster.EquipItem(akBaseItem, True, True)
		Endif

	else
				
		Debug.Notification("$(shrugs)")

	EndIf

EndFunction
