
draw_set_color(c_orange);
draw_line_width(x1, y1, x2, y2, 3);
var currRatio = particleFramesCurr/particleFrames;
draw_set_alpha(1.0 - currRatio);
draw_line_width(
	x1,
	y1 - dsin(currRatio*90) * 30,
	x2,
	y2 - dsin(currRatio*90) * 30,
	3
);
draw_line_width(
	x1,
	y1 - dsin(currRatio*90) * 15,
	x2,
	y2 - dsin(currRatio*90) * 15,
	3
);
draw_set_alpha(1.0);
draw_set_color(c_white);