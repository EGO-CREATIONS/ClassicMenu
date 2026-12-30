//=============================================================================
// CMFavoritesPage: servers kept by the player.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMFavoritesPage extends CMServerListPage;

var localized string RemoveText, RemoveHelp;

function Setup()
{
	Super.Setup();
	FavoriteButton.Text = RemoveText;
	FavoriteButton.HelpText = RemoveHelp;
}

function Gather()
{
	local int i, N;

	N = Array_Size(class'CMServerStore'.default.Favorites);
	for ( i=0; i<N; i++ )
		AddStored(class'CMServerStore'.default.Favorites[i]);
}

function ChangeFavorite()
{
	local array<string> Result;
	local int i, N, Kept;

	N = Array_Size(class'CMServerStore'.default.Favorites);
	for ( i=0; i<N; i++ )
		if ( !SameServer(class'CMServerStore'.default.Favorites[i], Marked) )
			Result[Kept++] = class'CMServerStore'.default.Favorites[i];
	Array_Size(class'CMServerStore'.default.Favorites, Kept);
	for ( i=0; i<Kept; i++ )
		class'CMServerStore'.default.Favorites[i] = Result[i];
	class'CMServerStore'.static.StaticSaveConfig();
	Reload();
}

// The list may have grown on another page.
function Refresh()
{
	if ( !bStarted || (Count != Min(Array_Size(class'CMServerStore'.default.Favorites), 256)) )
		Reload();
}

defaultproperties
{
	Title="Favorites"
	RemoveText="Remove from Favorites"
	RemoveHelp="Forget the marked server."
}
