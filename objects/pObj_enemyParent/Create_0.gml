/// @description Insert description here
// You can write your code in this editor

PhysicsMonomanager.assignInterface(self, DEFAULT_FRICTION);

DEBUG_isInvisible = false;
isDying = false;
isSpawnedByEnemySpawn = false;

// hlth = undefined;
// hlthMax = undefined;

isStunned = false;

HealthIFMonomanager.assignInterface(self, entityType.baseMaxHlth);
ifHlth.onDeath = EnemySubmanager.ifHlthOnDeathDefaultFunc;

effectResistance[EFFECT_TYPE.stun] = STUN_UNIT;

function notifyStunApply() {
	
}

function notifyStunStart() { // OBSERVATION_ENTITY002: This should be a static function between enemy types.
	
}

function notifyStunEnd() {
	
}

detection = {
	_p: other,
	isDetecting: false,
	detectionRange: 5000,
	step: function() {
		if (
			!collision_line(_p.x, _p.y, TAGGED_MEMBER_INST.x, TAGGED_MEMBER_INST.y, obj_collision, false, false) &&
			point_distance(_p.x, _p.y, TAGGED_MEMBER_INST.x, TAGGED_MEMBER_INST.y) <= detectionRange
		) {
			isDetecting = true;
		}else {
			isDetecting = false;
		}
	}
}