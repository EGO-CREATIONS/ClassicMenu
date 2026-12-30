//=============================================================================
// CMLanPage: servers on the local network.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMLanPage extends CMServerListPage;

function Gather()
{
	LanLink = GetPlayer().Spawn(class'CMLanLink');
	if ( LanLink == None )
		return;
	Waiting++;
	LanLink.Start(Self);
}

defaultproperties
{
	Title="LAN"
}
