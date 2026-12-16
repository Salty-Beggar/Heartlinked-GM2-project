
/// @param {Id.Instance} parent

function EntityAction(parent) constructor {
	_p = parent;
	canBeDoneStack = 0;
	cooldown = {
		entityAction: other,
		isBeingDone: false,
		duration: 30,
		currDuration: 0,
		start: function() {
			isBeingDone = true;
			entityAction.canBeDoneStack++;
			currDuration = duration;
		},
		stop: function() {
			isBeingDone = false;
			entityAction.canBeDoneStack--;
		},
		step: function() {
			if (isBeingDone) {
				currDuration--;
				if (currDuration == 0) {
					stop();
				}
			}
		}
	};
	isBeingDone = false;
	step = function() {}
	start = function() {
		isBeingDone = true;
		canBeDoneStack++;
	}
	tryStart = function() {
		if (canBeDoneStack == 0) {
			start();
			return true;
		}
		return false;
	};
	stop = function() {
		isBeingDone = false;
		canBeDoneStack--;
	}
	draw = function() {}
}