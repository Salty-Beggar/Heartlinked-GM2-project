/// @description Insert description here
// You can write your code in this editor

image_blend = make_color_rgb(blink%255, blink%255, 255);
if (!exploded) {
	draw_self();
}else {
	draw_set_color(c_navy);
	draw_set_alpha(explosionLifetime/explosionLifetimeInit);
	draw_circle(x, y, explosionDistance, false);
	draw_set_alpha(1.0);
}