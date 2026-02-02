/// @description Insert description here
// You can write your code in this editor

if (InputManager.isButtonTriggerPressed(INPUT_BUTTON_COMMAND.interact) && place_meeting(x, y, TAGGED_MEMBER_INST)) {
	var _bought = false;
	if (isCurrencyPrice) {
		if (PartyManager.currency >= priceArr[priceIndex]) {
			_bought = true;
			PartyManager.currency -= priceArr[priceIndex];
		}
	}else {
		if (PartyManager.points >= priceArr[priceIndex]) {
			_bought = true;
			PartyManager.points -= priceArr[priceIndex];
		}
	}
	if (_bought) {
		priceIndex++;
		EntityManager.instantiateEntity(collectableEntity, x, y, collectableEntityStruct);
		if (priceIndex == array_length(priceArr)) {
			if (!limitedPurchases) {
				priceIndex--;
			}else {
				instance_destroy();
			}
		}
	}
}