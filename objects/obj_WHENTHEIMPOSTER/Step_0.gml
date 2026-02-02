/// @description Insert description here
// You can write your code in this editor

if (place_meeting(x, y, TARGET_MEMBER_INST)) {
	audio_play_sound(snd_cock, 0, true, 5);
	show_error("parabéns, vc terminou o jogo!!!", true);
}