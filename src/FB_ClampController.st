FUNCTION_BLOCK FB_ClampController
VAR_INPUT CloseRequest : BOOL; OpenRequest : BOOL; PressHome : BOOL; ConveyorOff : BOOL; PartAtStation : BOOL; END_VAR
VAR_OUTPUT Close : BOOL; Open : BOOL; END_VAR
// @implementation
Close := CloseRequest AND NOT OpenRequest AND PressHome AND ConveyorOff AND PartAtStation;
Open := OpenRequest AND NOT CloseRequest AND PressHome AND ConveyorOff;
