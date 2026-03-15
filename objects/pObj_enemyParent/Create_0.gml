/// @description Insert description here
// You can write your code in this editor

PhysicsMonomanager.assignInterface(self, DEFAULT_FRICTION);

DEBUG_isInvisible = false;
isDying = false;
isSpawnedByEnemySpawn = false;

// hlth = undefined;
// hlthMax = undefined;

isStunned = false;

speedMultiplier = 1.0;
isRadiantStack = 0;

baseColor = c_white;

HealthIFMonomanager.assignInterface(self, entityType.baseMaxHlth*hlthMultiplier);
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

function drawSelfDefault() {
	draw_sprite_ext(
		sprite_index, 0,
		x, y,
		1.0, 1.0,
		0,
		baseColor,
		1.0
	);
}
