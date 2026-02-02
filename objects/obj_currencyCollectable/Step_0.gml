/// @description Insert description here
// You can write your code in this editor

imageAngle += point_distance(0, 0, ifPhysics.hSpd, ifPhysics.vSpd);

if (place_meeting(x, y, TARGET_MEMBER_INST)) {
	instance_destroy();
	CurrencySubmanager.staticCurrency++;
	audio_play_sound(snd_bulletDeflection, 0, false, 0.4, 0, 2.0+random(0.6));
}

if (penis < 0 && point_distance(x, y, TARGET_MEMBER_INST.x, TARGET_MEMBER_INST.y) < 80) {
	PhysicsMonomanager.targetMaxSpeedToDirection(ifPhysics, 8, 0.6, point_direction(x, y, TARGET_MEMBER_INST.x, TARGET_MEMBER_INST.y));
}

PhysicsMonomanager.applyFriction(ifPhysics);
PhysicsMonomanager.applyCollision(ifPhysics);
PhysicsMonomanager.applySpeed(ifPhysics);

penis--;