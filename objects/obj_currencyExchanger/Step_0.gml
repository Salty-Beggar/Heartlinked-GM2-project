/// @description Insert description here
// You can write your code in this editor

if (InputManager.isButtonTriggerPressed(INPUT_BUTTON_COMMAND.interact) && place_meeting(x, y, TAGGED_MEMBER_INST)) {
	if (PartyManager.points >= curCost) {
		PartyManager.points -= curCost;
		PartyManager.currency += currencyPerExchange;
		curCost += costIncreasePerExchange;
	}
}