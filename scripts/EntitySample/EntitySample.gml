function EntitySample() constructor {
	_entityTags = [];
	_noEntityTags = [];
	_entityTypes = [];
	_interfaces = [];
	entityTags = function() {
		for (var i = 0; i < argument_count; i++) {
			array_push(_entityTags, argument[i]);
		}
		return self;
	}
	noEntityTags = function() {
		for (var i = 0; i < argument_count; i++) {
			array_push(_noEntityTags, argument[i]);
		}
		return self;
	}
	interfaces = function() {
		for (var i = 0; i < argument_count; i++) {
			array_push(_interfaces, argument[i]);
		}
		return self;
	}
	includesEntityType = function(entityTypeI) { // Doesn't count interfaces
		for (var i = 0; i < array_length(_noEntityTags); i++) {
			if (entityTypeHasTag(entityTypeI, _noEntityTags[i]))
				return false;
		}
					
		for (var i = 0; i < array_length(_entityTags); i++) {
			if (entityTypeHasTag(entityTypeI, _entityTags[i]))
				return true;
		}
		for (var i = 0; i < array_length(_entityTypes); i++) {
			if (entityTypeI == _entityTypes[i])
				return true;
		}
		return false;
	}
	includesInst = function(instI) {
		var curEntityType = instI.entityType;
		for (var i = 0; i < array_length(_noEntityTags); i++) {
			if (EntityManager.entityTypeHasTag(curEntityType, _noEntityTags[i]))
				return false;
		}
					
		for (var i = 0; i < array_length(_entityTags); i++) {
			if (EntityManager.entityTypeHasTag(curEntityType, _entityTags[i]))
				return true;
		}
		for (var i = 0; i < array_length(_entityTypes); i++) {
			if (curEntityType == _entityTypes[i])
				return true;
		}
		for (var i = 0; i < INTERFACE_AMOUNT; i++) {
			if (array_contains(_interfaces, INTERFACE_ARR[i]) && INTERFACE_ARR[i].hasInterface(instI))
				return true;
		}
		return false;
	}
	returnInstArr = function() {
		var instArr = [];
		for (var i = 0; i < array_length(_entityTypes); i++) {
			var currEntityType = _entityTypes[i];
			instArr = array_union(instArr, currEntityType.returnInstances());
		}
		for (var i = 0; i < array_length(_entityTags); i++) {
			var currEntityTag = _entityTags[i];
			instArr = array_union(instArr, EntityManager.tagReturnInstances(currEntityTag));
		}
		for (var i = 0; i < array_length(_interfaces); i++) {
			var currInterface = _interfaces[i];
			instArr = array_union(instArr, currInterface.returnInstances());
		}
		
		for (var i = 0; i < array_length(_noEntityTags); i++) {
			var currEntityTag = _noEntityTags[i];
			instArr = array_filter(instArr, method({currEntityTag}, function(instI) {
				return !EntityManager.instEntityHasTag(instI, currEntityTag);
			}));
		}
		
		return instArr;
	}
}