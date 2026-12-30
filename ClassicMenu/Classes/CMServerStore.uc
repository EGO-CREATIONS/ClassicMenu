//=============================================================================
// CMServerStore: favorite and recently joined servers, never spawned.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMServerStore extends Info
	config(ClassicMenu);

// Each entry reads "address|query port|name".
var config array<string> Favorites, Recent;
// Own list of master servers, "address:port". Empty = those of the game.
var config array<string> Masters;
