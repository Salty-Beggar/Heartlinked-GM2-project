// Script assets have changed for v2.3.0 see
// https://help.yoyogames.com/hc/en-us/articles/360005277377 for more information
function angle_between(angleStart, angleEnd, angleMid) {
	while (angleEnd < 0) angleEnd += 360;
	while (angleEnd >= 360) angleEnd -= 360;
	while (angleMid < 0) angleMid += 360;
	while (angleMid >= 360) angleMid -= 360;
	while (angleStart >= angleEnd) angleStart -= 360;
	return (angleMid < angleEnd && angleMid > angleStart) || (angleMid-360 < angleEnd && angleMid-360 > angleStart);
}