/// @description Insert description here
// You can write your code in this editor

event_inherited();

ifPhysics.appliesCollisionBase = false;
ifPhysics.onCollisionEvent = function(hDirI, vDirI) {
	if (hDirI != 0) PhysicsMonomanager.setHSpeed(ifPhysics, ifPhysics.hSpd*-abs(hDirI));
	if (vDirI != 0) PhysicsMonomanager.setVSpeed(ifPhysics, ifPhysics.vSpd*-abs(vDirI));
}


var initAngle = irandom(359);
PhysicsMonomanager.setHSpeed(ifPhysics, dcos(initAngle)*1);
PhysicsMonomanager.setVSpeed(ifPhysics, -dsin(initAngle)*1);

movement = {
	_p: other,
	spd: 1.5,
	direction: irandom(359),
	isBeingDone: true,
	step: function() {
		if (PhysicsMonomanager.getSpeed(_p.ifPhysics) > spd) {
			PhysicsMonomanager.targetNullSpeed(_p.ifPhysics, 0.5*_p.speedMultiplier);
		}else if (PhysicsMonomanager.getSpeed(_p.ifPhysics) < spd) {
			var curAngle = PhysicsMonomanager.getDirection(_p.ifPhysics);
			PhysicsMonomanager.setHSpeed(_p.ifPhysics, dcos(curAngle)*spd*_p.speedMultiplier);
			PhysicsMonomanager.setVSpeed(_p.ifPhysics, -dsin(curAngle)*spd*_p.speedMultiplier);
		}
	}
}

shooting = {
	_p: other,
	direction: irandom(119),
	cooldownCur: 0,
	cooldown: 100,
	telegraphAppearFrames: 40,
	telegraphRemainFrames: 20,
	remainDirection: 0,
	remainX: -100,
	remainY: -100,
	step: function() {
		direction += 2;
		cooldownCur += _p.speedMultiplier;
		if (cooldownCur >= cooldown) {
			cooldownCur -= cooldown;
			EntityManager.instantiateEntity(
				ENTITY_TYPE.projectile_triangleProjectile,
				_p.x, _p.y,
				{
					dir: direction,
					dmg: 10,
					speedMultiplier: _p.speedMultiplier
				}
			);
			EntityManager.instantiateEntity(
				ENTITY_TYPE.projectile_triangleProjectile,
				_p.x, _p.y,
				{
					dir: direction+120,
					dmg: 10,
					speedMultiplier: _p.speedMultiplier
				}
			);
			EntityManager.instantiateEntity(
				ENTITY_TYPE.projectile_triangleProjectile,
				_p.x, _p.y,
				{
					dir: direction+240,
					dmg: 10,
					speedMultiplier: _p.speedMultiplier
				}
			);
			remainDirection = direction;
			remainX = _p.x;
			remainY = _p.y;
			audio_play_sound(snd_triangleShoot, 0, false, 0.6, 0, 0.8*_p.speedMultiplier+random(0.5*_p.speedMultiplier));
		}
	},
	drawTelegraph: function(dirI, xI, yI) {
		draw_set_color(c_white);
		var lineLength = 90;
		var angles = [dirI, dirI+120, dirI+240];
		draw_line_width(xI, yI, xI+dcos(angles[0])*lineLength, yI-dsin(angles[0])*lineLength, 2);
		draw_line_width(xI, yI, xI+dcos(angles[1])*lineLength, yI-dsin(angles[1])*lineLength, 2);
		draw_line_width(xI, yI, xI+dcos(angles[2])*lineLength, yI-dsin(angles[2])*lineLength, 2);
	},
	draw: function() {
		
		draw_set_alpha(max(0, (cooldownCur-cooldown+telegraphAppearFrames)/telegraphAppearFrames*0.5));
		drawTelegraph(direction, _p.x, _p.y);
		
		draw_set_alpha(max(0, (telegraphRemainFrames-cooldownCur)/telegraphRemainFrames*0.8));
		drawTelegraph(remainDirection, remainX, remainY);
		
		draw_set_alpha(1.0);
	}
}
