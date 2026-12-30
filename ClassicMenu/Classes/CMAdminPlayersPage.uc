//=============================================================================
// CMAdminPlayersPage: the players, to be removed by an administrator.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMAdminPlayersPage extends CMNamePage;

var localized string KickHelp;

function Collect()
{
	local PlayerReplicationInfo PRI;
	local PlayerPawn P;
	local int N;

	P = GetPlayer();
	foreach AllActors(class'PlayerReplicationInfo', PRI)
		if ( (PRI != P.PlayerReplicationInfo) && (PRI.PlayerName != "") )
		{
			N = Array_Size(Names);
			Names[N] = PRI.PlayerName;
		}
}

function string NameHelp(int Index)
{
	return KickHelp;
}

// The second press removes the player.
function NameClicked(CMNameItem Item)
{
	local PlayerPawn P;

	if ( !Confirmed(Item) )
		return;
	ClearPending();
	P = GetPlayer();
	P.Admin("Kick"@Names[Item.Index]);
}

defaultproperties
{
	Title="Players"
	ConfirmText="Press again to kick"
	KickHelp="Remove this player from the server."
}
