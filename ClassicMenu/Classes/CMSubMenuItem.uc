//=============================================================================
// CMSubMenuItem: a button that opens another menu.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMSubMenuItem extends CMButton;

var class<CMMenu> MenuType;

function bool Activate()
{
	Root.Manager.Open(MenuType);
	return true;
}
