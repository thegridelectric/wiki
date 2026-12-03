# One source for d1 GNode identity

Status: Accepted · Pass 1 · Updated 2026-11-26 · Linear: OPS-720

**EDD: no** build-out work, verified by each service repo's suite and one
run of the simulated stack in which every service's GNode is the
export's.

> What this is: the plan for the rest of making the registry's dev seed
> the one source of d1 GNode identity. The seed, its export and the
> tlayouts sims that read it are built and are in the registry and
> tlayouts executors. What remains is the three service repos, then the
> simulated stack.

## Why

Three service repos still state their own d1 GNode by hand. Read on
2026-11-26, `scripts/dev-g.node.gt.json` is on the main of
gridworks-price-forecast, gridworks-marketmaker and
gridworks-weather-forecast, and the simulated stack's `price.Dockerfile`,
`mm.Dockerfile` and `weather.Dockerfile` copy each into its image. The
MarketMaker `d1.isone.me.versant.keene` was `12dfcbf4…` in the seed and
`7f1c4d2e…` in the market maker's image when read on 2026-11-25.

The rule these files break is in the registry executor's "Universes"
section: a consumer copies its file from the registry's export at a
pinned commit and records the commit in `<copy-dir>/REGISTRY_COMMIT`.

## The legs

1. **Service repos.** The three `scripts/dev-g.node.gt.json` files go.
   Each repo vendors its one file from the export with its
   `REGISTRY_COMMIT`, and each image takes its identity from that copy.
2. **The simulated stack** (`experiments/dev-sim/`). Built at
   experiments `4dfeb3a`: the houses are beech1 and beech2, copied from
   tlayouts output at a pinned commit, the FLO's `g.node.gt` comes from
   the export, the pod runs the registry from its published image, and
   the journalkeeper writes `g_nodes` from the registry's forest. What
   is left for this leg is the three service images and the `ta.deed`
   files, which are still built in the stack with a note naming the
   export that retires them.

## What changes with it

- Every sim layout's GNodeIds change once. The scada's fixtures
  (`gw.nolan.*`, `gw.house0.orange.*`, `gw.house0.willow.*` and the deed
  beside them) and terminalasset's fixtures are copies of tlayouts output
  and are refreshed after leg 2.
- The scada's spruce fixture is the 2026-11-01 spruce. Against a spruce
  sim regenerated on 2026-11-25, the scada suite at `73e9d523` passes
  2100 tests and fails eight that pin the old fixture's values: six in
  `tests/actors/test_zero_ten_outputer.py` on the DAC mux channel, one in
  `tests/actors/test_derived.py` on `IntermediateRswtF`, and a pico count
  in `tests/test_plant.py`. Refreshing that fixture is a scada change
  with those eight tests in it.
- The seed gives a TerminalAsset and its LTN different PositionPointIds;
  the sims give them one. The registry executor and `g.node.gt` say only
  that the id is an opaque location identity, so the sims take the seed's
  values and no spec changes.
- The stack's `pod.yaml` gives the weather service `d1.super` as its
  supervisor alias and every other service `d1.super1`. The stack follows
  the seed.

## Verification

1. Each service repo's suite passes with the vendored file, and
   `find . -name dev-g.node.gt.json` finds nothing in the three repos.
2. The simulated stack runs on the exported ids: each TerminalAsset's
   `g_nodes` row in its journal has the seed's id, and each service's
   GNodeId on the wire is the export's.

## Open

- **Where the deed script lives**, and what it takes for `IssuedS` and
  the validator alias (`d1.validator.gridworks` in the stack today). The
  decision of 2026-11-25 is that the `ta.deed` is registrar business:
  until a d registrar runs, one script beside the export writes the deed
  of a simulated asset, and a layout generator does not.
- **The supervisor alias**: `d1.super` or `d1.super1`, and whether the
  seed has it at all.
- **The overrides `sim_gen.py` takes per house.** The FLO tuning and the
  operator hold differ between the spruce and beech sims today. The slot
  should stay small.
- **tlayouts' copy of the export is behind.** Its `REGISTRY_COMMIT`
  predates the twins' display names, so the layouts' own GNodes say
  "Beech1" and "Beech2" where the seed says `beech-at` and `beech-buf`.
  A refresh at `3e9c863` regenerates every sim.
- **Whether the seed keeps `willow` under keene** as its Pending,
  locationless home now that `willow1` is under `ct.newhaven`.

## On completion

- The registry executor's "Universes" paragraph on the export names the
  service repos as consumers of one file each.
- This file is deleted and the Linear issue finalized.

## Do this next

Leg 1: in gridworks-price-forecast, gridworks-marketmaker and
gridworks-weather-forecast, replace `scripts/dev-g.node.gt.json` with the
service's file from the registry's export at `3e9c863` and its
`REGISTRY_COMMIT`, then move each pin in the stack's `sources.txt` and
point the three Dockerfiles at the vendored file.
