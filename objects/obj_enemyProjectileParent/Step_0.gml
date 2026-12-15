/// @description Insert description here
// You can write your code in this editor

PhysicsMonomanager.setHSpeed(ifPhysics,  dcos(dir)*curSpd);
PhysicsMonomanager.setVSpeed(ifPhysics,  -dsin(dir)*curSpd);
curSpd += accSpd;

PhysicsMonomanager.applySpeed(ifPhysics);

if (place_meeting(x, y, TAGGED_MEMBER_INST)) {
	instance_destroy();
	PartyManager.memberInstReceiveDamage(TAGGED_MEMBER_INST, dmg);
}

if (place_meeting(x, y, obj_collision)) {
	instance_destroy();
}