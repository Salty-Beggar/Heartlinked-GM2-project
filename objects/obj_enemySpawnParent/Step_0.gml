/// @description Insert description here
// You can write your code in this editor

if (isActive) {
	activationFramesCur++;
	if (activationFramesCur >= activationFrames) {
		instance_create_layer(x, y, "Instances", enemyObj, {dropsCurrency: !isFromHorde});
		instance_destroy();
	}
}

blinkFrames++;