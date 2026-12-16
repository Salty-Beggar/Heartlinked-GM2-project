
cooldownCurr--;
if (cooldownCurr == 0) {
	cooldownCurr = 20+irandom(20);
	particleFramesCurr = 0;
}

if (particleFramesCurr < particleFrames) {
	particleFramesCurr++;
}

lifetime--;
if (lifetime == 0) {
	instance_destroy();
}