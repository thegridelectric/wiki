# Elm, the night of 2026-12-06: a cold house breaks its contract

Status: Draft · Pass 0 · Updated 2026-12-08 · Linear: OPS-754

> post-mortem of the night elm went cold under a
> dispatch contract, broke it, went to its oil-boiler backup and got no
> heat. It reads the scada and LTN journals and the journal DB against
> the code on `main` at `b7375e62`. 
## What changed and what to do

Done: elm's boiler is out of service in its layout (tlayouts `db3d835`,
rolled 10:54), so a cold latch at elm now goes to `ColdOverride` and not
to a boiler with no oil. On 2026-12-08 at 05:20 beech, elm, fir and oak
went back to local control (`OperatorHold` true, tlayouts `69ba189`,
"Back to LocalControl while we align RSWT estimates"), rolled by 05:25,
and stay there until the RSWT question below is settled (OPS-765).

To do, in order:

1. **The backup doctor** (OPS-215) with this night as its first field
   case: a regular probe of the backup, a glitch when heat does not follow, and
   a policy that hands the plant back to the heat pump. No field visit;
   it moves up for that reason. "The oil b
   oiler" below.
2. **Stone-cold recovery**: a fail-open isolation valve on the buffer,
   both house-side pumps on with the buffer out, cold zones forced to
   call, closed on Siegenthaler's condition, with the buffer-empty and
   LTN store rules made valve-aware. The two installer questions at elm
   first. "Recovering a stone-cold system" below.
3. **Independent room sensors** in the critical zones, as the
   performance metric, and the chestnut plan: thermistors under the
   thermostats, from the basement or from a white gw100 by a plug,
   judged as `Learned` zones; no Honeywells at chestnut, and no Nest in
   the judgment. "Room temperature as the metric" below.
4. **A service level per house, and the warm-up allowance under it**: a
   house-specific warm-up rate in the operational params, an allowance at
   the local-control wake after a break, and a tier for a house that
   wants neither backup nor on-peak heat pump. "The service level
   question" below.
5. **Whose RSWT governs** (OPS-765, OPS-646, OPS-668): elm's quadratic
   never answers below 100 °F, and the gap between it and the LTN's model
   both kept the store from charging and broke the contract. Fixing the
   anchor is the least of it; which model the ally's buffer tests and the
   break condition read, and whether the LTN plans to it, is open and is
   the decision that lifts the four-house hold. "The two RSWTs" below.
6. **The pump calibration experiment and the oak flow pull**, for what
   they say about the meters. "Recovering a stone-cold system", steps.
7. **The Nest-over-Matter test at chestnut** on the install trip: a
   Home Assistant Pi as Matter controller, the Nest's internet blocked,
   does the read survive. Find out which Nest model chestnut has first.
   "Room temperature as the metric" below.

## What happened

The residents raised two thermostats in the evening, off-peak, under
contracts that had bought no heat-pump energy for 20:00 and 21:00; the
house fell behind, and once the cold watch's warm-up allowance ran out
the living room had read 3 °F under its setpoint for five minutes with
the buffer under the scada's required source water temperature (RSWT)
and the store at zero usable energy. That is the one condition that
breaks a contract. The scada latched `ServiceContractBroken`, ended the
contract, and the local control took the house to `InBackup`, which
hands the heat pump to the tank aquastat and the aquastat to the oil
boiler. The boiler delivered nothing: `oil-boiler-pwr` read 0 W all
night and has not read above 2 W in thirty days. The buffer top fell
from 124 °F to 104 °F in 73 minutes with no heat input. An hour into
backup the watch paged `still-cold-in-backup`; a person took the house
in Admin at 00:20, switched the heat pump back to scada, and the Admin
timeout returned the house to local control at 03:21. The living room
reached its 66 °F setpoint at 04:40. The LTN did not bid again until
the roll at 10:54 this morning cleared the latch.

| When | Event (source) |
| -- | -- |
| 20:00 | The tariff's evening on-peak window (16:00 to 20:00) ends. The 20:00 contract buys 0 Wh and the leaf ally turns the heat pump off. |
| 20:21 | Living-kitchen raised 62 → 64 °F (heat call starts 20:21:24; the setpoint sample shows it at 20:25). The cold watch starts a 30 minute warm-up allowance. The thermostat reports 64 °F by 20:35. |
| 20:54 | Allowance over. The zone reads at setpoint; no latch. |
| 22:00 | Contract 22:00 to 23:00 for 7.7 kWh; the ally turns the heat pump on. It uses 4.2 kWh in the hour. The buffer top climbs 107 → 124 °F by 23:00. |
| 22:10 | Living-kitchen raised 64 → 65 °F, and master-bedrm 62 → 64 °F (its heat call starts 22:10:44). In the same sample the living room's reported temperature drops 64 → 63 °F. |
| 22:15 | Living-kitchen raised 65 → 66 °F. Off-peak, so each raise is judged at the new setpoint: allowances living-kitchen 45 minutes (3 °F deficit), master-bedrm 30 minutes. The living room reports 63 °F against 66 °F from here until 01:30. |
| 23:00 | Contract 23:00 to 00:00 for 9.7 kWh; the ally takes it. The living-kitchen allowance ends at 23:01 and the zone is cold: the five-minute latch starts. |
| 23:06:21 | Latch fires. `critical-zone-cold` (Critical). The buffer is empty by the scada's rule: `buffer-depth1` 126.2 °F under an RSWT of 132.3 °F; `usable-energy` reads 0 Wh. The scada writes `ServiceContractBroken: true` to its params file, reports `AcceptsDispatch=False`, and ends the contract. The LTN logs `TerminatedByScada`, 516 Wh used of 9657. |
| 23:06:21 | `AllyGivesUp: LeafTransactiveNode -> LocalControl`. The local control wakes to `Normal`, `HpOnStoreOff`. |
| 23:07:21 | The watch's next pass sends `HouseCold` again, the local control is awake, and takes `SystemCold: Normal -> InBackup`: store pump off, store to discharge, `hp-failsafe-relay` to the tank aquastat, `aquastat-ctrl-relay` to the boiler. The heat pump stops at 23:08. |
| 23:08 to 00:21 | Heat pump off, boiler at 0 W. Buffer top 124 → 104 °F. |
| 00:00 | The LTN's held bid is for the 23:00 slot; it logs the mismatch, sends a Warning glitch, drops the bid. From here it logs `Ignoring - no bid exists` hourly: its main loop idles on `accepts_dispatch=False`. |
| 00:08 | `still-cold-in-backup` (Critical). |
| 00:20 | A person connects in Admin. `InBackup -> Dormant`; Admin switches the aquastat control and the heat pump failsafe back to scada and renews the timeout to three hours. The heat pump runs from 00:21. |
| 01:10 | `critical-zone-cold` again (a second cold spell). The scada logs "no dispatch contract to break". |
| 03:21 | Admin times out. `AutoWakesUp: Dormant -> LocalControl`, `Normal`, `HpOnStoreOff`, heat pump on. The store charges 05:01 to 05:56; on-peak starts 06:58. |
| 10:54 | `roll.sh elm to main` installs the committed layout and params (boiler out of service, latch clear) and restarts the LTN and both pis. The LTN reports `AcceptsDispatch=True` and asks the FLO for the 11:00 slot. |

## Recovering a stone-cold system

This is the weakness the night uncovered that outranks the rest. When
the house is behind and the stores are empty, the first pass is plain:
run the heat pump at a high supply temperature and put its output into
the house. Last night did the opposite. From 22:00 to 23:08 the heat
pump put 4.2 kWh in, the buffer top rose 107 to 124 °F, and depths 2 and
3 stayed near 105. The emitters drew from a buffer whose bulk never got
hot while the top of it did, and the local control has no posture that
does better.

**Why the buffer takes the heat.** The buffer sits between the two
house-side loops. At elm those are the secondary loop (the house side of
the plate heat exchanger, its pump under hp-boss on Krida 11) and the
distribution loop; the Arctic unit runs its own primary pump on the far
side of the exchanger. Whenever the two house-side flows differ, the
difference passes through the buffer: a faster secondary pushes hot
water into the top, a faster distribution pulls from the bottom. Oak's
first heating morning showed the second case on the dashboard
(`experiments/2026-10-17-oak-starts-heating/`, "with the distribution
pump faster than the primary (4.6 against 4.3 gpm), the view animates
water out of the buffer bottom where it flows in"). With the two flows
equal the buffer is hydraulically idle and the loop behaves like a
closed Siegenthaler loop: everything the heat pump makes goes to the
emitters at the heat pump's leaving water temperature.

**Position: a valve on the buffer, not matched pump speeds.** Matching
the secondary and distribution pumps by speed asks the scada to trust
two flow meters against each other at the gpm level, and the fleet's
meters have not earned that (`experiments/2026-10-17-oak-starts-heating/`:
primary 4.3 gpm against distribution 4.6 at 10:20, 4.1 against 4.6
later, 4.2 against 6.4 at 11:00; whether a 2.2 gpm imbalance was real or
a meter's error cannot be told from the meters). The deeper reason is
that a speed match is a moving target: the distribution loop's
resistance changes with every zone valve, so a pairing that matches at
22:00 is wrong when the next zone calls, and the residual always goes
through the buffer. A closed valve makes the two loops one series loop,
and series flow is equal by definition. The pump calibration experiment
is still worth running, for what it says about the meters everywhere
else, but it is not the mechanism.

The valve, as this post-mortem specifies it:

- **One 2-way motorized ball valve on the buffer's top connection.** A
  buffer in a closed loop is a dead end once any one port is shut: water
  cannot enter at the bottom without leaving at the top. Before the port
  is chosen, check that the expansion tank and the air separator do not
  hang off the buffer side of it; a closed valve must not take pressure
  relief or air removal out of the loop.
- **Fail open.** Spring return or a normally-open body, so a power loss
  or a stuck actuator gives back tonight's plant, which works. A valve
  stuck closed with two zones calling leaves the heat pump short-cycling
  with nowhere to go.
- **Buffer out means both house-side pumps run.** With the buffer
  isolated the secondary and distribution pumps are in series, so their
  flows are equal whatever either does; both on adds head and keeps the
  heat pump's flow up. One pump alone, sized for its own loop, has to
  push through the exchanger, every emitter and a stopped circulator,
  and invites the heat pump's low-flow protection. The distribution
  speed in this posture is set for the heat pump's minimum flow. Turning
  one pump off with the buffer still in the loop does not substitute for
  the valve: the distribution pump alone sees the buffer and the
  exchanger as parallel paths and the buffer, the lower resistance,
  takes nearly all the flow; the secondary pump alone puts everything
  into the buffer, which is last night's plant.
- **The closing condition is Siegenthaler's.** Close the valve only when
  the calling zones can take at least the heat pump's minimum flow. That
  is the test a Siegenthaler loop passes to run buffer-free, so the valve
  gives elm that behaviour on demand, in recovery and whenever enough
  zones call. A stone-cold house with every zone calling is its easiest
  case.
- **Rapid heating forces the zones open to meet the condition.** The
  gw108 sits on each thermostat's white wire, so the scada can hold a
  zone's call on, as spruce's zone 3 runs today. The recovery posture
  forces calls to make the closing condition true on demand, and a
  forced call does not depend on what the Honeywell chooses to report.
  Two bounds: a zone is forced only when it is below setpoint by the
  best reading the scada has, with an overshoot cap of a degree or two
  in a partial recovery, since a warm bedroom costs less than a contract
  break; and the forcing ends with the posture, so the zones return to
  their thermostats when the valve opens and the posture holds no zone
  state beyond its own activity.
- **Hardware.** A 1-inch or 1¼-inch valve body, a spare Krida relay, a
  24 V supply, and one plumber visit if the buffer piping has a union
  near the top port. The installer question is two questions: is there a
  union, and where do the expansion tank and air separator sit.

**What changes in the scada.** A buffer isolation valve under a relay is
a new layout fact, and the recovery posture (heat pump at its upper
setpoint, valve closed, both house-side pumps on, cold zones forced to
call) is a new state, so it
is a new key in the local-control loader table and not a branch inside
a machine. Two rules must know the valve state before the posture goes
live: the buffer-empty test reads the buffer depths, which go cold and
meaningless with the buffer isolated, and the LTN's store model assumes
the buffer is in the loop. Without that, the cold latch fires on an
isolated buffer that is doing its job. The posture is what the Admin
session reached for by hand at 00:20, and what a cold latch should move
to on a house whose backup is out of service.

**Steps:**

1. Ask the installer the two questions at elm: a union near the buffer's
   top port, and where the expansion tank and air separator sit.
2. Specify the valve, the posture and the closing condition in
   `executor/cold-house.md` and the local-control loader table, with the
   buffer-empty and LTN store rules conditioned on the valve state.
3. Pull the oak primary and distribution flows for 2026-10-17 from the
   journal, with the buffer depths, and record the disagreement as a
   number; then design the pump calibration experiment (secondary
   against distribution, pipe temperature into the buffer as the
   witness) for what it says about the meters.

## The latch, the refusal and the clear

The three names are the headers of `executor/cold-house.md`, and the
code follows them (`gw_spaceheat/actors/hydronic/cold.py`,
`gw_spaceheat/actors/scada.py` `process_break_service_contract` and
`dispatch_refusal`, `gw_spaceheat/actors/ltn/contract_handler.py`).
This section says how each is designed and why.

**The latch.** The cold watch runs once a minute in every top state,
under a contract, under admin, in backup. When a critical zone has been
cold for five minutes without a warm pass, and the buffer is empty by
the scada's RSWT rule, and at an AllTanks house the store reads under
0.2 kWh usable, it sends the local control `HouseCold` and the scada
`BreakServiceContract`, once per cold spell. Cold with heat still in the
stores raises the Critical glitch and keeps the contract: the house is
uncomfortable but the plant can still serve it. Cold with the stores
empty is the plant unable to serve the house under the plan it was
given, and that is what a broken service contract means.

**The refusal.** A scada holding a contract does four things in order:
sets `DispatchHold.ServiceContractBroken` true in the params it runs;
writes its `operational-params.json` with that change (temp file and
rename, so no reader meets half a file); reports its operating status,
so the LTN sees `AcceptsDispatch=False` with the reason; and ends the
contract through the one termination path, so the LTN gets a
`TerminatedByScada` heartbeat with the watch's cause. From then on every
offer is answered `ServiceContractBroken`. The LTN takes
`accepts_dispatch` from the scada's operating status and from nowhere
else, and with it false its main loop asks the FLO for nothing.

**The clear.** The scada reads its params file at startup and never
again. Only a params file that accepts dispatch, read at a restart,
clears the refusal. The house warming up does not clear it, the LTN
cannot, and an Admin session does not. On a box the path is the
committed one: `operational-params.json` is never hand-edited; the latch
shows as a `DispatchHold` difference when `scripts/roll.sh` compares the
box's params with the tlayouts source, the person reads it and answers
`y`, and the roll's restart reads the cleared file. The scada's first
operating status after the restart tells the LTN it accepts dispatch,
and the LTN bids at the next slot. The session-start drift check
reports a latched house the same way; this morning's read
`elm: operational-params.json differs from ltn-elm's`.

**Why a person is in the loop.** The latch is the scada saying that the
plan the LTN bid, the stores the scada judged, and the plant together
failed the residents. The design makes a person look before the house
is dispatchable again, and the restart is what forces the look: there is
no message that clears the latch, so nothing clears it by accident and
nothing clears it in a loop. An automatic return once the house is back
at setpoint would have put elm back under the LTN at 05:00 this morning,
under the same RSWT disagreement, with nobody having read the night.
The cost is a morning roll, and the drift hook makes sure the roll is
not forgotten.

## The two RSWTs

The scada's buffer-empty rule compares the buffer top with the largest
RSWT of the next three hours from its own heating forecast, a quadratic
through the ops word's anchor points
(`derived_generator.py` `rswt_quadratic_params`, `required_swt`;
`hydronic/shared.py` `is_buffer_empty`). For elm that read 132.3 °F at
23:06. The LTN's RSWT comes from the radiator model with the measured
average zone temperature (`ltn/flo_request.py` `rswt_forecast_f`); its
FLO request at 19:55 forecast 97 to 103 °F for these hours. The buffer
top at 126 °F was 25 °F above the LTN's RSWT and 6 °F below the scada's.
The LTN was keeping the tanks at what it believed was a comfortable
margin while the scada judged them empty, and the LTN cannot see the
scada's model.

**The gap cost the store its charge before it broke the contract.** The
leaf ally moves the heat pump from the buffer to the store only once the
buffer's coldest layer is above the scada's forecast RSWT
(`leaf_ally/house0/all_tanks.py` `engage_brain`, the `HpOnStoreOff`
branch; `hydronic/house0.py` `is_buffer_full`). With that RSWT at 132 °F
and buffer depths 2 and 3 near 105 °F, the test never passed during the
22:00 and 23:00 contracts: the ally stayed in `HpOnStoreOff`, the
4.2 kWh went into the buffer top, and the emitters drew it straight back
out. By the LTN's model the buffer was full from the first minute and
the energy it bought was for the store. The same disagreement that
judged the buffer empty at 23:06 had already decided, an 
hour earlier,
that no heat would reach the store.

Two designs already name this seam. `heating-curve-two-models`
(OPS-668) splits the one ops word into the two models the two readers
actually run, and says they are allowed to disagree. `rswt-zero-load-anchor`
(OPS-646) records that elm's quadratic never answers below 100 °F
because its zero-load anchor is wrong. Neither decides whose RSWT the
break condition should use, and neither decides whose RSWT the ally's
buffer-full and buffer-empty tests should use. That is the open
question, and it is why beech, elm, fir and oak are back in local
control (OPS-765, "Aligning RSWT estimates"). The options on the table:
the break condition and the ally keep the scada's model with the anchor
fixed (OPS-646) and the LTN plans to the scada's threshold; or the ally
reads the LTN's RSWT while under contract, so the plant and the plan
agree; or the two words of OPS-668 make the disagreement explicit and
each reader declares which it uses. The house's own warm-up rate in its
operational params ("The service level question") is wanted under any
of them. The hold lifts when one is chosen and rolled.


Beside the RSWT, `usable-energy` read 0 Wh for the whole window with the
store at 93 to 104 °F, so the store was empty by the scada's rule all
evening. OPS-728 is the open question about that channel.

## The warm-up allowance and the on-peak rule

Two rules of the judgment met this night, and both ran as specified
(`executor/cold-house.md` "The judgment"). The on-peak rule, "cold at
`COLD_DELTA_F` (2 °F) or more under the lower of the circuit's setpoint
as on-peak began and its current setpoint. A thermostat raised during
on-peak does not make the house cold", did not apply: elm's tariff
windows are 07:00 to 12:00 and 16:00 to 20:00, every raise came after
20:00, and off-peak the on-peak-start memory refreshes to the current
setpoint every minute. So the zone was judged against the raised 66 °F,
which is what the glitch says. The heat pump being off at 20:00 was the
contract buying 0 Wh for that hour, not the tariff.

The warm-up allowance is why the raises did not latch at once: "A zone
that has just been asked to warm is not cold, whatever it reads, until
it has had time to get there. ... the zone's deficit ... divided by
`WARM_UP_F_PER_H` (4 °F an hour, what a called zone warms at) is its
allowance". The 20:21 raise got 30 minutes and the zone reported itself
at setpoint before they were up. The 22:15 raise found the zone 3 °F
under and got 45 minutes; the zone was still 3 °F under at 23:01, and
the latch fired five minutes later. What the night asks is not about
on-peak at all: it is whether a house whose residents raise a thermostat
4 °F off-peak, under a contract whose plan the LTN is honouring, should
have its contract broken when the raise is not met in 45 minutes plus
five. Today it does.

The cold judgment already keeps one piece of time state per critical
zone, the warm-up allowance (`warm_up_until_s` in `hydronic/cold.py`):
a zone just asked to warm is not cold until its deficit over
`WARM_UP_F_PER_H` (4 °F an hour, capped at a 10 °F deficit, so 2.5
hours at most) has passed. It starts at three moments: a boot, a
thermostat raise, and the pass after the local control leaves
`InBackup` or `ColdOverride`. The wake from `Dormant` when a contract
ends is not one of them, which is why last night went latch at
23:06:21, local control awake the same second, and `InBackup` on the
next watch pass at 23:07:21. Local control had no time to catch up with
the heat pump before the house was handed to the boiler.

The number to question is 4 °F an hour, and the journal cannot
answer it. The Honeywell does not report the room temperature it reads.
It holds its last shared value until the room is more than 2 °F from it
(from observation at beech, where a gw-temp sits beside the Honeywell
and the thermostat turns its call on at a precise gw-temp while its own
report stands still; an experiment there would back it up). Last
night's living-room record shows the same behaviour: the
20:21 raise to 64 °F was followed by a reported 64 within ten minutes,
the report held at setpoint until the 22:10 raise, and in that same
sample it dropped to 63. The flat 63 from 22:15 to 01:30 says only that
the room stayed within about 2 °F of 63. How much the zone warmed in its
45 minutes is unknown; it may have gained nothing or nearly 2 °F. The
latch fired on a reported gap of 3 °F that could have been 1 °F or 5 °F
in the room. The judgment's 2 °F `COLD_DELTA_F` sits inside the
thermostat's reporting band, so on a `FromThermostat` zone the judgment
cannot tell a zone that is catching up from one that is not. The real
warm-up rate of a called zone can only be read at beech, from gw-temp,
and that pull is where the 4 °F an hour question goes.

## The service level question

The elm owner disabled the oil boiler, most likely because he does not
want to burn oil, and he is unlikely to want the heat pump on-peak
either. Today the scada offers one service level: a critical zone cold
for five minutes with the stores empty breaks the contract, and the
house goes to its backup or, with none, to `ColdOverride`, which runs
the heat pump through the peak. For this owner the first is impossible
and the second is unwanted. What he would accept is a best effort: heat
the zones to setpoint off-peak, with a much longer catch-up window
before anything latches, and no backup. That is a different service
level agreement, and it belongs to the house as a stated fact, not to
the code as a branch.

**The facts a service level states.** Three, each read once at
construction from the layout and the operational params:

1. **Backup availability**, already a layout fact (`gw.boiler.backup`
   `InService`).
2. **The catch-up window**: how long a zone asked to warm may stay
   under setpoint before it is cold. Today it is the deficit over
   `WARM_UP_F_PER_H`; under a best-effort tier it is bounded by the
   off-peak window or a per-house ceiling, whichever ends first.
3. **On-peak heat pump permission**: whether the cold latch may run the
   heat pump on-peak at all. With it refused the latch reports cold and
   keeps the plan.

The third changes states and transitions, so it is a new machine and a
new key in the local-control loader table. The second changes only what
the judgment acts on and is an attribute. Neither is an `if` on the
house inside a machine.

**The warm-up allowance is the service level's instrument.** The 4 °F
an hour constant was computed for a house that warms four times faster
than any reading suggests elm does, and the journal cannot measure
elm's rate because of the Honeywell's reporting band. Three changes, in
order:

1. **A house-specific warm-up rate in the operational params.** The
   rate a called zone warms at is a fact about the house, like its
   RSWT curve, and it moves from the constant to the ops word. Learning
   it from the zone's own history is a later step; the Honeywell's 1 °F
   steps make it hard today, and the independent room sensors make it
   possible.
2. **An allowance at the local-control wake after a break.** A grace
   period for a local control that has just taken the tree is a fourth
   start for the same allowance and adds no new kind of state; the open
   question is what setpoint to judge the deficit against, and the
   natural answer is the same formula. Last night that would have given
   living-kitchen 45 minutes of `Normal` with the heat pump on before
   `HouseCold` could move it, close to what the Admin session did by
   hand at 00:20. It changes what happens after a break; it does not
   change whether the contract breaks, because the latch and the break
   wait on the same allowance.
3. **The on-peak-start memory held into early off-peak**, the `TODO` at
   `cold.py:194`: a 20:00 contract buying 0 Wh looks like on-peak to the
   residents, and a thermostat raised then should be judged as a raise
   during on-peak is.

**On the RSWT.** The latch may keep firing on the scada's own sense of
a cold buffer. That is acceptable provided the operational params also
state the house's ability to heat its zones, so the allowance the latch
waits on is the house's and not a fleet constant. The gap between the
scada's RSWT and the LTN's is a planning seam (OPS-668, OPS-646) and is
not answered by making the stores look fuller.


## The oil boiler

Elm's layout declared a boiler backup in service and its ops word said
to use it when cold. That is why `HouseCold` took the local control to
`InBackup` rather than `ColdOverride`, and why the heat pump was handed
to the tank aquastat for 73 minutes while a boiler with, it appears, no
oil did nothing.

**A disabled boiler is a layout fact, and the mechanism was already
built.** `gw.boiler.backup` has `InService`, false for a backup
installed but unwired or out of service, and the loader refuses to boot
a layout whose ops word says `UsesBackupWhenCold` true with `InService`
false (`gw_spaceheat/sema_to_dc.py` `check_backup_when_cold`;
`executor/cold-house.md` "Backup"). With `UsesBackupWhenCold` false the
machine goes to `ColdOverride` on `HouseCold`: the heat pump runs through
the peak with the tariff set aside. Elm's gen was wrong about its plant;
tlayouts `db3d835` sets `boiler_backup(in_service=False)` and
`uses_backup_when_cold=False`, and the 10:54 roll installed it. A cold
latch at elm now goes to `ColdOverride`.

**A dysfunctional boiler is not detected.** Nothing reads the boiler's
output. Elm meters it (`oil-boiler-pwr`, eGauge register 9012) and the
only reader is the LTN dashboard. The hand-off to the boiler is blind to
whether heat follows, which is the design `non-electric-backup-doctor`
(OPS-215, Todo since June): a procedural probe of the backup, a glitch
when it fails, and a policy that keeps the heat pump rather than
stranding the house. Thomas's suggestion in the thread, that a backup
delivering nothing after a few minutes should hand the plant back to the
heat pump, is that design's failsafe half. Its open question is the
signal, and the night gives it a record: 73 minutes of `oil-boiler-pwr`
at 0 W and the buffer top falling 20 °F with the boiler commanded on.
The channel's thirty days at 0 W also mean we cannot tell a boiler that
never fired from a sensor that does not see it, which is itself a doctor
finding.

## Room temperature as the metric

George's observation, checked against the journal: the living-room
Honeywell reported 64 °F ten minutes after its setpoint went to 64 °F,
held there, and dropped to 63 °F in the same five-minute sample as the
first 1 °F raise at 22:10, not after the 22:15 one. In both raises the
reported temperature moved with the setpoint. It is a reporting
artifact: the Honeywell reads the room and acts on it, but shares a
value it holds until the room is more than 2 °F from it. Beech, with a
gw-temp beside the Honeywell, shows the thermostat turning its call on
at a precise gw-temp while its own report stands still.

George's note on it: "Bottom line: we really need to get better temp
sensors in these rooms if we are going to use room temps in our code."
The reply, which stands as the post-mortem's position: the "if" is
already settled. Room temperature against setpoint is in the code now
and has been all season. The cold judgment that latched elm's contract
reads the thermostat's reported temperature against its setpoint, and
the LTN's required supply temperature uses the average of the Honeywell
zone temperatures. It is the only measure we have of whether we are
meeting the service level agreement. So the thermostat's reporting band
is not a caution about a future use. It is a defect in a measurement the
system acts on every minute. The sensors are agreed: the plan is the
power-stealing room sensor, and until it exists, battery-powered gw100s
in the critical zones give an independent reading the scada can journal
and judge against, in the two new houses first and then as a slow
retrofit.

Two uses of room temperature are in play and need different answers.

**The cold judgment reads the thermostat on purpose.** A
`FromThermostat` zone is judged on the thermostat's own report because
that is the reading the thermostat acts on: the heat call, the
resident's complaint and our judgment of cold are then the same number
(`executor/cold-house.md` "The judgment"). A thermostat that reports
itself at setpoint is one that is not calling, and a house whose
thermostats are not calling is, for its residents, warm. On this reading
the Honeywell's optimism makes the judgment later and never earlier.
Last night the latch fired on a 3 °F gap the thermostat itself reported.

**Evaluating our performance needs an observable the controller does
not own.** Whether the system kept the house warm, by how much and for
how long it fell short, and whether the LTN's plan or the scada's
judgment was wrong, cannot be settled from a reading the device under
evaluation produces and rounds to its own purposes. That metric has to
be a sensor we place and read: a room temperature per critical zone,
independent of the thermostat, journaled like any other channel. It is
the floor the open items in `cold-house.md` "Open" already name for
"cold with no call" and "no record ever". The LTN needs it too: its RSWT
uses the average of the Honeywell zone temperatures
(`ltn.py` `average_house_temperature_f`), so a thermostat that reports
warm moves the LTN's plan as well.

So the answer to "if we are using room temperature" is that we are, in
two places, for two reasons, and only the first is served by the
thermostat's report. The essential thing is that the performance metric
exists and is observable, and an independent per-zone temperature is
the smallest sensor that gives it.

**The sensor plan, and chestnut.** Chestnut is the next install and
none of its thermostats has three wires, so no Honeywell goes in there
without snaking a wire. The plan, in order of preference:

1. Where a wire can be snaked, a thermistor run from the basement to a
   point just under the thermostat, read by the house's existing picos.
2. Where it cannot, a white gw100 (Polycase LP-35F in Bone, the D1120
   drawing) near a plug, its wire run along the baseboard and a white
   Amphenol thermistor snaked up to just under the thermostat. The box
   has no thermal job because the sensor is outside it.

Either way the zone's call comes from the gw108 on the thermostat's
white wire, which a 2-wire thermostat has. Such a zone is a `Learned`
circuit (`executor/cold-house.md` "The judgment"): its setpoint is the
temperature at which the thermostat turned its call on, recorded by the
scada, and the zone is cold only while calling and 2 °F under that
record. The beech observation that the Honeywell turns its call on at a
precise gw-temp is this mechanism working, with the sensor at the
thermostat.

**The rule for the critical list.** A zone joins the critical list only
with a setpoint the scada can trust. A thermostat's own report
(`FromThermostat`) qualifies. A learned setpoint qualifies only where
the temperature channel has been shown to give one: two summers ago we
read an IoT room sensor beside a white wire and asked whether a setpoint
could be predicted from the two, the way the scada's learned-setpoint
generator does, and it could not. The call edge was there and the
sensor still did not resolve it. What beech has that the trial did not
is a thermistor at the thermostat itself, sampled as a pico channel,
and there the call turns on at a precise temperature. So a `Learned`
zone is critical once its own channel has shown that edge, and not
before; chestnut's thermistors under the thermostats are placed to
show it, and the first weeks of chestnut data are the test. IoT sensors
stay welcome for the performance metric, where no setpoint is needed,
and a few of them on a hub are a cheap way to find out how they do;
they do not feed the judgment. The hub, where one is used, is a Pi 4
running Home Assistant; the Hubitat is retired.

**Nest.** Chestnut's thermostats are Nests, which the scada cannot read
locally. Matter support on the 2020 Nest and the fourth-generation
Learning Thermostat exposes a climate entity, but whether it answers
with the cloud cut is disputed in the reports we have and has not been
tested here. The position: a Nest reading may feed analytics channels
in the journal DB, and the scada never goes out to an API for a value
it needs when the house is offline. Chestnut's critical zones are
`Learned` zones on thermistors, whatever the Nest turns out to offer.

The Matter question is a one-visit experiment at chestnut, and the
install trip is the time: a Matter controller on the house LAN (a
Pi 4 running Home Assistant with its Matter add-on, with the Pi's
Bluetooth for commissioning), the Nest shared to it as a second
fabric from the Google Home app, then the Nest's internet blocked at
the router while the controller keeps polling temperature and setpoint.
Two things to know before the trip: which Nest chestnut has (the 2020
Nest Thermostat and the fourth-generation Learning Thermostat speak
Matter; the third-generation Learning Thermostat does not), and whether
the house's router can block one device. If the read survives the
block, the hub can journal it as analytics; if not, the Nest is a
cloud device and stays out of everything.

## Journal readings

Source: `report.event` in the journal DB for
`hw1.isone.me.versant.keene.elm.scada`, 19:00 to 09:00, pulled with
`experiments/spot_check.py --house elm`. Zone channels are in
hundredths of a degree C, tank depths in hundredths of a degree F.

**Zones.** Living-kitchen: 62 °F until 20:35, 64 until 22:10, 63 until
01:30, 64, then 66 from 04:40. Heat call continuous from 20:21 to 09:00.
Master-bedrm: 62 until 22:35, then 64; call continuous 22:10 to 02:07,
then cycling. Bedrooms: 64 °F all night at a 64 setpoint, cycling.
Garage 49 to 55 °F at a 40 setpoint, never called.

| ET | buffer d1 | buffer d2 | buffer d3 | tank1 d1 | hp-odu W |
| -- | -- | -- | -- | -- | -- |
| 22:00 | 107 | 105 | 101 | 100 | 66 |
| 23:00 | 124 | 105 | 105 | 100 | 5322 |
| 23:15 | 123 | 109 | 108 | 100 | 66 |
| 00:00 | 108 | 103 | 102 | 99 | 64 |
| 00:15 | 104 | 101 | 100 | 99 | 66 |
| 00:30 | 108 | 100 | 98 | 99 | 2818 |
| 02:00 | 126 | 103 | 102 | 98 | 5258 |
| 04:00 | 135 | 124 | 123 | 98 | 4722 |
| 05:30 | 137 | 126 | 123 | 113 | 4822 |

Temperatures in °F. `usable-energy` 0 Wh throughout; `required-energy`
12.5 kWh. `oil-boiler-pwr` between −10 and 0 W for the whole window.

**Glitches.** 23:06:21 `critical-zone-cold` (Critical); 00:00:00 LTN
`Invalid bid timeframe` (Warning); 00:08:21 `still-cold-in-backup`
(Critical); 01:10:33 `critical-zone-cold` (Critical).
