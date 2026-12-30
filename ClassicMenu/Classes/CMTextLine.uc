//=============================================================================
// CMTextLine: a line of text, for help and credits.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMTextLine extends CMItem;

var bool bHeading;

function Draw(Canvas C, bool bFocus)
{
	Root.Skin.DrawString(C, ParentMenu.ListFont, TextX, TextY(C), Text, bFocus || bHeading);
}
