
/// @param {Id.Instance} parent

function EntityAction(parent) constructor {
	_p = parent;
	canBeDoneStack = 0;
	isBeingDone = false;
	step = function() {}
	start = function() {}
	stop = function() {}
}