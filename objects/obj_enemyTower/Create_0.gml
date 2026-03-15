/// @description Insert description here
// You can write your code in this editor

// Inherit the parent event
event_inherited();

effectResistance[EFFECT_TYPE.stun] = 3*STUN_UNIT;

notifySlashStop = function() {
	
}

directionManager = {
	
}

ifHlth.receiveDamageExtra = function(instI, dmgI, extraInfoI) {
	if (struct_exists(extraInfoI, "dir")) {
		if (abs(angle_difference(extraInfoI.dir+180, shield.dir)) < shield.defenseAngle) {
			audio_play_sound(snd_towerDefense, 0, false, 0.6, 0, 0.8+random(0.3));
			return {
				instI,
				dmgI: 0,
				extraInfoI
			}
		}
	}
	return undefined;
}

movement = {
	_p: other,
	canBeDoneStack: 0,
	maxSpd: 0.75,
	spdAdd: 1,
	step: function() {
		if (canBeDoneStack != 0) return;
		var weightedAvg = [];
		var totalWeight = 0;
		for (var i = 0; i < instance_number(obj_enemyTower); i++) {
			var curEnemy = instance_find(obj_enemyTower, i++);
			if (curEnemy.id == _p.id) continue;
			var _dist = point_distance(_p.x, _p.y, curEnemy.x, curEnemy.y);
			//  
			if (_dist < 50) {
				var weight = min(1.0, _dist/1);
				PhysicsMonomanager.targetMaxSpeedToDirection(_p.ifPhysics, 
					weight*maxSpd*1*_p.speedMultiplier, weight*spdAdd*_p.speedMultiplier,
				point_direction(curEnemy.x, curEnemy.y, _p.x, _p.y));
			}
		}
		/*if (array_length(weightedAvg) != 0) {
			targDir = weightedAvg[0][0];
			var curWeight = weightedAvg[0][1];
			for (var i = 1; i < array_length(weightedAvg); i++) {
				show_debug_message(30);
				show_debug_message(330);
				show_debug_message(angle_difference(330, 30));
				targDir = targDir*curWeight+angle_difference(targDir, weightedAvg[i][0])*weightedAvg[i][1];
				/*if (angle_difference(targDir, weightedAvg[i][0]) <= 0)
					targDir = targDir*curWeight + weightedAvg[i][0]*weightedAvg[i][1];
				else 
					targDir = targDir*curWeight - weightedAvg[i][0]*weightedAvg[i][1];*
				curWeight += weightedAvg[i][1];
				targDir /= totalWeight;
			}
		}*/
		var targDir = point_direction(_p.x, _p.y, TAGGED_MEMBER_INST.x, TAGGED_MEMBER_INST.y);
		PhysicsMonomanager.targetMaxSpeedToDirection(
			_p.ifPhysics,
			maxSpd*_p.speedMultiplier,
			spdAdd*_p.speedMultiplier,
			targDir
		);
	}
}

shield = {
	_p: other,
	canBeDoneStack: 0,
	isRotatingStack: 0,
	dir: point_direction(x, y, TAGGED_MEMBER_INST.x, TAGGED_MEMBER_INST.y),
	dirSpd: 0.85,
	defenseAngle: 80,
	step: function() { 
		if (isRotatingStack == 0) {
			var targDir = point_direction(_p.x, _p.y, TAGGED_MEMBER_INST.x, TAGGED_MEMBER_INST.y);
		
			var dirDiff = targDir - dir;
			if (abs(dirDiff-sign(dirDiff)*360) < abs(dirDiff))
				dirDiff = dirDiff-sign(dirDiff)*360;
			dir += sign(dirDiff)*dirSpd*_p.speedMultiplier;
			if (dir >= 360) dir -= 360;
			if (dir < 0) dir += 360;
		}
		
		if (canBeDoneStack == 0) {
			with (_p) {
				mask_index = spr_towerShield;
				image_angle = shield.dir;
			
				for (var i = 0; i < instance_number(obj_archerArrow); i++) {
					var curInst = instance_find(obj_archerArrow, i);
					if (place_meeting(x, y, curInst) && abs(angle_difference(shield.dir, curInst.dir+180)) <= shield.defenseAngle) {
						curInst.dir = shield.dir;
						curInst.image_angle = curInst.dir;
						PhysicsMonomanager.setHSpeed(curInst.ifPhysics,  curInst.spd*dcos(curInst.dir));
						PhysicsMonomanager.setVSpeed(curInst.ifPhysics,  curInst.spd*-dsin(curInst.dir));
						audio_play_sound(snd_towerDefense, 0, false, 0.6, 0, 0.8+random(0.3));
					}
				}
				for (var i = 0; i < instance_number(obj_chaincutterFireProj); i++) {
					var curInst = instance_find(obj_chaincutterFireProj, i);
					if (place_meeting(x, y, curInst) && abs(angle_difference(shield.dir, curInst.dir+180)) <= shield.defenseAngle) {
						instance_destroy(curInst);
						i--;
					}
				}
			
				mask_index = spr_enemyTower;
				image_angle = 0;
			
			}
		}
	},
	drawShield: function() {
		if (canBeDoneStack != 0) return;
		var shieldHeight = 15;
		for (var i = 0; i <= shieldHeight; i++) {
			var curBlend = c_orange;
			var curAlpha = 0.2;
			if (i == shieldHeight) {
				curBlend = c_yellow;
				curAlpha = 1.0;
			}
			draw_sprite_ext(
				spr_towerShield, 0, _p.x, _p.y-i,
				1.0, 1.0,
				dir,
				curBlend,
				curAlpha
			);
		}
	},
	draw: function() {
		if (dir >= 180) return;
		drawShield();
	},
	drawEnd: function() {
		if (dir < 180) return;
		drawShield();
	}
}

slash = ActionObjectManager.slash.construct(self);

thrust = {
	_p: other,
	isBeingDone: false,
	canBeDoneStack: 0,
	
	startDistance: 60,
	
	dir: 0,
	dirSpd: 1.3,
	animFrames: sprite_get_number(spr_towerThrust),
	animFramesCur: 0,
	animSpd: 2,
	animSpdCur: 0,
	restFrames: 70,
	restFramesCur: 0,
	
	slashHitFunction: function(instI) {
		if (instI.id == TAGGED_MEMBER_INST.id) {
			PartyManager.damageParty(10);
		}
	},
	
	isDelaying: false,
	delayFrames: 67,
	delayFramesCur: 0,
	
	startDelay: function() {
		isDelaying = true;
		animFramesCur = 0;
		delayFramesCur = 0;
		//_p.shield.isRotatingStack++;
		_p.movement.canBeDoneStack++;
		var playerAngle = point_direction(_p.x, _p.y, TAGGED_MEMBER_INST.x, TAGGED_MEMBER_INST.y)+180;
		dir = playerAngle-180;
		PhysicsMonomanager.setHSpeed(_p.ifPhysics, dcos(playerAngle)*3);
		PhysicsMonomanager.setVSpeed(_p.ifPhysics, -dsin(playerAngle)*3);
		audio_play_sound(snd_enemyDelay, 0, false, 1.0);
	},
	stopDelay: function() {
		isDelaying = false;
		//_p.shield.isRotatingStack--;
		_p.movement.canBeDoneStack--;
	},
	start: function() {
		
		var playerAngle = dir; //point_direction(_p.x, _p.y, TAGGED_MEMBER_INST.x, TAGGED_MEMBER_INST.y);
		PhysicsMonomanager.setHSpeed(_p.ifPhysics, dcos(playerAngle)*5);
		PhysicsMonomanager.setVSpeed(_p.ifPhysics, -dsin(playerAngle)*5);
		
		isBeingDone = true;
		animSpdCur = 0;
		restFramesCur = 0;
		//_p.shield.isRotatingStack++;
		_p.movement.canBeDoneStack++;
		_p.slash.startDefault(
			3,
			spr_towerThrust,
			playerAngle,
			EntityManager.constructInstTargetList(
				[ENTITY_TAG.partyMember]
			),
			slashHitFunction
		);
	},
	stop: function() {
		//_p.shield.isRotatingStack--;
		_p.movement.canBeDoneStack--;
		isBeingDone = false;
	},
	step: function() {
		
		var targDir = point_direction(_p.x, _p.y, TAGGED_MEMBER_INST.x, TAGGED_MEMBER_INST.y);
		
		var dirDiff = targDir - dir;
		if (abs(dirDiff-sign(dirDiff)*360) < abs(dirDiff))
			dirDiff = dirDiff-sign(dirDiff)*360;
		dir += sign(dirDiff)*dirSpd*_p.speedMultiplier;
		if (dir >= 360) dir -= 360;
		if (dir < 0) dir += 360;
		
		if (isDelaying) {
			delayFramesCur += _p.speedMultiplier;
			if (delayFramesCur >= delayFrames) {
				stopDelay();
				start();
			}
		}
		
		if (isBeingDone) {
			restFramesCur += _p.speedMultiplier;
			if (restFramesCur >= restFrames)
				stop();
			
			if (animFramesCur < animFrames-1) {
				animSpdCur += _p.speedMultiplier;
				if (animSpdCur >= animSpd) {
					animFramesCur++;
					animSpdCur = 0;
				}
			}
		}
		
		if (point_distance(_p.x, _p.y, TAGGED_MEMBER_INST.x, TAGGED_MEMBER_INST.y) <= startDistance) {
			if (canBeDoneStack == 0 && !isBeingDone && !isDelaying)
				startDelay();
		}
	},
	draw: function() {
		if (isBeingDone) {
			draw_sprite_ext(
				spr_towerThrust,
				animFramesCur,
				_p.x, _p.y,
				1.0, 1.0,
				_p.slash.direction,
				c_white,
				1.0
			);
		}else if (isDelaying) {
			draw_set_colour(c_lime);
			draw_set_alpha(random(0.8));
			draw_line_width(_p.x, _p.y, _p.x+dcos(dir)*80, _p.y-dsin(dir)*80, 4);
			draw_set_alpha(1.0);
			draw_sprite_ext(
				spr_towerThrust,
				animFramesCur,
				_p.x, _p.y,
				1.0, 1.0,
				dir,
				c_white,
				1.0
			);
		}
	}
}
