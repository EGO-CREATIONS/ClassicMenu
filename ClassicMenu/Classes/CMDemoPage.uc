//=============================================================================
// CMDemoPage: records and plays demos.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMDemoPage extends CMNamePage;

var CMEditBox NameBox;
var CMButton RecordButton, StopButton;
var localized string NameText;
var localized string NameHelp2;
var localized string RecordText;
var localized string RecordHelp;
var localized string StopText;
var localized string StopHelp;
var localized string PlayHelp;

function bool Busy()
{
	local PlayerPawn P;

	P = GetPlayer();
	return P.Level.bIsDemoRecording || P.Level.bIsDemoPlayback;
}

function Setup()
{
	if ( Busy() )
	{
		StopButton = CMButton(AddItem(class'CMButton', StopText, StopHelp));
		return;
	}
	NameBox = AddEdit(NameText, NameHelp2, "demo1", 40);
	RecordButton = CMButton(AddItem(class'CMButton', RecordText, RecordHelp));
}

// DEMOLIST answers with 'name''name'...
function Collect()
{
	local string S;
	local int i, N;

	if ( Busy() )
		return;
	S = RunCommand("DEMOLIST");
	while ( Len(S) > 0 )
	{
		S = Mid(S, 1);
		i = InStr(S, "'");
		if ( i == -1 )
			break;
		N = Array_Size(Names);
		Names[N] = Left(S, i);
		S = Mid(S, i + 1);
	}
}

function string NameHelp(int Index)
{
	return PlayHelp;
}

function Command(string Text)
{
	local PlayerPawn P;

	P = GetPlayer();
	Root.Manager.RequestClose();
	P.bConsoleCommandMessage = true;
	P.ConsoleCommand(Text);
	P.bConsoleCommandMessage = false;
}

// The playback starts when the menu is gone.
function NameClicked(CMNameItem Item)
{
	local PlayerPawn P;

	P = GetPlayer();
	P.bDelayedCommand = true;
	P.DelayedCommand = "DEMOPLAY"@Names[Item.Index];
	Root.Manager.RequestClose();
}

function ItemClicked(CMItem Item)
{
	if ( (RecordButton != None) && (Item == RecordButton) )
	{
		if ( NameBox.Value != "" )
			Command("DEMOREC"@NameBox.Value);
	}
	else if ( (StopButton != None) && (Item == StopButton) )
		Command("STOPDEMO");
	else
		Super.ItemClicked(Item);
}

defaultproperties
{
	Title="Demos"
	NameText="Demo Name"
	NameHelp2="File name of the new recording."
	RecordText="Record"
	RecordHelp="Start recording the running game."
	StopText="Stop Demo"
	StopHelp="End the recording or the playback."
	PlayHelp="Play this demo."
}
