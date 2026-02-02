/// @description Insert description here
// You can write your code in this editor

if (dropsCurrency) for (var i = 0; i < currencyDrop; i++) {
	instance_create_layer(x, y, "Instances", obj_currencyCollectable, {dir: irandom(359)});
}

//StyleSubmanager.addStyle(100, "KILL");
StyleSubmanager.updateCombo();