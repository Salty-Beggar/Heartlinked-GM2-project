/// @description Insert description here
// You can write your code in this editor

isControlled = true;
canLeaveStack = 0;

isHealing = false;

lastDirection = 0;

PhysicsMonomanager.assignInterface(self, DEFAULT_FRICTION);
HealthIFMonomanager.assignInterface_noHealth(self, PartyManager.hlthIfReceiveDamageFuncDefault);

movement = {
	_p: other,
	canBeDoneStack: 0,
	maxSpd: 2,
	acc: 1,
	step: function() {
		if (_p.isControlled && canBeDoneStack == 0 && INPUT_VALUE_COMMAND.joystick1.isBeingPressed())
			PhysicsMonomanager.targetMaxSpeedToDirection(_p.ifPhysics, maxSpd, acc, INPUT_VALUE_COMMAND.joystick1.returnDirection());
	}
}

applyPhysics = function() {
	PhysicsMonomanager.applyCollision(ifPhysics);
	PhysicsMonomanager.stepInterface(ifPhysics);
}

memberType = undefined;
initialize = function(memberTypeI) {
	memberType = memberTypeI;
}

enum BACKSTAGE_COMMANDS {
	press, hold, notHeld, release
}

inputBackstageTriggered = function(altCommandI) {
	switch (altCommandI) {
		case BACKSTAGE_COMMANDS.press:
			return InputManager.isButtonTriggerPressed(INPUT_BUTTON_COMMAND.backstageTrigger);
		case BACKSTAGE_COMMANDS.hold:
			return InputManager.isButtonTriggerHeld(INPUT_BUTTON_COMMAND.backstageTrigger);
		case BACKSTAGE_COMMANDS.notHeld:
			return !InputManager.isButtonTriggerHeld(INPUT_BUTTON_COMMAND.backstageTrigger);
		default:
			return InputManager.isButtonTriggerReleased(INPUT_BUTTON_COMMAND.backstageTrigger);
	}
}

isInputPressed = function(inputCommandI, altCommandI = BACKSTAGE_COMMANDS.release) {
	if (isControlled)
		return InputManager.isButtonTriggerPressed(inputCommandI);
	else
		return inputBackstageTriggered(altCommandI);
}
isInputHeld = function(inputCommandI, altCommandI = BACKSTAGE_COMMANDS.notHeld) {
	if (isControlled)
		return InputManager.isButtonTriggerHeld(inputCommandI);
	else
		return inputBackstageTriggered(altCommandI);
}
isInputReleased = function(inputCommandI, altCommandI = BACKSTAGE_COMMANDS.press) {
	if (isControlled)
		return InputManager.isButtonTriggerReleased(inputCommandI);
	else
		return inputBackstageTriggered(altCommandI);
}