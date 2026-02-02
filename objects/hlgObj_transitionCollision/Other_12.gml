/// @description Insert description here
// You can write your code in this editor

// Inherit the parent event
event_inherited();

//show_debug_message(destTransitionCollisionBRef);
var curQuarter = QuarterManager.getQuarter(destTransitionCollisionBRef._qID);
var curTransitionCollisionArr = curQuarter.blueprint.player.transitionCollisions;
var _index = binary_search(curTransitionCollisionArr, destTransitionCollisionBRef._bID, function(listI, indexI) {
	return listI[indexI].id;
});
var destTransitionCollision = curTransitionCollisionArr[_index];
PartyManager.hlg_setTransitionCollisionSpawnPos(blueprint, destTransitionCollision.hologram.spawnX, destTransitionCollision.hologram.spawnY);