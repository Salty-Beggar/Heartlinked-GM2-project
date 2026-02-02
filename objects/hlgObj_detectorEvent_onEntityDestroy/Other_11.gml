/// @description Insert description here
// You can write your code in this editor

// Inherit the parent event
event_inherited();

for (var i = 0; i < array_length(destroyedEntities); i++) {
	destroyedEntities[i] = destroyedEntities[i].hologramID; /// OBSERVATION_HOLOGRAM001: Places where instance-to-blueprintID conversion is hardcoded.
}
EVENT_DETECTOR_TYPE.onEntityDestroy.appendEntities(event, destroyedEntities);