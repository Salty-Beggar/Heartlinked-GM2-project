/// @description Insert description here
// You can write your code in this editor

// Inherit the parent event
event_inherited();

blueprint = PartyManager.hlg_addTransitionCollision(hologramID, bbox_left, bbox_top, bbox_right, bbox_bottom, quarterID);

destTransitionCollisionBRef = B_REF_REQUEST(
	destTransitionCollisionRoom,
	destTransitionCollisionInst
);