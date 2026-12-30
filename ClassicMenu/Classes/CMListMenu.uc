//=============================================================================
// CMListMenu: a menu in the look of the main menu: large entries, no title.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMListMenu extends CMMenu
	abstract;

function ChooseFont(Canvas C)
{
	if ( 0.1 * C.ClipY < 30 )
		ListFont = Root.Skin.SmallMainFont;
	else
		ListFont = Root.Skin.MainFont;
}

function float WantedSpacing(Canvas C)
{
	return Clamp(0.1 * C.ClipY, 16, 48);
}

// Submenus start on the same line as the menu they belong to.
function int AnchorRows(int Rows, float Room)
{
	local CMListMenu First;
	local int Wanted;

	First = CMListMenu(Root.Manager.Stack[0]);
	if ( First == None )
		return Rows;
	Wanted = Clamp(First.ItemCount, 1, Max(1, int(Room / Spacing)));
	if ( (Root.Skin.MaxRows > 0) && (Wanted > Root.Skin.MaxRows) )
		Wanted = Root.Skin.MaxRows;
	return Wanted;
}

function DrawDecoration(Canvas C)
{
}
