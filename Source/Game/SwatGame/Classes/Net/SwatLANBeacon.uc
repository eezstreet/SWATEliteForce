///////////////////////////////////////////////////////////////////////////////
//
// SwatLANBeacon: GameSpy-free UDP LAN discovery responder for multiplayer servers.
// Listens on UDP port 10487+ and answers SWAT4_LAN_QUERY broadcasts with live
// server info so LAN clients see the server in Join Game without GameSpy.
//
///////////////////////////////////////////////////////////////////////////////

class SwatLANBeacon extends IpDrv.UdpLink
    transient;

const LAN_BEACON_PORT = 10487;

var private int BoundPort;

function PostBeginPlay()
{
    Super.PostBeginPlay();

    LinkMode = MODE_Text;
    ReceiveMode = RMODE_Event;

    BoundPort = BindPort(LAN_BEACON_PORT, true);
    if (BoundPort > 0)
    {
        log("SwatLANBeacon: Listening for LAN browser queries on UDP port " $ BoundPort);
    }
    else
    {
        warn("SwatLANBeacon: Failed to bind LAN discovery UDP port " $ LAN_BEACON_PORT);
    }
}

private function string SanitizeField(string Value)
{
    local int Idx;
    local string TabChar;
    local string CRChar;
    local string LFChar;

    TabChar = Chr(9);
    CRChar = Chr(13);
    LFChar = Chr(10);

    Idx = InStr(Value, TabChar);
    while (Idx >= 0)
    {
        Value = Left(Value, Idx) $ " " $ Mid(Value, Idx + 1);
        Idx = InStr(Value, TabChar);
    }

    Idx = InStr(Value, CRChar);
    while (Idx >= 0)
    {
        Value = Left(Value, Idx) $ " " $ Mid(Value, Idx + 1);
        Idx = InStr(Value, CRChar);
    }

    Idx = InStr(Value, LFChar);
    while (Idx >= 0)
    {
        Value = Left(Value, Idx) $ " " $ Mid(Value, Idx + 1);
        Idx = InStr(Value, LFChar);
    }

    return Value;
}

event ReceivedText(IpAddr Addr, string Text)
{
    local SwatGameInfo Game;
    local ServerSettings Settings;
    local string Sep;
    local string Token;
    local string PassStr;
    local string ServerName;
    local string MapName;
    local string GameType;
    local string ModName;
    local string GameVersion;
    local string Reply;
    local int TabIdx;

    if (Left(Text, 15) != "SWAT4_LAN_QUERY")
    {
        return;
    }

    Game = SwatGameInfo(Level.Game);
    if (Game == None)
    {
        return;
    }

    Sep = Chr(9);
    Token = "0";
    TabIdx = InStr(Text, Sep);
    if (TabIdx >= 0)
    {
        Token = SanitizeField(Mid(Text, TabIdx + 1));
    }

    Settings = ServerSettings(Level.CurrentServerSettings);
    if (Settings != None && Settings.ServerName != "")
    {
        ServerName = Settings.ServerName;
    }
    else if (Game.GameReplicationInfo != None)
    {
        ServerName = Game.GameReplicationInfo.ServerName;
    }
    if (ServerName == "")
    {
        ServerName = "SWAT 4 Server";
    }

    if (Game.GameIsPasswordProtected())
    {
        PassStr = "1";
    }
    else
    {
        PassStr = "0";
    }

    GameType = SanitizeField(Game.GetGameModeName());
    ModName = SanitizeField(Level.ModName);
    GameVersion = SanitizeField(Level.BuildVersion);
    MapName = SanitizeField(Level.Title);
    ServerName = SanitizeField(ServerName);

    Reply = "SWAT4_LAN_REPLY"
        $ Sep $ Token
        $ Sep $ string(Game.GetServerPort())
        $ Sep $ string(Game.NumberOfPlayersForServerBrowser())
        $ Sep $ string(Game.MaxPlayersForServerBrowser())
        $ Sep $ PassStr
        $ Sep $ GameType
        $ Sep $ ModName
        $ Sep $ GameVersion
        $ Sep $ MapName
        $ Sep $ ServerName;

    SendText(Addr, Reply);
}

defaultproperties
{
    RemoteRole=ROLE_None
    bAlwaysTick=True
}
