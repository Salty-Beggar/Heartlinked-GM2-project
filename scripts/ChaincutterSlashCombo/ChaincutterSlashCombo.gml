function ChaincutterSlashCombo(parent) : EntityAction(parent) constructor {
	animation = {
		_p,
		actionObject: other,
		isBeingDone: false,
		dir: -1,
		currSlashIndex: -1,
		spd: 2,
		currSpd: 0,
		currFrameAmount: -1,
		currFrame: 0,
		start: function(directionI, slashIndexI) {
			isBeingDone = true;
			dir = directionI;
			var currSlash = actionObject.combo.arr[slashIndexI];
			currSpd = 0;
			currFrame = 0;
			currFrameAmount = sprite_get_number(currSlash.sprite);
			currSlashIndex = slashIndexI;
		},
		step: function() {
			if (!isBeingDone) return;
			currSpd++;
			if (currSpd == spd) {
				currSpd = 0;
				currFrame++;
				if (currFrame == currFrameAmount) {
					stop();
				}
			}
		},
		stop: function() {
			isBeingDone = false;
		},
		draw: function() {
			if (!isBeingDone) return;
			var currSlash = actionObject.combo.arr[currSlashIndex];
			draw_sprite_ext(
				currSlash.sprite, 
				currFrame, 
				_p.x, _p.y, 
				1.0, currSlash.flip,
				dir, 
				c_white, 
				1.0
			);
		},
	};
	combo = {
		_p,
		
		actionObject: other,
		isBeingDone: false,
		isCycling: false,
		resetFrames: 12,
		resetFramesCurr: 0,
		
		currIndex: 0,
		lastIndex: 2,
		currDuration: 0,
		arr: [
			{
				sprite: spr_playerChaincutterSlash,
				flip: 1,
				dmg: 3,
				knockback: 3,
				duration: 12,
			},
			{
				sprite: spr_playerChaincutterSlash,
				flip: -1,
				dmg: 3,
				knockback: 3,
				duration: 12,
			},
			{
				sprite: spr_playerChaincutterSlashLast,
				flip: 1,
				dmg: 6,
				knockback: 4.5,
				duration: 12,
			},
		],
		slash: undefined,
		start: function() {
			isBeingDone = true;
			resetFramesCurr = resetFrames;
			if (!isCycling) {
				isCycling = true;
				currIndex = 0;
			} else {
				currIndex++;
				if (currIndex == lastIndex) {
					actionObject.cooldown.start();
					reset();
				}
			}
			var currSlash = arr[currIndex];
			var currDir = INPUT_VALUE_COMMAND.joystick2.returnDirection(_p)
			PhysicsMonomanager.setSpeedToDirection(_p.ifPhysics, 3, currDir);
			actionObject.animation.start(currDir, currIndex);
			slash = new ActionAssetSlash(
				_p,
				2,
				spr_playerChaincutterSlash,
				currDir,
				new EntityTargetList()
					.interfaces(HealthIFMonomanager)
					.noEntityTags(ENTITY_TAG.partyMember),
				method(
					{
						dmg: currSlash.dmg, 
						knockback: currSlash.knockback, 
						dir: currDir
					}, 
					function (instI, extraInfoI) {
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
				{
					dmg: currSlash.dmg,
					knockback: currSlash.knockback,
				},
				function () {}
			); 
			currDuration = arr[currIndex].duration;
		},
		step: function() {
			if (!isBeingDone) {
				if (isCycling) {
					resetFramesCurr--;
					if (resetFramesCurr == 0) {
						reset();
					}
				}
				return;
			}
			if (slash.isBeingDone) {
				slash.step();
			}
			currDuration--;
			if (currDuration == 0) {
				stop();
			}
		},
		stop: function() {
			isBeingDone = false;
			if (actionObject.isBeingDone) actionObject.stop();
		},
		reset: function() {
			isCycling = false;
		},
	}
	gloryFrames = 6;
	gloryFramesCurr = 0;
	cooldown = {
		actionObject: other,
		isBeingDone: false,
		duration: 22,
		currDuration: 0,
		start: function() {
			isBeingDone = true;
			actionObject.canBeDoneStack++;
			currDuration = duration;
		},
		step: function() {
			if (isBeingDone) {
				currDuration--;
				if (currDuration == 0) {
					stop();
				}
			}
		},
		stop: function() {
			isBeingDone = false;
			actionObject.canBeDoneStack--;
		},
	};
	start = function() {
		isBeingDone = true;
		canBeDoneStack++;
		_p.movement.canBeDoneStack++;
		combo.start();
	}
	step = function() {
		cooldown.step();
		combo.step();
		animation.step();
		if (canBeDoneStack == 0 && _p.isInputPressed(INPUT_BUTTON_COMMAND.primary)) {
			gloryFramesCurr = gloryFrames;
		}
		if (gloryFramesCurr > 0) {
			gloryFramesCurr--;
			if (canBeDoneStack == 0) {
				start();
			}
		}
	}
	stop = function() {
		isBeingDone = false;
		if (combo.isBeingDone) combo.stop();
		canBeDoneStack--;
		_p.movement.canBeDoneStack--;
	}
	draw = function() {
		animation.draw();
	}
}