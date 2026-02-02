/// @description Insert description here
// You can write your code in this editor

draw_self();

var centerOffset = 5;
draw_set_color(c_white);
draw_set_font(ft_default);

var _member = PartyManager.taggedMember;
draw_sprite(spr_points, 0, x+sprite_width/2-centerOffset, y-sprite_get_height(spr_points)/2-6);
draw_set_color(c_fuchsia);
if ((_member.hlthMax-_member.hlth)*costPerHlthPoint > PartyManager.points)
	draw_set_color(c_orange);
draw_text(x+sprite_width/2+centerOffset, y-sprite_get_width(spr_points)/2-14, (_member.hlthMax-_member.hlth)*costPerHlthPoint);