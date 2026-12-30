//=============================================================================
// CMWindow: a framed window with tabs, opened over the background.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMWindow extends CMMenu
	abstract;

var CMPage Pages[8];
var int PageCount, Current;
var bool bTabFocus;          // The keyboard is on the row of tabs.
var CMPageControl Tabs;
var bool bFootFocus;         // The keyboard is on the button of the page.
var float FootOpen, FootH;
var float DetailW, DetailX, DetailY, DetailH;
var CMButton PressedFoot;     // Button the mouse went down on.
var bool bFootByMouse;       // The button is only lit because the mouse is on it.
var float WinX, WinY, WinW, WinH, TitleH, HelpH;

function bool AnimatesClose()
{
	return Animates();
}

function float OpenDuration()
{
	return Root.Skin.WindowOpenTime;
}

function Update(float Delta)
{
	local int i;

	Super.Update(Delta);
	for ( i=0; i<PageCount; i++ )
	{
		Pages[i].bAnimated = bAnimated && Pages[i].Default.bAnimated;
		Pages[i].Update(Delta);
	}
	if ( !bFootFocus )
		FootOpen = 0;
	else if ( !Animates() || (Root.Skin.FoldTime <= 0) )
		FootOpen = 1;
	else
		FootOpen = FMin(1, FootOpen + Delta / Root.Skin.FoldTime);
}

function AddPage(class<CMPage> PageType)
{
	local CMPage P;

	if ( PageCount >= ArrayCount(Pages) )
		return;
	if ( Tabs == None )
	{
		Tabs = Spawn(class'CMPageControl');
		Tabs.Init(Root);
	}
	P = Spawn(PageType);
	P.Init(Root);
	P.Setup();
	Pages[PageCount++] = P;
	Tabs.AddTab(P.Title);
}

function Refresh()
{
	Pages[Current].Refresh();
	Pages[Current].CheckPending();
}

// The window fits the longest page, limited by the screen. Longer pages scroll.
function Layout(Canvas C)
{
	local int i, Rows, Margin;
	local float Controls, Labels, Values, Need, Column, Left, High, TabH, Top, Row, Room, Fixed, Side, BodyH, ListW;
	local float DetailHigh, Half, DetailLabels, DetailValues, DetailNeed;
	local CMPage P;

	// Same distance from the frame on the left and on the right.
	// It is wide enough to hold the scroll bar.
	Margin = Root.Skin.ScrollBarWidth + 24;
	for ( i=0; i<PageCount; i++ )
	{
		Pages[i].Measure(C);
		Labels = FMax(Labels, Pages[i].LabelW);
		Values = FMax(Values, Pages[i].ValueW);
		Controls = FMax(Controls, Pages[i].ControlW);
		Rows = Pages[i].ItemCount;
		if ( (Root.Skin.MaxRows > 0) && (Rows > Root.Skin.MaxRows) )
			Rows = Root.Skin.MaxRows;
		High = FMax(High, Rows * Pages[i].Spacing);
	}
	// One width on all pages: the longest option decides.
	for ( i=0; i<PageCount; i++ )
		Pages[i].ControlW = Controls;
	DetailW = 0;
	for ( i=0; i<PageCount; i++ )
	{
		if ( Pages[i].DetailWidth(C) > 0 )
		{
			DetailW = FMax(DetailW, Pages[i].DetailWidth(C));
			DetailLabels = FMax(DetailLabels, Pages[i].LabelW);
			DetailValues = FMax(DetailValues, Pages[i].ValueW);
		}
		DetailHigh = FMax(DetailHigh, Pages[i].DetailHeight(C));
	}
	Row = FMax(1, Pages[Current].Spacing);
	TitleH = Root.Skin.TextHeight(C, Root.Skin.TitleFont) + 8;
	TabH = 0;
	if ( PageCount > 1 )
		TabH = Root.Skin.TextHeight(C, Root.Skin.ListFont) + 10;
	HelpH = 3 * Root.Skin.TextHeight(C, Root.Skin.HelpFont) + 8;
	// Room for a button below the list, if any page has one.
	FootH = 0;
	for ( i=0; i<PageCount; i++ )
		if ( Pages[i].FootButton != None )
			FootH = Row + 12;
	Fixed = TitleH + TabH + 32 + FootH;
	Room = C.ClipY * FClamp(Root.Skin.WindowMaxHeight, 0.3, 1.0) - Fixed - HelpH;
	if ( Room < 3 * Row )
	{
		// Small screens: give up the help text in favour of the list.
		HelpH = 0;
		Room = C.ClipY - Fixed - 8;
	}
	if ( DetailW > 0 )
		High = FMax(High, DetailHigh);
	BodyH = FMin(High, FMax(1, int(Room / Row)) * Row);

	for ( i=0; i<PageCount; i++ )
		if ( Pages[i].ItemCount * Pages[i].Spacing > BodyH )
			Side = Root.Skin.ScrollBarWidth + 8;
	Need = Labels + 2 * Margin;
	if ( Values > 0 )
		Need += Root.Skin.ItemGap + FMax(Values, Controls);
	// Next to details, labels and controls get half of the room each.
	if ( DetailW > 0 )
	{
		DetailNeed = DetailLabels + 2 * Margin;
		if ( DetailValues > 0 )
			DetailNeed = 2 * (FMax(DetailLabels + 8, Root.Skin.ControlWidth(0)) + Margin);
		// Small screens do without the details.
		if ( DetailNeed + DetailW > C.ClipX - 8 )
		{
			DetailW = 0;
			DetailNeed = 0;
		}
	}
	WinW = FMax(Root.Skin.WindowWidth, FMax(Need, Tabs.NeededWidth(C) + 24));
	WinW = FMax(WinW, DetailNeed + DetailW);
	WinW = FMin(WinW, C.ClipX - 8);
	// The width stays, the room for details is only taken by their page.
	if ( Pages[Current].DetailWidth(C) <= 0 )
		DetailW = 0;
	WinH = Fixed + BodyH + HelpH;
	WinX = int(0.5 * (C.ClipX - WinW));
	WinY = int(FMax(4, 0.5 * (C.ClipY - WinH) - 16));
	Top = WinY + TitleH + 6;
	Tabs.SetBounds(WinX + 12, Top, WinW - 24, TabH);

	// Labels and values keep the same positions on every page.
	ListW = WinW - DetailW;
	DetailX = WinX + ListW;
	DetailY = Top + TabH + 10;
	DetailH = BodyH;
	Left = WinX + Margin;
	if ( Values > 0 )
	{
		// Sliders and spin edits end at the margin. Only a wider value,
		// like two long key names, moves the column to the left.
		// With details on the right, the list ends where they begin.
		Column = ListW - Margin - Controls;
		Column = FMin(Column, ListW - Values - 8 - Side);
	}
	else
		Left = WinX + 0.5 * (ListW - Labels);

	P = Pages[Current];
	if ( (DetailW > 0) && (Values > 0) )
	{
		Half = int(0.5 * (ListW - 2 * Margin));
		Column = Margin + Half;
		P.ControlW = Half;
	}
	P.ColumnOffset = Column - Margin;
	P.BarX = WinX + 4;
	P.BarW = ListW - 8;
	if ( P.ItemCount * P.Spacing > BodyH )
		P.BarW -= Side;
	P.Place(Left, Top + TabH + 10, BodyH);
	P.SideX = WinX + ListW - Root.Skin.ScrollBarWidth - 8;
	if ( P.FootButton != None )
	{
		Need = P.FootButton.WantedWidth(C);
		P.FootButton.SetBounds(int(WinX + WinW - Need - Margin), int(WinY + WinH - Row - 12), Need, Row + 4);
	}
}

// The strip of the first menu stays behind the window.
function float BackWidth()
{
	if ( (Root.Manager.Stack[0] != None) && (Root.Manager.Stack[0] != Self) )
		return Root.Manager.Stack[0].PanelW;
	return Root.Skin.PanelWidth;
}

function DrawContent(Canvas C)
{
	local CMPage P;
	local string Help;

	if ( OpenAmount < 1 )
	{
		// The window grows from its middle and shrinks back into it.
		Root.Skin.DrawWindowFrame(C, WinX + 0.5 * WinW * (1 - OpenAmount), WinY + 0.5 * WinH * (1 - OpenAmount),
			WinW * OpenAmount, WinH * OpenAmount);
		return;
	}
	P = Pages[Current];
	Root.Skin.DrawWindow(C, WinX, WinY, WinW, WinH, TitleH, Title);
	if ( PageCount > 1 )
		Tabs.Draw(C, Current, bTabFocus);
	P.bNoFocus = bTabFocus || bFootFocus;
	P.DrawItems(C);
	if ( DetailW > 0 )
		P.DrawDetails(C, DetailX, DetailY, DetailW - 12, DetailH);
	if ( P.FootButton != None )
		P.FootButton.DrawButton(C, bFootFocus, FootOpen);
	if ( !bTabFocus && (HelpH > 0) )
	{
		if ( bFootFocus )
			Help = P.FootButton.HelpText;
		else
			Help = P.SelectedHelp();
		Root.Skin.DrawTextBlock(C, Root.Skin.HelpFont, WinX + Root.Skin.ScrollBarWidth + 24, WinY + WinH - FootH - HelpH - 4,
			WinW - 2 * (Root.Skin.ScrollBarWidth + 24), Help);
	}
}

function SwitchPage(int Dir)
{
	if ( PageCount < 2 )
		return;
	Pages[Current].MouseRelease();
	Current = (Current + Dir + PageCount) % PageCount;
	Pages[Current].BarRow = Pages[Current].Selected;
	if ( Pages[Current].FootButton == None )
		bFootFocus = false;
	Root.Skin.PlaySelect();
}

// The keyboard goes round: tabs, items of the page, button of the page.
function Navigate(int Dir)
{
	local CMPage P;
	local bool bFirst, bLast;

	bFootByMouse = false;
	P = Pages[Current];
	bFirst = P.Selected <= P.FirstActive();
	bLast = P.Selected >= P.LastActive();
	if ( bFootFocus )
	{
		bFootFocus = false;
		if ( Dir < 0 )
			P.Selected = P.LastActive();
		else if ( PageCount > 1 )
			bTabFocus = true;
		else
			P.Selected = P.FirstActive();
	}
	else if ( bTabFocus )
	{
		bTabFocus = false;
		if ( Dir > 0 )
			P.Selected = P.FirstActive();
		else if ( P.FootButton != None )
			bFootFocus = true;
		else
			P.Selected = P.LastActive();
	}
	else if ( (Dir > 0) && bLast && (P.FootButton != None) )
		bFootFocus = true;
	else if ( (PageCount > 1) && (((Dir < 0) && bFirst) || ((Dir > 0) && bLast)) )
		bTabFocus = true;
	else
	{
		P.Navigate(Dir);
		return;
	}
	P.EnsureVisible();
	Root.Skin.PlaySelect();
}

function Adjust(int Dir)
{
	if ( bTabFocus )
		SwitchPage(Dir);
	else if ( !bFootFocus )
		Pages[Current].Adjust(Dir);
}

function Accept()
{
	if ( bTabFocus )
		Navigate(1);
	else if ( bFootFocus )
	{
		if ( Pages[Current].FootButton.Activate() )
			Root.Skin.PlayEnter();
	}
	else
		Pages[Current].Accept();
}

function EraseSelected()
{
	if ( !bTabFocus && !bFootFocus )
		Pages[Current].EraseSelected();
}

function bool KeyChar(string Char)
{
	return Pages[Current].KeyChar(Char);
}

function MouseMove(float MX, float MY)
{
	local CMPage P;

	P = Pages[Current];
	if ( (P.DragItem == None) && !P.bDragBar )
	{
		if ( (P.FootButton != None) && P.FootButton.Contains(MX, MY) )
		{
			if ( !bFootFocus )
				Root.Skin.PlaySelect();
			bFootFocus = true;
			bFootByMouse = true;
			bTabFocus = false;
			return;
		}
		// The mouse has left the button.
		if ( bFootByMouse )
		{
			bFootFocus = false;
			bFootByMouse = false;
		}
		if ( P.ItemAt(MX, MY) < 0 )
			return;
	}
	bTabFocus = false;
	bFootFocus = false;
	P.MouseMove(MX, MY);
}

function MousePress(float MX, float MY)
{
	local int i;

	PressedFoot = None;
	i = -1;
	if ( PageCount > 1 )
		i = Tabs.TabAt(MX, MY);
	if ( i >= 0 )
	{
		if ( i != Current )
			SwitchPage(i - Current);
		return;
	}
	if ( (Pages[Current].FootButton != None) && Pages[Current].FootButton.Contains(MX, MY) )
	{
		bFootFocus = true;
		bFootByMouse = true;
		bTabFocus = false;
		PressedFoot = Pages[Current].FootButton;
		return;
	}
	if ( Pages[Current].OnScrollBar(MX, MY) || (Pages[Current].ItemAt(MX, MY) >= 0) )
	{
		bTabFocus = false;
		bFootFocus = false;
		Pages[Current].MousePress(MX, MY);
	}
}

// The button of the page acts when the mouse is let go over it.
function MouseUp()
{
	local CMButton B;

	B = PressedFoot;
	PressedFoot = None;
	if ( (B == None) || (B != Pages[Current].FootButton) )
		return;
	if ( Root.Skin.Pressed(B.X, B.Y, B.W, B.H) && B.Activate() )
		Root.Skin.PlayEnter();
}

function Wheel(int Dir)
{
	if ( Pages[Current].Scrollable() )
	{
		bTabFocus = false;
		bFootFocus = false;
		Pages[Current].ScrollGlow = 0.3;
		Pages[Current].ScrollTo(Pages[Current].FirstRow + Dir);
	}
	else
		Navigate(Dir);
}

function MouseRelease()
{
	Pages[Current].MouseRelease();
}

function Closed()
{
	local int i;

	for ( i=0; i<PageCount; i++ )
		Pages[i].Closed();
}

function Dispose()
{
	local int i;

	for ( i=0; i<PageCount; i++ )
		Pages[i].Dispose();
	if ( Tabs != None )
		Tabs.Destroy();
	Destroy();
}
