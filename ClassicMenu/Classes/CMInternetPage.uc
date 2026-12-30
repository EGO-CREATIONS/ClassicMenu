//=============================================================================
// CMInternetPage: servers on the internet.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMInternetPage extends CMServerListPage;

var int Masters;

function AskMaster(string Address, int MasterPort)
{
	local CMMasterLink Link;

	if ( (Address == "") || (Masters >= ArrayCount(MasterLinks)) )
		return;
	Link = GetPlayer().Spawn(class'CMMasterLink');
	if ( Link == None )
		return;
	MasterLinks[Masters++] = Link;
	Waiting++;
	Log("ClassicMenu: asking master server "$Address$":"$MasterPort);
	Link.Start(Self, Address, MasterPort);
}

// "address:port"
function AskEntry(string Entry)
{
	local int p;

	p = InStr(Entry, ":");
	if ( p == -1 )
		AskMaster(Entry, 28900);
	else
		AskMaster(Left(Entry, p), int(Mid(Entry, p + 1)));
}

// The master servers of the game's own browser.
function AskGameMasters()
{
	local string List, Address;
	local int p, MasterPort;

	if ( DynamicLoadObject("UBrowser.UBrowserGSpyFact", class'Class', true) == None )
		return;
	List = RunCommand("get UBrowser.UBrowserGSpyFact MasterServers");
	p = InStr(List, "MasterServerAddress=");
	while ( p != -1 )
	{
		List = Mid(List, p + 20);
		Address = List;
		if ( Left(Address, 1) == Chr(34) )
			Address = Mid(Address, 1);
		p = InStr(Address, ",");
		if ( p != -1 )
			Address = Left(Address, p);
		p = InStr(Address, Chr(34));
		if ( p != -1 )
			Address = Left(Address, p);
		MasterPort = 28900;
		p = InStr(List, "MasterServerTCPPort=");
		if ( p != -1 )
			MasterPort = int(Mid(List, p + 20));
		AskMaster(Address, MasterPort);
		p = InStr(List, "MasterServerAddress=");
	}
}

function Gather()
{
	local int i, N;

	Masters = 0;
	N = Array_Size(class'CMServerStore'.default.Masters);
	for ( i=0; i<N; i++ )
		AskEntry(class'CMServerStore'.default.Masters[i]);
	if ( Masters == 0 )
		AskGameMasters();
	if ( Masters == 0 )
	{
		AskMaster("master.333networks.com", 28900);
	}
}

defaultproperties
{
	Title="Internet"
}
