/// @description Insert description here
// You can write your code in this editor

drawConfig = ActionObjectManager.rail.constructConfig(
	undefined,
	undefined,
	function(railI) {
		show_debug_message("PINTUS");
		ActionObjectManager.rail.stop(railI);
	},
	undefined,
	function(railI, initX, initY, hitX, hitY) {
		draw_set_alpha(random(0.5));
		
		draw_set_colour(c_yellow);
		draw_line_width(initX, initY, hitX, hitY, 2);
		
		draw_set_alpha(1.0);
	}
);

ActionObjectManager.rail.start(
		drawConfig,
		new EntityManager.EntitySample(),
		x, y,
		aimAngle,
		
	);

drawSelfDefault();