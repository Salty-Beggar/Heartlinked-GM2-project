function ChaincutterFireSlice(parent) : EntityAction(parent) constructor {
	walkDist = 33;
	distance = 99;
	hitscan = undefined;
	tryStart = function(isStrongI = false) {
		if (canBeDoneStack == 0) {
			start(isStrongI);
		}
	}
	start = function(isStrongI = false) {
		isBeingDone = true;
		canBeDoneStack++;
		var currDir = INPUT_VALUE_COMMAND.joystick2.returnDirection(_p);
		hitscan = new ActionAssetHitscan(
			_p.x, _p.y,
			currDir,
			new EntityTargetList()
				.interfaces(HealthIFMonomanager),
			method({}, function() {
				
			}),
			method({}, function() {
				
			}),
			method({}, function() {
				
			}),
			method({entityAction: other, _p}, function(stopX, stopY) {
				entityAction.stop();
			})
		)
			.setMaxDist(distance)
			.setWalk(
				walkDist,
				method({
					_p,
					currDir,
					isStrong: isStrongI
				}, function(initX, initY, stopX, stopY) {
					instance_create_layer(
						initX, initY,
						QuarterManager.getLayer(QUARTER_LAYER.instances),
						obj_chaincutterFireTrail,
						{
							image_angle: currDir
						}
					);
					if (isStrong) {
						var midX = (initX+stopX)/2;
						var midY = (initY+stopY)/2;
						instance_create_layer(
							initX, initY,
							QuarterManager.getLayer(QUARTER_LAYER.instances),
							obj_chaincutterFireBarrage,
							{
								x1: initX, y1: initY,
								x2: midX, y2: midY
							}
						);
						instance_create_layer(
							initX, initY,
							QuarterManager.getLayer(QUARTER_LAYER.instances),
							obj_chaincutterFireBarrage,
							{
								x1: midX, y1: midY,
								x2: stopX, y2: stopY
							}
						);
					}
					PhysicsMonomanager.setPos(_p.ifPhysics, stopX, stopY);
				})
			)
			.start();
	}
	step = function() {
		cooldown.step();
		if (canBeDoneStack == 0 && _p.isInputPressed(INPUT_BUTTON_COMMAND.secondary)) {
			start();
		}
		if (isBeingDone) {
			hitscan.step();
		}
	}
	stop = function() {
		isBeingDone = false;
		canBeDoneStack--;
	}
}