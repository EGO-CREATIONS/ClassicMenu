//=============================================================================
// CMLanLink: finds servers on the local network.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMLanLink extends UdpLink
	transient;

var CMServerListPage List;

function Start(CMServerListPage InList)
{
	local IpAddr Addr;

	List = InList;
	if ( !BindPort(7776, true) )
	{
		Done();
		return;
	}
	Addr.Addr = BroadcastAddr;
	Addr.Port = 7775;
	SendText(Addr, "REPORTQUERY");
	SetTimer(3, false);
}

// Servers answer with "unreal <query port>".
event ReceivedText(IpAddr Addr, string Text)
{
	local string Address;

	if ( (List == None) || !(Left(Text, 7) ~= "unreal ") )
		return;
	Address = IpAddrToString(Addr);
	Address = Left(Address, InStr(Address, ":"));
	List.AddServer(Address, int(Mid(Text, 7)), "");
}

event Timer()
{
	Done();
}

function Done()
{
	if ( List != None )
		List.MasterDone();
	List = None;
	Destroy();
}

defaultproperties
{
	bAlwaysTick=True
}
