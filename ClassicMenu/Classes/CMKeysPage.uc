//=============================================================================
// CMKeysPage: key bindings.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMKeysPage extends CMPage;

var localized string FireText;
var localized string AltFireText;
var localized string ForwardText;
var localized string BackwardText;
var localized string TurnLeftText;
var localized string TurnRightText;
var localized string StrafeLeftText;
var localized string StrafeRightText;
var localized string JumpText;
var localized string DuckText;
var localized string LookText;
var localized string ActivateText;
var localized string NextItemText;
var localized string PrevItemText;
var localized string LookUpText;
var localized string LookDownText;
var localized string CenterText;
var localized string WalkText;
var localized string StrafeText;
var localized string NextWeaponText;
var localized string KeyHelp;
var localized string PressText;
var localized string UnboundText;
var localized string OrText;
var localized string ResetText;
var localized string ResetHelp;
var localized string ThrowText;
var localized string FeignText;
var localized string ActionsText;
var localized string MovementText;
var localized string ViewText;
var localized string InventoryText;

var CMKeyItem Binds[80];
var int BindCount;
var CMKeyItem ConsoleBind;   // Held by the console, not by the input system.
var localized string ConsoleKeyText;
var CMButton ResetButton;

function AddKey(string InText, string Alias)
{
	local CMKeyItem Item;

	if ( BindCount >= ArrayCount(Binds) )
		return;
	Item = CMKeyItem(AddItem(class'CMKeyItem', InText, KeyHelp));
	if ( Item == None )
		return;
	Item.Alias = Alias;
	Binds[BindCount++] = Item;
}

function AddGroup(string Caption)
{
	AddItem(class'CMGroupItem', Caption, "");
}

function AddConsoleKey()
{
	ConsoleBind = CMKeyItem(AddItem(class'CMKeyItem', ConsoleKeyText, KeyHelp));
	ConsoleBind.Alias = "ConsoleKey";
}

// The game and mods list their actions in the int files as "Group,Name".
// Actions without a group come first, then the groups as they appear.
function AddDefinedKeys()
{
	local string Alias, Desc, Grp, Short;
	local string Actions[80], Captions[80], Groups[80];
	local int Count, i, j;
	local bool bSeen;

	foreach GetPlayer().IntDescIterator(string(class'Input'), Alias, Desc, true)
	{
		if ( (Alias == "") || (Alias ~= "ConsoleKeyChar") || (Count >= ArrayCount(Actions)) )
			continue;
		Grp = "";
		if ( Divide(Desc, ",", Grp, Short) )
			Desc = Short;
		if ( Desc == "" )
			Desc = Alias;
		Actions[Count] = Alias;
		Captions[Count] = Desc;
		Groups[Count] = Grp;
		Count++;
	}
	for ( i=0; i<Count; i++ )
		if ( Groups[i] == "" )
			AddAction(Captions[i], Actions[i]);
	for ( i=0; i<Count; i++ )
	{
		if ( Groups[i] == "" )
			continue;
		bSeen = false;
		for ( j=0; j<i; j++ )
			if ( Groups[j] ~= Groups[i] )
				bSeen = true;
		if ( bSeen )
			continue;
		AddGroup(Groups[i]);
		for ( j=i; j<Count; j++ )
			if ( Groups[j] ~= Groups[i] )
				AddAction(Captions[j], Actions[j]);
	}
}

function AddAction(string Caption, string Alias)
{
	// The console key has its place in the list but its own item.
	if ( Alias ~= "ConsoleKey" )
		AddConsoleKey();
	else
		AddKey(Caption, Alias);
}

function AddBuiltInKeys()
{
	AddGroup(ActionsText);
	AddKey(FireText, "Fire");
	AddKey(AltFireText, "AltFire");
	AddKey(NextWeaponText, "NextWeapon");
	AddKey(ThrowText, "ThrowWeapon");
	AddKey(FeignText, "FeignDeath");
	AddGroup(MovementText);
	AddKey(ForwardText, "MoveForward");
	AddKey(BackwardText, "MoveBackward");
	AddKey(TurnLeftText, "TurnLeft");
	AddKey(TurnRightText, "TurnRight");
	AddKey(StrafeLeftText, "StrafeLeft");
	AddKey(StrafeRightText, "StrafeRight");
	AddKey(JumpText, "Jump");
	AddKey(DuckText, "Duck");
	AddKey(WalkText, "Walking");
	AddKey(StrafeText, "Strafe");
	AddGroup(ViewText);
	AddKey(LookText, "Look");
	AddKey(LookUpText, "LookUp");
	AddKey(LookDownText, "LookDown");
	AddKey(CenterText, "CenterView");
	AddGroup(InventoryText);
	AddKey(ActivateText, "InventoryActivate");
	AddKey(NextItemText, "InventoryNext");
	AddKey(PrevItemText, "InventoryPrevious");
}

function Setup()
{
	AddDefinedKeys();
	if ( BindCount == 0 )
		AddBuiltInKeys();
	if ( ConsoleBind == None )
		AddConsoleKey();
	Selected = FirstActive();
	BarRow = Selected;
	ResetButton = SetFootButton(ResetText, ResetHelp);
	ReadKeys();
}

// Some actions take a word behind them, which belongs to the action.
function string ActionOf(string Bound)
{
	local string First, Rest;

	if ( !Divide(Bound, " ", First, Rest) )
		return Bound;
	if ( (First ~= "taunt") || (First ~= "getweapon") || (First ~= "viewplayernum") || (First ~= "button") || (First ~= "mutate") )
		return Bound;
	return First;
}

// Asks the engine which keys are bound to the actions.
function ReadKeys()
{
	local int i, j;
	local string KeyName, Alias;

	for ( j=0; j<BindCount; j++ )
	{
		Binds[j].Key1 = "";
		Binds[j].Key2 = "";
	}
	for ( i=0; i<255; i++ )
	{
		KeyName = RunCommand("KEYNAME "$i);
		if ( KeyName != "" )
		{
			Alias = ActionOf(RunCommand("KEYBINDING "$KeyName));
			if ( Alias != "" )
				for ( j=0; j<BindCount; j++ )
					if ( Binds[j].Alias ~= Alias )
					{
						if ( Binds[j].Key1 == "" )
							Binds[j].Key1 = KeyName;
						else if ( Binds[j].Key2 == "" )
							Binds[j].Key2 = KeyName;
					}
		}
	}
	ConsoleBind.Key1 = "";
	if ( Root.GlobalConsoleKey > 0 )
		ConsoleBind.Key1 = RunCommand("KEYNAME "$Root.GlobalConsoleKey);
}

// An action keeps two keys at most.
function Assign(CMKeyItem Item, string KeyName)
{
	if ( Item == ConsoleBind )
	{
		// The mouse buttons stay free for the game.
		if ( (Item.LastCode == 1) || (Item.LastCode == 2) )
			return;
		RunCommand("SET Input "$KeyName$" ");
		Root.GlobalConsoleKey = Item.LastCode;
		Root.SaveConfig();
		ReadKeys();
		return;
	}
	if ( (Item.Key1 ~= KeyName) || (Item.Key2 ~= KeyName) )
		return;
	if ( Item.Key2 != "" )
		RunCommand("SET Input "$Item.Key2$" ");
	RunCommand("SET Input "$KeyName@Item.Alias);
	ReadKeys();
}

function Unassign(CMKeyItem Item)
{
	if ( Item.Key1 != "" )
		RunCommand("SET Input "$Item.Key1$" ");
	if ( Item.Key2 != "" )
		RunCommand("SET Input "$Item.Key2$" ");
	ReadKeys();
}

function ItemClicked(CMItem Item)
{
	if ( Item == ResetButton )
	{
		GetPlayer().ResetKeyboard();
		ReadKeys();
	}
}

defaultproperties
{
	ThrowText="Throw Weapon"
	FeignText="Feign Death"
	FireText="Fire"
	AltFireText="Alternate Fire"
	ForwardText="Move Forward"
	BackwardText="Move Backward"
	TurnLeftText="Turn Left"
	TurnRightText="Turn Right"
	StrafeLeftText="Strafe Left"
	StrafeRightText="Strafe Right"
	JumpText="Jump/Up"
	DuckText="Crouch/Down"
	LookText="Mouse Look"
	ActivateText="Activate Item"
	NextItemText="Next Item"
	PrevItemText="Previous Item"
	LookUpText="Look Up"
	LookDownText="Look Down"
	CenterText="Center View"
	WalkText="Walk"
	StrafeText="Strafe"
	NextWeaponText="Next Weapon"
	KeyHelp="Press enter, then the new key. Delete removes the keys."
	PressText="Press a key..."
	UnboundText="-"
	OrText=" / "
	ResetText="Reset to Defaults"
	ResetHelp="Restore the original key bindings."
	ConsoleKeyText="Console Key"
	ActionsText="Actions"
	MovementText="Movement"
	ViewText="View"
	InventoryText="Inventory"
	Title="Keys"
}
