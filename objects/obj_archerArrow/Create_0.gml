/// @description Insert description here
// You can write your code in this editor

PhysicsMonomanager.assignInterface(self, undefined);
ifPhysics.appliesFrictionStack++;
ifPhysics.isFlyingStack++;

PhysicsMonomanager.setHSpeed(ifPhysics,  spd*dcos(dir));
PhysicsMonomanager.setVSpeed(ifPhysics,  spd*-dsin(dir));

image_angle = dir;

PhysicsMonomanager.applySpeed(ifPhysics);

hitEnemies = ds_map_create();
piercesCur = 0;

lifetimeCur = 40;

trailCooldownFrames = 3;
trailCooldownFramesHeavy = 1;
trailCooldownFramesCur = 0;

if (isHeavy) {
	ifPhysics.hSpd += playerHSpd;
	ifPhysics.vSpd += playerVSpd;
	var curPlayerSpd = point_distance(0, 0, ifPhysics.hSpd, ifPhysics.vSpd);
	var spdRatio = curPlayerSpd/25;
	dmg += spdRatio*4;
	knockback += spdRatio*8;
}

function deflect(newDirI) {
	StyleSubmanager.addStyle(100, "DEFLECTED");
	dir = newDirI;
	
	PhysicsMonomanager.setHSpeed(ifPhysics,  spd*dcos(dir));
	PhysicsMonomanager.setVSpeed(ifPhysics,  spd*-dsin(dir));
	
	ds_map_clear(hitEnemies);

	image_angle = dir;
	piercesCur = 0;
	lifetimeCur = 40;
}

