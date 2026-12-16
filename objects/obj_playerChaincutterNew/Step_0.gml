
slashCombo.step();

PhysicsMonomanager.applyFriction(ifPhysics);

movement.step();

PhysicsMonomanager.applyCollision(ifPhysics);
PhysicsMonomanager.applySpeed(ifPhysics);