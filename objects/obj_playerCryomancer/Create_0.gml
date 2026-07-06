// Inherit the parent event
event_inherited();

beam = {
    _p: other,
    types: {
        weak: {
            trailWidth: 2,
        }
    },
    start: function(typeI) {
        ActionObjectManager.rail.start(
            ActionObjectManager.rail.constructConfig(
                function() {
                    
                },
                function(railI, entityI) {
                    entityI.isFrozen = true;
                    ActionObjectManager.rail.stop(railI);
                },
                function(railI, collisionI) {
                    ActionObjectManager.rail.stop(railI);
                },
                function() {
                    
                },
                function(railI, x1I, y1I, x2I, y2I) {
                    GameplaySupermanager.instanceCreateLayer(0, 0, QUARTER_LAYER.instances, obj_cryomancerBeamTrail, {
                        x1: x1I,
                        y1: y1I,
                        x2: x2I,
                        y2: y2I,
                        width: 2,
                        lifetime: 30
                    });
                }
            ),
            new EntityManager.EntitySample().entityTags(ENTITY_TAG.projectile),
            _p.x, _p.y,
            InputManager.inputValueCommands.joystick2.returnDirection(_p)
        )
    }
}
