/// @description Insert description here
// You can write your code in this editor

PhysicsMonomanager.applyFriction(ifPhysics);

detection.step();
aiManager.step();
lunge.step();

PhysicsMonomanager.applyCollision(ifPhysics);
PhysicsMonomanager.applySpeed(ifPhysics);
z += zSpd;

stun.step();