///////////////////////////////////////////////////////////////////////////////
//
// SwatLANQuery: GameSpy-free UDP LAN server browser query client.
// Broadcasts SWAT4_LAN_QUERY to UDP ports 10487..10489 and parses
// SWAT4_LAN_REPLY responses directly into GameInfo.ServerResponseLine structs.
//
///////////////////////////////////////////////////////////////////////////////

class SwatLANQuery extends IpDrv.UdpLink
    transient;

const LAN_BEACON_PORT_START = 10487;
const LAN_BEACON_PORT_COUNT = 3;

var private bool bBound;
var private int QuerySeq;
var private float QuerySentTime;

delegate OnReceivedLANServer(GameInfo.ServerResponseLine Server);

function PostBeginPlay()
{
    Super.PostBeginPlay();

    LinkMode = MODE_Text;
    ReceiveMode = RMODE_Event;

    bBound = (BindPort(0, true) > 0);
    if (!bBound)
    {
        warn("SwatLANQuery: Failed to bind ephemeral UDP port for LAN discovery");
    }
}

function BroadcastLANQuery()
{
    local IpAddr TargetAddr;
    local IpAddr LocalAddr;
    local string Payload;
    local int i;

    if (!bBound)
    {
        bBound = (BindPort(0, true) > 0);
        if (!bBound)
        {
            return;
        }
    }

    QuerySeq++;
    QuerySentTime = Level.TimeSeconds;
    Payload = "SWAT4_LAN_QUERY" $ Chr(9) $ string(QuerySeq);

    TargetAddr.Addr = BroadcastAddr;
    for (i = 0; i < LAN_BEACON_PORT_COUNT; ++i)
    {
        TargetAddr.Port = LAN_BEACON_PORT_START + i;
        SendText(TargetAddr, Payload);
    }

    // Also query loopback so hosting and testing on the same PC works even if broadcast loopback is blocked
    if (StringToIpAddr("127.0.0.1", LocalAddr))
    {
        for (i = 0; i < LAN_BEACON_PORT_COUNT; ++i)
        {
            LocalAddr.Port = LAN_BEACON_PORT_START + i;
            SendText(LocalAddr, Payload);
        }
    }
}

private function bool NextField(out string Remainder, out string Field)
{
    local int Idx;

    Idx = InStr(Remainder, Chr(9));
    if (Idx < 0)
    {
        return false;
    }

    Field = Left(Remainder, Idx);
    Remainder = Mid(Remainder, Idx + 1);
    return true;
}

event ReceivedText(IpAddr Addr, string Text)
{
    local string Remainder;
    local string Header;
    local string Token;
    local string PortStr;
    local string CurPlayersStr;
    local string MaxPlayersStr;
    local string PassStr;
    local string GameTypeStr;
    local string ModNameStr;
    local string GameVersionStr;
    local string MapNameStr;
    local string ServerNameStr;
    local string SenderIP;
    local int ColonIdx;
    local int PingMs;
    local GameInfo.ServerResponseLine Server;
    local GameInfo.KeyValuePair KVP;

    Remainder = Text;
    if (!NextField(Remainder, Header) || Header != "SWAT4_LAN_REPLY")
    {
        return;
    }

    if (!NextField(Remainder, Token)) return;
    if (!NextField(Remainder, PortStr)) return;
    if (!NextField(Remainder, CurPlayersStr)) return;
    if (!NextField(Remainder, MaxPlayersStr)) return;
    if (!NextField(Remainder, PassStr)) return;
    if (!NextField(Remainder, GameTypeStr)) return;
    if (!NextField(Remainder, ModNameStr)) return;
    if (!NextField(Remainder, GameVersionStr)) return;
    if (!NextField(Remainder, MapNameStr)) return;
    ServerNameStr = Remainder;

    SenderIP = IpAddrToString(Addr);
    ColonIdx = InStr(SenderIP, ":");
    if (ColonIdx >= 0)
    {
        SenderIP = Left(SenderIP, ColonIdx);
    }
    if (SenderIP == "")
    {
        return;
    }

    PingMs = int((Level.TimeSeconds - QuerySentTime) * 1000.0);
    if (PingMs < 1)
    {
        PingMs = 1;
    }
    else if (PingMs > 999)
    {
        PingMs = 999;
    }

    Server.ServerId = 0;
    Server.IP = SenderIP;
    Server.Port = int(PortStr);
    if (Server.Port <= 0)
    {
        Server.Port = 10480;
    }
    Server.Ping = PingMs;
    Server.ServerName = ServerNameStr;
    Server.CurrentPlayers = int(CurPlayersStr);
    Server.MaxPlayers = int(MaxPlayersStr);
    Server.GameType = GameTypeStr;
    Server.ModName = ModNameStr;
    Server.MapName = MapNameStr;
    Server.GameVersion = GameVersionStr;

    KVP.Key = "password";
    KVP.Value = PassStr;
    Server.ServerInfo[0] = KVP;

    KVP.Key = "statsenabled";
    KVP.Value = "0";
    Server.ServerInfo[1] = KVP;

    OnReceivedLANServer(Server);
}

defaultproperties
{
    RemoteRole=ROLE_None
    bAlwaysTick=True
}
