/// @description Insert description here
// You can write your code in this editor

if (CurrencySubmanager.scaledCurrency < basePointCost)
	draw_set_color(c_red);
if (place_meeting(x, y, TARGET_MEMBER_INST)) {
	var yAdd1 = -88;
	var yAddMid = -72;
	var yAdd2 = -54;
	draw_set_font(ft_default);
	draw_sprite(spr_scaledCurrency, 0, x-10, y+yAdd1);
	draw_sprite(spr_staticCurrency, 0, x-10, y+yAdd2);
	
	if (CurrencySubmanager.scaledCurrency >= basePointCost) draw_set_color(c_white);
	draw_set_font(ft_style);
	draw_text(x-2, y+yAddMid-string_height("a")/2, "\\/");
	
	if (CurrencySubmanager.scaledCurrency >= basePointCost) draw_set_color(c_fuchsia);
	draw_set_font(ft_default);
	draw_text(x+5, y+yAdd1-string_height("a")/2, basePointCost);
	if (CurrencySubmanager.scaledCurrency >= basePointCost) draw_set_color(c_aqua);
	draw_text(x+5, y+yAdd2-string_height("a")/2, currencyResult);
}