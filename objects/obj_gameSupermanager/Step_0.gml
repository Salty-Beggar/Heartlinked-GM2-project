/// @description Insert description here
// You can write your code in this editor

DebugSupermanager.stepEvent();
GameplaySupermanager.stepEvent();

if (keyboard_check_pressed(vk_alt))
	HordeSubmanager.startHorde(0);