/// @description Insert description here
// You can write your code in this editor

PhysicsMonomanager.assignInterface(self, 0);
PhysicsMonomanager.startFlying(self);
hitEnemies = ds_map_create();

curSpd = spd;
PhysicsMonomanager.setHSpeed(ifPhysics, dcos(dir)*curSpd);
PhysicsMonomanager.setVSpeed(ifPhysics, -dsin(dir)*curSpd);