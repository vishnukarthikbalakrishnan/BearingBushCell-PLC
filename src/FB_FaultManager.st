FUNCTION_BLOCK FB_FaultManager
VAR_INPUT Symptom : INT; Clear : BOOL; END_VAR
VAR_OUTPUT Code : INT; Message : STRING(120); END_VAR
// @implementation
IF Clear THEN Code := 0; END_IF;
IF (Code = 0) AND (Symptom <> 0) THEN Code := Symptom; END_IF;
CASE Code OF
0: Message := 'No machine fault';
101: Message := 'Component availability timeout';
102: Message := 'Station position not detected before timeout';
103: Message := 'Clamp closed feedback timeout';
104: Message := 'Press extended feedback timeout';
105: Message := 'Press home feedback timeout';
106: Message := 'Clamp open feedback timeout';
107: Message := 'Component exit timeout';
108: Message := 'Contradictory position feedback';
109: Message := 'Invalid force/depth measurement';
ELSE Message := 'Unclassified machine symptom';
END_CASE;
