function ChaincutterSprint(parent) : EntityAction(parent) constructor {
	spd = 4;
	acc = DEFAULT_FRICTION+0.2;
	initForce = 4.5;
	iFrames = 30;
	friction = 0.3;
	gloryFrames = 4;
	gloryFramesCurr = 0;
	start = function() {
		isBeingDone = true;
		canBeDoneStack++;
		_p.riseDodgeIFrames(iFrames);
		_p.movement.maxSpdPush(spd);
		_p.movement.accPush(acc);
		_p.slashCombo.canBeDoneStack++;
		_p.thrust.canBeDoneStack--;
		_p.ifPhysics.frictionPush(friction);
		PhysicsMonomanager.setSpeedToDirection(_p.ifPhysics, initForce, _p.lastDirection);
		cooldown.start();
	}
	stop = function() {
		isBeingDone = false;
		canBeDoneStack--;
		_p.movement.maxSpdPop();
		_p.movement.accPop();
		_p.slashCombo.canBeDoneStack--;
		_p.thrust.canBeDoneStack++;
		_p.ifPhysics.frictionPop();
	}
	step = function() {
		cooldown.step();
		if (canBeDoneStack == 0 && !isBeingDone) {
			if (_p.isInputPressed(INPUT_BUTTON_COMMAND.utility)) {
				start();
			}
		}
		if (isBeingDone) {
			if (_p.movement.isBeingDone) {
				gloryFramesCurr = gloryFrames;
			} else {
				if (gloryFramesCurr > 0) gloryFramesCurr--;
			}
			if (gloryFramesCurr == 0 || _p.isInputReleased(INPUT_BUTTON_COMMAND.utility)) {
				stop();
			}
		}
	}
}