/// @description Insert description here
// You can write your code in this editor

if (doesOvershadow) {
	draw_set_alpha(1.0 - alphaFramesCur/alphaFrames);
	draw_set_color(c_black);
	
	draw_rectangle(0, 0, bbox_left, room_height, false);
	draw_rectangle(bbox_right, 0, room_width, room_height, false);
	draw_rectangle(0, 0, room_width, bbox_top, false);
	draw_rectangle(0, bbox_bottom, room_width, room_height, false);
	
	draw_set_alpha(1.0);
}