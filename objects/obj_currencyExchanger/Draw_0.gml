/// @description Insert description here
// You can write your code in this editor

draw_self();

var centerOffset = 5;
draw_set_color(c_white);
draw_set_font(ft_default);

draw_sprite(spr_points, 0, x+sprite_width/2-centerOffset, y-sprite_get_height(spr_points)/2-6);
draw_text(x+sprite_width/2+centerOffset, y-sprite_get_width(spr_points)/2-14, curCost);

draw_sprite(spr_currency, 0, x+sprite_width/2-centerOffset, y+sprite_height+sprite_get_height(spr_points)/2-6+12);
draw_text(x+sprite_width/2+centerOffset, y+sprite_height+sprite_get_width(spr_points)/2-14+12, currencyPerExchange);