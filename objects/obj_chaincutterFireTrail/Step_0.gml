
spdCurr++;
if (spdCurr == spd) {
	spdCurr = 0;
	currFrame++;
	if (currFrame == 4) {
		instance_destroy()
	}
}

image_index = currFrame;