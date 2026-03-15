/// @description Insert description here
// You can write your code in this editor

// Inherit the parent event
event_inherited();

var curExtraInfo = EntityManager.constructEntityExtraInfo_empty();
if (respawnsMap) EntityManager.appendEntityExtraInfo.mapRespawns(curExtraInfo);
curExtraInfo.enemyModifier = modifier;
EntityManager.hlg_addEntityBlueprint(hologramID, entityType, x, y, {}, curExtraInfo);