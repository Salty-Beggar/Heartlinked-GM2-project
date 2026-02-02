/// @description Insert description here
// You can write your code in this editor

PhysicsMonomanager.targetNullSpeed(ifPhysics, 0.08);

for (var i = 0; i < instance_number(pObj_enemyParent); i++) {
	var curEnemy = instance_find(pObj_enemyParent, i);
	if (instance_exists(curEnemy) && !ds_map_exists(hitEnemies, curEnemy.id) && place_meeting(x, y, curEnemy)) {
		ds_map_add(hitEnemies, curEnemy.id, pointer_null);
		//PhysicsMonomanager.applyKnockback(curEnemy.ifPhysics, knockback, dir);
		EnemySubmanager.damageEnemy(
			curEnemy, dmg,
			HealthIFMonomanager.constructExtraInfo_ignoreDmgEffects()
		);
		EffectSubmanager.addEffectStacks(EFFECT_TYPE.burn, curEnemy, stacks);
	}
}

PhysicsMonomanager.applySpeed(ifPhysics);

lifetime--;

if (lifetime <= 0) instance_destroy();