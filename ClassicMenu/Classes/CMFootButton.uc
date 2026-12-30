//=============================================================================
// CMFootButton: the button in the lower right corner of a window page.
// It is not a row of the list, so it stays put while the list scrolls.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMFootButton extends CMButton;

function float WantedWidth(Canvas C)
{
	return FMax(140, LabelWidth(C) + 40);
}

// Open unfolds the focus bar, like the one of the list.
function DrawButton(Canvas C, bool bFocus, float Open)
{
	local int Shift;

	if ( bFocus )
		Root.Skin.DrawFocusBar(C, X, Y, W, H, Open);
	Shift = Root.Skin.DrawButtonFace(C, X, Y, W, H, Root.Skin.FrameColor);
	Root.Skin.DrawString(C, ParentMenu.ListFont, X + 0.5 * (W - LabelWidth(C)) + Shift, TextY(C) + Shift, Text, bFocus);
}
