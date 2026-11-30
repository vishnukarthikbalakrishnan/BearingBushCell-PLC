# Assembly state machine

~~~mermaid
stateDiagram-v2
 [*] --> Ready
 Ready --> WaitPart: fresh Start and ready permissives
 WaitPart --> Transport: component available
 Transport --> CloseClamp: station detected
 CloseClamp --> ExtendPress: clamp closed
 ExtendPress --> Inspect: press extended
 Inspect --> RetractPress: valid sample / latch OK or NOK
 RetractPress --> OpenClamp: press home
 OpenClamp --> Sort: clamp open
 Sort --> Unload: select latched route
 Unload --> ConfirmExit: exit detected
 ConfirmExit --> Ready: cleanup only; exit already accounted
 state Recovery {
  [*] --> RecoverPress
  RecoverPress --> RecoverClamp: press home
  RecoverClamp --> RecoverEject: clamp open
  RecoverEject --> [*]: no part / discard if needed
 }
 Recovery --> Ready: fault cleared, wait for new Start
~~~

Stop, selection change during production, contradiction, invalid measurement or a movement timeout interrupt the normal chain. Stopped and Faulted require a new Reset edge for Recovery. Recovery can itself time out; another clear-and-reset attempt is required. FB_AssemblySequence contains both the operating-mode and sequence-state variables to keep this beginner project readable.
