/// @description Insert description here
// You can write your code in this editor

var penis = false;
var hlthDiff = PartySubmanager.taggedMember.hlthMax - PartySubmanager.taggedMember.hlth;
var curHlthRecovered = min(hlthDiff, floor(CurrencySubmanager.scaledCurrency/pointCostPerHlth));
var curCost = curHlthRecovered*pointCostPerHlth;
if (CurrencySubmanager.scaledCurrency < pointCostPerHlth) {
	draw_set_color(c_red);
	penis = true;
}else if (floor(CurrencySubmanager.scaledCurrency/pointCostPerHlth) < PartySubmanager.taggedMember.hlthMax - PartySubmanager.taggedMember.hlth) {
	draw_set_color(c_yellow);
	penis = true;
}
if (place_meeting(x, y, TARGET_MEMBER_INST)) {
	var yAdd2 = -54;
	draw_set_font(ft_default);
	draw_sprite(spr_scaledCurrency, 0, x-10, y+yAdd2);
	
	if (!penis) draw_set_color(c_fuchsia);
	draw_set_font(ft_default);
	draw_text(x+5, y+yAdd2-string_height("a")/2, curCost);
}