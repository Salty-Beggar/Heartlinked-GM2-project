/// @description Insert description here
// You can write your code in this editor

if (place_meeting(x, y, TARGET_MEMBER_INST) && PartySubmanager.taggedMember.hlth < PartySubmanager.taggedMember.hlthMax) {
	instance_destroy();
	PartySubmanager.taggedMember.hlth += 20;
	if (PartySubmanager.taggedMember.hlth > PartySubmanager.taggedMember.hlthMax) {
		PartySubmanager.taggedMember.hlth = PartySubmanager.taggedMember.hlthMax;
	}
	//audio_play_sound(snd_bulletDeflection, 0, false, 0.4, 0, 2.0+random(0.6));
}