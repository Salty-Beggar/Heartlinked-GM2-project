
thrust.step();
sprint.step();
slashCombo.step();
fireSlice.step();

PhysicsMonomanager.applyFriction(ifPhysics);

movement.step();

PhysicsMonomanager.applyCollision(ifPhysics);
PhysicsMonomanager.applySpeed(ifPhysics);