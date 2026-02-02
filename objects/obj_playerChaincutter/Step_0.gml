/// @description Insert description here
// You can write your code in this editor

PhysicsMonomanager.applyFriction(ifPhysics);

movement.step();
fireSlice.step();
//dash.step();
sprint.step();
flameThrow.step();

if (movement.canBeDoneStack == 0) {
	if (sprint.isBeingDone) {
		movement.maxSpd = sprint.sprintSpd;
		movement.acc = 0.5;
		ifPhysics.friction = 0.2;
	}else if (isMovingFastStack == 0) {
		movement.maxSpd = 2;
		movement.acc = 1;
		ifPhysics.friction = DEFAULT_FRICTION;
	}else movement.maxSpd = 1.3;
}

PhysicsMonomanager.applyCollision(ifPhysics);
PhysicsMonomanager.applySpeed(ifPhysics);

if (slash.isBeingDone) {
	ActionObjectManager.slash.step(slash);
}

slashCombo.step();
sprintSlash.step();
//chainsawSlash.step();

heat.step();
