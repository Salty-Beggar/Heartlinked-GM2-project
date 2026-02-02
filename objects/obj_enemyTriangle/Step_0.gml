/// @description Insert description here
// You can write your code in this editor

movement.step();
shooting.step();

PhysicsMonomanager.applyCollision(ifPhysics);
PhysicsMonomanager.applySpeed(ifPhysics);