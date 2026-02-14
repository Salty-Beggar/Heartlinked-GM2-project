/// @description Insert description here
// You can write your code in this editor


cooldown++;
cooldown2++;
aimAngle -= angle_difference(aimAngle, point_direction(x, y, TAGGED_MEMBER_INST.x, TAGGED_MEMBER_INST.y))*0.06;

if (cooldown >= 100 && isRailing) {
	ActionObjectManager.rail.start(
		ActionObjectManager.rail.constructConfig(
			undefined,
			function(railI, entityI) {
				if (entityI == TAGGED_MEMBER_INST) {
					PartyManager.damageParty(10);
					ActionObjectManager.rail.stop(railI);
				}
			},
			function(railI) {
				ActionObjectManager.rail.stop(railI);
			},
			undefined,
			function(railI, initX, initY, hitX, hitY) {
				audio_play_sound(snd_laser, 0, false, 1.0, 0, 1.0+random(0.2));
				instance_create_layer(initX, initY, QuarterManager.layers[QUARTER_LAYER.instances], obj_amalgamRailTrail, {
					x1: initX, y1: initY,
					x2: hitX, y2: hitY,
					lifetime: 30
				});
			}
		),
		new EntityManager.EntitySample().entityTags(ENTITY_TAG.partyMember),
		x, y,
		aimAngle,
		
	);
	
	cooldown = -irandom(20);
}

if (cooldown2 >= 100 && isBombing) {
	GameplaySupermanager.instanceCreateLayer(x, y, QUARTER_LAYER.instances, obj_amalgamBomb, {
		targX: TAGGED_MEMBER_INST.x,
		targY: TAGGED_MEMBER_INST.y
	});
	
	audio_play_sound(snd_enemyDelay, 0, false, 1.2, 0, 1.3+random(0.4));
	audio_play_sound(snd_enemyDelay, 0, false, 1.2, 0, 1.3+random(0.4));
	
	cooldown2 = -irandom(20);
}