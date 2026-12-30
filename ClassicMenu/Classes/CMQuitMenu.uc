//=============================================================================
// CMQuitMenu: a question with two buttons.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMQuitMenu extends CMMenu;

var localized string YesText, NoText, QuestionHelp;
var CMButton YesButton, NoButton;
var bool bMouseOnButton;
var CMItem PressedItem;      // Button the mouse went down on.

function Setup()
{
	YesButton = CMButton(AddItem(class'CMChoiceButton', YesText, ""));
	NoButton = CMButton(AddItem(class'CMChoiceButton', NoText, ""));
	Selected = 1;
}

function Layout(Canvas C)
{
	local float ButtonW;

	ListFont = Root.Skin.ListFont;
	Spacing = Root.Skin.TextHeight(C, ListFont) + 12;
	ButtonW = FMax(YesButton.LabelWidth(C), NoButton.LabelWidth(C)) + 32;
	PanelW = FMax(Root.Skin.PanelWidth, 2 * ButtonW + 64);
	ListY = int(0.5 * C.ClipY);
	YesButton.SetBounds(int(0.5 * C.ClipX) - ButtonW - 8, ListY, ButtonW, Spacing);
	NoButton.SetBounds(int(0.5 * C.ClipX) + 8, ListY, ButtonW, Spacing);
}

function DrawDecoration(Canvas C)
{
	Root.Skin.DrawString(C, Root.Skin.TitleFont,
		0.5 * (C.ClipX - Root.Skin.TextWidth(C, Root.Skin.TitleFont, Root.Skin.Heading(Title))),
		ListY - Root.Skin.TextHeight(C, Root.Skin.TitleFont) - 16, Root.Skin.Heading(Title), true);
}

function DrawItems(Canvas C)
{
	local int i;

	for ( i=0; i<ItemCount; i++ )
		Items[i].Draw(C, (i == Selected) && !bNoFocus);
}

function DrawHelp(Canvas C)
{
	Root.Skin.DrawHelp(C, ListY + Spacing, PanelW, QuestionHelp);
}

// A button is only lit while the mouse is on it.
function MouseMove(float MX, float MY)
{
	if ( ItemAt(MX, MY) >= 0 )
	{
		bMouseOnButton = true;
		bNoFocus = false;
		Super.MouseMove(MX, MY);
	}
	else if ( bMouseOnButton )
	{
		bMouseOnButton = false;
		bNoFocus = true;
	}
}

// The answer is given when the mouse is let go over the button.
function MousePress(float MX, float MY)
{
	local int i;

	PressedItem = None;
	i = ItemAt(MX, MY);
	if ( i < 0 )
		return;
	Selected = i;
	bNoFocus = false;
	PressedItem = Items[i];
}

function MouseUp()
{
	local CMItem Item;

	Item = PressedItem;
	PressedItem = None;
	if ( (Item != None) && Root.Skin.Pressed(Item.X, Item.Y, Item.W, Item.H) )
	{
		Root.Skin.PlayEnter();
		ItemClicked(Item);
	}
}

// After that the first key only shows the selection again.
function Navigate(int Dir)
{
	if ( bNoFocus )
		bNoFocus = false;
	else
		Super.Navigate(Dir);
}

function Accept()
{
	if ( bNoFocus )
		bNoFocus = false;
	else
		Super.Accept();
}

// Left and right switch between the two answers.
function Adjust(int Dir)
{
	Navigate(Dir);
}

function bool KeyChar(string Char)
{
	if ( Char ~= Left(YesText, 1) )
		ItemClicked(YesButton);
	else if ( Char ~= Left(NoText, 1) )
		ItemClicked(NoButton);
	else
		return false;
	return true;
}

function ItemClicked(CMItem Item)
{
	local PlayerPawn P;

	if ( Item != YesButton )
	{
		Root.Manager.Back();
		return;
	}
	P = GetPlayer();
	P.SaveConfig();
	if ( P.Level.Game != None )
	{
		P.Level.Game.SaveConfig();
		P.Level.Game.GameReplicationInfo.SaveConfig();
	}
	RunCommand("Exit");
}

defaultproperties
{
	Title="Quit?"
	YesText="Yes"
	NoText="No"
	QuestionHelp="Select yes and hit enter to return to your real life."
}
