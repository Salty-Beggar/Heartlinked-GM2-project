/// @description Insert description here
// You can write your code in this editor

if (isActive) {
	instance_destroy();
	for (var i = 0; i < array_length(destroyedInsts); i++) {
		instance_destroy(destroyedInsts[i]);
	}
}