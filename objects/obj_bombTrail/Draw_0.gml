/// @description Insert description here
// You can write your code in this editor

draw_set_alpha(lifetimeCur/lifetime);
draw_set_colour(c_yellow);

var curAngle = 0;

var _angleDiff = angle_difference2(angle1, angle2);
for (var i = 0; i < 20; i++) {
	draw_triangle(x, y, x+dcos(angle1+curAngle)*dist, y-dsin(angle1+curAngle)*dist,
		x+dcos(angle1+curAngle+_angleDiff/20)*dist, y-dsin(angle1+curAngle+_angleDiff/20)*dist,
	false);
	curAngle += _angleDiff/20;
}

draw_set_alpha(1.0);