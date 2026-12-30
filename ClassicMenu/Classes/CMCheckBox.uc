//=============================================================================
// CMCheckBox: an on/off value with a box and a caption.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMCheckBox extends CMValueItem;

var bool bChecked;
var string OnText, OffText;

function DrawValue(Canvas C, bool bFocus)
{
	if ( bChecked )
		Root.Skin.DrawCheckBox(C, TextX + ValueOffset, TextY(C), H, true, OnText, bFocus);
	else
		Root.Skin.DrawCheckBox(C, TextX + ValueOffset, TextY(C), H, false, OffText, bFocus);
}

function float ValueWidth(Canvas C)
{
	return Root.Skin.CheckBoxSize(ParentMenu.Spacing) + 8
		+ FMax(Root.Skin.TextWidth(C, ParentMenu.ListFont, OnText), Root.Skin.TextWidth(C, ParentMenu.ListFont, OffText));
}

function bool Change(int Dir)
{
	bChecked = !bChecked;
	Changed();
	return true;
}

function bool Activate()
{
	return Change(1);
}
