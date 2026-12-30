//=============================================================================
// CMKeyItem: one action and the keys bound to it.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMKeyItem extends CMValueItem;

var string Alias, Key1, Key2;
var byte LastCode;           // Key pressed last.

function string ValueText()
{
	local CMKeysPage Page;

	Page = CMKeysPage(ParentMenu);
	if ( Root.Capture == Self )
		return Page.PressText;
	if ( Key1 == "" )
		return Page.UnboundText;
	if ( Key2 == "" )
		return Key1;
	return Key1$Page.OrText$Key2;
}

function DrawValue(Canvas C, bool bFocus)
{
	Root.Skin.DrawString(C, ParentMenu.ListFont, TextX + ValueOffset, TextY(C), ValueText(), bFocus);
}

function float ValueWidth(Canvas C)
{
	return FMax(Root.Skin.TextWidth(C, ParentMenu.ListFont, CMKeysPage(ParentMenu).PressText),
		Root.Skin.TextWidth(C, ParentMenu.ListFont, ValueText()));
}

// The console hands the next key to this item.
function bool Activate()
{
	Root.Capture = Self;
	return true;
}

function KeyPressed(byte Code)
{
	local string KeyName;

	Root.Capture = None;
	// Escape cancels, the function keys keep their meaning.
	if ( (Code == 27) || ((Code >= 112) && (Code <= 121)) )
		return;
	KeyName = RunCommand("KEYNAME "$Code);
	if ( KeyName != "" )
	{
		LastCode = Code;
		CMKeysPage(ParentMenu).Assign(Self, KeyName);
	}
}

function Erase()
{
	CMKeysPage(ParentMenu).Unassign(Self);
}
