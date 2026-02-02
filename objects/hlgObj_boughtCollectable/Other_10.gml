/// @description Insert description here
// You can write your code in this editor

// Inherit the parent event
event_inherited();

EntityManager.hlg_addEntityBlueprint(hologramID, ENTITY_TYPE.prop_boughtCollectable, x, y, {
	isCurrencyPrice: isCurrencyPrice,
	priceArr: priceArr,
	collectableEntity: collectableEntity,
	collectableSpr: collectableSpr,
	collectableEntityStruct: collectableEntityStruct,
	limitedPurchases: limitedPurchases
});