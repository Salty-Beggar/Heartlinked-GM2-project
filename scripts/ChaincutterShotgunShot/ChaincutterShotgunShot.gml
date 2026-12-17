function ChaincutterShotgunShot(parent) : EntityAction(parent) constructor {
	maxDmg = 7;
	radius = 80;
	arc = 70;
	explosion = undefined;
	start = function(xI, yI, directionI) {
		explosion = new ActionAssetExplosion(
			xI, yI,
			radius,
			new EntityTargetList()
				.interfaces(HealthIFMonomanager)
				.noEntityTags(ENTITY_TAG.partyMember),
			method({ radius, maxDmg }, function(instI, distanceI) {
				HealthIFMonomanager.instReceiveDamage(
					instI,
					(radius-distanceI)/radius*maxDmg
				);
				EffectSubmanager.addEffectStacks(
					EFFECT_TYPE.burn,
					instI,
					BURN_UNIT
				);
			}),
			method({xI, yI}, function(direction1I, direction2I, radiusI) {
				instance_create_layer(
					xI, yI,
					QuarterManager.getLayer(QUARTER_LAYER.instances),
					obj_chaincutterShotgunTrail,
					{
						direction1: direction1I,
						direction2: direction2I,
						radius: radiusI
					}
				);
			})
		)
			.setArc(directionI, arc)
			.start();
		return self;
	}
}