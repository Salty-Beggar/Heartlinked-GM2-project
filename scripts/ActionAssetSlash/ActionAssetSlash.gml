
function ActionAssetSlash(
	instI,
	hitFramesI,
	hitBoxI,
	directionI,
	targetListI,
	hitFuncI,
	stopFuncI
) constructor {
	_p = instI;
	hitFrames = hitFramesI;
	hitFramesCur = 0;
	hitBox = hitBoxI;
	direction = directionI;
	targetList = targetListI;
	hitFunction = hitFuncI;
	stopFunction = stopFuncI;
	curSlashInst = instance_create_layer(
		_p.x, _p.y,
		QuarterManager.getLayer(QUARTER_LAYER.instances),
		actObj_slash,
		{
			hitBox: hitBoxI,
			direction: directionI,
			image_angle: directionI,
			mask_index: hitBoxI
		}
	);
	function step() {
		curSlashInst.x = _p.x;
		curSlashInst.y = _p.y;
		with (curSlashInst) {
			image_angle = direction;
			targetList.forEachInst(function(instI, extraInfoI) {
				with (extraInfoI.curSlashInst) {
					if (place_meeting(x, y, instI)) {
						extraInfoI.slash.hitFunction(instI);
						return true;
					}
				}
				return false;
			}, {curSlashInst, slash: self});
		}
		hitFramesCur++;
		if (hitFramesCur == hitFrames) stop();
	}
	function stop() {
		stopFunction();
		targetList.cleanup();
		instance_destroy(curSlashInst);
	}
}