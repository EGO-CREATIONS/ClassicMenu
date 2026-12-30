//=============================================================================
// CMSlotData: what this menu remembers about each save slot, in User.ini.
// The save files themselves cannot be read without loading them.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMSlotData extends CMObject
	config(user);

var globalconfig string SlotName[20];     // Valid while it matches the slot.
var globalconfig string LevelTitle[20];
var globalconfig string MapName[20];
var globalconfig string SavedOn[20];
var globalconfig string WeaponName[20];
var globalconfig int NaPali[20], Skill[20], HitPoints[20], ArmorPoints[20], AmmoCount[20], Kills[20], Secrets[20], PlayTime[20];
