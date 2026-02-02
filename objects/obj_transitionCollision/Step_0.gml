/// @description Insert description here
// You can write your code in this editor

if (place_meeting(x, y, TAGGED_MEMBER_INST)) {
	QuarterManager.goToQuarter(
		quarterID,
		QuarterManager.constructTransitionInfo(
			false,
			spawnX, spawnY
		)
	);
}