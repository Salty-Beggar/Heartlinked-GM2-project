// Script assets have changed for v2.3.0 see
// https://help.yoyogames.com/hc/en-us/articles/360005277377 for more information
function angle_difference2(src, dest) {
	while (src > dest) src -= 360;
	return dest-src;
}