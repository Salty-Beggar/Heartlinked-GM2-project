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
}