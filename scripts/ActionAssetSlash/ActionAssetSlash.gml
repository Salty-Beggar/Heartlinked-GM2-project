
function ActionAssetSlash(
	instI,
	hitFramesI,
	hitBoxI,
	directionI,
	targetListI,
	hitFuncI,
	hitFuncExtraInfoI,
	stopFuncI
) constructor {
	_p = instI;
	isBeingDone = true;
	hitFrames = hitFramesI;
	hitFramesCur = 0;
	hitBox = hitBoxI;
	direction = directionI;
	targetList = targetListI;
	hitFunction = hitFuncI;
	hitFunctionExtraInfo = hitFuncExtraInfoI;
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
		targetList.forEachInst(
			method(
				{
					curSlashInst,
					slash: other
				}, 
				function(instI, extraInfoI) {
					with (curSlashInst) {
						image_angle = direction;
						if (place_meeting(x, y, instI)) {
							other.slash.hitFunction(instI, other.slash.hitFunctionExtraInfo);
							return true;
						}
					}
					return false;
				}
			), 
			{}
		);
		hitFramesCur++;
		if (hitFramesCur == hitFrames) stop();
	}
	function stop() {
		isBeingDone = false;
		stopFunction();
		targetList.cleanup();
		instance_destroy(curSlashInst);
	}
}