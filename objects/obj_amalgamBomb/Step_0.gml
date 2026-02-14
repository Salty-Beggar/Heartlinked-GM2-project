/// @description Insert description here
// You can write your code in this editor

lifetimeCur++;

if (lifetimeCur >= lifetime) {
	ActionObjectManager.explosion.start(
		ActionObjectManager.explosion.constructConfig(
			undefined,
			function(explosionI) {
				// audio_play_sound(snd_playerFuck, 0, false, 1.0, 0, 1.0);
				PartyManager.damageParty(10);
				explosionI.isStopped = true;
			},
			function(explosionI, arcAngle1I, arcAngle2I, distI) {
				GameplaySupermanager.instanceCreateLayer(
					explosionI.x, explosionI.y,
					QUARTER_LAYER.instances,
					obj_bombTrail,
					{
						dist: distI,
						angle1: arcAngle1I,
						angle2: arcAngle2I
					}
				);
			},
			undefined
		),
		new EntityManager.EntitySample().entityTags(ENTITY_TAG.partyMember),
		targX, targY,
		dir, 
		360,
		60,
		undefined
	);
	instance_destroy();
}

z += zSpd;
zSpd += zAcc;