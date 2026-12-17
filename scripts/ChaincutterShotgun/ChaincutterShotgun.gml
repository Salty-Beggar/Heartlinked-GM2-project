
function ChaincutterShotgun(parent) : EntityAction(parent) constructor {
	recoil = {
		_p,
		isBeingDone: false,
		knockback: 6,
		duration: 16,
		currDuration: 0,
		iFrames: 16,
		friction: 0.3,
		start: function(directionI) {
			isBeingDone = true;
			PhysicsMonomanager.applyKnockback(
				_p.ifPhysics,
				knockback,
				directionI+180
			);
			_p.ifPhysics.frictionPush(friction);
			_p.riseDodgeIFrames(iFrames);
			_p.movement.canBeDoneStack++;
			currDuration = duration;
		},
		step: function() {
			if (!isBeingDone) return;
			currDuration--;
			if (currDuration == 0) {
				stop();
			}
		},
		stop: function() {
			isBeingDone = false;
			_p.ifPhysics.frictionPop();
			_p.movement.canBeDoneStack--;
		}
	}
	charge = {
		_p,
		entityAction: other,
		isBeingDone: false,
		duration: 24,
		currDuration: 0,
		rangedDuration: 7,
		start: function() {
			isBeingDone = true;
			currDuration = 0;
		},
		step: function() {
			if (!isBeingDone) return;
			currDuration++;
			if (_p.isInputReleased(INPUT_BUTTON_COMMAND.secondary)) {
				if (currDuration <= rangedDuration) {
					entityAction.start(
						false
					);
				} else {
					entityAction.start(
						true,
						min(
							1.0, 
							(currDuration - rangedDuration)
							/(duration - rangedDuration)
						)
					);
				}
				stop();
			}
		},
		stop: function() {
			isBeingDone = false;
		},
		draw: function() {
			if (!isBeingDone) return;
			var currDirection = INPUT_VALUE_COMMAND.joystick2.returnDirection(_p);
			var telegraphDistance = min(
				max(
					0.0, 
					(currDuration - rangedDuration)
					/(duration - rangedDuration)
				), 
				1.0
			)*entityAction.pelletDistance;
			var telegraphRadius = 65;
			var telegraphX = _p.x+dcos(currDirection)*telegraphDistance;
			var telegraphY = _p.y-dsin(currDirection)*telegraphDistance;
			draw_set_color(c_orange);
			draw_line_width(
				_p.x, _p.y,
				telegraphX, telegraphY,
				2
			);
			draw_line_width(
				telegraphX, telegraphY,
				telegraphX+dcos(currDirection - 35)*telegraphRadius,
				telegraphY-dsin(currDirection - 35)*telegraphRadius,
				2
			);
			draw_line_width(
				telegraphX, telegraphY,
				telegraphX+dcos(currDirection + 35)*telegraphRadius,
				telegraphY-dsin(currDirection + 35)*telegraphRadius,
				2
			);
			draw_set_color(c_white);
		}
	}
	pelletSpd = 8;
	pelletDistance = 70;
	start = function(isRangedI, rangedRatioI = undefined) {
		var currDirection = INPUT_VALUE_COMMAND.joystick2.returnDirection(_p);
		if (!isRangedI) {
			new ChaincutterShotgunShot().start(
				_p.x, _p.y, currDirection
			);
			recoil.start(currDirection);
		} else {
			instance_create_layer(
				_p.x, _p.y,
				QuarterManager.getLayer(QUARTER_LAYER.instances),
				obj_chaincutterShotgunPellet,
				{
					spd: pelletSpd,
					distance: pelletDistance,
					dir: currDirection,
				}
			);
		}
		cooldown.start();
	}
	step = function() {
		recoil.step();
		cooldown.step();
		charge.step();
		if (
			canBeDoneStack == 0 
			&& InputManager.isButtonTriggerPressed(INPUT_BUTTON_COMMAND.secondary)
		) {
			charge.start();
		}
	}
	draw = function() {
		charge.draw();
	}
}