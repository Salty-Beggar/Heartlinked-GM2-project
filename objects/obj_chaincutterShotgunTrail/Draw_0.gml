
var segmentAmount = 12;
var arc = direction2 - direction1;

draw_set_color(c_orange);
draw_set_alpha(lifetimeCurr/lifetime);
for (var i = 0; i < segmentAmount; i++) {
	var angle1 = direction1+arc/segmentAmount*i;
	var angle2 = direction1+arc/segmentAmount*(i+1);
	draw_triangle(
		x, y,
		x+dcos(angle1)*radius,
		y-dsin(angle1)*radius,
		x+dcos(angle2)*radius,
		y-dsin(angle2)*radius,
		false
	);
}
draw_set_alpha(1.0);
draw_set_color(c_white);