/// @description Insert description here
// You can write your code in this editor

hits = 3;
function hit() {
	hits--;
	if (hits <= 0)
		instance_destroy();
}