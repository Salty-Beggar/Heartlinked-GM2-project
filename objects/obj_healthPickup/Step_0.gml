/// @description Insert description here
// You can write your code in this editor

if (PartyManager.taggedMember.hlth < PartyManager.taggedMember.hlthMax && place_meeting(x, y, TAGGED_MEMBER_INST)) {
	instance_destroy();
	PartyManager.taggedMember.hlth = min(PartyManager.taggedMember.hlth+hlthAmount, PartyManager.taggedMember.hlthMax);
}