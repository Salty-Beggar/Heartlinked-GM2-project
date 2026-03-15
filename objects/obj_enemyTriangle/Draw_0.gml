/// @description Insert description here
// You can write your code in this editor

var triangleRadius = 14;

draw_set_color(
	make_colour_rgb(
		colour_get_red(baseColor),
		255-colour_get_red(baseColor),
		255-colour_get_red(baseColor)
	)
);
var angles = [shooting.direction, shooting.direction+120, shooting.direction+240];
var triangleX = [dcos(angles[0])*triangleRadius, dcos(angles[1])*triangleRadius, dcos(angles[2])*triangleRadius];
var triangleY = [-dsin(angles[0])*triangleRadius, -dsin(angles[1])*triangleRadius, -dsin(angles[2])*triangleRadius];
draw_triangle(
	x+triangleX[0]-1, y+triangleY[0]-1,
	x+triangleX[1]-1, y+triangleY[1]-1,
	x+triangleX[2]-1, y+triangleY[2]-1,
	false
);
draw_sprite_ext(spr_enemyTriangleEye, 0, x, y, 1.0, 1.0, 0, baseColor, 1.0);

shooting.draw();