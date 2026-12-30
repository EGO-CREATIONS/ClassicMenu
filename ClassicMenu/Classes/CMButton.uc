//=============================================================================
// CMButton: an item that triggers an action of its menu.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMButton extends CMItem;

function bool Activate()
{
	ParentMenu.ItemClicked(Self);
	return true;
}
