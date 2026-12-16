/// @description Insert description here
// You can write your code in this editor

stepIFrames();

if (!isControlled && canLeaveStack == 0) {
	instance_destroy();
}

if (INPUT_VALUE_COMMAND.joystick1.isBeingPressed())
	lastDirection = INPUT_VALUE_COMMAND.joystick1.returnDirection();