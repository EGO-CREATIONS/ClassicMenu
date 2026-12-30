//=============================================================================
// CMMenu: a list of items. Derive from it and add items in Setup.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMMenu extends CMObject
	abstract;

var localized string Title;

var CMItem Items[96];
var int ItemCount, Selected;
var CMItem DragItem;
var bool bConfigChanged;

// Layout of the list, set by Layout.
var float ListX, ListY, Spacing, PanelW;
var float LabelW, ValueW, ContentW;
var float ControlW;          // Width shared by all sliders and spin edits.
var float ColumnOffset;      // Distance of the values from the labels.
var bool bNoFocus;           // Set while something else has the focus.
var float BarX, BarW;        // Horizontal extent of the selection bar.

// Animation. Set bAnimated to False in the defaults of a menu to switch it off,
// or bAnimations in the ini file to switch it off everywhere.
var bool bAnimated;
var float OpenAmount;        // 0 = closed, 1 = open.
var bool bClosing;
var int BarRow;              // Row the selection bar is drawn on.
var float BarOpen;           // 0 = folded shut, 1 = unfolded.

// Scrolling.
var int FirstRow, VisibleRows;
var CMScrollBar ScrollBar;
var float SideX;             // Left edge of the scroll bar.
var bool bDragBar;
var float ScrollGlow;        // Seconds the bar stays lit after scrolling with the mouse.
var Font ListFont;

function Setup();

function CMItem AddItem(class<CMItem> ItemType, string InText, string InHelp)
{
	local CMItem Item;

	if ( ItemCount >= ArrayCount(Items) )
		return None;
	Item = Spawn(ItemType);
	Item.Init(Root);
	Item.ParentMenu = Self;
	Item.Text = InText;
	Item.HelpText = InHelp;
	Items[ItemCount++] = Item;
	return Item;
}

function AddSubMenu(string InText, string InHelp, class<CMMenu> MenuType)
{
	local CMSubMenuItem Item;

	Item = CMSubMenuItem(AddItem(class'CMSubMenuItem', InText, InHelp));
	if ( Item != None )
		Item.MenuType = MenuType;
}

// Events for derived menus.
function ItemClicked(CMItem Item);
function Refresh();
function SaveSettings();

function ItemChanged(CMItem Item)
{
	bConfigChanged = true;
}

function Closed()
{
	if ( bConfigChanged )
		SaveSettings();
}

// Removes the menu and its items.
function Dispose()
{
	local int i;

	for ( i=0; i<ItemCount; i++ )
		Items[i].Destroy();
	if ( ScrollBar != None )
		ScrollBar.Destroy();
	Destroy();
}

function ChooseFont(Canvas C)
{
	ListFont = Root.Skin.ListFont;
}

function float WantedSpacing(Canvas C)
{
	return Clamp(0.045 * C.ClipY, 18, 34);
}

// Other objects ask here: UnrealScript cannot reach into an array this large.
function string SelectedHelp()
{
	if ( ItemCount == 0 )
		return "";
	return Items[Selected].HelpText;
}

function bool Animates()
{
	return bAnimated && Root.Skin.bAnimations;
}

// Whether closing takes a moment. Only the strip and windows have something to show.
function bool AnimatesClose()
{
	return Animates() && (Root.Manager.Stack[0] == Self);
}

function float OpenDuration()
{
	return Root.Skin.OpenTime;
}

function Update(float Delta)
{
	local float Step;

	Step = 1.0;
	if ( Animates() && (OpenDuration() > 0) )
		Step = Delta / OpenDuration();
	if ( bClosing )
		OpenAmount = FMax(0, OpenAmount - Step);
	else
		OpenAmount = FMin(1, OpenAmount + Step);

	UpdateBar(Delta);
}

// The bar folds shut on the old row and unfolds on the new one.
function UpdateBar(float Delta)
{
	local float Step;

	ScrollGlow = FMax(0, ScrollGlow - Delta);
	if ( !Animates() || (Root.Skin.FoldTime <= 0) )
	{
		BarRow = Selected;
		BarOpen = 1;
		return;
	}
	Step = Delta / Root.Skin.FoldTime;
	if ( BarRow == Selected )
		BarOpen = FMin(1, BarOpen + Step);
	else
	{
		BarOpen = FMax(0, BarOpen - Step);
		// A row which has been scrolled away cannot fold, so switch at once.
		if ( (BarOpen <= 0) || (BarRow < FirstRow) || (BarRow >= FirstRow + VisibleRows) )
		{
			BarRow = Selected;
			BarOpen = 0;
		}
	}
}

function bool Scrollable()
{
	return (VisibleRows > 0) && (ItemCount > VisibleRows);
}

// Scrolls so that the selected item can be seen.
function EnsureVisible()
{
	if ( VisibleRows <= 0 )
		return;
	if ( Selected < FirstRow )
		FirstRow = Selected;
	else if ( Selected >= FirstRow + VisibleRows )
		FirstRow = Selected - VisibleRows + 1;
	// The heading of the selected entry comes into view with it.
	if ( (FirstRow == Selected) && (Selected > 0) && (VisibleRows > 1) && Items[Selected - 1].bSkipped )
		FirstRow--;
	FirstRow = Clamp(FirstRow, 0, Max(0, ItemCount - VisibleRows));
}

// Moves the list. The selection follows so that it stays on screen.
function ScrollTo(int Row)
{
	if ( !Scrollable() )
		return;
	Row = Clamp(Row, 0, ItemCount - VisibleRows);
	if ( Row == FirstRow )
		return;
	FirstRow = Row;
	Selected = Clamp(Selected, FirstRow, FirstRow + VisibleRows - 1);
	// Move off a heading, downwards if the list allows it.
	while ( Items[Selected].bSkipped && (Selected < FirstRow + VisibleRows - 1) )
		Selected++;
	while ( Items[Selected].bSkipped && (Selected > 0) )
		Selected--;
}

// Text boxes like to be wide.
function float EditWidth()
{
	return 220;
}

// Everything is measured, so that other fonts and texts still fit.
function Measure(Canvas C)
{
	local int i;
	local CMSpinEdit E;

	ChooseFont(C);
	Spacing = FMax(WantedSpacing(C), Root.Skin.TextHeight(C, ListFont) + 4);
	LabelW = 0;
	ValueW = 0;
	ControlW = Root.Skin.ControlWidth(0);
	for ( i=0; i<ItemCount; i++ )
	{
		LabelW = FMax(LabelW, Items[i].LabelWidth(C));
		ValueW = FMax(ValueW, Items[i].ValueWidth(C));
		E = CMSpinEdit(Items[i]);
		if ( E != None )
			ControlW = FMax(ControlW, E.BoxWidth);
		if ( CMEditBox(Items[i]) != None )
			ControlW = FMax(ControlW, EditWidth());
	}
	ColumnOffset = LabelW + Root.Skin.ItemGap;
	ContentW = LabelW;
	if ( ValueW > 0 )
		ContentW += Root.Skin.ItemGap + ValueW;
}

// Places as many rows as fit into the given height.
function Place(float InX, float InY, float Room)
{
	local int i, Rows;
	local CMValueItem V;
	local CMSpinEdit E;

	ListX = int(InX);
	ListY = int(InY);
	Rows = Clamp(int(Room / Spacing), 1, Max(1, ItemCount));
	if ( (Root.Skin.MaxRows > 0) && (Rows > Root.Skin.MaxRows) )
		Rows = Root.Skin.MaxRows;
	if ( Rows != VisibleRows )
	{
		VisibleRows = Rows;
		EnsureVisible();
	}
	for ( i=0; i<ItemCount; i++ )
	{
		V = CMValueItem(Items[i]);
		if ( V != None )
		{
			V.ValueOffset = ColumnOffset;
			V.ControlW = ControlW;
		}
		E = CMSpinEdit(Items[i]);
		if ( E != None )
			E.BoxWidth = ControlW;
		Items[i].TextX = ListX;
		if ( (i >= FirstRow) && (i < FirstRow + VisibleRows) )
			Items[i].SetBounds(BarX, ListY + Spacing * (i - FirstRow), BarW, Spacing);
		else
			Items[i].SetBounds(0, 0, 0, 0);
	}
}

function Layout(Canvas C)
{
	local float Top, Room;
	local int Rows;

	Measure(C);
	PanelW = FMax(Root.Skin.PanelWidth, ContentW + 48);
	Top = 24 + Root.Skin.TextHeight(C, Root.Skin.TitleFont);
	Room = C.ClipY - Top - 100;      // Keeps the logo free.
	Rows = Clamp(int(Room / Spacing), 1, Max(1, ItemCount));
	if ( (Root.Skin.MaxRows > 0) && (Rows > Root.Skin.MaxRows) )
		Rows = Root.Skin.MaxRows;
	// The bar has to be known before the items are placed: it is their clickable row.
	BarX = 0.5 * (C.ClipX - PanelW) + 4;
	BarW = PanelW - 8;
	SideX = 0.5 * (C.ClipX + PanelW) - Root.Skin.ScrollBarWidth - 6;
	if ( ItemCount > Rows )
		BarW -= Root.Skin.ScrollBarWidth + 6;
	Place(0.5 * (C.ClipX - ContentW), FMax(Top, 0.5 * (C.ClipY - AnchorRows(Rows, Room) * Spacing - 128)), Room);
}

// Number of rows the list is centered with. It decides where the first row is.
function int AnchorRows(int Rows, float Room)
{
	return Rows;
}

function float ListBottom()
{
	return ListY + VisibleRows * Spacing;
}

function DrawDecoration(Canvas C)
{
	Root.Skin.DrawTitle(C, Title, PanelW);
}

function DrawItems(Canvas C)
{
	local int i;

	if ( (ItemCount > 0) && !bNoFocus )
		Root.Skin.DrawFocusBar(C, BarX, ListY + Clamp(BarRow - FirstRow, 0, VisibleRows - 1) * Spacing, BarW, Spacing, BarOpen);
	for ( i=FirstRow; (i<ItemCount) && (i<FirstRow + VisibleRows); i++ )
		Items[i].Draw(C, (i == Selected) && !bNoFocus);
	if ( Scrollable() )
	{
		if ( ScrollBar == None )
		{
			ScrollBar = Spawn(class'CMScrollBar');
			ScrollBar.Init(Root);
		}
		ScrollBar.SetBounds(SideX, ListY, Root.Skin.ScrollBarWidth, VisibleRows * Spacing);
		ScrollBar.Draw(C, ItemCount, VisibleRows, FirstRow, bDragBar || (ScrollGlow > 0));
	}
}

function DrawHelp(Canvas C)
{
	if ( ItemCount > 0 )
		Root.Skin.DrawHelp(C, ListBottom(), PanelW, Items[Selected].HelpText);
}

function Draw(Canvas C)
{
	Refresh();
	Layout(C);
	if ( !Root.Skin.DrawPanel(C, BackWidth(), Root.Manager.Stack[0].OpenAmount) )
		return;
	Root.Skin.DrawLogo(C);
	DrawContent(C);
}

// Width of the strip behind the menu.
function float BackWidth()
{
	return PanelW;
}

// Everything in front of the background.
function DrawContent(Canvas C)
{
	DrawDecoration(C);
	DrawItems(C);
	DrawHelp(C);
}

// Keyboard.
function SwitchPage(int Dir);

function Navigate(int Dir)
{
	if ( ItemCount == 0 )
		return;
	Selected = (Selected + Dir + ItemCount) % ItemCount;
	while ( Items[Selected].bSkipped && (Selected != FirstActive()) && (Selected != LastActive()) )
		Selected = (Selected + Dir + ItemCount) % ItemCount;
	EnsureVisible();
	Root.Skin.PlaySelect();
}

function Adjust(int Dir)
{
	if ( (ItemCount > 0) && Items[Selected].Change(Dir) )
		Root.Skin.PlayModify();
}

function Accept()
{
	if ( (ItemCount > 0) && Items[Selected].Activate() )
		Root.Skin.PlayEnter();
}

function bool KeyChar(string Char)
{
	return false;
}

function EraseSelected()
{
	if ( ItemCount > 0 )
		Items[Selected].Erase();
}

// Mouse. Hovering moves the same selection the keyboard uses.
// First and last entry which can be selected.
function int FirstActive()
{
	local int i;

	for ( i=0; i<ItemCount; i++ )
		if ( !Items[i].bSkipped )
			return i;
	return 0;
}

function int LastActive()
{
	local int i;

	for ( i=ItemCount - 1; i>=0; i-- )
		if ( !Items[i].bSkipped )
			return i;
	return 0;
}

function int ItemAt(float MX, float MY)
{
	local int i;

	for ( i=0; i<ItemCount; i++ )
		if ( !Items[i].bSkipped && Items[i].Contains(MX, MY) )
			return i;
	return -1;
}

function MouseMove(float MX, float MY)
{
	local int i;

	if ( bDragBar )
	{
		ScrollTo(ScrollBar.RowAt(MY, ItemCount, VisibleRows));
		return;
	}
	if ( DragItem != None )
	{
		DragItem.Drag(MX, MY);
		return;
	}
	i = ItemAt(MX, MY);
	if ( (i >= 0) && (i != Selected) )
	{
		Selected = i;
		Root.Skin.PlaySelect();
	}
}

function bool OnScrollBar(float MX, float MY)
{
	return Scrollable() && (ScrollBar != None) && ScrollBar.Contains(MX, MY);
}

function MousePress(float MX, float MY)
{
	local int i, Part;

	if ( OnScrollBar(MX, MY) )
	{
		ScrollGlow = 0.3;
		Part = ScrollBar.PartAt(MY, ItemCount, VisibleRows, FirstRow);
		if ( Part == 0 )
		{
			bDragBar = true;
			ScrollBar.Grab(MY, ItemCount, VisibleRows, FirstRow);
		}
		else if ( (Part == -1) || (Part == 1) )
			ScrollTo(FirstRow + Part);
		else
			ScrollTo(FirstRow + (Part / 2) * VisibleRows);
		return;
	}
	i = ItemAt(MX, MY);
	if ( i < 0 )
		return;
	Selected = i;
	if ( Items[i].Click(MX, MY) )
		DragItem = Items[i];
}

// The left button has been let go. Not called when a menu is merely closed.
function MouseUp();

function MouseRelease()
{
	DragItem = None;
	bDragBar = false;
}

// The wheel scrolls long lists and moves the selection in short ones.
function Wheel(int Dir)
{
	if ( Scrollable() )
	{
		ScrollGlow = 0.3;
		ScrollTo(FirstRow + Dir);
	}
	else
		Navigate(Dir);
}

defaultproperties
{
	bAnimated=True
}
