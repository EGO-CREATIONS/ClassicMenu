//=============================================================================
// CMMasterLink: fetches the list of servers from a master server.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMMasterLink extends TcpLink
	transient;

var CMServerListPage List;
var string Master;
var int MasterPort;
var string Buffer;
var int Stage;               // 0 = waiting for the challenge, 1 = validated, 2 = list asked for.

function Start(CMServerListPage InList, string Address, int InPort)
{
	List = InList;
	Master = Address;
	MasterPort = InPort;
	LinkMode = MODE_Text;
	ReceiveMode = RMODE_Event;
	SetTimer(20, false);
	Resolve(Master);
}

event Resolved(IpAddr Addr)
{
	Addr.Port = MasterPort;
	BindPort();
	Open(Addr);
}

event ResolveFailed()
{
	Log("ClassicMenu: master server not found: "$Master);
	Done();
}

event ReceivedText(string Text)
{
	local int p;

	Buffer = Buffer$Text;
	if ( Stage == 0 )
	{
		p = InStr(Buffer, "\\secure\\");
		if ( (p == -1) || (Len(Buffer) < p + 14) )
			return;
		SendText("\\gamename\\unreal\\location\\0\\validate\\"$Validate(Mid(Buffer, p + 8, 6), "unreal")$"\\final\\");
		Stage = 1;
		SetTimer(2, false);
	}
	else if ( (Stage == 2) && (InStr(Buffer, "\\final\\") != -1) )
		Done();
}

event Closed()
{
	Done();
}

event Timer()
{
	if ( Stage == 1 )
	{
		Buffer = "";
		Stage = 2;
		SendText("\\list\\227\\gamename\\unreal\\final\\");
		SetTimer(20, false);
	}
	else
		Done();
}

// Hands the addresses over, "ip\\address:port" each.
function Done()
{
	local string Rest, Entry, Address;
	local int p;

	if ( List == None )
		return;
	Rest = Buffer;
	while ( Rest != "" )
	{
		if ( class'CMText'.static.Token(Rest) != "ip" )
			continue;
		Entry = class'CMText'.static.Token(Rest);
		p = InStr(Entry, ":");
		if ( p == -1 )
			continue;
		Address = Left(Entry, p);
		Entry = Mid(Entry, p + 1);
		if ( Address != "LAN" )
			List.AddServer(Address, int(Entry), "");
	}
	List.MasterDone();
	List = None;
	Close();
	Destroy();
}

defaultproperties
{
	bAlwaysTick=True
}
