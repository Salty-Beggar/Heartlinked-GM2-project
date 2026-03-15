/// @description Insert description here
// You can write your code in this editor

spawnFrames = 100;
spawnFramesCur = 100;
warningAppearFrames = 60;
appearFrames = 30;
isSpawning = false;
hasSpawned = false;
enemySpr = enemyEntityType.defaultSpr;

isSpawnedByHorde = false;

struct.isSpawnedByEnemySpawn = true;
struct.enemySpawn = self;

warningAngle1 = 0;
warningAngle2 = 0;

warningAngle1Add = random(4);
warningAngle2Add = random(4);

warningAngle1Size = (50+irandom(50))/100;
warningAngle2Size = (50+irandom(50))/100;
