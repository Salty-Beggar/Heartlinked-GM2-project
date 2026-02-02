/// @description Insert description here
// You can write your code in this editor

electricityDebuff.step();
fireDebuff.step();
thrownDebuff.step();

// DEBUG_AREA

for (var i = 0; i < instance_number(obj_debugCamouflage); i++) {
	var curCamouflage = instance_find(obj_debugCamouflage, i);
	DEBUG_isInvisible = false;
	if (place_meeting(x, y, curCamouflage)) {
		if (!detection.isDetecting) {
			if (!curCamouflage.isRevealed) {
				DEBUG_isInvisible = true;
			}
		}else {
			curCamouflage.isRevealed = true;
		}
	}
}