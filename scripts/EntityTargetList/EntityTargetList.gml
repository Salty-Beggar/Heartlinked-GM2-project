function EntityTargetList() : EntitySample() constructor {
	deletedMap = ds_map_create();
	function cleanup() {
		ds_map_destroy(deletedMap);
	}
	forEachInst = function(funcI, extraInfoI = {}) {
		var instArr = returnInstArr();
		for (var i = 0; i < len(instArr); i++) {
			var currInst = instArr[i];
			if (ds_map_exists(deletedMap, currInst.id)) continue;
			var isDeleted = funcI(currInst, extraInfoI);
			if (isDeleted) {
				ds_map_add(deletedMap, currInst.id, undefined);
			}
		}
	}
}