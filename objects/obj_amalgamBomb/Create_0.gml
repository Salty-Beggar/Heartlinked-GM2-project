/// @description Insert description here
// You can write your code in this editor

lifetime = 50;
lifetimeCur = 0;
initX = x;
initY = y;
var height = 100;
z = 0;
zSpd = 10;
zAcc = -zSpd/lifetime*2;

dir = point_direction(x, y, TAGGED_MEMBER_INST.x, TAGGED_MEMBER_INST.y);