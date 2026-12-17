function ChaincutterFireSlice(parent) : EntityAction(parent) constructor {
	walkDist = 33;
	distance = 99;
	hitscan = undefined;
	isStrong = false;
	dmg = 5;
	dmgStrong = 7;
	tryStart = function(isStrongI = false) {
		if (canBeDoneStack == 0) {
			start(isStrongI);
		}
	}
	start = function(isStrongI = false) {
		isBeingDone = true;
		canBeDoneStack++;
		isStrong = isStrongI;
		var currDir = INPUT_VALUE_COMMAND.joystick2.returnDirection(_p);
		hitscan = new ActionAssetHitscan(
			_p.x, _p.y,
			currDir,
			new EntityTargetList()
				.interfaces(HealthIFMonomanager)
				.noEntityTags(ENTITY_TAG.partyMember),
			method({dmg: (isStrong) ? dmgStrong : dmg}, function(instI) {
				HealthIFMonomanager.instReceiveDamage(
					instI,
					dmg,
				);
				EffectSubmanager.riseEffect(EFFECT_TYPE.stun, instI, STUN_UNIT*2);
				return false;
			}),
			method({}, function() {
				return true;
			}),
			method({}, function() {
				
			}),
			method({entityAction: other, _p}, function(stopX, stopY) {
				entityAction.stop();
			})
		)
			.setMaxDist(distance)
			.setWalk(
				walkDist,
				method({
					_p,
					currDir,
					isStrong: isStrongI
				}, function(initX, initY, stopX, stopY) {
					instance_create_layer(
						initX, initY,
						QuarterManager.getLayer(QUARTER_LAYER.instances),
						obj_chaincutterFireTrail,
						{
							image_angle: currDir
						}
					);
					if (isStrong) {
						var midX = (initX+stopX)/2;
						var midY = (initY+stopY)/2;
						instance_create_layer(
							initX, initY,
							QuarterManager.getLayer(QUARTER_LAYER.instances),
							obj_chaincutterFireBarrage,
							{
								x1: initX, y1: initY,
								x2: midX, y2: midY
							}
						);
						instance_create_layer(
							initX, initY,
							QuarterManager.getLayer(QUARTER_LAYER.instances),
							obj_chaincutterFireBarrage,
							{
								x1: midX, y1: midY,
								x2: stopX, y2: stopY
							}
						);
					}
					PhysicsMonomanager.setPos(_p.ifPhysics, stopX, stopY);
					with (_p) {
						while (place_meeting(x, y, obj_collision)) {
							PhysicsMonomanager.setPos(
								ifPhysics,
								x - dcos(other.currDir),
								y + dsin(other.currDir)
							);
						}
					}
				})
			)
			.start();
	}
	step = function() {
		cooldown.step();
		if (isBeingDone) {
			hitscan.step();
		}
	}
	stop = function() {
		isBeingDone = false;
		canBeDoneStack--;
	}
}