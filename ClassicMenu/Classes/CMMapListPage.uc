//=============================================================================
// CMMapListPage: maps a server goes through.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMMapListPage extends CMPage;

var localized string ShuffleText, ShuffleHelp;
var localized string MapHelp;
var localized string NoListText, NoListHelp;
var localized string OnText, OffText;

var CMCheckBox ShuffleBox;
var CMCheckBox MapBoxes[95];
var string MapFiles[95];
var int MapCount;
var class<MapList> ListType;
var string ShownType;        // Game type the items belong to.

function string Bare(string Map)
{
	if ( Caps(Right(Map, 4)) == ".UNR" )
		return Left(Map, Len(Map) - 4);
	return Map;
}

// The game type is chosen on the first page.
function Refresh()
{
	if ( class'UnrealServerMenu'.default.GameType != ShownType )
		Rebuild();
}

function Rebuild()
{
	local class<GameInfo> GameFound;
	local string File;
	local int i;

	for ( i=0; i<ItemCount; i++ )
		Items[i].Destroy();
	ItemCount = 0;
	Selected = 0;
	FirstRow = 0;
	BarRow = 0;
	VisibleRows = 0;
	MapCount = 0;
	ShuffleBox = None;
	ListType = None;

	ShownType = class'UnrealServerMenu'.default.GameType;
	GameFound = class<GameInfo>(DynamicLoadObject(ShownType, class'Class', true));
	if ( GameFound != None )
		ListType = GameFound.default.MapListType;
	if ( ListType == None )
	{
		AddItem(class'CMButton', NoListText, NoListHelp);
		return;
	}
	ShuffleBox = AddCheckBox(ShuffleText, ShuffleHelp, OnText, OffText);
	ShuffleBox.bChecked = ListType.default.bShuffleMaps;
	foreach AllFiles("unr", GameFound.default.MapPrefix, File)
	{
		if ( MapCount >= ArrayCount(MapFiles) )
			break;
		MapFiles[MapCount] = File;
		MapBoxes[MapCount] = AddCheckBox(Bare(File), MapHelp, OnText, OffText);
		MapBoxes[MapCount].bChecked = InCycle(File);
		MapCount++;
	}
}

function bool InCycle(string Map)
{
	local int i, Count;

	Count = Array_Size(ListType.default.MapsArray);
	for ( i=0; i<Count; i++ )
		if ( Bare(ListType.default.MapsArray[i]) ~= Bare(Map) )
			return true;
	return false;
}

// Maps already in the cycle keep their order, new ones go to the end.
function ItemChanged(CMItem Item)
{
	local array<string> Result;
	local int i, j, Count, Kept;
	local bool bKeep;

	Super.ItemChanged(Item);
	if ( ListType == None )
		return;
	Count = Array_Size(ListType.default.MapsArray);
	for ( i=0; i<Count; i++ )
	{
		bKeep = true;
		for ( j=0; j<MapCount; j++ )
			if ( Bare(MapFiles[j]) ~= Bare(ListType.default.MapsArray[i]) )
				bKeep = MapBoxes[j].bChecked;
		if ( bKeep )
			Result[Kept++] = ListType.default.MapsArray[i];
	}
	for ( j=0; j<MapCount; j++ )
		if ( MapBoxes[j].bChecked && !InCycle(MapFiles[j]) )
			Result[Kept++] = MapFiles[j];
	Array_Size(ListType.default.MapsArray, Kept);
	for ( i=0; i<Kept; i++ )
		ListType.default.MapsArray[i] = Result[i];
	ListType.default.bShuffleMaps = ShuffleBox.bChecked;
	ListType.static.StaticSaveConfig();
}

defaultproperties
{
	Title="Map Cycle"
	ShuffleText="Random Map Order"
	ShuffleHelp="The next map is picked at random."
	MapHelp="Maps which are on are played one after the other."
	NoListText="No map cycle"
	NoListHelp="This game type has no list of maps."
	OnText="On"
	OffText="Off"
}
