/// @description Insert description here
// You can write your code in this editor

draw_self();
var yAdd2 = -30;

draw_set_font(ft_default);
if (isCurrencyPrice) {
	draw_sprite(spr_currency, 0, x-12, y+yAdd2);
	draw_set_color(c_aqua);
	draw_text(x+3, y+yAdd2-string_height("a")/2, priceArr[priceIndex]);
}else {
	draw_sprite(spr_points, 0, x-12, y+yAdd2);
	draw_set_color(c_fuchsia);
	draw_text(x+3, y+yAdd2-string_height("a")/2, priceArr[priceIndex]);
}