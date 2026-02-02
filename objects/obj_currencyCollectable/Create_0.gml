/// @description Insert description here
// You can write your code in this editor

PhysicsMonomanager.assignInterface(self, 0.3);

imageAngle = irandom(359);
var theSpd = 4+random(3);
PhysicsMonomanager.setHSpeed(ifPhysics, dcos(dir)*theSpd);
PhysicsMonomanager.setVSpeed(ifPhysics, -dsin(dir)*theSpd);

penis = 20;