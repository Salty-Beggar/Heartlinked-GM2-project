/// @description Insert description here
// You can write your code in this editor

if (isRevealed) {
	alphaFramesCur--;
	if (alphaFramesCur < 0) alphaFramesCur = 0;
}else {
	alphaFramesCur++;
	if (alphaFramesCur > alphaFrames) alphaFramesCur = alphaFrames;
}

if (place_meeting(x, y, TAGGED_MEMBER_INST)) {
	isRevealed = true;
}else {
	isRevealed = false;
}
