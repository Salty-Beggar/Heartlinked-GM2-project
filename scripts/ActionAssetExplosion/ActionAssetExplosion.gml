function ActionAssetExplosion(
	xI, yI,
	radiusI,
	targetListI,
	onEntityHitI,
	onSegmentFinishI
) constructor {
	x = xI;
	y = yI;
	radius = radiusI;
	targetList = targetListI;
	onEntityHit = onEntityHitI;
	onSegmentFinish = onSegmentFinishI;
	dir = 0;
	arc = 360;
	arcHalf = 180;
	
	setArc = function(dirI, arcI) {
		dir = dirI;
		arc = arcI;
		arcHalf = arc/2;
		return self;
	}
	start = function() {
		isBeingDone = true;
		walk();
		return self;
	}
	walk = function() {
		var collidedInstList = ds_list_create();
		collision_circle_list(
			x, y, radius,
			targetList.returnInstArr(),
			true, false,
			collidedInstList,
			true
		);
		
		for (var i = 0; i < ds_list_size(collidedInstList); i++) {
			var currInst = collidedInstList[|i];
			var currAngle = point_direction(x, y, currInst.x, currInst.y);
			if (angle_difference(currAngle, dir) <= arcHalf) {
				onEntityHit(currInst, point_distance(x, y, currInst.x, currInst.y), currAngle);
			}
		}
		
		onSegmentFinish(dir-arcHalf, dir+arcHalf, radius);
		
		ds_list_destroy(collidedInstList);
	}
	stop = function() {
		isBeingDone = false;
		targetList.cleanup();
	}
}