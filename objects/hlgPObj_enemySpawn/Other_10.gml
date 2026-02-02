/// @description Insert description here
// You can write your code in this editor

// Inherit the parent event
event_inherited();

EntityManager.hlg_addEntityBlueprint(hologramID, ENTITY_TYPE.enemy_enemySpawn, x, y, {
	enemyEntityType: enemyEntityType,
	struct: struct
});