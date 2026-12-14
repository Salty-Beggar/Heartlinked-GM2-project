
/// @param {Id.Instance} parent

function MemberMovement(parent) : EntityAction(parent) constructor {
	maxSpd = 2;
	acc = 1;
	step = function() {
		if (_p.isControlled && canBeDoneStack == 0 && INPUT_VALUE_COMMAND.joystick1.isBeingPressed())
			PhysicsMonomanager.targetMaxSpeedToDirection(_p.ifPhysics, maxSpd, acc, INPUT_VALUE_COMMAND.joystick1.returnDirection());
	}
}