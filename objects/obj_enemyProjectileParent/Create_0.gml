/// @description Insert description here
// You can write your code in this editor

PhysicsMonomanager.assignInterface(self, DEFAULT_FRICTION);
PhysicsMonomanager.startFlying(self);

curSpd = undefined;
accSpd = undefined;
image_angle = dir;
isFrozen = false;

function initialize(initSpdI, accSpdI) {
	curSpd = initSpdI*speedMultiplier;
	accSpd = accSpdI*speedMultiplier;
}