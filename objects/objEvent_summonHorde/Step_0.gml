/// @description Insert description here
// You can write your code in this editor

if (isActive) {
	if (!hasHordeStarted || (hasEnemyAmntPeaked && instance_number(obj_enemyParent) == curWaveEnemyLowerBound)) {
		hasHordeStarted = true;
		advanceHorde();
	}
	if (!hasEnemyAmntPeaked && instance_number(obj_enemyParent) != curWaveEnemyLowerBound) {
		hasEnemyAmntPeaked = true;
	}
}