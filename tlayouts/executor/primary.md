# tlayouts — spec (primary)

Status: Draft · Pass 0 · Updated 2026-12-07

> What this is: the generators that author every GridWorks hardware layout
> and its paired operational params as validated Sema words, and the repo
> that stands in as the record of those artifacts until the terminal-asset
> registry exists. Acceptable-minimum hub: overview, invariants, glossary;
> the rest is Open and the `tlayouts` repo is the authority.

## Overview

A house's layout is never hand-kept. A per-house **driver** at the repo
root (`beech_gen.py`, `spruce_gen.py`, `orange_sim_gen.py`, …) holds that
house's install facts as a config and hands it to a **family gen**, which
emits two artifacts into `output/<house>/`: the layout word for the
house's family (`gw.house0.layout` or `gw.nolan.layout`) and a
`gw.operational.params` instance carrying that family's params block.
The layouts regenerate for every new install, so the gens are the thing
to get right, not any output file.

- **`src/tlayouts/layout_gen.py`** is the base: `LayoutGen` holds the
  accumulators (GNodes, nodes, channels, derived channels, components,
  device-type records, capture tunings, 0-10 V power-on levels), the id
  helpers and the emitters every family shares. It builds the runtime
  shape, and the two authored artifacts split from it at serialization:
  the static layout with capture params stripped, and the operational
  params (`layout_gen.py:13`, `build_ops_kwargs` `:350`).
- **`house0_sema_gen.py`** and **`nolan_sema_gen.py`** are the family
  gens. Each owns only the plant roster its word requires and its own
  `build()` order. `hydronic_zones()` on the base returns `ZoneCore`
  (`layout_gen.py:420`) and each family gen builds its own `HvacZone`
  from it: House0 takes the zone's ADS `gw-temp` channel when the zone
  has one and the thermostat temp otherwise
  (`house0_sema_gen.py:135`); Nolan always names `gw-temp`
  (`nolan_sema_gen.py:331`).
- **`src/tlayouts/hardware/`** realizes one hardware kind per module
  against the board record, with the spec dataclass beside its emitter:
  board, i2c relay, gpio relay, gpio sensor, DAC output, thermistor,
  tank module, power meter, BTU meter, Hubitat zone.
- **`src/tlayouts/device_types/`** holds the device-type records the
  gens bind components to (gw108 rev B and rev C, the Krida board and its
  sim twin, the Samsung outdoor unit and control box) in wire form, and
  defines `SimDeviceType`. These files are the authority for what each
  board kind offers: sema holds the words (`gw1.scada.device.type.gt`,
  the `gw1.device.type` value) and no instance. A record changes here
  first and reaches a box embedded in the layout the gen emits. The `.gt`
  suffix says the rows belong in the terminal-asset registry's seed table
  once it exists; until then this folder is that table. This is the
  transitional arrangement: the durable home (a category-level seed
  table in the registry, embedded or referenced from a layout) is
  decided under OPS-471.
- **`src/tlayouts/sema/`** is the vendored Sema snapshot, built by
  `scripts/regen_sema_snapshot.sh` from `sema_seed_request.yaml` against
  a sibling `sema` checkout and never hand-edited. The scada repo keeps a
  byte-for-byte copy of its `registry.yaml` as the layout closure its
  conformance test reads, so a snapshot regen and that copy move in the
  same wave.

Drivers run from the scada venv
(`../gridworks-scada/.venv/bin/python beech_gen.py`); the
coupling is the `gwsproto.names` constants the gens import. A driver's
`main()` is the validation gate: it serializes both artifacts and decodes
each back through the snapshot codec, which runs the word's axioms,
before anything is written (`beech_gen.py:263`).

The houses today: beech and maple (House0, deployment), spruce and
honeysuckle (Nolan; honeysuckle is the bench), and the sim pairs
orange-sim, willow-sim (House0) and spruce-sim (Nolan), which are the
scada suite's fixtures. beech1-sim, beech2-sim (House0) and spruce-sim
(Nolan) are `sim_gen.py <house>`: `tlayouts.simulate.simulate` over the
real house's config, with the rules for what replaces each kind of
hardware held once, so a change to the real house reaches its sims or
breaks the gen. beech1 and beech2 are twins, one spec at two aliases whose
layouts differ only in `GNodes`, `TerminalAssetAlias` and the value of
every id; which variant each runs is only in its operational params. Every sim
house's GNodes are the grid node registry's dev seed, read from the copy of
its export in `src/tlayouts/dev_universe/` (pinned by `REGISTRY_COMMIT`).
The lookup is by alias (`tlayouts.dev_universe.gnode`) and fails by name
for an alias the export lacks. The authored sims (orange, willow, hazel,
larch) have their own drivers and take their GNodes from the same lookup.
No driver states an id, and `tests/test_sim_regen.py` holds every
committed sim output equal to a regen and every sim GNode equal to the
seed's. Oak, fir and elm have no siegenthaler loop and
are authored as House0 homes until a sieg-less layout word exists. Oak
carries a fake sieg BTU meter (`sieg-btu`, on a pico that does not
exist) whose node and four sieg channels are disabled, and runs its
sieg loop on relays nothing at the house is wired to
(`oak_gen.py:223`). Fir and elm are fixtures that are not deployable:
each carries a pretend `sieg` flow meter and `sieg-cold` thermistor and
fails the House0 word's `SiegManifoldChannels` axiom.

## Temporary authority

The durable home for layouts and operational params is the
terminal-asset registry ([OPS-471](https://linear.app/gridworks/issue/OPS-471)),
from which the LTN hands a scada both artifacts
([OPS-531](https://linear.app/gridworks/issue/OPS-531)). Until then this
repo is the record: install facts, ops values and GNode identity live in
the drivers as Python, and the JSON a gen emits is committed beside it.

`output/<house>/` is the committed record for a house: the layout and
operational-params JSON the gen emits, and the `<house>.uploaded.json`
reference the gen reads ids from. `.gitignore` admits only those
folders; the strays in `output/` (`*.generated.json`, `*.uploaded.json`
at the top, one-off experiments) are not the record. A gen and its JSON
are one authority because a gen run from a clean checkout emits the
committed file byte for byte; a difference is a defect in the gen or an
uncommitted edit. Committing the JSON is also where a minted id lives:
the gens take ids from the deployed layout, then from their own previous
output, then mint, so an id minted for a name the pi lacks has its home
in the committed output.

Each scada branch has its tlayouts branch of the same name: `main`,
`legacy` and `actual-spruce`. A box takes its files
from a pushed SHA of the matching branch and from nowhere else.

Once the registry holds a house, that house's gen
runs at commissioning or a rewiring, its output is committed to the
registry, ids come from the record, and the gen is never re-run over a
live record.

## Invariants

- **Ids survive regeneration.** `LayoutIDMap` (`layout_id_map.py`) reads a
  reference layout and keys every UUID by name, so a name present in the
  reference keeps its id. Components key on their attachment (the node
  they bind to, the board binding, or type plus ordinal), never on a
  caption; a caption change SHALL NOT mint a new ComponentId
  (`tests/test_component_id_stability.py`). A renamed node, channel or
  node-bound component keeps its id when the rename is declared per house
  in the config's `renames` (new name, deployed name). Undeclared, the new name is minted and the
  channel's history splits at the id.
- **Every id is one house's own.** No component, node or channel id
  appears in two layouts. The journal keys a channel by its id alone, so
  two houses that share a channel id are one house to it: it refuses the
  second layout and files both houses' readings under the first. A sim
  built from a real spec reads ids only from its own committed layout and
  mints them all on its first generation (`sim_gen.py` `id_reference`);
  `tests/test_sim_regen.py` compares every sim layout with every other
  and with the real house it was built from.
- **An id is minted once per run.** A component key that neither the
  reference nor the previous output holds is minted on its first lookup
  and returned on every later one, so two emitters that name one
  component (a Honeywell thermostat's node and its zone circuit) give it
  one id (`layout_gen.py:470`,
  `tests/test_component_id_stability.py:169`).
- **A deployed house's ids come from its pi, then from the gen's previous
  output.** The spruce, beech, maple and oak drivers fetch the pi's running
  `hardware-layout.json` over rclone into `output/<house>/<house>.uploaded.json`
  (`LayoutIDMap.fetch_or_last_copy`; offline, the last fetched copy) as
  the reference, and pass their own last layout output as `previous`. A
  name the pi lacks keeps the id the previous output gave it, so two
  runs give identical bytes; a previous-output id the pi assigns to
  another name is skipped (`LayoutIDMap.without_ids_of`).
- **The output folders a gen regenerates byte-identically are committed.**
  `.gitignore` names them (beech, maple, oak, spruce, spruce-async1 and
  the sim pairs), each with its `<house>.uploaded.json` reference,
  so a minted id is durable in git. Every other path under `output/` is
  ignored.
- **Every component is referenced by exactly one ShNode** (the second
  test in the same file).
- **No assumed defaults.** A fact the word requires and the config does
  not state raises in the gen: heat-pump parts, zone circuits covering
  each zone exactly once, Nolan zone-call circuits, a thermistor for
  every Nolan zone (`nolan_sema_gen.py:325`), a thermistor data rate the
  board's ADC supports (`hardware/thermistor.py:182`), a nameplate on
  every transactive power node (`layout_gen.py:491`).
- **A Nolan layout derives one heat call per zone-call circuit, not per
  zone.** Spruce's fancoil is circuit 5 of the `living-rm` zone: its
  whitewire, opto, relay pair and `-heat-call` carry the pi's ids, and the
  pi's old `zone5-living-rm-fancoil` zone node has no counterpart.
- **The sieg-loop flow identity is structural.** primary-flow =
  sieg-send-flow + sieg-flow; a house measures sieg-flow and one of the
  other two, and `emit_primary_flow` derives the third
  (`layout_gen.py:676`).
- **Async capture deltas are in the channel's encoding.** Temperature
  channels are `CelsiusTimes100`: tank depths capture at
  `TANK_CAPTURE_DELTA_C_X100` (14, 0.14 °C), the one trigger of the
  depth's temperature and micro-volt pair, which the scada translates
  to the pico's micro-volt threshold at 130 °F; the micro-volt tuning
  states no delta. The sieg-cold sim sensor captures at 200 (2 °C), ADS
  pipe temps at 50 (`hardware/tank_module.py:68`,
  `hardware/thermistor.py:87`, `house0_sema_gen.py:369`).
- **The board is a config axis.** gw108 rev B is the default
  (`layout_gen.py:232`); beech, maple, oak, fir, elm and the House0 sim
  pairs declare the Krida record, the sim pairs with its sim twin.
- **A Nolan zone carries a derived setpoint.** `emit_zone_setpoints`
  emits `zone{i}-{label}-set` per zone, a `FahrenheitX100` DerivedChannel
  over the zone's `gw-temp` and heat call
  (`nolan_sema_gen.py:287`).
- **A zone's heat call is a derived channel** over either the whitewire
  power (`GreaterThanThreshold`, 10 W) or the whitewire opto
  (`DigitalZeroIsActive`), chosen by `heat_call_source`
  (`layout_gen.py:754`). The 10 W value is an unmeasured assumption.

## Config specs

- **`FlowSpec`** — one standalone flow meter at a `position`, an open
  `SpaceheatName` the `<position>-flow` / `-hz` grammar composes
  (`FlowNodeNames` / `FlowChannelNames`): `sieg-send` → `sieg-send-flow`. `node_name` is the name a deployed pico posts under
  when it is not the grammar's: its node and flow channel take that name,
  its Hz channel `<node_name>-hz`, and `<position>-flow` is an identity
  DerivedChannel over the flow channel (maple's `sieg-send`; a one-off for
  a pico that cannot be renamed). `kind` picks the pico family: `hall` (the fleet
  default, Saier, `ConstantGallonsPerTick` 0.0009, sets
  `PublishEmptyTicklistAfterS` / `PublishTicklistPeriodS`) or `reed` (keeps
  `PublishAnyTicklistAfterS` / `PublishTicklistLength`); `flow_meter_type`
  overrides the meter type (`SaierFlowSensor` for Hall;
  `OmegaFtb8010FlowMeter` for a second dist meter). `btus` lives on the base
  config and `emit_btu_meters` runs before the standalone flows, so a
  position a BTU pico already measures (beech's `primary-flow`,
  `dist-flow`) skips its bare-flow emit.
- **`TankSpec`** carries asymmetric depth-1/3 calibration and
  `sensor_order`, the pico's physical-sensor → depth mapping.
- **`AdsChannelSpec`** carries a thermistor make-model axis (default Tewa;
  beech's zone air-temps are Amphenol).

## Open

- Maple's `hp-lwt-amph` and `hp-ewt-amph` are optional hand-added nodes
  and channels the House0 word does not require; the maple gen declares
  them and they keep the pi's ids. The pi's ADS config gives both
  `TerminalBlockIdx` 10 and the Tewa make-model despite the `amph` name, so
  their real terminal blocks and thermistor type have to come from the
  house before the gen states them.
- Sub-specs: the base emitters and their order, each `hardware/` module,
  ops-params synthesis, the sim pairs.
- The gens need the scada venv; tlayouts could depend on scada as a
  package once scada is one.
- Elm's and fir's output is not committed, so their minted ids have no
  durable home until their gens validate. The terminalasset registry is
  the intended id authority ("Temporary authority").
- Nothing re-runs the gens and compares them with the committed output;
  the comparison is by hand.
- Nothing checks that a pi name absent from the gen output is retired
  rather than an undeclared rename; the comparison is by hand.
- elm and fir take no reference; they take the pi-then-previous
  reference when their layouts go to a box. Oak declares no `renames`, so
  32 of its 95 nodes take new ids where the pi uses an older name.
- The ADS board component keys on a type key rather than a node
  (`hardware/thermistor.py:60`).
- beech and maple write `hardware-layout.generated.json` and
  `operational-params.generated.json`; every other house writes
  `gw.<word>.json` names.
- `old_gen_beech.py`, `old_gen_maple.py` and `old_gen_spruce.py` are
  fully commented out and state their own delete condition, which beech
  and maple have met.
- `hp_parts`, `zone_circuits` and `zone_call_circuits` are required in
  effect but typed with empty defaults.
- The real beech Krida record carries an older DisplayName than the
  vendored record.
- Guesses authored in the gens, each to confirm: the tariff alias
  `versant.a1.home.eco.bonus` on every gen; beech and maple tank
  modules `PicoWiznetEth2350`, their other picos and all of spruce
  `PicoRaspberryWifi2040`; `MicropythonVersion` absent everywhere.
- `device_types/__init__.py` keeps its own plain-class `SimDeviceType`
  value list instead of the snapshot's `gw1.sim.device.type` enum.
- No `ci.sh`; the gate is the two tests plus each driver's decode.
- Hand-fit tank calibration becomes a `gw1.tank.temp.calibration.map`
  fed to the gen instead of edited into `TankSpec`.
- The vendored registry export is at `1c64ff7`; the registry's
  `dev-universe/` is at `3e9c863`, where the twins are named for their
  variant (`beech-at`, `beech-buf`). A refresh regenerates every sim.
- The overrides `sim_gen.py` takes per house (the FLO tuning and the
  operator hold differ between the spruce and beech sims) are not yet a
  named, small slot.

## Glossary

- **driver** — a `<house>_gen.py` at the repo root: one house's config
  and its `main()`.
- **family gen** — the generator for one layout word (`house0_sema_gen`,
  `nolan_sema_gen`), built on `LayoutGen`.
- **reference** — the prior layout a driver reads ids from.
- **sim pair** — a simulated house whose layout and ops files are scada
  test fixtures; every device is a `SimDeviceType`.
- **fixture house** — fir, elm: real houses authored against a word
  that does not fit them, not deployable.
