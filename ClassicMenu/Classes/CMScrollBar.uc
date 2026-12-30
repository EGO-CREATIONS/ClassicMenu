//=============================================================================
// CMScrollBar: arrows, track and thumb of a list that does not fit.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMScrollBar extends CMComponent;

var float GrabOffset;        // Distance between mouse and top of the thumb.

function float TrackTop()
{
	return Y + W;
}

function float TrackHeight()
{
	return FMax(1, H - 2 * W);
}

function float ThumbHeight(int Total, int Visible)
{
	return FMin(TrackHeight(), FMax(8, TrackHeight() * Visible / Total));
}

function float ThumbTop(int Total, int Visible, int First)
{
	return TrackTop() + (TrackHeight() - ThumbHeight(Total, Visible)) * First / FMax(1, Total - Visible);
}

// -1/1 = arrow up/down, 0 = thumb, -2/2 = track above/below the thumb.
function int PartAt(float MY, int Total, int Visible, int First)
{
	if ( MY < TrackTop() )
		return -1;
	if ( MY >= Y + H - W )
		return 1;
	if ( MY < ThumbTop(Total, Visible, First) )
		return -2;
	if ( MY >= ThumbTop(Total, Visible, First) + ThumbHeight(Total, Visible) )
		return 2;
	return 0;
}

function Grab(float MY, int Total, int Visible, int First)
{
	GrabOffset = MY - ThumbTop(Total, Visible, First);
}

// Row for the dragged thumb.
function int RowAt(float MY, int Total, int Visible)
{
	local float Range;

	Range = FMax(1, TrackHeight() - ThumbHeight(Total, Visible));
	return int(FClamp((MY - GrabOffset - TrackTop()) / Range, 0, 1) * (Total - Visible) + 0.5);
}

function Draw(Canvas C, int Total, int Visible, int First, bool bLit)
{
	Root.Skin.DrawScrollBar(C, X, Y, W, H, ThumbTop(Total, Visible, First), ThumbHeight(Total, Visible), bLit);
}
