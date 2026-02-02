/// @description Insert description here
// You can write your code in this editor

// Inherit the parent event
event_inherited();

eventDetectorType = EVENT_DETECTOR_TYPE.onCollision;
constructBlueprintExtraInfo = function() {
	return eventDetectorType.hlg_constructExtraInfo(x, y, x+sprite_width, y+sprite_height);
}
