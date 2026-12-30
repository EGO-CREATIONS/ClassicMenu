//=============================================================================
// CMPlaceholderPage: says that something is not built yet.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMPlaceholderPage extends CMPage;

var localized string BackText, MissingText;

function Setup()
{
	AddItem(class'CMButton', BackText, MissingText);
}

function ItemClicked(CMItem Item)
{
	Root.Manager.Back();
}

defaultproperties
{
	Title="Info"
	BackText="Back"
	MissingText="This menu has not yet been implemented."
}
