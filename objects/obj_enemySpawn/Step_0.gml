/// @description Insert description here
// You can write your code in this editor

if (hasSpawned) return;

if (keyboard_check_pressed(ord("K"))) {
	isSpawning = true;
}

if (isSpawning) {
	spawnFramesCur--;
	if (spawnFramesCur <= 0) {
		var newEnemyEntity = EntityManager.instantiateEntity(
			enemyEntityType,
			x, y,
			struct
		);
		newEnemyEntity.isSpawnedByEnemySpawn = true;
		newEnemyEntity.enemySpawn = id;
		hasSpawned = true;
	}
}