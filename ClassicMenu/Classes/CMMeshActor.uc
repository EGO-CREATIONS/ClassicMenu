//=============================================================================
// CMMeshActor: the model shown in the player setup. Nobody sees it in the world.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMMeshActor extends Info;

defaultproperties
{
	bHidden=False
	bOnlyOwnerSee=True
	bAlwaysTick=True
	bUnlit=True
	AmbientGlow=255
	DrawType=DT_Mesh
	DrawScale=0.090000
	RemoteRole=ROLE_None
	CollisionRadius=0.000000
	CollisionHeight=0.000000
}
