/// @description Insert description here
// You can write your code in this editor

// Inherit the parent event
event_inherited();

for (var i = 0; i < array_length(firedEntities); i++) {
	firedEntities[i] = firedEntities[i].hologramID;
}
for (var i = 0; i < array_length(firedCollisions); i++) {
	firedCollisions[i] = firedCollisions[i].collisionID;
}
for (var i = 0; i < array_length(firedEvents); i++) {
	if (firedEvents_isHorde[i])
		firedEvents[i] = firedEvents[i].startHordeActionEventID;
	else
		firedEvents[i] = firedEvents[i].event.id;
}

if (firedEntities != undefined) 
	EventManager.detectorBlueprintAppend.firedEntities(event, firedEntities);
if (firedEvents != undefined) 
	EventManager.detectorBlueprintAppend.firedEvents(event, firedEvents);
if (firedCollisions != undefined) 
	EventManager.detectorBlueprintAppend.firedCollisions(event, firedCollisions);
