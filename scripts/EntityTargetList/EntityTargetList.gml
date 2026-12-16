function EntityTargetList() : EntitySample() constructor {
	deletedMap = ds_map_create();
	function cleanup() {
		ds_map_destroy(deletedMap);
	}
	forEachInst = function(funcI, extraInfoI = {}) {
		var instArr = returnInstArr();
		for (var i = 0; i < len(instArr); i++) {
			var currInst = instArr[i];
			if (
				!instance_exists(currInst)
				|| ds_map_exists(deletedMap, currInst.id)
			) continue;
			var isDeleted = funcI(currInst, extraInfoI);
			if (instance_exists(currInst) && isDeleted) {
				deleteInst(currInst);
			}
		}
	}
	deleteInst = function(instI) {
		ds_map_add(deletedMap, instI.id, undefined);
	}
	isInstDeleted = function(instI) {
		return ds_map_exists(deletedMap, instI.id);
	}
}