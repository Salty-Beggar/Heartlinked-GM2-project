/// @description Insert description here
// You can write your code in this editor

blink += (100-lifetime)/2;
lifetime--;
if (lifetime <= 0 && !exploded) {
	for (var i = 0; i < instance_number(obj_enemyParent); i++) {
		var curEnemy = instance_find(obj_enemyParent, i);
		if (point_distance(x, y, curEnemy.x, curEnemy.y) < explosionDistance) {
			EnemySubmanager.damageEnemy(curEnemy, 6);
			if (PartySubmanager.taggedMember == MEMBER_TYPE.archer) {
				EnemySubmanager.applyElectricity(curEnemy, 1.0);
			}else {
				EnemySubmanager.applyFire(curEnemy, 100);
			}
			StyleSubmanager.addStyle(100, "BOOM!");
		}
	}
	audio_play_sound(snd_archerBallistaHit, 0, false, 1.6, false, 0.8+random(0.6));
	audio_play_sound(snd_archerBallistaHit, 0, false, 1.6, false, 0.8+random(0.6));
	audio_play_sound(snd_archerBallistaHit, 0, false, 1.6, false, 0.8+random(0.6));
	exploded = true;
}

if (exploded) {
	explosionLifetime--;
	if (explosionLifetime <= 0)
		instance_destroy();
}