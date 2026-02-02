/// @description Insert description here
// You can write your code in this editor

if (place_meeting(x, y, TARGET_MEMBER_INST) && keyboard_check_pressed(ord("E"))) {
	if (canBuy()) {
		if (isStaticCurrency) CurrencySubmanager.staticCurrency -= currencyPrice;
		if (buyAmount != -1) {
			buyAmount--;
			if (buyAmount == 0) {
				instance_destroy();
			}else {
				currencyPrice = currencyPriceArr[buyAmount-1];
			}
		}
		else CurrencySubmanager.scaledCurrency -= currencyPrice;
		instance_create_layer(x, y, "Instances", itemObjIndex);
	}
}

function canBuy() {
	if (isStaticCurrency) {
		return CurrencySubmanager.staticCurrency >= currencyPrice;
	}else {
		return CurrencySubmanager.scaledCurrency >= currencyPrice;
	}
}