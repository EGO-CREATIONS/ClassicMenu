//=============================================================================
// CMGroupItem: heading of a group of entries. It cannot be selected.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMGroupItem extends CMTextLine;

function Draw(Canvas C, bool bFocus)
{
	Super.Draw(C, bFocus);
	Root.Skin.DrawBox(C, TextX, Y + H - 3, W - 2 * (TextX - X), 1, Root.Skin.FrameColor);
}

defaultproperties
{
	bHeading=True
	bSkipped=True
}
