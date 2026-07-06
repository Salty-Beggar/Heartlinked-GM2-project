/// @description Insert description here
// You can write your code in this editor

PhysicsMonomanager.applyFriction(ifPhysics);

movement.step();

PhysicsMonomanager.applyCollision(ifPhysics);
PhysicsMonomanager.applySpeed(ifPhysics);

if (InputManager.isButtonTriggerReleased(INPUT_BUTTON_COMMAND.primary)) {
    beam.start(beam.types.weak);
}

