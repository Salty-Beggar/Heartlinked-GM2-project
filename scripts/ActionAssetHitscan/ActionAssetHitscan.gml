
#macro HITSCAN_CHUNK 32
enum HITSCAN_RESPONSE {
	none, stop, deflect
}

function ActionAssetHitscan(
	initXI, initYI,
	dirI,
	targetListI,
	onEntityHitI,
	onCollisionHitI,
	onSegmentFinishI,
	onStopI
) constructor {
	initX = initXI;
	initY = initYI;
	dir = dirI;
	targetList = targetListI;
	onEntityHit = onEntityHitI;
	onCollisionHit = onCollisionHitI;
	onSegmentFinish = onSegmentFinishI;
	onStop = onStopI;
	isBeingDone = false;
	currDist = 0;
	
	maxDist = undefined;
	setMaxDist = function(maxDistI) {
		maxDist = maxDistI;
		return self;
	}
	
	walkDist = undefined;
	onWalkFinish = function(prevX, prevY, targX, targY) {}
	setWalk = function(walkDistI, onWalkFinishI) {
		walkDist = walkDistI;
		onWalkFinish = onWalkFinishI;
		return self;
	}
	
	start = function() {
		isBeingDone = true;
		currX = initX;
		currY = initY;
		walk();
		return self;
	}
	stop = function(stopX, stopY) {
		isBeingDone = false;
		onSegmentFinish(initX, initY, stopX, stopY);
		onWalkFinish(initX, initY, stopX, stopY);
		onStop(stopX, stopY);
	}
	walk = function() {
		var isScanning = true;
		initX = currX;
		initY = currY;
		var nextWalkDist = (walkDist == undefined)
			? undefined
			: currDist+walkDist;
		while (isScanning) {
			var currDistAdd = (maxDist == undefined) 
				? HITSCAN_CHUNK 
				: min(maxDist-currDist, HITSCAN_CHUNK);
			currDistAdd = (walkDist == undefined)
				? currDistAdd
				: min(currDistAdd, nextWalkDist-currDist);
			currDist += currDistAdd;
			var nextX = currX+dcos(dir)*currDistAdd;
			var nextY = currY-dsin(dir)*currDistAdd;
		
			var currInstList = ds_list_create();
			collision_line_list(
				currX, currY, nextX, nextY,
				array_union(targetList.returnInstArr(), [obj_collision]),
				true, false,
				currInstList, true
			);
		
			for (var i = 0; i < ds_list_size(currInstList); i++) {
				var currInst = currInstList[|i];
				if (targetList.isInstDeleted(currInst)) continue;
				targetList.deleteInst(currInst);
				var wasStopped = false;
				if (
					currInst.object_index == obj_collision 
					|| object_is_ancestor(currInst.object_index, obj_collision)
				) {
					wasStopped = onCollisionHit(currInst) == HITSCAN_RESPONSE.stop;
				} else {
					wasStopped = onEntityHit(currInst) == HITSCAN_RESPONSE.stop;
				}
				if (wasStopped) {
					while (collision_line(currX, currY, nextX, nextY, currInst, true, false)) {
						nextX -= dcos(dir);
						nextY += dsin(dir);
					}
					stop(nextX, nextY);
					isScanning = false;
					break;
				}
			}
		
			ds_list_destroy(currInstList);
			show_debug_message(currDist);
			show_debug_message(maxDist);
			if (currDist >= maxDist) {
				show_debug_message("BIMBO");
				stop(nextX, nextY);
				isScanning = false;
			} else if (currDist >= walkDist) {
				onWalkFinish(initX, initY, nextX, nextY);
				isScanning = false;
			}
			currX = nextX;
			currY = nextY;
		}
	}
	step = function() {
		if (!isBeingDone) return;
		walk();
	}
}