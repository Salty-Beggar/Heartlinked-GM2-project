/// @description Insert description here
// You can write your code in this editor

// Inherit the parent event
event_inherited();

if (entityType == undefined)
	show_error(string(object_index)+" Hologram Object doesn't define property entityType, required by inheriting hlgPObj_entityNoExtraInfo!", true);
EntityManager.hlg_addEntityBlueprint(hologramID, entityType, x, y, {});