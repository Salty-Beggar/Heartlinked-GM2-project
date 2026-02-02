/// @description Insert description here
// You can write your code in this editor

if (hlthAmntPerHit != 0) {
	sprite_index = spr_currencyMineHlth;
}

function hit() {
	hitAmnt--;
	for (var i = 0; i < 10; i++) {
		instance_create_layer(x+dcos(image_angle)*32, y-dsin(image_angle)*32, "Instances", obj_currencyCollectable, {dir: image_angle-60+irandom(120)});
	}
	for (var i = 0; i < hlthAmntPerHit; i++) {
		instance_create_layer(x+dcos(image_angle)*32, y-dsin(image_angle)*32, "Instances", obj_hlthCollectable, {dir: image_angle-60+irandom(120)});
	}
	if (hitAmnt <= 0) {
		instance_destroy();	
	}
}