//=============================================================================
// CMItem: one selectable line of a menu.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMItem extends CMComponent
	abstract;

var CMMenu ParentMenu;
var string Text, HelpText;
var bool bSkipped;           // Never selected, such as a group heading.
var float TextX;             // Left edge of the label. X to X+W is the clickable row.

function float TextY(Canvas C)
{
	return Root.Skin.TextTop(C, ParentMenu.ListFont, Y, H);
}

function Draw(Canvas C, bool bFocus)
{
	Root.Skin.DrawString(C, ParentMenu.ListFont, TextX, TextY(C), Text, bFocus);
}

function float LabelWidth(Canvas C)
{
	return Root.Skin.TextWidth(C, ParentMenu.ListFont, Text);
}

// Width needed for a value next to the label, 0 = no value.
function float ValueWidth(Canvas C)
{
	return 0;
}

// Enter key. Returns true if something happened.
function bool Activate()
{
	return false;
}

// Left (-1) and Right (+1) keys. Returns true if the value changed.
function bool Change(int Dir)
{
	return false;
}

// Left mouse button. Returns true if the item wants to be dragged.
function bool Click(float MX, float MY)
{
	if ( Activate() )
		Root.Skin.PlayEnter();
	return false;
}

function Drag(float MX, float MY);

// Delete key.
function Erase();
