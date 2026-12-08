# The simulated plant

Status: Draft · Pass 0 · Updated 2026-12-01

> What this is: the simulated terminal asset as built: one process,
> `ta-plant`, that reads a house's hardware layout, runs the physics of
> its heating plant from a compiled Modelica model, and exchanges two
> words with that house's scada. Written from the code on `dev` at
> `7793bec` (PR 6 merged 2026-11-30), the pull request descriptions and
> the review of PR 6 (OPS-721). The Modelica files were outlined and not
> read line by line. Sections marked **Question** are for the plant's
> author to answer or correct.

## The parts

| Part | File | What it is |
|---|---|---|
| The actor | `src/gwta/plant.py` | `SimulatedPlant`, a terminal asset GNode on gridworks-base. Owns the broker connection, the flux timer, the skew log and the model |
| The layout read | `src/gwta/plant_layout.py` | Decodes the layout through the sema snapshot into a `PlantLayout`: the terminal asset's GNode, the scada's alias, the channels the plant shows with the device that senses each, the relays and their control configs, the hydronic section, the heat-call interpretation behind each opto pin |
| The model seam | `src/gwta/plant_model.py` | `PlantModel`: time and actuations in, channel values out, no knowledge of the broker. `DriftModel` is a seeded random walk per channel that keeps the actuations it hears and ignores them |
| The physics model | `src/gwta/fmu_model.py` | `FmuPlantModel`: steps an FMI 2.0 co-simulation FMU with `fmpy`, writes relay positions to its inputs, reads its outputs into channel values. `relay_effects` turns a family's `StateEffect` table and the layout's relay configs into one `RelayEffect` per relay |
| Family adapters | `src/gwta/house0.py`, `src/gwta/katahdin.py` | For one layout family: which FMU output each channel reads and which FMU input each relay drives |
| Sensing | `src/gwta/sensing.py` | What a sensing device makes of a plant value: a tank thermistor's microvolts, a flow meter's pulse rate, the level of the opto pin a heat call is read from |
| Outdoor air | `src/gwta/outdoor.py` | `WeatherOutdoor` polls the weather service for one bundle's temperature forecast and sets the model's `TOutdoor`: a point at each slice's start, a straight line between points, the nearest point held outside them. A failed pull is logged and retried |
| The Modelica source | `modelica/` | `Hydronic.mo`, a library of parts; one top model per plant |
| The build | `Dockerfile`, `modelica/build_fmu.mos`, `scripts/build_fmu.sh` | OpenModelica compiles the models to FMUs in a build stage. The FMUs are never committed |
| The fixtures | `tests/config/` | Four layouts, each a byte copy of a committed tlayouts `output/*-sim` file: beech1 and orange (`gw.house0.layout`), hazel (`gw.house0.no.sieg`), larch (`gw.katahdin.layout`) |

## What crosses the broker

Two words, each wrapped in a `gw` envelope on `amq.topic`, aliases with
their dots as hyphens:

- **`sim.plant.flux`**, plant to scada, routing key
  `gw.<plant>.to.<scada>.sim-plant-flux`. A value for every enabled
  channel the plant shows, in the channel's own encoding, every
  `--flux-seconds` (default 5).
- **`sim.plant.actuation`**, scada to plant, routing key
  `gw.<scada>.to.<plant>.sim-plant-actuation`. A relay's node name and
  whether it was energised or de-energised.

The plant sends `gw` messages because that is what the scada evaluates.
Channel names and relay node names are all that cross. A relay's state
name and a 0-10 V level are never sent. An actuation that fails to
decode, or names a relay the layout does not have, is logged and
dropped.

A channel is the plant's to show when its sensor is a simulated device
(via `gw1.sim.device.type`) or an input of a board of a simulated type:
a Katahdin's zone temperatures on the Gw108's thermistor ADC and its
heat calls on the board's opto pins are the plant's, with no sensing
device between.

**Clocks.** Both stamps on a flux are the plant's wall time, and the
scada takes `ScadaReadTimeUnixMs` as its readings' read time. There is
no time coordinator for the pair. The plant compares each actuation's
`ActuationTimeUnixMs` with its own clock, logs the offset, and warns
over `SKEW_WARN_MS` (2 s): under the flux period the physics cannot show
a skew, so the threshold sits there. The scada's journal (`timestamp`
against `persisted_at`) gives the other side of a run. One clock for
the pair is a later design, after the scada finishes its own move onto
its `Clock`. The clock is injected, so a coordinator's timesteps can
replace it.

OPS-672 changes the steady flux to one that reports a channel when it
changes.

## Start

1. Decode the layout. It is a `gw.house0.layout`, a `gw.house0.no.sieg`
   or a `gw.katahdin.layout`, and the adapter is chosen by which word it
   is.
2. Refuse to start unless `GWTA_SERVICE_ALIAS` equals the alias of the
   layout's TerminalAsset GNode.
3. Write the identity file from that GNode if none exists.
4. With `--fmu`, build an `FmuPlantModel`; without it, a `DriftModel`.
   A `gw.house0.no.sieg` has no FMU.
5. With `--weather-url` and `--weather-bundle`, start the outdoor
   poller. Without them `TOutdoor` holds its start value.
6. Bind the actuation key and start the flux timer.

Each of these refuses at start with a message naming the cause: an FMU
built for another layout word than the one loaded (every plant FMU
declares a fixed `layoutType` String parameter and `require_layout_type`
compares it before any channel is bound), a channel with no FMU output,
a named output the FMU lacks, a relay the model needs whose control
config does not say which state is energised or whose two states are
not the ones the table names, an override naming no Real parameter or
relay-free input of the FMU, a zone or tank count that differs from the
FMU's, a weather URL given to an FMU with no `TOutdoor` input. An FMU
whose start fails part way is closed and its unzipped directory
removed; `close` is safe to call twice.

## How a layout becomes a running model

The adapter builds two tables from the layout.

**Channels to outputs.** A fixed table gives the family's standard
channels (`hp-lwt` → `hpLwt`, `dist-flow` → `distFlow`). Tank depth,
zone temperature and zone heat-call channels are generated by looping
over the layout's store and its zone call circuits
(`tank2-depth1` → `tankDepth[2,1]`, the zone at circuit position i →
`zoneTemperature[i]`). A zone's heat-call channel reads `zoneCall[i]`
(the zone valve's 0/1 position) when its telemetry is `BinaryState`, an
opto pin, and `zoneCallPower[i]` when it is a power reading, the House0
"power" source, where the scada's own `GreaterThanThreshold` derivation
and its `Threshold` are in the layout. An opto heat call is digital:
the Gw108 reads whether the thermostat circuit is closed, so no trip
level exists on that path and the pin's level follows the heat-call
derivation's `Interpretation` (larch: `DigitalZeroIsActive`).

**Relays to inputs.** One table form for both families. A `StateEffect`
names the FMU input a relay drives and the value in each of its two
states, keyed on the state names in the relay's `relay.control.config`;
which state is energised is read from that config, so the table never
says it. For a House0 house:

| Relay | FMU input | Meaning of 1 |
|---|---|---|
| `hp-scada-ops-relay` | `hpEnable` | contact closed |
| the backup's failsafe relay (`hp-failsafe-relay`) | `hpScadaControl` | the scada has the heat pump's call |
| `primary-pump-failsafe-relay` | `primaryPumpScadaControl` | the scada runs the primary pump |
| `primary-pump-scada-ops-relay` | `primaryPumpOn` | contact closed |
| `hp-loop-on-off-relay` | `siegMotorOn` | valve motor running |
| `hp-loop-keep-send-relay` | `siegTowardKeep` | moving toward keep (`SendLess`) |
| `charge-discharge-relay` | `valvedToCharge` | the store valves in the charge posture, ISO closed (no flow of its own: the store charges only with the heat pump on, discharges only with the store pump running) |
| `store-pump-relay` | `storePumpOn` | contact closed |
| the backup's intercept relay (`aquastat-ctrl-relay`) | `boilerScadaControl` | the scada has the boiler |
| each zone's failsafe relay | `zoneScadaControl[i]` | the scada has the zone's call |
| each zone's ops relay | `zoneScadaCall[i]` | contact closed |

`vdc-relay` and `tstat-common-relay` are heard and switch nothing in the
model.

For a Katahdin house every valve relay takes the same `VALVE` effect
(`ValveOpen` 1, `ValveClosed` 0), because the layout gives each one a
`valve.open.or.closed` config and `gw.katahdin.layout` ties V4 and V5 to
the backup kind, so where a valve rests is the layout's to say. A
Katahdin has no heat pump failsafe relay, so the Katahdin models have no
`hpScadaControl` input and the heat pump's call is `hpEnable` alone. The
boiler's intercept relay (`boiler-intercept-relay`) drives nothing: the
Katahdin models' boiler is water and iron with no burner. A boiler that
fires and a relay that stops it is OPS-725.

The two places a House0 relay hands a decision to the plant's own
hardware are in the model. With every relay de-energised, an aquastat on
the buffer fires the boiler and the heat pump is not called.

**Units.** The FMU works in SI units. Each output is encoded by its unit
and the channel's telemetry name: kelvin to `WaterTempCTimes1000`, cubic
metres per second to `GpmTimes100`, watts to `PowerW`. A channel whose
value is a device's own reading goes through `sensing.py` first.

**Stepping.** `advance_to` moves the model to the plant's clock at each
flux, in pieces of at most 5 seconds (`MAX_FMU_STEP_S`), because an
OpenModelica FMU looks for its own events only at the end of a step. An
actuation runs the model to its stamp or to the plant's clock, whichever
is earlier, then sets its input; a scada whose clock is ahead cannot run
the plant into the future.

## The models

| Model | File | Built to | Plant |
|---|---|---|---|
| `Katahdin.Plant` | `Katahdin.mo` | `KatahdinPlant.fmu` | Monobloc heat pump on glycol, plate exchanger, three store tanks, valves V1 to V5, four zones, boiler. One flat equation model with no library behind it |
| `KatahdinComponents.Plant` | `KatahdinComponents.mo` | checked only | The same plant as connected `Hydronic` parts with a placed diagram |
| `Beech.Plant` | `Beech.mo` | `BeechPlant.fmu` | A House0 plant: split heat pump behind a Siegenthaler valve, buffer, three store tanks behind an ISO valve and a charge valve, oil boiler with its own pump, two zones, built of `Hydronic` parts and placed as on the plant's schematic |

What the physics does:

- **Water moves where valves and pumps send it.** The pipework is a
  pressure network solved at every instant, so a flow splits by
  resistance, reverses through the store when the house draws more than
  the source gives, and stops when a pump has nowhere to send it.
- **Heat follows the water.** Each tank is 36 layers that keep their
  stratification, with the three depth sensors on the layers whose
  centres sit near 101, 58 and 5 US gal from the bottom of a 119 US gal
  tank. The heat pump's capacity and COP are tables over outdoor and
  leaving temperature, with a first-order ramp to steady heat.
- **A zone is a cycling thermostat, an emitter and a room** (Beech,
  `Hydronic.Zones`, one value a zone). The share of time a thermostat
  calls rises as its air falls through a throttle band about its
  setpoint, with a minimum call and pause. The water passes along an
  emitter cut into four lengths, so a short call gives its heat up over
  the half hour after. The room is its air (`CAir`, what the thermostat
  and the temperature channel read) passing heat to its fabric
  (`CFabric`, `UAFabric`), which loses it outdoors (`UAZone`).

What it leaves out or fixes:

- Beech's zone coefficients, thermostat timing, emitter sizes, pump
  shutoffs and heat pump tables are fitted to the house's own data
  (its thermostat wires, zone temperatures and distribution loop
  overnight on 2026-11-17; its distribution heat on October nights with
  the Millinocket forecast). Every other coefficient is a placeholder:
  pipe resistances, pump curves, conductances, the buffer's volume.
  `--fmu-overrides` replaces any parameter at start, one table cell at a
  time.
- No 0-10 V level reaches the plant: pump speeds are inputs that hold
  their start value, so every pump runs at the speed it started with.
- No defrost. No valve travel time at a Katahdin.
- Katahdin: no immersion elements, and the boiler is a volume of water.

Each FMU is a co-simulation FMU with its own CVODE solver, so a step's
accuracy does not depend on its length. Its binary is for Linux on the
processor the build ran on; on a Mac the container is the place to run
it.

## A model is per house shape

The Python adapter serves any layout of its family. The FMU does not.
`Beech.Plant` has `constant Integer nZones = 2` and three store tanks,
and those sizes are fixed when the FMU is compiled. The adapter counts
the FMU's zone and tank outputs and refuses a layout that differs, and
`require_layout_type` refuses an FMU of another family by name.

A house with another zone count needs its own top model, built of the
`Hydronic` parts, and a rebuilt image.

## The layout and the plant

What the review of PR 6 settled about the seam between a layout and the
plant that runs it.

- **Structure from the layout, quantities two owners.** The plant reads
  the shape of a house from the layout words it decodes: zones, circuits
  and `ServesZone`, circulator roles with their channel names, tank
  counts, relay control configs, simulated device types, disabled
  channels. Its physics coefficients (`CAir`, `CFabric`, conductances,
  pump curves, heat-pump tables) are its own. It does not read a
  quantity the scada estimates or controls with (`KwhPerDegF`, the FLO
  house parameters, a learned setpoint), so a wrong scada belief stays
  testable. The two differ in kind: `CAir` is J/K (Beech 3 MJ/K down,
  0.9 MJ/K up); `KwhPerDegF` converts at 1 kWh/°F = 6.48 MJ/K (Beech
  down 1.0, about 6.5 MJ/K, one lump where the plant has two).
- **Every sim layout is a tlayouts gen.** No layout generator lives in
  this repo. Fixtures are byte copies of committed tlayouts output with
  stable ids through the registry's d1 seed (tlayouts executor). A test
  variant (no boiler, another zone list) is a small delta on a committed
  fixture, round-tripped through the layout word so it validates, as the
  scada's tests do.
- **The sim twins are `d1`.** A `d` universe is all-simulated and keeps
  no data, on a laptop or on a shared box. The Beech twin is
  `d1.isone.me.versant.keene.beech1`, `.ta`, `.scada`.
- **An opto heat call is digital.** The plant feeds the pin from the
  model's 0/1 call. A threshold on the wire's power would be a trip level
  no hardware has and no word could state, so none exists on that path.
- **Plant parameters as a sema word: later.** The overrides are a typed
  record now, with a note naming the missing word; a
  `sim.plant.params`-shaped word when a second consumer appears. It
  never `$ref`s a scada belief.

## Hand-kept facts and the words that retire them

| Hand-kept | Where | Retired by |
|---|---|---|
| Relay state names (`ChargingStore`, `SendLess`, `BufferTankAquastat`, …) | `house0.py` | the relay-state enums absent from the snapshot: `store.flow.relay`, `heat.pump.control`, `aquastat.control.state`, `primary.pump.control`, `hp.loop.keep.send`, `heatcall.source` |
| The heat-call derivation's strategy and its `Interpretation` parameter | `plant_layout.py` (`HEAT_CALL_STRATEGY`) | a word for a heat call's derivation; `derived.channel.gt` has `Strategy` and `Parameters` as free text |
| Which components are a board's own inputs | `plant_layout.py` (`BOARD_INPUTS`) | the same word |
| Thermistor beta and the tank module's divider (5.65 kΩ, 3.3 V) | `sensing.py` | a word for the thermistor and one for the module's divider; a board's divider is already its `i2c.thermistor.interface.capability` |
| Gallons per pulse for a sim flow sensor (0.0009) | `sensing.py` | a flow read by a `sim.pico.flow.module.component.gt`, which names its meter |
| Standard channel names and the depth suffixes (`buffer-depth1`, `-device`, `-micro-v`) | `house0.py`, `katahdin.py`, `fmu_model.py` | OPS-444 |
| The weather service's bundle and forecast fields | `outdoor.py` | the seed taking `gw.weather.forecast.bundle.gt` and `gw.weather.forecast` |
| Pump speeds, `TOutdoor` without a weather service | FMU inputs | a word for what a 0-10 V output sends to the plant |

## How it is checked

- **`ci.sh` is the gate** and the GitHub workflow runs nothing else:
  ruff, ruff format, pyright, the snapshot's staging check, the FMU build
  in Docker, the host tests with the `live` tests against the dev broker
  on `localhost:5672`, then the `fmu` tests in a Linux container through
  `scripts/test_fmu.sh`, which joins the dev broker's container network
  on a laptop and the host's in CI. `uv run pytest` alone runs the
  offline tests.
- **The suite** at `7793bec`: 94 tests, 40 of them `fmu`
  (`test_house0.py` 21 with 16 fmu, `test_katahdin.py` 36 with 24 fmu,
  `test_outdoor.py` 6, `test_plant.py` 9, `test_plant_layout.py` 11,
  `test_plant_model.py` 6, `test_hello.py` 4, the published-snapshot
  test 1). Wrong-shape refusals, the layout-type refusal, the skew
  warning, the clock cap, the failed-start cleanup and the weather
  poller's retry are each a test; energy balance is tested in every
  mode.
- **In the image build:** `check_components.mos` checks that
  `KatahdinComponents.Plant` and `Beech.Plant` translate with equations
  and unknowns in balance.
- **By hand:** an FMU of `KatahdinComponents.Plant` stays within
  0.0025 K of the flat model over two simulated days. An FMU of
  `Beech.Plant`, driven through each operating mode, has flows in the
  schematic's directions and an energy balance that closes.
- **By experiment:** `experiments/archive/2026-11-11-beech-sim-compose/`, PASS:
  a whole scada ran the Beech plant in one compose stack for thirteen
  and a half hours, an on-peak evening and the off-peak night after; the
  plant heard 2593 actuations across all 15 relays, all 50 plant-fed
  channels moved, and the scada held the heat pump off on peak, called
  it off peak, filled the buffer and charged the store. The standing
  stack now lives in `experiments/dev-sim/`.

## Questions

**A generic House0 plant or a plant per house.** `Beech.Plant` is tuned
to Beech: zone losses, thermostat timing, emitter sizes, pump shutoffs,
heat pump tables. One view: name each plant source for the layout word it
serves (`House0.mo`), make `nZones` a build parameter set from the
layout, name the FMU for the house (`LarchPlant.fmu`) and keep the
fitted values in a per-house file the build reads over generic defaults.
The author's view (2026-11-30): a generic House0 is hard to validate
against a house that does not exist, `nZones` is nowhere near the whole
difference, and the common part separates from the per-house tuning once
more real houses have models. The decision is OPS-734: one model per
layout word, one house model extending it, one FMU per house.

**Zone structure.** The review asked for a Zone that is a Room plus
Circuits: a room is air, fabric and heat loss to other spaces including
outdoors; a circuit is stat, valve and emitter; a room takes any number
of circuits (the spruce living room, slab plus fan coil, is the worked
example). Today the model's zones are identical, one circuit each, and
the circuit index is the zone index in both adapters. The zone model is
being worked out under OPS-532, and the plant's zone part follows the
layout word as it settles. Deferred past the merge by agreement.

**Coefficients.** Beech's zones are fitted to the house's own data and
the rest are placeholders. Where do the other real values come from: the
house's operational params, a per-house overrides file, fitting against
the journal? Which of them matter to control behaviour and which do not?

**The two Katahdin models.** The FMU is built from the flat model while
the component model is only checked. OPS-735 builds the component
model's FMU, runs `test_katahdin.py` against it on larch, and retires
the flat model when that passes.

**Step length.** The model advances in pieces of at most 5 seconds. What
limits a one-second or shorter step, which OPS-672 needs for power: the
solver's cost per step, or nothing?

**0-10 V.** What should send a pump speed to the plant: a field on
`sim.plant.actuation`, or a second word?

**`gw.house0.no.sieg`.** It has no FMU. Is that a third top model built
of the same parts?

**Fidelity.** The first purpose is comms and control testing, where
plausible dynamics are enough. Is there a second purpose (control
tuning, FLO validation) that needs a plant fitted to a real house, and
what check would show it is close enough? Beech's fitted zones are a
first answer in the direction of a per-house plant.

## Open

- The identity is written from the layout and is not registered.
- The seed names staging words, so the snapshot is a dev snapshot.
- How a sim scada's `ta-deed.json` is handled in a compose run.
- The plant cannot reach a TLS broker. `provision_topology`
  (`gwta/hello.py`) opens its connection from the URL alone and ignores
  the `rabbit.tls` block, so the handshake fails certificate
  verification. Sim machines are to run on hybrid brokers, which are
  TLS, so this path has to use the block (witnessed 2026-12-03, OPS-742).
- The plant imports its broker setup from the hello demo, and
  `wait_for_consuming` there reads gwbase's private `_consuming`. The
  author asks what value the demo keeps now the plant exists.
- The channel tables match depth and flow channels by name pattern
  (`buffer-depth1`, `-hz`, `-device`, `-micro-v`), so a generator that
  names one differently is refused; `Hydronic.Circulators` and the
  sensing components could state most of it. Held with the zone work,
  since both adapters change shape with it; so is the one shared
  `variable_by_channel` core and the test conftest for `Listener`.
