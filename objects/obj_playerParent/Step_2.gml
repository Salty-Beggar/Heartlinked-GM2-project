/// @description Insert description here
// You can write your code in this editor

if (!isControlled && canLeaveStack == 0) {
	instance_destroy();
}

if (INPUT_VALUE_COMMAND.joystick1.isBeingPressed())
	lastDirection = INPUT_VALUE_COMMAND.joystick1.returnDirection();

if (keyboard_check_pressed(ord("Q"))) {
	if (CurrencySubmanager.bombs > 0) {
		CurrencySubmanager.bombs--;
		instance_create_layer(x, y, "Instances", obj_bomb);
	}
}