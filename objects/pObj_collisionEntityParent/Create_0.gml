/// @description Insert description here
// You can write your code in this editor

collision = CollisionManager.instantiateCollision(
	bbox_left, bbox_top, bbox_right, bbox_bottom
);
CollisionManager.setInstanceNotifier(collision, self);
