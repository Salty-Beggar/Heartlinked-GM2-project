/// @description Insert description here
// You can write your code in this editor

lifetime--;
if (lifetime <= 0 || ifPhysics.isColliding) {
	var hookedEnemy = false
	for (var i = 0; i < instance_number(pObj_enemyParent); i++) {
		var curEnemy = instance_find(pObj_enemyParent, i);
		if (point_distance(x, y, curEnemy.x, curEnemy.y) < 30) {
			obj_playerArcher.hook.startEnemy(curEnemy);
			instance_destroy();
			hookedEnemy = true;
			break;
		}
	}
	if (!hookedEnemy) {
		obj_playerArcher.hook.start(x, y); // OBSERVATION_PLAYER004: The hook should also work for the chaincutter.
		instance_destroy();
	}
}

PhysicsMonomanager.applySpeed(ifPhysics);
PhysicsMonomanager.applyCollision(ifPhysics);

