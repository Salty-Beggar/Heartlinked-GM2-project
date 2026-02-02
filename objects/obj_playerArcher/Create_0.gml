/// @description Insert description here
// You can write your code in this editor

// Inherit the parent event
event_inherited();

initialize(MEMBER_TYPE.archer);

isMovementSlowedDownStack = 0;

shot = {
	_p: other,
	start: function(dirI, spdI, dmgI, colorI, knockbackI, piercesI, isChargedI, isHeavyI) {
		var shootOffset = 6;
		var newArrow = EntityManager.instantiateEntity(ENTITY_TYPE.projectile_archerArrow, _p.x+dcos(dirI)*shootOffset, _p.y-dsin(dirI)*shootOffset, {
			dir: dirI,
			spd: spdI,
			dmg: dmgI,
			image_blend: colorI,
			knockback: knockbackI,
			pierces: piercesI,
			isCharged: isChargedI,
			debuffStacks: 10,
			isHeavy: isHeavyI,
			playerHSpd: _p.ifPhysics.hSpd,
			playerVSpd: _p.ifPhysics.vSpd
		});
	},
	startBolt: function(dirI, spdI, dmgI, colorI, knockbackI, piercesI, isChargedI, ratioI) {
		var newArrow = instance_create_layer(_p.x, _p.y, "Instances", obj_archerBolt, {
			dir: dirI,
			spd: spdI,
			dmg: dmgI,
			image_blend: colorI,
			knockback: knockbackI,
			pierces: piercesI,
			isCharged: isChargedI,
			debuffStacks: 10,
			ratio: ratioI,
			memberHSpd: _p.ifPhysics.hSpd,
			memberVSpd: _p.ifPhysics.vSpd
		});
	}
}

shooting = {
	_p: other,
	canBeDoneStack: 0,
	isCharging: false,
	chargeFramesCur: 0,
	isInCooldown: false,
	cooldownFrames: 40,
	cooldownFramesCur: 0,
	
	recoilFrames: 15,
	recoilFramesCur: 0,
	
	clickFrames: 12,
	clickFramesCur: 0,
	
	shotTypes: [],
	
	isDelaying: false,
	delayFrames: 9,
	delayFramesCur: 0,
	startDelay: function() {
		_p.canLeaveStack++;
		isDelaying = true;
		delayFramesCur = delayFrames;
		audio_play_sound(snd_archerReload, 0, false, 0.3, 0, 1.5);
	},
	stopDelay: function() {
		_p.canLeaveStack--;
		isDelaying = false;
	},
	
	weakShot: {
		dmg: 3,
		spd: 8,
		chargeFrames: undefined,
		color: c_lime,
		recoilFrames: 1,
		knockback: 4,
		//stuns: false,
		//stunFrames: 0,
		pierces: 4,
		costsStamina: false,
		staminaCost: undefined,
		isCharged: false,
		canCharge: false,
		isHeavy: false
	},
	strongShot: {
		dmg: 8,
		spd: 10,
		chargeFrames: 22,
		color: c_orange,
		recoilFrames: 1,
		knockback: 5,
		//stuns: true,
		//stunFrames: 40,
		pierces: 4,
		costsStamina: true,
		staminaCost: 30,
		isCharged: false,
		canCharge: true,
		isHeavy: false
	},
	ballistaShot: {
		dmg: 6,
		spd: 4,
		chargeFrames: 22,
		color: c_white,
		recoilFrames: 1,
		knockback: 3,
		//stuns: true,
		//stunFrames: 40,
		pierces: 2,
		costsStamina: true,
		staminaCost: 30,
		isCharged: false,
		canCharge: true,
		isHeavy: true
	},
	chargedShot: {
		dmg: 3,
		spd: 10,
		chargeFrames: 34,
		color: c_aqua,
		recoilFrames: 1,
		knockback: 3,
		//stuns: true,
		//stunFrames: 40,
		pierces: 4,
		costsStamina: true,
		staminaCost: 40,
		isCharged: true,
		isHeavy: false
		
	},
	
	initialize: function() {
		shotTypes = [strongShot, weakShot];
	},
	
	startCharge: function() {
		isCharging = true;
		_p.canLeaveStack++;
		_p.isMovementSlowedDownStack++;
	},
	stopCharge: function() {
		isCharging = false;
		_p.canLeaveStack--;
		chargeFramesCur = 0;
		_p.isMovementSlowedDownStack--;
	},
	step: function() {
		if (isDelaying) {
			delayFramesCur--;
			var dashForce = 9.4;
			if (_p.isInputPressed(INPUT_BUTTON_COMMAND.primary, BACKSTAGE_COMMANDS.press)) {
				PartyManager.playerIFrames = 20;
				PhysicsMonomanager.setHSpeed(_p.ifPhysics, dcos(_p.lastDirection)*dashForce);
				PhysicsMonomanager.setVSpeed(_p.ifPhysics, -dsin(_p.lastDirection)*dashForce);
				stopDelay();
				if (_p.memberType.stamina >= chargedShot.staminaCost) shoot(chargedShot);
				else audio_play_sound(snd_archerReload, 0, false, 0.3, 0, 0.4+random(0.2));
			}else if (delayFramesCur == 0) {
				PartyManager.playerIFrames = 20;
				PhysicsMonomanager.setHSpeed(_p.ifPhysics, dcos(_p.lastDirection)*dashForce);
				PhysicsMonomanager.setVSpeed(_p.ifPhysics, -dsin(_p.lastDirection)*dashForce);
				stopDelay();
				shoot(strongShot);
			}
		}
		
		if (recoilFramesCur > 0) {
			recoilFramesCur--;
			if (recoilFramesCur == 0) _p.movement.canBeDoneStack--;
		}
		
		if (isInCooldown) {
			cooldownFramesCur--;
			if (cooldownFramesCur == 0) stopCooldown();
		}
		
		if (isCharging) {
			chargeFramesCur++;
			for (var i = 0; i < array_length(shotTypes); i++) {
				var curType = shotTypes[i];
				if (i != array_length(shotTypes)-1 && chargeFramesCur == curType.chargeFrames) {
					audio_play_sound(snd_defaultCharge, 0, false, 1.0, 0, 1.0+(array_length(shotTypes)-i-2)*0.2);
				}
			}
			if (!_p.isInputHeld(INPUT_BUTTON_COMMAND.primary)) { 
				var wasShotSuccesful = doShotAction();
				stopCharge();
				if (wasShotSuccesful) {
					startCooldown();
					_p.movement.canBeDoneStack++;
				}else audio_play_sound(snd_archerReload, 0, false, 0.3, 0, 0.4+random(0.2));
			}
		}
		
		if (clickFramesCur > 0) clickFramesCur--;
		if (!_p.isInputHeld(INPUT_BUTTON_COMMAND.utility) && _p.isInputHeld(INPUT_BUTTON_COMMAND.primary)) {
			clickFramesCur = clickFrames;
		}
		
		if (canBeDoneStack == 0 && !isCharging && clickFramesCur > 0) { 
			startCharge();
		}
	},
	
	doShotAction: function() {
		for (var i = 0; i < array_length(shotTypes); i++) {
			var curType = shotTypes[i];
			if (i == array_length(shotTypes)-1 || chargeFramesCur >= curType.chargeFrames) {
				if (!curType.costsStamina || _p.memberType.stamina >= curType.staminaCost) {
					if (!curType.canCharge) {
						shoot(curType);
					}else {
						if (!_p.hook.isBeingDone) {
							startDelay();
						}else {
							shoot(ballistaShot);
							_p.hook.stop(true);
						}
					}
					return true;
				}else return false;
			}
		}
		return false;
	},
	
	shoot: function(typeI) {
		audio_play_sound(snd_archerReload, 0, false, 0.3, 0, 0.8+random(0.3));
		_p.shot.start(
			INPUT_VALUE_COMMAND.joystick2.returnDirection(_p), typeI.spd, typeI.dmg, typeI.color, typeI.knockback, typeI.pierces, typeI.isCharged,
			typeI.isHeavy
		);
		if (typeI.costsStamina) _p.memberType.stamina -= typeI.staminaCost;
		recoilFramesCur = typeI.recoilFrames;
	},
	
	startCooldown: function() {
		isInCooldown = true;
		cooldownFramesCur = cooldownFrames;
		canBeDoneStack++;
	},
	stopCooldown: function() {
		isInCooldown = false;
		canBeDoneStack--;
	}
}
shooting.initialize();

hook = {
	_p: other,
	isBeingDone: false,
	canBeDoneStack: 0,
	
	isInCooldown: false,
	cooldownFrames: 30,
	cooldownFramesCur: 0,
	
	force: DEFAULT_FRICTION+0.65,
	forceAttack: DEFAULT_FRICTION+0.8,
	forceBase: DEFAULT_FRICTION+0.2,
	forceVar: 0.4,
	curXTarget: undefined,
	curYTarget: undefined,
	
	ropeFrames: 120,
	ropeFramesCur: 120,
	ropeHookCost: 120,
	
	isAttack: false,
	contactDmg: 4,
	enemyDmg: 1,
	contactZapStacks: 0.5,
	
	isCharging: false,
	chargeFrames: 25,
	chargeFramesCur: 0,
	startCharge: function() {
		isCharging = true;
		chargeFramesCur = 0;
		//_p.isMovementSlowedDownStack++;
		_p.shooting.canBeDoneStack++;
		canBeDoneStack++;
	},
	stopCharge: function() {
		isCharging = false;
		//_p.isMovementSlowedDownStack--;
		_p.shooting.canBeDoneStack--;
		canBeDoneStack--;
	},
	
	isHookingEnemy: undefined,
	curEnemyTarg: undefined,
	
	hookSpd: 24,
	hookLifetime: 10,
	stopIFrames: 5,
	
	#region Deprecated
		isSpinning: false,
		curSpinSpd: undefined,
		curSpinAngle: undefined,
		curSpinDist: undefined,
		curSpinX: undefined,
		curSpinY: undefined,
		curSpinDir: undefined,
		startSpin: function(spdI, angleI, distI, dirI) {
			isSpinning = true;
			_p.movement.canBeDoneStack++;
			curSpinSpd = spdI;
			curSpinAngle = angleI;
			curSpinDist = distI;
			curSpinDir = dirI;
			curSpinX = curXTarget;
			curSpinY = curYTarget;
		},
		stopSpin: function() {
			isSpinning = false;
			_p.movement.canBeDoneStack--;
		},
	#endregion
	
	startHook: function(dirI, spdI, dmgI, colorI, knockbackI, lifetimeI, isAttackI = false) {
		if (isAttackI) {
			isAttack = true;
		}
		var newHook = instance_create_layer(_p.x, _p.y, "Instances", obj_archerHook, {
			dir: dirI,
			spd: spdI,
			dmg: dmgI,
			image_blend: colorI,
			knockback: knockbackI,
			lifetime: lifetimeI
		});
		canBeDoneStack++;
	},
	
	start: function(xTargI, yTargI) {
		if (isAttack) {
			attackInstTargetList = EntityManager.constructInstTargetList(
				[],
				[],
				[HealthIFMonomanager.interfaceMap]
			);
		}
		audio_play_sound(snd_sentinelLand, 0, false, 1.0, 0, 1.5);
		PhysicsMonomanager.startFlying(_p);
		isBeingDone = true;
		isHookingEnemy = false;
		_p.movement.canBeDoneStack++;
		canBeDoneStack++;
		curXTarget = xTargI;
		curYTarget = yTargI;
		_p.canLeaveStack++;
		_p.shooting.canBeDoneStack++;
	},
	startEnemy: function(enemyTargI) {
		if (isAttack) {
			attackInstTargetList = EntityManager.constructInstTargetList(
				[],
				[],
				[HealthIFMonomanager.interfaceMap]
			);
			// EffectSubmanager.riseEffect(EFFECT_TYPE.zap, enemyTargI, 1.0*ZAP_UNIT, 400);
		}
		canBeDoneStack++;
		audio_play_sound(snd_sentinelLand, 0, false, 1.0, 0, 1.5);
		isBeingDone = true;
		isHookingEnemy = true;
		curEnemyTarg = enemyTargI;
		_p.canLeaveStack++;
		_p.shooting.canBeDoneStack++;
		// OBSERVATION_EFFECT001: There has to be a way to stun an enemy consistently, for some time.
	},
	step: function() {
		ropeFramesCur++;
		if (ropeFramesCur > ropeFrames) ropeFramesCur = ropeFrames;
		
		if (isBeingDone) {
			PartyManager.playerIFrames = 2;
			if (!isHookingEnemy) {
				
				var curAngle = point_direction(_p.x, _p.y, curXTarget, curYTarget);
				
				if (isAttack) {
					EntityManager.instTargetListForeach(
						attackInstTargetList, function(instI, extraInfoI) {
							with (extraInfoI._p) {
								var _prevMask = mask_index;
								mask_index = spr_archerBarrier;
								image_angle = extraInfoI.curAngle;
								if (place_meeting(x, y, instI) && !EntityManager.instEntityHasTag(instI, ENTITY_TAG.partyMember)) {
									PhysicsMonomanager.applyKnockback(instI.ifPhysics, 5, extraInfoI.curAngle);
									EnemySubmanager.damageEnemy(
										instI, extraInfoI._o.contactDmg,
										{ dir: extraInfoI.curAngle}
									);
									// EffectSubmanager.riseEffect(EFFECT_TYPE.zap, instI, 0.5*ZAP_UNIT, 400);
									EffectSubmanager.riseEffect(EFFECT_TYPE.stun, instI, 2*STUN_UNIT);
									EntityManager.instTargetListRemove(instI);
								}
								mask_index = _prevMask;
								image_angle = 0;
							}
						},
						{
							_o: _p.hook,
							_p,
							curAngle
						}
					);
				}
				
				if (!isSpinning) {
					var curForce = force;
				
					PhysicsMonomanager.addHSpeed(_p.ifPhysics, dcos(curAngle)*curForce);
					PhysicsMonomanager.addVSpeed(_p.ifPhysics, -dsin(curAngle)*curForce);
				}else {
					curSpinAngle += curSpinSpd*spinDir*2;
					_p.x = curXTarget+dcos(curSpinAngle)*curSpinDist;
					_p.y = curYTarget-dsin(curSpinAngle)*curSpinDist;
					PhysicsMonomanager.setHSpeed(_p.ifPhysics, dcos(curSpinAngle+90)*curSpinSpd);
					PhysicsMonomanager.setVSpeed(_p.ifPhysics, -dsin(curSpinAngle+90)*curSpinSpd);
				}
				
				if (
			
					point_distance(_p.x, _p.y, curXTarget, curYTarget) <= point_distance(0, 0, _p.ifPhysics.hSpd, _p.ifPhysics.vSpd)
				) {
					if (isSpinning) stopSpin();
					stop(true);
				}
				
			}
			else {
				
				EffectSubmanager.riseEffect(EFFECT_TYPE.stun, curEnemyTarg, STUN_UNIT*3);
				if (isAttack) {
					EntityManager.instTargetListForeach(
						attackInstTargetList, function(instI, extraInfoI) {
							with (extraInfoI.curEnemyTarg) {
								var _prevMask = mask_index;
								mask_index = spr_archerBarrier;
								image_angle = extraInfoI.curAngle;
								if (place_meeting(x, y, instI) && !EntityManager.instEntityHasTag(instI, ENTITY_TAG.partyMember)) {
									EnemySubmanager.damageEnemy(
										instI, extraInfoI._o.contactDmg
									);
									EnemySubmanager.damageEnemy(
										id, extraInfoI._o.enemyDmg
									);
									// EffectSubmanager.riseEffect(EFFECT_TYPE.zap, instI, 0.5*ZAP_UNIT, 400);
									EntityManager.instTargetListRemove(instI);
								}
								mask_index = _prevMask;
								image_angle = 1.0;
							}
						},
						{
							_o: _p.hook,
							curEnemyTarg,
							curAngle: point_direction(curEnemyTarg.x, curEnemyTarg.y, _p.x, _p.y)
						}
					);
				}
				
				if (!instance_exists(curEnemyTarg)) {
					stop(false);
				}else {
				
					var curAngle = point_direction(curEnemyTarg.x, curEnemyTarg.y, _p.x, _p.y);
					PhysicsMonomanager.addHSpeed(curEnemyTarg.ifPhysics, dcos(curAngle)*force);
					PhysicsMonomanager.addVSpeed(curEnemyTarg.ifPhysics, -dsin(curAngle)*force);
				
					if (
			
						point_distance(_p.x, _p.y, curEnemyTarg.x, curEnemyTarg.y) <= point_distance(0, 0, curEnemyTarg.ifPhysics.hSpd*2, curEnemyTarg.ifPhysics.vSpd*2)
					) {
						curEnemyTarg.x = _p.x;
						curEnemyTarg.y = _p.y;
						stop(true);
					}
				}
			}
			if (isBeingDone && _p.isInputPressed(INPUT_BUTTON_COMMAND.utility)) {
				if (isSpinning) stopSpin();
				stop();
			}
			else if (false && isBeingDone && _p.memberType.stamina >= 30 && _p.isInputPressed(INPUT_BUTTON_COMMAND.primary)) {
				if (isSpinning) stopSpin();
				
				_p.memberType.stamina -= 25;
				_p.shooting.clickFramesCur = 0;
				var ratioMax = 10;
				var curRatio = min(1, point_distance(0, 0, _p.ifPhysics.hSpd, _p.ifPhysics.vSpd)/ratioMax);
				if (isHookingEnemy)
					curRatio = min(1, point_distance(0, 0, curEnemyTarg.ifPhysics.hSpd, curEnemyTarg.ifPhysics.vSpd)/ratioMax);
				
				var speedBase = 2;
				var speedVar = 4;
				
				var dmgBase = 2;
				var dmgVar = 4;
				
				var knockbackBase = 4;
				var knockbackVar = 10;
				
				_p.shot.startBolt(
					INPUT_VALUE_COMMAND.joystick2.returnDirection(_p),
					speedBase+curRatio*speedVar,
					dmgBase+curRatio*dmgVar,
					c_white,
					knockbackBase+curRatio*knockbackVar,
					1,
					false,
					curRatio
				);
				stop(!isHookingEnemy);
				audio_play_sound(snd_archerReload, 0, false, 0.3, 0, 1.8+random(0.2));
				audio_play_sound(snd_archerReload, 0, false, 0.3, 0, 1.0+random(0.2));
			}
		}
		
		if (canBeDoneStack == 0 && !isInCooldown && _p.isControlled && !isCharging && _p.isInputPressed(INPUT_BUTTON_COMMAND.utility)) {
			//start(ScreenManager.getMouseX(), ScreenManager.getMouseY());
			startCharge();
		}
		
		if (isCharging) {
			chargeFramesCur++;
			var curRatio = min(1.0, chargeFramesCur/chargeFrames);
			curRatio = min(curRatio, ropeFramesCur/ropeHookCost);
			var linearRatio = curRatio;
			//curRatio = dsin(curRatio*90);
			
			var curDir = INPUT_VALUE_COMMAND.joystick2.returnDirection(_p);
			var maxRatio = min(1.0, ropeFramesCur/ropeHookCost);
			var curRatio = min(curRatio, maxRatio);
			if (!_p.isInputHeld(INPUT_BUTTON_COMMAND.utility)) {
				//startHook(INPUT_VALUE_COMMAND.joystick2.returnDirection(_p), hookSpd, 0, c_white, 0, curRatio*hookLifetime);
				var startedEnemy = false;
				var xPos = _p.x+dcos(curDir)*curRatio*hookLifetime*hookSpd;
				var yPos = _p.y-dsin(curDir)*curRatio*hookLifetime*hookSpd;
				while (collision_line(_p.x, _p.y, xPos, yPos, obj_collision, true, false)) {
					curRatio -= 0.05;
					var xPos = _p.x+dcos(curDir)*curRatio*hookLifetime*hookSpd;
					var yPos = _p.y-dsin(curDir)*curRatio*hookLifetime*hookSpd;
				}
				for (var i = 0; i < instance_number(pObj_enemyParent); i++) {
					var curEnemy = instance_find(pObj_enemyParent, i);
					if (point_distance(xPos, yPos, curEnemy.x, curEnemy.y) < 16) {
						startEnemy(curEnemy);
						startedEnemy = true;
						break;
					}
				}
				if (!startedEnemy) start(xPos, yPos);
				stopCharge();
				ropeFramesCur -= linearRatio*ropeHookCost;
				isAttack = false;
			}else if (_p.memberType.stamina >= 25 && _p.isInputPressed(INPUT_BUTTON_COMMAND.primary)) {
				_p.memberType.stamina -= 25;
				isAttack = true;
				var startedEnemy = false;
				var xPos = _p.x+dcos(curDir)*curRatio*hookLifetime*hookSpd;
				var yPos = _p.y-dsin(curDir)*curRatio*hookLifetime*hookSpd;
				while (collision_line(_p.x, _p.y, xPos, yPos, obj_collision, true, false)) {
					curRatio -= 0.05;
					var xPos = _p.x+dcos(curDir)*curRatio*hookLifetime*hookSpd;
					var yPos = _p.y-dsin(curDir)*curRatio*hookLifetime*hookSpd;
				}
				for (var i = 0; i < instance_number(pObj_enemyParent); i++) {
					var curEnemy = instance_find(pObj_enemyParent, i);
					if (point_distance(xPos, yPos, curEnemy.x, curEnemy.y) < 16) {
						startEnemy(curEnemy);
						startedEnemy = true;
						break;
					}
				}
				if (!startedEnemy) start(xPos, yPos);
				stopCharge();
				ropeFramesCur -= linearRatio*ropeHookCost;
			}
		}
		
		if (isInCooldown) {
			cooldownFramesCur--;
			if (cooldownFramesCur <= 0) {
				isInCooldown = false;
			}
		}
	},
	stop: function(immediateStopI) {
		if (isAttack) {
			EntityManager.cleanupInstTargetList(attackInstTargetList);
		}
		isBeingDone = false;
		PhysicsMonomanager.stopFlying(_p);
		audio_play_sound(snd_archerLoad, 0, false, 1.0, 0, 1.0);
		if (!isHookingEnemy) _p.movement.canBeDoneStack--;
		else {
			// OBSERVATION_EFFECT001: There has to be a way to stun an enemy consistently, for some time.
			//EnemySubmanager.removeStunStack(curEnemyTarg);
		}
		_p.canLeaveStack--;
		PartyManager.playerIFrames += stopIFrames;
		if (immediateStopI) {
			if (!isHookingEnemy) {
				PhysicsMonomanager.setHSpeed(_p.ifPhysics, 0);
				PhysicsMonomanager.setVSpeed(_p.ifPhysics, 0);
			}else {
				PhysicsMonomanager.setHSpeed(curEnemyTarg.ifPhysics, curEnemyTarg.ifPhysics.hSpd*0.3);
				PhysicsMonomanager.setVSpeed(curEnemyTarg.ifPhysics, curEnemyTarg.ifPhysics.vSpd*0.3);
			}
		}else {
			if (!isHookingEnemy) {
				PhysicsMonomanager.setHSpeed(_p.ifPhysics, _p.ifPhysics.hSpd*0.75);
				PhysicsMonomanager.setVSpeed(_p.ifPhysics, _p.ifPhysics.vSpd*0.75);
			}
		}
		_p.shooting.canBeDoneStack--;
		isInCooldown = true;
		cooldownFramesCur = cooldownFrames;
		canBeDoneStack--;
	},
	draw: function() {
		var curRatio = min(1.0, chargeFramesCur/chargeFrames);
		var maxRatio = min(1.0, ropeFramesCur/ropeHookCost);
		curRatio = min(curRatio, maxRatio);
		var linearRatio = curRatio;
		//curRatio = dsin(curRatio*90);
		if (isCharging) {
			var curDir = INPUT_VALUE_COMMAND.joystick2.returnDirection(_p);
			draw_set_color(c_lime);
			draw_line_width(_p.x, _p.y, _p.x+dcos(curDir)*curRatio*hookLifetime*hookSpd, _p.y-dsin(curDir)*curRatio*hookLifetime*hookSpd, 1);
			draw_circle(_p.x+dcos(curDir)*curRatio*hookLifetime*hookSpd, _p.y-dsin(curDir)*curRatio*hookLifetime*hookSpd, 3, false);
			draw_circle(_p.x+dcos(curDir)*hookLifetime*hookSpd, _p.y-dsin(curDir)*hookLifetime*hookSpd, 3, false);
		}
		
		if (isBeingDone) {
			if (!isHookingEnemy) {
				draw_sprite(spr_archerHookHooked, 0, curXTarget, curYTarget);
				if (isAttack) {
					var curAngle = point_direction(_p.x, _p.y, curXTarget, curYTarget);
					draw_sprite_ext(spr_archerBarrier, 0, _p.x, _p.y, 1.0, 1.0, curAngle, c_white, 1.0);
				}
			}else {
				draw_sprite(spr_archerHookHooked, 0, curEnemyTarg.x, curEnemyTarg.y);
				if (isAttack) {
					var curAngle = point_direction(curEnemyTarg.x, curEnemyTarg.y, _p.x, _p.y);
					draw_sprite_ext(spr_archerBarrier, 0, curEnemyTarg.x, curEnemyTarg.y, 1.0, 1.0, curAngle, c_white, 1.0);
				}
			}
		}
		
		var fullRopeRatio = ropeFramesCur/ropeFrames;
		var curRopeRatio = ropeFramesCur/ropeFrames;
		if (isCharging) {
			var curHookCost = linearRatio*ropeHookCost;
			if (ropeFramesCur - curHookCost < 0) curHookCost = 0;
			curRopeRatio = (ropeFramesCur-curHookCost)/ropeFrames;
			/*draw_set_color(c_red);
			draw_rectangle(
				_p.x+16-curHookCost/ropeFrames*32,
				_p.y-40,
				_p.x-16+fullRopeRatio*32 - 1,
				_p.y-36,
				false
			);*/
		}else {
			draw_set_alpha(0.5);
		}
		draw_set_color(c_lime);
		draw_rectangle(
			_p.x-16,
			_p.y-40,
			_p.x-16+curRopeRatio*32 - 1,
			_p.y-36,
			false
		);
		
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

wireTrap = {
	_p: other,
	isBeingDone: false,
	canBeDoneStack: 0,
	start: function(xI, yI) {
		var newWire = instance_create_layer(0, 0, "Instances", obj_archerWire);
		newWire.addNode(xI, yI);
		newWire.addNode(_p.x, _p.y);
	},
}
