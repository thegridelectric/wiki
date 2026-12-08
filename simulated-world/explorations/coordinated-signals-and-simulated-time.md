# Coordinated signals and simulated time: one scenario, one clock, and where the clock is going

Status: Draft · Pass 0 · Updated 2026-12-08

**The run that shows it:** the dev-sim pod, with no laptop stack beside
it, replays the Thanksgiving 2026 week on simulated time and the elm
page shows the hour OPS-726 reported from the pod's own journal: the
price service's forecast, the MarketMaker's cleared price and the
weather service's forecast for that week, all three from one scenario,
with the holiday hour priced off-peak and the pink bands where the
tariff puts them.

> What this is: an exploration, the parent thinking behind the Simulated
> world Linear project (P-OPS-13) and its designs OPS-762, OPS-763 and
> OPS-764; Linear tracks the work, this file holds the why and the
> vision. It is the
> signals half that `dev-run-tuning` (OPS-722) leaves open in its
> question 6: how the price service, the weather service and
> the MarketMaker take their outside inputs from one replayable,
> correlated scenario instead of ISO-NE and NWS, and how each of the
> three runs on the time coordinator's clock. The house half of a dev run
> (layouts, operational params) stays in that design; this one is what
> it names for weather and price.

## Why

The dashboard run of 2026-12-07
(`experiments/2026-12-07-tou-tariff-dashboard/`) could not show
Thanksgiving inside the pod. The pod's price service watches ISO-NE for
today, the MarketMaker clears today's hours on the wall clock, the LTN
asks the FLO five minutes before a real slot, and the weather service
fetches this week. Showing a past holiday meant a second stack on the
laptop, three days of production price rows copied into `tsdb_tap` by
hand, and a house layout constructed by hand. Every experiment on a
past or invented week pays the same three costs until the services can
be told what week it is and what the world looked like that week.

The three inputs are not independent. A cold snap raises load and the
wholesale price with it; a mild sunny day lowers both. A run that
replays a recorded week gets the correlation for free. A run on an
invented week, a colder-than-any-record night or a price spike that
has not happened yet, has to be told the correlation, or the FLO
optimizes against a world that never occurs.

## Decisions (proposed)

1. **One scenario, three readers.** A scenario is one record on one
   hourly grid over one window: the day-ahead and real-time wholesale
   price series the price service and the MarketMaker read, and the
   weather series the weather service serves, with the publication time
   of each day-ahead posting so a forecast is not available before it
   would have been. The services do not read each other; they read the
   scenario, and the correlation is in the record.
2. **Two ways to make one.** *Recorded*: a pull from the immutable
   store for a window (the production journal's `gw.price.forecast` and
   `latest.price`, the weather service's archive command for the
   station's observations and its stored forecasts), reduced to the
   scenario shape by one tool. *Authored*: a generator that takes a
   small set of knobs (a base week, a cold-snap night and its depth, a
   price-spike hour and its height, a seed) and writes the three series
   from one driver, so the invented price follows the invented weather.
   The authored form starts from a recorded week and perturbs it; a
   scenario invented from nothing is a later knob.
3. **A source behind the same word in each service.** Each service
   already has the seam. The price service's `forecast.py` protocol
   (`info()`, `day_ahead(day)`) is what `IsoneClient` implements; a
   scenario source implements it from the record. The MarketMaker's
   five-minute LMP reader has the same shape. The weather service's
   product source (method + locator, with the fidelity marker) takes a
   scenario method whose locator names the scenario. Nothing changes on
   the wire: the words the services publish are the words they publish
   today.
4. **The clock is the weather service's.** `gwwf/clock.py` is the
   shape: `Clock` with `now()` and `wait()`, `WallClock`,
   `TimestepClock` fed by gwbase's `on_simulated_time`, `ManualClock`
   for tests, a `clock_source` setting per service. The price actor's
   `watcher.step(time.time())` and the MarketMaker's `gate.tick(int(time.time()))`
   each take the clock's now instead; the gate is already written as
   pure clock logic on a fake clock. Under the Timestep clock each
   service answers each step with `sim.ready`, as the weather actor
   does, so the coordinator paces all three.
5. **Replay is the clock plus the source.** The scenario's window is a
   span of simulated time. A service on the Timestep clock serves, at
   the clock's now, what the scenario says was known at that now. On the
   wall clock a scenario source serves the scenario shifted so its
   window starts today, for a run that wants the world of that week at
   wall pace.
6. **A run says which world it ran.** The scenario is a sema instance
   journaled at run start, so a reader of the journal can tell a
   recorded Thanksgiving from an invented one. Whether the price and
   market words also take a fidelity marker like the weather forecast's
   is open; the universe segment is not it, because a `d1` run may
   replay real data.

## Next steps

Each is one closeable unit with its own test. Steps 1 and 2 are
independent of each other and step 3 waits on both; the coordinator
(step 2) starts first, since the scenario is needed only when a service
replays a week.

1. **The scenario word and the two tools.** The word, drafted in sema
   with the registry rules (`sema-CLAUDE.md`); `experiments/` gains the
   recorder (store to scenario, for a window) and the author (knobs to
   scenario). Two first scenarios, neither authored:
   - **The throwaway**, made at any moment from two outside calls:
     the weather forecast over its horizon (about 78 hours) and the
     48-hour day-ahead price, the price extended to the weather's
     horizon by rolling the clock (the price service's
     `extend_by_hour_of_day` already does this for its own documents),
     and the real-time price equal to the day-ahead price, perfect
     foresight. Correlated because it is one real forecast of the same
     days; not kept, since the next moment makes a fresher one.
   - **The pick from the store**: a window chosen from S3 or the
     journal, the realized prices and weather as the fleet saw them,
     Thanksgiving week 2026 at Keene Road first, the week the dashboard
     run copied by hand. Kept and named.
2. **The time coordinator's words and barrier.** OPS-763; items 1 to 4 of
   "Next steps for the time coordinator and its words" below; every
   follower is then built once, against the new word.
3. **The price service.** The clock port, the scenario source behind
   the `forecast.py` protocol, a `GWPF_` source setting; a Timestep run
   with `tc-hello` stepping hours and the forecast documents written on
   simulated days. Extends OPS-437's standup.
4. **The MarketMaker.** The clock in the gate's tick, the scenario
   source for the five-minute LMP, a `GWMM_` source setting. The
   price-stages provocation run that OPS-684 names as its own next step
   is this step's experiment, on the scenario instead of live ISO-NE.
5. **The weather service.** The scenario method behind the product
   source; the Timestep slice OPS-723 lists as its plan 5. The least
   work of the three, since the clock and the fidelity marker are in.
6. **The pod.** `experiments/dev-sim` takes a scenario as one knob: the
   three services' source settings, a `tc-hello` container, and
   `clock_source: Timestep` on the scadas and LTNs as OPS-684 plans.
   The run at the top is what shows it.

Each step and the design that owns it (a design is one Linear issue;
Linear is the authority on status):

| Step | Design | Linear |
| --- | --- | --- |
| 1. Scenario word and tools | its own | OPS-762 |
| 2. Time coordinator words and barrier | its own | OPS-763 |
| 3. Price service clock port and scenario source | its own | OPS-764 |
| 4. MarketMaker clock and LMP source | none yet; the provocation run is OPS-684's | OPS-684 |
| 5. Weather service scenario method | the weather clock design, its plan 5 | OPS-723 |
| 6. The pod takes a scenario | the dev-run knob set | OPS-722 |

## Brainstorm before the scenario word is drafted

The decisions above are a first pass. Before OPS-762 drafts the word:

- **Signature scenarios as benchmarks.** Some scenarios are kept for
  good: year-long worlds against which a control strategy, a FLO tuning
  or a MarketMaker rule is scored, so a change can be compared with its
  predecessor on the same year. Which years, how many, and what a score
  is are open.
- **Named scenarios with a description.** Each kept scenario has a
  short recognizable name and a longer description of the world it
  states, in the manner of ISO-NE's Pathways study, whose scenarios
  each paired a name with a future (more or less renewable integration,
  different price outcomes). The name is what a run and a result cite;
  the description is what a reader needs to know whether the comparison
  is fair. Whether the name is the word's key and the description a
  field, or the pair is a registry record, is open.
- **What a scenario covers at year length.** A week is three series;
  a year adds seasons, the tariff's own seasons, holidays and daylight
  saving, and whether the house layout changes within it.

## Simulated time: where this is going

Decision 4 above gives each service a clock; this section is what feeds it.
sketched 2026-12-08 from a read of the code and of the outside world
(sources at the end), then argued through. It is written here because
the scenario and the clock are one run; when it firms it becomes the
time coordinator's own design, since the words and the coordinator are
its.

### The vision

Time and space in a simulated world are data, and the run decides how
they bend. The aim is a world where a quiet winter night passes in one
step and a two-second frequency excursion on the Stoneman microgrid
gets a thousand, where a microgrid runs at ten milliseconds under a
universe that steps by the hour, where a past can be left behind for a
better one, and where the scada, the LTN and the market in that world
are the production programs on a different clock, so what is learned
transfers. A year of a hundred homes in hours is the speed target; the
fidelity target is Stoneman-style fast balancing, sub-second frequency
and voltage dynamics with flexible load doing the balancing.

Five ideas make that world, and each is a known pattern with a name.

1. **Gating and free participants.** The coordinator waits for the
   physics and for nothing else. A gating participant (the simulated
   terminal asset, the electrical model, the scada's actuation-to-flux
   loop, a child coordinator) answers every step and the step does not
   close without it. A free participant (the LTN, the MarketMaker, the
   FLO, the price and weather services) reads the clock, is never
   waited for, and when late is late the way a real service is late.
   Dropping its messages on purpose is a chaos knob on the participant.
   HLA calls these time-regulating and time-constrained.
2. **Advance to the next event.** Each Ready states the sender's next
   wake. The coordinator closes a step and jumps to the earliest next
   wake. Dead time goes in one step; a chain steps as finely as its
   participants ask. The three natural scales, the hour (market slot),
   the five minutes (LMP interval, bid lead, scada report) and the
   sub-latency step (plant period, chain hops), come from the
   participants and are configured nowhere. HLA's Next Event Request,
   Lingua Franca's Next Event Tag.
3. **A tree of coordinators, one protocol at every level.** A
   coordinator is anything with both faces: step down and Ready up. A
   sub-tree's coordinator is one participant to its parent and runs its
   own finer steps between the parent's. The registry forest already
   places a clock under the node it serves, so the time tree is the
   space tree: a microgrid's coordinator sits at the microgrid node,
   becomes a root while the microgrid is islanded, and is a child again
   when the electrical edge returns. DEVS's abstract simulator, mosaik's
   tiered time.
4. **Timeline jumping.** An actor that ran ahead and learns it was
   wrong restores a saved cut and continues on a new epoch; whoever
   consumed its old epoch past the cut jumps with it. Nothing is undone
   in place: the abandoned epoch is a timeline nobody keeps. This is
   Time Warp with one notice per jump in place of one anti-message per
   message, with GVT kept for garbage collection, and with determinism
   dropped, since a different continuation is only a different
   timeline. It is a mode a declared set of actors runs in a d
   universe; the conservative barrier is the same machinery with no
   actor ever changing epoch.
5. **The fast physics in one process.** Frequency and voltage dynamics
   couple every flexible load on a microgrid at every sub-second step.
   Coupling that dense defeats both a message-level barrier (a round
   trip per step) and optimism (a jump per step), so the electrical
   model of a microgrid is one actor: the inverter, any storage, the
   network, and the fast load-response law of each house, solved
   together. Thermal plants attach to it at a slower step; scadas set
   its parameters at their own pace. GridLAB-D and TESP work this way.

Where the speed comes from, in order of size: lookahead at the house or
microgrid boundary (houses step freely between slot boundaries with no
universe barrier); the fast physics in one process; parallel FLO
workers (the solve is today's pace setter and no synchronization
shortens it); and timeline jumping, which overlaps physics wall time
with controller wall time and pays more as the physics gets richer.

### What is there today

- **The coordinator free-runs.** `tc-hello` broadcasts `sim.timestep`
  every beat of wall time and only logs the `sim.ready` it hears
  (`gridworks-timecoordinator/src/gwtc/hello.py:76-88,162-165`).
- **Nobody answers Ready.** gwbase has `on_simulated_time` and
  `send_ready` (`gridworks-base/src/gwbase/orchestrator.py:225-292`),
  and no service calls either. The plant, the MarketMaker and the LTN
  do not subscribe to the broadcast. The routing table has edges from
  the LTN, the MarketMaker and the supervisor to the coordinator and
  none from a TerminalAsset (`gridworks-base/src/gwbase/topology.py:37-60`).
- **The scada is the one follower.** Its `TimestepClock` subscribes
  under `d1-tc` (`gridworks-scada/gw_spaceheat/clock.py:31,118-121`)
  while the coordinator is `d1.time`
  (`gridworks-timecoordinator/src/gwtc/config.py:18`); a one-line fix.
  The scada is MQTT-only and direct traffic is not bridged, so it has
  no path to send Ready. Its 519 wall-clock reads are the large cost,
  mapped in the OPS-40 sim-time spoke.
- **The legacy coordinator was a strict barrier** on a hardcoded roster
  of five aliases, hourly steps, advance the moment every listed actor
  answered with the current `TimeUnixS`, re-broadcast after 2 s with
  exponential backoff, and a pause after seven tickles naming the
  missing actors (`origin/legacy`,
  `src/gwtime/tc_actor.py:58-65,99-130,196-205`). The roster idea and
  the straggler policy are worth keeping; the hour-only step is not.
- **The words are too coarse.** `sim.timestep/000` states `TimeUnixS`
  and a creation stamp; `sim.ready/000` a sender and `TimeUnixS`.
  Neither says a step's id, how long it is, when the sender next needs
  to wake, or which epoch the sender is on. Seconds resolution rules out
  sub-latency steps.
- **Two clocks meet in two places.** The plant compares the scada's
  actuation stamp with its own wall clock and warns past 2 s
  (`gridworks-terminalasset/src/gwta/plant.py:177-187`); under a
  Timestep scada every actuation would warn and the model would apply
  it at the plant's present. The LTN decides the slot on `plant_clock`
  and the contract on `time.time()`
  (`gridworks-ltn/src/gwltn/contract_handler.py:239`). The plant
  declares silence after 15 s of wall time, which any barrier pause
  trips.

### A chain inside a step

While a step is open, simulated time stands still and messages fly at
wall speed. Two rules close it: every gating participant has answered
Ready for this step, and the fabric is quiet. A participant that
receives a message after it sent Ready processes it and sends Ready
again (Lingua Franca's provisional grant, mosaik's same-time loop). The
coordinator waits a short wall grace after the last Ready, and caps the
re-opens per step as mosaik caps `max_loop_iterations`, logging the
chain that would not settle.

A hop that wants realistic latency declares it by setting its next wake
to now plus the latency instead of answering inside the step (HLA
lookahead; TESP's one hop per tick). A chain can be instantaneous or
paced, per participant, and the two mix in one run. Same-instant
collisions take a fixed order, documented once: the model's own step
completes before an actuation stamped at that instant is applied
(Parallel DEVS's confluent transition).

### The physics domain

A physics domain is the sub-tree whose insides are densely coupled and
whose outside coupling is slot-granular. For a standalone house it is
the house: plant and scada under a house coordinator. For Stoneman it
is the microgrid: once houses balance frequency together they are not
independent between slot boundaries, so the electrical model, the
plants and the scadas all join at the microgrid's coordinator, and the
universe hears one Ready per microgrid. Three ways to handle the dense
coupling inside were weighed:

- **Optimistic, per actor.** Wins when coupling is dense but weak in
  value, so speculation rarely jumps: plants against a quasi-static
  voltage. Loses under fast balancing, where every load answers
  frequency every step and a jump per step is worse than a barrier.
- **Conservative with a one-step delay (Jacobi).** Each actor uses the
  other's previous value. For the control loop the delay is physics (a
  real load answers a frequency measured a cycle ago). For the network
  algebra it is an approximation, fine for quasi-static voltage at 10
  to 100 ms, wrong for swing dynamics split across actors. Still a
  round trip per fine step.
- **One process for the fast physics** (vision item 5). The barrier per
  sub-second step is inside one solver. This is the choice for
  Stoneman; the other two remain for the slow, weakly coupled layer.

The decision the model forces on the real system: where the fast law
runs. A relay that sheds within a cycle on under-frequency cannot wait
for the scada's Python over MQTT, so the law lives in the pico or a
frequency-responsive relay with the scada setting its parameters. The
simulation models it that way, in the electrical actor, which keeps the
scada a controller at its own pace in both worlds.

### Timeline jumping, what it asks

Jumping is a mode for a d universe, switched on per actor. The
machinery is built once in gwbase and the conservative mode is its
degenerate case, so none of it is thrown away when the switch flips.

- **Logical time only**, first and for every mode: every stamp, dwell
  and wait on the service's clock, no wall watchdog judging a paused or
  rewound process. The OPS-40 migration for the scada; small for the
  LTN and the market.
- **Stamp, id and epoch on every message.** The Orchestrator keeps the
  input queue by stamp, exposes a snapshot and restore hook, and
  processes a jump notice (sender, from-time, new epoch) by discarding
  the sender's old-epoch messages at or after the from-time and
  restoring its own cut if it processed any. Journal rows take the
  epoch; a d journal reader filters to live epochs.
- **GVT**, the minimum over local virtual times and messages in flight,
  computed up the coordinator tree and broadcast, used to free
  snapshots and delete superseded rows. Nothing waits on it.
- **A saved cut per actor.** A closed conservative step is a consistent
  global cut, so cuts are taken at step boundaries. The market: a
  per-slot snapshot of the bid book and the slot gate, already pure
  clock logic. The LTN: one explicit state object (contract handler,
  latest price, the slot's bid, the FLO request in flight) that a
  snapshot copies and a restore replaces; cheap while the rewrite is
  young. The plant: FMU state save and restore, to be checked against
  the OpenModelica co-simulation export, else re-initialization from
  the cut's channel values. The scada: a container checkpoint (CRIU) at
  coarse cuts, restored with a reconnect; the persisted-events
  directory travels with the container and gwproactor's reupload
  resends what the cut made unacked. A code-level snapshot of the
  scada's spine is off the table.
- **The scada's link to the LTN** has no epoch, so a scada jump cannot
  cancel what it sent; it makes the LTN jump with it, which is correct
  and works through the reupload.
- **A cancelled ack is legal only above the committed frontier.** The
  ack-is-a-binding-contract principle holds for anything a person or a
  real device sees.

Full Time Warp determinism is dropped; repeatability comes from the
recorded scenario. Mode is a property of a sub-tree and its
coordinator, so the mode boundary gets a coordinator: the Stoneman
electrical domain conservative inside one process, plants and the
electrical model possibly optimistic against the controllers, the
scada and the market conservative behind the frontier.

### Pacing and stragglers

- **As fast as ready** is the default.
- **Scaled real time** holds a step open until the wall clock catches up
  at a chosen ratio (HELICS `rt_lead`, mosaik `rt_factor`), for a run a
  person watches or one where a real service has wall-clock timeouts.
  No forced grants for gating participants under either mode.
- **A gating straggler** gets the legacy policy: re-broadcast, back
  off, pause and name it after a bound. **A free straggler** is given
  the grace and then left behind; its late message is handled as a
  late message (Lingua Franca's tardy handler).
- **Wall-clock watchdogs** (gwproactor's, the plant's silence window)
  either move to the service's clock or are widened under a Timestep
  run; the OPS-40 spoke has the map.

### Stoneman readiness

What the design needs so the microgrid work can start on it:

1. Millisecond resolution and a tier field in the step word, so a
   sub-tree can declare its rate.
2. Two coordinators in the first Stoneman world: the universe root and
   the microgrid's, with the microgrid's able to run as a root while
   islanded. The house level is available and unused until houses
   leave the microgrid or get brokers of their own.
3. One electrical actor per microgrid (vision item 5) with words for
   what it emits (frequency, node voltages, per-house power as a flux)
   and takes (response-law parameters, set points). Whether these are
   new words or `sim.plant.flux` grown by a channel family is a sema
   search before this is Accepted.
4. The electrical model reads its network from the registry forest, so
   islanding and re-parenting are registry events it hears.
5. The MarketMaker at the microgrid node, clearing the microgrid's own
   market, with the universe market above it or absent when islanded.
6. Scaled real time, to watch a frequency event at wall speed.

### Next steps for the time coordinator and its words

Concrete changes to `gridworks-timecoordinator` and the two words, in
order. Each is one closeable unit with its own test; the first three
are the conservative core and gate nothing in this design's own list
beyond step 3 there.

1. **The words.** `sim.timestep` grows to: `TimeUnixMs` (replacing
   `TimeUnixS`), `StepId` (monotonic per coordinator), `Tier` (the
   coordinator's level, so a sub-tree's time can be truncated on the
   way up), and `GvtUnixMs` (equal to `TimeUnixMs` in conservative
   mode). `sim.ready` grows to: `StepId`, `TimeUnixMs` (the sender's
   local time), `NextWakeUnixMs`, `Epoch` (0 until jumping exists) and
   `Role` (Gating or Free; the first Ready enrolls). A new word
   `sim.jump` (sender, `FromTimeUnixMs`, `NewEpoch`) is drafted with
   them and used by nothing yet. Registry rules per `sema-CLAUDE.md`;
   the scada's `TimestepClock` parses the payload by hand and converts
   with the word.
2. **The barrier.** The coordinator keeps the gating set from Ready
   roles and closes a step by the two rules (all gating Ready, fabric
   quiet after a grace, re-open cap). `--step-seconds` becomes the
   maximum leap; the step is the earliest `NextWakeUnixMs` over the
   Readies received, capped by it. Stragglers get the legacy tickle,
   backoff and pause. `--beat-seconds` is retired in favour of a
   `--pace` of as-fast-as-ready or a real-time ratio.
3. **The fabric.** A TerminalAsset to coordinator routing edge in gwbase
   `topology.py`; the coordinator's alias in the scada's clock; the
   coordinator with a second face on a plant or MQTT broker, so the
   scada's Ready has a path.
4. **The first gating participant.** The plant answers Ready with its
   next model event or capture period as `NextWakeUnixMs`, on the
   coordinator's clock instead of `wall_ms`, with the actuation stamp
   comparison then on one clock. The experiment: coordinator and plant
   alone on the dev broker, a simulated day with on-change flux
   (OPS-672) in seconds, the steps leaping between model events and
   the journal stamps on the coordinator's time. This is the
   coordinator slice's EDD bar.
5. **Both faces.** `--parent` makes the coordinator a child: it answers
   its parent with Ready and the minimum next wake over its children,
   runs its own steps between the parent's, and truncates the tier on
   messages leaving. Two coordinators on the dev broker, a house under
   the universe.
6. **Jumping**, as a d-universe mode: epoch in the gwbase envelope, the
   Orchestrator's queue and hook, GVT up the tree, the market's and the
   LTN's state objects, and an experiment that measures jumping against
   lookahead on a Stoneman-sized microgrid before anyone spends the
   scada's CRIU effort.

### How this fits what others have done

The survey (2026-12-08) covered six bodies of work. Each row below says
what this design takes from one, where it departs and why.

**Parallel discrete-event simulation.** Conservative synchronization
(Chandy, Misra, Bryant) advances a process only when no earlier message
can still arrive, and lookahead is a process's promise about the
earliest message it may yet send. Optimistic synchronization (Jefferson's
Time Warp) lets processes run ahead and rolls back on a straggler, with
anti-messages cancelling what was sent and Global Virtual Time bounding
how far back anyone can go. Taken: lookahead as a declared next wake
and a declared latency, and the parent step as the lookahead a sub-tree
enjoys; GVT as the garbage frontier. Departed: timeline jumping sends
one notice per jump instead of one anti-message per message, keeps no
determinism, and is a per-actor mode in a world where other actors stay
conservative. Classic kernels run one mode for all processes and are
built for simulators, where ours are production programs that cannot
be rolled back and so sit behind the frontier.

**HLA (IEEE 1516) time management.** Federates declare themselves
time-regulating (they can hold others back) and time-constrained (they
cannot pass the lower bound others set); Time Advance Request serves
time-stepped federates and Next Event Request event-stepped ones; the
"available" variants grant a time while same-stamped messages may still
arrive, which is how zero lookahead is handled. Taken: gating is
regulating, free is constrained-only, next wake is Next Event Request,
and the Ready re-open after a late message is the available grant.
Departed: the RTI delivers in timestamp order; our broker delivers in
arrival order and ordering within a step comes from the stamp and the
quiescence rule. HLA has no hierarchy of its own (bridge federates are
an application-level trick); ours is native.

**Energy co-simulation (HELICS, mosaik, TESP, FMI).** HELICS grants a
federate the time it requests or an earlier one when input arrives,
with `period` and `uninterruptible` for fixed-step physics,
`wait_for_current_time_update` to be granted last, iteration to repeat
a step while inputs keep changing, filters that delay or drop messages,
and `rt_lead` for wall pacing. mosaik 3 mixes time-based and
event-based simulators, runs same-time loops with a cap, and gives
nested groups tiered time. TESP runs houses and network inside one
GridLAB-D, with agents outside paying one tick per message hop against
a 300 s market. FMI 3.0 adds clocks and event mode, and FMI 2.0 has
state save and restore. Taken: period and uninterruptible are the
gating participant's next wake; granted-last is the coordinator's close
rule; iteration with a cap is the re-open rule, with mosaik's cap
rather than HELICS's none; tiered time is the `Tier` field; one tick
per hop is declared latency; houses and network in one solver is the
electrical actor; FMU state is the plant's cut. Departed: these
frameworks own their simulators and run a bus of their own; ours run
the production services on the production broker, so the fabric is
the universe vhost and the words are sema. HELICS puts loss and delay
in a filter on the path; we put it on the free participant, so the
coordinator knows nothing of it.

**Hierarchical and multi-rate coordination.** DEVS's abstract simulator
has a root coordinator, coordinators per coupled model and simulators
per atomic model, and a coordinator presents the same interface upward
that a simulator does; Parallel DEVS's confluent transition orders
same-instant collisions. HELICS brokers form a routing tree whose time
propagation is undocumented; HLA builds hierarchy with bridge
federates. Taken: both faces on one coordinator, from DEVS; the
confluent rule, model step before same-instant actuation. Departed: our
tree is the registry forest, so a coordinator's place is a GNode fact
and re-parenting (islanding) is a registry event. None of the surveyed
systems ties the time tree to the topology.

**Lingua Franca and Ptolemy II.** Lingua Franca's federated execution
has each federate send its Next Event Tag and Latest Tag Complete to a
runtime that answers with a Tag Advance Grant, or a Provisional one
where zero-delay cycles mean same-tag messages may still arrive;
`absent_after` says how long to wait before treating an input as
absent, a tardy handler takes late messages, and physical connections
drop the sender's timestamp. Tags are superdense, time plus microstep.
Taken: Ready with next wake is Next Event Tag plus Latest Tag Complete
in one message; the step is the grant; the re-open is the provisional
grant; the grace and left-behind rule for free participants is
`absent_after` with a tardy handler; a free participant's messages are
physical connections. Departed: our stamp has no microstep. Within a
step every hop shares one `TimeUnixMs` and ties break on message id,
which is weaker than superdense time and is noted in Open.

**Scaled real time and report on change.** HELICS `rt_lead` and
`rt_lag`, mosaik `rt_factor` and `rt_strict`, HELICS
`only_update_on_change` with a tolerance. Taken: `rt_lead` as the
scaled-real-time pace, with forced grants off for gating participants;
report on change is `AsyncCaptureDelta` (OPS-672), which is what keeps
chains sparse and steps cheap.

**Closest to timeline jumping** is cloning (Hybinette and Fujimoto,
2001), where a running simulation is forked at a decision point and the
clones continue as separate futures. Jumping is cloning where the old
future is dropped and the clone is taken at a saved cut instead of the
present.

**What is new here**, as far as the survey found: production services
as participants on the production broker, with the simulation bending
around them; a time tree that is the topology tree; and timeline
jumping across real services by container checkpoint. Each is where
the evidence is thinnest and the experiments should start.

Links:
https://docs.helics.org/en/latest/user-guide/fundamental_topics/timing_configuration.html ·
https://docs.helics.org/en/latest/user-guide/advanced_topics/iteration.html ·
https://www.lf-lang.org/docs/writing-reactors/distributed-execution ·
https://arxiv.org/html/2405.12117v1 ·
https://mosaik.readthedocs.io/en/3.7.0/explanations/tiered-time.html ·
https://tesp.readthedocs.io/en/docs/references/Design_Reference.html ·
https://sites.cc.gatech.edu/computing/pads/PAPERS/Time_mgmt_High_Level_Arch.pdf ·
https://arxiv.org/pdf/1701.07697 ·
https://fmi-standard.org/docs/3.0.1/

## Depends on

- OPS-722 (`dev-run-tuning`): names this as its signals half; the knob
  that picks a scenario is part of that design's set.
- OPS-723: the clock shape and the weather service's Timestep slice.
- OPS-684: the scada and LTN on the Timestep clock, and the
  provocation run.
- OPS-40: the plant on coordinator steps, so a replayed week runs the
  house too.

## Open

- The scenario's grid for the five-minute LMP: hourly with a flat
  interval, or five-minute throughout. Hourly is enough for the FLO and
  the page; the MarketMaker's Final price needs the slot's first
  interval, which an hourly record can state as one value.
- Where the scenario lives at run time: a file each service reads, or
  a record the registry serves the way the weather service serves
  bundles. A file is first.
- Whether `gw.price.forecast` and `latest.price` take a fidelity
  marker (decision 6).
- A service that publishes only on change leaves no trace in a fresh
  journal after a restart: on 2026-12-07 the pod's price actor had
  built its document before the restart, published nothing after it,
  and the page's forecast lookup found no `gw.price.forecast` in the
  pod journal even after the LTNs asked the FLO. A scenario source
  publishes its current document at boot, or the journal is seeded.
- The estimate, agreed with the owner before the work starts.
- The simulated-time section: whether the stamp needs a microstep
  (superdense time) or tie-break by message id is enough; whether the gating set is read from the registry
  as well as from Ready roles; the electrical actor's words.
