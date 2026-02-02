/// @description Insert description here
// You can write your code in this editor

if (place_meeting(x, y, TARGET_MEMBER_INST)) {
	if (keyboard_check_pressed(ord("E")) && CurrencySubmanager.scaledCurrency >= basePointCost) {
		CurrencySubmanager.scaledCurrency -= basePointCost;
		basePointCost += addedPointCost;
		CurrencySubmanager.staticCurrency += currencyResult;
	}
}