
thrust.step();
sprint.step();
slashCombo.step();
fireSlice.step();
chainsawSlash.step();
shotgun.step();

PhysicsMonomanager.applyFriction(ifPhysics);

movement.step();

PhysicsMonomanager.applyCollision(ifPhysics);
PhysicsMonomanager.applySpeed(ifPhysics);