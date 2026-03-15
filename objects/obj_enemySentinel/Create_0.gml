/// @description Insert description here
// You can write your code in this editor

event_inherited();

PhysicsMonomanager.assignInterface(self, DEFAULT_FRICTION);
ifPhysics.knockbackMultiplier = 0.5;

effectResistance[EFFECT_TYPE.stun] = 2*STUN_UNIT;

aiManager = {
	_p: other,
	lungeCooldownBase: 160,
	lungeCooldownCur: 78,
	lungeCooldownVar: 50,
	
	canMoveStack: 0,
	
	chargeFrames: 20,
	chargeRetreatForce: 2.6,
	chargeAnimation: {
		_p: undefined,
		isBeingDone: false,
		sprite: spr_enemySentinelCharge,
		speedFrames: 3,
		speedFramesCur: 0,
		frame: 0,
		start: function() {
			isBeingDone = true;
			frame = 0;
			speedFramesCur = 0;
		},
		step: function() {
			if (isBeingDone) {
				speedFramesCur += _p.speedMultiplier;
				if (speedFramesCur >= speedFrames) {
					speedFramesCur = 0;
					frame++;
					if (frame == sprite_get_number(sprite)) {
						stop();
					}
				}
			}
		},
		stop: function() {
			isBeingDone = false;
		},
		draw: function() {
			if (isBeingDone) draw_sprite_ext(
				sprite, frame, _p.x, _p.y-_p.z,
				1.0, 1.0, 0,
				c_lime,
				1.0
			);
		}
	},
	
	step: function() {
		chargeAnimation.step();
		if (lungeCooldownCur > 0 && !_p.isStunned) lungeCooldownCur--;
		if (round(lungeCooldownCur) == round(chargeFrames/_p.speedMultiplier)) {
			canMoveStack++;
			chargeAnimation.start();
			audio_play_sound(snd_sentinelTelegraph, 1.0, false, 1.0, 0, 0.8*_p.speedMultiplier+random(0.4*_p.speedMultiplier));
			var curRetreatDir = point_direction(_p.x, _p.y, TAGGED_MEMBER_INST.x, TAGGED_MEMBER_INST.y)+180;
			PhysicsMonomanager.addSpeedToDirection(_p.ifPhysics, chargeRetreatForce, curRetreatDir);
		}else if (_p.detection.isDetecting) {
			if (canMoveStack == 0) PhysicsMonomanager.targetMaxSpeedToDirection(
				_p.ifPhysics,
				0.5*_p.speedMultiplier,
				0.8*_p.speedMultiplier,
				point_direction(_p.x, _p.y, TAGGED_MEMBER_INST.x, TAGGED_MEMBER_INST.y)
			);
			if (lungeCooldownCur <= 0) {
				canMoveStack--;
				lungeCooldownCur = lungeCooldownBase/_p.speedMultiplier+irandom(lungeCooldownVar/_p.speedMultiplier);
				_p.lunge.start(point_direction(_p.x, _p.y, TAGGED_MEMBER_INST.x, TAGGED_MEMBER_INST.y), point_distance(_p.x, _p.y, TAGGED_MEMBER_INST.x, TAGGED_MEMBER_INST.y));
			}
		}
	},
	
	draw: function() {
		chargeAnimation.draw();
	}
}
aiManager.chargeAnimation._p = self;

z = 0;
zSpd = 0;

shooting = {
	_p: other,
	dmg: 10,
	amount: 8,
	start: function() {
		var projAmount = amount;
		for (var i = 0; i < projAmount; i++) {
			var curAngle = 360/projAmount*i;
			var newProj = EntityManager.instantiateEntity(
				ENTITY_TYPE.projectile_sentinelProjectile,
				_p.x, _p.y,
				{
					dir: curAngle,
					dmg: self.dmg,
					speedMultiplier: _p.speedMultiplier
				}
			);
		}
	}
}

lunge = {
	_p: other,
	isBeingDone: false,
	canBeDoneStack: 0,
	zForce: 5,
	dirForceBase: 0,
	grv: 0.3,
	isAttackLunge: false,
	frames: 0,
	start: function(dirI, distanceFromTargetI, isAttackLungeI = false) {
		isBeingDone = true;
		_p.aiManager.canMoveStack++;
		_p.zSpd = zForce*_p.speedMultiplier;
		_p.ifPhysics.appliesFrictionStack++;
		_p.ifPhysics.knockbackMultiplier = 1.0;
		
		var curDirForce = dirForceBase;
		var jumpFrames = ceil(zForce*2/grv);
		if (distanceFromTargetI < jumpFrames*dirForceBase) curDirForce = distanceFromTargetI/jumpFrames;
		PhysicsMonomanager.setHSpeed(_p.ifPhysics,  dcos(dirI)*curDirForce);
		PhysicsMonomanager.setVSpeed(_p.ifPhysics,  -dsin(dirI)*curDirForce);
		
		isAttackLunge = isAttackLungeI;
	},
	step: function() {
		if (isBeingDone) {
			frames++;
			_p.zSpd -= grv*_p.speedMultiplier;
			if (_p.z+_p.zSpd < 0) {
				_p.zSpd = 0;
				_p.z = 0;
				stop();
				
				if (true) {
					_p.shooting.start();
				}
			}
		}
	},
	stop: function() {
		audio_play_sound(snd_sentinelLand, 0, false, 1.0, 0, 1);
		isBeingDone = false;
		_p.aiManager.canMoveStack--;
		_p.ifPhysics.appliesFrictionStack--;
		PhysicsMonomanager.setHSpeed(_p.ifPhysics,  0);
		PhysicsMonomanager.setVSpeed(_p.ifPhysics,  0);
		_p.ifPhysics.knockbackMultiplier = 0.5;
	},
	draw: function() {
		if (isBeingDone && frames%4 <= 1) {
			var projAmount = _p.shooting.amount;
			draw_set_alpha(0.5);
			for (var i = 0; i < projAmount; i++) {
				var curAngle = 360/projAmount*i;
				draw_set_color(c_orange);
				draw_line_width(_p.x, _p.y, _p.x+dcos(curAngle)*200, _p.y-dsin(curAngle)*200, 2);
			}
			draw_set_alpha(1.0);
		}
	}
}