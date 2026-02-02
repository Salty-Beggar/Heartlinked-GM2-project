/// @description Insert description here
// You can write your code in this editor

if (place_meeting(x, y, TARGET_MEMBER_INST)) {
	if (keyboard_check_pressed(ord("E"))) {
		var hlthDiff = PartySubmanager.taggedMember.hlthMax - PartySubmanager.taggedMember.hlth;
		var curHlthRecovered = min(hlthDiff, floor(CurrencySubmanager.scaledCurrency/pointCostPerHlth));
		var curCost = curHlthRecovered*pointCostPerHlth;
		CurrencySubmanager.scaledCurrency -= curCost;
		PartySubmanager.taggedMember.hlth += curHlthRecovered;
	}
}