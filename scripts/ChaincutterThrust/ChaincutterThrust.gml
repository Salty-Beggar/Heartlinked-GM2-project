function ChaincutterThrust(parent) : EntityAction(parent) constructor {
	duration = 15;
	durationFrames = 0;
	canBeDoneStack++;
	slash = undefined;
	dmg = 6;
	knockback = 7.2;
	deacc = 1.0;
	friction = 0.2;
	animation = {
		_p,
		actionObject: other,
		isBeingDone: false,
		dir: -1,
		sprite: spr_playerChaincutterThrust,
		spd: 2,
		currSpd: 0,
		frameAmount: sprite_get_number(spr_playerChaincutterThrust),
		currFrame: 0,
		start: function(directionI) {
			isBeingDone = true;
			dir = directionI;
			currSpd = 0;
			currFrame = 0;
		},
		step: function() {
			if (!isBeingDone) return;
			currSpd++;
			if (currSpd == spd) {
				currSpd = 0;
				currFrame++;
				if (currFrame == frameAmount) {
					stop();
				}
			}
		},
		stop: function() {
			isBeingDone = false;
		},
		draw: function() {
			if (!isBeingDone) return;
			draw_sprite_ext(
				sprite, 
				currFrame, 
				_p.x, _p.y, 
				1.0, 1.0,
				dir, 
				c_white, 
				1.0
			);
		},
	};
	start = function() {
		isBeingDone = true;
		canBeDoneStack++;
		_p.movement.canBeDoneStack++;
		_p.ifPhysics.frictionPush(friction);
		var currDirection = INPUT_VALUE_COMMAND.joystick2.returnDirection(_p);
		animation.start(currDirection);
		currDuration = duration;
		slash = new ActionAssetSlash(
			_p,
			4,
			spr_playerChaincutterThrust,
			currDirection,
			new EntityTargetList().interfaces(HealthIFMonomanager).noEntityTags(ENTITY_TAG.partyMember),
			method(
				{
					_p,
					dmg,
					knockback,
					dir: currDirection,
					deacc,
				}, 
				function (instI, extraInfoI) {
					PhysicsMonomanager.targetNullSpeed(
						_p.ifPhysics, 
						deacc * instI.ifPhysics.knockbackMultiplier
					);
					PhysicsMonomanager.applyKnockback(instI.ifPhysics, knockback, dir);
					EffectSubmanager.riseEffect(
						EFFECT_TYPE.stun,
						instI,
						STUN_UNIT*2
					);
					HealthIFMonomanager.instReceiveDamage(instI, dmg);
					return true;
				}
			),
			function () {}
		); 
	}
	stop = function() {
		isBeingDone = false;
		_p.movement.canBeDoneStack--;
		_p.ifPhysics.frictionPop();
		canBeDoneStack--;
	}
	step = function() {
		animation.step();
		if (isBeingDone) {
			if (slash.isBeingDone) {
				slash.step();
			}
			currDuration--;
			if (currDuration == 0) {
				stop();
			}
		}
		if (canBeDoneStack == 0 && _p.isInputPressed(INPUT_BUTTON_COMMAND.primary)) {
			start();
		}
	}
	draw = function() {
		if (!isBeingDone) return;
		animation.draw();
	}
}