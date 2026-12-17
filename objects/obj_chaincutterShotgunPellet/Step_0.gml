
var currAdd = min(distance - currDistance, spd);
currDistance += currAdd;

x += dcos(dir)*currAdd;
y -= dsin(dir)*currAdd;

if (currDistance >= distance) {
	instance_destroy();
	new ChaincutterShotgunShot(self)
		.start(
			x, y, dir
		);
}