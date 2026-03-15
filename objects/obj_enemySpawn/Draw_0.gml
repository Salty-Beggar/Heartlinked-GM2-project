/// @description Insert description here
// You can write your code in this editor

if (hasSpawned) return;

if (isSpawning) {
	if (spawnFramesCur <= appearFrames) {
		draw_sprite_ext(
			enemySpr, 0, x, y,
			1.0, 1.0,
			0,
			c_white,
			0.5+random(0.5)
		);
	}
	
	if (spawnFramesCur <= warningAppearFrames) {
		if (enemyModifier == ENEMY_MODIFIER.radiant) {
			var curAlpha = min(1.0, (spawnFrames-spawnFramesCur - (spawnFrames-warningAppearFrames))/(warningAppearFrames-appearFrames));
			draw_sprite_ext(spr_radiantWarning, 0, x, y, warningAngle1Size, warningAngle1Size, warningAngle1, c_white, curAlpha*0.6);
			draw_sprite_ext(spr_radiantWarning, 0, x, y, warningAngle2Size, warningAngle2Size, warningAngle2, c_white, curAlpha*0.6);
		}
	}
}