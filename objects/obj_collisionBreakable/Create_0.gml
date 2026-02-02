/// @description Insert description here
// You can write your code in this editor

// Inherit the parent event
event_inherited();

function notifyHit() {
	instance.hitAmount--;
	if (instance.hitAmount == 0) {
		instance_destroy(instance);
	}
}

hitAmount = 3;
HealthIFMonomanager.assignInterface(self, 10);
ifHlth.receiveDamageAppliesBase = false;
ifHlth.receiveDamageExtra = notifyHit;