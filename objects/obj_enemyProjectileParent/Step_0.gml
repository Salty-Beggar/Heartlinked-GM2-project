/// @description Insert description here
// You can write your code in this editor

if (!isFrozen) {
   PhysicsMonomanager.setHSpeed(ifPhysics,  dcos(dir)*curSpd);
   PhysicsMonomanager.setVSpeed(ifPhysics,  -dsin(dir)*curSpd);
   curSpd += accSpd;
   
   PhysicsMonomanager.applySpeed(ifPhysics);
}

for (var i = 0; i < instance_number(pObj_playerParent); i++) {
	var curInst = instance_find(pObj_playerParent, i);
	if (!instance_exists(curInst)) return;
	if (PartyManager.isMemberInstHittable(curInst) && place_meeting(x, y, curInst)) {
		PartyManager.damageMemberInst(TAGGED_MEMBER_INST, dmg);
		instance_destroy();
		break;
	}
}

/*if (place_meeting(x, y, TAGGED_MEMBER_INST)) {
	instance_destroy();
	PartyManager.damageMemberInst(TAGGED_MEMBER_INST, dmg);
}*/

if (place_meeting(x, y, obj_collision)) {
	instance_destroy();
}