# experiments — changelog

One entry per commit in the `experiments` code repo
(github.com/thegridelectric/experiments); git holds the *what*, this file
the *why*.

Newest at the top.

## <!-- pending commit --> dev-sim on the jm/layout-lite-015 images; the tou-tariff-dashboard run (OPS-729)

**Why.** The pod pins move to the branch images of the scada, the web
backend and frontend, the journalkeeper at main (which reads 015) and
tlayouts `f17ac7d`, so the four sim houses send `layout.lite` 015 with
the Versant tariff. `2026-12-07-tou-tariff-dashboard/` is the record of
the dashboard reader's dev run: the Thanksgiving bar met on a laptop
stack against `tsdb_tap`, the axis title open.

## 2026-12-07 — dev-sim: fill one bruce matrix per house, mode from its own params (`0e2997c`, jm/fill-per-house, OPS-741)

**Why.** `flo_matrix.py` built both storage modes with one house's
tuning, so the pod's BufferOnly twins asked the FLO for a matrix nobody
had built: the twin's re-authored params set NumLayers 9 for BufferOnly
and 27 for AllTanks, the layer count is in bruce's matrix key, and the
loop produced a 27-layer BufferOnly matrix no house requests while the
FLO refused beech2 and elm2 with NoMatrix. Now each house's matrix is
built from its own operational params (`FamilyParams.SeasonalStorageMode`),
`fill-bruce.sh` runs all four houses (Elm loads Beech's), and its header
and the README give the measured cost: the 9-layer BufferOnly matrix
(461 x 1890 states) takes minutes, the 27-layer AllTanks matrix
(461 x 15876) hours at 24 to 70 s an action, and a matrix built elsewhere
is copied in by name. The fixed fill loads all four in 9 s against a
seeded volume. `fill-bruce.sh` takes every folder with an
`operational-params.json` as a house, so a new twin needs no edit here.

## 2026-12-06 — dev-sim pulls every image from GHCR and builds nothing (`36f22bb`, merge of jm/pod-pulls-images `af037f4`, PR #4, OPS-741)

**Why.** Every service the pod runs now ships as an image its own repo
builds and publishes, under one grammar
(`ghcr.io/thegridelectric/<package>:<YYYYMMDD>__<short sha>`), so the
pod's ten local Dockerfiles, `build.sh`, `build-scada-arm64.sh`,
`package.sh` and `run-packaged.sh` go, and `pod.yaml` names a dated tag
for every container. A pin is now a one-line edit whose commit is
readable off the tag, and a box plays the pod from a clone of this repo
with no service source, no build and no zip. `sources.txt` keeps the
three repos `houses.sh` reads (tlayouts, grid-node-registry,
gridworks-scada); the registry and scada lines equal their image
commits and `run.sh` checks that. Two pins move with the switch: the
scada from `0a7b58f` (a closed PR's commit) to main's `b7375e6`, which
has the same flo.refusal fix, and the FLO to the gwflo image whose
`BRUCE_COMMIT` is the bruce commit the pod already pinned.
The first sim runs' folder, `2026-11-11-beech-sim-compose/`, moves
whole to `archive/`: its findings are distilled (the terminalasset
executor cites it as the simulated plant's verifying experiment, and
the citation follows it), and its compose built the scada from the
pod's `scada.Dockerfile`, so it now names no Dockerfile and builds from
the scada repo's own. The dev-stack recipe loses its paragraph on that
compose; `dev-sim/` is the one stack it describes.

## 2026-11-22 — Remove the stray fis-gate-battery and sieg-keep-ratio-map leftovers from the top level

**Why.** The 2026-11-13 tidy moved both folders under `archive/`, but
each had gitignored artifacts (`certs/out/`, `g_node/`, `runs/`, a
`traverses.txt`) that `git mv` left behind at the old path, where no
`.gitignore` covered them. The 2026-11-14 `git add -A` swept 399 of
them into `b2d1b51`: the battery's throwaway CA and client keys
(`CN=FIS-Gate-Battery-Throwaway-CA`, `localhost` server cert, never
used outside the laptop rig), its run logs, and the keep-ratio plan.
None is a live credential. They come out before the first push of the
series; the archived folders keep their own ignore rules.

## 2026-11-22 — Over-cap captures live in s3://gwdev/experiments; plant-seam captures named there; .gitignore keeps full captures out (`a5d0b71`)

**Why.** The two full tap captures of the plant-seam roll (3.4 MB and
19.6 MB) stopped the commit at the large-file hook. The convention
already said over-cap bytes go to the immutable store with the key in
the README, but named no store: it is `s3://gwdev/experiments/<folder>/`,
the path the sieg-keep-ratio-map folder used, and the README now says so
with the copy-then-list check and the `-rows.jsonl` reduction a broker
or tap capture commits in its place. The repo `.gitignore` keeps full
tap captures out so `git add -A` stays safe. The wiki executor has the
same rule in one bullet.

## 2026-11-22 — Experiments: plant-seam roll and gw108 Rev C bench recorded, logbook and recipe, ci excludes the bench's pi scripts (`a9a18a2`)

**Why.** Two field runs recorded to the convention and sema-fied.
spruce-plant-seam-roll (2026-11-18): the sculpt-rule run of PR 630 on
spruce and the fleet roll to the merged main, one `gw.experiment.run`
for the window, the tap captures reduced to one row per message.
spruce-gw108-revc-bench (2026-11-20): the first Rev C bench, four
windows, one subject-named `gw.experiment.run` per window from the
timeline's bounds, and the five pi-side CT scripts added to `ci.sh`'s
pyright deny-list like every earlier pi script, since they import the
box's ADC libraries. The 2026-11-14 dev witness of `latest.price` 001
and the 2026-11-19 flo-tuning end-to-end run were not kept: the first
is covered by the stopgap-mm folder and OPS-666, the second's one
durable fact (a simulated layout needs `SCADA_PLANT_LINK=Standing` on
the laptop) is in the dev-stack recipe and the simulated-world hub.

## 2026-11-14 — wip sieg valve; experiments use the analyst journal DB login only (`b2d1b51`)

**Why.** `experiments/.env` had the journalkeeper's own variable with
the production writer login, so a shell that sourced it ran any
journalkeeper it started against production. The only journal-DB login
the file names now is the read-only `DB_ANALYST_URL`, and the recipe's
"Things that bit" says why. The commit also brought the
sieg-valve-calibration procedure and beech's first run (the entry
below), the 2026-10-28 README fix, and, by accident, 399 leftover files
of two archived folders (removed in the entry above).

## 2026-11-13 — sieg-valve-calibration: the procedure, and beech's first run (`b2d1b51`, OPS-392)

**Why.** The sieg loop's strategies stand on three valve positions in
motor seconds that the scada holds as maple's constants (26 / 56 / 94 s).
Beech runs the same code against an unmeasured valve. The procedure
measures a house's valve from the laptop through the admin path with the
pump only: `drive.py` takes the tree, sets the plant (heat pump off,
store relay, primary pump failsafe to Scada and on), homes the valve and
runs a plan of full traverses and timed stops; `positions.py` reads the
motor runs off the two valve relay channels in the journal and the kept
fraction off the flow meters, and prints onset, half and complete for
each run. The first undated `procedures/` folder, with a dated run folder
per house. Beech, 2026-11-13: keep onset 13 s, keep complete 54 s, keep
stop 75 s, lag 3.5 s, from one stop pair; the numbers are the beech gen's
when the layout word exists.

## 2026-11-13 — Four kinds of folder: archive, datasets, practices, procedures (`fcb6be2`, OPS-392)

**Why.** Ninety-two entries at the top of the repo had stopped being a
layout. The README already named three kinds of folder beside the dated
experiment (dataset, practice, queued); the tidy gives each its own
parent and adds a fourth, the procedure, a measurement run on every
house of a kind with a dated run folder per house. The 44 experiments
of June to September move whole under `archive/`, the current season
stays at the top, and the logbook goes on pointing at every one.

Moving a folder one level down changes two things the folders did by
depth: the relative links in their READMEs and the `sys.path` lines by
which their scripts reach the repo top and `src/`. Both are rewritten
by computed depth (36 scripts, 34 READMEs), and `ci.sh`'s emitter and
instance globs gain one level. S3 keys under `experiments/` are the
immutable store's names and stay as written. Outside the repo, 55 wiki
files cite the moved folders and are swept in the same wave; the two
experiment hooks accept the new shapes. Pyright, the emitter
reproduction and all 345 sema instances pass in the tidy worktree.

## 2026-11-12 — flo-dev-harness closes rung 1; the FLO round trip joins the dev-stack recipe (`a003331`, OPS-514)

**Why.** `2026-11-05-flo-dev-harness/` is closed as a record. Rung 1
passed on 2026-11-05: request 13:50:56 ET, answer three seconds later,
and the bid built from it. The folder has its `gw.experiment.run` 001
from `emit_instances.py`, a README to the template, and a logbook line.
The three findings are OPS-669, OPS-670 and OPS-671. The stand-up steps
moved to `dev-stack-recipe.md` "A FLO round trip", where laptop stacks
live.

`ci.sh` excludes two scripts from pyright that import environments this
repo lacks: paho (`2026-10-22-stopgap-mm/mqtt_witness.py`) and the
web-backend gateway checkout
(`2026-10-28-realtime-units-elm-check/run_gateway_on_tap.py`). The gate
had been red on them. `./ci.sh` green.

## 2026-11-12 — The trace puller takes a spec with no tracked set (`c14a969`, OPS-514)

**Why.** The first FLO trace (oak's 18:57Z bid on 2026-11-11) could not
be pulled: `traces/pull_trace.py` required a `tracked_set` and decoded the
forest through the domain's snapshot, which fits the alerter but not the
FLO, which reads no forest. The tracked set is now optional. A spec
without one writes no `forest.json` and prints no alerts, and the rest of
the pull is unchanged.

## 2026-11-05 — hello-rabbit-ltn-trace and dev-flo-harness (`e0ff0c6`)

**Why.** Two folders. `2026-11-03-hello-rabbit-ltn-trace/` is the first
trace of a dev scada against the gwbase LTN on the dev broker, the LTN
taken away and brought back, for the OPS-659 design; its raw capture and
the scada and LTN stdout stay gitignored, the reduced `link-trace.jsonl`
is the committed evidence. `2026-11-05-flo-dev-harness/` is the
flo-as-a-service harness (OPS-514) on one laptop, written as thirteen
steps anyone on the team can run: the dev broker, `d1.flo` seeded in the
registry and its identity written from the served record, the FLO
service, the scada-repo LTN with `LTN_BID_LEAD_S`, the sim scada. Found
is open: the FLO, the façade and the LTN came up; bruce's matrix for the
Nolan plant shape is the open step; alice cannot be rung 1 because its
tuning requires an operator hold, under which the LTN never asks.

## 2026-11-05 — various (`8437903`): the experiments tree evaluated, two folders tossed, three kept

**Why.** The tree held five uncommitted folders from three sessions.
Each was judged on whether it taught something no other record holds.
Kept: `oaks-first-ltn/` (how oak ran on the first field LTN, the six
findings on the bid sweep, the store ceiling and the clearing rule;
the box log now has a provenance sidecar and the pull command, the
reduction by hand), `2026-10-28-realtime-units-elm-check/` (PASS with
its instance; an empty layout file and a screenshot removed, the
hand-fetched layout step recorded), and the recipe notes: a shell that
has sourced `experiments/.env` runs the journalkeeper against prod, the
gateway on the tap broker needs the analyst queue prefix, spruce rolls
to `main`. Tossed: `2026-10-29-elm-admin-pump-override/` (a closed slice
whose drivers duplicated the admin tooling) and
`2026-10-27-elm-arctic-field-check/` (its harness never ran on a window;
the two faults it surfaced live on OPS-629 and PR #590; elm's hand-read
plant facts are parked until elm has a per-house record).
`2026-11-03-hello-rabbit-ltn-trace/` stays uncommitted for now with its
raw logs gitignored.

## 2026-10-23 — trace puller reads the eventstore (`832265a`, "updating traces")

**Why.** An executor trace needs every message a party put on the
broker, and the journal does not have them: pings and acks are not
journaled by design, and `gw.alert` 001 has not reached the journal
since 10-18. The ear's archive has all of it, and its key grammar
(`<from_alias>-<type>-<persisted_ms>-<ear>`) gives arrival, sender and
type without a fetch, so `traces/pull_trace.py` lists the window's
day prefixes in `gwdev`, keeps the spec's senders, fetches bodies only
for the types the spec keeps, and prints the window's alerts about the
tracked subtree as the expected output to copy into the spec. The
forest still comes from the journal. boto3 joins the dependencies.
First trace pulled this way: the alerter's `2026-10-20-oak-silence`.

## 2026-10-22 — retire the window tooling (`2f959fd`, "various experiments")

**Why.** A house runs the branch by `gridworks-scada/scripts/roll.sh`
now (the spruce rehearsal of 2026-10-22 passed each way), so the laptop
tooling that booted a second checkout on a box from a dev env file goes:
`house_window.sh`, its four house wrappers, `window_boot.py` and
`field-window-recipe.md`. `put_layout.sh` keeps only its `dev` mode, the
one seeding of the laptop's config folders nothing else does; a box's
files come from the committed tlayouts JSON through the roll. The dated
window folders and `beta-field-windows/` stay as the record of the
rounds; `spot-check-recipe.md` reads spruce by its line rather than its
window.

## 2026-10-22 — stopgap-mm (`2f959fd`, "various experiments")

**Why.** The stopgap MarketMaker's two runs (OPS-615) as one folder: the
dev rehearsal on the laptop broker and the verifying hour on hw1, which
the design's EDD clause names. The published words are kept as sema
instances and each run has its `gw.experiment.run`; the LTN logs are
excerpts around the receive, the dev LTN's scratch config home, the
broker firehose capture and the one-line maker log are not kept. Oak's
LTN was the hw1 listener, so the stand-in subscriber script is the dev
run's only. The analytics tap listener armed as a second hw1 witness
died on the laptop's connection, twice; the README says so and the
failed logs are not kept.

## 2026-10-22 — admin drive tool, spruce i2c feedback window (`2f959fd`, "various experiments")

**Why, admin_drive.py.** Every admin-driven window so far wrote its own
driver, and the 2026-10-22 one crashed on a node-name import copied from
the 2026-09-07 hp-boss drive (`gwsproto.data_classes.house_0_names`,
which `main` has and `jm/spruce-unlimbo` does not). One top-level tool
sends a step list through the real gwadmin client to a gwa config
entry; its docstring names the `main` imports to swap. Excluded from
pyright with the other scripts that need the scada venv.

**Why, spruce-i2c-feedback-window.** Two 11 minute spruce windows of
`aa3b0709`; the second met five expander 0x21 resets with iso-valve
actuations and saw each repaired within 1.15 s (one at 3.6 s). The
Criticals were unobservable with the upstream link refused. The folder
keeps the run 2 box log, the driver log and the run word; run 1's log
(nothing tested), the broker captures, the persisted events and a grep
of the log were pruned, and the one-off driver went with the tool.

## 2026-10-21 — spruce window, disentangle dev run (`0e2d50b`)

**Why, pyyaml.** `traces/pull_trace.py` reads the trace spec with `yaml`,
which the project did not declare, so `uv run traces/pull_trace.py`
failed on import and pyright warned on every CI run.

**Why, spruce-pump-on-power-window.** An 11 minute spruce window of
`jm/spruce-unlimbo` at `a9acd401` plus the pump-rule fix, to read the
secondary pump follow the heat pump's measured power under admin; the
folder's README has the verdict.

**Why, disentangle-dev-run step 8.** The dev run's one open step, the
dashboard by a person, passed: Cedar by display name, Hardware from the
`layouts` row, Status from the operating status, Address and Contact
dark, the real-time page drawn from the layout with no readings,
Parameters on defaults. The run instance's window and claim now include
it. The runbook gains the one dev wiring the page needed, the gateway
websocket base in the frontend `.env`, since vite proxies only `/api`.
The README records what the step surfaced and does not own: the
real-time page spins for a silent scada, and the dev universe seed names
every node by its alias (the seven TA rows were renamed in the dev
registry and resynced).

## 2026-10-21 — cleaning up experiments, correctly pruning database access and using analyst (`e89dd25`)

**Why, the analyst login.** The pull scripts read `GJK_DB_URL` from
`experiments/.env`, which is the `gw_journalkeeper` login, so read-only
analysis used a service's credentials. They now read `DB_ANALYST_URL`,
the read-only `gw_analyst` login, which reads every journal table the
scripts use. `GJK_DB_URL` stays only where it is journalkeeper's own
setting: the importer runs in `2026-08-25-ops498-load/`, the registry
rig's `run_journal_keeper.py` overrides, and the dev-run runbook's
pointer to the journalkeeper `.env`.

**Why, disentangle-dev-run.** OPS-473 merges on an experiment, not on
the three repos' unit suites. Cedar entered the dev registry and a dev
PII store with scrambled person data; its layout and operating status
went over the dev broker into journalkeeper's projections and out of
web-backend as `gw.house.summary`. PASS, 15 of 15 harness checks plus
the gateway seed and the not-reporting step; the dashboard step is
open. Found that the `jm/spruce-unlimbo` scada sends `layout.lite` 013
and the operating status with `UnixMs`, both ahead of or behind the
snapshots journalkeeper and the summary word use.

The harness speaks sema: the seed gains `gw`, `gridworks.header` 001,
`gw.house.operating.status` 000 and `gw.house.summary` 000 (snapshot
regenerated from sema `dev`), so the envelope, the layout and the status
are built through the classes and every summary is decoded strictly. A
strict decode is the no-person-field check, since the word has none. The
broker URL and the dev API login come from `experiments/.env`, the PII
DSN from `gridworks-pii/.env`. Rerun on the same stack: 15 of 15.

**Also in the commit.** `lg-hydrokit-signatures/`, the scripts and plan
for the LG hydrokit's running, idle and defrost signatures; it has not
run.

## 2026-10-21 — oak starts heating (`e042f46`)

**Why.** The real-time view drew water flowing out of oak's buffer bottom
while the faster distribution pump was returning water into it; the three
screenshots from 10-17 are the evidence, now with a README. The logbook
gains that entry and the 10-18 spruce fan-coil window, which found the fan
coil working and zone 3's thermostat or its wire at fault. The layover
README names the umbrella CLAUDE.md by its current file name.

### star_fit types what it already does

**What:** `star_fit.py` opens the summary sheet as `wb.worksheets[0]`,
types the fit's `a` as shared-or-per-zone (`float | dict[str, float]`),
types the column list that mixes the shared marker with zone names,
narrows by `isinstance` where each shape is used, and drops the two
`type: ignore` comments. The fit and the workbook are unchanged.

**Why:** pyright reported 24 errors on the file (openpyxl types `active`
as possibly absent; the per-zone fit was passed through a `float` field
under a type-ignore), so the repo gate was red for every commit.

### pull_trace decodes each body the way the domain reads it

**What:** `traces/pull_trace.py` reads a required `decode:` line from the
trace spec (`as-sent` or `latest`) and passes the matching auto-upgrade
choice to the snapshot codec; the oak trace spec declares `as-sent`.

**Why:** the puller decoded with the codec's default, which upgrades to
the latest version, while the alerter decodes every body at the version
it was sent. The two readings disagreed on spruce's `report.event/003`,
and the puller's refusals were read as the alerter's. A trace's refusals
only mean something when the puller decodes as the service does, so the
stance is declared in the spec (and later the executor's Words table),
never chosen at the command line.

## 2026-10-17 — Revert `f5cc071`: experiments may ship staging words on main · `63647b5`

**What:** `git revert f5cc071` removes `tests/test_sema_snapshot_published.py`,
the `tests/` folder, the pytest and pyyaml dev additions and the `ci.sh`
line that ran the suite.

**Why:** the published-only rule guards snapshots that ship to a box.
Experiments are where a staging word is exercised before it is published,
so its snapshot is built with `--allow-staged` by design and `main` is
allowed to hold it. The test was written for the wrong repo.

## 2026-10-17 — traces/pull_trace.py: materialise an executor trace from the journal · `ee93c46`

**What:** `traces/pull_trace.py` reads a trace spec from a domain's executor
(`wiki/<domain>/executor/traces/<name>/trace.yaml`: window, senders, which
types keep their bodies, the tracked subtree) and writes the input under
`traces/<domain>/<name>/`: `messages.jsonl`, one message per line ordered by
arrival (`persisted_at`), with bodies only for the named types, each body
decoded through a sema snapshot the script builds from the executor's own
seed copy and, when the snapshot refuses it, the refusal recorded on the
row. Once, it writes `forest.json` beside the spec: the latest journaled
`g.node.forest` before the window, restricted to the subtree and its
ancestors. `.gitignore` keeps the materialised input and the snapshot out.

**Why:** an executor is judged by whether a rebuild, fed a recorded window,
emits what the real service emitted. The wiki holds the spec and the
expected output, which must be in git; the input is hundreds of kB of wire
bodies that the journal already keeps, so it is pulled on demand. Ordering
by arrival rather than by a message's own time is what the first trace
taught: during an LTN stop the scada's reports queue and arrive together
on the return. Decoding through a snapshot built from the seed copy proves
the executor's claim that the seed alone reproduces the vocabulary.

## 2026-10-17 — A test that main ships no staging word (OPS-473) · `f5cc071`

`tests/test_sema_snapshot_published.py` reads the snapshot's own
`definitions/registry.yaml`, where every word and version it ships has a
status, and fails on `main` when one is not published; off `main` it reports
the words and skips. Nothing outside the repo is read, so the test runs the
same on a laptop and on GitHub (where a pull request is judged by its
target branch). A regen with `--allow-staged` is the only way a staging
word enters, and this is the gate that keeps such a snapshot off `main`.
The repo gains its first `tests/` folder with it: pytest and pyyaml join
the dev group and `ci.sh` runs the suite before the emitter check.

## 2026-10-17 — add radiant floor slab · `5f164b8`

spruce-radiant-slab: the two-stage least-squares fit; free float excludes
fan coil calls; no assumed area or depth (OPS-601). **What:** `sheets.py` fits G and C in two stages, each a least-squares
slope through the origin: G over C from the free float (floor fall per
hour against floor minus air), then C from the charge (accumulated heat
in to the zone against the floor's rise plus G over C times the
accumulated floor-minus-air hours), G the product. The Fit sheet shows
both stage tables with the slopes as cell formulas; the Calibration
sheet and the grid-search profile go. The free-float flag, in the sheet
and in stage 1, requires no fan coil calling as well as no heat in and
no slab zone calling, and the charge span refuses a fan coil call. The
Model sheet's per-square-foot translation and every mention of an
assumed slab area or thickness are removed from the workbook, README,
claim and logbook line. Living room: G over C 0.0735 per hour, C 2.59
kWh per °F, G 0.191 kW per °F, RMS 0.42 °F (the joint grid search gave
0.220 and 2.3, RMS 0.45). **Why:** the two stages are the model as
stated: the BTU meter gives the slab's heat content per degree, the
free float gives heat to the room per degree of floor minus air, and
each is a fit a reader can check in cells. A fan coil on the same loop
takes an unknown share of the metered heat, so its calls disqualify a
row. Spruce's slab area and depth are not known, so no number stands
in for them.

Also in this commit: three more `gw.readings` pulls (`no.charge.apr`,
`no.charge.may`, `no.charge.fall`) and `no-charge-spans.md`, every span
of two hours or more with a slab zone not charged; `star-model.md` and
`star_fit.py`, the one-lump star model fitted over all those spans at
once with a solar gain term; `pull_irradiance.py` and
`irradiance-kmemilli18.csv.gz`, the Millinocket personal weather
station's five-minute irradiance as external evidence, gzipped under
the 2 MB cap, the puller's record typed with the note naming the
missing word (no sema word holds a station irradiance series: the
observation word has temperature and wind only and `gw.readings`'
channel projection has no irradiance quantity). A one-second scada
CSV from April that nothing in the folder reads is not committed.

## 2026-10-15 — spruce-radiant-slab: dataset folder, the two-lump slab workbook through sema; snapshot follows data.channel.gt 004 (OPS-601) (`f6c75fd`)

**What:** `spruce-radiant-slab/`, an undated dataset folder on the
template: README with the two-lump floor-and-room model to fit, spruce's
five call circuits by emitter kind, the mixing valve and hot-side meter
as read from the data and confirmed on site, a per-channel table of what
the journal holds for spruce and from when, the fall events and the
hours with a slab zone calling alone; two `gw.readings` pulls (Sep 21 to
25, Oct 6 to 8) gzipped under the cap; `sheets.py` building the model
workbook (inputs, heat in as BTU and kWh, actual against predicted
floor temperature, a Calibration sheet on the Oct 7 night, a Fit sheet)
with the model stated per zone as a conductance G (kW per °F) and a
capacity C (kWh per °F), fitted jointly for the living room over its
charge alone and the free float, the garage set aside; one
`gw.experiment.run`; a logbook line.
`pull_readings.py --display-from` opens a `.json.gz` instance.
The folder speaks sema end to end: `import_layout.py` brings spruce's
`gw.nolan.layout` word into the folder from the tlayouts generator's
output, every nested word upgraded through the codec, and `sheets.py`
reads the slab zones and their floor, air and heat-call channels from
that word and the readings from the `gw.readings` instances through the
snapshot, each channel to natural units by its own word's encoding; the
display CSVs are for browsing only. The seed adds `gw.nolan.layout` and
pins `gw.readings` 000 and 001; the regenerated snapshot follows the
sema registry to `data.channel.gt` 004, and the emitters of four
other folders (pico-power-cycling gap stats, ads-noise and no-cool
jump stats, the pump-speed-sweep readings) re-serialize their committed
instances on the new binding: `gw.readings` 001 and channel words at
004 (OPS-601). **Why:**
the Knife's Edge homes are sized from a rule of thumb (2 BTU/h per sq ft
per °F floor to room); spruce can measure it. The inventory came first
because journaling of most spruce channels starts at different dates
(BTU meter and heat calls from January, room temps from Mar 30, floor
temps in four islands, heat pump from July). The gzip read closes the
gap between the 2 MB rule (instances committed gzipped) and the standard
"From the instance to the display CSV" paragraph, which until now only
worked on an unzipped file. The layout word replaces a hand-kept
channel-name table in `sheets.py`: which zones are slabs and which
channel is each one's floor sensor is the layout's to say, so the fit
fails loudly when the house changes instead of reading a stale column.
The layout comes through the codec because the registry rebound the
staging layout word to `data.channel.gt` 004 on 2026-10-15 and the
generator's own snapshot is still on 003.

## 2026-10-14 — ci.sh: offer_contract.py joins the pyright exclusions (OPS-392) (`0b86961`)

**What:** `offer_contract.py` is added to `PYRIGHT_EXCLUDE` in `ci.sh`.
**Why:** like `window_boot.py` it runs from the scada venv and imports
gwproto, gwsproto and the LTN settings, which the experiments venv does
not have; pyright in this venv cannot resolve them.

## 2026-10-14 — offer_contract.py: an offer as the LTN at any minute; beech Active in the recipe (OPS-392) (`b529626`)

**What:** `offer_contract.py <target>` publishes one `Created`
`slow.contract.heartbeat` to a window scada on the dev broker, as the
LTN the target's layout names, so a refusal or an acceptance is read
within a minute instead of at the top of the hour; it refuses a
non-local broker host. `field-window-recipe.md` moves beech from
Standby to Active in the Houses table and says every house is held out
of dispatch by `OperatorHold` until an LTN runs FLOs.
**Why:** the LTN offers only in the ten seconds after the hour, and the
scada reads its ops file, deed and layout at boot, so cycling the five
refusal reasons took a restart and an hour each. The script is a
forgery of the LTN; the signed TaTradingRights validation is what will
make it impossible, and until then it is dev-broker only.

## 2026-10-14 — pico-power-cycling: reboot-storm run, pico folders regrouped, firmware track record (`b529626`)

**What:** new undated `pico-power-cycling/` folder, with
`2026-08-03-pico-gap-analysis/` and `2026-08-05-pico-link-census/`
moved in as `2026-08-03-gap-analysis/` and `2026-08-05-link-census/`
(links in the logbook, the 07-30 postmortem and the wiki updated); a
folder README; `firmware-track-record.md` (served build md5 matched to
the gridworks-pico commit, the 2026 rollout by box); and the
`2026-10-14-reboot-storm/` run: `pull_reboots.py`, the three per-day
CSVs, the read-only box census as external evidence, README and
logbook line. `README.md` lists the new folder under Layout; `ci.sh`
globs one level deeper so a nested folder's emitter and instances stay
gated, skips the per-run `beta-field-windows` emitter (it takes a run
folder and a code ref) and validates the run folders' instances; the
moved scripts find the repo root two levels up. The gate goes green:
`drive_keep_ratio.py` joins the pyright exclusions (it imports
`gwadmin`), `webhook_receiver.py` overrides `log_message` with the
base signature, `chart.py` narrows its Optionals before arithmetic.
**Why:** the pico-cycler has been power-cycling the Wiznet houses'
buses 100–250 times a day since the fall reflash, and the reboot
questions keep returning on new data, so the pico runs get one home
with the firmware history beside them. The run dates the storm house
by house to the upload of the 2026-09-15 inline-net tank firmware
(`0ca8a2f`) and, from the journal's post times, to its cause: the
scada's missing rule has no margin over the 60 s post period, and the
new firmware sends one sync post in five about a second late. The
fix belongs in the scada (`jm/spruce-unlimbo` already has it as
`PicoLiveness`); the record names the two further `main` defects found
beside it.

## 2026-10-11 — prod-broker-outage-drill: record, runbook, reconnect view (OPS-545, OPS-304, `9535d40`)

**What:** the folder for the planned outage of hw1-1, listeners down
9 min 20 s: README, `runbook.sh` (census, stop, start, collect), the
alerter-store rows, the reduced broker log and the after-connection
lists as evidence, `emit_instances.py` with the four `gw.alert`
transitions and the `gw.experiment.run`, and `views.py` for the alert
and reconnect display CSVs; one logbook line; `.ruff_cache/` ignored.
`tap_listen.py` reformatted (no behavior change), and the README names it as the way to watch
live fleet traffic, with `GWEXP_TAP__URL` in the `.env` list.
**Why:** the prober's broker-down path had only run against the dev
broker; this is its PASS against prod (`BrokerUnreachable` on both
doors 3 min 36 s after the stop, no `NoData`). The reconnect timing is
the finding OPS-304 takes up: the AMQP services were back within 30 s,
while the MQTT fleet waited 46–49 s on paho's default backoff and
returned in lockstep.

## 2026-10-11 — nolan-local-control-windows: record, executor claims, views, capture under the cap (OPS-392, OPS-426, `0517932`)

**What:** the folder for the day's dev-broker windows of scada
`97ea5806`: the 15-minute spruce morning window, the 25-minute spruce
afternoon window and the 20-minute beech window on both pis; README
with one run section each, runbook, the boot logs, broker captures and
persisted events as evidence (the afternoon capture gzipped under the
2 MB cap), `emit_instances.py` and the three `gw.experiment.run`
instances, each claim naming its `local-control.md` section, and
`views.py` for the run and glitch display CSVs; one logbook line.
Also `tap_listen.py`: an exclusive queue on the analytics tap broker's
copy of `ear_tx`, logged in as `gw.analyst`.
**Why:** the first box run of the sema weather path and of proactor
`+jm3`; the first witness of OPS-392's Nolan boot claims and then of
the call cycle (on off-peak with the band wanting charge, off at
BufferFullF, the pump following the heat pump both ways); the first
Standby House0 boot on a box, with the sieg loop at full send. The tap
listener gives a laptop a view of live fleet traffic that cannot publish
anywhere, so watching the fleet never touches the prod broker.

## 2026-10-09 — house_window.sh --cert: the window on the prod broker, on the house's own cert (OPS-392) (`1e5bd72`)

**What:** `on` takes `--cert`: the box boots from `~/envs/cert.env`
instead of `dev.env`, no tunnel is opened and no laptop capture started,
and `--ltn` is refused with it. `window_boot.py`'s docstring names both
env files; the recipe gains "A cert window". **Why:** the first move of
the scada's deployment design is a window whose upstream link logs in by
client cert on the per-process instance id, so FIS records the lease and
the house's events reach the journal through the acked path. The
dev-broker window cannot show that: its isolation is that the env carries
no hw1 creds. Spruce's `cert.env` is box state, recorded in its README.

## 2026-10-08 — beech-missing-store-heat-analysis on the template; field-window-recipe: what a dev window needs for weather (OPS-7) (`41604df`, committed as "update sema snapshot")

**What:** the snapshot seed gains `report.event` 002 and
`heating.forecast` 000 (regenerated), and `chart.py` in
`2026-10-08-beech-missing-store-heat-analysis/` decodes its three
evidence files through the codec at the versions beech sent instead of
indexing dicts. The folder's `README.md`
takes the template's sections (Why, Found, Timeline, Analysis notes),
says in Found that the decisive fact, the RSWT the code tested against,
had to be read from a guessed commit because neither the running code
nor the derived RSWT is in the store, marks OPS-7 Done under Follow-up
work, and gets its logbook line. The dev paragraph of
`field-window-recipe.md` says the scada
provisions its forecast bundle and seasonal template at boot, that the
hw1 facade does not serve the sim location's template, and that a dev
window boots only with both records copied into the config folder by
hand until `put_layout.sh dev` copies them or a weather service runs on
the dev broker. **Why:** the first dev window of the gw.scada.commit
check crashed on exactly this, and nothing said so.

## 2026-10-07 — dist-loop-experiments: the memo's workbook; theory and stored-heat tables in Python and as Excel formulas; AddedGpm (OPS-572, `d42414c`, `f01f584`)

`sheets.py` gains the cold-zone memo as its second document: the
minute trace around the January 26 call, the three bolus tables and
beech's steady bins. The emitter physics paper's two hand-arithmetic
tables (the EN 442 theory return per flow, and the fast steps' excess
as heat stored in the iron) now have a script, `emitter_theory.py`,
that builds each twice: as numbers, and as live formulas over a
`theory-inputs` tab, for a reader who works in Excel and wants to see
the Python beside it. The Python form reproduces the paper's rounded
numbers; a formula table is written to the workbook only, never CSV.
The second commit adds `AddedGpm` to the events table, the flow the
idle zone's valve added during the call, so the memo's 0.95 gpm has a
cell.

## 2026-10-07 — logs and captures over 2 MB gzipped in place; the duplicate maple window log dropped (OPS-572, `6d8cb87`)

Under the 2 MB rule, the ops498-load importer logs, the two
beta-field-windows run captures and three window logs are committed
gzipped (76 MB of tree to about 2 MB, bytes intact; `zcat` reads them
and `emit_instances.py` opens either form). The 2026-09-28 13:02 maple
window log was committed twice; the ecodan folder now points at the
beta-field-windows run's copy. The top README's claim that
beta-field-windows keeps only the last run was stale, since every run
has its folder under `runs/`; the Layout and Conventions text says so
now. History is not rewritten for these: they were pushed long ago.

## 2026-10-07 — sieg-keep-ratio-map: the capture reduced to 1.2 MB, the full one archived; snapshot.spaceheat in the seed (OPS-392, `05cb54a`, `0123b90`)

The broker capture was 4,857 `snapshot.spaceheat`s at 19 KB each and
reached GitHub with the large-file warning. The full file now lives in
the `gwdev` archive bucket under `experiments/<folder>/`, its key and
sha256 in the README; the folder commits `reduce_capture.py` and its
output: non-snapshot lines verbatim, snapshots decoded through the
vendored `snapshot.spaceheat` (added to the seed) and reduced to the
two meters, the protocol's relays and the sieg-loop states, one row
per change. `keep_ratio.py` writes its settled stops as a typed table
to CSV beside the printed text. The commits from `sieg keep ratio
map` to the head were rewritten without the capture and force-pushed;
the hashes in the entries below are the rewritten ones.

## 2026-10-07 — pre-commit refuses a file over 2 MB (OPS-572, `ae806d9`)

A 91 MB broker capture reached GitHub in the sieg-keep-ratio-map
folder and drew the large-file warning. The repo gets
`.pre-commit-config.yaml` with `check-added-large-files` at 2048 KB,
installed per clone with `uvx pre-commit install`, so the commit that
adds such a file is refused at the laptop. The README's evidence
convention now says where larger bytes go: untouched to the immutable
store, with the reduced form the analysis reads committed in the
folder. Files already tracked are not re-checked.

## 2026-10-07 — dist-loop-experiments: one workbook per document; the beech emitter physics mystery first (OPS-572, `b749070`)

`sheets.py` takes a document slug and writes `<document>.xlsx` holding
only the tables that document's text draws on, in place of one
workbook for the whole folder: a reader of one memo gets its evidence
and nothing else. The first entry is `beech-emitter-physics-mystery`:
the January 24 steps, the minute trace under them (09:00 to 12:30 ET,
a new filtered view of the minute grid), beech's steady-hour bins,
beech's idle-zone calls with their recovery, and beech's hourly
records. `csv/` still gets every table. Workbooks stay gitignored in
both repos (`experiments/.gitignore` already had `*.xlsx`;
heating-system-design gets the same line for the copy handed over).

## 2026-10-07 — alerter-broker-down: code under test is the squashed `7e8c646` (OPS-545) (`21b33f6`, committed as "updating alerter-broker-test ... success")

`jm/gw-alert` was squashed after the re-run, so the commit the record
named (`e36f6b8`) no longer exists; README, provenance, `CODE_REF` and
the regenerated run record name `7e8c646` and say it was run as
`e36f6b8`. **Why:** a code ref in an experiment record must be
openable (no phantom references).

## 2026-10-07 — alerter-broker-down: re-run on the store-only tap, PASS (OPS-545, `6945546`)

The witness re-run on `gridworks-alerter` `7e8c646` (the tap a poller
of the store with no broker connection, the actor re-flooring `NoData`
at each reconnect): PASS on all four steps, both pages 36 s after the
stop with the broker down, both closed 14 s after its return, no
`NoData`. The evidence goes in its own folder, `evidence/2026-10-07-pass/`,
beside the morning's FAIL folder; `instances/` is regenerated from the
PASS evidence (the `NoData` pair from the FAIL run leaves, the run
record carries Pass), and `emit_instances.py` names the code under test
in one constant. The README carries both runs and notes the one hold
the run cannot reach (an open `BrokerUnreachable` while the actor still
hears). **Why:** the PASS is what stamps the prober claim in the
executor, and the FAIL record stays as the reason the tap has no broker
connection.

## 2026-10-07 — alerter-broker-down: the prober witness; opsgenie_listing.py shared (OPS-545, `b485d17`)

A new folder, `2026-10-07-alerter-broker-down/`: the runbook stops the
dev broker for four minutes under the alerter, tap, prober and mock
scada, each under a restart loop standing in for systemd, and saves
Opsgenie's listing down, back and final; the emitter writes every
`gw.alert` in the store (the prober's two doors, any `NoData`), the
`gw.opsgenie.alert` words and a 001 run record with the verdict given
on the command line; the 2026-10-07 run is FAIL (the prober passed;
the tap paged late and `NoData` fired on reconnect, both alerter bugs
the design now names). The Opsgenie listing reader moves out of the
alerter-to-opsgenie folder to the top level as `opsgenie_listing.py`,
since two witnesses now read listings. **Why:** the prober is the
design's answer to a broker outage, and the bar before it runs on the
alerts box is a real broker stop with no `NoData` page.

## 2026-10-07 — Snapshot from sema 8a91cc0: the gw.opsgenie words published (OPS-545, `833e060`)

Regen only: the mirrored registry and staging index record the five
Opsgenie words as published; `gw.experiment.verdict` and
`gw.experiment.run` 001 still stage, so the snapshot stays a dev build.
**Why:** the mirror tracks the registry it was cut from.

## 2026-10-07 — alerter-to-opsgenie: the notifier's view and the verdict as words (OPS-545, `e0d38b0`)

The snapshot takes `gw.opsgenie.alert` and `gw.experiment.run` 001
beside 000. The alerter-to-opsgenie folder emits one
`gw.opsgenie.alert` per alert the run touched, read off Opsgenie's
saved listing through the word instead of the `NotifierAlertView`
record that stood in for it, and its run record is a 001 carrying
`Verdict` Pass and the claim it stamps. Every earlier folder's emitter
names `GwExperimentRun000` explicitly, so its committed 000 record
reproduces unchanged; a verdict is not invented for a run that recorded
none. **Why:** the words now exist, and the experiments folder is sema
at every durable boundary.

## 2026-10-07 — tables.py: every analysis table as a workbook tab and a CSV; for dist-loop-experiments (OPS-572, `c975747`)

A shared `tables.py` at the repo top: a typed `Table` (name, title,
columns, rows, source script) whose cells each hold one number or one
string, a CSV writer, and a workbook writer (`openpyxl`, new
dependency) that opens on a Summary tab naming every other tab with
what its rows are, its size and the script behind it. In
`dist-loop-experiments/` each analysis script builds its results as
typed cells and exposes `tables()`; the printed text and markdown are
renderings of the same cells and are unchanged apart from wording.
`records.py` gives the hourly and minute files a `table()`.
`sheets.py` writes `dist-loop-experiments.xlsx` and `csv/` (both
gitignored): the analysis tables, the hourly records per house, and
the minute grid as CSV (as tabs with `--minute-tabs`; the January 24
table reaches the journal DB, `--no-db` skips it). Composite cells
("168 (165–172)", "15.8 / 17.1 / 17.7") become one column each.
Throughout the folder, in code identifiers, the JSON keys of the
hourly and minute files (`SourceF`), the outputs and the README,
"source" replaces "supply" for the water sent to distribution,
matching the `dist-swt` channel; the two cold-zone `gw.experiment.run`
instances regenerate with the new wording, and the README's Found
entry points at `heating-system-design/beech-emitter-physics-mystery.md`,
the renamed memo. **Why:** the heating engineers reading these results
work in spreadsheets, want one number per cell, want the data behind
every table, and use the channel's word for the water going out.

## 2026-10-07 — dist-loop-experiments: the idle loop's cold water as a volume from the return's heat deficit (OPS-572, `3a65980`)

`bolus_recovery.py` sizes the idle loop's cold water from the return's
heat deficit over each call, as a volume at 65 °F, with the median flow
the idle zone's valve adds; the report and the folder README carry the
numbers. **Why:** the cold-zone memo says beech's upstairs loop holds a
lot of water; the data can say how much (about 4 gallons, median 4.4,
quartiles 3.2 to 6.3), and the memo's reader can weigh the window
against another house's loop.

## 2026-10-07 — updates to dist-loop-experiments (OPS-572, `098fc64`)

`bolus_recovery.py` fits the house's steady line (drop against supply
over its steady hours), removes the supply's share from the drop's
excess 10 to 30 minutes after each cold-zone call, and compares the
result with control minutes: steady call, no idle-zone call for 30
minutes before. A second `gw.experiment.run` instance per house with
a minute file carries the verdict, condition `cold.zone.call.recovery`.
The commit also carries `opsgenie_listing.py`, described under the
alerter-broker-down entry. **Why:** 28 of beech's 45 calls never
re-entered the 5% recovery band, and the drop sat more than 3 °F off
its pre-call value in most calls at 15 minutes and beyond. The control
minutes do the same, and with the supply's movement removed the
residual is within ±2 °F; the memo can say the slug leaves nothing
past five minutes.

## 2026-10-07 — dist-loop-experiments: the season's distribution loops as a dataset folder; README to the template, scripts on grid/records/houses, run 001 instances with verdicts (OPS-572, `2b749c3`)

The folder `2026-10-06-mix-or-not/` becomes `dist-loop-experiments/`:
a dataset folder, not a dated run, since the season's loops serve
several claims. `emitter_drop.py` pulls a house's distribution supply,
return and flow for a season through its channel words and reduces
them to hourly records; `pump_speed.py` pulls beech on the minute grid
with the pump channels and zone calls. `steady_drop.py` tables the
drop in steady-circulation hours by supply temperature,
`return_temp.py` and `return_by_heat.py` the return temperature by
supply against circulation fraction and against heat delivered,
`maple_panel_heater.py` maple before and after its panel heater,
`beech_jan24_steps.py` the January 24 pump-speed hand test, and
`bolus_recovery.py` the cold-zone-call events and the drop's recovery.
Shared code sits in `grid.py`, `records.py` and `houses.py`; the
hourly and minute files, the tables, the pull logs and one
`gw.experiment.run` per house and claim are the evidence. **Why:** the
mix-or-not paper's claim that the steady-state drop is about 20 °F
had one day at one house behind it. Over the season it rises with
supply temperature at every house and differs between houses by a
factor of two, and the return runs 12 to 44 °F colder in hours of
little circulation than in steady ones.

## 2026-10-06 — pull_readings.py pulls the 2025–26 season: snapshot with layout.lite 004–012 (OPS-572, `83931d9`)

The snapshot seed asks for `layout.lite` 004 through 013 and the vendored
snapshot is regenerated from it. `pull_readings.py` accepts every one of
those versions: 004–006 carry `synth.channel.gt` computed channels, which
`gw.readings` has no place for, so those layouts yield their data
channels and the pull prints how many synth channels it left out; 007
onward carry `derived.channel.gt` and yield both lists. The regeneration
also picks up the registry's current `gw.alert` and `gw1.actor.class`
014. **Why:** the houses emitted 004 through 012 between October 2025 and
April 2026 and the snapshot held 011 onward, so any pull before late
February 2026 stopped with `Unsupported version` and the mix-or-not
claims had no sema-typed evidence from the heating season.

## 2026-10-06 — put_layout.sh asks before it copies over a target's differing params (OPS-392, `0c88774`)

Where a target's `operational-params.json` exists and differs from the
source, `put_layout.sh` prints the difference and copies only on an
answer of `y`; any other answer leaves the target alone and exits 1.
**Why:** a scada now writes its own params file when a cold house makes
it refuse dispatch, so the file on a box can hold a refusal the tlayouts
source lacks, and a push of the source would clear it unseen.

## 2026-10-04 — put_layout.sh dev seeds the laptop's config folders; a dev window reads them (OPS-392, `3b6f6b2`)

`put_layout.sh dev` copies the scada repo's Nolan sim fixtures into the
laptop's `~/.config/gridworks/` folders under the deployed names
(`hardware-layout.json`, `operational-params.json`, `ta-deed.json`),
sha-checked like a house. `house_window.sh dev on` refuses until that
check passes and hands the LTN the pair from its own folder, where it
used to read path lines out of the scada `.env`. **Why:** a dev scada
found its files through `.env` lines naming the fixtures, which no box
does, and nothing named the deed, so the first sim Nolan run on the dev
broker booted UnValidated with a `no-ta-deed` glitch. Dev now resolves
its files the way a box does.

## 2026-09-30 — alerter-to-alertmanager: the tap witnessed; snapshot from the published alert words (OPS-547, `e8182ff`)

The new folder records the run: the alerter's `gw.alert` through the
tap into a local Alertmanager, Firing paged, Resolved closed, alerter
and tap restarted with the alert open, PASS; evidence, the archived
store, the two alert-word instances and the run record, with the mock
scada reused from the September 15 folder. `src/gwexp/sema` regenerates
from sema `632b58e`: the five alert words leave `indexes/staging.yaml`
as published; no generated class changed. **Why:** the design's handoff
bar for OPS-547, and the snapshot has to say the words are published
before the box run reads instances through it.

## 2026-09-30 — sema snapshot regenerated from jm/operating-status (OPS-392, `9740b6d`)

`src/gwexp/sema` regenerates: `layout.lite` 013 loses `ActuationAuthority`,
`ServiceMode` and `SeasonalStorageMode`, so `gw1.actuation.authority` and
`gw1.service.mode` leave the closure; the regen also carries the sema
changes since the last one (`gw1.actor.class` 014, the pico component
words). No gwexp code read the retired enum. **Why:** the posture facts
ride `gw.house.operating.status` now, and the experiment tooling decodes
`layout.lite` from this snapshot.

## 2026-09-28 — sieg-keep-ratio-map: the map, run in two windows (`4e13c08`)

The 26 stops ran script-driven through the admin path in two maple
windows, 18:23 to 21:07 ET, and the record is written: keep onset 27 to
30 s, half point 38 s, keep complete 54 to 57 s from the send stop; a
stop counted down from the keep end lands 4 s further toward keep than
its count says; the store relay makes no difference; and the flow
meters answer about 1 s behind the water in motion, so the 4 s lag the
morning's traverses implied was that second plus the keep-side offset.
`keep_ratio.py` now reads only StopValve stops with their direction;
`emit_instances.py` writes one run record per window; the protocol's
timing is corrected to five minutes a run from send and seven from
keep. The driver's window-1 log, committed mid-run, is now complete.

## 2026-09-28 — Add sieg-keep-ratio-map experiment for maple (`9e0d91b`)

Two pieces of basic-sieg work in one commit, plus another session's
alerter evidence (`2026-09-15-alerter-no-data/`, recorded by that
session). First, `maple-ecodan-start-in-full-keep` gains finding 6 and
`loop_volume.py`: the nine closed-start chunks of the day's four windows
fit the kept loop at about 0.8 gal of water, with the fitted volume
climbing with temperature, so the model is missing a loss term that the
holds are to calibrate. Second, `2026-09-28-sieg-keep-ratio-map/`, the
experiment that replaces the loop's guessed valve constants with maple's
own: `half_point.py` reads the day's full travels and places keep onset
at about 26 s, keep complete at about 56 s and the keep stop at about
94 s from the send stop, all six half crossings agreeing only with a
4 s answer lag in the flow meters; `drive_keep_ratio.py` sends the
panel's own admin dispatches from a script and times each StopValve
from its MoveTo, so a run's position is set by the log, not by hand;
`keep_ratio.py` reads the settled kept fraction per stop from held
values with an age cap, since a settled flow posts nothing new. The
protocol is 26 stops across the span where the split changes, from
both directions with the store relay alternating, over two windows.

## 2026-09-28 — beta-field-windows keeps every run under `runs/`; a run emits `gw.readings` (`ca6e4ea`)

The basic-sieg change 5 series needs several heat pump starts kept side by
side, so the "only the last run is kept" rule goes: each window is a folder
under `beta-field-windows/runs/` (logs, events, capture, provenance
sidecars, `instances/`), indexed in `runs.md`. `emit_readings.py` folds a
run's `report.event`s into one `gw.readings` instance through the vendored
snapshot, so a run's readings are read from a sema instance and not off
the strip; `emit_instances.py` takes the run folder and the code ref as
arguments instead of scanning the folder top. First run filed: the
2026-09-28 12:41 maple window, one Ecodan start held at full keep and
opened by hand at 120.9 F.

## 2026-09-28 — maple-ecodan-start-in-full-keep: the Ecodan called at full keep (`29369cc`)

A 21-minute admin-driven maple window, its own folder because it tests
one thing: the Ecodan's start with the Siegenthaler loop fully kept and
69 F water at its inlet. The call became power at 3 min 52 s and 1.5 kW
at 6 min, both on the startup-signature medians, so the kept cold loop
does not change the start delay; the kept loop climbed 56 F in 4 min
with 1.5 to 2.6 F of lift; the compressor ran 1 to 2.5 min past relay 6
opening, which is what an HpOff panel beside a 1.9 kW meter means. The
folder carries the window logs, the four persisted reports, the broker
capture, a parsed sieg-view strip and the run record. The 07:15 report
was lost to closing on the laptop clock, 70 s ahead of the box.

## 2026-09-27 — beta-field-windows round five: maple, basic-sieg 4d verified (`29369cc`)

The folder keeps only the last run, so round four's spruce and beech
artifacts go and maple's 11-minute window of 2026-09-27 takes their
place: both window logs, the 16 persisted events, the broker capture,
the subagent's read of them, and a provenance sidecar for each.
`emit_instances.py` learns maple's alias, creates `instances/` when
missing, and names the commits it ran against. The recipe's Houses table
records maple as Active with a window up, and its 110-firmware section
gains the BTU picos' `async.btu.params` refusal, seen at this round
beside the tank picos'.

## 2026-09-25 — house_window: a two-pi window runs on both pis or neither; beech2 joins (`65f0a25`)

The window stopped `gwspaceheat2` on maple2 but not its restart timer, so
on the 16:32 maple window the timer brought production scada2 back at
16:45 beside the branch scada2, and both posted maple2's analog temps to
maple's broker under different encodings. Behind that sat three ways one
pi could run the branch beside the other's production scada: the pis
booted 20 s apart and so ended 20 s apart; a crash on one restored only
that one; and `on` booted the second pi before learning whether the first
had come up. Now the timer is among the second pi's window services, both
pis boot at once, `on` ends the window on both unless both are up, and a
watcher on the laptop ends it on both when it ends on either. It kills
and restores itself, because `pkill` takes the box-side job's wrapper and
its restart with it. Every house but spruce has a second pi, so beech
gets `beech2` in both scripts; beech's window refused until beech2 was
kitted with the branch checkout, `~/experiments`, a window env pointing at
beech's mosquitto (production at beech uses beech2's), and the pair.
`on` waits on the two boots by pid, since a bare `wait` also waits on the
broker capture this shell starts and never returns. `off` counted
`report.event`s with a `grep` whose no-match exit failed the pipeline
under `pipefail`, so a window with no reports ended `off` before it
restored the first pi; the count tolerates none, and `off` restores the
first pi from an EXIT trap whatever fails before it. Witnessed at maple
2026-09-25: a killed scada2 ended both windows within 10 s and both pis
came back on production; a 15-minute window ended both at its bound.

## 2026-09-25 — maple_snap.py: the field-support strip for maple (`aa79501`; the title is the starter-scripts commit's, the diff is house_window on both maple pis)

The maple window's strip showed the analog-temp channels ten times hot:
maple2 posts them by its own layout's encoding (`WaterTempCTimes1000` on
`main`) into a window scada whose layout declares `CelsiusTimes100`, and
the wire carries no unit. The branch cannot run in maple2's normal
checkout between windows (its loader refuses the non-sema production
layout, and `main` cannot load the sema one), so the second pi gets the
first pi's window kit: `~/gridworks-scada-unlimbo`, `~/envs/dev.env` with
only the local link, and the window pair in `scada-experiment/`.
`put_layout.sh maple` puts and byte-checks the pair on both boxes;
`window_boot.py` moves to the repo root (it is what every window boots
through, not the 2026-08-10 rung's own harness) and boots `Scada2App`
under `WINDOW_SCADA2=1` with the same paths-root isolation; `house_window.sh maple on` checks maple2's head,
stops `gwspaceheat2`, boots the branch scada2 there and restores it at
`off` and on exit, with `status` covering it. The field-window recipe's
"Houses" and the spot-check recipe say why both pis move together.

## 2026-09-24 — beta-field-windows: beech's refused params came from pico-cycler reboots

Round four's README and the recipe's "Picos on the 110 firmware" section
said a 110 tank pico posts refused params once a minute. It posts once
per boot (`gridworks-pico` `7a80933` has no retry). The per-minute
refusals at beech came from the pico cycler power-cycling the 5 V bus
about every 65 s over one flatlined pico (`dist2-flow pico_2a7e22`).
Both docs now say so, and the recipe treats a run of cycler reboots as a
finding while a single refusal is not. Why: the wrong cause would have
sent the next round after the firmware rather than the cycler.

---

## 2026-09-24 — house_window: windows save a full-slot report and pull their persisted events

A bounded window is now at least 11 minutes (`on` refuses shorter), so it
crosses two 300 s report boundaries and saves the first full-slot report.
`on` stamps the window's UTC start on the box; `off` pulls every
persisted event stamped since then into `../scratch/<house>-events-<stamp>/`
and prints the `report.event` count, warning when there is none. Round
four's persisted events join the last-run record in
`beta-field-windows/` (`spruce-events/`, `beech-events/`, with
provenance), and its README corrects the boot-to-first-snapshot reading
(9 s, not 80 s: the 80 s compared the box clock with the laptop's). The
recipe says every round reads the reports as well as the snapshots. Why:
with no LTN the upstream link never goes active, so round four's reports
persisted on the boxes and never reached the capture. The 5-minute
windows also closed before the second boundary, so the reporting cadence
the round meant to check went unread.

---

## 2026-09-24 — cleaning up the beta-field-windows

Round four replaces round three in `beta-field-windows/` (two 5-minute
windows on scada `847d9ca9`, spruce and beech, no LTN, no `--debug`);
`emit_instances.py` finds each house's `<house>-window-*.log` in the
folder instead of naming the round's logs by hand. The field-window
recipe's Houses table carries `ServiceMode` and `ActuationAuthority` per
house so beech's Standby is an expected reading, not a finding; the
round reads the gen's ops params against it before `on`. The recipe also
says to check for a capture left running (`on` reuses it), gives the box
pull command and the live log path, notes the UTC ISO event filenames,
and points at the missing-pico method in `starter-scripts`. A section
records that the fleet's picos post `tank.module.params` 110 for several
weeks (spruce excepted), so the per-minute problem events on a House0
window are not a finding. Why: the next session should open the recipe
and run a round without rediscovering any of these.

---

## 2026-09-23 — beta-field-windows: lean non-dated practice folder, last run only; recipe gains On Tap + keep-last-run rule

The dated `2026-09-18-beta-field-windows/` folder becomes the non-dated
`beta-field-windows/`: the field-window test is an ongoing practice, not a
one-shot experiment, and it keeps only the last run — a new window deletes the
prior run's data (git history and the logbook keep what a round taught). The
folder now holds `emit_instances.py`, the last run (round three, 2026-09-19),
and a lean README whose top states the delete rule. `field-window-recipe.md`
gains the keep-only-the-last-run rule and the On Tap list; `README.md` (the
experiments index) records this as the one exception to
one-folder-per-experiment and to the evidence-stays-untouched rule, and the
logbook links repoint to the renamed folder.

## 2026-09-23 — field-window recipe as a top-level doc; spot-check spruce branch exception (`d164646`)

The operational how-to for running a bounded window of the unlimbo scada on a
house — the two window kinds, the two box layouts (production vs the
`scada-experiment` window pair), the `put_layout.sh` byte-identity gate, the
tunnel, and running a round — becomes `field-window-recipe.md` at the repo
root, a sibling to `spot-check-recipe.md`. The two are the live and the
after-the-fact paths for working with the production machines, and a subfolder
README was a poor home for the live one. `spot-check-recipe.md` gains a
"Spruce is special" section: spruce runs production off `actual-spruce` in both
scada and tlayouts — a different branch in both repos than the rest of the
fleet, which the window branches (`jm/spruce-unlimbo`, tlayouts `jm/spruce`)
sit beside.

## 2026-09-23 — refactor beta field windows (`2c185da`)

`spot_check.py` and `spot-check-recipe.md` arrive: a spot-check answers a
quick question about a house straight from the journal DB and leaves
nothing in the repo, which is the line between it and an experiment. The
tool reads `report.event`, because the state machines (sieg control, HP
boss, relays) are not a journaled message type of their own and ride
inside that payload beside the numeric channels; `pull_readings.py` sees
only the numerics. The beta-field-windows README is cut down: "Why" and
"Known" fold into "Systems with beta windows" and "Left to check or figure
out", the round is written as bring up, collect, close, and the resolved
mysteries leave the file for the logbook and git history.

## 2026-09-19 — improving scripts for beta field windows (`c1205b4`)

`house_window.sh` starts `capture_broker.py` at every `on` and refuses to open a
window without one, so a round cannot again end with no broker-side
record; the capture is shared by the open windows and stopped by hand
(`capture off`). `dev` joins spruce and beech as a target: the same
`window_boot.py`, which now takes the scada checkout as an argument, runs
the laptop's checkout on its sim pair, so a round is rehearsed before a
house gives up its plant control. `--debug` sets the scada's log levels
through the process environment (the base level is an integer setting);
`--ltn` runs the LTN on the laptop against the target's own layout pair,
which is where the LTN takes its identity and its peer from, with the ops
params path given explicitly because the LTN's default name for it matches
no generated pair.
The round README's Process steps follow the new usage.

## 2026-09-19 — refactoring the beta-field-windows (`8c6bb10`)

The spruce and beech windows of 2026-09-18 were the first round of
something that recurs: after roughly each spruce-unlimbo spoke the new
scada code runs in a bounded window on one house per layout family. The
folder takes the name of that practice, `2026-09-18-beta-field-windows/`,
so later rounds add to it; the `ExperimentSlug` in its instances and the
logbook line move with it.
Its README becomes a statement of what the rounds have established and
what is still a mystery, rewritten each round, with a temporary Process
section; the per-round narrative stays in git history and the logbook.

Round one of the beta field windows had no broker-side record: a hand-run
`mosquitto_sub` was refused and the window's events were copied off the
boxes afterwards. `capture_broker.py` rides the broker's firehose
(`amq.rabbitmq.trace`, `publish.#`), so one queue sees the scada's MQTT
traffic and every gwbase actor exchange, including exchanges declared after
it started. Before it reports ready it publishes a probe and requires it
back through the firehose, so a capture that says `capturing` is proven to
be recording. Tracing is a per-vhost switch, so a pidfile holds it to one
capture at a time. The broker URL is `GWEXP_RABBIT__URL` in the repo's
`.env`; `pika` joins the dependencies.

## 2026-09-18 — the spruce window names the winter hack alone; correct-house0 windows record (`3013412`)

The winter hack is spruce's one plant-control service beside the scada, so
`house_window.sh` and the `window_boot.py` docstring name it alone. `on`
also opens without the tunnel when the laptop's dev broker is not there:
the tunnel carries the upstream link for observation, commands ride the
box's own mosquitto, and a missing tunnel costs data, not the window.

The same commit holds the record of the first run of the script on both
houses, `2026-09-18-correct-house0-windows/`: the generated layout pairs
booted on spruce and beech, with what each window's log and data showed.

## 2026-09-18 — update scada scripts (`7bf9aa3`)

`spruce_window.sh` stopped the summer hack by name, so with the winter
hack running the plant it would have booted a window scada beside a
controller still enforcing the zone, valve and pump relays, and `off`
would have left the house with no plant controller. Beech had only the
per-rung `beech_window.sh` copies, whose `on` writes that rung's layout
pair over whatever `put_layout.sh` put. `house_window.sh <house>` carries
the window for both houses. `on` refuses unless the box's pair is
byte-identical to the tlayouts gen output and the box's unlimbo checkout
is at the laptop's pushed scada head; it records which of the house's
services were running, stops them, and the box restarts exactly those when
the window scada exits for any reason (the bound, a crash, or `off`), so a
closed laptop does not leave a house without its controller.
`spruce_window.sh` and a top-level `beech_window.sh` call it with their
house.

## 2026-09-18 — put_layout.sh names the previous file only when one was kept (OPS-539, `5c30b84`)

On a box with no window files yet (maple's first put) the script printed
the name of a previous-file copy it had not made. It now reports the copy
the box made, or that there was none.

---

## 2026-09-18 — put_layout.sh: the tlayouts gen output onto a house's experiment-window dir (OPS-539, `216813d`)

The window scada reads its layout and ops params from
`~/.config/gridworks/scada-experiment/` on the box, and those files were
refreshed by hand, so they drifted from `tlayouts/output/<house>/`
without anyone seeing it. `put_layout.sh <house> check` reports whether
the two box files are byte-identical (sha256) to the gen output;
`put_layout.sh <house> <change>` leaves a dated
`<file>.<date>-pre-<change>.json` copy beside each file that differs,
copies the gen output over it and verifies the hash. It refuses while a
window scada is running. Spruce, beech and maple share the one script;
the per-house part is the gen's two output filenames.

---

## 2026-09-10 — pico-state-reported: journalkeeper reads the cycler's per-pico roster on the dev broker (`90336c0`)

New folder. The actual-spruce sim scada (`69d5d6ec`, nolan layout,
simulated) with an LTN peer on the dev broker, and journalkeeper
`3a8bc57` on a fresh local `tsdb_devrung`: `buffer-pico-state` and
`tank1-pico-state` appear from `layout.lite` 012 and carry Alive then
Flatlined in time order, PASS. Harness `mqtt_types.py`, two capture
tallies, and the journal readback with its query. Found on the way:
the journalkeeper makes no `pico-cycler` state channel, so the spoke's
"flatline row before the cycler's own row" has nothing to order
against; the live persistor never prints its dropped counter; the
`jm/spruce-unlimbo` line emits `layout.lite` 013 (staging), which the
journal seed does not carry; the laptop's stale scada event backlog
uploads on link-active and flaps an old-decoder LTN.

**Why:** the spruce pull of the roster line is next, and a report
reaching the journal before it knows the channels only tallies drops.
Seeing the pairing work on the dev broker first is the rung the spoke
asked for.

Also in the folder: the same rows read from the production journal once
spruce ran the line (`spruce-pico-states.txt`, the `psql` one-liner in
the README, and the state changes as a table). They are the roster's
first field use: five tank modules dark together from the router
replacement while the BTU picos stayed alive, read off the journal
alone. The folder was renamed from `pico-state-journal-dev-rung` to
`pico-state-reported` to cover both halves, and the dev rung's laptop
artifacts (captures, harness, decoded instances, readback) were
dropped; the README keeps its findings.

## 2026-09-10 — gw108-ct-testing: cut to run 3 and the explanation; ci.sh green (`b0738bd`)

The folder now holds one run and why it matters. Run 3 at spruce (a
voltage CT on the CT4 connector, nothing on CT1) shows P0 reading 94 %
of the CT's signal with nothing attached; the RevB schematic and copper
say why: the four CT inputs return through one `1V65` node held by
nothing but two 100 kΩ resistors, so the node wobbles at 60 Hz by half
the CT's voltage and any shunted input reads the wobble. The README
walks the circuit step by step, states the fix (10 µF from `1V65` to
ground, shunts on used headers; Joe's CircuitLab reproduction agrees),
and the bench check before spruce is touched. The purpose of the CTs is
on/off detection, so that is the bar. The speed ladder (six
secondary-pump drive levels on one pass through the CT, 2026-09-07)
keeps its own `speed-ladder/` subfolder with a README that embeds the
7.5 V waveform and the ladder figure, both committed PNGs; its
`staircase.py` carries its own level label so `fold.py` can lose the
ladder-level lookup. Removed: the jumper and synth scripts, the other
26 spruce instances and the day's handoff, and `cycle.py` with its tie1
run (that run's one durable fact, that only CT1's header carries a
shunt, is in the README). The pre-prune
folder is kept outside git at `scratch/gw108-ct-testing-before-prune-2026-09-10`.

`ci.sh` is green again: the pyright exclusion list gains the
August–September scripts that import environments this repo lacks
(gwwf, gwbase, gnr, gwadmin, smbus2, paho, sqlalchemy), two real type
errors are fixed (`stub_fis.py`'s log_message signature; `staircase.py`
labelling a missing flow reading instead of dividing None), and the own-version decode of the
ads-noise reader instance is dropped with a note: that file records the
pre-regenesis word, which no snapshot carries any more.

## 2026-09-09 — gw108-ct-testing: folder renamed from adc-waveform-bench; spruce runs 1–7 in a dated subfolder; peek.py --channels (`e5f4f4f`)

The bench folder now carries the question it answers (which gw108 CT
inputs read what) rather than the first tool used. Today's seven
`peek.py` runs at spruce, with the CT arrangement changed between runs,
live in `2026-09-09-spruce-runs/` with a handoff README: three of the
four ADC inputs (P0, P1, P3) carry one signal whichever holds the CT, P2
is independent with a different bias, and the voltage-type CT was the
noise source. `peek.py` takes `--channels` so the own channel per phase
follows the CT placement. The eGauge CT moved to eGauge port 05 for the
secondary pump (tlayouts changelog has that side).

## 2026-09-08 — gw108-relay-stress: one folder per harness, honeysuckle run 3 (bench board clean) (`3942920`)

Third run of the relay-stress harness, on the bench gw108 (honeysuckle,
nothing on the relay contacts): B3 0/100, F3 0/30, A3 0/30 against
35/100 and 17/100 on spruce's two boards. The reset needs what spruce
hangs on the iso relay's contacts, not the board. Honeysuckle got its
first `~/experiments` clone, recorded in its box README.

The three relay-stress runs now share `2026-08-23-gw108-relay-stress/`:
the harness at the top, one dated subfolder per run with its own README,
a hub README with the runs table. The 08-23 and 09-08 spruce folders
moved under it; every path reference (logbook, ci.sh, the pump-speed
sweep and admin-panel READMEs, two wiki files) follows. The 08-23
instances keep their `spruce-relay-stress` ExperimentSlug, as recorded
at emission.

---

## 2026-09-08 — fis-gate-battery: the revocation group (CRL on the rig broker) (`84352c7`)

The replaced-pi case from the mTLS + FIS auth design (OPS-420): a
predecessor pi holds a still-valid cert with the same CN as its
successor, and the gate cannot tell them apart. `certs/gen_certs.sh`
now mints a second same-CN cert for weather and the scada and an empty
CRL; `certs/crl.sh` rewrites the throwaway CA's CRL (revoke by serial,
`--expired` for a one-second `nextUpdate`) into the hash-dir name
Erlang looks up. The rig broker mounts a `crl/` directory and an
`advanced.config`, `rig.py` gains the CRL, effective-`ssl_options`,
`StartedAt` and broker-log levers (local rig only), and `battery.py`
runs five revocation cases after the MQTT leg: the ping-pong on both
transports first, then refusal at the handshake on 5671 and 8883 with
FIS never asked and no restart, the newer cert admitted, the expired
list refusing everyone, a fresh list admitting again. 38/38, storm
100/100. Found on the first run: `advanced.config`'s `ssl_options`
REPLACES the conf file's rather than merging, so the whole TLS block
(material, tightening, `crl_check`, `crl_cache`) lives in
`advanced.config` and `rabbitmq.conf` carries no `ssl_options.*`; the
design's prod set-up sequence is corrected to match.

## 2026-09-07 — adc-waveform-bench: capture harness, fold, and the vendored gw.adc.waveform (`193f126`)

Rung `2026-09-07-adc-waveform-bench/` for the CT measurement chain
(OPS-518). `capture.py` runs on the pi (smbus2, bus 1, ADS1115 at 0x48)
in two modes, single-shot with OS-bit polling and continuous at 860 SPS
with change-detection dedupe, and writes a `gw.adc.waveform` instance
through the vendored class. `fold.py` fits the mains frequency on the
irregular samples by periodogram, folds onto one period and plots the
composite; `synth.py` makes the dry-run instance the fold must recover.
The snapshot seed gains `gw.adc.waveform`; numpy and matplotlib join
the deps for the fold. The regen also caught the snapshot up with sema
since 2026-08-13: the seed still pinned
`i2c.thermistor.reader.component.gt` at 000 and 003, versions the
squash folded into one 000, so the pin becomes the bare latest. That
broke the ads-noise emitter, which decoded its archived reader record
through the pre-squash 000 class: the record is in a wire shape no
current word carries (reference volts and series resistance on the
reader). The emitter now reads it as typed legacy evidence
(`LegacyThermistorReader`, with the note naming what retires it) and
its instances re-emit byte-stable. `fold.py` gains `--show` for the
interactive matplotlib window. Run 1 is honeysuckle with no CT installed, so
the expected picture is bias noise: it validates the sampling path and
the fold before a CT exists on spruce.

## 2026-09-06 — fis staging box: dropped (`2b2d189`)

The staging-box reproducer's timeline records the teardown: server,
primary IP and firewall deleted on Hetzner, the Route 53 record removed,
the cert-inventory rows retired. **Why:** the box existed for the gate
rehearsal, and the battery's green remote run closed that; the recipe
rebuilds it in a quarter hour if prod's cutover needs a twin again.

## 2026-09-06 — fis gate battery: remote run green against hw1-2 (`7b00342`)

`2026-09-05-fis-gate-battery/` grows a second rig. The battery and the
storm take their rig from the environment (`rig.py`): local is the
harness broker on this machine with a FIS process the battery owns, as
before; remote is a broker box with FIS under systemd, reached over ssh.
`remote.env` names the box (`hw1-2.electricity.works`, `hw1__2`, the
`hw1` identities); `setup-remote.sh` mints the identities' principal
rows on the box with the registry's ids and cuts their client certs on
certbot against the real CA (fetched, then removed from certbot);
`run-remote.sh` runs both scripts against the box. On the remote rig
FIS starts and stops through `systemctl` over ssh, the
management-API-down leg runs an ad-hoc `fis api` with a wrong management
password (launched with `setsid -f`: a trailing `&` left a subshell
holding the ssh session open), the broker's connection list comes from
`rabbitmqctl` in the box's container, the FIS database and `/ping` ride
an ssh tunnel, and the run's FIS log is the journal for a window opened
on the box's clock (this laptop runs 69 s ahead of the box). The README
carries the remote rig, its runbook, the findings and the timeline; the
green run's case log and storm summary sit beside it
(`battery-2026-09-06-hw1-2.log`, `storm-2026-09-06-hw1-2.json`); the
staging-box reproducer's timeline records step 9 done.
**Why:** the stand-up-fis design's verification is the battery green
against the staging box, not against a laptop broker: a real CA, real
TLS to a real host, FIS as the box runs it.

## 2026-09-06 — fis gate, and spruce pump speed sweep (`67323d7`)

The fis half (the spruce half is the pump-speed sweep session's): the
battery's second rig landed mid-flight, before the two harness fixes
and the record in `7b00342` above.

## 2026-08-23 — re-run spruce store charge valve experiment (`fb604d8`)

`2026-08-16-spruce-store-charge-valve/` re-dated to
`2026-08-23-spruce-store-charge-valve/` (the 08-16 runs were void — relay
not wired to the valve; artifacts in git history). New
`charge_valve_polarity.py`: legs D/E (iso closed + pump on, charge
de-energized / energized), witnesses independent of meter placement
(secondary temps + store-hot-pipe + tank1), dead-head guard ends a leg at
60 s of fresh zero flow, POR check with re-assert after every write;
results + log + `gw.experiment.run` + `gw.readings` pull.
The commit also carries the soak protocol (George's actuator timing:
slow to open, may not open against dead-head pressure) and the soak run:
charge energized 12 min with iso open and the pump circulating, then iso
closed — flow to 0 in ~90 s, store branch untouched.
**Why:** the day's charge_store runs showed the believed charge posture
fully stagnant; these runs killed the polarity AND timing/pressure
hypotheses — no condition moves water through the store, so the break is
physical (wiring/actuator/return path), on-site next.

## 2026-08-23 — spruce gw108 i2c relay stress tests (`1d5b816`)

New `2026-08-23-spruce-relay-stress/`: `relay_stress.py` (named runs
`--run <label>`, per-run log + typed results in `/home/pi/relay-stress-runs/`,
posture knobs for the non-toggled coils, i2c retries through a brownout),
`emit_instances.py` (`gw.experiment.run` per run), runs A–F with logs +
results, a `gw.readings` pull over the morning window, README with
the result table and a one-command-per-box reproduction. Logbook entry;
08-16 charge-valve folder + logbook marked superseded by the 08-20 on-site
result; `ci.sh` excludes the three pi-only spruce harnesses.
**Why:** the 08-20 observation that rapid iso toggling brings the OPS-452
reset. Found: energizing the iso relay with < 2 other 0x21 coils on resets
the chip (66 % per energize with none; 2/15 with one; 0 with two+); the
pump relay never trips it; spacing is irrelevant; the hack's start order
(clear all, iso first) is why it resets at start. Hardware evidence for
Joe plus a software ordering rule. The morning's exploratory sweep was
not kept (its charge-valve reading was a confound). The commit also
carries the 08-16 charge-valve folder's driver + `gw.readings` pull from
the earlier unsquashed commit.

## 2026-08-11 — README: name .env as the journal-DB access point (`d1f2413`)

**What:** Layout section gains a `.env` bullet (`GJK_DB_URL`, gitignored).

**Why:** journal-DB access for sessions and analysis scripts was
discoverable only in `pull_readings.py`'s docstring. The README now names
it, base-CLAUDE.md's "Journal DB first" maxim points here, and the
credential is gone from the Claude settings env block (single location).

## 2026-08-11 — ads-declared-rate spruce window: PASS + window harness (`45d50c4`)

**What:** the spruce rung of ads-declared-rate ran and passed: the
unlimbo scada booted on the real spruce thermistors (services stopped
for the window), zero i2c errors, zero readback mismatches, all four
zones publishing real temperatures; noise floors in the 8 SPS band
(zone4/garage modestly above). New in the folder: `window_boot.py`
(bounded real-hardware boot via the base `make_app_for_cli` — the
universe guardrail's designed test-boot exemption), `capture_window.py`
(laptop-side raw broker capture), `emit_window_instances.py` + the
run's instances, the boot log, capture, and archived persister events.

**Why:** the pre-promote EDD gate for the hardware-word closure needed
the declared-rate claim shown on the deployment silicon, not just the
bench. Two window catches recorded in the README: the unlimbo
LocalControl ScadaBlind path crashes on the Nolan layout (hard-coded
House0 store-pump-failsafe node), and the experiment env shared the
deployed scada's event persister (events archived here, removed from
the box before service restart; future windows set their own paths
name).

## 2026-08-10 — hp snafu and pico blackout postmortem (`e52e6eb`)

**What:** one squashed commit for the whole incident investigation:
`2026-08-10-hp-snafu-and-pico-blackout-postmortem/` — evidence and
reproducers for the spruce evening incident (the Samsung ignored a
physically-verified 20:00 cool call; the GridWorks wifi went off the
air at 17:04, stranding all six picos as zombies). Contents: three
`gw.readings` pulls (pico.blackout channels, hp.norun evening,
hp.baseline healthy week), 12 glitch instances decoded through the
vendored `glitch` word, frozen pi-side external evidence (journald
excerpts + wifi state), `archive_glitches.py`, `hp_power_analysis.py`,
`collect_pi_evidence.sh`, and a README that leads with the heat pump —
opening on the note that the two events are probably not related
through gw108 board issues — and closes with NEXT STEPS for the
OPS-492 field visit. The ads-declared-rate README + bench logs ride
along (interleaved in the squashed range).

**Why:** the live diagnosis ran as ad-hoc SQL and ssh probes; the
folder re-collects the evidence sema-first so the verdicts rest on
re-pullable, validated data. Wifi verdict: the router stopped
broadcasting the GridWorks SSID (the pi's own wlan0 lost it at
17:04:29, `ssid-not-found`) — the zombies are network-side, not pico
or 5 VDC. Heat-pump verdict (open, OPS-492): the witnessed 15:02/15:09
contact test proves the whole hack → 0x21 → RIB → B21 chain and 2091=1
authority, yet the unit stood down at ~16:00:00 with the contact still
closed and ignored the 20:00 call — the heat pump in one of two ways
(run-state fault, the 07-29 pattern; or half-applied settings) or the
post-pin wiring; the README's NEXT STEPS discriminate. NEXT STEPS-last
diverges from the README template at Jessica's request.

## 2026-08-10 — Semafy experiments (`6b2cc35`)

**What:** the whole repo becomes sema-typed — vocabulary, tooling, and
every folder — squashed from the day's clusters into one commit. Also
carries the gap-analysis README's "wifi-herd reduction" section: the
fancoil, pipes1, and floor1 picos disconnected (and de-layouted in
the 08-10 13:45 ET deploy) to see whether fewer wifi picos — same
router — changes the secondary-BTU pico's residual gap rate; the
de-layout was verified against the live layout emission, so the
zombie-shake confound Finding 1 documents is absent.

*Vocabulary + snapshot:* experiment data rides instances of the
staging vocabulary (`gw.experiment.run`, `gw.channel.gap.stats`,
`gw.channel.jump.stats`, `gw.channel.noise.stats`, `gw.readings`)
through the vendored `gwexp` snapshot; `gw.channel.gap.stats` coined
at sema `208cf81` (the jump-stats sibling thresholding on silence);
`glitch`/000 + its `log.level` enum vendored so journal glitch
payloads decode through the word (all 471 fleet payloads in the smoke
window validate), and the reader component rides
`i2c.thermistor.reader.component.gt/000`.

*Shared tooling:* `pull_readings.py` (archive → `gw.readings` instance
→ display CSV; `--condition` filename field; stage 1 reads layout.lite
from the journal DB — byte-identical re-pulls verified, boto3 dropped;
store policy: DB first, eventstore by hand), `naming.py` (bijection +
dash-grammar filenames; validators return the format types),
`unit_encodings.py`, `stats_display.py`. `ci.sh` covers new work by
default: pyright over every repo script (find + commented deny-list
for environment-bound and archived scripts), emitters via the
`*/emit_instances.py` glob reproducing committed instances
byte-for-byte, `sema validate` over every instance.

*Folders:* `ads-noise` + `spruce-no-cool-postmortem` fully sema-typed
(the pilot). `pico-gap-analysis`: the semafied floor2-removal
before/after — two condition-tagged pulls, 43 `gw.channel.gap.stats`
instances per window, verdict in README + logbook (spruce 104 →
17 gaps/day; the zombie-shake feedback loop CONFIRMED); all four
scripts under the sema-gravity maxim (NamedTuple records, property
formats on aliases / channel names / mapping keys / timestamps,
LiteralString-clean parameterized SQL). `pico-link-census`: typed
records, ssh failures no longer read as zero neighbors (`mac.address`
vendoring deferred to next regen). `pico-rejoin`: moves to the new
`future/<slug>/` convention — queued experiments sit undated until
first run. `registry-projection-rig`: forest broadcast decoded through
gnr's snapshot. June four: the `sim-time-experiment/` local workspace
ported in — harnesses + run evidence verbatim as archived records
(June-era APIs, deny-listed), paying the reproducer debt the
migration README owed; the workspace is now redundant.

**Why:** the database is storage, not truth — meaning lives in the
words, so units, channel identity, hardware facts, and message
payloads are read from sema instances, never from DB columns,
filename conventions, or hand-kept copies. Committed data is sema
instances + verbatim evidence only; the CI gate covers new work by
default instead of by remembering.
