/// @description Insert description here
// You can write your code in this editor

dodge.step();

show_debug_message(effectResistance[EFFECT_TYPE.stun]);

PhysicsMonomanager.applyFriction(ifPhysics);

detection.step();
aiManager.step();

if (slash.isBeingDone) ActionObjectManager.slash.step(slash);
attack.step();

PhysicsMonomanager.applyCollision(ifPhysics);
PhysicsMonomanager.applySpeed(ifPhysics);