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
			if (array_contains(_interfaces, i) && INTERFACE_ARR[i].hasInterface(instI))
				return true;
		}
		return false;
	}
}