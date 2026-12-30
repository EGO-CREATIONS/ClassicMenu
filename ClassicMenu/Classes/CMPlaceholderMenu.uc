//=============================================================================
// CMPlaceholderMenu: window for menus that are not built yet.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMPlaceholderMenu extends CMWindow
	abstract;

function Setup()
{
	AddPage(class'CMPlaceholderPage');
}
