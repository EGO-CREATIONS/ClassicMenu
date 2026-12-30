//=============================================================================
// CMServerListPage: base of the server lists.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMServerListPage extends CMPage
	abstract;

const MaxServers = 256;
const MaxRowsShown = 90;
const MaxQueries = 8;

var localized string RefreshText, RefreshHelp;
var localized string SearchingText, ServersText;
var localized string FavoriteText, FavoriteHelp;
var localized string JoinText, JoinHelp;
var localized string ServerHelp, NoReplyText;
var localized string PlayersText, FragsText, NoPlayersText;

var CMButton RefreshButton, FavoriteButton, JoinButton;

// The servers.
var string Addresses[256], Names[256], Maps[256];
var int QueryPorts[256], GamePorts[256], Players[256], MaxPlayers[256], Pings[256];
var int Order[256];          // Server shown in each row.
var int Count;

var int Marked;              // Server the details are shown of, -1 = none.
var bool bStarted, bSorted;
var int Waiting;             // Sources of addresses which have not finished.
var int Asked;               // Next server to ask.
var CMQueryLink Queries[8];
var CMQueryLink StatusQuery;
var CMMasterLink MasterLinks[4];
var CMLanLink LanLink;

// Details of the marked server.
var string PlayerNames[32], PlayerScores[32];
var int PlayerCount;
var string Facts[6];
var int FactCount;

// Where the addresses come from.
function Gather();

function Setup()
{
	Marked = -1;
	RefreshButton = CMButton(AddItem(class'CMButton', RefreshText, RefreshHelp));
	FavoriteButton = CMButton(AddItem(class'CMButton', FavoriteText, FavoriteHelp));
	JoinButton = SetFootButton(JoinText, JoinHelp);
}

// A list is filled when it is looked at for the first time.
function Refresh()
{
	if ( !bStarted )
		Reload();
}

function StopQueries()
{
	local int i;

	for ( i=0; i<ArrayCount(Queries); i++ )
	{
		if ( Queries[i] != None )
		{
			Queries[i].List = None;
			Queries[i].Destroy();
		}
		Queries[i] = None;
	}
	for ( i=0; i<ArrayCount(MasterLinks); i++ )
	{
		if ( MasterLinks[i] != None )
		{
			MasterLinks[i].List = None;
			MasterLinks[i].Destroy();
		}
		MasterLinks[i] = None;
	}
	if ( LanLink != None )
	{
		LanLink.List = None;
		LanLink.Destroy();
	}
	LanLink = None;
	if ( StatusQuery != None )
	{
		StatusQuery.List = None;
		StatusQuery.Destroy();
	}
	StatusQuery = None;
}

function Reload()
{
	local int i;

	StopQueries();
	for ( i=2; i<ItemCount; i++ )
		Items[i].Destroy();
	ItemCount = 2;
	Selected = Min(Selected, 1);
	FirstRow = 0;
	DragItem = None;
	Count = 0;
	Asked = 0;
	Waiting = 0;
	Marked = -1;
	PlayerCount = 0;
	FactCount = 0;
	bSorted = false;
	bStarted = true;
	Gather();
}

function AddServer(string Address, int QueryPort, string ServerName)
{
	local int i;
	local CMServerItem Item;

	for ( i=0; i<Count; i++ )
		if ( (Addresses[i] == Address) && (QueryPorts[i] == QueryPort) )
			return;
	if ( (Count >= MaxServers) || (Address == "") || (QueryPort <= 0) )
		return;
	Addresses[Count] = Address;
	QueryPorts[Count] = QueryPort;
	Names[Count] = ServerName;
	Maps[Count] = "";
	GamePorts[Count] = QueryPort - 1;
	Players[Count] = 0;
	MaxPlayers[Count] = 0;
	Pings[Count] = -1;
	Order[Count] = Count;
	if ( Count < MaxRowsShown )
	{
		Item = CMServerItem(AddItem(class'CMServerItem', "", ServerHelp));
		if ( Item != None )
			Item.Row = Count;
	}
	Count++;
}

function MasterDone()
{
	Waiting = Max(0, Waiting - 1);
}

function Update(float Delta)
{
	local int i;
	local bool bBusy;

	Super.Update(Delta);
	for ( i=0; i<ArrayCount(Queries); i++ )
	{
		if ( ((Queries[i] == None) || Queries[i].bDeleteMe) && (Asked < Count) )
		{
			Queries[i] = GetPlayer().Spawn(class'CMQueryLink');
			if ( Queries[i] != None )
			{
				Asked++;
				Queries[i].Start(Self, Asked - 1, Addresses[Asked - 1], QueryPorts[Asked - 1], false);
			}
		}
		if ( (Queries[i] != None) && !Queries[i].bDeleteMe )
			bBusy = true;
	}
	// Sorted once, when all have answered, so that rows do not jump around.
	if ( bStarted && !bSorted && !bBusy && (Waiting == 0) && (Asked >= Count) && (Count > 0) )
		Sort();
}

function InfoReply(CMQueryLink Link, int Server, string Reply, int Ping, bool bOk)
{
	local string Found;

	if ( (Server < 0) || (Server >= Count) || !bOk )
		return;
	Found = class'CMText'.static.Field(Reply, "hostname");
	if ( Found != "" )
		Names[Server] = Found;
	Maps[Server] = class'CMText'.static.Field(Reply, "mapname");
	Players[Server] = int(class'CMText'.static.Field(Reply, "numplayers"));
	MaxPlayers[Server] = int(class'CMText'.static.Field(Reply, "maxplayers"));
	if ( int(class'CMText'.static.Field(Reply, "hostport")) > 0 )
		GamePorts[Server] = int(class'CMText'.static.Field(Reply, "hostport"));
	Pings[Server] = Ping;
}

// Full servers first, then by ping. Servers without an answer come last.
function bool Better(int A, int B)
{
	if ( (Pings[A] < 0) != (Pings[B] < 0) )
		return Pings[B] < 0;
	if ( Players[A] != Players[B] )
		return Players[A] > Players[B];
	return Pings[A] < Pings[B];
}

function Sort()
{
	local int i, j, Moved;

	for ( i=1; i<Count; i++ )
	{
		Moved = Order[i];
		for ( j=i-1; j>=0; j-- )
		{
			if ( !Better(Moved, Order[j]) )
				break;
			Order[j + 1] = Order[j];
		}
		Order[j + 1] = Moved;
	}
	bSorted = true;
}

function string Fit(Canvas C, string Text, float Room)
{
	if ( Root.Skin.TextWidth(C, ListFont, Text) <= Room )
		return Text;
	while ( (Len(Text) > 1) && (Root.Skin.TextWidth(C, ListFont, Text$"..") > Room) )
		Text = Left(Text, Len(Text) - 1);
	return Text$"..";
}

function DrawRow(Canvas C, CMItem Item, int Row, bool bFocus)
{
	local int Server;
	local float PosX, Room, Y;
	local string Shown;
	local bool bLit;

	if ( (Row < 0) || (Row >= Count) )
		return;
	Server = Order[Row];
	PosX = Item.X + 8;
	Room = Item.W - 16;
	Y = Item.TextY(C);
	bLit = bFocus || (Server == Marked);
	if ( Server == Marked )
		Root.Skin.DrawOutline(C, Item.X + 2, Item.Y + 1, Item.W - 4, Item.H - 2, Root.Skin.FillColor);
	Shown = Names[Server];
	if ( Shown == "" )
		Shown = Addresses[Server];
	Root.Skin.DrawString(C, ListFont, PosX, Y, Fit(C, Shown, 0.54 * Room - 6), bLit);
	Root.Skin.DrawString(C, ListFont, PosX + 0.54 * Room, Y, Fit(C, Maps[Server], 0.24 * Room - 6), bLit);
	if ( Pings[Server] < 0 )
	{
		Root.Skin.DrawString(C, ListFont, PosX + 0.90 * Room, Y, "-", bLit);
		return;
	}
	Root.Skin.DrawString(C, ListFont, PosX + 0.78 * Room, Y, Players[Server]$"/"$MaxPlayers[Server], bLit);
	Root.Skin.DrawString(C, ListFont, PosX + 0.90 * Room, Y, string(Pings[Server]), bLit);
}

// The first choice of a server shows it, the second one joins.
function Mark(int Server)
{
	Marked = Server;
	PlayerCount = 0;
	FactCount = 0;
	if ( StatusQuery != None )
	{
		StatusQuery.List = None;
		StatusQuery.Destroy();
	}
	StatusQuery = GetPlayer().Spawn(class'CMQueryLink');
	if ( StatusQuery != None )
		StatusQuery.Start(Self, Server, Addresses[Server], QueryPorts[Server], true);
}

function AddFact(string Label, string Value)
{
	if ( (Value != "") && (FactCount < ArrayCount(Facts)) )
		Facts[FactCount++] = Label$Value;
}

function StatusReply(CMQueryLink Link, string Reply)
{
	local int i;
	local string Found;

	if ( Link != StatusQuery )
		return;
	PlayerCount = 0;
	FactCount = 0;
	AddFact("", class'CMText'.static.Field(Reply, "gametype"));
	AddFact("Version ", class'CMText'.static.Field(Reply, "gamever"));
	AddFact("Frags ", class'CMText'.static.Field(Reply, "fraglimit"));
	AddFact("Time ", class'CMText'.static.Field(Reply, "timelimit"));
	AddFact("Admin ", class'CMText'.static.Field(Reply, "AdminName"));
	for ( i=0; (i<64) && (PlayerCount<ArrayCount(PlayerNames)); i++ )
	{
		Found = class'CMText'.static.Field(Reply, "player_"$i);
		if ( Found == "" )
			continue;
		PlayerNames[PlayerCount] = Found;
		PlayerScores[PlayerCount] = class'CMText'.static.Field(Reply, "frags_"$i);
		PlayerCount++;
	}
}

function float DetailWidth(Canvas C)
{
	return 230;
}

function float DetailHeight(Canvas C)
{
	return 320;
}

function DrawDetails(Canvas C, float X, float Y, float W, float H)
{
	local float Line, At;
	local int i;

	Root.Skin.DrawOutline(C, X, Y, W, H, Root.Skin.FrameColor);
	if ( Marked < 0 )
		return;
	Line = Root.Skin.TextHeight(C, ListFont) + 3;
	At = Y + 4;
	Root.Skin.DrawString(C, ListFont, X + 6, At, Fit(C, Names[Marked], W - 12), true);
	At += Line;
	Root.Skin.DrawString(C, ListFont, X + 6, At, Fit(C, Addresses[Marked]$":"$GamePorts[Marked], W - 12), false);
	At += Line;
	if ( Pings[Marked] < 0 )
	{
		Root.Skin.DrawString(C, ListFont, X + 6, At, NoReplyText, false);
		return;
	}
	for ( i=0; (i<FactCount) && (At + Line <= Y + H); i++ )
	{
		Root.Skin.DrawString(C, ListFont, X + 6, At, Fit(C, Facts[i], W - 12), false);
		At += Line;
	}
	At += 6;
	if ( At + 2 * Line > Y + H )
		return;
	if ( PlayerCount == 0 )
	{
		Root.Skin.DrawString(C, ListFont, X + 6, At, NoPlayersText, false);
		return;
	}
	Root.Skin.DrawString(C, ListFont, X + 6, At, PlayersText, true);
	Root.Skin.DrawString(C, ListFont, X + W - 6 - Root.Skin.TextWidth(C, ListFont, FragsText), At, FragsText, true);
	At += Line;
	for ( i=0; (i<PlayerCount) && (At + Line <= Y + H); i++ )
	{
		Root.Skin.DrawString(C, ListFont, X + 6, At, Fit(C, PlayerNames[i], W - 60), false);
		Root.Skin.DrawString(C, ListFont, X + W - 6 - Root.Skin.TextWidth(C, ListFont, PlayerScores[i]), At, PlayerScores[i], false);
		At += Line;
	}
}

// The button shows how far the search is.
function DrawItems(Canvas C)
{
	if ( (Waiting > 0) || (bStarted && (Asked < Count)) )
		RefreshButton.Text = RefreshText$"  ("$SearchingText@Count$")";
	else
		RefreshButton.Text = RefreshText$"  ("$Count@ServersText$")";
	Super.DrawItems(C);
}

function ItemClicked(CMItem Item)
{
	local CMServerItem Entry;

	if ( Item == RefreshButton )
		Reload();
	else if ( Item == FavoriteButton )
	{
		if ( Marked >= 0 )
			ChangeFavorite();
	}
	else if ( Item == JoinButton )
	{
		if ( Marked >= 0 )
			Join(Marked);
	}
	else
	{
		Entry = CMServerItem(Item);
		if ( (Entry == None) || (Entry.Row >= Count) )
			return;
		if ( Order[Entry.Row] == Marked )
			Join(Marked);
		else
			Mark(Order[Entry.Row]);
	}
}

function string StoreEntry(int Server)
{
	return Addresses[Server]$"|"$QueryPorts[Server]$"|"$Names[Server];
}

// Reads "address|query port|name".
function AddStored(string Entry)
{
	local int p;
	local string Address;

	p = InStr(Entry, "|");
	if ( p == -1 )
		return;
	Address = Left(Entry, p);
	Entry = Mid(Entry, p + 1);
	p = InStr(Entry, "|");
	if ( p == -1 )
		AddServer(Address, int(Entry), "");
	else
		AddServer(Address, int(Left(Entry, p)), Mid(Entry, p + 1));
}

function bool SameServer(string Entry, int Server)
{
	local string Start;

	Start = Addresses[Server]$"|"$QueryPorts[Server]$"|";
	return Left(Entry, Len(Start)) == Start;
}

function ChangeFavorite()
{
	local int i, N;

	N = Array_Size(class'CMServerStore'.default.Favorites);
	for ( i=0; i<N; i++ )
		if ( SameServer(class'CMServerStore'.default.Favorites[i], Marked) )
			return;
	class'CMServerStore'.default.Favorites[N] = StoreEntry(Marked);
	class'CMServerStore'.static.StaticSaveConfig();
}

// The newest entry first, twenty are kept.
function Remember(int Server)
{
	local array<string> Result;
	local int i, N, Kept;

	Result[0] = StoreEntry(Server);
	Kept = 1;
	N = Array_Size(class'CMServerStore'.default.Recent);
	for ( i=0; (i<N) && (Kept<20); i++ )
		if ( !SameServer(class'CMServerStore'.default.Recent[i], Server) )
			Result[Kept++] = class'CMServerStore'.default.Recent[i];
	Array_Size(class'CMServerStore'.default.Recent, Kept);
	for ( i=0; i<Kept; i++ )
		class'CMServerStore'.default.Recent[i] = Result[i];
	class'CMServerStore'.static.StaticSaveConfig();
}

function Join(int Server)
{
	local PlayerPawn P;
	local string URL;

	P = GetPlayer();
	Remember(Server);
	URL = Addresses[Server]$":"$GamePorts[Server];
	if ( class'CMJoinPage'.default.SessionPassword != "" )
		URL = URL$"?password="$class'CMJoinPage'.default.SessionPassword;
	StopQueries();
	Root.Manager.RequestClose();
	P.ClientTravel(URL, TRAVEL_Absolute, false);
}

function Dispose()
{
	StopQueries();
	Super.Dispose();
}

defaultproperties
{
	RefreshText="Refresh"
	RefreshHelp="Search for servers again."
	SearchingText="searching"
	ServersText="servers"
	FavoriteText="Add to Favorites"
	FavoriteHelp="Keep the marked server in the favorites."
	JoinText="Join"
	JoinHelp="Join the marked server."
	ServerHelp="Choose once for details, twice to join."
	NoReplyText="No reply"
	PlayersText="Player"
	FragsText="Frags"
	NoPlayersText="No players"
}
