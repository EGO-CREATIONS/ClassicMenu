//=============================================================================
// CMValueItem: a label with a value to the right of it.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMValueItem extends CMItem
	abstract;

var float ControlW;          // Width of sliders and spin edits, the same for all.
var float ValueOffset;       // Distance of the value from the label, set by the layout.

function Draw(Canvas C, bool bFocus)
{
	Super.Draw(C, bFocus);
	DrawValue(C, bFocus);
}

function DrawValue(Canvas C, bool bFocus);

function Changed()
{
	ParentMenu.ItemChanged(Self);
}
