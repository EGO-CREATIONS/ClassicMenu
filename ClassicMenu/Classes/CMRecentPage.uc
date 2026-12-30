//=============================================================================
// CMRecentPage: servers joined lately.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMRecentPage extends CMServerListPage;

function Gather()
{
	local int i, N;

	N = Array_Size(class'CMServerStore'.default.Recent);
	for ( i=0; i<N; i++ )
		AddStored(class'CMServerStore'.default.Recent[i]);
}

defaultproperties
{
	Title="Recent"
}
