# Katahdin components FMU

Status: Draft · Pass 0 · Updated 2026-12-01 · Linear: [OPS-735](https://linear.app/gridworks/issue/OPS-735)

**EDD: no** verified by `tests/test_katahdin.py` passing on the larch
fixture against an FMU built from the components plant, and by the
equivalence check (the components plant within 0.0025 K of the flat model
over two simulated days) run once more as a test before the flat model is
deleted.

> What this is: the plan to build the Katahdin FMU from the plant made of
> `Hydronic` parts, retire the flat equation model, and leave one
> Katahdin model named for its layout word. Follows the merge of
> gridworks-terminalasset PR 6 (OPS-721); agreed as the author's next PR.

## Why

The repo has two models of one plant. `Katahdin.mo` is a flat equation
model with no library behind it, and it is the one `KatahdinPlant.fmu` is
built from. `KatahdinComponents.mo` is the same plant as connected
`Hydronic` parts with a placed diagram, and the build only checks that it
translates. Every change to the Katahdin plant is made twice: removing
the undriven `hpScadaControl` input touched both files, and the boiler
that fires (OPS-725) would have to be added to both or to one with the
other left behind.

The parts library is where the work goes from here. The Beech plant is
built of it, the zone model lives in it, and the boiler with a burner is
already a `Hydronic` block. A Katahdin plant built of the same parts
inherits each of those as the library gains it; the flat model inherits
nothing.

## Decisions

1. **The components plant is the Katahdin plant.** `KatahdinPlant.fmu`
   is built from `KatahdinComponents.Plant`. The flat `Katahdin.mo` is
   deleted in the same change that makes the tests pass on the new FMU.
2. **The components package takes the layout word's name.** With the
   flat model gone, `KatahdinComponents.mo` is renamed `Katahdin.mo`
   (package `Katahdin`), so each plant source is named for the layout
   word it serves, the rule OPS-734 states.
3. **The acceptance gate is the suite on larch plus the equivalence run.**
   `test_katahdin.py` runs unchanged on the larch fixture against the
   components FMU. The by-hand equivalence check (0.0025 K over two
   simulated days, each operating mode) is run once more and recorded in
   the PR before the flat model goes, so a later difference has a
   baseline.
4. **Parameters follow the components plant.** The two models' parameter
   sets differ; overrides and tests name the components plant's
   parameters from here, and the README's Katahdin section describes
   that model. Where the flat model's helper functions (`bilinear`,
   `counterflowEffectiveness`) are still needed they move into
   `Hydronic.mo`.
5. **`check_components.mos` checks what is not built.** Once the Katahdin
   plant is built from the components model, the check step covers only
   plants that are checked and not built; today that leaves none, and
   the step stays for the layout models OPS-734 adds.

## Order

This is the first of the three follow-on designs, since each of the
other two has one fewer model to touch once the flat model is gone:
OPS-725 adds the burner to one plant, and OPS-734 renames one Katahdin
file.

## Open

- Whether every test in `test_katahdin.py` passes as written, or whether
  some assert a number of the flat model (a steady-state temperature, a
  flow) within a tolerance the components model misses. Each such test
  is a finding about one of the two models.
- The parameter names a user of `--fmu-overrides` loses with the flat
  model, and whether any compose or experiment file names one.
