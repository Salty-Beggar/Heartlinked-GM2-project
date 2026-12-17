/// @description Insert description here
// You can write your code in this editor

for (var i = 0; i < EFFECT_TYPE_AMOUNT; i++) {
	var curEffectType = EffectSubmanager.effectTypes[i];
	if (!instance_exists(id)) return;
	if (curEffectType.entitySample.includesInst(id)) {
		if (effectStacks[i] != 0) {
			show_debug_message(effectStacks);
			EffectSubmanager.stepEffect(id, i);
		}
	}
}