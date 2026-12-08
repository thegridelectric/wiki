# The learned setpoint: read the start of the call

Status: Draft · Pass 0 · Updated 2026-12-07 · Linear: [OPS-757](https://linear.app/gridworks/issue/OPS-757)

> What this is: the move of the `Learned` setpoint from the temperature at
> the END of a heat call to the temperature at its START, what that does
> to the belief model, the cold rule and the alerting, and the open
> question of what the number is called and whether a second, offset
> number is derived from it. Decided in principle 2026-12-07; the naming
> and the offset are open. Code is gated on this spoke reaching Accepted
> at Pass 1.

## The problem, as the field showed it

Spruce's zones have mechanical dials. The scada learns a zone's setpoint
with the `simple-falling-edge-setpoint` strategy
(`gw_spaceheat/actors/derived_generator.py`, `handle_simple_falling_edge_setpoint`):
the gw-temp reading at the falling edge of the zone's heat call becomes
the setpoint, and the learner then watches for a manual move. A room 2 F
over the learned value while calling, or 2 F under it while not calling,
puts the learner in a `Suspect` phase: the value is withdrawn and the
channel goes quiet until the next call ends.

On 2026-12-06 the renters turned the living-room dial down. At 22:36 ET
the learner went `LastHeatCallEndTemp → SuspectZoneAboveSetpoint`, the
last emitted sample stayed 73.22 F (22:35 ET), and the room drifted from
71.9 F to 70.8 F with no call. Two readers of that channel disagreed:

- The cold watch (`hydronic/cold.py`, "The recorded setpoint" in
  `cold-house.md`) keeps its own record of the last value and judges a
  `Learned` zone cold only while it calls, so it said nothing, which
  was right.
- gwalert read the channel's latest sample as current and paged
  "significantly below setpoint" at 22:45 ET on a value the scada had
  withdrawn. The detector is retired (OPS-756).

The cold watch's record exposes a second, unpaged gap. After a turn-down
the record keeps the old value until the next call ENDS and the learner
re-learns. During that first call the zone is calling and, after a 5 F
turn-down, 5 F under the record, so a call longer than `COLD_LATCH_S`
(five minutes) raises `critical-zone-cold` and, with the stores empty,
breaks the dispatch contract. Spruce did not reach it on 2026-12-06 only
because zone 2 never called before morning.

Both faults have one root: an end-of-call value goes stale invisibly, and
silence on the channel is indistinguishable from persistence.

## The move: learn at the rising edge

The learner records the gw-temp reading at the RISING edge of the heat
call: the temperature at which the thermostat itself asked for heat.

What follows:

- **The record is fresh whenever it is consulted.** The cold rule reads
  the record only while the zone calls, and every call begins by
  refreshing it. A dial moved in either direction is learned at the
  first call after the move, before the five-minute latch can run. The
  gap above does not exist.
- **The suspect phases go.** `SuspectZoneBelowSetpoint`,
  `SuspectZoneAboveSetpoint` and the withdrawal were the way an
  end-of-call value coped with going stale. A start-of-call value has no
  stale window to cope with. The learner has two states: no value yet
  (before the first call since boot) and a value. The `setpoint.phase`
  and `setpoint.belief` vocabulary staged in the hub ("Vocabulary") is
  not needed for a `Learned` circuit and is withdrawn from the staging.
- **The channel is never silent once it has spoken.** It emits on change
  and on its period, like every derived channel, and the record in
  `recorded-setpoints.json` follows it. The hub's open item
  "zone-setpoints-never-valued" closes with it: a channel values itself
  on the first call after boot instead of waiting for a call to end
  while the learner sits in a suspect phase.
- **The cold rule means what it says.** A `Learned` zone is cold when it
  is calling and `COLD_DELTA_F` under the temperature at which its own
  thermostat called. That is the falling-behind question directly. Under
  the end-of-call value a healthy call starts a differential below the
  record, already near the threshold.
- **The sensor is read at rest.** At a call start the room has been
  cooling slowly and the gw-temp thermistor is near the air; at a call
  end the floor is radiating and the sensor lags.

The strategy word changes: the derived channel's `Strategy` in the
layout (`simple-falling-edge-setpoint` over `[gw-temp, heat-call]`,
`hardware-layout.md` "Derived channels") is a new strategy, read once at
construction like every layout fact. The gen for each house with
`Learned` circuits (spruce today) names it; the old strategy is removed
in the same change.

Behaviour differences the sculpt makes, each with a test:

1. The value is set on the rising edge; the falling edge sets nothing.
2. No phase other than "no value" and "value"; no withdrawal on a
   temperature excursion in either direction while calling or not.
3. A dial turned down: the first call after it records the lower
   temperature at its start, and the cold rule during that call judges
   against the new record.
4. A dial turned up: the first call after it records the higher
   temperature at its start.
5. After a boot with no call yet, the channel has no value and the cold
   watch's record is whatever `recorded-setpoints.json` held, as today.
6. The periodic emit and the change emit behave as for any derived
   channel; the `AsyncEmitDelta` scaling stays as it is.

A sculpt that touches the cold rule's input runs on the spruce bench
before it merges (scada protocol "chip, don't sculpt").

## What the number is, and what it is called

The learned value is the call-start temperature: about one thermostat
differential below the dial. Calling it the setpoint is a loose fit.
The question is wider than a label and a channel name, which is why it
is held here rather than decided:

- **Where the word appears.** The channel name suffix (`-set`), the
  strategy name, `SetpointChannelName` and `SetpointSource` on the
  circuit (`gw1.zone.call.circuit`), the cold watch's "recorded
  setpoint" and its file, the frontend's channel label and the alerter's
  reading of it, and `ZoneSetpointSource.Learned` itself. A `FromThermostat`
  circuit's setpoint channel IS the dial, so one name across both
  sources has to be honest for both.
- **A second, derived number.** Do consumers want a setpoint ESTIMATE on
  top of the call-start temperature: call-start plus an offset, the
  offset a per-circuit parameter or itself learned from the call-end
  temperature (the two edges bracket the dial; the differential is their
  spread)? The cold rule needs only the call-start value. The frontend,
  a homeowner reading a chart and any comfort model one tier up may
  want the dial-like number. If a second number is derived, it is a
  second derived channel with its own strategy and name, so each
  consumer reads the fact it acts on. An offset applied inside the
  learner would hide the call-start temperature from the cold rule.
- **Cooling.** The hub's open item on a cooling call (the edge relates
  to the setpoint from the other side) stays open: in cooling the call
  starts above the dial. The learner needs the circuit's mode in hand
  before the number means anything there; heat-only is the decided
  scope of this spoke.

## Do this next

Resolve the naming and the offset branch with `/grill-me` in plan mode,
reading this spoke and the hub's "Setpoint belief" and "Vocabulary"
sections first; the output is the names in the list above and a yes or
no on the second derived channel. Then this spoke goes to Accepted at
Pass 1 and the code change opens: the strategy in
`derived_generator.py`, the strategy name in the spruce gen, the executor
sections `hardware-layout.md` "Derived channels" and `cold-house.md`
"The recorded setpoint", and the six pinned tests.
