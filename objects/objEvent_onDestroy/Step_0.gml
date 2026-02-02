/// @description Insert description here
// You can write your code in this editor

if (array_length(triggerInstArr) == 0) {
	if (!instance_exists(triggerInst)) {
		for (var i = 0; i < array_length(triggeredInstances); i++) {
			triggeredInstances[i].isActive = !triggeredInstances[i].isActive;
		}
		instance_destroy();
	}
}else {
	var balls = true;
	for (var j = 0; j < array_length(triggerInstArr); j++) {
		if (instance_exists(triggerInstArr[j])) {
			balls = false;
			break;
		}
	}
	if (balls) {
		for (var i = 0; i < array_length(triggeredInstances); i++) {
			triggeredInstances[i].isActive = !triggeredInstances[i].isActive;
		}
		instance_destroy();
	}
}