//=============================================================================
// CMNamePage: base of pages with a list of any length.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMNamePage extends CMPage
	abstract;

const PerPage = 80;

var array<string> Names;
var CMButton MoreButton;
var int FixedCount;          // Items in front of the list.
var int PageStart;
var bool bFilled;
var localized string MoreText;
var localized string MoreHelp;

// Fills Names.
function Collect();
function NameClicked(CMNameItem Item);

function string NameHelp(int Index)
{
	return "";
}

function Refresh()
{
	if ( bFilled )
		return;
	bFilled = true;
	Collect();
	if ( Array_Size(Names) > PerPage )
		MoreButton = CMButton(AddItem(class'CMButton', MoreText, MoreHelp));
	FixedCount = ItemCount;
	ShowNames();
}

function ShowNames()
{
	local int i;
	local CMNameItem Item;

	for ( i=FixedCount; i<ItemCount; i++ )
		Items[i].Destroy();
	ItemCount = FixedCount;
	for ( i=PageStart; (i<Array_Size(Names)) && (i<PageStart + PerPage); i++ )
	{
		Item = CMNameItem(AddItem(class'CMNameItem', Names[i], NameHelp(i)));
		if ( Item != None )
			Item.Index = i;
	}
	Selected = Clamp(Selected, 0, Max(0, ItemCount - 1));
	FirstRow = 0;
}

function ItemClicked(CMItem Item)
{
	if ( (MoreButton != None) && (Item == MoreButton) )
	{
		PageStart += PerPage;
		if ( PageStart >= Array_Size(Names) )
			PageStart = 0;
		ShowNames();
	}
	else if ( CMNameItem(Item) != None )
		NameClicked(CMNameItem(Item));
}

defaultproperties
{
	MoreText="More..."
	MoreHelp="Show the next part of the list."
}
