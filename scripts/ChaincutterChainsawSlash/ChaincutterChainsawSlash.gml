function ChaincutterChainsawSlash(parent) : EntityAction(parent) constructor {
	animation = {
		_p,
		entityAction: other,
		isBeingDone: false,
		sprite: spr_chaincutterSawSlash,
		spd: 2,
		currSpd: 0,
		currFrame: 0,
		start: function() {
			currSpd = 0;
			isBeingDone = true;
		},
		stop: function() {
			isBeingDone = false;
		},
		step: function() {
			if (!isBeingDone) return;
			currSpd++;
			if (currSpd == spd) {
				currSpd = 0;
				currFrame++;
				if (currFrame == sprite_get_number(spr_chaincutterSawSlash)) {
					currFrame = 0;
				}
			}
		},
		draw: function() {
			if (!isBeingDone) return;
			draw_sprite_ext(
				sprite,
				currFrame,
				_p.x, _p.y,
				1.0, 1.0,
				entityAction.direction,
				c_white, 1.0
			);
		}
	}
	direction = 0;
	dmg = 2;
	duration = 5;
	currDuration = 0;
	hasHit = false;
	slash = undefined;
	slashStart = function() {
		hasHit = false;
		slash = new ActionAssetSlash(
			_p,
			1,
			spr_chaincutterSawSlash,
			direction,
			new EntityTargetList()
				.interfaces(HealthIFMonomanager)
				.noEntityTags(ENTITY_TAG.partyMember),
			method({dmg, entityAction: other}, function(instI) {
				entityAction.hasHit = true;
				HealthIFMonomanager.instReceiveDamage(
					instI,
					dmg
				);
			}),
			method({}, function() {})
		);
	}
	start = function() {
		isBeingDone = true;
		canBeDoneStack++;
		_p.slashCombo.canBeDoneStack++;
		animation.start();
		currDuration = duration;
		direction = 
			INPUT_VALUE_COMMAND
				.joystick2
				.returnDirection(_p);
		slashStart();
	}
	restart = function() {
		currDuration = duration;
		direction = 
			INPUT_VALUE_COMMAND
				.joystick2
				.returnDirection(_p);
		slashStart();
	}
	stop = function() {
		isBeingDone = false;
		canBeDoneStack--;
		_p.slashCombo.canBeDoneStack--;
		animation.stop();
	}
	step = function() {
		animation.step();
		if (isBeingDone) {
			if (slash.isBeingDone) slash.step();
			currDuration--;
			if (currDuration == 0) {
				if (hasHit && _p.isInputHeld(INPUT_BUTTON_COMMAND.primary)) {
					restart();
				} else {
					stop();
				}
			}
		}
	}
	draw = function() {
		if (!isBeingDone) return;
		animation.draw();
	}
}