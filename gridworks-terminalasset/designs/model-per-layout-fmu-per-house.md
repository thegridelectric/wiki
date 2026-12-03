# One model per layout word, one FMU per house

Status: Draft · Pass 0 · Updated 2026-12-01 · Linear: [OPS-734](https://linear.app/gridworks/issue/OPS-734)

**EDD: no** verified by the suite plus the key test: `Beech1Plant.fmu`,
built from `House0.Plant` through the Beech house model, reproduces
today's `BeechPlant.fmu` over a two-day driven run (every channel within
its encoding's resolution), and the plant refuses an FMU built for another
house by name.

> What this is: the plan to split the simulated plant's Modelica into the
> structure of a layout word and the numbers of a house: one `.mo` per
> layout word (`House0.mo`, `Katahdin.mo`), one small model per house that
> extends it with the house's values, and one FMU built per house and named
> for it. Follows the merge of gridworks-terminalasset PR 6 (OPS-721);
> each step is its own PR.

## Why

`modelica/Beech.mo` is a House0 plant with Beech's numbers filled in.
Every value the author fitted to the house (zone heat loss, thermostat
timing, emitter sizes, pump shutoffs, the heat pump tables) is a
`parameter` with a default. What is fixed at compile time is the
topology of a `gw.house0.layout` (a split heat pump behind a Siegenthaler
valve, a buffer, a store behind an ISO valve, a boiler, zones on one
distribution loop) and three sizes: `nZones`, the layer count and the
sensor layers. The file's structure is the layout word's; its data is
the house's; its name says neither, and `house0.py` runs it for any
House0 layout whose counts happen to match Beech's.

The cost shows the moment a second House0 house is simulated: beech2 and
spruce are House0 houses with their own zones and numbers, and today each
would need a copy of a 500-line file with different constants, or a
layout that lies about its zone count. It shows again in the plant's
refusals: an FMU built for the wrong house is refused as a count mismatch
("2 zone circuits and 3 store tanks") when the real fact is "this FMU is
beech1's and the layout is spruce's".

The author's reservation (2026-11-30): the model is tuned so it behaves
very closely to Beech, `nZones` is nowhere near the whole difference
between houses, and a generic House0 is hard to validate against a house
that does not exist. All three are right and none argues against the
split. The per-house parameter set is large, so it gets a file of its
own. Nobody runs the generic House0; it is a base class. And the fitted
Beech behaviour is what the key test protects.

## Decisions

1. **One Modelica package per layout word, named for it.**
   `House0.mo` (package `House0`, model `Plant`) is the plant of a
   `gw.house0.layout`; `Katahdin.mo` is the plant of a
   `gw.katahdin.layout`; `Hydronic.mo` stays the library of parts. A
   `gw.house0.no.sieg` plant, when one exists, is `House0NoSieg.mo`.
   `layoutType` stays a fixed String parameter of each.
2. **The sizes are parameters of the layout model.** `nZones` and the
   store's tank count become `parameter Integer` with no default,
   evaluated at compile time (OpenModelica sizes the arrays at
   translation when the value is set by the extending model). Every
   fitted value keeps its place as a parameter, with a generic default
   marked as a placeholder in its description.
3. **One house is one model that extends the layout model.**
   `modelica/houses/beech1.mo` is `model Plant extends House0.Plant(nZones
   = 2, CAir = {3e6, 0.9e6}, ...)` and holds every value the author fitted
   to Beech, verbatim from today's `Beech.mo` defaults, with the fitting
   notes beside them. Each house's model is named for the house as the
   layout generator names it (`beech1`, `spruce`, `larch`).
4. **One FMU per house, named for it.** `build_fmu.mos` loads the
   libraries, the layout models and every house model, and builds
   `<House>Plant.fmu` for each house (`Beech1Plant.fmu`,
   `LarchPlant.fmu`). The image installs them all under `/opt/gwta/`.
   The layout models alone are checked, as `check_components.mos` does
   today; they are never built.
5. **The FMU declares its house and the plant refuses by name.** Beside
   `layoutType`, each house model declares a fixed String parameter for
   the house, and `plant.py` compares it with the loaded layout before
   binding. The zone and tank count check stays as the second line.
6. **The adapters do not change.** `house0.py` and `katahdin.py` already
   serve any layout of their family; the FMU's variables keep their
   names and only their array sizes follow the house.

## Sequence

Each a PR of its own, in this order:

1. **Rename and extend, no behaviour change.** `Beech.mo` becomes
   `House0.mo` with its Beech defaults replaced by placeholders and its
   sizes made parameters; `houses/beech1.mo` extends it with Beech's
   values. The build produces `Beech1Plant.fmu`. The key test runs the
   old and new FMU through the same two-day actuation script and
   compares every channel. This PR waits on OPS-735, the Katahdin
   components FMU, so that the Katahdin side has one model to rename.
2. **The house declaration.** The house String parameter, the refusal in
   `plant.py`, the tests for it, and the image installing every house
   FMU.
3. **A second House0 house.** `houses/spruce.mo` or `houses/beech2.mo`
   with placeholder values, run against its tlayouts sim layout. This
   is what the split is for and the first time it is exercised.

## Open

- Which identifier the house model declares: the house's name as
  tlayouts spells it (`beech1`), which is universe-free and matches the
  layout's `TerminalAssetAlias` segment, or something the layout word
  states directly. Needs a look at what the layout gives the plant.
- Whether OpenModelica 1.27.1 accepts array sizes from a parameter set
  in an `extends` modifier for the `Zones` block's arrays without an
  `Evaluate` annotation. To check in the first PR's build.
- What the Room plus Circuits split (OPS-532) does to the per-house
  file: a zone's shape (slab, fan coil, two circuits in one room) may be
  the layout's to state and the house file's to size.
- How the by-hand fitting notes in the README's House0 section move: into
  the house model's descriptions, or a `houses/beech1.md` beside it.
