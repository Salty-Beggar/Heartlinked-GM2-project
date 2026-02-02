/// @description Insert description here
// You can write your code in this editor

CameraSubmanager.notifyPlayerMovementFinish();

if (!isControlled && canLeaveStack == 0) {
	instance_destroy();
}

if (InputSubmanager.joystick.isBeingPressed())
	lastDirection = InputSubmanager.joystick.returnDirection();