/// @description Insert description here
// You can write your code in this editor

// Inherit the parent event
event_inherited();

initialize(MEMBER_TYPE.chaincutter);

slash = ActionObjectManager.slash.construct(self);
notifySlashStop = function() {
	slashCombo.notifySlashStop();
	sprintSlash.notifySlashStop();
}

isMovingFastStack = 0;

slashCombo = {
	_p: other,
	isBeingDone: false,
	canBeDoneStack: 0,
	
	// Combo
	isComboBeingDone: false,
	comboSize: 3,
	comboIndex: 0,
	
	isComboCoolingDown: false,
	comboSingleCooldownFrames: 22,
	comboSingleCooldownFramesCur: 0,
	comboCooldownFrames: 31,
	comboCooldownFramesCur: 0,
	
	comboGloryFrames: 30,
	comboGloryFramesCur: 0,
	
	clickFramesCur: 0,
	clickFrames: 8,
	
	// Animation
	animationSprites: [
		spr_playerChaincutterSlash,
		spr_playerChaincutterSlash,
		spr_playerChaincutterSlashLast
	],
	animationFlip: [
		1, -1, 1
	],
	animationSpr: spr_playerChaincutterSlash,
	animationSpeed: 2,
	animationSpeedCur: 0,
	animationFrame: 0,
	
	// Slash
	hasHit: false,
	slashDmg: [3, 3, 5],
	slashKnockback: [3, 3, 4.5],
	slashHeatBuildup: [1, 1, 2],
	
	slashHitFunction: function(instI) {
		if (EntityManager.instEntityHasTag(instI, ENTITY_TAG.partyMember)) return;
		if (!hasHit) {
			hasHit = true;
			/*_p.heat.value += slashHeatBuildup[comboIndex];
			if (_p.heat.value >= _p.heat.valueMax) _p.heat.value = _p.heat.valueMax;*/
		}
		
		if (instI.object_index == obj_archerArrow) {
			instI.deflect(_p.slash.direction);
			audio_play_sound(snd_bulletDeflection, 0, false, 1.0, 0, 0.9+random(0.2));
		}else if (object_get_parent(instI.object_index) == pObj_enemyParent) {
			PhysicsMonomanager.setHSpeed(_p.ifPhysics, 0);
			PhysicsMonomanager.setVSpeed(_p.ifPhysics, 0);
			PhysicsMonomanager.applyKnockback(instI.ifPhysics, slashKnockback[comboIndex], _p.slash.direction);
			EnemySubmanager.damageEnemy(instI, slashDmg[comboIndex], {
				dir: _p.slash.direction
			});
			EffectSubmanager.riseEffect(
				EFFECT_TYPE.stun,
				instI,
				STUN_UNIT*2
			);
			// EnemySubmanager.stunEnemyTemporary(instI, 80);
		}else {
			HealthIFMonomanager.instReceiveDamage(instI, slashDmg[comboIndex]);
		}
	},
	
	start: function() {
		hasHit = false;
		isBeingDone = true;
		_p.dash.canBeDoneStack++;
		animationSpeedCur = 0;
		animationFrame = 0;
		_p.movement.canBeDoneStack++;
		_p.canLeaveStack++;
		PhysicsMonomanager.setHSpeed(_p.ifPhysics, dcos(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p))*4);
		PhysicsMonomanager.setVSpeed(_p.ifPhysics, -dsin(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p))*4);
	},
	step: function() {
		if (isComboCoolingDown) {
			comboCooldownFramesCur--;
			if (comboCooldownFramesCur == 0) {
				stopCooldown();
			}
		}
		
		if (comboGloryFramesCur > 0) {
			comboGloryFramesCur--;
			if (comboGloryFramesCur == 0) {
				comboStop();
			}
		}
		
		if (isBeingDone) {
			animationSpeedCur++;
			if (animationSpeedCur == animationSpeed) {
				animationSpeedCur = 0;
				animationFrame++;
				if (animationFrame == sprite_get_number(animationSpr)) {
					stop();
				}
			}
		}
		
		if (clickFramesCur > 0) clickFramesCur--;
		
		if (_p.isInputPressed(INPUT_BUTTON_COMMAND.primary)) {
			clickFramesCur = clickFrames;
		}
		
		if (comboSingleCooldownFramesCur > 0) comboSingleCooldownFramesCur--;
		
		if (canBeDoneStack == 0 && !isBeingDone && clickFramesCur > 0
		&& comboSingleCooldownFramesCur == 0) {
			comboUpdate();
		}
	},
	stop: function() {
		isBeingDone = false;
		_p.dash.canBeDoneStack--;
		_p.movement.canBeDoneStack--;
		_p.canLeaveStack--;
	},
	notifySlashStop: function() {
		//stop();
	},
	
	comboUpdate: function() {
		if (!isComboBeingDone) {
			isComboBeingDone = true;
			comboIndex = 0;
		}else {
			comboIndex++;
		}
		comboSingleCooldownFramesCur = comboSingleCooldownFrames;
		comboGloryFramesCur = comboGloryFrames;
		var curTarget = EntityManager.constructInstTargetList(
			[],
			[],
			[HealthIFMonomanager.interfaceMap],
			[obj_archerArrow]
		);
		start();
		_p.slash.startDefault(3, spr_playerChaincutterSlash, INPUT_VALUE_COMMAND.joystick2.returnDirection(_p), curTarget, slashHitFunction);
		if (comboIndex == comboSize-1) {
			comboStop();
			startCooldown();
		}
	},
	comboStop: function() {
		isComboBeingDone = false;
	},
	
	startCooldown: function() {
		canBeDoneStack++;
		isComboCoolingDown = true;
		comboCooldownFramesCur = comboCooldownFrames;
	},
	stopCooldown: function() {
		canBeDoneStack--;
		isComboCoolingDown = false;
	},
	
	draw: function() {
		if (isBeingDone) {
			draw_sprite_ext(
				animationSprites[comboIndex], animationFrame,
				_p.x, _p.y, 1.0, animationFlip[comboIndex],
				_p.slash.direction,
				c_white, 1.0
			);
		}
	}
}

sprintSlash = {
	_p: other,
	isBeingDone: false,
	canBeDoneStack: 0,
	dmg: 5,
	animationFrame: sprite_get_number(spr_sprintSlash),
	animationFrameCur: 0,
	animationSpd: 2,
	animationSpdCur: 0,
	staminaCost: 25,
	slashHitFunction: function(instI) {
		if (object_get_parent(instI.object_index) == pObj_enemyParent) {
			PhysicsMonomanager.applyKnockback(instI.ifPhysics, 5, _p.slash.direction);
			EffectSubmanager.riseEffect(EFFECT_TYPE.stun, instI, STUN_UNIT*2.5);
			EnemySubmanager.damageEnemy(instI, dmg);
		}
	},
	notifySlashStop: function() {
		// stop();
	},
	start: function() {
		audio_play_sound(snd_chaincutterSprintSlash, 0, false, 2);
		MEMBER_TYPE.chaincutter.stamina -= staminaCost;
		isBeingDone = true;
		_p.movement.canBeDoneStack++;
		_p.slashCombo.canBeDoneStack++;
		animationSpdCur = 0;
		animationFrameCur = 0;
		_p.slash.startDefault(
			2, 
			spr_sprintSlash,
			INPUT_VALUE_COMMAND.joystick2.returnDirection(_p),
			EntityManager.constructInstTargetList(
				[ENTITY_TAG.enemy]
			),
			slashHitFunction
		);
	},
	stop: function() {
		_p.slashCombo.canBeDoneStack--;
		_p.movement.canBeDoneStack--;
		isBeingDone = false;
	},
	step: function() {
		if (isBeingDone) {
			animationSpdCur++;
			if (animationSpdCur >= animationSpd) {
				animationSpdCur = 0;
				animationFrameCur++;
				if (animationFrameCur >= animationFrame) {
					stop();
				}
			}
		}
		if (!isBeingDone && false && canBeDoneStack == 0 && _p.sprint.isBeingDone && _p.isInputPressed(INPUT_BUTTON_COMMAND.primary) &&
			MEMBER_TYPE.chaincutter.stamina >= staminaCost) {
			start();
			_p.sprint.stopNoRecoil();
		}
	},
	draw: function() {
		if (isBeingDone) {
			draw_sprite_ext(
				spr_sprintSlash, animationFrameCur,
				_p.x, _p.y, 1.0, 1.0,
				_p.slash.direction,
				c_white, 1.0
			);
		}
	}
}

chainsawSlash = {
	_p: other,
	isBeingDone: false,
	dmg: 1.75,
	dmgBase: 0.5,
	dmgVar: 1,
	
	staminaCost: 2.75,
	
	slashHitFunction: function(instI) {
		var curRatio = _p.heat.value/_p.heat.valueMax;
		curRatio = 1;
		EnemySubmanager.damageEnemy(instI, dmg);
		_p.heat.receiveHeat(1);
		//EnemySubmanager.stunEnemyTemporary(instI, 30);
	},
	
	cycle: {
		_p: obj_playerChaincutter,
		_cS: other,
		isBeingDone: false,
		amount: 1,
		curIndex: 0,
		durationFrames: 5,
		durationFramesCur: 0,
		start: function() {
			var curTarget = EntityManager.constructInstTargetList(
				[],
				[],
				[HealthIFMonomanager.interfaceMap],
				[]
			);
			_p.slash.startDefault(
				2,
				spr_chaincutterSawSlash,
				INPUT_VALUE_COMMAND.joystick2.returnDirection(_p),
				curTarget,
				_cS.slashHitFunction
			);
			isBeingDone = true;
			curIndex++;
			durationFramesCur = 0;
		},
		reset: function() {
			durationFramesCur = 0;
			curIndex = 0;
		}
	},
	
	animationSprite: spr_chaincutterSawSlash,
	animationSpeed: 2,
	animationSpeedCur: 0,
	animationFrame: 0,
	
	isCharging: false,
	attackChargeFrames: 14,
	chargeFramesCur: 0,
	
	isDissipationWindow: false,
	dissipationWindowFrames: 14,
	dissipationWindowFramesCur: 0,
	
	startCharge: function() {
		isCharging = true;
		_p.canLeaveStack++;
	},
	stopCharge: function() {
		isCharging = false;	
		chargeFramesCur = 0;
		_p.canLeaveStack--;
	},
	
	start: function() {
		isBeingDone = true;
		cycle.reset();
		cycle.start();
		_p.canLeaveStack++;
		_p.isMovingFastStack++;
	},
	step: function() {
		if (isBeingDone) {
			cycle.durationFramesCur++;
			if (cycle.durationFramesCur == cycle.durationFrames) {
				if (cycle.curIndex == cycle.amount) {
					stop();
				}else {
					cycle.start();
				}
			}
			
			animationSpeedCur++;
			if (animationSpeedCur == animationSpeed) {
				animationSpeedCur = 0;
				animationFrame++;
				if (animationFrame == sprite_get_number(animationSprite)) {
					animationFrame = 0;
				}
			}
		}
		
		if (isDissipationWindow) {
			dissipationWindowFramesCur++;
			if (dissipationWindowFramesCur == dissipationWindowFrames) isDissipationWindow = false;
			else {
				if (_p.isInputHeld(INPUT_BUTTON_COMMAND.secondary)) {
					isDissipationWindow = false;
					_p.flameThrow.startCharge();
				}
			}
		}
		
		if (!_p.flameThrow.isCharging && isCharging) {
			chargeFramesCur++;
			if (chargeFramesCur == attackChargeFrames) audio_play_sound(snd_defaultCharge, 0, false, 1.0, 0, 1.0);
			if (_p.isInputHeld(INPUT_BUTTON_COMMAND.secondary)) {
				//if (chargeFrames >= attackChargeFrames) {
					if (!cycle.isBeingDone) {
						if (MEMBER_TYPE.chaincutter.stamina >= staminaCost && chargeFramesCur >= attackChargeFrames) {
							MEMBER_TYPE.chaincutter.stamina -= staminaCost;
							start();
						}
					}
				//}
			}else {
				isDissipationWindow = true;
				dissipationWindowFramesCur = 0;
				// if (chargeFramesCur < attackChargeFrames) _p.flameThrow.start();
				stopCharge();
			}
		}
		
		if (!isCharging && _p.isInputHeld(INPUT_BUTTON_COMMAND.secondary)) {
			startCharge();
		}
	},
	stop: function() {
		isBeingDone = false;
		cycle.isBeingDone = false;
		_p.canLeaveStack--;
		_p.isMovingFastStack--;
		//_p.heat.value = 0;
	},
	draw: function() {
		if (isBeingDone) {
			draw_sprite_ext(
				animationSprite, animationFrame,
				_p.x, _p.y, 1.0, 1.0,
				_p.slash.direction,
				c_white, 1.0
			);
		}
	}
}

chainsawSlash_old = {
	_p: other,
	isBeingDone: false,
	dmgBase: 0.5,
	dmgVar: 1,
	
	slashHitFunction: function(instI) {
		var curRatio = _p.heat.value/_p.heat.valueMax;
		curRatio = 1;
		EnemySubmanager.damageEnemy(instI, dmgBase+curRatio*dmgVar);
		EnemySubmanager.stunEnemyTemporary(instI, 30);
	},
	
	cycle: {
		_p: obj_playerChaincutter,
		_cS: other,
		isBeingDone: false,
		amount: 1,
		curIndex: 0,
		durationFrames: 5,
		durationFramesCur: 0,
		start: function() {
			var curTarget = EntityManager.constructInstTargetList(
				[],
				[],
				[HealthIFMonomanager.interfaceMap],
				[]
			);
			_p.slash.startDefault(
				2,
				spr_chaincutterSawSlash,
				INPUT_VALUE_COMMAND.joystick2.returnDirection(_p),
				curTarget,
				_cS.slashHitFunction
			);
			isBeingDone = true;
			curIndex++;
			durationFramesCur = 0;
		},
		reset: function() {
			durationFramesCur = 0;
			curIndex = 0;
		}
	},
	
	animationSprite: spr_chaincutterSawSlash,
	animationSpeed: 2,
	animationSpeedCur: 0,
	animationFrame: 0,
	
	isCharging: false,
	attackChargeFrames: 10,
	chargeFramesCur: 0,
	startCharge: function() {
		isCharging = true;
		_p.canLeaveStack++;
	},
	stopCharge: function() {
		isCharging = false;	
		chargeFramesCur = 0;
		_p.canLeaveStack--;
	},
	
	start: function() {
		isBeingDone = true;
		cycle.reset();
		cycle.start();
		_p.movement.canBeDoneStack++;
		_p.canLeaveStack++;
	},
	step: function() {
		if (isBeingDone) {
			cycle.durationFramesCur++;
			if (cycle.durationFramesCur == cycle.durationFrames) {
				if (cycle.curIndex == cycle.amount) {
					stop();
				}else {
					cycle.start();
				}
			}
			
			animationSpeedCur++;
			if (animationSpeedCur == animationSpeed) {
				animationSpeedCur = 0;
				animationFrame++;
				if (animationFrame == sprite_get_number(animationSprite)) {
					animationFrame = 0;
				}
			}
		}
		
		if (isCharging) {
			chargeFramesCur++;
			if (chargeFramesCur == attackChargeFrames) audio_play_sound(snd_defaultCharge, 0, false, 1.0, 0, 1.0);
			if (!_p.isInputHeld(INPUT_BUTTON_COMMAND.secondary)) {
				if (MEMBER_TYPE.chaincutter.stamina >= 30 && chargeFramesCur >= attackChargeFrames) {
					MEMBER_TYPE.chaincutter.stamina -= 30;
					start();
				}
				stopCharge();
			}
		}
		
		if (!isCharging && _p.isInputHeld(INPUT_BUTTON_COMMAND.secondary)) {
			startCharge();
		}
	},
	stop: function() {
		isBeingDone = false;
		_p.movement.canBeDoneStack--;
		_p.canLeaveStack--;
		_p.heat.value = 0;
	},
	draw: function() {
		if (isBeingDone) {
			draw_sprite_ext(
				animationSprite, animationFrame,
				_p.x, _p.y, 1.0, 1.0,
				_p.slash.direction,
				c_white, 1.0
			);
		}
	}
}

flameThrow = {
	_p: other,
	
	isCharging: false,
	chargeFrames: 50,
	chargeFramesCur: 0,
	startCharge: function() {
		isCharging = true;
		chargeFramesCur = 0;
	},
	stopCharge: function() {
		isCharging = false;
	},
	
	start: function() {
		audio_play_sound(snd_chaincutterShotgun, 0, false, 1.0, 0, 1.0);
		
		PartyManager.playerIFrames = 14;
		
		var curChargeRatio = min(1, 1-dcos(chargeFramesCur/chargeFrames*90));
		var curRatio = 1.0; //min(1.0, _p.heat.value/_p.heat.valueMax);
		if (_p.heat.isOverheating) {
			curRatio = 1.0;
		}
		
		//curRatio = 1;
		
		var dmgBase = 0.6;
		var dmgVar = -0.3;
		
		var angleDiffBase = 30;
		var angleDiffVar = -27;
		
		var spdBase = 5.0;
		var spdVar = 0.5;
		
		var spdVarBase = 0;
		var spdVarVar = -0;
		
		var lifetimeBase = 30;
		var lifetimeVar = 20;
		
		var distAdd = 3;
		var distAddX = dcos(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p))*distAdd;
		var distAddY = -dsin(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p))*distAdd;
		var totalAngleHalf = angleDiffBase+curChargeRatio*angleDiffVar;
		var totalAngle = totalAngleHalf*2;
		var fireAmount = 8;
		for (var i = 0; i < 1*fireAmount; i++) {
			var newProj = EntityManager.instantiateEntity(
				ENTITY_TYPE.projectile_chaincutterFire,
				_p.x+distAddX, _p.y+distAddY,
				{
					dir: INPUT_VALUE_COMMAND.joystick2.returnDirection(_p)-totalAngleHalf+i*totalAngle/(fireAmount),
					spd: spdBase+curChargeRatio*spdVar+random(spdVarBase+curChargeRatio*spdVarVar),
					lifetime: lifetimeBase+curChargeRatio*lifetimeVar,
					dmg: dmgBase+curChargeRatio*dmgVar,
					stacks: 4-curChargeRatio*2,
					knockback: 5-curChargeRatio*2
				}
			);
		}
		/*if (_p.heat.isOverheating) 
			_p.heat.extinguishOverheat();
		else
			_p.heat.value -= curRatio*_p.heat.valueMax;*/
		
		var curForce = (1-curChargeRatio*0.4)*5;
		PhysicsMonomanager.setHSpeed(_p.ifPhysics, dcos(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p)+180)*curForce);
		PhysicsMonomanager.setVSpeed(_p.ifPhysics, -dsin(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p)+180)*curForce);
		
		_p.sprint.startRecoil();
		if (_p.sprint.isBeingDone) {
			_p.sprint.stopNoRecoil();
		}
	},
	step: function() {
		if (isCharging) {
			chargeFramesCur++;
			if (!_p.isInputHeld(INPUT_BUTTON_COMMAND.secondary)) {
				stopCharge();
				if (_p.memberType.stamina >= 30) {
					_p.memberType.stamina -= 30;
					start();
				}
			}
		}
		
		if (_p.isInputPressed(INPUT_BUTTON_COMMAND.secondary)) {
			startCharge();
		}
	},
	draw: function() {
		if (isCharging) {
			var curChargeRatio = min(1, 1-dcos(chargeFramesCur/chargeFrames*90));
		
			var angleDiffBase = 30;
			var angleDiffVar = -28;
			
			var sizeBase = 100;
			var sizeVar = 62;
			var curSize = sizeBase+curChargeRatio*sizeVar;
			
			draw_set_color(c_orange);
			draw_set_alpha(0.5);
			draw_triangle(
				_p.x, _p.y,
				_p.x+dcos(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p)+angleDiffBase+curChargeRatio*angleDiffVar)*curSize, _p.y-dsin(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p)+angleDiffBase+curChargeRatio*angleDiffVar)*curSize,
				_p.x+dcos(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p))*curSize, _p.y-dsin(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p))*curSize,
				false
			);
			draw_triangle(
				_p.x, _p.y,
				_p.x+dcos(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p))*curSize, _p.y-dsin(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p))*curSize,
				_p.x+dcos(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p)-(angleDiffBase+curChargeRatio*angleDiffVar))*curSize, _p.y-dsin(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p)-(angleDiffBase+curChargeRatio*angleDiffVar))*curSize,
				false
			);
			draw_set_alpha(1.0);
		}
	}
}

fireSlice = {
	_p: other,
	dashDistance: 100,
	dmg: 6,
	isResting: false,
	restFrames: 12,
	restFramesCur: 0,
	start: function(dirI) {
		_p.memberType.stamina -= 30;
		isResting = true;
		restFramesCur = restFrames;
		_p.slashCombo.canBeDoneStack++;
		var hAdd = dcos(dirI)*dashDistance;
		var vAdd = -dsin(dirI)*dashDistance;
		for (var i = 0; i < instance_number(pObj_enemyParent); i++) {
			var curEnemy = instance_find(pObj_enemyParent, i);
			if (collision_line(_p.x, _p.y, _p.x+hAdd, _p.y+vAdd, curEnemy, true, false)) {
				EnemySubmanager.damageEnemy(curEnemy, dmg);
			}
		}
		for (var i = 0; i < 4; i++) {
			instance_create_layer(_p.x+hAdd/5*(i+1), _p.y+vAdd/5*(i+1), "Instances", obj_chaincutterFire, {
				lifetimeCur: 250
			});
		}
		_p.x += hAdd;
		_p.y += vAdd;
	},
	step: function() {
		if (isResting) {
			restFramesCur--;
			if (restFramesCur <= 0) {
				isResting = false;
				_p.slashCombo.canBeDoneStack--;
			}
		}
		
		if (_p.memberType.stamina >= 30 && _p.isInputPressed(INPUT_BUTTON_COMMAND.primary) && _p.dash.clickFramesCur != 0) {
			if (_p.slashCombo.isComboCoolingDown) _p.slashCombo.stopCooldown();
			_p.dash.clickFramesCur = 0;
			audio_play_sound(snd_chaincutterSlice, 0, false, 1.0, 0, 1);
			start(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p));
		}
	}
}

dash = {
	_p: other,
	canBeDoneStack: 0,
	isBeingDone: false,
	durationFrames: 6,
	durationFramesCur: 0,
	spd: 15,
	curDir: undefined,
	
	cooldownFrames: 60,
	cooldownFramesCur: 0,
	
	clickFrames: 3,
	clickFramesCur: 0,
	
	start: function(dirI) {
		PartyManager.playerIFrames = 30;
		PhysicsMonomanager.startFlying(_p);
		isBeingDone = true;
		cooldownFramesCur = cooldownFrames;
		curDir = dirI;
		durationFramesCur = durationFrames;
		PhysicsMonomanager.setHSpeed(_p.ifPhysics, dcos(curDir)*spd);
		PhysicsMonomanager.setVSpeed(_p.ifPhysics, -dsin(curDir)*spd);
	},
	step: function() {
		if (cooldownFramesCur > 0) cooldownFramesCur--;
		
		if (isBeingDone) {
			PhysicsMonomanager.setHSpeed(_p.ifPhysics, dcos(curDir)*spd);
			PhysicsMonomanager.setVSpeed(_p.ifPhysics, -dsin(curDir)*spd);
			durationFramesCur--;
			if (durationFramesCur == 0) {
				isBeingDone = false;
				stop();
			}
		}
		
		if (clickFramesCur > 0) clickFramesCur--;
		if (_p.isInputPressed(INPUT_BUTTON_COMMAND.utility)) clickFramesCur = clickFrames;
		if (_p.isControlled && cooldownFramesCur == 0 && canBeDoneStack == 0 && clickFramesCur == 1) {
			start(_p.lastDirection);
			audio_play_sound(snd_archerLoad, 0, false, 1.0, 0, 1);
		}
	},
	stop: function() {
		isBeingDone = false;
		PhysicsMonomanager.stopFlying(_p);
		PhysicsMonomanager.setHSpeed(_p.ifPhysics, 0);
		PhysicsMonomanager.setVSpeed(_p.ifPhysics, 0);
	}
}

sprint = {
	_p: other,
	canBeDoneStack: 0,
	isBeingDone: false,
	sprintSpd: 4,
	startSpd: 6,
	heatPerFrame: 0.1,
	cooldownFrames: 40,
	cooldownFramesCur: 0,
	isInCooldown: false,
	iFrames: 30,
	start: function() {
		audio_play_sound(snd_archerLoad, 0, false);
		isBeingDone = true;
		_p.slashCombo.canBeDoneStack++;
		PartyManager.playerIFrames = iFrames;
		PhysicsMonomanager.targetMaxSpeedToDirection(_p.ifPhysics, startSpd, startSpd*2, _p.lastDirection);
	},
	stop: function() {
		_p.slashCombo.canBeDoneStack--;
		isBeingDone = false;
		isInCooldown = true;
		cooldownFramesCur = 0;
		// startRecoil();
	},
	stopNoRecoil: function() {
		_p.slashCombo.canBeDoneStack--;
		isBeingDone = false;
	},
	isRecoiling: false,
	recoilFrames: 21,
	recoilFramesCur: 0,
	recoilSound: undefined,
	startRecoil: function() {
		if (isRecoiling) return;
		_p.slashCombo.canBeDoneStack++;
		isRecoiling = true;
		recoilFramesCur = recoilFrames;
		recoilSound = audio_play_sound(snd_chaincutterSkid, 0, false, 0.5, 0, 0.9+random(0.3));
		_p.movement.canBeDoneStack++;
		_p.ifPhysics.friction = 0.15;
	},
	stopRecoil: function() {
		_p.slashCombo.canBeDoneStack--;
		isRecoiling = false;
		_p.movement.canBeDoneStack--;
		audio_stop_sound(recoilSound);
	},
	step: function() {
		if (isRecoiling) {
			recoilFramesCur--;
			if (recoilFramesCur <= 0) {
				stopRecoil();
			}
		}
		if (canBeDoneStack == 0 && !isInCooldown && !isBeingDone && _p.isInputPressed(INPUT_BUTTON_COMMAND.utility)) {
			start();
		}
		if (isBeingDone) {
			_p.heat.receiveHeat(heatPerFrame);
			if (_p.isInputReleased(INPUT_BUTTON_COMMAND.utility))
				stop();
		}
		
		if (isInCooldown) {
			cooldownFramesCur++;
			if (cooldownFramesCur >= cooldownFrames) {
				isInCooldown = false;
			}
		}
	}
}

heat = {
	_p: other,
	valueMax: 15,
	value: 0,
	resetFrames: 400,
	resetFramesCur: 0,
	blinkingFrames: 60,
	isOverheating: false,
	overheatFrames: 80,
	overheatFramesCur: 0,
	overheatBlink: 0,
	startOverheat: function() {
		isOverheating = true;
		overheatFramesCur = 0;
	},
	stopOverheat: function(extinguishedI = false) {
		overheatBlink = 0;
		isOverheating = false;
		value = 0;
		if (!extinguishedI) {
			PartyManager.damagePartyMember(MEMBER_TYPE.chaincutter, 10);
		}
	},
	extinguishOverheat: function() {
		stopOverheat(true);
	},
	receiveHeat: function(valueI) {
		value += valueI;
		resetFramesCur = 0;
		if (value > valueMax) {
			value = valueMax;
			// if (!isOverheating) startOverheat();
		}
	},
	step: function() {
		if (value != 0) {
			//resetFramesCur++;
			if (resetFramesCur == resetFrames) {
				value = 0;
				resetFramesCur = 0;
			}
		}
		
		if (isOverheating) {
			overheatFramesCur++;
			if (overheatFramesCur >= overheatFrames) {
				stopOverheat();
			}
			overheatBlink++;
			overheatBlink %= 3;
		}
	},
	draw: function() {
		if (overheatBlink%4 < 2) {
			draw_set_color(c_orange);
			draw_rectangle(
				_p.x-16,
				_p.y-40,
				_p.x-16+value/valueMax*32 - 1,
				_p.y-36,
				false
			);
		}
		draw_set_alpha(0.3);
		draw_set_color(c_white);
		draw_rectangle(
			_p.x-16,
			_p.y-40,
			_p.x+16 - 1,
			_p.y-36,
			true
		);
		draw_set_alpha(1.0);
	}
}
