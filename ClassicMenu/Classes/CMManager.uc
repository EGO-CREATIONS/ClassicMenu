//=============================================================================
// CMManager: the stack of open menus.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMManager extends CMObject
	transient;

var CMMenu Stack[8];
var int Depth;
var bool bCloseRequested;     // Set by items which leave the menu.

function bool IsOpen()
{
	return Depth > 0;
}

function CMMenu Top()
{
	if ( Depth == 0 )
		return None;
	return Stack[Depth - 1];
}

function Open(class<CMMenu> MenuType)
{
	local CMMenu M;

	if ( (MenuType == None) || (Depth >= ArrayCount(Stack)) )
		return;
	M = Spawn(MenuType);
	M.Init(Root);
	M.Setup();
	Stack[Depth++] = M;
	if ( M.Animates() )
		M.OpenAmount = 0;
	else
		M.OpenAmount = 1;
}

// Closes all menus with the next tick, when no menu code is running any more.
function RequestClose()
{
	bCloseRequested = true;
}

// While a menu is closing it takes no input.
function bool Busy()
{
	return bCloseRequested || ((Depth > 0) && Stack[Depth - 1].bClosing);
}

function Back()
{
	if ( (Depth == 0) || Busy() )
		return;
	Stack[Depth - 1].MouseRelease();
	Stack[Depth - 1].Closed();
	if ( Stack[Depth - 1].AnimatesClose() )
		Stack[Depth - 1].bClosing = true;
	else
		RemoveTop();
}

function RemoveTop()
{
	Stack[Depth - 1].Dispose();
	Stack[--Depth] = None;
	if ( Depth == 0 )
		Root.CloseMenus();
}

function Update(float Delta)
{
	local int i;

	if ( bCloseRequested )
	{
		Root.CloseMenus();
		return;
	}
	for ( i=0; i<Depth; i++ )
		Stack[i].Update(Delta);
	if ( Busy() && (Stack[Depth - 1].OpenAmount <= 0) )
		RemoveTop();
}

// Closes everything at once.
function CloseAll()
{
	bCloseRequested = false;
	while ( Depth > 0 )
	{
		if ( !Stack[Depth - 1].bClosing )
			Stack[Depth - 1].Closed();
		Stack[Depth - 1].Dispose();
		Stack[--Depth] = None;
	}
}
