/// @description Insert description here
// You can write your code in this editor

// Inherit the parent event
event_inherited();

EntityManager.hlg_addEntityBlueprint(hologramID, ENTITY_TYPE.prop_currencyExchanger, x, y, {
	baseCost: baseCost,
	costIncreasePerExchange: costIncreasePerExchange,
	currencyPerExchange: currencyPerExchange
});