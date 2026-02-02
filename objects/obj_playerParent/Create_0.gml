/// @description Insert description here
// You can write your code in this editor

isControlled = true;
canLeaveStack = 0;

lastDirection = 0;

PhysicsMonomanager.assignInterface(self, DEFAULT_FRICTION);

movement = {
	_p: other,
	canBeDoneStack: 0,
	maxSpd: 2,
	step: function() {
		if (_p.isControlled && canBeDoneStack == 0 && INPUT_VALUE_COMMAND.joystick1.isBeingPressed())
			PhysicsMonomanager.targetMaxSpeedToDirection(_p.ifPhysics, maxSpd, 1, INPUT_VALUE_COMMAND.joystick1.returnDirection());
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