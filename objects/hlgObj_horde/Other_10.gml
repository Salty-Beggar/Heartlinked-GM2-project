/// @description Insert description here
// You can write your code in this editor

// Inherit the parent event
event_inherited();

var newActionEvent = EventManager.hlg_addActionBlueprint(
	EVENT_ACTION_TYPE.startHorde,
	EVENT_ACTION_TYPE.startHorde.hlg_constructExtraInfo(hordeID)
);

startHordeActionEventID = newActionEvent.id;

var curHorde = HordeSubmanager.hlg_addHordeBlueprintByID(hordeID);
var curWaveID = 0;

if (usesDefaultLayers) {
	var curLayer = HordeSubmanager.hlg_getHordeLayer(hordeID, curWaveID);
	while (curLayer != undefined) {
		//show_debug_message("AAA");
		var curWave = HordeSubmanager.hlg_addWaveToHordeBlueprint(curHorde);
		
		for (var i = 0; i < instance_number(tokenPObj_entity); i++) {
			var curEntityToken = instance_find(tokenPObj_entity, i);
			if (curEntityToken.layer != curLayer) continue;
			HordeSubmanager.hlg_addEnemyToWave(curWave, curEntityToken.entityType, curEntityToken.x, curEntityToken.y, curEntityToken.struct);
		}
		
		curLayer = HordeSubmanager.hlg_getHordeLayer(hordeID, ++curWaveID);
	}
}