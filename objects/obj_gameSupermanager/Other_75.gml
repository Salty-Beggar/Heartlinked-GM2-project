/// @description Insert description here
// You can write your code in this editor

switch (async_load[? "event_type"]) {
	case "gamepad discovered":
		InputManager.asyncGamepadDiscoveredEvent(async_load[? "pad_index"]);
		break;
	case "gamepad lost":
		InputManager.asyncGamepadLostEvent(async_load[? "pad_index"]);
		break;
}