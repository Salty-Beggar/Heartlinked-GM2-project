/// @description Insert description here
// You can write your code in this editor

if (InputManager.isButtonTriggerPressed(INPUT_BUTTON_COMMAND.interact) && place_meeting(x, y, TAGGED_MEMBER_INST)) {
	var _member = PartyManager.taggedMember;
	var curHlthGain = min((_member.hlthMax-_member.hlth), floor(PartyManager.points/costPerHlthPoint));
	_member.hlth += curHlthGain;
	PartyManager.points -= curHlthGain*costPerHlthPoint;
}