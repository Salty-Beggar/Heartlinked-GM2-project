/// @description Insert description here
// You can write your code in this editor

stepIFrames();

if (!isControlled && canLeaveStack == 0) {
	instance_destroy();
}

if (INPUT_VALUE_COMMAND.joystick1.isHeld())
	lastDirection = INPUT_VALUE_COMMAND.joystick1.returnDirection();