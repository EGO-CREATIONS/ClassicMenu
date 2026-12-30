//=============================================================================
// CMModItem: entry of another package in the mod menu.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMModItem extends Info
	abstract;

// How to register an item is described in README.txt.

var localized string MenuCaption, MenuHelp;
var class<CMMenu> MenuClass; // Opened when chosen, unless Execute is replaced.

static function Execute(CMMenu Caller, PlayerPawn P)
{
	if ( default.MenuClass != None )
		Caller.Root.Manager.Open(default.MenuClass);
}
