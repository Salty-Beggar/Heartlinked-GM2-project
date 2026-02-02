/// @description Insert description here
// You can write your code in this editor

isActive = false;

hordeStr = "H_";
if (hordeID < 10) hordeStr += "0";
hordeStr += string(hordeID);
hordeSize = 0;
hordeWaveArr = [];

curLayerStr = undefined;

curLayerStr = hordeStr+"_";
if (hordeSize < 10) curLayerStr += "0";
curLayerStr += string(hordeSize+1);

while (layer_exists(curLayerStr)) {
	hordeSize++;
	var curInstances = layer_get_all_elements(curLayerStr);
	var curWave = [];
	//show_debug_message("PENIS");
	for (var i = 0; i < instance_number(obj_enemySpawnParent); i++) {
		var curSpawn = instance_find(obj_enemySpawnParent, i);
		if (curSpawn.layer == layer_get_id(curLayerStr))
			array_push(curWave, [
				curSpawn.x,
				curSpawn.y,
				curSpawn.object_index
			]);
	}
	array_push(hordeWaveArr, curWave);
	layer_destroy(curLayerStr);
	
	curLayerStr = hordeStr+"_";
	if (hordeSize < 10) curLayerStr += "0";
	curLayerStr += string(hordeSize+1);
}

hasHordeStarted = false;
curWaveIndex = 0;
curWaveEnemyLowerBound = 0;
hasEnemyAmntPeaked = true;

function advanceHorde() {
	if (curWaveIndex == array_length(hordeWaveArr)) {
		instance_destroy();
		for (var i = 0; i < array_length(onDestroyActivatedInstances); i++) {
			onDestroyActivatedInstances[i].isActive = !onDestroyActivatedInstances[i].isActive;
		}
		return;
	}
	curWave = hordeWaveArr[curWaveIndex];
	
	curWaveEnemyLowerBound = instance_number(obj_enemyParent);
	hasEnemyAmntPeaked = false;
	for (var i = 0; i < array_length(curWave); i++) {
		var newSpawn = instance_create_layer(curWave[i][0], curWave[i][1], "Instances", curWave[i][2], {isFromHorde: true});
		newSpawn.isActive = true;
	}
	curWaveIndex++;
}