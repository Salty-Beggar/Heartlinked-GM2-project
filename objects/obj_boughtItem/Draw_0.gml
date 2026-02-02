/// @description Insert description here
// You can write your code in this editor

draw_sprite(itemObjSpr, 0, x, y);

if (!canBuy()) draw_set_color(c_red);

var yAdd2 = -30;
	
if (canBuy()) draw_set_color(c_white);
draw_set_font(ft_default);
if (isStaticCurrency) {
	draw_sprite(spr_staticCurrency, 0, x-12, y+yAdd2);
	if (canBuy()) draw_set_color(c_aqua);
	draw_text(x+3, y+yAdd2-string_height("a")/2, currencyPrice);
}else {
	draw_sprite(spr_scaledCurrency, 0, x-12, y+yAdd2);
	if (canBuy()) draw_set_color(c_fuchsia);
	draw_text(x+3, y+yAdd2-string_height("a")/2, currencyPrice);
}