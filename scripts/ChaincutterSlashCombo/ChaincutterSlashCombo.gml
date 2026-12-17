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
				duration: 14,
				hitFrame: 2,
			},
			{
				sprite: spr_playerChaincutterSlash,
				flip: -1,
				dmg: 3,
				knockback: 3,
				duration: 14,
				hitFrame: 2,
			},
			{
				sprite: spr_playerChaincutterSlashLast,
				flip: 1,
				dmg: 6,
				knockback: 4.5,
				duration: 14,
				hitFrame: 2,
			},
		],
		slash: undefined,
		chainsawSlashDuration: 6,
		start: function() {
			isBeingDone = true;
			resetFramesCurr = resetFrames;
			actionObject.fireSliceFramesCurr = actionObject.fireSliceFrames;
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
				currSlash.hitFrame,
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
					function (instI) {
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
			if (isBeingDone) {
				if (
					currDuration <= chainsawSlashDuration 
					&& _p.isInputHeld(INPUT_BUTTON_COMMAND.primary)
					&& currIndex == lastIndex
				) {
					if (_p.chainsawSlash.tryStart()) {
						stop();
					}
				} else if (currDuration == 0) {
					stop();
				}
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
	cooldown.duration = 22;
	gloryFrames = 10;
	gloryFramesCurr = 0;
	fireSliceFrames = 6;
	fireSliceFramesCurr = 0;
	chainsawSlashFrames = 6;
	chainsawSlashFramesCurr = 0;
	canStartChainsawSlash = function() {
		return chainsawSlashFramesCurr >= chainsawSlashFrames;
	}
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
		if (
			(
				canBeDoneStack == 0 
				|| isBeingDone
			) 
			&& _p.isInputPressed(INPUT_BUTTON_COMMAND.primary)
		) {
			gloryFramesCurr = gloryFrames;
		}
		
		if (gloryFramesCurr > 0) {
			gloryFramesCurr--;
			if (canBeDoneStack == 0) {
				gloryFramesCurr = 0;
				start();
			}
		}
		
		if (fireSliceFramesCurr > 0) {
			fireSliceFramesCurr--;
			if (_p.isInputPressed(INPUT_BUTTON_COMMAND.utility)) {
				if (_p.fireSlice.tryStart(
					combo.currIndex == combo.lastIndex
				)) {
					stop();
				}
			}
		}
	}
	stop = function() {
		isBeingDone = false;
		if (combo.isBeingDone) combo.stop();
		if (animation.isBeingDone) animation.stop();
		canBeDoneStack--;
		_p.movement.canBeDoneStack--;
	}
	draw = function() {
		animation.draw();
	}
}