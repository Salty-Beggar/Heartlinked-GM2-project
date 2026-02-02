/// @description Insert description here
// You can write your code in this editor

PhysicsMonomanager.assignInterface(self, undefined);
ifPhysics.appliesFrictionStack++;

PhysicsMonomanager.setHSpeed(ifPhysics,  spd*dcos(dir));
PhysicsMonomanager.setVSpeed(ifPhysics,  spd*-dsin(dir));
PhysicsMonomanager.addHSpeed(ifPhysics, memberHSpd/2);
PhysicsMonomanager.addVSpeed(ifPhysics, memberVSpd/2);

image_angle = dir;

PhysicsMonomanager.applySpeed(ifPhysics);

hitEnemies = ds_map_create();
piercesCur = 0;

lifetimeCur = 40;

trailCooldownFrames = 1;
trailCooldownFramesCur = 0;

function deflect(newDirI) {
	dir = newDirI;
	
	PhysicsMonomanager.setHSpeed(ifPhysics,  spd*dcos(dir));
	PhysicsMonomanager.setVSpeed(ifPhysics,  spd*-dsin(dir));
	
	ds_map_clear(hitEnemies);

	image_angle = dir;
	piercesCur = 0;
	lifetimeCur = 40;
}

