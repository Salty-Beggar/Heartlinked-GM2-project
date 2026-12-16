
/// @param {Id.Instance} parent

function MemberMovement(parent) : EntityAction(parent) constructor {
	//maxSpd = 2;
	maxSpdStack = [2];
	function maxSpdPush(maxSpdI) { array_push(maxSpdStack, maxSpdI); }
	function maxSpdPop() { array_pop(maxSpdStack); }
	accStack = [1];
	function accPush(accI) { array_push(accStack, accI); }
	function accPop() { array_pop(accStack); }
	
	start = function() {
		isBeingDone = true;
	}
	stop = function() {
		isBeingDone = false;
	}
	step = function() {
		if (
			canBeDoneStack == 0
			&& INPUT_VALUE_COMMAND.joystick1.isHeld()
			&& !isBeingDone
		) {
			start();
		} else if (
			(
				!INPUT_VALUE_COMMAND.joystick1.isHeld()
				|| canBeDoneStack != 0
			)
			&& isBeingDone
		) {
			stop();
		}
		if (isBeingDone) {
			var currMaxSpd = array_last(maxSpdStack);
			var currAcc = array_last(accStack);
			PhysicsMonomanager.targetMaxSpeedToDirection(
				_p.ifPhysics,
				currMaxSpd,
				currAcc,
				INPUT_VALUE_COMMAND.joystick1.returnDirection()
			);
		}
	}
}