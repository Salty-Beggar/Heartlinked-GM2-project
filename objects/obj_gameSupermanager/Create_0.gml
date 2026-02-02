/// @description Insert description here
// You can write your code in this editor

global.getMouseX = function() {
	return camera_get_view_x(CameraSubmanager.gameplayCamera)+window_mouse_get_x()/RESOLUTION_SCALE;
}
global.getMouseY = function() {
	return camera_get_view_y(CameraSubmanager.gameplayCamera)+window_mouse_get_y()/RESOLUTION_SCALE;
}

#region Gameplay manager

#macro GameplayManager global.gameplayManager
	#macro CameraSubmanager global.gameplayManager.cameraSubmanager
		#macro BASE_RESOLUTION_WIDTH 640
		#macro BASE_RESOLUTION_HEIGHT 360
		#macro RESOLUTION_SCALE 2
	#macro PartySubmanager global.gameplayManager.partySubmanager
		#macro MEMBER_TYPE PartySubmanager.memberTypes
		#macro CURRENT_MEMBER_INST PartySubmanager.curMemberInst
	#macro InterfaceSubmanager global.gameplayManager.interfaceSubmanager
		#macro PhysicsMonomanager InterfaceSubmanager.physicsMonomanager
			#macro DEFAULT_FRICTION 0.4
	#macro InputSubmanager global.gameplayManager.inputSubmanager
		enum INPUT_DEVICE {
			keyboard,
			controller
		}
		#macro KEYBOARD_DIRECTION_MATRIX [[135, 90, 45], [180, undefined, 0], [225, 270, 315]]
	#macro EntitySubmanager global.gameplayManager.entitySubmanager
		#macro EnemySubmanager global.gameplayManager.entitySubmanager.enemySubmanager
	#macro ActionObjectSubmanager global.gameplayManager.actionAssetSubmanager
	#macro HUDSubmanager global.gameplayManager.hudSubmanager

global.gameplayManager = {
	createEvent: function() {
		cameraSubmanager.createEvent();
		partySubmanager.createEvent();
		inputSubmanager.createEvent();
		gameplayStartEvent();
	},
	gameplayStartEvent: function() {
		cameraSubmanager.gameplayStartEvent();
	},
	roomStartEvent: function() {
		cameraSubmanager.roomStartEvent();
		partySubmanager.roomStartEvent();
		DEBUG_hordeManager.roomStartEvent();
	},
	stepEvent: function() {
		cameraSubmanager.stepEvent();
		partySubmanager.stepEvent();
		DEBUG_hordeManager.stepEvent();
	},
	drawEndEvent: function() {
		hudSubmanager.drawEndEvent();
	},
	drawGUIEvent: function() {
		hudSubmanager.drawGUIEvent();
	},
	
	#region Submanagers
	
	DEBUG_hordeManager: {
		haveHordesStarted: false,
		haveHordesEnded: false,
		curHorde: 0,
		hordeRemainingEnemies: undefined,
		hordeLayers: undefined,
		hordeGroups: [],
		
		hordeCooldown: 100,
		hordeCooldownCur: 100,
		
		roomStartEvent: function() {
			hordeGroups[0] = [
				layer_get_id("Horde01"),
				layer_get_id("Horde02"),
				layer_get_id("Horde5"),
				layer_get_id("Horde1"),
				layer_get_id("Horde2"),
				layer_get_id("Horde3"),
				layer_get_id("Horde4"),
				layer_get_id("Horde6"),
				layer_get_id("Horde7"),
				layer_get_id("Horde8"),
				layer_get_id("Horde9"),
			];
			hordeGroups[1] = [
				layer_get_id("WaveB_1"),
				layer_get_id("WaveB_2"),
				layer_get_id("WaveB_3"),
				layer_get_id("WaveB_4"),
				layer_get_id("WaveB_5"),
				layer_get_id("WaveB_6"),
				layer_get_id("WaveB_7"),
				layer_get_id("WaveB_8"),
				layer_get_id("WaveB_9"),
				layer_get_id("WaveB_10"),
			];
			hordeGroups[2] = [
				layer_get_id("WaveC_1"),
				layer_get_id("WaveC_2"),
				layer_get_id("WaveC_3"),
				layer_get_id("WaveC_4"),
				layer_get_id("WaveC_5"),
				layer_get_id("WaveC_6"),
				layer_get_id("WaveC_7"),
				layer_get_id("WaveC_8"),
				layer_get_id("WaveC_9"),
				layer_get_id("WaveC_10"),
				layer_get_id("WaveC_11"),
				layer_get_id("WaveC_12"),
				layer_get_id("WaveC_13"),
				layer_get_id("WaveC_14"),
				layer_get_id("WaveC_15"),
				layer_get_id("WaveC_16"),
				layer_get_id("WaveC_17")
			];
			
			for (var i = 0; i < array_length(hordeGroups); i++) {
				for (var j = 0; j < array_length(hordeGroups[i]); j++) {
					var curLayer = hordeGroups[i][j];
					layer_set_visible(curLayer, true);
					instance_deactivate_layer(curLayer);
				}
			}
			
			hordeLayers = hordeGroups[2];
		},
		stepEvent: function() {
			if (!haveHordesEnded && haveHordesStarted) {
				if (array_length(layer_get_all_elements(hordeLayers[curHorde])) == 0) {
					if (curHorde == array_length(hordeLayers)-1) haveHordesEnded = true;
					else {
						hordeCooldownCur--;
						if (hordeCooldownCur == 0) {
							hordeCooldownCur = hordeCooldown;
							advanceHorde();
						}
					}
				}
			}
			
			if (!haveHordesStarted && collision_rectangle(
				CURRENT_MEMBER_INST.bbox_left,
				CURRENT_MEMBER_INST.bbox_top,
				CURRENT_MEMBER_INST.bbox_right,
				CURRENT_MEMBER_INST.bbox_bottom,
				obj_hordeActivation,
				false,
				false
			)) {
				startHorde();
			}
		},
		startHorde: function() {
			instance_destroy(obj_hordeActivation);
			haveHordesStarted = true;
			instance_activate_layer(hordeLayers[curHorde]);
		},
		advanceHorde: function() {
			curHorde++
			instance_activate_layer(hordeLayers[curHorde]);
		}
	},
	
	cameraSubmanager: {
		gameplayCamera: undefined,
		createEvent: function() {
				
		},
		gameplayStartEvent: function() {
			gameplayCamera = camera_create();
			camera_set_view_size(
				gameplayCamera,
				BASE_RESOLUTION_WIDTH,
				BASE_RESOLUTION_HEIGHT
			);
			room_set_camera(rm_forest_room1, 0, gameplayCamera);
			room_set_view_enabled(rm_forest_room1, true);
			room_set_viewport(rm_forest_room1, 0, true, 0, 0, 1, 1);
		},
		roomStartEvent: function() {
			view_camera[0] = gameplayCamera;
		},
		stepEvent: function() {
			
		},
		notifyPlayerMovementFinish: function() {
			var targCameraX = PartySubmanager.curMemberInst.x-BASE_RESOLUTION_WIDTH/2;
			var targCameraY = PartySubmanager.curMemberInst.y-BASE_RESOLUTION_HEIGHT/2;
			
			var screenRatio = BASE_RESOLUTION_HEIGHT/BASE_RESOLUTION_WIDTH;
			var mouseRatio = 0.4;
			targCameraX = (global.getMouseX()-BASE_RESOLUTION_WIDTH/2)*screenRatio*mouseRatio + targCameraX*(1-mouseRatio*screenRatio);
			targCameraY = (global.getMouseY()-BASE_RESOLUTION_HEIGHT/2)*mouseRatio + targCameraY*(1-mouseRatio);
			var newCameraX = camera_get_view_x(gameplayCamera) - 0.08*(camera_get_view_x(gameplayCamera) - targCameraX);
			var newCameraY = camera_get_view_y(gameplayCamera) - 0.08*(camera_get_view_y(gameplayCamera) - targCameraY);
			
			newCameraX = clamp(newCameraX, 0, room_width-BASE_RESOLUTION_WIDTH);
			newCameraY = clamp(newCameraY, 0, room_height-BASE_RESOLUTION_HEIGHT);
			camera_set_view_pos(
				gameplayCamera,
				newCameraX,
				newCameraY
			);
		}
	},
	
	partySubmanager: {
		curParty: [],
		curPartySize: undefined,
		curMember: undefined,
		curMemberIndex: undefined,
		curMemberInst: undefined,
		
		memberTypeAmount: 1,
		memberTypes: undefined,
		
		playerIFrames: 0,
		DEBUG_hitIFrames: 0,
		
		createEvent: function() {
			var constructMemberType = function(objI, hlthI) {
				return {
					obj: objI,
					hlth: hlthI,
					hlthMax: hlthI,
					stamina: 100,
					staminaMax: 100
				}
			}
			memberTypes = {
				chaincutter: constructMemberType(obj_playerChaincutter, 80),
				archer: constructMemberType(obj_playerArcher, 60)
			}
			
			setCurrentParty([MEMBER_TYPE.chaincutter, MEMBER_TYPE.archer]);
			setCurrentMember(0);
		},
		roomStartEvent: function() {
			initialInstantiateCurrentMember();
		},
		stepEvent: function() {
			for (var i = 0; i < curPartySize; i++) {
				curParty[i].stamina += 0.035;
				if (curParty[i].stamina > curParty[i].staminaMax) curParty[i].stamina = curParty[i].staminaMax;
				if (curMemberIndex != i && keyboard_check_pressed(ord(string(i+1)))) {
					setCurrentMember(i);
					swapInstantiateCurrentMember();
				}
			}
			if (playerIFrames > 0) playerIFrames--;
			if (DEBUG_hitIFrames > 0) DEBUG_hitIFrames--;
		},
		
		setCurrentParty: function(partyI) {
			curParty = partyI;
			curPartySize = array_length(partyI);
			if (curMemberIndex >= curPartySize) {
				curMemberIndex = curPartySize-1;
				curMember = curParty[curMemberIndex];
			}
		},
		
		setCurrentMember: function(indexI) {
			curMemberIndex = indexI;
			curMember = curParty[indexI];
		},
		
		initialInstantiateCurrentMember: function() {
			var newMemberInst = instance_create_layer(
				obj_playerSpawner.x, obj_playerSpawner.y,
				"Instances", // OBSERVATION_LAYER001
				curMember.obj
			);
			curMemberInst = newMemberInst;
			instance_destroy(obj_playerSpawner);
		},
		
		swapInstantiateCurrentMember: function() {
			var newMemberInst = instance_create_layer(
				curMemberInst.x, curMemberInst.y,
				"Instances", // OBSERVATION_LAYER001
				curMember.obj
			);
			curMemberInst.isControlled = false;
			curMemberInst = newMemberInst;
		},
		
		damageCurrentMember: function(dmgI) {
			if (playerIFrames > 0) return false;
			audio_play_sound(snd_playerHit, 0, false, 1.0, 0, 1.0);
			curMember.hlth -= dmgI;
			playerIFrames = 60;
			DEBUG_hitIFrames = 60;
			// OBSERVATION_PARTY001: Make members be able to fall down.
			return true;
		},
		
		DEBUG_drawSelfDefault: function(instI) {
			if (DEBUG_hitIFrames % 4 <= 1) draw_sprite_ext(
				instI.sprite_index, 0, instI.x, instI.y,
				1.0, 1.0,
				0, c_white,
				(DEBUG_hitIFrames == 0 && playerIFrames > 0) ? 0.5 : 1.0
			);
		}
	},
	
	interfaceSubmanager: {
		physicsMonomanager: {
			construct: function(instI, frictionI) {
				return {
					instance: instI,
					hSpd: 0,
					vSpd: 0,
					appliesFrictionStack: 0,
					isColliding: false,
					knockbackMultiplier: 1.0,
					friction: frictionI
				}
			},
			applySpeed: function(interfaceI) {
				interfaceI.instance.x += interfaceI.hSpd;
				interfaceI.instance.y += interfaceI.vSpd;
			},
			setHSpeed: function(physicsI, spdI) {
				physicsI.hSpd = spdI;
			},
			setVSpeed: function(physicsI, spdI) {
				physicsI.vSpd = spdI;
			},
			addHSpeed: function(physicsI, spdAddI) {
				physicsI.hSpd += spdAddI;
			},
			addVSpeed: function(physicsI, spdAddI) {
				physicsI.vSpd += spdAddI;
			},
			addSpeedToDirection: function(interfaceI, forceI, dirI) {
				addHSpeed(interfaceI, dcos(dirI)*forceI);
				addVSpeed(interfaceI, -dsin(dirI)*forceI);
			},
			
			applyKnockback: function(interfaceI, forceI, dirI) {
				setHSpeed(interfaceI, interfaceI.knockbackMultiplier*dcos(dirI)*forceI);
				setVSpeed(interfaceI, interfaceI.knockbackMultiplier*-dsin(dirI)*forceI);
			},
	
			targetHSpeed: function(physicsI, targSpdI, spdAddI) {
				if (abs(physicsI.hSpd-targSpdI) <= spdAddI) physicsI.hSpd = targSpdI;
				else physicsI.hSpd += sign(targSpdI-physicsI.hSpd)*spdAddI;
			},
			targetVSpeed: function(physicsI, targSpdI, spdAddI) {
				if (abs(physicsI.vSpd-targSpdI) <= spdAddI) physicsI.vSpd = targSpdI;
				else physicsI.vSpd += sign(targSpdI-physicsI.vSpd)*spdAddI;
			},
			targetNullSpeed: function(physicsI, spdAddI) {
				var curAngle = point_direction(0, 0, physicsI.hSpd, physicsI.vSpd);
				var curSpd = point_distance(0, 0, physicsI.hSpd, physicsI.vSpd);
		
				var curHSub = dcos(curAngle)*spdAddI;
				var curVSub = -dsin(curAngle)*spdAddI;
				if (point_distance(0, 0, physicsI.hSpd, physicsI.vSpd) <= spdAddI) {
					physicsI.hSpd = 0;
					physicsI.vSpd = 0;
				}else {
					physicsI.hSpd -= curHSub;
					physicsI.vSpd -= curVSub;
				}
			},
	
			targetMaxHSpeed: function(physicsI, maxSpdI, spdAddI) {
				if (sign(maxSpdI)*physicsI.hSpd >= abs(maxSpdI)-spdAddI) {
					physicsI.hSpd = maxSpdI;
				}else physicsI.hSpd += sign(maxSpdI)*spdAddI;
			},
			targetMaxVSpeed: function(physicsI, maxSpdI, spdAddI) {
				if (sign(maxSpdI)*physicsI.vSpd >= abs(maxSpdI)-spdAddI) {
					physicsI.vSpd = maxSpdI;
				}else physicsI.vSpd += sign(maxSpdI)*spdAddI;
			},
			targetMaxSpeedToDirection: function(physicsI, maxSpdI, spdAddI, directionI) {
				var curSpd = point_distance(0, 0, physicsI.hSpd, physicsI.vSpd);
				var curAngle = point_direction(0, 0, physicsI.hSpd, physicsI.vSpd);
				
				var curSpdToDir = dcos(curAngle-directionI)*curSpd;
				if (curSpdToDir < maxSpdI) {
					if (curSpdToDir+spdAddI <= maxSpdI) {
						physicsI.hSpd += dcos(directionI)*spdAddI;
						physicsI.vSpd += -dsin(directionI)*spdAddI;
					}else {
						physicsI.hSpd += dcos(directionI)*(maxSpdI-curSpdToDir);
						physicsI.vSpd += -dsin(directionI)*(maxSpdI-curSpdToDir);
					}
				}
			},
			
			// Friction
			applyFriction: function(physicsI) {
				if (physicsI.appliesFrictionStack == 0) targetNullSpeed(physicsI, physicsI.friction);
			},
	
			// Collisions
			applyCollision: function(physicsI) {
				physicsI.isColliding = false;
				with (physicsI.instance) {
					if (place_meeting(x+physicsI.hSpd, y, obj_collision)) {
						physicsI.isColliding = true;
						while (!place_meeting(x+sign(physicsI.hSpd), y, obj_collision)) {
							x += sign(physicsI.hSpd);
						}
						physicsI.hSpd = 0;
					}
			
					if (place_meeting(x, y+physicsI.vSpd, obj_collision)) {
						physicsI.isColliding = true;
						while (!place_meeting(x, y+sign(physicsI.vSpd), obj_collision)) {
							y += sign(physicsI.vSpd);
						}
						physicsI.vSpd = 0;
					}
				}
			},
			
			stepInterface: function(physicsI) {
				if (physicsI.appliesFrictionStack == 0) applyFriction(physicsI);
				applySpeed(physicsI);
			},
			
			// Corrections
			correntDiagonalMovement: function(physicsI) {
				var spdDiff = abs(abs(physicsI.hSpd) - abs(physicsI.vSpd));
				if (spdDiff <= 0.1) {
					if (abs(physicsI.hSpd) < abs(physicsI.vSpd)) physicsI.hSpd = sign(physicsI.hSpd)*abs(physicsI.vSpd);
					else physicsI.vSpd = sign(physicsI.vSpd)*abs(physicsI.hSpd);
					
					if (physicsI.instance.x != physicsI.instance.y) {
						physicsI.instance.x = round(physicsI.instance.x);
						physicsI.instance.y = round(physicsI.instance.y);
					}
				}
			}
		}
	},
	
	entitySubmanager: {
		enemySubmanager: {
			damageEnemy: function(enemyI, dmgI) {
				if (!instance_exists(enemyI)) return;
				audio_play_sound_at(snd_enemyHit, 0, 0, 0, 100, 0, 1, false, 0, 0.3, 0, 0.8+random(0.3));
				enemyI.hlth -= dmgI;
				enemyI.electricityDebuff.notifyDamage(dmgI);
				enemyI.fireDebuff.notifyDamage(dmgI);
				if (!instance_exists(enemyI)) return;
				if (enemyI.hlth <= 0) {
					instance_destroy(enemyI);
				}
			},
			damageEnemyElectric: function(enemyI, dmgI) {
				if (!instance_exists(enemyI)) return;
				audio_play_sound_at(snd_enemyHit, 0, 0, 0, 100, 0, 1, false, 0, 0.3, 0, 1.4+random(0.3));
				enemyI.hlth -= dmgI/10*enemyI.electricityDebuff.curStacks;
				if (enemyI.hlth <= 0) {
					instance_destroy(enemyI);
				}
			},
			damageEnemyFire: function(enemyI, dmgI) {
				if (!instance_exists(enemyI)) return;
				audio_play_sound_at(snd_enemyHit, 0, 0, 0, 100, 0, 1, false, 0, 0.3, 0, 1.4+random(0.3));
				enemyI.hlth -= dmgI;
				if (enemyI.hlth <= 0) {
					instance_destroy(enemyI);
				}
			},
			stunEnemyTemporary: function(enemyI, stunFramesI, ignoreInvincibilityI = false) {
				if (!instance_exists(enemyI) || (enemyI.stun.canBeStunnedStack != 0 && !ignoreInvincibilityI)) return;
				enemyI.notifyStunApply();
				enemyI.stun.framesCur = stunFramesI;
				if (!enemyI.stun.isStunnedTemporary) {
					enemyI.stun.isStunnedStack++;
					enemyI.stun.isStunnedTemporary = true;
					enemyI.notifyStunStart();
				}
			},
			stunEnemy: function(enemyI, ignoreInvincibilityI) {
				if (!instance_exists(enemyI) || (enemyI.stun.canBeStunnedStack != 0 && !ignoreInvincibilityI)) return;
				enemyI.notifyStunApply();
				if (enemyI.stun.isStunnedStack == 0) {
					enemyI.notifyStunStart();
				}
				enemyI.stun.isStunnedStack++;
			},
			removeStunStack: function(enemyI) {
				if (!instance_exists(enemyI)) return;
				enemyI.stun.isStunnedStack--;
				show_debug_message(enemyI.stun.isStunnedStack);
				if (enemyI.stun.isStunnedStack == 0) enemyI.notifyStunEnd();
			},
			applyElectricity: function(enemyI, stacksI) {
				if (!instance_exists(enemyI)) return;
				enemyI.electricityDebuff.curStacks += stacksI;
				enemyI.electricityDebuff.isActive = true;
			},
			applyFire: function(enemyI, stacksI) {
				if (!instance_exists(enemyI)) return;
				enemyI.fireDebuff.curStacks += stacksI;
				enemyI.fireDebuff.isActive = true;
			}
		}
	},
	
	actionAssetSubmanager: {
		slash: {
			construct: function(instI) {
				return {
					_p: instI,
					curSlashInst: undefined,
					isBeingDone: false,
					canBeDoneStack: 0,
					hitFrames: undefined,
					hitFramesCur: undefined,
					hitBox: undefined,
					direction: undefined,
					targetMap: undefined,
					hitFunction: undefined,
					startDefault: function(hitFramesI, hitBoxI, directionI, targetMapI, hitFunctionI) {
						if (canBeDoneStack == 0) {
							isBeingDone = true;
							hitFrames = hitFramesI;
							hitFramesCur = 0;
							hitBox = hitBoxI;
							direction = directionI;
							targetMap = targetMapI;
							hitFunction = hitFunctionI;
							curSlashInst = instance_create_layer(
								_p.x, _p.y,
								"Collision",
								actObj_slash,
								{
									hitBox: hitBoxI,
									direction: directionI,
									image_angle: directionI,
									mask_index: hitBoxI
								}
							);
						}
					},
					stop: function() {
						ActionObjectSubmanager.slash.stop(self);
					}
				}
			},
			step: function(slashI) {
				with (slashI) {
					if (isBeingDone) {
						curSlashInst.x = slashI._p.x;
						curSlashInst.y = slashI._p.y;
						with (curSlashInst) {
							image_angle = direction;
							var curTargetArr = ds_map_keys_to_array(slashI.targetMap);
							for (var i = 0; i < array_length(curTargetArr); i++) {
								if (place_meeting(x, y, curTargetArr[i])) {
									slashI.hitFunction(curTargetArr[i]);
									ds_map_delete(slashI.targetMap, curTargetArr[i]);
								}
							}
						}
						hitFramesCur++;
						if (hitFramesCur == hitFrames) stop();
					}
				}
			},
			stop: function(slashI) {
				with (slashI) {
					isBeingDone = false;
					_p.notifySlashStop(); // OBSERVATION_ACTIONOBJECT002: Differentiate between default stops and interruption stop.
					ds_map_destroy(targetMap);
					instance_destroy(curSlashInst);
				}
			}
		}
	},
	
	inputSubmanager: {
		inputMode: INPUT_DEVICE.keyboard,
		
		createEvent: function() {
			joystick.create();
			joystick2.create();
		},
		
		joystick: {
			_manager: undefined,
			isPressed: false,
			
			create: function() {
				_manager = InputSubmanager;
			},
			
			isBeingPressed: function() {
				return (keyboard_check(ord("D")) - keyboard_check(ord("A")) != 0) || (keyboard_check(ord("S")) - keyboard_check(ord("W")) != 0);
			},
			returnDirection: function() {
				switch (_manager.inputMode) {
					case INPUT_DEVICE.keyboard:
						var hMove = keyboard_check(ord("D")) - keyboard_check(ord("A"));
						var vMove = keyboard_check(ord("S")) - keyboard_check(ord("W"));
						if (hMove == 0 && vMove == 0) show_error("Error in GameplayManager.InputSubmanager: Trying to retrieve angle from joystick despite not being pressed.", true);
						return KEYBOARD_DIRECTION_MATRIX[vMove+1][hMove+1];
				}
			}
		},
		joystick2: {
			_manager: undefined,
			isPressed: false,
			
			create: function() {
				_manager = InputSubmanager;
			},
			
			isBeingPressed: function() {
				return true;
			},
			returnDirection: function(playerInstI = CURRENT_MEMBER_INST) {
				switch (_manager.inputMode) {
					case INPUT_DEVICE.keyboard:
						return point_direction(
							playerInstI.x,
							playerInstI.y,
							global.getMouseX(),
							global.getMouseY()
						);
				}
			}
		}
	},
	
	hudSubmanager: {
		drawEndEvent: function() {
			var DEBUG_drawBar = function(xI, yI, widthI, heightI, colorI, ratioI) {
				draw_set_color(c_black);
				draw_rectangle(
					xI, yI,
					xI+widthI, yI+heightI,
					false
				);
				draw_set_color(colorI);
				draw_rectangle(
					xI, yI,
					xI+ratioI*widthI, yI+heightI,
					false
				);
			}
			
			for (var i = 0; i < instance_number(obj_enemyParent); i++) {
				var curEnemy = instance_find(obj_enemyParent, i);
				DEBUG_drawBar(
					curEnemy.x - 20,
					curEnemy.y - 40,
					40,
					6, c_green, curEnemy.hlth/curEnemy.hlthMax
				);
			}
		},
		drawGUIEvent: function() {
			var DEBUG_drawBar = function(xI, yI, widthI, heightI, colorI, ratioI) {
				draw_set_color(c_black);
				draw_rectangle(
					xI, yI,
					xI+widthI, yI+heightI,
					false
				);
				draw_set_color(colorI);
				draw_rectangle(
					xI, yI,
					xI+ratioI*widthI, yI+heightI,
					false
				);
			}
			
			var DEBUG_partySprites = [ // OBSERVATION_HUD001: The logo sprite for each member should be within the member type's class.
				spr_playerChaincutterLogo,
				spr_playerArcherLogo
			];
			
			draw_set_alpha(0.5);
			draw_set_colour(c_black);
			draw_rectangle(10, 10, 10+68-1, 10+48-1, false);
			draw_set_alpha(1.0);
			draw_sprite_ext(
				DEBUG_partySprites[PartySubmanager.curMemberIndex], 0,
				10, 10,
				2.0, 2.0, 0, c_white, 1.0
			);
			DEBUG_drawBar(90, 10, 150, 15, c_green, PartySubmanager.curMember.hlth/PartySubmanager.curMember.hlthMax);
			DEBUG_drawBar(90, 34, 150, 15, c_orange, PartySubmanager.curMember.stamina/PartySubmanager.curMember.staminaMax);
			
			var curIndex = 0;
			for (var i = 0; i < PartySubmanager.curPartySize; i++) {
				if (i != PartySubmanager.curMemberIndex) {
					var curMemberItem = PartySubmanager.curParty[i];
					var curX = 260+curIndex*120;
				
					draw_sprite(DEBUG_partySprites[i], 0, curX, 10);
					DEBUG_drawBar(curX+36, 10, 54, 8, c_green, curMemberItem.hlth/curMemberItem.hlthMax);
					DEBUG_drawBar(curX+36, 24, 54, 8, c_orange, curMemberItem.stamina/curMemberItem.staminaMax);
					curIndex++;
				}
			}
		}
	}
	
	#endregion
}
GameplayManager.createEvent();

#endregion

window_set_size(BASE_RESOLUTION_WIDTH*RESOLUTION_SCALE, BASE_RESOLUTION_HEIGHT*RESOLUTION_SCALE);
window_center();
gpu_set_tex_filter(false);

randomise();
room_goto(rm_forest_room1);