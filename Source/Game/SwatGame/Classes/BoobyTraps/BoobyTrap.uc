class BoobyTrap extends RWOSupport.ReactiveStaticMesh
      implements IUseArchetype, ICanBeDisabled, ICanBeSpawned, IDisableableByAI;

var() SwatDoor                    BoobyTrapDoor;
var config float                QualifyTime;
var() bool                        bActive;
var() name                        AttachSocket;

var protected BoobyTrapSpawner SpawnedFrom;   //the Spawner that I was spawned from
var private Name SpawnedFromName;
var private bool bProcessingReaction;
var private bool bExplodedCleanedUp;

replication
{
    reliable if ( Role == ROLE_Authority )
        bActive, SpawnedFromName;
}

function PostBeginPlay()
{
    Super.PostBeginPlay();

    //tcohen 5/19/2004 to fix 3484: Booby traps cannot be used directly - they are only used with a toolkit
    UsableNow = false;
}

function OnBoobyTrapInitialize();

// IAmUsedByToolkit implementation

simulated function bool CanBeUsedByToolkitNow()
{
    return bActive;
}

// Called when qualifying begins.
function OnUsingByToolkitBegan( Pawn User );

// Called when qualifying completes successfully.
function OnUsedByToolkit(Pawn User)
{
    ReactToUsed(User.GetActiveItem());
}

// Called when qualifying is interrupted.
function OnUsingByToolkitInterrupted( Pawn User );


//return the time to qualify to use this with a Toolkit
simulated function float GetQualifyTimeForToolkit()
{
    return QualifyTime;
}

//ICanBeDisabled implementation
simulated function bool IsActive()
{
    return bActive;
}

// IDisableableByAI interface
simulated function bool IsDisableableNow()
{
  return IsActive();
}

// end of Interface implementation


function bool IsExplosiveTrap()
{
    return !IsA('BoobyTrap_Door_Alarm');
}

private function bool AnyDamageHandlerMeetsThreshold(int Damage)
{
    local int i;

    if (DamagedHandlers.length == 0)
    {
        return false;
    }

    for (i = 0; i < DamagedHandlers.length; ++i)
    {
        if (DamagedHandlers[i] != None)
        {
            if (DamagedHandlers[i].AccumulateDamage)
            {
                if (DamagedHandlers[i].AccumulatedDamage + Damage >= DamagedHandlers[i].Minimum)
                {
                    return true;
                }
            }
            else if (Damage >= DamagedHandlers[i].Minimum)
            {
                return true;
            }
        }
    }

    return false;
}

function CleanupExplodedTrap()
{
    if (bExplodedCleanedUp || !IsExplosiveTrap())
    {
        return;
    }

    bExplodedCleanedUp = true;

    if (Base != None)
    {
        Base.DetachFromBone(self);
    }
    else if (BoobyTrapDoor != None)
    {
        BoobyTrapDoor.DetachFromBone(self);
    }

    SetCollision(false, false, false);
    bHidden = true;
    SetStaticMesh(None);
    DestroyRWO();
}

function Deactivate()
{
    bActive = false;
    if (BoobyTrapDoor != None)
    {
        BoobyTrapDoor.SetBoobyTrap(None);
    }
}

function ReactToUsed(Actor Other)
{
    if ( bActive && (Other.IsA('Toolkit') || Other.IsA('SwatDoor')) )
    {
        Super.ReactToUsed(Other);
        Deactivate();
    }
}

function ReactToDamaged(int Damage, Pawn EventInstigator, vector HitLocation, vector Momentum, class<DamageType> DamageType)
{
    local bool bTriggeredDamage;

    if ( bActive && !bProcessingReaction && Damage > 0 )
    {
        bTriggeredDamage = AnyDamageHandlerMeetsThreshold(Damage);

        bProcessingReaction = true;
        Super.ReactToDamaged(Damage, EventInstigator, HitLocation, Momentum, DamageType);
        bProcessingReaction = false;

        if ( bTriggeredDamage )
        {
            if ( bActive )
            {
                if ( BoobyTrapDoor != None )
                {
                    BoobyTrapDoor.BoobyTrapTriggered();
                }
                Deactivate();
            }

            if ( IsExplosiveTrap() )
            {
                CleanupExplodedTrap();
            }
        }
    }
}

function ReactToTriggered(Actor Other)
{
    if ( bActive )
    {
        Super.ReactToTriggered(BoobyTrapDoor);
        if ( BoobyTrapDoor != None )
        {
            BoobyTrapDoor.BoobyTrapTriggered();
        }
        SwatGameInfo(Level.Game).GameEvents.BoobyTrapTriggered.Triggered(self, Other);
        dispatchMessage(new class'MessageBoobyTrapTriggered');
        Deactivate();

        if ( IsExplosiveTrap() )
        {
            CleanupExplodedTrap();
        }
    }
}

function OnTriggeredByDoor(Actor Opener)
{
    ReactToTriggered(Opener);
}

// Make these final, as we want to control flow directly from here
final function InitializeFromSpawner(Spawner Spawner)
{
    local BoobyTrapSpawner BoobySpawner;
    local SwatDoor Door;

    BoobySpawner = BoobyTrapSpawner(Spawner);
    assert(BoobySpawner != None);

    SpawnedFrom = BoobySpawner;
    SpawnedFromName = BoobySpawner.Name;

    foreach DynamicActors(class'SwatDoor', Door, BoobySpawner.DoorTag)
    {
        BoobyTrapDoor = Door;
    }

    BoobyTrapDoor.SetBoobyTrap(Self);
    bActive = true;
    AttachSocket = BoobySpawner.DoorAttachmentBone;

    OnBoobyTrapInitialize();
}

function Spawner GetSpawner()
{
    return SpawnedFrom;
}

simulated function PostNetBeginPlay()
{
    Super.PostNetBeginPlay();

    ReactToTriggered( None );
}

final function Internal_InitializeFromArchetypeInstance(ArchetypeInstance Instance);
final function InitializeFromArchetypeInstance();

defaultproperties
{
  bAlwaysRelevant=true
  RemoteRole=ROLE_DumbProxy
  bUseCollisionBoneBoundingBox=true
}
