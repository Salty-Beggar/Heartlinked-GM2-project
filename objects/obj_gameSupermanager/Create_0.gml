/// @description Insert description here
// You can write your code in this editor

#macro GameSupermanager obj_gameSupermanager

#region Screen manager

#macro ScreenManager global.screenManager
	#macro BASE_RESOLUTION_WIDTH 640
	#macro BASE_RESOLUTION_HEIGHT 360
	#macro RESOLUTION_SCALE 2
global.screenManager = {
	getMouseX: function() {
		return camera_get_view_x(CameraManager.gameplayCamera)+window_mouse_get_x()/RESOLUTION_SCALE;
	},
	getMouseY: function() {
		return camera_get_view_y(CameraManager.gameplayCamera)+window_mouse_get_y()/RESOLUTION_SCALE;
	},
	initialize: function() {
		window_set_size(BASE_RESOLUTION_WIDTH*RESOLUTION_SCALE, BASE_RESOLUTION_HEIGHT*RESOLUTION_SCALE);
		window_center();
		gpu_set_tex_filter(false);
	}
}
ScreenManager.initialize();

#endregion

#region Debug manager

#macro DebugSupermanager global.debugSupermanager
	#macro DEBUG_STATE DebugSupermanager.debugState
	#macro GUILogManager DebugSupermanager.guiLogManager

global.debugSupermanager = {
	debugState: true,
	stepEvent: function() {
		guiLogManager.stepEvent();
	},
	drawGUIEndEvent: function() {
		guiLogManager.drawGUIEndEvent();
	},
	
	guiLogManager: {
		logQueueArr: [],
		stepEvent: function() {
			for (var i = 0; i < array_length(logQueueArr); i++) {
				var curLog = logQueueArr[i];
				curLog.lifetime--;
				if (curLog.lifetime <= 0) array_delete(logQueueArr, i, 1);
			}
		},
		drawGUIEndEvent: function() {
			for (var i = 0; i < array_length(logQueueArr); i++) {
				var curLog = logQueueArr[i];
				var curY = 10+30*i;
				var curStr = curLog.string;
				draw_set_color(c_black);
				draw_rectangle(10, curY, 10+string_width(curStr), curY+string_height(curStr), false);
				draw_set_color(c_white);
				draw_text(10, curY, curStr);
			}
		},
		
		addLog: function(textI) {
			array_push(logQueueArr, constructLog(240, textI));
		},
		constructLog: function(lifetimeI, stringI) {
			return {
				lifetime: lifetimeI,
				string: stringI
			};
		}
	}
}

#endregion

#region Input manager

#macro InputManager global.inputManager
	#macro KEYBOARD_DIRECTION_MATRIX [[135, 90, 45], [180, undefined, 0], [225, 270, 315]]
	#macro FOCUSED_GAMEPAD InputManager.activeGamepad
	enum INPUT_DEVICE {
		keyboard,
		gamepad
	}
	enum INPUT_BUTTON_COMMAND {
		up, down, left, right, // for keyboard's joystick input value command
		primary,
		secondary,
		utility,
		interact,
		memberChange,
		backstageTrigger
	}
	#macro INPUT_VALUE_COMMAND InputManager.inputValueCommands

global.inputManager = {
	inputMode: INPUT_DEVICE.keyboard,
	
	beginStepEvent: function() {
		if (inputMode != INPUT_DEVICE.keyboard && keyboard_check_pressed(vk_anykey)) {
			inputMode = INPUT_DEVICE.keyboard;
			GUILogManager.addLog("Keyboard has been set as input mode");
		}
		
		/*for (var i = 0; i < array_length(gamepadArr); i++) {
			var curGamepad = gamepadArr[i];
			if (gamepad_button_check_pressed(curGamepad, gp_select)) {
				focusGamepad(curGamepad);
				if (inputMode != INPUT_DEVICE.gamepad) {
					inputMode = INPUT_DEVICE.gamepad;
					GUILogManager.addLog("Gamepad has been set as input mode");
				}
			}
		}*/
	},
	
	#region Gamepad connection management
	/*isGamepadConnected: false,
	gamepadArr: [],
	activeGamepad: undefined,
	asyncGamepadDiscoveredEvent: function(padIndexI) {
		if (activeGamepad == undefined) focusGamepad(padIndexI);
		connectGamepad(padIndexI);
		GUILogManager.addLog("Gamepad "+string(padIndexI)+" connected");
	},
	asyncGamepadLostEvent: function(padIndexI) {
		var curGamepad = padIndexI;
		disconnectGamepad(curGamepad);
		GUILogManager.addLog("Gamepad "+string(padIndexI)+" disconnected");
	},
	connectGamepad: function(gamepadI) {
		if (array_length(gamepadArr) == 0) isGamepadConnected = true;
		gamepad_set_axis_deadzone(gamepadI, 0.2);
		array_push(gamepadArr, gamepadI);
	},
	disconnectGamepad: function(gamepadI) { // OBSERVATION_INPUT002: Make gamepad disconnection event.
		var _index = array_get_index(gamepadArr, gamepadI);
		array_delete(gamepadArr, _index, 1);
		if (array_length(gamepadArr) == 0) isGamepadConnected = false;
		if (isGamepadConnected && activeGamepad == gamepadI) focusGamepad(0);
	},
	focusGamepad: function(gamepadI) {
		activeGamepad = gamepadI;
		GUILogManager.addLog("Gamepad "+string(gamepadI)+" focused");
	},*/
	#endregion
	
	#region Input types
	
	inputButtonCommands: array_create(20),
	inputValueCommands: {
		joystick1: undefined,
		joystick2: undefined
	},
	initializeInputCommands: function() {
		
		#region Button commands
		
		var constructInputButtonCommand = function(keyboardTriggerI, mouseTriggerI, gamepadTriggerI) {
			return {
				keyboardTrigger: keyboardTriggerI,
				mouseTrigger: mouseTriggerI,
				gamepadTrigger: gamepadTriggerI
			}
		}
		
		// OBSERVATION_INPUT003: Add controller button triggers.
		inputButtonCommands[INPUT_BUTTON_COMMAND.down] = constructInputButtonCommand(
			ord("S"), undefined, undefined
		);
		inputButtonCommands[INPUT_BUTTON_COMMAND.up] = constructInputButtonCommand(
			ord("W"), undefined, undefined
		);
		inputButtonCommands[INPUT_BUTTON_COMMAND.left] = constructInputButtonCommand(
			ord("A"), undefined, undefined
		);
		inputButtonCommands[INPUT_BUTTON_COMMAND.right] = constructInputButtonCommand(
			ord("D"), undefined, undefined
		);
		inputButtonCommands[INPUT_BUTTON_COMMAND.primary] = constructInputButtonCommand(
			undefined, mb_left, undefined
		);
		inputButtonCommands[INPUT_BUTTON_COMMAND.secondary] = constructInputButtonCommand(
			undefined, mb_right, undefined
		);
		inputButtonCommands[INPUT_BUTTON_COMMAND.utility] = constructInputButtonCommand(
			vk_shift, undefined, undefined
		);
		inputButtonCommands[INPUT_BUTTON_COMMAND.interact] = constructInputButtonCommand(
			ord("E"), undefined, undefined
		);
		inputButtonCommands[INPUT_BUTTON_COMMAND.memberChange] = constructInputButtonCommand(
			vk_space, undefined, undefined
		);
		inputButtonCommands[INPUT_BUTTON_COMMAND.backstageTrigger] = constructInputButtonCommand(
			ord("Q"), undefined, undefined
		);
		
		#endregion
		
		#region Value commands
		
		inputValueCommands.joystick1 = {
			isBeingPressed: function() {
				return 
					(InputManager.isButtonTriggerHeld(INPUT_BUTTON_COMMAND.right) - InputManager.isButtonTriggerHeld(INPUT_BUTTON_COMMAND.left)) != 0 ||
					(InputManager.isButtonTriggerHeld(INPUT_BUTTON_COMMAND.down) - InputManager.isButtonTriggerHeld(INPUT_BUTTON_COMMAND.up)) != 0;
			},
			returnDirection: function() {
				var hMove = InputManager.isButtonTriggerHeld(INPUT_BUTTON_COMMAND.right) - InputManager.isButtonTriggerHeld(INPUT_BUTTON_COMMAND.left);
				var vMove = InputManager.isButtonTriggerHeld(INPUT_BUTTON_COMMAND.down) - InputManager.isButtonTriggerHeld(INPUT_BUTTON_COMMAND.up);
				return KEYBOARD_DIRECTION_MATRIX[vMove+1][hMove+1];
			}
		}
		inputValueCommands.joystick2 = {
			isPressed: function() {
				return true;
			},
			returnDirection: function(playerInstI) {
				return point_direction(
					playerInstI.x,
					playerInstI.y,
					ScreenManager.getMouseX(),
					ScreenManager.getMouseY()
				);
			}
		}
		
		#endregion
		
	},
	isButtonTriggerHeld: function(inputTriggerI) {
		var curButtonTrigger = inputButtonCommands[inputTriggerI];
		switch (inputMode) {
			case INPUT_DEVICE.keyboard:
				return
					(curButtonTrigger.keyboardTrigger != undefined)
					? keyboard_check(curButtonTrigger.keyboardTrigger)
					: mouse_check_button(curButtonTrigger.mouseTrigger);
			case INPUT_DEVICE.gamepad:
				return gamepad_button_check(activeGamepad, curButtonTrigger.gamepadTrigger);
		}
	},
	isButtonTriggerPressed: function(inputTriggerI) {
		var curButtonTrigger = inputButtonCommands[inputTriggerI];
		switch (inputMode) {
			case INPUT_DEVICE.keyboard:
				return
					(curButtonTrigger.keyboardTrigger != undefined)
					? keyboard_check_pressed(curButtonTrigger.keyboardTrigger)
					: mouse_check_button_pressed(curButtonTrigger.mouseTrigger);
			case INPUT_DEVICE.gamepad:
				return gamepad_button_check_pressed(activeGamepad, curButtonTrigger.gamepadTrigger);
		}
	},
	isButtonTriggerReleased: function(inputTriggerI) {
		var curButtonTrigger = inputButtonCommands[inputTriggerI];
		switch (inputMode) {
			case INPUT_DEVICE.keyboard:
				return
					(curButtonTrigger.keyboardTrigger != undefined)
					? keyboard_check_released(curButtonTrigger.keyboardTrigger)
					: mouse_check_button_released(curButtonTrigger.mouseTrigger);
			case INPUT_DEVICE.gamepad:
				return gamepad_button_check_released(activeGamepad, curButtonTrigger.gamepadTrigger);
		}
	}
	
	#endregion
	
}
InputManager.initializeInputCommands();

#endregion

#region Gameplay supermanager

#macro GameplaySupermanager global.gameplayManager
	#macro QuarterManager global.gameplayManager.quarterManager
		enum QUARTER_LAYER {
			background,
			instances,
			collision
		}
		#macro CURRENT_QUARTER QuarterManager.getCurrentQuarter()
		#macro CURRENT_QBLUEPRINT CURRENT_QUARTER.blueprint
		#macro QuarterConstructionSubmanager global.gameplayManager.quarterManager.quarterConstructionSubmanager
			#macro _QCSubmanager QuarterConstructionSubmanager
			#macro TARGET_QUARTER _QCSubmanager.targetQuarter
			#macro TARGET_QBLUEPRINT _QCSubmanager.targetQuarterBlueprint
			#macro SCAN_EVENT_AMOUNT 4
			//#macro B_REF QuarterConstructionSubmanager.constructBlueprintRef
			#macro B_REF_REQUEST QuarterConstructionSubmanager.blueprintReferencing.requestBlueprintRefConversion
	#macro CameraManager global.gameplayManager.cameraManager
	#macro PartyManager global.gameplayManager.partyManager
		#macro MEMBER_TYPE PartyManager.memberTypes
		#macro TAGGED_MEMBER_INST PartyManager.taggedMemberInst
	#macro InterfaceManager global.gameplayManager.interfaceManager
		#macro INTERFACE_AMOUNT 2
		#macro INTERFACE_ARR InterfaceManager.interfaceArr
		#macro HealthIFMonomanager InterfaceManager.healthInterfaceMonomanager
			#macro HealthInterface HealthIFMonomanager
		#macro PhysicsMonomanager InterfaceManager.physicsMonomanager
			#macro DEFAULT_FRICTION 0.4
	#macro EntityManager global.gameplayManager.entityManager
		#macro ENTITY_TYPE EntityManager.entityTypes
		enum ENTITY_TAG {
			enemy,
			prop,
			partyMember,
			projectile
		}
		#macro EffectSubmanager global.gameplayManager.entityManager.effectSubmanager
			#macro EFFECT_TYPE_AMOUNT 4
			enum EFFECT_TYPE {
				stun,
				burn,
				zap,
				radiant,
				freeze,
				poison,
				heartbreaking,
				heartstopping
			}
			// STUN
				#macro STUN_UNIT 80
			// BURN
				#macro DMG_GRADUAL 0.35
				#macro DMG_HIT 0.5
			// ZAP
				#macro ZAP_UNIT 10
		#macro EnemySubmanager global.gameplayManager.entityManager.enemySubmanager
			enum ENEMY_MODIFIER {
				none,
				radiant
			}
			#macro HordeSubmanager EnemySubmanager.hordeSubmanager
				#macro HORDE_MAX_WAVEAMOUNT 99
				#macro HORDE_LAYER_NAME_0 "HORDE_"
				#macro HORDE_LAYER_NAME_1 "_"
				#macro HORDE_LAYER_HORDEID_DIGITS 2
				#macro HORDE_LAYER_WAVEID_DIGITS 2
	#macro ActionObjectManager global.gameplayManager.actionAssetSubmanager
		// Rail
			#macro DEFAULT_RAIL_CHUNK_SIZE 64
	#macro HUDManager global.gameplayManager.hudManager
	#macro CollisionManager global.gameplayManager.collisionManager
	#macro EventManager global.gameplayManager.eventManager
		#macro EVENT_DETECTOR_TYPE EventManager.detectorTypes
		#macro EVENT_ACTION_TYPE EventManager.actionTypes

global.gameplayManager = {
	isInGameplay: false,
	createEvent: function() {
		cameraManager.createEvent();
		entityManager.createEvent();
		partyManager.createEvent();
		quarterManager.createEvent();
		eventManager.createEvent();
		interfaceManager.createEvent();
	},
	gameplayStartEvent: function() {
		entityManager.gameplayStartEvent();
		cameraManager.gameplayStartEvent();
		partyManager.gameplayStartEvent();
	},
	roomStartEvent: function() {
		if (isInGameplay) {
			quarterStartEvent();
		}else if (QuarterConstructionSubmanager.isConstructing) {
			hologramRoomStartEvent();
		}
	},
	roomEndEvent: function() {
		if (isInGameplay) {
			quarterEndEvent();
		}else if (QuarterConstructionSubmanager.isConstructing) {
			hologramRoomEndEvent();
		}
	},
	hologramRoomStartEvent: function() {
		QuarterConstructionSubmanager.hologramRoomStartEvent();
	},
	hologramRoomEndEvent: function() {
		
	},
	quarterStartEvent: function() {
		if (!isInGameplay) return;
		quarterManager.quarterStartEvent();
		partyManager.quarterStartEvent();
		cameraManager.quarterStartEvent();
	},
	quarterEndEvent: function() {
		if (!isInGameplay) return;
		partyManager.quarterEndEvent();
	},
	stepEvent: function() {
		if (!isInGameplay) return;
		cameraManager.stepEvent();
		partyManager.stepEvent();
		eventManager.stepEvent();
	},
	preDrawEvent: function() {
		if (!isInGameplay) return;
		entityManager.preDrawEvent();
	},
	drawEndEvent: function() {
		if (!isInGameplay) return;
		hudManager.drawEndEvent();
	},
	drawGUIEvent: function() {
		if (!isInGameplay) return;
		hudManager.drawGUIEvent();
	},
	
	instanceCreateLayer: function(xI, yI, layerI, objI, structI) {
		return instance_create_layer(xI, yI, QuarterManager.layers[layerI], objI, structI);
	},
	instanceCreateDepth: function(xI, yI, depthI, objI, structI) {
		return instance_create_depth(xI, yI, depthI, objI, structI);
	},
	
	_DEBUG_startGame: function() {
		isInGameplay = true;
		gameplayStartEvent();
		QuarterManager.goToQuarter(
			QuarterManager._DEBUG_initialQuarter,
			QuarterManager.constructTransitionInfo(
				true
			)
		);
	},
	
	#region Submanagers
	
	quarterManager: {
		quarterArr: array_create(20),
		curQuarterID: undefined,
		_DEBUG_initialQuarter: undefined,
		_DEBUG_initialPlayerX: undefined,
		_DEBUG_initialPlayerY: undefined,
		quarterRoom: room_add(),
		curTransitionInfo: undefined,
		layers: [],
		
		createEvent: function () {
			initializeQuarters();
		},
		quarterStartEvent: function() {
			var backgroundLayer = layer_create(16000, "Background");
			backgroundLayer = layer_background_create(backgroundLayer, spr_debugBackgroudn);
			layer_background_sprite(backgroundLayer, spr_debugBackgroudn);
			layer_background_htiled(backgroundLayer, true);
			layer_background_vtiled(backgroundLayer, true);
			layers[QUARTER_LAYER.background] = backgroundLayer;
			var instancesLayer = layer_create(0, "Instances");
			layers[QUARTER_LAYER.instances] = instancesLayer;
			
			executeQuarterBlueprint(curQuarterID, curTransitionInfo);
		},
		_DEBUG_constructEmptyBlueprint: function() {
			return {
				roomWidth: undefined,
				roomHeight: undefined
			};
		},
		initializeQuarters: function() {
			var addQuarter = function(idI, nameI) {
				var newQuarter = {
					name: nameI,
					id: idI,
					blueprint: _DEBUG_constructEmptyBlueprint()
				};
				
				if (idI >= array_length(quarterArr)) 
					show_error("There is not enough array size for all quarters!", true);
					
				quarterArr[idI] = newQuarter;
			}
			enum QUARTER_ID {
				forest_quarter01,
				forest_quarter02,
				forest_quarter03
			}
			
			addQuarter(QUARTER_ID.forest_quarter01, "Forest 01");
			QuarterConstructionSubmanager.requestQuarterConstruction(
				QUARTER_ID.forest_quarter01,
				[hlgRm_forestQuarter01]
			);
			
			addQuarter(QUARTER_ID.forest_quarter02, "Forest 02");
			QuarterConstructionSubmanager.requestQuarterConstruction(
				QUARTER_ID.forest_quarter02,
				[hlgRm_forestQuarter02]
			);
			
			addQuarter(QUARTER_ID.forest_quarter03, "Forest 03");
			QuarterConstructionSubmanager.requestQuarterConstruction(
				QUARTER_ID.forest_quarter03,
				[hlgRm_forestQuarter03]
			);
		},
		getQuarter: function(idI) {
			return quarterArr[idI];
		},
		getCurrentQuarter: function() {
			return getQuarter(curQuarterID);
		},
		goToQuarter: function(idI, transitionExtraInfoI) {
			curQuarterID = idI;
			var curQuarter = getQuarter(idI);
			preExecuteQuarterBlueprint(idI, transitionExtraInfoI);
			room_goto(quarterRoom);
			curTransitionInfo = transitionExtraInfoI;
		},
		preExecuteQuarterBlueprint: function(quarterIDI, transitionExtraInfoI) {
			var curQuarter = getQuarter(quarterIDI);
			room_set_width(quarterRoom, curQuarter.blueprint.roomWidth);
			room_set_height(quarterRoom, curQuarter.blueprint.roomHeight);
		},
		executeQuarterBlueprint: function(quarterIDI, transitionExtraInfoI) {
			var curQuarter = getQuarter(quarterIDI);
			PartyManager.executeQuarterBlueprint(quarterIDI, transitionExtraInfoI);
			CollisionManager.executeQuarterBlueprint(quarterIDI, transitionExtraInfoI);
			EntityManager.executeQuarterBlueprint(quarterIDI, transitionExtraInfoI);
			CameraManager.executeQuarterBlueprint(quarterIDI, transitionExtraInfoI);
		},
		// OBSERVATION_QUARTER002: The quarter transition info should be separated in modules so that it isn't always full of information.
		constructTransitionInfo: function(isFirstRoomI, spawnXI = undefined, spawnYI = undefined) {
			return {
				isFirstRoom: isFirstRoomI,
				spawnX: spawnXI,
				spawnY: spawnYI
			};
		},
		
		getLayer: function(layerIndexI) {
			return layers[layerIndexI];
		},
		
		quarterConstructionSubmanager: {
			isConstructing: false,
			quarterConstructionRequests: [],
			requestQuarterConstruction: function(quarterIDI, hologramRoomArrI) {
				array_push(quarterConstructionRequests, [quarterIDI, hologramRoomArrI]);
			},
			targetQuarter: undefined,
			targetQuarterBlueprint: undefined,
			
			requestIndex: -1,
			requestHologramRoomIndex: 0,
			scanEventIndex: -1,
			startQuarterConstruction: function() {
				isConstructing = true;
				goToNextScan();
			},
			endQuarterConstruction: function() {
				isConstructing = false;
				GameplaySupermanager._DEBUG_startGame();
			},
			
			goToNextScan: function() {
				scanEventIndex++;
				if (scanEventIndex == SCAN_EVENT_AMOUNT) {
					endQuarterConstruction();
					return;
				}
				requestIndex = -1;
				goToNextRequest();
			},
			
			goToNextRequest: function() {
				if (requestIndex+1 == array_length(quarterConstructionRequests)) {
					goToNextScan();
					return;
				}
				targetQuarter = QuarterManager.getQuarter(quarterConstructionRequests[++requestIndex][0]);
				targetQuarterBlueprint = targetQuarter.blueprint;
				if (scanEventIndex == 0) {
					CollisionManager.constructionFirstRequestEvent();
					EntityManager.constructionFirstRequestEvent();
					CameraManager.constructionFirstRequestEvent();
					PartyManager.constructionFirstRequestEvent();
					EventManager.constructionFirstRequestEvent();
				}
				requestHologramRoomIndex = -1;
				goToNextRequestRoom();
			},
			goToNextRequestRoom: function() {
				var curRoomArr = quarterConstructionRequests[requestIndex][1];
				if (requestHologramRoomIndex+1 == array_length(curRoomArr)) {
					goToNextRequest();
					return;
				}
				room_goto(curRoomArr[++requestHologramRoomIndex]);
			},
			
			hologramRoomStartEvent: function() {
				
				for (var i = 0; i < instance_count; i++) {
					var curInst = instance_id[i];
					if (!object_is_ancestor(curInst.object_index, hlgPObj) && curInst.object_index != obj_gameSupermanager) {
						show_error("Instance of object index "+string(curInst.object_index)+" found in hologram room "+room_get_name(room)+". Only hologram objects and the game's supermanager are allowed in such rooms!", true);
					}
				}
				
				room_persistent = true;
				if (requestHologramRoomIndex == 0) {
					targetQuarterBlueprint.roomWidth = room_width;
					targetQuarterBlueprint.roomHeight = room_height;
				}
				
				var curUserEvent = ev_user0;
					show_debug_message(scanEventIndex);
				switch (scanEventIndex) {
					case 2: curUserEvent = ev_user1; break;
					case 3: curUserEvent = ev_user2; break;
				}
					
				if (scanEventIndex == 1) {
					blueprintReferencing.convertBlueprintReferencesOfCurrentRoom();
				}else if (curUserEvent == ev_user0) {
					var curHologramID = 0;
					for (var i = 0; i < instance_number(hlgPObj); i++) {
						var curInst = instance_find(hlgPObj, i);
						if (!curInst.hasID) continue;
						var curHologramQuarterID = targetQuarter.id;
						curInst.hologramQuarterID = curHologramQuarterID;
						curInst.hologramID = curHologramID++;
					}
				}
				
				if (scanEventIndex != 1) {
					for (var i = 0; i < instance_number(hlgPObj); i++) {
						var curInst = instance_find(hlgPObj, i);
						with (curInst)
							event_perform(ev_other, curUserEvent);
					}
				}
				
				goToNextRequestRoom();
			},
			
			blueprintReferencing: {
				bRefConversionRequestMap: ds_map_create(),
				requestBlueprintRefConversion: function(roomI, instanceIDI) {
					var newBRef = constructBlueprintRef_empty();
					if (!ds_map_exists(bRefConversionRequestMap, roomI))
						ds_map_add(bRefConversionRequestMap, roomI, []);
					array_push(bRefConversionRequestMap[?roomI], [instanceIDI, newBRef]);
					return newBRef;
				},
				convertBlueprintReferencesOfCurrentRoom: function() {
					var roomRequestArr = bRefConversionRequestMap[?room];
					for (var i = 0; i < array_length(roomRequestArr); i++) {
						var curRequest = roomRequestArr[i];
						var curInst = curRequest[0];
						var curBRef = curRequest[1];
						curBRef._qID = curInst.hologramQuarterID;
						curBRef._bID = curInst.hologramID;
					}
				},
				constructBlueprintRef: function(quarterIDI, blueprintIDI) {
					return {
						_qID: quarterIDI,
						_bID: blueprintIDI
					};
				},
				constructBlueprintRef_empty: function() {
					return constructBlueprintRef(undefined, undefined);
				},
				findBlueprintOfArrayByID: function(arrI, idI) {
					var _index = binary_search(arrI, idI, function(listI, indexI) {
						return listI[indexI].id;
					});
					var blueprintI = arrI[_index];
					return blueprintI;
				}
			}
		}
	},
	
	cameraManager: {
		isInGameplay: true,
		gameplayCamera: undefined,
		curCameraX: 0,
		curCameraY: 0,
		targCameraX: 0,
		targCameraY: 0,
		createEvent: function() {
			gameplayCamera = camera_create();
			camera_set_view_size(
				gameplayCamera,
				BASE_RESOLUTION_WIDTH,
				BASE_RESOLUTION_HEIGHT
			);
		},
		gameplayStartEvent: function() {
			room_set_camera(QuarterManager.quarterRoom, 0, gameplayCamera);
			room_set_view_enabled(QuarterManager.quarterRoom, true);
			room_set_viewport(QuarterManager.quarterRoom, 0, true, 0, 0, 1, 1);
		},
		quarterStartEvent: function() {
			view_camera[0] = gameplayCamera;
			var initCameraPos = returnPlayerCameraPos();
			curCameraX = initCameraPos[0];
			curCameraY = initCameraPos[1];
		},
		
		returnCameraPosWithCollision: function(initCameraXI, initCameraYI, horiDirI, vertDirI, checksHoriDirI, checksVertDirI) {
			var isColliding = collision_rectangle(
				initCameraXI,
				initCameraYI,
				initCameraXI+BASE_RESOLUTION_WIDTH,
				initCameraYI+BASE_RESOLUTION_HEIGHT,
				obj_cameraCollision,
				false,
				false
			);
			var cameraAdd = 0;
			while (isColliding) {
				cameraAdd++;
				
				#region Non-diagonal
				if ( // Right
					checksHoriDirI &&
					horiDirI <= 0 &&
					!collision_rectangle(
						initCameraXI+cameraAdd,
						initCameraYI,
						initCameraXI+BASE_RESOLUTION_WIDTH+cameraAdd,
						initCameraYI+BASE_RESOLUTION_HEIGHT,
						obj_cameraCollision,
						false,
						false
					)
				) {
					initCameraXI += cameraAdd;
					isColliding = false;
				}else if ( // Left
					checksHoriDirI &&
					horiDirI >= 0 &&
					!collision_rectangle(
						initCameraXI-cameraAdd,
						initCameraYI,
						initCameraXI+BASE_RESOLUTION_WIDTH-cameraAdd,
						initCameraYI+BASE_RESOLUTION_HEIGHT,
						obj_cameraCollision,
						false,
						false
					)
				) {
					initCameraXI -= cameraAdd;
					isColliding = false;
				}else if ( // Bottom
					checksVertDirI &&
					vertDirI <= 0 &&
					!collision_rectangle(
						initCameraXI,
						initCameraYI+cameraAdd,
						initCameraXI+BASE_RESOLUTION_WIDTH,
						initCameraYI+BASE_RESOLUTION_HEIGHT+cameraAdd,
						obj_cameraCollision,
						false,
						false
					)
				) {
					initCameraYI += cameraAdd;
					isColliding = false;
				}else if ( // Top
					checksVertDirI &&
					vertDirI >= 0 &&
					!collision_rectangle(
						initCameraXI,
						initCameraYI-cameraAdd,
						initCameraXI+BASE_RESOLUTION_WIDTH,
						initCameraYI+BASE_RESOLUTION_HEIGHT-cameraAdd,
						obj_cameraCollision,
						false,
						false
					)
				) {
					initCameraYI -= cameraAdd;
					isColliding = false;
				}
				#endregion
				
				#region Diagonal
				else if (checksHoriDirI && checksVertDirI) {
					if ( // Bottom Right
						horiDirI <= 0 && vertDirI <= 0 &&
						!collision_rectangle(
							initCameraXI+cameraAdd,
							initCameraYI+cameraAdd,
							initCameraXI+BASE_RESOLUTION_WIDTH+cameraAdd,
							initCameraYI+BASE_RESOLUTION_HEIGHT+cameraAdd,
							obj_cameraCollision,
							false,
							false
						)
					) {
						isColliding = false;
						var cameraXAdd = 0;
						var cameraYAdd = 0;
						while (!collision_rectangle(
							initCameraXI+cameraAdd-cameraXAdd+1,
							initCameraYI+cameraAdd,
							initCameraXI+BASE_RESOLUTION_WIDTH+cameraAdd-cameraXAdd+1,
							initCameraYI+BASE_RESOLUTION_HEIGHT+cameraAdd,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraXAdd++;
						}
						while (!collision_rectangle(
							initCameraXI+cameraAdd,
							initCameraYI+cameraAdd-cameraYAdd+1,
							initCameraXI+BASE_RESOLUTION_WIDTH+cameraAdd,
							initCameraYI+BASE_RESOLUTION_HEIGHT+cameraAdd-cameraYAdd+1,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraYAdd++;
						}
						initCameraXI += cameraAdd;
						initCameraYI += cameraAdd;
						if (cameraXAdd > cameraYAdd)
							initCameraXI -= cameraXAdd;
						else 
							initCameraYI -= cameraYAdd;
					}else if ( // Bottom Left
						horiDirI >= 0 && vertDirI <= 0 &&
						!collision_rectangle(
							initCameraXI-cameraAdd,
							initCameraYI+cameraAdd,
							initCameraXI+BASE_RESOLUTION_WIDTH-cameraAdd,
							initCameraYI+BASE_RESOLUTION_HEIGHT+cameraAdd,
							obj_cameraCollision,
							false,
							false
						)
					) {
						isColliding = false;
						var cameraXAdd = 0;
						var cameraYAdd = 0;
						while (!collision_rectangle(
							initCameraXI-cameraAdd+cameraXAdd+1,
							initCameraYI+cameraAdd,
							initCameraXI+BASE_RESOLUTION_WIDTH-cameraAdd+cameraXAdd+1,
							initCameraYI+BASE_RESOLUTION_HEIGHT+cameraAdd,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraXAdd++;
						}
						while (!collision_rectangle(
							initCameraXI-cameraAdd,
							initCameraYI+cameraAdd-cameraYAdd+1,
							initCameraXI+BASE_RESOLUTION_WIDTH-cameraAdd,
							initCameraYI+BASE_RESOLUTION_HEIGHT+cameraAdd-cameraYAdd+1,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraYAdd++;
						}
						initCameraXI -= cameraAdd;
						initCameraYI += cameraAdd;
						if (cameraXAdd > cameraYAdd)
							initCameraXI += cameraXAdd;
						else 
							initCameraYI -= cameraYAdd;
					}else if ( // Top Right
						horiDirI <= 0 && vertDirI >= 0 &&
						!collision_rectangle(
							initCameraXI+cameraAdd,
							initCameraYI-cameraAdd,
							initCameraXI+BASE_RESOLUTION_WIDTH+cameraAdd,
							initCameraYI+BASE_RESOLUTION_HEIGHT-cameraAdd,
							obj_cameraCollision,
							false,
							false
						)
					) {
						isColliding = false;
						var cameraXAdd = 0;
						var cameraYAdd = 0;
						while (!collision_rectangle(
							initCameraXI+cameraAdd-cameraXAdd+1,
							initCameraYI-cameraAdd,
							initCameraXI+BASE_RESOLUTION_WIDTH+cameraAdd-cameraXAdd+1,
							initCameraYI+BASE_RESOLUTION_HEIGHT-cameraAdd,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraXAdd++;
						}
						while (!collision_rectangle(
							initCameraXI+cameraAdd,
							initCameraYI-cameraAdd+cameraYAdd+1,
							initCameraXI+BASE_RESOLUTION_WIDTH+cameraAdd,
							initCameraYI+BASE_RESOLUTION_HEIGHT-cameraAdd+cameraYAdd+1,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraYAdd++;
						}
						initCameraXI += cameraAdd;
						initCameraYI -= cameraAdd;
						if (cameraXAdd > cameraYAdd)
							initCameraXI -= cameraXAdd;
						else 
							initCameraYI += cameraYAdd;
					}else if ( // Top Left
						horiDirI >= 0 && vertDirI >= 0 &&
						!collision_rectangle(
							initCameraXI-cameraAdd,
							initCameraYI-cameraAdd,
							initCameraXI+BASE_RESOLUTION_WIDTH-cameraAdd,
							initCameraYI+BASE_RESOLUTION_HEIGHT-cameraAdd,
							obj_cameraCollision,
							false,
							false
						)
					) {
						isColliding = false;
						var cameraXAdd = 0;
						var cameraYAdd = 0;
						while (!collision_rectangle(
							initCameraXI-cameraAdd+cameraXAdd+1,
							initCameraYI-cameraAdd,
							initCameraXI+BASE_RESOLUTION_WIDTH-cameraAdd+cameraXAdd+1,
							initCameraYI+BASE_RESOLUTION_HEIGHT-cameraAdd,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraXAdd++;
						}
						while (!collision_rectangle(
							initCameraXI-cameraAdd,
							initCameraYI-cameraAdd+cameraYAdd+1,
							initCameraXI+BASE_RESOLUTION_WIDTH-cameraAdd,
							initCameraYI+BASE_RESOLUTION_HEIGHT-cameraAdd+cameraYAdd+1,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraYAdd++;
						}
						initCameraXI -= cameraAdd;
						initCameraYI -= cameraAdd;
						if (cameraXAdd > cameraYAdd)
							initCameraXI += cameraXAdd;
						else 
							initCameraYI += cameraYAdd;
					}
				}
				#endregion
			}
			return [initCameraXI, initCameraYI];
		},
		
		stepEvent: function() {
			// OBSERVATION_CAMERA002: Make sure the camera motion code works even when the player instance does not exist.
			if (isInGameplay) {
				var cameraPosFromPlayer = returnPlayerCameraPos();
			
				var playerCameraX = cameraPosFromPlayer[0];
				var playerCameraY = cameraPosFromPlayer[1];
			
				var screenRatio = BASE_RESOLUTION_HEIGHT/BASE_RESOLUTION_WIDTH;
				var mouseRatio = 0.4;
			
				targCameraX = (ScreenManager.getMouseX()-BASE_RESOLUTION_WIDTH/2)*screenRatio*mouseRatio + playerCameraX*(1-mouseRatio*screenRatio);
				targCameraY = (ScreenManager.getMouseY()-BASE_RESOLUTION_HEIGHT/2)*mouseRatio + playerCameraY*(1-mouseRatio);
				var cameraHDiff = sign(targCameraX - playerCameraX);
				var cameraVDiff = sign(targCameraY - playerCameraY);
				var targCameraPos = returnCameraPosWithCollision(
					targCameraX, targCameraY,
					cameraHDiff, cameraVDiff,
					cameraHDiff != 0, cameraVDiff != 0
				);
				targCameraX = targCameraPos[0];
				targCameraY = targCameraPos[1];
				targCameraX = clamp(targCameraX, 0, room_width-BASE_RESOLUTION_WIDTH);
				targCameraY = clamp(targCameraY, 0, room_height-BASE_RESOLUTION_HEIGHT);
			}
			
			var newCameraX = curCameraX - 0.08*(curCameraX - targCameraX);
			var newCameraY = curCameraY - 0.08*(curCameraY - targCameraY);
			
			newCameraX = clamp(newCameraX, 0, room_width-BASE_RESOLUTION_WIDTH);
			newCameraY = clamp(newCameraY, 0, room_height-BASE_RESOLUTION_HEIGHT);
			camera_set_view_pos(
				gameplayCamera,
				newCameraX,
				newCameraY
			);
			curCameraX = newCameraX;
			curCameraY = newCameraY;
		},
		
		setCameraPos: function(xI, yI) {
			curCameraX = xI;
			curCameraY = yI;
		},
		setCameraTargPos: function(xI, yI) {
			targCameraX = xI;
			targCameraY = yI;
		},
		returnPlayerCameraPos: function() {
			return returnCameraPosWithCollision(
				TAGGED_MEMBER_INST.x-BASE_RESOLUTION_WIDTH/2,
				TAGGED_MEMBER_INST.y-BASE_RESOLUTION_HEIGHT/2,
				0, 0, true, true
			);
		},
		
		initializeQuarter: function(quarterStructI) {
			room_set_camera(quarterStructI.room, 0, gameplayCamera);
			room_set_view_enabled(quarterStructI.room, true);
			room_set_viewport(quarterStructI.room, 0, true, 0, 0, 1, 1);
		},
		
		constructionFirstRequestEvent: function() {
			constructQuarterBlueprintInfo(QuarterConstructionSubmanager.targetQuarterBlueprint);
		},
		
		constructQuarterBlueprintInfo: function(blueprintI) {
			blueprintI.camera = {
				collisionArr: []
			};
		},
		
		executeQuarterBlueprint: function(quarterIDI, transitionExtraInfoI) {
			var curQuarter = QuarterManager.getQuarter(quarterIDI);
			var collisionBlueprint = curQuarter.blueprint.camera;
			for (var i = 0; i < array_length(collisionBlueprint.collisionArr); i++) {
				var curCollision = collisionBlueprint.collisionArr[i];
				var _c = curCollision;
				GameplaySupermanager.instanceCreateLayer(
					curCollision.x1, curCollision.y1,
					QUARTER_LAYER.instances,
					obj_cameraCollision,
					{
						image_xscale: (_c.x2-_c.x1)/sprite_get_width(spr_cameraCollision),
						image_yscale: (_c.y2-_c.y1)/sprite_get_height(spr_cameraCollision)
					}
				);
			}
		},
		
		hlg_addCameraCollisionBlueprint: function(idI, x1I, y1I, x2I, y2I) {
			array_push(QuarterConstructionSubmanager.targetQuarterBlueprint.camera.collisionArr, {
				id: idI,
				x1: x1I, y1: y1I,
				x2: x2I, y2: y2I
			});
		}
	},
	
	/*
	@PARTY_MANAGER
	*/
	partyManager: {
		curParty: [],
		curPartySize: 0,
		
		currency: 0,
		points: 10000,
		DEBUG_keys: 0, // OBSERVATION_PARTY006: The amount of keys the player has shouldn't be stored like that.
		
		taggedMember: undefined,
		taggedMemberIndex: undefined,
		taggedMemberInst: undefined,
		
		memberTypeAmount: 3,
		memberTypes: undefined,
		initializeMemberTypes: function() {
			var constructMemberType = function(entityTypeI, hlthI, logoSprI) {
				return {
					entityType: entityTypeI,
					hlth: hlthI,
					hlthMax: hlthI,
					isDown: false,
					stamina: 100,
					staminaMax: 100,
					
					logoSpr: logoSprI,
					
					isInParty: false,
					partyIndex: undefined
				}
			}
			memberTypes = {
				chaincutter: constructMemberType(ENTITY_TYPE.member_chaincutter, 80, spr_playerChaincutterLogo),
				archer: constructMemberType(ENTITY_TYPE.member_archer, 60, spr_playerArcherLogo),
				cryomancer: constructMemberType(ENTITY_TYPE.member_cryomancer, 60, spr_playerCryomancerLogo)
			}
		},
		
		playerIFrames: 0,
		DEBUG_hitIFrames: 0, // OBSERVATION_PLAYER006
		
		healInputFrames: 15,
		inputFramesCur: 0,
		isInputting: false,
		
		createEvent: function() {
			initializeMemberTypes();
		},
		executeQuarterBlueprint: function(quarterIDI, transitionExtraInfoI) {
			var curQuarter = QuarterManager.getQuarter(quarterIDI);
			if (transitionExtraInfoI.isFirstRoom) {
				instantiatePlayer(QuarterManager._DEBUG_initialPlayerX, QuarterManager._DEBUG_initialPlayerY);
			}else {
				instantiatePlayer(transitionExtraInfoI.spawnX, transitionExtraInfoI.spawnY);
			}
			for (var i = 0; i < array_length(curQuarter.blueprint.player.transitionCollisions); i++) {
				var curBlueprint = curQuarter.blueprint.player.transitionCollisions[i];
				GameplaySupermanager.instanceCreateLayer(
					curBlueprint.x1, curBlueprint.y1,
					QUARTER_LAYER.instances,
					obj_transitionCollision,
					{
						image_xscale: (curBlueprint.x2-curBlueprint.x1)/sprite_get_width(spr_roomTransition),
						image_yscale: (curBlueprint.y2-curBlueprint.y1)/sprite_get_height(spr_roomTransition),
						spawnX: curBlueprint.spawnX,
						spawnY: curBlueprint.spawnY,
						quarterID: curBlueprint.quarterID
					}
				);
			}
		},
		gameplayStartEvent: function() {
			setParty([MEMBER_TYPE.chaincutter, MEMBER_TYPE.archer]);
			setTaggedMember(0);
		},
		quarterStartEvent: function() {
			// OBSERVATION_TRANSITION002: The tagged member won't be instantiated right after a room enter every time due to cutscenes.
			//transitionCombatInstantiateTaggedMember();
		},
		quarterEndEvent: function() {
			instance_destroy(pObj_playerParent); // OBSERVATION_PARTY004: Places to refactor when organizing member instantiation code correctly.
		},
		stepEvent: function() {
			for (var i = 0; i < curPartySize; i++) {
				curParty[i].stamina += 0.00035*curParty[i].staminaMax;
				if (curParty[i].stamina > curParty[i].staminaMax) curParty[i].stamina = curParty[i].staminaMax;
			}
			
			if (isHealing) {
				healFramesCur++;
				if (healFramesCur >= healFrames) {
					applyPairHeal();
					stopPairHeal();
				}
			}
			
			if (
				InputManager.isButtonTriggerPressed(INPUT_BUTTON_COMMAND.memberChange)
			) {
				isInputting = true;
			}
			
			if (isInputting) {
				inputFramesCur++;
				if (inputFramesCur >= healInputFrames && !isHealing) {
					startPairHeal();
				}
				if (InputManager.isButtonTriggerReleased(INPUT_BUTTON_COMMAND.memberChange)) {
					if (inputFramesCur < healInputFrames) {
						combatTagNextMember();
					}else if (isHealing) {
						stopPairHeal();
					}
					isInputting = false;
					inputFramesCur = 0;
				}
			}
			
			if (playerIFrames > 0) playerIFrames--;
			if (DEBUG_hitIFrames > 0) DEBUG_hitIFrames--;
		},
		
		#region Hologram
		
		constructionFirstRequestEvent: function() {
			var curBlueprint = QuarterConstructionSubmanager.targetQuarterBlueprint;
			curBlueprint.player = {
				transitionCollisions: []
			}
		},
		hlg_setInitialPlayerSpawn: function(xI, yI) {
			QuarterManager._DEBUG_initialPlayerX = xI;
			QuarterManager._DEBUG_initialPlayerY = yI;
			QuarterManager._DEBUG_initialQuarter = QuarterConstructionSubmanager.targetQuarter.id;
		},
		hlg_addTransitionCollision: function(idI, x1I, y1I, x2I, y2I, quarterIDI) {
			var newCollision = {
				id: idI,
				x1: x1I,
				y1: y1I,
				x2: x2I,
				y2: y2I,
				quarterID: quarterIDI,
				spawnX: undefined,
				spawnY: undefined,
				hologram: {
					spawnX: undefined,
					spawnY: undefined
				}
			}
			array_push(QuarterConstructionSubmanager.targetQuarterBlueprint.player.transitionCollisions, newCollision);
			return newCollision;
		},
		hlg_setTransitionCollisionSpawnPos: function(blueprintI, spawnXI, spawnYI) {
			blueprintI.spawnX = spawnXI;
			blueprintI.spawnY = spawnYI;
		},
		
		#endregion
		
		// Member tagging
		combatTagMember: function(indexI) { // OBSERVATION_PARTY005: add calm mode support for member tagging.
			setTaggedMember(indexI);
			taggedMemberInst.isControlled = false;
			swapCombatInstantiateTaggedMember();
		},
		combatTagNextMember: function() {
			var nextMember = (taggedMemberIndex+1)%curPartySize;
			if (
				!curParty[nextMember].isDown
			) {
				combatTagMember(nextMember);
			}
		},
		setTaggedMember: function(indexI) {
			taggedMemberIndex = indexI;
			taggedMember = curParty[indexI];
		},
		
		// Party functions
		addMemberToParty: function(memberI) {
			memberI.partyIndex = curPartySize; 
			memberI.isInParty = true;
			curPartySize++;
			array_push(curParty, memberI);
		},
		removeMemberFromParty: function(indexI) {
			// OBSERVATION_PARTY003: You should tag another member if the removed member is the tagged one.
			for (var i = indexI+1; i < curPartySize; i++) {
				curParty[i].partyIndex--;
			}
			curParty[indexI].isInParty = false;
			array_delete(curParty, indexI, 1);
			curPartySize--;
			taggedMemberIndex = taggedMember.partyIndex;
		},
		clearParty: function() {
			while (array_length(curParty) != 0) removeMemberFromParty(0);
		},
		setParty: function(partyI) {
			clearParty();
			for (var i = 0; i < array_length(partyI); i++) {
				var curMemberItem = partyI[i];
				addMemberToParty(curMemberItem);
			}
		},
		
		// Instantiation functions
		
		#region Combat instantiation
		
		instantiatePlayer: function(xI, yI) {
			var newMemberInst = EntityManager.instantiateEntity(
				taggedMember.entityType,
				xI,
				yI
			);
			taggedMemberInst = newMemberInst;
		},
		transitionCombatInstantiateTaggedMember: function() {
			var newMemberInst = EntityManager.instantiateEntity(
				taggedMember.entityType,
				QuarterManager._DEBUG_initialPlayerX,
				QuarterManager._DEBUG_initialPlayerY
			);
			taggedMemberInst = newMemberInst;
		},
		swapCombatInstantiateTaggedMember: function() {
			var newMemberInst = EntityManager.instantiateEntity(
				taggedMember.entityType,
				taggedMemberInst.x, taggedMemberInst.y
			);
			if (taggedMemberInst.canLeaveStack == 0) instance_destroy(taggedMemberInst);
			taggedMemberInst = newMemberInst;
		},
		
		#endregion
		
		// Member damaging functions
		isMemberInstHittable: function(instI) {
			return instI == taggedMemberInst || (isHealing && instI.entityType == healingMember.entityType);
		},
		damageParty: function(dmgI, extraInfoI = undefined, ignoresIFramesI = false) {
			if (!ignoresIFramesI && (DEBUG_hitIFrames > 0 || playerIFrames > 0)) return false;
			extraInfoI ??= damagePartyInfo.construct_default();
			var _e = extraInfoI;
			if (isHealing) {
				stopPairHeal();
				_e.isStrong = true;
			}
			if (_e.isAllMemberDmg || isHealing) {
				for (var i = 0; i < curPartySize; i++) {
					damageMember(curParty[i], dmgI);
				}
			}else {
				damageMember(taggedMember, dmgI);
			}
			
			if (_e.isStrong) {
				DEBUG_hitIFrames = 120;
				audio_play_sound(snd_playerFuck, 0, false, 0.5, 0, 1.0);
			}else {
				DEBUG_hitIFrames = 60;
				audio_play_sound(snd_playerHit, 0, false, 1.0, 0, 1.0);
			}
			return true;
		},
		damagePartyMember: function(memberI, dmgI, extraInfoI, ignoresIFramesI = true) {
			if (memberI == taggedMember) return damageParty(dmgI, extraInfoI, ignoresIFramesI);
			var _e = extraInfoI;
			if (_e.isAllMemberDmg) {
				for (var i = 0; i < curPartySize; i++) {
					damageMember(curParty[i], dmgI);
				}
			}else {
				damageMember(memberI, dmgI);
			}
			
			audio_play_sound(snd_playerHit, 0, false, 1.0, 0, 1.0);
			return true;
		},
		damagePartyInfo: {
			construct_default: function() {
				return construct();
			},
			construct: function() {
				return {
					isStrong: false,
					isAllMemberDmg: false
				}
			},
			append: {
				strong: function(infoI) {
					infoI.isStrong = true;
				},
				allMemberDmg: function(infoI) {
					infoI.isAllMemberDmg = true;
				}
			}
		},
		damageMember: function(memberI, dmgI) {
			memberI.hlth -= dmgI;
			if (memberI.hlth <= 0) {
				fallDownMember(taggedMember);
			}
		},
		damageMemberInst: function(instI, dmgI, partyDmgExtraInfoI = undefined, hlthDmgExtraInfoI = {}, damagesNonTaggedI = false) {
			if (!damagesNonTaggedI && instI != TAGGED_MEMBER_INST) return false;
			hlthDmgExtraInfoI.partyDmgExtraInfo = partyDmgExtraInfoI;
			HealthIFMonomanager.instReceiveDamage(instI, dmgI, hlthDmgExtraInfoI);
			return true;
		},
		fallDownMember: function(memberI) {
			memberI.isDown = true;
			if (memberI == taggedMember) for (var i = 0; i < curPartySize; i++) {
				var curItem = curParty[i];
				if (!curItem.isDown) {
					combatTagMember(i);
					break;
				}
			}
			// OBSERVATION_PARTY001: Make there be a game over. If the last remaining member dies, it won't do anything.
		},
		hlthIfReceiveDamageFuncDefault: function(instI, dmgI, extraInfoI = undefined) {
			extraInfoI ??= {
				partyDmgExtraInfo: damagePartyInfo.construct_default()
			}
			damageParty(dmgI, extraInfoI.partyDmgExtraInfo);
		},
		
		// Party healing
		isHealing: false,
		healFrames: 90,
		healFramesCur: 0,
		healingMember: undefined,
		healingMemberInst: undefined,
		healingMemberIndex: undefined,
		startPairHeal: function() {
			audio_play_sound(snd_playerHeal, 0, false);
			isHealing = true;
			healFramesCur = 0;
			healingMember = taggedMember;
			healingMemberInst = taggedMemberInst;
			healingMemberIndex = taggedMemberIndex;
			healingMemberInst.isHealing = true;
			healingMemberInst.canLeaveStack++;
			combatTagNextMember();
		},
		applyPairHeal: function() {
			audio_play_sound(snd_playerHealForReal, 0, false, 0.3);
			healingMember.stamina -= 30;
			taggedMember.hlth += taggedMember.hlthMax/2;
			if (taggedMember.hlth > taggedMember.hlthMax)
				taggedMember.hlth = taggedMember.hlthMax;
		},
		stopPairHeal: function() {
			isHealing = false;
			healingMemberInst.isHealing = false;
			healingMemberInst.canLeaveStack--;
			isInputting = false;
			inputFramesCur = 0;
		},
		
		// Drawing
		DEBUG_drawSelfDefault: function(instI) { // OBSERVATION_PLAYER008: Debug self drawing function in here.
			if (DEBUG_hitIFrames % 4 <= 1) draw_sprite_ext(
				instI.sprite_index, 0, instI.x, instI.y,
				1.0, 1.0,
				0, c_white,
				(DEBUG_hitIFrames == 0 && playerIFrames > 0) ? 0.5 : 1.0
			);
		},
		
		// Transitions
		
		/*transitionCollision: {
			
		}*/
	},
	
	/*
	@INTERFACE_MANAGER
	*/
	interfaceManager: {
		
		createEvent: function() {
			interfaceArr = [
				HealthIFMonomanager,
				PhysicsMonomanager
			];
		},
		
		interfaceArr: array_create(INTERFACE_AMOUNT, undefined),
		deassignAllInterfaces: function(instI) {
			if (PhysicsMonomanager.hasInterface(instI)) PhysicsMonomanager.deassignInterface(instI);
			if (HealthIFMonomanager.hasInterface(instI)) HealthIFMonomanager.deassignInterface(instI);
		},
		healthInterfaceMonomanager: {
			interfaceMap: ds_map_create(),
			returnInstances: function() {
				return ds_map_keys_to_array(interfaceMap);
			},
			assignInterface: function(instI, maxHlthI) {
				var newInterface = construct(instI, maxHlthI);
				ds_map_add(interfaceMap, instI.id, newInterface);
				instI.ifHlth = newInterface;
			},
			assignInterface_noHealth: function(instI, altReceiveDamageFuncI) {
				var newInterface = construct_noHealth(instI, altReceiveDamageFuncI);
				ds_map_add(interfaceMap, instI.id, newInterface);
				instI.ifHlth = newInterface;
			},
			deassignInterface: function(instI) { ds_map_delete(interfaceMap, instI.id); },
			hasInterface: function(instI) { return ds_map_exists(interfaceMap, instI.id); },
			construct: function(instI, maxHlthI) {
				return {
					instance: instI,
					maxHlth: maxHlthI,
					curHlth: maxHlthI,
					isDead: false,
					receiveDamageAppliesBase: true,
					receiveDamageExtra: defaultReceiveDamageExtra,
					onDeath: defaultOnDeath
				}
			},
			constructExtraInfo_ignoreDmgEffects: function() {
				return {
					ignoreDmgEffects: true
				}
			},
			constructExtraInfo_ignoreBurn: function() {
				return {
					ignoreBurn: true
				}
			},
			constructExtraInfo_ignoreZap: function() {
				return {
					ignoreZap: true
				}
			},
			#region Modified constructions
			construct_noHealth: function(instI, altReceiveDamageFuncI) {
				return {
					instance: instI,
					maxHlth: undefined,
					curHlth: undefined,
					isDead: false,
					receiveDamageAppliesBase: false,
					receiveDamageExtra: altReceiveDamageFuncI,
					onDeath: defaultOnDeath
				}
			},
			#endregion
			
			// OBSERVATION_INTERFACE002: Will there be more default arguments for damage reception functions within the health interface?
			instReceiveDamage: function(instI, dmgI, extraInfoI = {}) {
				var curIF = instI.ifHlth;
				if (curIF.curHlth <= 0 || !instance_exists(instI)) return;
				for (var i = 0; i < EFFECT_TYPE_AMOUNT; i++) {
					var _effectStacks;
					with (instI) {
						_effectStacks = effectStacks;
					}
					if (_effectStacks[i] > 0 && EffectSubmanager.effectTypes[i].healthInterface != undefined) {
						var _struct = EffectSubmanager.effectTypes[i].healthInterface.receiveDamageExtra(instI, dmgI, extraInfoI);
						_struct ??= {
							instI,
							dmgI,
							extraInfoI
						};
						instI = _struct.instI;
						dmgI = _struct.dmgI;
						extraInfoI = _struct.extraInfoI;
						if (!instance_exists(instI)) return;
					}
				}
				var _struct = curIF.receiveDamageExtra(instI, dmgI, extraInfoI);
				_struct ??= {
					instI,
					dmgI,
					extraInfoI
				};
				instI = _struct.instI;
				dmgI = _struct.dmgI;
				extraInfoI = _struct.extraInfoI;
				if (curIF.receiveDamageAppliesBase) {
					curIF.curHlth -= dmgI;
					if (curIF.curHlth <= 0 && !curIF.isDead) {
						curIF.isDead = true;
						curIF.onDeath(instI, dmgI, extraInfoI);
					}
				}
				return {
					instI,
					dmgI,
					extraInfoI
				}
			},
			defaultReceiveDamageExtra: function(instI, dmgI, extraInfoI) {},
			defaultOnDeath: function(instI, dmgI, extraInfoI) {
				instance_destroy(instI);
			}
		},
		// @INTERFACE_MANAGER:PHYSICS @PHYSICS_INTERFACE
		physicsMonomanager: {
			interfaceMap: ds_map_create(),
			assignInterface: function(instI, frictionI) {
				var newInterface = construct(instI, frictionI);
				ds_map_add(interfaceMap, instI.id, newInterface);
				instI.ifPhysics = newInterface;
			},
			deassignInterface: function(instI) { ds_map_delete(interfaceMap, instI.id); },
			hasInterface: function(instI) { ds_map_exists(interfaceMap, instI.id); },
			construct: function(instI, frictionI) {
				return {
					instance: instI,
					hSpd: 0,
					vSpd: 0,
					appliesFrictionStack: 0,
					friction: frictionI,
					knockbackMultiplier: 1.0,
					isColliding: false,
					isFlyingStack: 0,
					flyingStartX: undefined,
					flyingStartY: undefined,
					onFallEvent: defaultOnFallEvent,
					onCollisionEvent: undefined,
					appliesCollisionBase: true
				}
			},
			// OBSERVATION_INTERFACE001: The instance interface management functions should refer to instances and not directly to their interfaces.
			setPos: function(interfaceI, xI, yI) {
				interfaceI.instance.x = xI;
				interfaceI.instance.y = yI;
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
			getSpeed: function(physicsI) {
				return point_distance(0, 0, physicsI.hSpd, physicsI.vSpd);
			},
			getDirection: function(physicsI) {
				return point_direction(0, 0, physicsI.hSpd, physicsI.vSpd);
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
				
				directionI %= 360;
				
				var curSpdToDir = dcos(max(curAngle-directionI, 360-abs(curAngle-directionI)))*curSpd;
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
				// OBSERVATION_COLLISION001: The collision application function should be able to deal with multiple collision types.
				physicsI.isColliding = false;
				with (physicsI.instance) {
					var _checkHoriCollision = function(collisionI, physicsI, signI) {
						var hAdd = (signI) ? sign(physicsI.hSpd) : physicsI.hSpd;
						return place_meeting(x+hAdd, y, collisionI);
					}
					var _checkVertCollision = function(collisionI, physicsI, signI) {
						var vAdd = (signI) ? sign(physicsI.vSpd) : physicsI.vSpd;
						return place_meeting(x, y+vAdd, collisionI);
					}
					
					for (var i = 0; i < instance_number(obj_collision); i++) {
						var curCollision = instance_find(obj_collision, i);
						if (!curCollision.isActive) continue;
						var curNotifiedInst = curCollision.notifiedInst;
						var hasCollided = false;
						var hCollision = 0;
						var vCollision = 0;
						if (_checkHoriCollision(curCollision, physicsI, false)) {
							hCollision = sign(physicsI.hSpd);
							physicsI.isColliding = true;
							hasCollided = true;
							if (curNotifiedInst != undefined) curNotifiedInst.collisionListener.onCollisionBeforeEvent(curCollision, curNotifiedInst, self);
							if (!instance_exists(curCollision)) continue;
							while (!_checkHoriCollision(curCollision, physicsI, true)) {
								x += sign(physicsI.hSpd);
							}
							if (curNotifiedInst != undefined) curNotifiedInst.collisionListener.onCollisionAfterEvent(curCollision, curNotifiedInst, self);
							if (physicsI.appliesCollisionBase) physicsI.hSpd = 0;
						}
			
						if (_checkVertCollision(curCollision, physicsI, false)) {
							vCollision = sign(physicsI.vSpd);
							physicsI.isColliding = true;
							if (!hasCollided && curNotifiedInst != undefined) curNotifiedInst.collisionListener.onCollisionBeforeEvent(curCollision, curNotifiedInst, self);
							if (!instance_exists(curCollision)) continue;
							while (!_checkVertCollision(curCollision, physicsI, true)) {
								y += sign(physicsI.vSpd);
							}
							if (!hasCollided && curNotifiedInst != undefined) curNotifiedInst.collisionListener.onCollisionAfterEvent(curCollision, curNotifiedInst, self);
							if (physicsI.appliesCollisionBase) physicsI.vSpd = 0;
						}
						
						if (hCollision != 0 || vCollision != 0) {
							if (physicsI.onCollisionEvent != undefined) {
								physicsI.onCollisionEvent(hCollision, vCollision);
							}
						}
					}
				}
			},
			
			// Flying
			startFlying: function(instI) {
				var ifPhysics = instI.ifPhysics;
				if (ifPhysics.isFlyingStack == 0) {
					ifPhysics.flyingStartX = instI.x;
					ifPhysics.flyingStartY = instI.y;
				}
				ifPhysics.isFlyingStack++;
			},
			stopFlying: function(instI) {
				var ifPhysics = instI.ifPhysics;
				ifPhysics.isFlyingStack--;
				if (ifPhysics.isFlyingStack == 0) {
					with (instI) {
						if (place_meeting(x, y, obj_hole)) {
							ifPhysics.onFallEvent(instI);
						}
					}
				}
			},
			defaultOnFallEvent: function(instI) {
				setPos(instI.ifPhysics, instI.ifPhysics.flyingStartX, instI.ifPhysics.flyingStartY);
			},
			
			stepInterface: function(physicsI) {
				if (physicsI.appliesFrictionStack == 0) applyFriction(physicsI);
				applySpeed(physicsI);
			}
		}
	},
	
	/*
	@ENTITY_MANAGER
	*/
	entityManager: {
		entityTypes: {},
		initializeEntityTypes: function() {
			
			/*
			@ENTITY_TYPES
			*/
			var createEntityType = function(nameI, tagsI, defaultObjI, defaultLayerI, constructIntantiationInfoFuncI = undefined) {
				if (!object_is_ancestor(defaultObjI, pObj_entityParent))
					show_error("Entity type "+nameI+" attempted to be initialized with object "+string(defaultObjI)+". Only objects inheriting the parent object "+string(pObj_entityParent)+" can serve as default objects for entities!", true);
				return {
					name: nameI,
					tags: tagsI,
					defaultObj: defaultObjI,
					defaultSpr: object_get_sprite(defaultObjI), // OBSERVATION_ENTITY008: What if the entity has a different drawing for default?
					defaultLayer: defaultLayerI,
					instantiate: defaultInstantiateFunc,
					extraInstantiateFunc: undefined,
					constructIntantiationInfo: constructIntantiationInfoFuncI,
					constructMapInfoExtra: defaultConstructMapInfoExtraFunc,
					isEnemy: false,
					baseMaxHlth: undefined,
					isTriggerable: false,
					triggerFunction: undefined
				}
			}
			
			// OBSERVATION_ENTITY005: Should stuff like projectiles be entities?
			
			#region Player
			
				#region Members
			
					entityTypes.member_chaincutter = createEntityType(
						"Member Chaincutter",
						[ENTITY_TAG.partyMember],
						obj_playerChaincutter,
						QUARTER_LAYER.instances
					);
					entityTypes.projectile_chaincutterFire = createEntityType(
						"Chaincutter Fire Projectile",
						[ENTITY_TAG.projectile],
						obj_chaincutterFireProj,
						QUARTER_LAYER.instances
					);
					
					entityTypes.member_archer = createEntityType(
						"Member Archer",
						[ENTITY_TAG.partyMember],
						obj_playerArcher,
						QUARTER_LAYER.instances
					);
					entityTypes.projectile_archerArrow = createEntityType(
						"Projectile Archer Arrow",
						[ENTITY_TAG.projectile],
						obj_archerArrow,
						QUARTER_LAYER.instances
					);
			
					entityTypes.member_cryomancer = createEntityType(
						"Member Cryomancer",
						[ENTITY_TAG.partyMember],
						obj_playerCryomancer,
						QUARTER_LAYER.instances
					);
			
				#endregion
			
			#endregion
			
			#region Enemies
			
				/*
				@ENTITY_TYPES:ENEMY
				*/
				
				entityTypes.enemy_bear = createEntityType(
					"Enemy Bear",
					[ENTITY_TAG.enemy],
					obj_enemyBear,
					QUARTER_LAYER.instances
				);
				EnemySubmanager.entityTypeAppendEnemy(entityTypes.enemy_bear, 12);
			
				entityTypes.enemy_mage = createEntityType(
					"Enemy Mage",
					[ENTITY_TAG.enemy],
					obj_enemyMage,
					QUARTER_LAYER.instances
				);
				EnemySubmanager.entityTypeAppendEnemy(entityTypes.enemy_mage, 8);
				entityTypes.projectile_mageProjectile = createEntityType(
					"Projectile Mage",
					[ENTITY_TAG.projectile],
					obj_mageProjectile,
					QUARTER_LAYER.instances
				);
			
				entityTypes.enemy_sentinel= createEntityType(
					"Enemy Sentinel",
					[ENTITY_TAG.enemy],
					obj_enemySentinel,
					QUARTER_LAYER.instances
				);
				EnemySubmanager.entityTypeAppendEnemy(entityTypes.enemy_sentinel, 20);
				entityTypes.projectile_sentinelProjectile = createEntityType(
					"Projectile Sentinel",
					[ENTITY_TAG.projectile],
					obj_sentinelProjectile,
					QUARTER_LAYER.instances
				);
			
				entityTypes.enemy_triangle = createEntityType(
					"Enemy Triangle",
					[ENTITY_TAG.enemy],
					obj_enemyTriangle,
					QUARTER_LAYER.instances
				);
				EnemySubmanager.entityTypeAppendEnemy(entityTypes.enemy_triangle, 6);
				entityTypes.projectile_triangleProjectile = createEntityType(
					"Projectile Triangle",
					[ENTITY_TAG.projectile],
					obj_triangleProjectile,
					QUARTER_LAYER.instances
				);
			
				entityTypes.enemy_tower = createEntityType(
					"Enemy Tower",
					[ENTITY_TAG.enemy],
					obj_enemyTower,
					QUARTER_LAYER.instances
				);
				EnemySubmanager.entityTypeAppendEnemy(entityTypes.enemy_tower, 15);
			
				entityTypes.enemy_amalgam = createEntityType(
					"Enemy Amalgam",
					[ENTITY_TAG.enemy],
					obj_enemyAmalgam,
					QUARTER_LAYER.instances
				);
				EnemySubmanager.entityTypeAppendEnemy(entityTypes.enemy_amalgam, 20);
				
				#region Misc. (but more fit in here, than in props)
				
					entityTypes.enemy_enemySpawn = createEntityType(
						"Enemy Spawn",
						[],
						obj_enemySpawn,
						QUARTER_LAYER.instances
					);
					EventManager.entity.appendTriggerable(entityTypes.enemy_enemySpawn, function(instI) {
						with (instI) {
							instI.isSpawning = true;
						}
					});
				
				#endregion
				
			#endregion
			
			#region Props
			
				entityTypes.prop_doorCollision = createEntityType(
					"Prop Door Collision",
					[ENTITY_TAG.prop],
					obj_collisionDoor,
					QUARTER_LAYER.instances
				);
				entityTypes.prop_doorCollision.onCollisionEvent = function(collisionI, instI, colliderInstI) {
					if (colliderInstI.id == TAGGED_MEMBER_INST.id && PartyManager.DEBUG_keys > 0) {
						instance_destroy(instI);
						PartyManager.DEBUG_keys--;
					}
				}
			
				entityTypes.prop_breakableCollision = createEntityType(
					"Prop Breakable Collision",
					[ENTITY_TAG.prop],
					obj_collisionBreakable,
					QUARTER_LAYER.instances
				);
				
				entityTypes.prop_attributePerkStamina = createEntityType(
					"Attribute Perk Stamina",
					[],
					obj_attributePerkStamina,
					QUARTER_LAYER.instances
				);
				
				entityTypes.prop_attributePerkHlth= createEntityType(
					"Attribute Perk Health",
					[],
					obj_attributePerkHlth,
					QUARTER_LAYER.instances
				);
				
				entityTypes.prop_collectableKey = createEntityType(
					"Collectable Key",
					[],
					obj_collectableKey,
					QUARTER_LAYER.instances
				);
				
				entityTypes.prop_currencyBundle = createEntityType(
					"Currency Bundle",
					[],
					obj_currencyBundle,
					QUARTER_LAYER.instances
				);
				
				entityTypes.prop_healthPickup = createEntityType(
					"Health Pickup",
					[],
					obj_healthPickup,
					QUARTER_LAYER.instances
				);
				
				entityTypes.prop_boughtCollectable = createEntityType(
					"Bought Collectable",
					[],
					obj_boughtCollectable,
					QUARTER_LAYER.instances
				);
				
				entityTypes.prop_currencyExchanger = createEntityType(
					"Currency Exchanger",
					[],
					obj_currencyExchanger,
					QUARTER_LAYER.instances
				);
				
				entityTypes.prop_healthExchanger = createEntityType(
					"Health Exchanger",
					[],
					obj_healthExchanger,
					QUARTER_LAYER.instances
				);
			
			#endregion
			
		},
		
		instantiateEntity: function(typeI, xI, yI, structI = {}, instantiateInfoI = {}, blueprintI = undefined) {
			structI.effectResistance = array_create(EFFECT_TYPE_AMOUNT, 0);
			structI.effectMultiplier = array_create(EFFECT_TYPE_AMOUNT, 1.0);
			structI.effectStacks = array_create(EFFECT_TYPE_AMOUNT, 0);
			structI.effectDurations = array_create(EFFECT_TYPE_AMOUNT, -1);
			structI.effectExtraInfo = array_create(EFFECT_TYPE_AMOUNT, {});
			structI.effectInfo = array_create(EFFECT_TYPE_AMOUNT, {});
			structI.blueprint = blueprintI;
			structI.entityType = typeI;
			structI.isTrashed = false;
			var newInst = typeI.instantiate(typeI, xI, yI, structI, instantiateInfoI);
			var curTags = typeI.tags;
			for (var i = 0; i < array_length(curTags); i++) {
				ds_map_add(tagMapArr[curTags[i]], newInst.id, undefined);
			}
			return newInst;
		},
		defaultInstantiateFunc: function(typeI, xI, yI, structI, instantiateInfoI) {
			var newInst = instance_create_layer(xI, yI, QuarterManager.layers[typeI.defaultLayer], typeI.defaultObj, structI);
			if (typeI.extraInstantiateFunc != undefined)
				typeI.extraInstantiateFunc(xI, yI, structI, instantiateInfoI);
			return newInst;
		},
		defaultConstructMapInfoExtraFunc: function(idI, typeI, xI, yI, structI, extraInfoI) {
			return {};
		},
		destroyEntity: function(instI) {
			instI.isTrashed = true;
		},
		entityBaseCleanUpEvent: function(instI) {
			var curTags = instI.entityType.tags;
			for (var i = 0; i < array_length(curTags); i++) {
				ds_map_delete(tagMapArr[curTags[i]], instI.id);
			}
			InterfaceManager.deassignAllInterfaces(instI);
		},
		
		entityTypeHasTag: function(entityTypeI, tagI) {
			return array_contains(entityTypeI.tags, tagI);
		},
		entityHasTag: function(entityI, tagI) {
			return entityTypeHasTag(entityI.type, tagI);
		},
		instEntityHasTag: function(instI, tagI) {
			return entityTypeHasTag(instI.entityType, tagI);
		},
		
		createEvent: function() {
			function EntitySample() constructor {
				_entityTags = [];
				_noEntityTags = [];
				_entityTypes = [];
				_interfaces = [];
				entityTags = function() {
					for (var i = 0; i < argument_count; i++) {
						array_push(_entityTags, argument[i]);
					}
					return self;
				}
				noEntityTags = function() {
					for (var i = 0; i < argument_count; i++) {
						array_push(_noEntityTags, argument[i]);
					}
					return self;
				}
				interfaces = function() {
					for (var i = 0; i < argument_count; i++) {
						array_push(_interfaces, argument[i]);
					}
					return self;
				}
				includesEntityType = function(entityTypeI) { // Doesn't count interfaces
					for (var i = 0; i < array_length(_noEntityTags); i++) {
						if (entityTypeHasTag(entityTypeI, _noEntityTags[i]))
							return false;
					}
					
					for (var i = 0; i < array_length(_entityTags); i++) {
						if (entityTypeHasTag(entityTypeI, _entityTags[i]))
							return true;
					}
					for (var i = 0; i < array_length(_entityTypes); i++) {
						if (entityTypeI == _entityTypes[i])
							return true;
					}
					return false;
				}
				includesInst = function(instI) {
					var curEntityType = instI.entityType;
					for (var i = 0; i < array_length(_noEntityTags); i++) {
						if (EntityManager.entityTypeHasTag(curEntityType, _noEntityTags[i]))
							return false;
					}
					
					for (var i = 0; i < array_length(_entityTags); i++) {
						if (EntityManager.entityTypeHasTag(curEntityType, _entityTags[i])) {
							return true;
						}
					}
					for (var i = 0; i < array_length(_entityTypes); i++) {
						if (curEntityType == _entityTypes[i])
							return true;
					}
					for (var i = 0; i < array_length(_interfaces); i++) {
						if (_interfaces[i].hasInterface(instI))
							return true;
					}
					return false;
				}
			}
			initializeEntityTypes();
			enemySubmanager.createEvent();
			effectSubmanager.createEvent();
		},
		gameplayStartEvent: function() {
			initializeTagMaps();
		},
		preDrawEvent: function() {
			
			for (var i = 0; i < instance_number(pObj_entityParent); i++) {
				var curInst = instance_find(pObj_entityParent, i++);
				if (curInst.isTrashed) {
					instance_destroy(curInst);
					entityBaseCleanUpEvent(curInst);
					if (curInst.blueprint != undefined) {
						curInst.blueprint.mapInfo.wasDestroyed = true;
					}
				}
			}
		},
		
		tagMapArr: array_create(10),
		initializeTagMaps: function() {
			tagMapArr[ENTITY_TAG.enemy] = ds_map_create();
			tagMapArr[ENTITY_TAG.prop] = ds_map_create();
			tagMapArr[ENTITY_TAG.partyMember] = ds_map_create();
		},
		
		constructInstTargetList: function(entityTagsI, entityTypesI, interfaceMapsI, objectIndexesI) {
			return {
				entityTags: entityTagsI ?? [],
				entityTypes: entityTypesI ?? [],
				interfaceMaps: interfaceMapsI ?? [],
				objectIndexes: objectIndexesI ?? [],
				deletedMap: ds_map_create()
			}
		},
		cleanupInstTargetList: function(targetListI) {
			ds_map_destroy(targetListI.deletedMap);
		},
		instTargetListForeach: function(targetListI, functionI, extraInfoI = {}) {
			var traversedMap = ds_map_create();
			for (var i = 0; i < array_length(targetListI.entityTags); i++) {
				var curTag = targetListI.entityTags[i];
				var curMapKeys = ds_map_keys_to_array(tagMapArr[curTag]);
				for (var j = 0; j < array_length(curMapKeys); j++) {
					var curInst = curMapKeys[j];
					if (!instance_exists(curInst) ||
						ds_map_exists(traversedMap, curInst.id) || 
						ds_map_exists(targetListI.deletedMap, curInst.id)) 
						continue;
					
					curInst._targetListRemoved = false;
					functionI(curInst, extraInfoI);
					if (!instance_exists(curInst)) continue;
					if (curInst._targetListRemoved) {
						ds_map_add(targetListI.deletedMap, curInst.id, pointer_null);
					}
					ds_map_add(traversedMap, curInst.id, pointer_null);
				}
			}
			for (var i = 0; i < array_length(targetListI.interfaceMaps); i++) {
				var curInterfaceMap = targetListI.interfaceMaps[i];
				var curMapKeys = ds_map_keys_to_array(curInterfaceMap);
				for (var j = 0; j < ds_map_size(curInterfaceMap); j++) {
					
					var curInst = curInterfaceMap[?curMapKeys[j]].instance;
					if (!instance_exists(curInst) ||
						ds_map_exists(traversedMap, curInst.id) || 
						ds_map_exists(targetListI.deletedMap, curInst.id)) 
						continue;
					
					curInst._targetListRemoved = false;
					functionI(curInst, extraInfoI);
					if (!instance_exists(curInst)) continue;
					if (curInst._targetListRemoved) {
						ds_map_add(targetListI.deletedMap, curInst.id, pointer_null);
					}
					ds_map_add(traversedMap, curInst.id, pointer_null);
				}
			}
			for (var i = 0; i < array_length(targetListI.objectIndexes); i++) {
				var curObject = targetListI.objectIndexes[i];
				for (var j = 0; j < instance_number(curObject); j++) {
					
					var curInst = instance_find(curObject, j);
					if (!instance_exists(curInst) ||
						ds_map_exists(traversedMap, curInst.id) || 
						ds_map_exists(targetListI.deletedMap, curInst.id)) 
						continue;
					
					curInst._targetListRemoved = false;
					functionI(curInst, extraInfoI);
					if (!instance_exists(curInst)) continue;
					if (curInst._targetListRemoved) {
						ds_map_add(targetListI.deletedMap, curInst.id, pointer_null);
					}
					ds_map_add(traversedMap, curInst.id, pointer_null);
				}
			}
			ds_map_destroy(traversedMap);
		},
		instTargetListRemove: function(instI) {
			with (instI) {
				_targetListRemoved = true;
			}
		},
		
		#region Blueprint
		
		getEntityBlueprint: function(blueprintIDI) {
			var curQuarterBlueprint = QuarterManager.getCurrentQuarter().blueprint;
			
			return QuarterConstructionSubmanager.blueprintReferencing.findBlueprintOfArrayByID(
				curQuarterBlueprint.entityArr,
				blueprintIDI
			);
		},
		
		executeQuarterBlueprint: function(quarterIDI, transitionExtraInfoI) {
			var curQuarter = QuarterManager.getQuarter(quarterIDI);
			for (var i = 0; i < array_length(curQuarter.blueprint.entityArr); i++) {
				var curEntity = curQuarter.blueprint.entityArr[i];
				var _e = curEntity;
				if (_e.extraInfo.mapRespawns || !_e.mapInfo.wasDestroyed) {
					var newInst = instantiateEntity(_e.type, _e.x, _e.y, _e.struct, _e.extraInfo, _e);
					_e.mapInfo.instance = newInst;
				}
			}
			//show_debug_message(curQuarter.blueprint.hordeArr);
		},
		
		constructionFirstRequestEvent: function() {
			constructQuarterBlueprintInfo(QuarterConstructionSubmanager.targetQuarterBlueprint);
		},
		
		constructQuarterBlueprintInfo: function(blueprintI) {
			blueprintI.entityArr = [];
			enemySubmanager.constructQuarterBlueprintInfo(blueprintI);
		},
		
		constructEntityExtraInfo_empty: function() {
			return {
				mapRespawns: false
			};
		},
		appendEntityExtraInfo: {
			mapRespawns: function(extraInfoI) {
				extraInfoI.mapRespawns = true;
			}
		},
		
		hlg_addEntityBlueprint: function(idI, typeI, xI, yI, structI, extraInfoI = undefined) {
			extraInfoI ??= constructEntityExtraInfo_empty();
			var newEntity = {
				id: idI,
				type: typeI,
				x: xI, y: yI,
				struct: structI,
				extraInfo: extraInfoI,
				mapInfo: {
					wasDestroyed: false,
					extra: typeI.constructMapInfoExtra(idI, typeI, xI, yI, structI, extraInfoI)
				}
			};
			array_push(QuarterConstructionSubmanager.targetQuarterBlueprint.entityArr, newEntity);
			return newEntity;
		},
		
		#endregion
		
		/*
		@EFFECT_SUBMANAGER
		*/
		effectSubmanager: {
			effectTypes: array_create(EFFECT_TYPE_AMOUNT, undefined),
			createEvent: function() {
				initializeTypes();
			},
			stepEffect: function(instI, effectI) {
				var curEffectType = effectTypes[effectI];
				curEffectType.stepEvent(instI);
				if (curEffectType.hasDuration) {
					instI.effectDurations[effectI]--;
					if (instI.effectDurations[effectI] == 0) {
						EffectSubmanager.clearEffectStacks(effectI, instI);
					}
				}
			},
			drawEffect: function(instI, effectI) {
				var curEffectType = effectTypes[effectI];
				curEffectType.drawEvent(instI);
			},
			initializeTypes: function() {
				var constructType = function(nameI, hasDurationI, entitySampleI) {
					return {
						name: nameI,
						hasDuration: hasDurationI,
						entitySample: entitySampleI,
						effectStartEvent: function() {},
						effectEndEvent: function() {},
						stepEvent: function() {},
						drawEvent: function() {},
						healthInterface: undefined
					}
				}
				var appendHealthInterface = function(typeI) {
					typeI.healthInterface = {
						receiveDamageExtra: function(instI, dmgI, extraInfoI) {}
					}
				}
				
				#region Stun
					effectTypes[EFFECT_TYPE.stun] = constructType(
						"Stun", false,
						new EntityManager.EntitySample().entityTags(ENTITY_TAG.enemy, ENTITY_TAG.partyMember)
					);
					effectTypes[EFFECT_TYPE.stun].effectStartEvent = function(instI) {
						instI.isStunned = true;
						instI.notifyStunStart();
					}
					effectTypes[EFFECT_TYPE.stun].effectEndEvent = function(instI) {
						instI.isStunned = false;
						instI.notifyStunEnd();
					}
					effectTypes[EFFECT_TYPE.stun].stepEvent = function(instI) {
						EffectSubmanager.subtractEffectStacks(EFFECT_TYPE.stun, instI, 1);
					}
					effectTypes[EFFECT_TYPE.stun].drawEvent = function(instI) {
						draw_sprite(spr_stunned, 0, instI.x, instI.y);
					}
				#endregion
				
				#region Burn
					effectTypes[EFFECT_TYPE.burn] = constructType(
						"Burn", false,
						new EntityManager.EntitySample().interfaces(HealthInterface).noEntityTags(ENTITY_TAG.partyMember)
					);
					effectTypes[EFFECT_TYPE.burn].effectStartEvent = function(instI) {
						with (instI) {
							effectInfo[EFFECT_TYPE.burn] = {
								stackFrames: 25,
								stackFramesCur: 0
							}
						}
					}
					effectTypes[EFFECT_TYPE.burn].stepEvent = function(instI) {
						with (instI) {
							effectInfo[EFFECT_TYPE.burn].stackFramesCur++;
							if (effectInfo[EFFECT_TYPE.burn].stackFramesCur == effectInfo[EFFECT_TYPE.burn].stackFrames) {
								effectInfo[EFFECT_TYPE.burn].stackFramesCur = 0;
								audio_play_sound_at(snd_enemyHit, 0, 0, 0, 100, 0, 1, false, 0, 0.3, 0, 1.4+random(0.3));
								EffectSubmanager.subtractEffectStacks(EFFECT_TYPE.burn, instI, 1);
								HealthIFMonomanager.instReceiveDamage(
									instI, DMG_GRADUAL,
									HealthIFMonomanager.constructExtraInfo_ignoreDmgEffects()
								);
							}
						}
					}
					effectTypes[EFFECT_TYPE.burn].drawEvent = function(instI) {
						draw_sprite(spr_enemyFire, 0, instI.x, instI.y);
					}
					appendHealthInterface(effectTypes[EFFECT_TYPE.burn]);
					effectTypes[EFFECT_TYPE.burn].healthInterface.receiveDamageExtra = function(instI, dmgI, extraInfoI) {
						if (struct_exists(extraInfoI, "ignoreDmgEffects")) return;
						with (instI) {
							effectInfo[EFFECT_TYPE.burn].stackFramesCur = 0;
							EffectSubmanager.subtractEffectStacks(EFFECT_TYPE.burn, instI, dmgI);
							HealthIFMonomanager.instReceiveDamage(
								instI, dmgI*DMG_HIT,
								HealthIFMonomanager.constructExtraInfo_ignoreDmgEffects()
							);
						}
					}
				#endregion
				
				#region Zap
					effectTypes[EFFECT_TYPE.zap] = constructType(
						"zap", true,
						new EntityManager.EntitySample().interfaces(HealthInterface).noEntityTags(ENTITY_TAG.partyMember)
					);
					effectTypes[EFFECT_TYPE.zap].drawEvent = function(instI) {
						draw_sprite(spr_enemyElectrified, irandom(3), instI.x, instI.y);
					}
					appendHealthInterface(effectTypes[EFFECT_TYPE.zap]);
					effectTypes[EFFECT_TYPE.zap].healthInterface.receiveDamageExtra = function(instI, dmgI, extraInfoI) {
						if (struct_exists(extraInfoI, "ignoreDmgEffects")) return;
						with (instI) {
							var hlthIFInsts = ds_map_keys_to_array(HealthIFMonomanager.interfaceMap);
							for (var i = 0; i < array_length(hlthIFInsts); i++) {
								var curEnemy = hlthIFInsts[i];
								if (!instance_exists(curEnemy)) continue;
								if (
									curEnemy.id != id &&
									curEnemy.effectStacks[EFFECT_TYPE.zap] != 0
								) {
									HealthIFMonomanager.instReceiveDamage(
										curEnemy, dmgI/10*curEnemy.effectStacks[EFFECT_TYPE.zap],
										HealthIFMonomanager.constructExtraInfo_ignoreDmgEffects()
									);
								}
							}
						}
					}
				#endregion
				
				#region Radiant
					effectTypes[EFFECT_TYPE.radiant] = constructType(
						"Radiant", false,
						new EntityManager.EntitySample().entityTags(ENTITY_TAG.enemy)
					);
					effectTypes[EFFECT_TYPE.radiant].effectStartEvent = function(instI) {
						instI.speedMultiplier *= 1.5;
						instI.isRadiantStack++;
					}
					effectTypes[EFFECT_TYPE.radiant].effectEndEvent = function(instI) {
						instI.speedMultiplier /= 1.5;
						instI.isRadiantStack--;
					}
				#endregion
				
			},
			
			setEffectStack: function(effectI, instI, stacksI, extraInfoI = undefined) {
				var curEffectType = effectTypes[effectI];
				
				if (instI.effectStacks[effectI] == 0 && stacksI != 0) {
					curEffectType.effectStartEvent(instI);
					if (extraInfoI != undefined)
						instI.effectExtraInfo[effectI] = extraInfoI;
				} else if (instI.effectStacks[effectI] != 0 && stacksI <= 0)
					curEffectType.effectEndEvent(instI);
				
				instI.effectStacks[effectI] = max(0, stacksI);
				
			},
			
			addEffectStacks: function(effectI, instI, stacksI, durationI = undefined, extraInfoI = {}) {
				if (!instance_exists(instI)) return;
				var curEffectType = effectTypes[effectI];
				stacksI -= instI.effectResistance[effectI];
				if (stacksI <= 0) return;
				stacksI *= instI.effectMultiplier[effectI];
				
				setEffectStack(effectI, instI, instI.effectStacks[effectI]+stacksI, extraInfoI);
				if (durationI != undefined) instI.effectDurations[effectI] = max(durationI, instI.effectDurations[effectI]);
			},
			riseEffect: function(effectI, instI, stacksI, durationI = undefined, extraInfoI = {}) { // It doesn't add stacks if it's bigger than the maximum.
				if (!instance_exists(instI)) return;
				var curEffectType = effectTypes[effectI]
				stacksI -= instI.effectResistance[effectI];
				if (stacksI <= 0) return;
				stacksI *= instI.effectMultiplier[effectI];
				
				setEffectStack(effectI, instI, max(instI.effectStacks[effectI], stacksI), extraInfoI);
				if (durationI != undefined) instI.effectDurations[effectI] = max(durationI, instI.effectDurations[effectI]);
			},
			subtractEffectStacks: function(effectI, instI, stacksI) {
				if (!instance_exists(instI)) return;
				setEffectStack(effectI, instI, instI.effectStacks[effectI]-stacksI);
			},
			clearEffectStacks: function(effectI, instI) {
				if (!instance_exists(instI)) return;
				setEffectStack(effectI, instI, 0);
			}
			
		},
		
		/*
		@ENEMY_SUBMANAGER
		*/
		enemySubmanager: {
			
			hordeSubmanager: {
				constructQuarterBlueprintInfo: function(blueprintI) {
					blueprintI.hordeArr = array_create(HORDE_MAX_WAVEAMOUNT);
				},
				
				isHordeActive: false,
				activeHordeID: undefined,
				activeHorde: undefined,
				activeWaveCurIndex: 0,
				curRemainingEnemies: 0,
				DEBUG_startingWave: 0,
				startHorde: function(hordeIDI) {
					isHordeActive = true;
					activeHordeID = hordeIDI;
					activeHorde = QuarterManager.getCurrentQuarter().blueprint.hordeArr[hordeIDI];
					activeWaveCurIndex = 0;
					activeWaveCurIndex = DEBUG_startingWave;
					
					if (activeHorde.detectorStartID != undefined)
						EventManager.detectorFire(CURRENT_QBLUEPRINT.event.detectors[activeHorde.detectorStartID]);
						
					activeWaveIndex = 0;
					goToNextWave();
				},
				stopHorde: function() {
					isHordeActive = false;
					
					if (activeHorde.detectorEndID != undefined)
						EventManager.detectorFire(CURRENT_QBLUEPRINT.event.detectors[activeHorde.detectorEndID]);
						
				},
				goToNextWave: function() {
					if (activeWaveCurIndex == activeHorde.waveAmount) {
						stopHorde();
						return;
					}
					var curWave = activeHorde.waves[activeWaveCurIndex++];
					curRemainingEnemies = curWave.enemyAmount;
					for (var i = 0; i < curWave.enemyAmount; i++) {
						var curEnemy = curWave.enemies[i];
						var newEnemySpawn = EntityManager.instantiateEntity(
							ENTITY_TYPE.enemy_enemySpawn,
							curEnemy.x, curEnemy.y,
							{
								enemyEntityType: curEnemy.enemyEntityType,
								struct: curEnemy.enemyEntityStruct,
								enemyModifier: ENEMY_MODIFIER.none
							}
						);
						EventManager.entity.trigger(newEnemySpawn);
						newEnemySpawn.isSpawnedByHorde = true;
					}
				},
				notifyDefeat: function(defeatedEnemySpawnI) {
					var _eP = defeatedEnemySpawnI;
					curRemainingEnemies--;
					if (curRemainingEnemies == 0) {
						goToNextWave();
					}
				},
				
				#region Hologram functions
				
					hlg_addHordeBlueprint: function() {
						var curID = array_length(QuarterConstructionSubmanager.targetQuarterBlueprint.hordeArr);
						array_push(QuarterConstructionSubmanager.targetQuarterBlueprint.hordeArr,
							{
								id: curID,
								waves: [],
								waveAmount: 0,
								detectorStartID: undefined,
								detectorEndID: undefined
							}
						);
						return curID;
					},
					hlg_addHordeBlueprintByID: function(idI) {
						QuarterConstructionSubmanager.targetQuarterBlueprint.hordeArr[idI] = {
							id: idI,
							waves: [],
							waveAmount: 0,
							detectorStartID: undefined,
							detectorEndID: undefined
						};
						return QuarterConstructionSubmanager.targetQuarterBlueprint.hordeArr[idI];
					},
					hlg_addWaveToHordeBlueprint: function(hordeI) {
						var newWave = {
							enemies: [],
							enemyAmount: 0
						};
						array_push(
							hordeI.waves,
							newWave
						);
						hordeI.waveAmount++;
						return newWave;
					},
					hlg_addWaveToHordeBlueprintByID: function(hordeIDI) {
						var curHorde = QuarterConstructionSubmanager.targetQuarterBlueprint.hordeArr[hordeIDI];
						hlg_addWaveToHordeBlueprint(curHorde);
					},
					hlg_addEnemyToWave: function(waveI, entityTypeI, xI, yI, entityStructI) {
						array_push(waveI.enemies, {
							enemyEntityType: entityTypeI,
							enemyEntityStruct: entityStructI,
							x: xI,
							y: yI
						});
						waveI.enemyAmount++;
					},
					
					hlg_appendStartDetector: function(idI, eventIDI) {
						TARGET_QBLUEPRINT.hordeArr[idI].detectorStartID = eventIDI;
					},
					hlg_appendEndDetector: function(idI, eventIDI) {
						TARGET_QBLUEPRINT.hordeArr[idI].detectorEndID = eventIDI;
					},
				
					hlg_getHordeLayer: function(hordeIDI, waveIDI) {
						var hordeDigitStr = string(hordeIDI+1);
						var waveDigitStr = string(waveIDI+1);
						while (string_length(hordeDigitStr) < HORDE_LAYER_HORDEID_DIGITS) hordeDigitStr = "0"+hordeDigitStr;
						while (string_length(waveDigitStr) < HORDE_LAYER_WAVEID_DIGITS) waveDigitStr = "0"+waveDigitStr;
					
						if (layer_exists(HORDE_LAYER_NAME_0+hordeDigitStr+HORDE_LAYER_NAME_1+waveDigitStr))
							return layer_get_id(HORDE_LAYER_NAME_0+hordeDigitStr+HORDE_LAYER_NAME_1+waveDigitStr);
						else
							return undefined;
					}
				
				#endregion
			},
			
			createEvent: function() {},
			
			constructQuarterBlueprintInfo: function(blueprintI) {
				hordeSubmanager.constructQuarterBlueprintInfo(blueprintI);
			},
			
			entityTypeAppendEnemy: function(typeI, hlthI) {
				typeI.isEnemy = true;
				typeI.baseMaxHlth = hlthI;
				typeI.onDefeat = onDefeatDefaultFunc;
				typeI.instantiate = enemyInstantiateFunc;
			},
			enemyInstantiateFunc: function(typeI, xI, yI, structI, instantiateInfoI) {
				structI.hlthMultiplier = 1.0;
				if (instantiateInfoI.enemyModifier != ENEMY_MODIFIER.none)
					structI.hlthMultiplier = 1.5;
				var newInst = instance_create_layer(xI, yI, QuarterManager.layers[typeI.defaultLayer], typeI.defaultObj, structI);
				
				if (instantiateInfoI.enemyModifier != ENEMY_MODIFIER.none) {
					switch (instantiateInfoI.enemyModifier) {
						case ENEMY_MODIFIER.radiant:
							EffectSubmanager.addEffectStacks(EFFECT_TYPE.radiant, newInst, 1.0);
							break;
					}
				}
					
				if (typeI.extraInstantiateFunc != undefined)
					typeI.extraInstantiateFunc(xI, yI, structI, instantiateInfoI);
				return newInst;
			},
			
			ifHlthOnDeathDefaultFunc: function(instI) {
				show_debug_message("KILLED "+string(delta_time));
				defeatEnemy(instI);
			},
			onDefeatDefaultFunc: function(instI) {
				instance_destroy(instI);
			},
			
			defeatEnemy: function(instI) {
				if (instI.isSpawnedByEnemySpawn) {
					notifyDefeatToEnemySpawn(instI.enemySpawn);
				}
				instI.entityType.onDefeat(instI);
			},
			
			notifyDefeatToEnemySpawn: function(enemySpawnI) {
				if (enemySpawnI.isSpawnedByHorde) {
					HordeSubmanager.notifyDefeat(enemySpawnI);
				}
			},
			
			// OBSERVATION_ENEMY001: You should both mitigate the enemy damaging functions to the health interface and organize them to not fucking suck.
			// OBSERVATION_ENTITY004: You should refactor how buffs are applied to enemies.
			enemyDmgExtraInfo: {
				construct: function() {
					return {
						
					}
				}
			},
			damageEnemy: function(enemyI, dmgI, extraInfoI = {}) {
				if (!instance_exists(enemyI)) return;
				audio_play_sound_at(snd_enemyHit, 0, 0, 0, 100, 0, 1, false, 0, 0.2, 0, 0.8+random(0.3));
				HealthIFMonomanager.instReceiveDamage(enemyI, dmgI, extraInfoI);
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
					targetList: undefined,
					hitFunction: undefined,
					startDefault: function(hitFramesI, hitBoxI, directionI, targetListI, hitFunctionI) {
						if (canBeDoneStack == 0) {
							isBeingDone = true;
							hitFrames = hitFramesI;
							hitFramesCur = 0;
							hitBox = hitBoxI;
							direction = directionI;
							targetList = targetListI;
							hitFunction = hitFunctionI;
							curSlashInst = instance_create_layer( // OBSERVATION_ACTIONOBJECT005: The slash action object's collision should be detected not with an instance, but with computation geometry.
								_p.x, _p.y,
								QuarterManager.getLayer(QUARTER_LAYER.instances),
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
						ActionObjectManager.slash.stop(self);
					}
				}
			},
			step: function(slashI) {
				var _foreach = function(instI, extraInfoI) {
					with (extraInfoI.instance) {
						if (place_meeting(x, y, instI)) {
							extraInfoI.slash.hitFunction(instI);
							EntityManager.instTargetListRemove(instI);
						}
					}
				}
				with (slashI) {
					if (isBeingDone) {
						curSlashInst.x = slashI._p.x;
						curSlashInst.y = slashI._p.y;
						with (curSlashInst) {
							image_angle = direction;
							EntityManager.instTargetListForeach(slashI.targetList, _foreach, {
								slash: slashI,
								instance: id
							});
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
					EntityManager.cleanupInstTargetList(targetList);
					instance_destroy(curSlashInst);
				}
			}
		},
		rail: {
			constructConfig: function(onStartI = undefined, onEntityHitI = undefined, onCollisionHitI = undefined, onStopI = undefined, onSegmentFinishI = undefined) {
				return {
					onStart: onStartI ?? function() {},
					onEntityHit: onEntityHitI ?? function() {},
					onCollisionHit: onCollisionHitI ?? function() {},
					onStop: onStopI ?? function() {},
					onSegmentFinish: onSegmentFinishI ?? function() {}
				};
			},
			hasCurRailStopped: undefined,
			start: function(configI, entitySampleI, xI, yI, directionI, widthI = 0, extraInfoI = {}, distanceI = -1, isManagedI = false) {
				var newRail = {
					direction: directionI,
					x: xI, y: yI,
					entitySample: entitySampleI ?? new EntityManager.EntitySample(),
					distance: distanceI,
					isManaged: isManagedI,
					config: configI,
					extraInfo: extraInfoI
				}
				var curDist = 0;
				hasCurRailStopped = false;
				var collidedMap = ds_map_create();
				while (!hasCurRailStopped) {
					var x1 = xI+dcos(directionI)*curDist;
					var x2 = xI+dcos(directionI)*(curDist+DEFAULT_RAIL_CHUNK_SIZE);
					var y1 = yI-dsin(directionI)*curDist;
					var y2 = yI-dsin(directionI)*(curDist+DEFAULT_RAIL_CHUNK_SIZE);
					
					if (x1 > room_width || x1 < 0 || y1 > room_height || y1 < 0) {
						newRail.endX = x1;
						newRail.endY = y1;
						stop(newRail);
						break;
					}
					
					/*var _entityForeach = function(entityI, extraInfoI) {
						collision_line_list()
						if (collision_line()
					}*/
					
					var collidedEntities = [];
					var collidedEntitiesList = ds_list_create();
					collision_line_list(x1, y1, x2, y2, [pObj_entityParent, obj_collision], true, true, collidedEntitiesList, true);
					for (var i = 0; i < ds_list_size(collidedEntitiesList); i++) {
						array_push(collidedEntities, collidedEntitiesList[|i])
					}
					ds_list_destroy(collidedEntitiesList);
					
					for (var i = 0; i < array_length(collidedEntities); i++) {
						var curInst = collidedEntities[i];
						if (curInst.object_index = obj_collision || object_is_ancestor(curInst.object_index, obj_collision)) {
							var distSubtract = 0;
							while (collision_line(newRail.x, newRail.y, x2, y2, obj_collision, true, false)) {
								distSubtract++;
								var x2 = xI+dcos(directionI)*(curDist+DEFAULT_RAIL_CHUNK_SIZE-distSubtract);
								var y2 = yI-dsin(directionI)*(curDist+DEFAULT_RAIL_CHUNK_SIZE-distSubtract);
								// if (distSubtract > 1000) show_debug_message("FROZE :(");
							}
							newRail.endX = x2;
							newRail.endY = y2;
							if (collision_point(x2+1, y2, obj_collision, false, false))
								newRail.config.onCollisionHit(newRail, 1, 0);
							else if (collision_point(x2-1, y2, obj_collision, false, false))
								newRail.config.onCollisionHit(newRail, -1, 0);
							else if (collision_point(x2, y2+1, obj_collision, false, false))
								newRail.config.onCollisionHit(newRail, 0, 1);
							else //if (collision_point(x2, y2-1, obj_collision, false, false))
								newRail.config.onCollisionHit(newRail, 0, -1);
							
							if (hasCurRailStopped) break;
						}else if (object_is_ancestor(curInst.object_index, pObj_entityParent) && !ds_map_exists(collidedMap, curInst.id)) {
							ds_map_add(collidedMap, curInst.id, pointer_null);
							if (newRail.entitySample.includesInst(curInst)) {
								var distSubtract = 0;
								while (collision_line(newRail.x, newRail.y, x2, y2, curInst, true, false)) {
									distSubtract++;
									var x2 = xI+dcos(directionI)*(curDist+DEFAULT_RAIL_CHUNK_SIZE-distSubtract);
									var y2 = yI-dsin(directionI)*(curDist+DEFAULT_RAIL_CHUNK_SIZE-distSubtract);
									// if (distSubtract > 1000) show_debug_message("FROZE :(");
								}
								newRail.endX = x2;
								newRail.endY = y2;
								newRail.config.onEntityHit(newRail, curInst);
							}
							if (hasCurRailStopped) break;
						}
					}
					if (hasCurRailStopped) break;
				
					var collidedCollisions = [];
					var collidedShields = [];
					
					curDist += DEFAULT_RAIL_CHUNK_SIZE;
				}
				
				ds_map_destroy(collidedMap);
				return newRail;
			},
			step: function() {
				
			},
			stop: function(railI) {
				railI.config.onSegmentFinish(railI, railI.x, railI.y, railI.endX, railI.endY);
				railI.config.onStop(railI);
				hasCurRailStopped = true;
			}
		},
		explosion: {
			isCurExplosionStopped: false,
			constructConfig: function(onStartI, onEntityHitI, onSegmentFinishI, onStopI) {
				return {
					onStart: onStartI ?? function() {},
					onEntityHit: onEntityHitI ?? function() {},
					onSegmentFinish: onSegmentFinishI ?? function() {},
					onStop: onStopI ?? function() {}
				}
			},
			start: function(configI, entitySampleI, xI, yI, directionI, arcI, distanceI, extraInfoI, isManagedI = false) {
				var newExplosion = {
					config: configI,
					entitySample: entitySampleI,
					x: xI, y: yI,
					direction: directionI,
					arc: arcI,
					distance: distanceI,
					extraInfo: extraInfoI,
					isManaged: isManagedI,
					isStopped: false
				}
				
				var targetMap = ds_map_create();
				
				// isCurExplosionStopped = true;
				var _angle1 = (directionI-arcI/2)%360;
				var _angle2 = (directionI+arcI/2)%360;
				/*while (_angle1 < 0) _angle1 += 360;
				while (_angle2 < 0) _angle2 += 360;*/
				
				var _list = ds_list_create();
				collision_circle_list(newExplosion.x, newExplosion.y, newExplosion.distance, [
					pObj_entityParent, obj_collision
				], true, true, _list, true);
					
				var collidedInsts = [];
				for (var i = 0; i < ds_list_size(_list); i++) {
					array_push(collidedInsts, _list[|i]);
				}
				ds_list_destroy(_list);
				
				var segmentStack = [[_angle1, _angle2]];
				show_debug_message("Explosion Info");
					
				var count = 0;
				while (array_length(segmentStack) != 0) {
					var curSegment = array_pop(segmentStack);
					_angle1 = curSegment[0];
					_angle2 = curSegment[1];
					while (_angle1 < 0) _angle1 += 360;
					while (_angle2 < 0) _angle2 += 360;
					show_debug_message("");
					show_debug_message(_angle1);
					show_debug_message(_angle2);
					newExplosion.isStopped = false;
					
					var finishAngle1 = _angle1;
					var finishAngle2 = _angle2;
					var finishDist = newExplosion.distance;
					for (var i = 0; i < array_length(collidedInsts); i++) {
						var curInst = collidedInsts[i];
						var curAngle = point_direction(newExplosion.x, newExplosion.y, curInst.x, curInst.y);
						
						if (_angle1 == _angle2 || (angle_difference2(_angle1, curAngle) < newExplosion.arc)) {
							if (
							!ds_map_exists(targetMap, curInst.id) &&
							object_is_ancestor(curInst.object_index, pObj_entityParent) && newExplosion.entitySample.includesInst(curInst)) {
								var _curDist = point_distance(newExplosion.x, newExplosion.y, curInst.x, curInst.y);
								newExplosion.config.onEntityHit(newExplosion, curInst, _curDist);
								ds_map_add(targetMap, curInst.id, pointer_null);
								if (newExplosion.isStopped) {
									count++;
									show_debug_message("BLOCKEDED");
									var blockAngle1 = point_direction(newExplosion.x, newExplosion.y, curInst.bbox_left, curInst.bbox_top);
									var blockAngle2 = point_direction(newExplosion.x, newExplosion.y, curInst.bbox_right, curInst.bbox_top);
									var blockAngle3 = point_direction(newExplosion.x, newExplosion.y, curInst.bbox_left, curInst.bbox_bottom);
									var blockAngle4 = point_direction(newExplosion.x, newExplosion.y, curInst.bbox_right, curInst.bbox_bottom);
									var blockedArcAngleStart = min(blockAngle1, blockAngle2, blockAngle3, blockAngle4);
									var blockedArcAngleEnd = max(blockAngle1, blockAngle2, blockAngle3, blockAngle4);
									if (angle_difference(blockedArcAngleEnd, blockedArcAngleStart) < 0) {
										var _blockedArcAngle = blockedArcAngleEnd;
										blockedArcAngleEnd = blockedArcAngleStart;
										blockedArcAngleStart = _blockedArcAngle;
									}
									finishAngle1 = blockedArcAngleStart;
									finishAngle2 = blockedArcAngleEnd;
									finishDist = _curDist;
									if (angle_between(_angle1, _angle2, blockedArcAngleStart)) {
										array_push(segmentStack, [_angle1, blockedArcAngleStart])
									}else {
										finishAngle1 = _angle1;
									}
									if (angle_between(_angle1, _angle2, blockedArcAngleEnd)) {
										array_push(segmentStack, [blockedArcAngleEnd, _angle2])
									}else {
										finishAngle2 = _angle2;
									}
									break;
								}
							}
						}
					}
					newExplosion.config.onSegmentFinish(newExplosion, finishAngle1, finishAngle2, finishDist);
					if (count >= 5) break;
				}
				
				ds_map_destroy(targetMap);
				
				newExplosion.config.onStop(newExplosion);
			},
			stop: function() {
				
			}
		}
	},
	
	hudManager: {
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
			
			for (var i = 0; i < instance_number(pObj_enemyParent); i++) {
				var curEnemy = instance_find(pObj_enemyParent, i);
				if (!curEnemy.DEBUG_isInvisible) DEBUG_drawBar(
					curEnemy.x - 20,
					curEnemy.y - 40,
					40,
					6, c_green, curEnemy.ifHlth.curHlth/curEnemy.ifHlth.maxHlth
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
			
			var curMember = PartyManager.taggedMember;
			
			draw_set_alpha(0.5);
			draw_set_colour(c_black);
			draw_rectangle(10, 10, 10+68-1, 10+48-1, false);
			draw_set_alpha(1.0);
			draw_sprite_ext(
				curMember.logoSpr, 0,
				10, 10,
				2.0, 2.0, 0, c_white, 1.0
			);
			DEBUG_drawBar(90, 10, 150, 15, c_green, PartyManager.taggedMember.hlth/PartyManager.taggedMember.hlthMax);
			DEBUG_drawBar(90, 34, 150, 15, c_orange, PartyManager.taggedMember.stamina/PartyManager.taggedMember.staminaMax);
			
			var curIndex = 0;
			for (var i = PartyManager.taggedMemberIndex+1; (i % PartyManager.curPartySize) != PartyManager.taggedMemberIndex; i++) {
				if (i == PartyManager.curPartySize) i = 0;
				if (i != PartyManager.taggedMemberIndex) {
					var curMemberItem = PartyManager.curParty[i];
					var curX = 260+curIndex*120;
				
					draw_sprite(curMemberItem.logoSpr, 0, curX, 10);
					DEBUG_drawBar(curX+36, 10, 54, 8, c_green, curMemberItem.hlth/curMemberItem.hlthMax);
					DEBUG_drawBar(curX+36, 24, 54, 8, c_orange, curMemberItem.stamina/curMemberItem.staminaMax);
					curIndex++;
				}
			}
			
			// Key drawing
			var keyY = 64;
			for (var i = 0; i < PartyManager.DEBUG_keys; i++) {
				draw_sprite(spr_hudKey, 0, BASE_RESOLUTION_WIDTH-20-i*20, keyY);
			}
			
			// Point and Currency drawing
			var currencyLogoX = 16;
			var staticCurrencyY = 16;
			var scaledCurrencyY = 40;
			var currencyTextX = 30;
			draw_sprite(spr_currency, 0, BASE_RESOLUTION_WIDTH-currencyLogoX, staticCurrencyY);
			draw_sprite(spr_points, 0, BASE_RESOLUTION_WIDTH-currencyLogoX, scaledCurrencyY);
			draw_set_font(ft_default);
			draw_set_color(c_aqua);
			draw_text(BASE_RESOLUTION_WIDTH-currencyTextX-string_width(string(PartyManager.currency)), staticCurrencyY-string_height("a")/2, PartyManager.currency);
			draw_set_color(c_fuchsia);
			draw_text(BASE_RESOLUTION_WIDTH-currencyTextX-string_width(string(PartyManager.points)), scaledCurrencyY-string_height("a")/2, PartyManager.points);
		}
	},
	
	collisionManager: {
		
		instantiateCollision: function(x1I, y1I, x2I, y2I, isActiveI = true, visibleI = true) {
			return GameplaySupermanager.instanceCreateLayer(
				x1I, y1I, QUARTER_LAYER.instances, obj_collision,
				{
					image_xscale: (x2I - x1I) / sprite_get_width(spr_collision),
					image_yscale: (y2I - y1I) / sprite_get_height(spr_collision),
					visible: visibleI,
					isActive: isActiveI
				}
			);
		},
		instantiateCollisionSprite: function(x1I, y1I, x2I, y2I, spriteI, isActiveI = true, visibleI = true) {
			return GameplaySupermanager.instanceCreateLayer(
				x1I, y1I, QUARTER_LAYER.instances, obj_collision,
				{
					image_xscale: (x2I - x1I) / sprite_get_width(spr_collision),
					image_yscale: (y2I - y1I) / sprite_get_height(spr_collision),
					visible: visibleI,
					sprite_index: spriteI,
					isActive: isActiveI
				}
			);
		},
		
		defaultEventFunction: function(collisionI, instI, colliderInstI) {
			
		},
		constructCollisionListener: function(instI) {
			return {
				instance: instI,
				onCollisionBeforeEvent: defaultEventFunction,
				onCollisionAfterEvent: defaultEventFunction
			}
		},
		setInstanceNotifier: function(collisionI, instI) {
			collisionI.notifiedInst = instI;
			instI.collisionListener = constructCollisionListener(instI);
		},
		
		#region Blueprint
		executeQuarterBlueprint: function(quarterIDI, transitionExtraInfoI) {
			var curQuarter = QuarterManager.getQuarter(quarterIDI);
			for (var i = 0; i < array_length(curQuarter.blueprint.collisionArr); i++) {
				var curCollision = curQuarter.blueprint.collisionArr[i];
				curCollision.mapInfo.instance = instantiateCollisionSprite(curCollision.x1, curCollision.y1, curCollision.x2, curCollision.y2, curCollision.sprite, curCollision.isActive);
			}
			for (var i = 0; i < array_length(curQuarter.blueprint.holeArr); i++) {
				var curHole = curQuarter.blueprint.holeArr[i];
				curHole.mapInfo.instance = instance_create_layer(curHole.x1, curHole.y1, QuarterManager.layers[QUARTER_LAYER.instances], obj_hole, {
					image_xscale: (curHole.x2 - curHole.x1) / sprite_get_width(spr_collisionHole),
					image_yscale: (curHole.y2 - curHole.y1) / sprite_get_height(spr_collisionHole)
				});
			}
		},
		constructionFirstRequestEvent: function() {
			constructQuarterBlueprintInfo(QuarterConstructionSubmanager.targetQuarterBlueprint);
		},
		constructQuarterBlueprintInfo: function(blueprintI) {
			blueprintI.collisionArr = [];
			blueprintI.holeArr = [];
		},
		constructCollisionBlueprint: function(x1I, y1I, x2I, y2I, isActiveI = true, spriteI = spr_collision) {
			return {
				x1: x1I,
				y1: y1I,
				x2: x2I,
				y2: y2I,
				isActive: isActiveI,
				sprite: spriteI,
				mapInfo: {
					instance: undefined
				}
			}
		},
		hlg_addCollisionBlueprint: function(x1I, y1I, x2I, y2I, isActiveI) {
			var newID = array_length(QuarterConstructionSubmanager.targetQuarterBlueprint.collisionArr);
			array_push(
				QuarterConstructionSubmanager.targetQuarterBlueprint.collisionArr,
				constructCollisionBlueprint(x1I, y1I, x2I, y2I, isActiveI)
			);
			return newID;
		},
		hlg_addCollisionBlueprint_toggleable: function(x1I, y1I, x2I, y2I, isActiveI) {
			var newID = array_length(QuarterConstructionSubmanager.targetQuarterBlueprint.collisionArr);
			array_push(
				QuarterConstructionSubmanager.targetQuarterBlueprint.collisionArr,
				constructCollisionBlueprint(x1I, y1I, x2I, y2I, isActiveI, spr_collisionToggleable)
			);
			return newID;
			
		},
		hlg_addHole: function(x1I, y1I, x2I, y2I) {
			var newID = array_length(QuarterConstructionSubmanager.targetQuarterBlueprint.holeArr);
			array_push(
				QuarterConstructionSubmanager.targetQuarterBlueprint.holeArr,
				constructCollisionBlueprint(x1I, y1I, x2I, y2I)
			);
			return newID;
		}
		#endregion
	},
	
	eventManager: {
		detectorTypes: {},
		actionTypes: {},
		
		createEvent: function() {
			initializeTypes();
		},
		
		stepEvent: function() {
			var curQuarterBlueprint = QuarterManager.getCurrentQuarter().blueprint;
			
			var curDetectors = curQuarterBlueprint.event.detectors;
			var curActions = curQuarterBlueprint.event.actions;
			
			array_foreach(curDetectors, _stepDetector);
			array_foreach(curActions, _stepAction);
		},
			_stepDetector: function(eventI) {
				if (eventI.type.stepFunc == undefined) return;
				if (eventI.mapInfo.isActive)
					eventI.type.stepFunc(eventI);
			},
			_stepAction: function(eventI) {
				if (eventI.type.stepFunc != undefined)
					eventI.type.stepFunc(eventI);
			},
		
		constructionFirstRequestEvent: function() {
			constructQuarterBlueprintInfo(QuarterConstructionSubmanager.targetQuarterBlueprint);
		},
		
		constructQuarterBlueprintInfo: function(blueprintI) {
			blueprintI.event = {};
			blueprintI.event.detectors = [];
			blueprintI.event.actions = [];
		},
		
		defaultConstructExtraInfo: function() {},
		
		initializeTypes: function() {
			
			#region Detectors
			
			var addDetectorType = function(nameI) {
				var newDetector = {
					name: nameI,
					stepFunc: undefined,
					hlg_constructExtraInfo: defaultConstructExtraInfo,
					hasListeners: false,
					addListenersFunc: undefined
				};
				return newDetector;
			}
			var appendListeners = function(typeI, addListenersFuncI) {
				typeI.hasListeners = true;
				typeI.addListenersFunc = addListenersFuncI;
			}
			
				#region On Collision
			
					detectorTypes.onCollision = addDetectorType("On Collision");
					detectorTypes.onCollision.hlg_constructExtraInfo = function(x1I, y1I, x2I, y2I) {
						return {
							x1: x1I,
							x2: x2I,
							y1: y1I,
							y2: y2I
						}
					}
					detectorTypes.onCollision.stepFunc = function(eventI) {
						var _e = eventI.extraInfo;
						with (eventI) {
							if (collision_rectangle(_e.x1, _e.y1, _e.x2, _e.y2, TAGGED_MEMBER_INST, false, false)) {
								EventManager.detectorFire(self);
							}
						}
					}
			
				#endregion
				
				#region On Horde Start
				
					detectorTypes.onHordeStart = addDetectorType("On Horde Start");
				
				#endregion
				
				#region On Horde End
				
					detectorTypes.onHordeEnd = addDetectorType("On Horde End");
				
				#endregion
				
				#region On Entity Destroy
				
					detectorTypes.onEntityDestroy = addDetectorType("On Entity Destroy");
					detectorTypes.onEntityDestroy.stepFunc = function(eventI) {
						var _e = eventI.extraInfo;
						var willFire = true;
						for (var i = 0; i < array_length(_e.entities); i++) {
							var curBlueprint = EntityManager.getEntityBlueprint(_e.entities[i]);
							if (!curBlueprint.mapInfo.wasDestroyed || instance_exists(curBlueprint.mapInfo.instance)) {
								willFire = false;
								break;
							}
						}
						if (willFire) {
							detectorFire(eventI);
						}
					};
					detectorTypes.onEntityDestroy.hlg_constructExtraInfo = function() {
						return {
							entities: undefined
						};
					}
					detectorTypes.onEntityDestroy.appendEntities = function(eventI, entitiesI) {
						eventI.extraInfo.entities = entitiesI;
					}
				
				#endregion
			
			#endregion
			
			#region Actions
			
			var addActionType = function(nameI) {
				var newAction = {
					name: nameI,
					stepFunc: undefined,
					triggerFunc: undefined,
					hlg_constructExtraInfo: undefined
				}
				return newAction;
			}
			
				#region Start Horde
				
					actionTypes.startHorde = addActionType("Start Horde");
					actionTypes.startHorde.hlg_constructExtraInfo = function(hordeIDI) {
						return {
							hordeID: hordeIDI
						};
					};
					actionTypes.startHorde.triggerFunc = function(eventI) {
						var _e = eventI.extraInfo;
						HordeSubmanager.startHorde(_e.hordeID);
					};
			
				#endregion
			
			#endregion
			
		},
		
		#region Detectors
		
			detectorFire: function(eventI) {
				if (!eventI.mapInfo.isActive) return;
				eventI.mapInfo.hasFired = true;
				if (eventI.firedEntities != undefined) 
					array_foreach(eventI.firedEntities, entity.triggerByBlueprintID);
				if (eventI.firedCollisions != undefined) 
					array_foreach(eventI.firedCollisions, collision.triggerByBlueprintID);
				if (eventI.firedEvents != undefined) 
					array_foreach(eventI.firedEvents, triggerActionByID);
				
				if (eventI.onlyFiresOnce)
					eventI.mapInfo.isActive = false;
			},
		
			hlg_addEventDetectorBlueprint: function(typeI, extraInfoI, onlyTriggersOnceI = true) {
				var curQuarterBlueprint = QuarterConstructionSubmanager.targetQuarterBlueprint;
				var newBlueprint = {
					id: array_length(curQuarterBlueprint.event.detectors),
					type: typeI,
					extraInfo: extraInfoI,
					onlyFiresOnce: onlyTriggersOnceI,
					firedEvents: undefined,
					firedEntities: undefined,
					firedCollisions: undefined,
					mapInfo: {
						isActive: true,
						hasFired: false
					}
				};
				array_push(curQuarterBlueprint.event.detectors, newBlueprint);
				return newBlueprint;
			},
			detectorBlueprintAppend: {
				firedEvents: function(eventI, eventsI) {
					eventI.firedEvents = eventsI;
				},
				firedEntities: function(eventI, entitiesI) {
					eventI.firedEntities = entitiesI;
				},
				firedCollisions: function(eventI, collisionsI) {
					eventI.firedCollisions = collisionsI;
				}
			},
		
		#endregion
		
		#region Actions
		
			triggerAction: function(eventI) {
				eventI.type.triggerFunc(eventI);
			},
			triggerActionByID: function(idI) {
				var curEvent = QuarterManager.getCurrentQuarter().blueprint.event.actions[idI];
				curEvent.type.triggerFunc(curEvent);
			},
			
			hlg_addActionBlueprint: function(typeI, extraInfoI) {
				var newEvent = {
					id: array_length(_QCSubmanager.targetQuarterBlueprint.event.actions),
					type: typeI,
					extraInfo: extraInfoI
				}
				array_push(_QCSubmanager.targetQuarterBlueprint.event.actions, newEvent);
				return newEvent;
			},
		
		#endregion
		
		collision: {
			triggerByBlueprintID: function(idI) {
				trigger(QuarterManager.getCurrentQuarter().blueprint.collisionArr[idI].mapInfo.instance);
			},
			trigger: function(instI) {
				instI.isActive = !instI.isActive;
			}
		},
		entity: {
			triggerByBlueprintID: function(idI) {
				trigger(EntityManager.getEntityBlueprint(idI).mapInfo.instance);
			},
			trigger: function(instI) {
				var curEntityType = instI.entityType;
				curEntityType.triggerFunction(instI);
			},
			appendTriggerable: function(entityTypeI, triggerFunctionI) {
				entityTypeI.isTriggerable = true;
				entityTypeI.triggerFunction = triggerFunctionI;
			}
		}
	}
	
	#endregion
}
GameplaySupermanager.createEvent();

#endregion

randomise();