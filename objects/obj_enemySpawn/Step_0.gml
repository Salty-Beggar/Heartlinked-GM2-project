/// @description Insert description here
// You can write your code in this editor

if (hasSpawned) return;

if (isSpawning) {
	spawnFramesCur--;
	if (spawnFramesCur <= 0) {
		var newEnemyEntity = EntityManager.instantiateEntity(
			enemyEntityType,
			x, y,
			struct,
			{
				enemyModifier
			}
		);
		newEnemyEntity.isSpawnedByEnemySpawn = true;
		newEnemyEntity.enemySpawn = id;
		hasSpawned = true;
	}
}

warningAngle1 += warningAngle1Add;
warningAngle2 -= warningAngle2Add;