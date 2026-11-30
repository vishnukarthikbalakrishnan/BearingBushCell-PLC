FUNCTION_BLOCK FB_PressController
VAR_INPUT ExtendRequest : BOOL; RetractRequest : BOOL; ClampClosed : BOOL; ConveyorOff : BOOL; PartAtStation : BOOL; END_VAR
VAR_OUTPUT Extend : BOOL; Retract : BOOL; END_VAR
// @implementation
Extend := ExtendRequest AND NOT RetractRequest AND ClampClosed AND ConveyorOff AND PartAtStation;
Retract := RetractRequest AND NOT ExtendRequest AND ConveyorOff;
