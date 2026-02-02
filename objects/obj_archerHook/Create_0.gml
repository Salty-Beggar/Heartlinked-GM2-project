/// @description Insert description here
// You can write your code in this editor

PhysicsMonomanager.assignInterface(self, undefined);
ifPhysics.appliesFrictionStack++;
PhysicsMonomanager.startFlying(self);

PhysicsMonomanager.setHSpeed(ifPhysics,  spd*dcos(dir));
PhysicsMonomanager.setVSpeed(ifPhysics,  spd*-dsin(dir));

image_angle = dir;

PhysicsMonomanager.applySpeed(ifPhysics);

obj_playerArcher.canLeaveStack++;
obj_playerArcher.shooting.canBeDoneStack++;