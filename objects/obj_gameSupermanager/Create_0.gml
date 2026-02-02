/// @description Insert description here
// You can write your code in this editor

#region Screen manager

#macro ScreenManager global.screenManager
		#macro BASE_RESOLUTION_WIDTH 640
		#macro BASE_RESOLUTION_HEIGHT 360
		#macro RESOLUTION_SCALE 2
global.screenManager = {
	getMouseX: function() {
		return camera_get_view_x(CameraSubmanager.gameplayCamera)+window_mouse_get_x()/RESOLUTION_SCALE;
	},
	getMouseY: function() {
		return camera_get_view_y(CameraSubmanager.gameplayCamera)+window_mouse_get_y()/RESOLUTION_SCALE;
	},
	initialize: function() {
		window_set_size(BASE_RESOLUTION_WIDTH*RESOLUTION_SCALE, BASE_RESOLUTION_HEIGHT*RESOLUTION_SCALE);
		window_center();
		gpu_set_tex_filter(false);
	}
}
ScreenManager.initialize();

#endregion

#region Transition manager

#macro TransitionManager global.transitionManager

global.transitionManager = { // OBSERVATION_TRANSITION001, OBSERVATION_TRANSITION002
	DEBUG_gameplayRoomTransitionTarget: undefined,
	roomStartEvent: function() {
		if (DEBUG_gameplayRoomTransitionTarget != undefined) {
			if (!DEBUG_gameplayRoomTransitionTarget.firstEntered) for (var i = 0; i < array_length(DEBUG_gameplayRoomTransitionTarget.firstEnterActivatedInsts); i++) {
				DEBUG_gameplayRoomTransitionTarget.firstEnterActivatedInsts[i].isActive = !DEBUG_gameplayRoomTransitionTarget.firstEnterActivatedInsts[i].isActive;
			}
			DEBUG_gameplayRoomTransitionTarget.firstEntered = true;
		}
	},
	goToGameplayRoom: function(roomI, isFirstInstantiateI = true, roomTransitionI) {
		DEBUG_gameplayRoomTransitionTarget = roomTransitionI;
		room_goto(roomI);
	}
}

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
				draw_set_font(ft_default);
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
	#macro FOCUSED_GAMEPAD InputManager.activeGamepad
	enum INPUT_BUTTON_COMMAND {
		up, down, left, right, // for keyboard's joystick input value command
		primary,
		secondary,
		utility,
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
		
		for (var i = 0; i < array_length(gamepadArr); i++) {
			var curGamepad = gamepadArr[i];
			if (gamepad_button_check_pressed(curGamepad, gp_select)) {
				focusGamepad(curGamepad);
				if (inputMode != INPUT_DEVICE.gamepad) {
					inputMode = INPUT_DEVICE.gamepad;
					GUILogManager.addLog("Gamepad has been set as input mode");
				}
			}
		}
	},
	
	#region Gamepad connection management
	isGamepadConnected: false,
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
	},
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
	#macro CurrencySubmanager global.gameplayManager.currencySubmanager
	#macro StyleSubmanager global.gameplayManager.styleSubmanager
	#macro CameraSubmanager global.gameplayManager.cameraSubmanager
	#macro PartySubmanager global.gameplayManager.partySubmanager
		#macro MEMBER_TYPE PartySubmanager.memberTypes
		#macro TARGET_MEMBER_INST PartySubmanager.taggedMemberInst
	#macro InterfaceSubmanager global.gameplayManager.interfaceSubmanager
		#macro PhysicsMonomanager InterfaceSubmanager.physicsMonomanager
			#macro DEFAULT_FRICTION 0.4
	#macro InputSubmanager global.gameplayManager.inputSubmanager
		enum INPUT_DEVICE {
			keyboard,
			gamepad
		}
		#macro KEYBOARD_DIRECTION_MATRIX [[135, 90, 45], [180, undefined, 0], [225, 270, 315]]
	#macro EntitySubmanager global.gameplayManager.entitySubmanager
		#macro EnemySubmanager global.gameplayManager.entitySubmanager.enemySubmanager
			#macro ENEMY_TYPE EnemySubmanager.enemyTypes
	#macro ActionObjectSubmanager global.gameplayManager.actionAssetSubmanager
	#macro HUDSubmanager global.gameplayManager.hudSubmanager

global.gameplayManager = {
	createEvent: function() {
		cameraSubmanager.createEvent();
		partySubmanager.createEvent();
		inputSubmanager.createEvent();
		entitySubmanager.createEvent();
	},
	gameplayStartEvent: function() {
		cameraSubmanager.gameplayStartEvent();
		partySubmanager.gameplayStartEvent();
	},
	roomStartEvent: function() {
		partySubmanager.roomStartEvent();
		cameraSubmanager.roomStartEvent();
	},
	roomEndEvent: function() {
		partySubmanager.roomEndEvent();
	},
	stepEvent: function() {
		cameraSubmanager.stepEvent();
		partySubmanager.stepEvent();
		styleSubmanager.stepEvent();
	},
	drawEndEvent: function() {
		hudSubmanager.drawEndEvent();
	},
	drawGUIEvent: function() {
		hudSubmanager.drawGUIEvent();
	},
	
	#region Submanagers
	
	currencySubmanager: {
		scaledCurrency: 0,
		staticCurrency: 0,
		keys: 0,
		bombs: 0
	},
	
	styleSubmanager: {
		comboFrames: 200,
		comboDecPerAmnt: 0.97,
		comboFramesCur: 0,
		isComboActive: false,
		comboSize: 0,
		updateCombo: function() {
			comboFramesCur = comboFrames*power(comboDecPerAmnt, comboSize);
			comboSize++;
			if (!isComboActive) isComboActive = true;
		},
		
		styleQueue: ds_queue_create(),
		addStyle: function(pointsI, descriptionI, isComboI = false) {
			if (lastUsedMember == undefined) {
				lastUsedMember = PartySubmanager.taggedMemberIndex;
			}else if (!isComboI) {
				if (PartySubmanager.taggedMemberIndex == lastUsedMember) {
					styleMultiplierCur *= styleDecRate;
				}else {
					styleMultiplierCur = 1.0;
				}
				lastUsedMember = PartySubmanager.taggedMemberIndex;
			}
			if (!isComboI) {
				pointsI *= styleMultiplierCur;
				pointsI = round(pointsI);
			}
			ds_queue_enqueue(styleQueue, [pointsI, descriptionI, 300]);
			CurrencySubmanager.scaledCurrency += pointsI;
		},
		styleMultiplierCur: 1.0,
		styleDecRate: 0.96, // The decrease in style gain per repeated use of party player.
		lastUsedMember: undefined,
		stepEvent: function() {
			if (isComboActive) {
				comboFramesCur--;
				if (comboFramesCur <= 0) {
					isComboActive = false;
					addStyle(floor(100*power(1.5, comboSize-1)), string(comboSize)+"x COMBO", true);
					comboSize = 0;
				}
			}
			
			var curQueueSize = ds_queue_size(styleQueue);
			for (var i = 0; i < curQueueSize; i++) {
				var curStyle = ds_queue_dequeue(styleQueue);
				curStyle[2]--;
				if (curStyle[2] > 0) ds_queue_enqueue(styleQueue, curStyle);
			}
		},
		drawHUD: function() {
			var curQueueSize = ds_queue_size(styleQueue);
			draw_set_font(ft_style);
			for (var i = 0; i < curQueueSize; i++) {
				var curStyle = ds_queue_dequeue(styleQueue);
				var curStr = curStyle[1] + " +" + string(curStyle[0]);
				draw_set_color(c_black);
				draw_text(BASE_RESOLUTION_WIDTH-10-string_width(curStr)+2, 60+i*18, curStr);
				draw_set_color(c_fuchsia);
				draw_text(BASE_RESOLUTION_WIDTH-10-string_width(curStr), 60+i*18, curStr);
				
				draw_set_alpha((curStyle[2]%50) / 50);
				draw_set_color(c_white);
				draw_text(BASE_RESOLUTION_WIDTH-10-string_width(curStr), 60+i*18, curStr);
				draw_set_alpha(1.0);
				
				ds_queue_enqueue(styleQueue, curStyle);
			}
		}
	},
	
	cameraSubmanager: {
		DEBUG_gameplayCameraRooms: [rm_forest_room2, rm_forest_room3, rm_forest_room4, rm_forest_room5, rm_forest_room6],
		gameplayCamera: undefined,
		curCameraX: 0,
		curCameraY: 0,
		createEvent: function() {
			
		},
		gameplayStartEvent: function() {
			gameplayCamera = camera_create();
			camera_set_view_size(
				gameplayCamera,
				BASE_RESOLUTION_WIDTH,
				BASE_RESOLUTION_HEIGHT
			);
			for (var i = 0; i < array_length(DEBUG_gameplayCameraRooms); i++) {
				room_set_camera(DEBUG_gameplayCameraRooms[i], 0, gameplayCamera);
				room_set_view_enabled(DEBUG_gameplayCameraRooms[i], true);
				room_set_viewport(DEBUG_gameplayCameraRooms[i], 0, true, 0, 0, 1, 1);
			}
		},
		roomStartEvent: function() {
			// OBSERVATION_CAMERA001: Make the following code work with any room.
			view_camera[0] = gameplayCamera;
			curCameraX = TARGET_MEMBER_INST.x-BASE_RESOLUTION_WIDTH/2;
			curCameraY = TARGET_MEMBER_INST.y-BASE_RESOLUTION_HEIGHT/2;
		},
		stepEvent: function() {
			
			var DEBUG_cameraCollisionFuntion = function(targCameraX, targCameraY) {
				var cameraAdd = 0;
				while (
					collision_rectangle(
						targCameraX,
						targCameraY,
						targCameraX+BASE_RESOLUTION_WIDTH,
						targCameraY+BASE_RESOLUTION_HEIGHT,
						obj_cameraCollision,
						false,
						false
					)
				) {
					cameraAdd++;
				
					#region Non-diagonal checking
					if (
						!collision_rectangle(
							targCameraX+cameraAdd,
							targCameraY,
							targCameraX+BASE_RESOLUTION_WIDTH+cameraAdd,
							targCameraY+BASE_RESOLUTION_HEIGHT,
							obj_cameraCollision,
							false,
							false
						)
					) {
						targCameraX += cameraAdd;
					}else if (
						!collision_rectangle(
							targCameraX-cameraAdd,
							targCameraY,
							targCameraX+BASE_RESOLUTION_WIDTH-cameraAdd,
							targCameraY+BASE_RESOLUTION_HEIGHT,
							obj_cameraCollision,
							false,
							false
						)
					) {
						targCameraX -= cameraAdd;
					}else if (
						!collision_rectangle(
							targCameraX,
							targCameraY+cameraAdd,
							targCameraX+BASE_RESOLUTION_WIDTH,
							targCameraY+BASE_RESOLUTION_HEIGHT+cameraAdd,
							obj_cameraCollision,
							false,
							false
						)
					) {
						targCameraY += cameraAdd;
					}else if (
						!collision_rectangle(
							targCameraX,
							targCameraY-cameraAdd,
							targCameraX+BASE_RESOLUTION_WIDTH,
							targCameraY+BASE_RESOLUTION_HEIGHT-cameraAdd,
							obj_cameraCollision,
							false,
							false
						)
					) {
						targCameraY -= cameraAdd;
					}
					#endregion
				
					#region Diagonal checking
					else if (
						!collision_rectangle( // Bottom right
							targCameraX+cameraAdd,
							targCameraY+cameraAdd,
							targCameraX+BASE_RESOLUTION_WIDTH+cameraAdd,
							targCameraY+BASE_RESOLUTION_HEIGHT+cameraAdd,
							obj_cameraCollision,
							false,
							false
						)
					) {
						var cameraXAdd = 0;
						var cameraYAdd = 0;
						while (!collision_rectangle(
							targCameraX+cameraAdd-cameraXAdd+1,
							targCameraY+cameraAdd,
							targCameraX+BASE_RESOLUTION_WIDTH+cameraAdd-cameraXAdd+1,
							targCameraY+BASE_RESOLUTION_HEIGHT+cameraAdd,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraXAdd++;
						}
						while (!collision_rectangle(
							targCameraX+cameraAdd,
							targCameraY+cameraAdd-cameraYAdd+1,
							targCameraX+BASE_RESOLUTION_WIDTH+cameraAdd,
							targCameraY+BASE_RESOLUTION_HEIGHT+cameraAdd-cameraYAdd+1,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraYAdd++;
						}
						targCameraX += cameraAdd;
						targCameraY += cameraAdd;
						if (cameraXAdd > cameraYAdd)
							targCameraX += cameraXAdd;
						else 
							targCameraY += cameraYAdd;
					}else if (
						!collision_rectangle( // Bottom left
							targCameraX-cameraAdd,
							targCameraY+cameraAdd,
							targCameraX+BASE_RESOLUTION_WIDTH-cameraAdd,
							targCameraY+BASE_RESOLUTION_HEIGHT+cameraAdd,
							obj_cameraCollision,
							false,
							false
						)
					) {
						var cameraXAdd = 0;
						var cameraYAdd = 0;
						while (!collision_rectangle(
							targCameraX-cameraAdd+cameraXAdd+1,
							targCameraY+cameraAdd,
							targCameraX+BASE_RESOLUTION_WIDTH-cameraAdd+cameraXAdd+1,
							targCameraY+BASE_RESOLUTION_HEIGHT+cameraAdd,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraXAdd++;
						}
						while (!collision_rectangle(
							targCameraX-cameraAdd,
							targCameraY+cameraAdd-cameraYAdd+1,
							targCameraX+BASE_RESOLUTION_WIDTH-cameraAdd,
							targCameraY+BASE_RESOLUTION_HEIGHT+cameraAdd-cameraYAdd+1,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraYAdd++;
						}
						targCameraX -= cameraAdd;
						targCameraY += cameraAdd;
						if (cameraXAdd > cameraYAdd)
							targCameraX += cameraXAdd;
						else 
							targCameraY -= cameraYAdd;
					}else if (
						!collision_rectangle( // Upper right
							targCameraX+cameraAdd,
							targCameraY-cameraAdd,
							targCameraX+BASE_RESOLUTION_WIDTH+cameraAdd,
							targCameraY+BASE_RESOLUTION_HEIGHT-cameraAdd,
							obj_cameraCollision,
							false,
							false
						)
					) {
						var cameraXAdd = 0;
						var cameraYAdd = 0;
						while (!collision_rectangle(
							targCameraX+cameraAdd-cameraXAdd+1,
							targCameraY-cameraAdd,
							targCameraX+BASE_RESOLUTION_WIDTH+cameraAdd-cameraXAdd+1,
							targCameraY+BASE_RESOLUTION_HEIGHT-cameraAdd,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraXAdd++;
						}
						while (!collision_rectangle(
							targCameraX+cameraAdd,
							targCameraY-cameraAdd+cameraYAdd+1,
							targCameraX+BASE_RESOLUTION_WIDTH+cameraAdd,
							targCameraY+BASE_RESOLUTION_HEIGHT-cameraAdd+cameraYAdd+1,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraYAdd++;
						}
						targCameraX += cameraAdd;
						targCameraY -= cameraAdd;
						if (cameraXAdd > cameraYAdd)
							targCameraX -= cameraXAdd;
						else 
							targCameraY += cameraYAdd;
					}else if (
						!collision_rectangle( // Upper Left
							targCameraX-cameraAdd,
							targCameraY-cameraAdd,
							targCameraX+BASE_RESOLUTION_WIDTH-cameraAdd,
							targCameraY+BASE_RESOLUTION_HEIGHT-cameraAdd,
							obj_cameraCollision,
							false,
							false
						)
					) {
						var cameraXAdd = 0;
						var cameraYAdd = 0;
						while (!collision_rectangle(
							targCameraX-cameraAdd+cameraXAdd+1,
							targCameraY-cameraAdd,
							targCameraX+BASE_RESOLUTION_WIDTH-cameraAdd+cameraXAdd+1,
							targCameraY+BASE_RESOLUTION_HEIGHT-cameraAdd,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraXAdd++;
						}
						while (!collision_rectangle(
							targCameraX-cameraAdd,
							targCameraY-cameraAdd+cameraYAdd+1,
							targCameraX+BASE_RESOLUTION_WIDTH-cameraAdd,
							targCameraY+BASE_RESOLUTION_HEIGHT-cameraAdd+cameraYAdd+1,
							obj_cameraCollision,
							false,
							false
						)) {
							cameraYAdd++;
						}
						targCameraX -= cameraAdd;
						targCameraY -= cameraAdd;
						if (cameraXAdd > cameraYAdd)
							targCameraX += cameraXAdd;
						else 
							targCameraY += cameraYAdd;
					}
					#endregion
				}
				return [targCameraX, targCameraY];
			}
			
			// OBSERVATION_CAMERA002: Make sure the camera motion code works even when the player instance does not exist.
			var targCameraX = PartySubmanager.taggedMemberInst.x-BASE_RESOLUTION_WIDTH/2;
			var targCameraY = PartySubmanager.taggedMemberInst.y-BASE_RESOLUTION_HEIGHT/2;
			
			var screenRatio = BASE_RESOLUTION_HEIGHT/BASE_RESOLUTION_WIDTH;
			var mouseRatio = 0.4;
			targCameraX = (ScreenManager.getMouseX()-BASE_RESOLUTION_WIDTH/2)*screenRatio*mouseRatio + targCameraX*(1-mouseRatio*screenRatio);
			targCameraY = (ScreenManager.getMouseY()-BASE_RESOLUTION_HEIGHT/2)*mouseRatio + targCameraY*(1-mouseRatio);
			
			var DEBUG_coords = DEBUG_cameraCollisionFuntion(targCameraX, targCameraY);
			targCameraX = DEBUG_coords[0];
			targCameraY = DEBUG_coords[1];
			
			var newCameraX = curCameraX - 0.08*(curCameraX - targCameraX);
			var newCameraY = curCameraY - 0.08*(curCameraY - targCameraY);
			var newSetCameraX = newCameraX;
			var newSetCameraY = newCameraY;
			
			newCameraX = clamp(newCameraX, 0, room_width-BASE_RESOLUTION_WIDTH);
			newCameraY = clamp(newCameraY, 0, room_height-BASE_RESOLUTION_HEIGHT);
			newSetCameraX = clamp(newSetCameraX, 0, room_width-BASE_RESOLUTION_WIDTH);
			newSetCameraY = clamp(newSetCameraY, 0, room_height-BASE_RESOLUTION_HEIGHT);
			camera_set_view_pos(
				gameplayCamera,
				newSetCameraX,
				newSetCameraY
			);
			curCameraX = newCameraX;
			curCameraY = newCameraY;
		}
	},
	
	partySubmanager: {
		isFirstMemberInstantiation: false,
		
		curParty: [],
		curPartySize: undefined,
		
		taggedMember: undefined,
		taggedMemberIndex: undefined,
		taggedMemberInst: undefined,
		
		memberTypeAmount: 2,
		memberTypes: undefined,
		initializeMemberTypes: function() {
			var constructMemberType = function(objI, hlthI) {
				return {
					obj: objI,
					hlth: hlthI,
					hlthMax: hlthI,
					hlthMaxInitial: hlthI,
					isDown: false,
					stamina: 100,
					staminaMax: 100,
					staminaMaxInitial: 100,
					
					isInParty: false,
					partyIndex: undefined
				}
			}
			memberTypes = {
				chaincutter: constructMemberType(obj_playerChaincutter, 80),
				archer: constructMemberType(obj_playerArcher, 60)
			}
		},
		
		playerIFrames: 0,
		DEBUG_hitIFrames: 0, // OBSERVATION_PLAYER006
		
		createEvent: function() {
			initializeMemberTypes();
		},
		gameplayStartEvent: function() {
			// OBSERVATION_PARTY002: The initial party should be decided based on save files.
			setParty([MEMBER_TYPE.chaincutter, MEMBER_TYPE.archer]);
			setTaggedMember(0);
			isFirstMemberInstantiation = false;
		},
		roomStartEvent: function() {
			if (!isFirstMemberInstantiation) {
				isFirstMemberInstantiation = true;
				initialInstantiateCurrentMember();
			}else {
				DEBUG_roomTransitionInstantiateCurrentMember(); // OBSERVATION_PARTY004, OBSERVATION_TRANSITION003: Places to refactor when organizing member instantiation code correctly.
			}
		},
		roomEndEvent: function() {
			instance_destroy(obj_playerParent); // OBSERVATION_PARTY004, OBSERVATION_TRANSITION003: Places to refactor when organizing member instantiation code correctly.
		},
		stepEvent: function() {
			for (var i = 0; i < curPartySize; i++) {
				curParty[i].stamina += 0.035 * curParty[i].staminaMax/curParty[i].staminaMaxInitial;
				if (curParty[i].stamina > curParty[i].staminaMax) curParty[i].stamina = curParty[i].staminaMax;
				if (taggedMemberIndex != i && !curParty[i].isDown && keyboard_check_pressed(ord(string(i+1)))) {
					tagMember(i);
				}
			}
			if (playerIFrames > 0) playerIFrames--;
			if (DEBUG_hitIFrames > 0) DEBUG_hitIFrames--;
		},
		
		// Member tagging
		tagMember: function(indexI) {
			setTaggedMember(indexI);
			swapInstantiateCurrentMember();
		},
		setTaggedMember: function(indexI) {
			taggedMemberIndex = indexI;
			taggedMember = curParty[indexI];
		},
		
		// Party functions
		addMemberToParty: function(memberI) {
			memberI.partyIndex = curPartySize;
			curPartySize++;
			array_push(curParty, memberI);
		},
		removeMemberFromParty: function(indexI) {
			// OBSERVATION_PARTY003: You should tag another member if the removed member is the tagged one.
			for (var i = indexI+1; i < curPartySize; i++) {
				curParty[i].partyIndex--;
			}
			array_delete(curParty, indexI, 1);
			curPartySize--;
			taggedMemberIndex = taggedMember.partyIndex;
		},
		clearParty: function() {
			curPartySize = 0;
			while (array_length(curParty) != 0) removeMemberFromParty(indexI);
		},
		setParty: function(partyI) {
			clearParty();
			for (var i = 0; i < array_length(partyI); i++) {
				var curMemberItem = partyI[i];
				addMemberToParty(curMemberItem);
			}
		},
		
		// Instantiation functions
		initialInstantiateCurrentMember: function() {
			var newMemberInst = instance_create_layer(
				obj_playerSpawner.x, obj_playerSpawner.y,
				"Instances", // OBSERVATION_LAYER001
				taggedMember.obj
			);
			taggedMemberInst = newMemberInst;
			instance_destroy(obj_playerSpawner);
		},
		swapInstantiateCurrentMember: function() {
			var newMemberInst = instance_create_layer(
				taggedMemberInst.x, taggedMemberInst.y,
				"Instances", // OBSERVATION_LAYER001
				taggedMember.obj
			);
			taggedMemberInst.isControlled = false;
			taggedMemberInst = newMemberInst;
		},
		DEBUG_roomTransitionInstantiateCurrentMember: function() {
			show_debug_message(TransitionManager.DEBUG_gameplayRoomTransitionTarget.playerSpawnerInst);
			var newMemberInst = instance_create_layer(
				TransitionManager.DEBUG_gameplayRoomTransitionTarget.playerSpawnerInst.x,
				TransitionManager.DEBUG_gameplayRoomTransitionTarget.playerSpawnerInst.y,
				"Instances", // OBSERVATION_LAYER001
				taggedMember.obj
			);
			taggedMemberInst = newMemberInst;
		},
		
		// Member damaging functions
		damageTaggedMember: function(dmgI) { // OBSERVATION_PLAYER005: Member damage targetting should be refactored. What if I want to damage a member that isn't the current one?
			if (playerIFrames > 0) return false;
			audio_play_sound(snd_playerHit, 0, false, 1.0, 0, 1.0);
			taggedMember.hlth -= dmgI;
			playerIFrames = 60;
			DEBUG_hitIFrames = 60;
			if (taggedMember.hlth <= 0) {
				fallDownMember(taggedMember);
				if (MEMBER_TYPE.chaincutter.isDown && MEMBER_TYPE.archer.isDown) {
					MEMBER_TYPE.chaincutter.isDown = false;
					MEMBER_TYPE.chaincutter.hlth = MEMBER_TYPE.chaincutter.hlthMax;
					MEMBER_TYPE.archer.isDown = false;
					MEMBER_TYPE.archer.hlth = MEMBER_TYPE.archer.hlthMax;
					audio_play_sound(snd_aaa, 0, false);
				}
			}
			StyleSubmanager.comboFramesCur -= StyleSubmanager.comboFrames/2;
			return true;
		},
		fallDownMember: function(memberI) {
			memberI.isDown = true;
			for (var i = 0; i < curPartySize; i++) {
				var curItem = curParty[i];
				if (!curItem.isDown) {
					tagMember(i);
					break;
				}
			}
			// OBSERVATION_PARTY001: Make there be a game over. If the last remaining member dies, it won't do anything.
		},
		DEBUG_addMaxHlth: function(maxHlthI) {
			taggedMember.hlthMax += maxHlthI
			taggedMember.hlth += maxHlthI;
		},
		DEBUG_addMaxStamina: function(maxStaminaI) {
			taggedMember.staminaMax += maxStaminaI
			taggedMember.stamina += maxStaminaI;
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
		deassignAllInterfaces: function(instI) {
			if (PhysicsMonomanager.hasInterface(instI)) PhysicsMonomanager.deassignInterface(instI);
		},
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
					isFlyingStack: 0 // OBSERVATION_PHYSICS002: The "isFlyingStack" variable may be rendered unnecessary with the addition of the z axis.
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
					if (place_meeting(x+physicsI.hSpd, y, obj_collision) || (!physicsI.isFlyingStack && place_meeting(x+physicsI.hSpd, y, obj_collisionHole))) {
						physicsI.isColliding = true;
						while (!place_meeting(x+sign(physicsI.hSpd), y, obj_collision) && (physicsI.isFlyingStack || !place_meeting(x+sign(physicsI.hSpd), y, obj_collisionHole))) {
							x += sign(physicsI.hSpd);
						}
						physicsI.hSpd = 0;
					}
			
					if (place_meeting(x, y+physicsI.vSpd, obj_collision) || (!physicsI.isFlyingStack && place_meeting(x, y+physicsI.vSpd, obj_collisionHole))) {
						physicsI.isColliding = true;
						while (!place_meeting(x, y+sign(physicsI.vSpd), obj_collision) && (physicsI.isFlyingStack || !place_meeting(x, y+sign(physicsI.vSpd), obj_collisionHole))) {
							y += sign(physicsI.vSpd);
						}
						physicsI.vSpd = 0;
					}
					
					for (var i = 0; i < instance_number(obj_collisionToggleable); i++) {
						var curCollision = instance_find(obj_collisionToggleable, i);
						if (curCollision.isActive) {
							if (place_meeting(x+physicsI.hSpd, y, curCollision)) {
								physicsI.isColliding = true;
								while (!place_meeting(x+sign(physicsI.hSpd), y, curCollision)) {
									x += sign(physicsI.hSpd);
								}
								physicsI.hSpd = 0;
							}
			
							if (place_meeting(x, y+physicsI.vSpd, curCollision)) {
								physicsI.isColliding = true;
								while (!place_meeting(x, y+sign(physicsI.vSpd), curCollision)) {
									y += sign(physicsI.vSpd);
								}
								physicsI.vSpd = 0;
							}
						}
					}
				}
			},
			
			stepInterface: function(physicsI) {
				if (physicsI.appliesFrictionStack == 0) applyFriction(physicsI);
				applySpeed(physicsI);
			}
		}
	},
	
	entitySubmanager: {
		createEvent: function() {
			enemySubmanager.createEvent();
		},
		enemySubmanager: {
			
			createEvent: function() {
				initializeEnemyTypes();
			},
			
			enemyTypes: undefined,
			initializeEnemyTypes: function() {
				var createEnemyType = function(initialMaxHlthI, objectI, currencyDropI) {
					return {
						initialMaxHlth: initialMaxHlthI,
						object: objectI,
						currencyDrop: currencyDropI
					}
				}
				enemyTypes = {
					bear: createEnemyType(8, obj_enemyBear, 10),
					mage: createEnemyType(6, obj_enemyMage, 8),
					sentinel: createEnemyType(16, obj_enemySentinel, 20),
					ghost: createEnemyType(12, obj_ghostEnemy, 20)
				}
			},
			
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
		gamepad: 0,
		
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
				if (_manager.inputMode == INPUT_DEVICE.keyboard)
					return (keyboard_check(ord("D")) - keyboard_check(ord("A")) != 0) || (keyboard_check(ord("S")) - keyboard_check(ord("W")) != 0);
				else
					return gamepad_is_connected(InputSubmanager.gamepad) && (gamepad_axis_value(InputSubmanager.gamepad, gp_axislh) != 0 || gamepad_axis_value(InputSubmanager.gamepad, gp_axislv) != 0);
			},
			returnDirection: function() {
				var returnValue = undefined;
				switch (_manager.inputMode) {
					case INPUT_DEVICE.keyboard:
						var hMove = keyboard_check(ord("D")) - keyboard_check(ord("A"));
						var vMove = keyboard_check(ord("S")) - keyboard_check(ord("W"));
						if (hMove == 0 && vMove == 0) show_error("Error in GameplaySupermanager.InputSubmanager: Trying to retrieve angle from joystick despite not being pressed.", true);
						returnValue = INPUT_DEVICE.keyboard;
						break;
					case INPUT_DEVICE.gamepad:
						returnValue = INPUT_DEVICE.gamepad;
				}
				show_debug_message("Huh????????");
				if (returnValue == INPUT_DEVICE.keyboard) return KEYBOARD_DIRECTION_MATRIX[vMove+1][hMove+1];
				else return (true) ? point_direction(
					0, 0,
					gamepad_axis_value(InputSubmanager.gamepad, gp_axislh), gamepad_axis_value(InputSubmanager.gamepad, gp_axislv)
				) : 0;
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
			returnDirection: function(playerInstI = TARGET_MEMBER_INST) {
				//switch (_manager.inputMode) {
				//	case INPUT_DEVICE.keyboard:
						return point_direction(
							playerInstI.x,
							playerInstI.y,
							ScreenManager.getMouseX(),
							ScreenManager.getMouseY()
						);
				//}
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
				if (!curEnemy.DEBUG_isInvisible) DEBUG_drawBar(
					curEnemy.x - 20,
					curEnemy.y - 40,
					40,
					6, c_green, curEnemy.hlth/curEnemy.hlthMax
				);
			}
		},
		drawGUIEvent: function() {
			var DEBUG_drawBar = function(xI, yI, widthI, heightI, colorI, ratioI, overloadColorI) {
				draw_set_color(c_black);
				var overloadRatioI = max(0, ratioI-1);
				show_debug_message(ratioI);
				ratioI = min(1.0, ratioI);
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
				draw_set_color(overloadColorI);
				draw_rectangle(
					xI, yI,
					xI+overloadRatioI*widthI-1, yI+heightI,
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
				DEBUG_partySprites[PartySubmanager.taggedMemberIndex], 0,
				10, 10,
				2.0, 2.0, 0, c_white, 1.0
			);
			DEBUG_drawBar(90, 10, 150, 15, c_green, PartySubmanager.taggedMember.hlth/PartySubmanager.taggedMember.hlthMaxInitial, c_lime);
			DEBUG_drawBar(90, 34, 150, 15, c_orange, PartySubmanager.taggedMember.stamina/PartySubmanager.taggedMember.staminaMaxInitial, c_yellow);
			
			var curIndex = 0;
			for (var i = 0; i < PartySubmanager.curPartySize; i++) {
				if (i != PartySubmanager.taggedMemberIndex) {
					var curMemberItem = PartySubmanager.curParty[i];
					var curX = 260+curIndex*120;
				
					draw_sprite(DEBUG_partySprites[i], 0, curX, 10);
					DEBUG_drawBar(curX+36, 10, 54, 8, c_green, curMemberItem.hlth/curMemberItem.hlthMaxInitial, c_lime);
					DEBUG_drawBar(curX+36, 24, 54, 8, c_orange, curMemberItem.stamina/curMemberItem.staminaMaxInitial, c_yellow);
					curIndex++;
				}
			}
			
			// Currencies
			var currencyLogoX = 16;
			var staticCurrencyY = 16;
			var scaledCurrencyY = 40;
			var keyY = 64;
			var currencyTextX = 30;
			draw_sprite(spr_staticCurrency, 0, BASE_RESOLUTION_WIDTH-currencyLogoX, staticCurrencyY);
			draw_sprite(spr_scaledCurrency, 0, BASE_RESOLUTION_WIDTH-currencyLogoX, scaledCurrencyY);
			for (var i = 0; i < CurrencySubmanager.keys; i++) {
				draw_sprite(spr_keyHUD, 0, BASE_RESOLUTION_WIDTH-currencyLogoX-i*20, keyY);
			}
			for (var i = 0; i < CurrencySubmanager.bombs; i++) {
				draw_sprite(spr_bomb, 0, BASE_RESOLUTION_WIDTH-currencyLogoX-i*20, keyY+24);
			}
			draw_set_font(ft_default);
			draw_set_color(c_aqua);
			draw_text(BASE_RESOLUTION_WIDTH-currencyTextX-string_width(string(CurrencySubmanager.staticCurrency)), staticCurrencyY-string_height("a")/2, CurrencySubmanager.staticCurrency);
			draw_set_color(c_fuchsia);
			draw_text(BASE_RESOLUTION_WIDTH-currencyTextX-string_width(string(CurrencySubmanager.scaledCurrency)), scaledCurrencyY-string_height("a")/2, CurrencySubmanager.scaledCurrency);
			
			// Style
			StyleSubmanager.drawHUD();
		}
	}
	
	#endregion
}
GameplaySupermanager.createEvent();
GameplaySupermanager.gameplayStartEvent();

#endregion

TransitionManager.goToGameplayRoom(rm_forest_room2);

randomise();