PROGRAM PLC_PRG
VAR
 Audit : FB_AuditTests; RunAudit : BOOL;
 Tests : FB_TestHarness; RunTests : BOOL;
 HMI : ST_HMI; Injection : ST_Injection; Config : ST_Config;
 Machine : FB_VirtualMachine; Cell : FB_AssemblySequence;
 HeartbeatTimer : TON; Heartbeat : BOOL;
 ModeLabel : STRING; StateLabel : STRING;
END_VAR
// @implementation
// Physical I/O is intentionally absent. Plant sees last scan'startEdge commands.
Machine(Cmd := Cell.Cmd, Inject := Injection, Cfg := Config, ScanTime := T#10ms);
Cell(Feedback := Machine.Sensors, H := HMI, Cfg := Config, ScanTime := T#10ms);
HMI.Start := FALSE; HMI.Reset := FALSE; HMI.LoadComponent := FALSE;
ModeLabel := TO_STRING(Cell.Mode); StateLabel := TO_STRING(Cell.State);
HeartbeatTimer(IN := NOT HeartbeatTimer.Q, PT := T#1s);
IF HeartbeatTimer.Q THEN Heartbeat := NOT Heartbeat; END_IF;

IF RunTests THEN Tests(); END_IF;

IF RunAudit THEN Audit(); END_IF;
