/// @description Insert description here
// You can write your code in this editor

shield.step();
thrust.step();

movement.step();

ActionObjectManager.slash.step(slash);

PhysicsMonomanager.applyFriction(ifPhysics);
PhysicsMonomanager.applyCollision(ifPhysics);
PhysicsMonomanager.applySpeed(ifPhysics);