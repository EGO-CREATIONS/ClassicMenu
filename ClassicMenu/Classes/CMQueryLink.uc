//=============================================================================
// CMQueryLink: asks one server about itself.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMQueryLink extends UdpLink
	transient;

var CMServerListPage List;
var int Server;              // Entry in the list.
var int QueryPort;
var bool bStatus;            // Ask for players and rules as well.
var string Reply;
var float Waited;
var bool bSent;

function Start(CMServerListPage InList, int InServer, string Address, int InPort, bool bInStatus)
{
	List = InList;
	Server = InServer;
	QueryPort = InPort;
	bStatus = bInStatus;
	SetTimer(4, false);
	Resolve(Address);
}

event Resolved(IpAddr Addr)
{
	Addr.Port = QueryPort;
	if ( !BindPort(2000 + Rand(4000), true) )
	{
		Conclude(false);
		return;
	}
	Waited = 0;
	bSent = true;
	if ( bStatus )
		SendText(Addr, "\\status\\");
	else
		SendText(Addr, "\\info\\");
}

event ResolveFailed()
{
	Conclude(false);
}

event Tick(float Delta)
{
	Waited += Delta;
}

event ReceivedText(IpAddr Addr, string Text)
{
	// Long answers come in several parts.
	Reply = Reply$Text;
	if ( !bStatus || (InStr(Text, "\\final\\") != -1) )
		Conclude(true);
}

event Timer()
{
	Conclude(Reply != "");
}

function Conclude(bool bOk)
{
	if ( List != None )
	{
		if ( bStatus )
			List.StatusReply(Self, Reply);
		else
			List.InfoReply(Self, Server, Reply, int(Waited * 1000), bOk && bSent);
	}
	List = None;
	Destroy();
}

defaultproperties
{
	bAlwaysTick=True
}
