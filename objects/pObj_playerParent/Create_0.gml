/// @description Insert description here

lastDirection = 0;

movement = new MemberMovement(self);

#region Control

isControlled = true;
canLeaveStack = 0;

function onControlRelease() {
	isControlled = false;
	movement.canBeDoneStack++;
	onControlReleaseExtra();
	if (canLeaveStack == 0) {
		instance_destroy();
	}
}

function onControlReleaseExtra() {}

#endregion

#region I-frames

#macro DAMAGE_I_FRAMES_UNIT 120
dodgeIFrames = 0;
damageIFrames = 0;
function stepIFrames() {
	if (dodgeIFrames > 0) dodgeIFrames--;
	if (damageIFrames > 0) damageIFrames--;
}
function riseDodgeIFrames(iFramesI) {
	dodgeIFrames = max(dodgeIFrames, iFramesI);
}
function riseDamageIFrames(iFramesI) {
	damageIFrames = max(damageIFrames, iFramesI);
}

#endregion

PhysicsMonomanager.assignInterface(self, DEFAULT_FRICTION);
HealthIFMonomanager.assignInterface_noHealth(self, PartyManager.hlthIfReceiveDamageFuncDefault);

applyPhysics = function() {
	PhysicsMonomanager.applyCollision(ifPhysics);
	PhysicsMonomanager.stepInterface(ifPhysics);
}

#region Inputs

enum BACKSTAGE_COMMAND {
	press, hold, notHeld, release, none
}

inputBackstageTriggered = function(altCommandI) {
	switch (altCommandI) {
		case BACKSTAGE_COMMAND.press:
			return InputManager.isButtonTriggerPressed(INPUT_BUTTON_COMMAND.backstageTrigger);
		case BACKSTAGE_COMMAND.hold:
			return InputManager.isButtonTriggerHeld(INPUT_BUTTON_COMMAND.backstageTrigger);
		case BACKSTAGE_COMMAND.notHeld:
			return !InputManager.isButtonTriggerHeld(INPUT_BUTTON_COMMAND.backstageTrigger);
		case BACKSTAGE_COMMAND.release:
			return InputManager.isButtonTriggerReleased(INPUT_BUTTON_COMMAND.backstageTrigger);
		default:
			return false;
	}
}

isInputPressed = function(inputCommandI, altCommandI = BACKSTAGE_COMMAND.release) {
	if (isControlled)
		return InputManager.isButtonTriggerPressed(inputCommandI);
	else
		return inputBackstageTriggered(altCommandI);
}
isInputHeld = function(inputCommandI, altCommandI = BACKSTAGE_COMMAND.notHeld) {
	if (isControlled)
		return InputManager.isButtonTriggerHeld(inputCommandI);
	else
		return inputBackstageTriggered(altCommandI);
}
isInputReleased = function(inputCommandI, altCommandI = BACKSTAGE_COMMAND.press) {
	if (isControlled)
		return InputManager.isButtonTriggerReleased(inputCommandI);
	else
		return inputBackstageTriggered(altCommandI);
}

#endregion
