/// @description Insert description here
// You can write your code in this editor

if (place_meeting(x-10+irandom(20), y-10+irandom(20), TARGET_MEMBER_INST)) {
	if (CurrencySubmanager.keys > 0) {
		CurrencySubmanager.keys--;
		instance_destroy();
	}
}