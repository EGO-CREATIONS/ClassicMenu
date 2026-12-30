//=============================================================================
// CMPageControl: the row of tabs of a window.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMPageControl extends CMComponent;

var string Captions[8];
var float TabX[8], TabW[8];
var int TabCount;

function AddTab(string Caption)
{
	if ( TabCount < ArrayCount(Captions) )
		Captions[TabCount++] = Caption;
}

function float NeededWidth(Canvas C)
{
	local int i;
	local float Sum;

	for ( i=0; i<TabCount; i++ )
		Sum += Root.Skin.TextWidth(C, Root.Skin.ListFont, Captions[i]) + 28;
	return Sum;
}

function Draw(Canvas C, int Current, bool bFocus)
{
	local int i;
	local float Left;

	Left = X;
	Root.Skin.DrawBox(C, X, Y + H - 1, W, 1, Root.Skin.FrameColor);
	for ( i=0; i<TabCount; i++ )
	{
		TabX[i] = Left;
		TabW[i] = Root.Skin.TextWidth(C, Root.Skin.ListFont, Captions[i]) + 24;
		Root.Skin.DrawTab(C, TabX[i], Y, TabW[i], H, Captions[i], i == Current, bFocus && (i == Current));
		Left += TabW[i] + 4;
	}
}

function int TabAt(float MX, float MY)
{
	local int i;

	if ( (MY < Y) || (MY >= Y + H) )
		return -1;
	for ( i=0; i<TabCount; i++ )
		if ( (MX >= TabX[i]) && (MX < TabX[i] + TabW[i]) )
			return i;
	return -1;
}
