/// @description Insert description here
// You can write your code in this editor

if (place_meeting(x, y, TARGET_MEMBER_INST)) {
	for (var i = 0; i < array_length(activatedInstances); i++) {
		activatedInstances[i].isActive = !activatedInstances[i].isActive;
	}
	instance_destroy();
}