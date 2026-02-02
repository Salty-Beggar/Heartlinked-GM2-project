/// @description Insert description here
// You can write your code in this editor

PhysicsMonomanager.applyFriction(ifPhysics);

detection.step();
aiManager.step();

PhysicsMonomanager.applyCollision(ifPhysics);
PhysicsMonomanager.applySpeed(ifPhysics);

stun.step();