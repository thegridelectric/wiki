# Changelog

A reverse-chronological log of WHY we made each commit **in the
`gridworks-journalkeeper` code repo**. The matching git commit (in
`gridworks-journalkeeper`) holds the WHAT (the diff). Each entry's
date and one-line title mirror the corresponding code-repo commit.

This changelog does NOT track wiki edits — those live in the wiki
repo's git history.

Newest at the top.

## 2026-12-07 — Every branch publishes its image tag, each platform on its own runner (`829e721`, squash of jm/docker-hygiene, PR #217, OPS-760)

**Why:** `image.yml` built from `main` alone, so an experiment on the
simulated stack could not pin unmerged code, and it built both platforms
in one job, arm64 under QEMU emulation and without a layer cache. Every
push on any branch now publishes `ghcr.io/thegridelectric/gjk:<YYYYMMDD>__<short sha>`
and `latest` moves only when the commit is main's tip at merge time; each
platform builds natively on its own runner, caches layers in the Actions
cache, and the two digests merge into one manifest list under the tag.
The pattern and its review are OPS-760.

## 2026-12-03 — The journal publishes to GHCR as gjk (`1b1895d`, squash of jm/ghcr-image, PR #216, OPS-741)

The repo gains a `Dockerfile`, a `.dockerignore` and `image.yml`, so the
journal keeper ships as an image its own repo builds: on each push to
`main` that changes the code, the lock or the image files, for
linux/amd64 and linux/arm64, pushed to `ghcr.io/thegridelectric/gjk` as
`<YYYYMMDD>__<short sha>` and `latest`, with the full sha in
`org.opencontainers.image.revision`. The image holds the gjk package with
its locked dependencies and runs `run_journal_keeper.py`, the same entry
the systemd unit runs; every setting is a `GJK_` variable and no `.env`
is inside. The recipe is the sim pod's `journal.Dockerfile` moved home;
the pod keeps building from source until every image exists and all its
pins move at once.

## 2026-12-03 — The journal reads layout.lite 015 (`4c22541`, merged `5eb7f10`, PR #215, OPS-729)

The seed adds `layout.lite` 015, the version a scada sends once its
layout states `residential.tou.tariff`, and the snapshot regenerates at
sema `53cc1c3`. The persistor gains `persist_v015`; 014 keeps its own
class in the modern, derived-era and declared-machines layout unions, as
every earlier version does. The journal deploys before any house sends
015, since it holds published words only and would drop the row every
other reader is served from.

## 2026-11-24 — The journal reads flo.params 005 (`0422756`, jm/flo-params-005, PR 214)

**Why:** the LTNs send `flo.params` 005 since the lift COP model was promoted (sema `df68501`), and the journal drops a message whose version its snapshot lacks. The regen takes 005 as the latest `FloParams` and keeps 004 under `old_versions`; nothing else changes, since `flo.params` is persisted as a message payload.

## 2026-11-24 — flo.params 004 is published (`be3fa20`, jm/snapshot-staging-policy, OPS-702)

**Why:** the snapshot takes `flo.params` 004 and `flo.recommendation` 003 as published, and `ci.sh` passes `--deploy-branch main` to the shipped check, so a pull request into main fails while the snapshot holds any staging word.

## 2026-11-23 — The seed states the snapshot's staging policy; ci.sh checks the vendored snapshot against it (`4634a47`, jm/snapshot-staging-policy, OPS-702)

**Why.** Whether the snapshot could hold staging words was an
`ALLOW_STAGED=1` on the regen command, and a bare regen passed over the
staging versions in silence: the committed snapshot lacked `flo.params` 004
and its three companions after they were published, and said nothing
(OPS-702). The seed now states the policy, no `staging` block, so the
snapshot is published-only, with `package_name` and `vendor_dir`; the script
is one `sema snapshot regen`. The snapshot ships its own `check_staging.py`,
which `ci.sh` runs under `python -P` between pyright and pytest, and the
hand-written main-only test goes. The regen from sema `ac40b4b` brings in
`flo.params` 004, `flo.recommendation` 003, `flo.tuning.bruce` 003 and
`flo.path.penalties.bruce` 002, all published, and reports the two staging
versions it passes over, `latest.price` 002 and `gw.channel.kind` 001.

## 2026-11-20 — The journal reads the Experimental tuning versions (`7cb7be3`, jm/flo-tuning-experimental, OPS-696)

**Why.** `flo.tuning.bruce` 003 and `flo.path.penalties.bruce` 002 move the two unmet-load knobs and their penalty series into an open `Experimental` dict, so a knob under tuning changes bruce and nothing else (OPS-696). The words that nest them follow: `flo.params` 004, `flo.rerun.request` 002, `flo.recommendation` 003, `gw.operational.params` 000 repointed in place. All five are staging in sema (`c8cc461`), so the snapshot is a dev-only staged one until they promote. The seed says every version of each flo word, so the
regen alone makes the journal read the new versions beside the old; readers
deploy first, per the OPS-693 order.

## 2026-11-18 — Add unmet load penalty and udpate impacted types (`6db49d0`, #211, OPS-693)

**Why.** The snapshot is regenerated so the journal reads the versions the
fleet started sending on 2026-11-18: `flo.tuning.bruce` 002 with the two
unmet-load knobs, `flo.path.penalties.bruce` 001 with its series,
`flo.recommendation` 002 and `flo.params` 003. The seed already says every
version of each flo word; until this regen a 003 request or a 002
recommendation decoded degraded and was not persisted.

## 2026-11-16 — The journal hears gw.weather.archive.cmd; gwbase 0.7.3 and logs in local time (`5501699`, PR #210 `eb3313e`, OPS-603)

**Why.** The journal keeps every minting act, and the archive command
is the one that fills a station's past, so the snapshot takes
`gw.weather.archive.cmd` 000 (sema `3211ec2`), keyed on its CreatedMs
beside its ack or nack. gwbase moves to 0.7.3 so the log timestamps
are written in the service's zone with the offset kept
(`GJK_LOG_TZ=America/New_York`).

## 2026-11-15 — The channel record broadcast creates its reading channel (`fa1c0bd`, jm/weather-channel-row, OPS-603)

**Why.** The observed-series reading channel was created only when a
forecast bundle embedding the channel arrived, so a station minted for
an archive replay, which has channels and observations but no bundle,
had its observations journaled as messages and dropped as readings
(the d1 replay of October 2024: 744 messages, 0 readings). The
`gw.weather.channel.gt` broadcast now takes a custom persistor that
ensures the row, keyed on the record's own Id as the bundle already
was; the bundle path ensures the same rows through the same function,
so order of arrival does not matter. The record leaves the id-field
table since the persistor owns it.

## 2026-11-14 — The journal hears gw.price.forecast and layout.lite 014 (`f1f9935`, squash of jm/price-forecast-word, OPS-666)

**Why.** The visualizer draws the forecast a house's FLO used by the
`PriceForecastId` in its `flo.params`, so the journal keeps every
`gw.price.forecast` the price service publishes, keyed on the
forecast's own id and clock. `layout.lite` 014 states the house's
tariff; the journalkeeper decodes it as it does 013, with the layout
row and no derived operating status. The family of layouts that
declare their machines (013 on) has one name in `pseudo_channels.py`,
so the next version joins it in one place. The snapshot also takes
`flo.params` 002 and `latest.price` 001 as the words moved. The words
are published (sema `bba18bc`), so the snapshot is built without
`--allow-staged`, the `staging.yaml` index goes and the regen script
drops the flag: a seed that reaches a staging word fails the regen
rather than shipping a dev-only snapshot to `hw1`.

A gap left: the persistor keys a word's created time and id by type
name, so a `latest.price` 001, which has both, would still be journaled
on receipt time as 000 is. No MarketMaker sends 001 yet; the keying
moves to the version when one does.

## 2026-11-10 — Merge pull request #208 from thegridelectric/jm/flo-plot-words (`c53f1f9`, main, OPS-665)

The flo plot words reach `main`. The branch had forked before
`slow.contract.rejection` and `new.command.tree` 002 and 003 joined the
seed, so the merge conflicted on three generated snapshot files; the
hand-kept seed request merged on its own, and the snapshot was
regenerated from it against sema `58a55b4`, so one snapshot now has
both sides' words. `ci.sh` green, 122 tests. Deployed to the gjk box the
same day; the journal reads the new words before any publisher emits
them.

## 2026-11-09 — The journal hears flo.recommendation 001 and flo.previous.run (`0489a50`, jm/flo-plot-words, OPS-665)

Snapshot at sema `58a55b4`, the published flo plot words, built with the
regen script's default (published-only): `flo.recommendation` at 000 and
001, `flo.previous.run` 000 added to the seed, and `flo.tank.store.path`
and `flo.path.penalties.bruce` through the closure, each with the fields
the dashboard draws (`EmptyStoreWh`, `FullStoreWh`,
`TerminalCostEmptyStoreUsd`, `PathCostUsd`). The journal persists the new
words through the default persistor, keyed on their `CreatedMs`; the
persistor decodes a recommendation before it writes the row, so it
journals recommendations from a bruce that fills the fields. ruff clean,
pytest 122 passed.

## 2026-11-04 — pyright joins the gate (`d101deb`, PR #207 `79fb592`)

**Why.** The README named mypy as the repo's type check while no gate ran
it, and it reported 144 strict errors, mostly annotation chores plus
eleven inside the generated sema snapshot that only sema's generator can
fix. The fleet's other `ci.sh` files run pyright with the snapshot
excluded, so this repo follows them: on the hand-written code pyright
found thirteen real defects, every one a narrowing or a version union
the code had outgrown.

**What.** `[tool.pyright]` checks `src` and excludes `src/gjk/sema`;
`ci.sh` gains the step; mypy leaves the dev extras and the README. The
fixes: the channel row builders accept every data and derived channel
version the layouts reference; the forest bootstrap and layout rebuild
narrow their codec decodes; the node upsert takes both GNodeGt versions;
Settings uses `SettingsConfigDict`; two Optional accesses assert first;
the custom-persistor branch tests the persistor, not just its method;
`live_only_db_operations` accepts any return so a projection may report
whether it wrote. One ignore stays, on `deactivated_date = None`, until
gw_data types the nullable column as Optional. Tests are outside the
check for now: pyright reports 125 errors there, a cluster of its own.

## 2026-11-04 — ci.sh is the one gate (`b8f6628`)

**Why.** The repo had three definitions of "passes": the workflow ran
pytest alone, the README told a developer to run ruff, mypy and pytest by
hand, and pre-commit added the format check. Nothing that gated ran the
format check, so main had merged with it red. The workflow also started a
RabbitMQ service from the 2023 initial commit that no test reads: the
suite's fixtures start their own broker through testcontainers. Sema set
the pattern this follows: the script owns the steps, the workflow owns
the runner and calls the script.

**What.** `ci.sh` runs the locked sync, ruff check, ruff format check and
the tests; the workflow is checkout, uv and `./ci.sh`. The unused broker
service and its `.ci/` config go, one test file gets formatted, and the
README's two check sections point at the script. mypy stays out of the
gate until its 144 strict errors are fixed in their own cluster.

## 2026-11-03 — Add slow.contract.rejection and new.command.tree v002/v003 (`e5486b6`)

**Why.** The gjk log shows hourly "degraded SEMA type new.command.tree
(v003) … not persisting" from oak, after elm and beech sent it from
2026-10-28: both 002 and 003 are published in the registry while the
snapshot stopped at 001, so the fleet's command trees have gone
unjournaled for a week. slow.contract.rejection is on the wire from every
deployed scada and is published as of today; the journal keeps the
refusals too.

**What.** The seed lists new.command.tree 000 through 003 and adds
slow.contract.rejection; the snapshot regenerates from the sema commit
that published the word. The persistor's created-time table names the
word's MessageCreatedMs so its row takes the sender's clock.

## 2026-11-01 — The importer reads a bare-word eventstore object (`a7127b6`, PR #205 `76c9594`, OPS-622)

**Why:** the importer took every eventstore object for a scada's
MQTT-era envelope and read its Payload, and the ear stores a gwbase
message as the word itself, so a dry run over the weather service's
forecasts rejected all 1021 objects with a missing key. `word_of` reads
the word out of either shape; the dry run then decodes 999 at 001 and 3
at 002 and counts the 19 at the retired 000. The test feeds one object
of each shape through a dry run.

## 2026-11-01 — A forecast row is keyed by its bundle, then by its ForecastUid (`96fc6bd`, PR #204 `01083e4`, OPS-622)

**Why:** the weather service sends its bundles in one emission slot, from
one alias at one MessageCreatedMs, and `gw.weather.forecast` 001 has no
id of its own, so the journal keyed each row on sender, type and created
time and kept one bundle per hour (bobcat) while the rows for raccoon
and moose, the bundle every scada reads, were dropped as duplicates. A
`GwWeatherForecastPersistor` now owns the word: a 001 row's id is the
uuid5 of sender, type, bundle name and created time
(`default_message_id` takes the bundle as its `subject`), so the three
bundles are three rows from the next emission, and a replay of the
persistent store fills the fortnight the journal missed; a 002 row's id
is the ForecastUid the service mints before the send, so a replay dedupes
on the service's own identity. The snapshot vendors both versions. The
bobcat 001 rows already journaled stay under their old ids, so a replay
of that window adds a second bobcat row per hour under the new id.

## 2026-10-25 — the row's kind from gw.channel.kind; observed weather readings (`b888a2c`, PR #203 `0557703`, OPS-542)

**Why:** `channel_type` held three TypeNames and one marker, `gjk.pseudo`,
that covered four different things, so a reader told a state row by
exclusion and a heat-call row by substring. Every writer now sets the
column from the vendored `gw.channel.kind`: DataChannel and DerivedChannel
in the resolver, StateMachine, HeatCallSynth, WeatherForecast, FloParams
and WeatherObserved on the pseudo channels, which each say their kind.
The snapshot vendors the staging enum (`ALLOW_STAGED=1` on the regen
script; a dev-only snapshot until the laptop EDD run promotes the word).
The bundle persistor writes `channel_id` from the record's Id on observed
rows, and a new `WeatherObservationPersistor` writes a
`gw.weather.observation`'s values to those rows at ObservationTime,
resolving each reading's channel name through the journaled record;
interpolated observations write none. The rows already in the journal are
renamed by the hand-run script in gridworks-data
(`src/gw_data/db/scripts/misc/channel_type_to_kind.sql`), tried on
`tsdb_tap` first.
The snapshot vendors the word as published (sema `7b9fe15`), after the
branch ran as production code against the renamed `tsdb_tap` on the tap
broker; the regen script's unstaged path, which failed under macOS bash
3.2 on an empty argument array, is fixed in the same commit. Deployed
2026-10-25 17:28 ET in one window with the rename on production.

## 2026-10-25 — synth-era rows take the derived channel type (`jm/synth-rows-as-derived` fbc61fd, OPS-542)

**Why:** a synth channel is a derived channel declared by a layout.lite
before 007, where the list is of `synth.channel.gt`; from 007 it is of
`derived.channel.gt`. `gw.channel.kind` has one value, DerivedChannel,
for both, and the `channel_type` column follows: `synth_channel_row`
writes the derived TypeName, so a re-run of the S3 port files
`required-energy` and `usable-energy` under the same type as every later
layout and `same_definition` keeps one lineage per name. The journal's
existing synth rows are renamed by gridworks-data migration
`a9e2c4d6f8b1`, which runs before this code sees the database.

## 2026-10-24 — check channel ids (`jm/channel-id-check` 131b454, merged 46dedd5, OPS-542)

Every report checks its rows' `channel_id` against the layout in force;
a drift is a daily Warning glitch.

**What:** `channel_resolver.resolve` returns a `Resolution`: the row each
name goes to and the channel Id the layout in force declares for it. The
report persistor compares the row's `channel_id` to that Id for every
channel of every report (a pseudo row holds none), tallies a disagreement
by (asset, channel, declared Id, row Id) in `channel_id_mismatches`, and on
a live report journals one `glitch` (Warning, node `channel-resolver`)
per key per UTC day under the journalkeeper's own alias, its details
naming both Ids and the readings tallied since the process started. The
S3 importer's run summary lists the tally. The layout in force is the
newest `layout.lite` message from the scada at or before the report; the
`layouts` row is read as a cache and a row that names another message is
logged once. The resolver remembers the newest layout per scada, so a
later report only looks for a layout between the two times.
`ReportEventPersistor` takes the service alias. The integration test
`tests/test_channel_id_check.py` drifts a row by hand and asserts the
tally, one glitch a day, and none on back-fill.

**Why:** the resolver routes a report's names through the layout in force
to a (name, definition) row, and `channel_id` on that row is written by the
layout sync; nothing checked that the two agreed. A row whose Id drifts
from its layout is a bookkeeping fault that would otherwise show up only
in the csv endpoint's lineage. Journaled as a glitch, it reaches the
alerter's reports. The projection-first lookup resolved a live report
through a stale `layouts` row whenever the live path had missed the
layout and the back-fill brought it.

## 2026-10-23 — Reading channels keyed by name and definition; channel_id written from the layout (`jm/channel-id-column`, OPS-618)

**Why:** with `reading_channels.channel_id` (gw_data 0.8.0) the row's
primary key is a surrogate and the layout's Id is a column, so the sync no
longer derives a uuid5 for an Id another name holds: a declared channel is
the row of its name and definition in any era, reactivated when retired,
new when absent, and `channel_id` is written from the layout on every
sync, so a rename's rows share it. The resolver routes a report's name
through the layout in force to a definition and the era rule picks among
that definition's rows; a report with no layout in force (before the first
journaled layout from its scada) takes the era rule by name. The toggle
experiment adds a rename under the Celsius Id and asserts the third row's
`channel_id`.

## 2026-10-23 — Reading channels keyed by the layout's channel Id; state channels track the enum version (`jm/channel-identity-v013`, OPS-618)

**What:** a `reading_channels` row's `id` is the channel's Id in the layout
(`channel_resolver.declared_rows`), and a pseudo channel's the uuid5 of its
definition (`pseudo_channel_id`); a layout that names an Id a retired row
holds reactivates it and retires the other active row of the name, so a
house moving between 012 and 013 layouts reuses two rows per changed
channel instead of minting one per flip. An Id a row of another definition
already holds (history: renames, synth channels become derived, a unit
change) keys the later definition by the uuid5 of Id and definition
(`row_id_for`). Readings resolve through the layout in force at the
report's time (the `layouts` row for a live report, the newest layout
message before it on back-fill), with the era rule as the fallback for
rows minted before this change; the rekey that retires the fallback is a
later step of OPS-618. State-machine channels take the enum version a 013
layout declares as `unit`, values index that version's list, a declared
version the snapshot lacks gets no channel and a tally
(`unvendored_machines`), and a state outside the enum is refused and
tallied (`refused_states`) in place of the sha256 fallback.

**Why:** the fleet is about to move between pre-013 and 013 layouts, where
`hp-lwt` and its kin change telemetry under the same name and every state
machine arrives with an enum and version; a channel whose telemetry or
enum version changes is a different channel, and the identity has to come
from the layout, which is what the Id is for. The toggle experiment is
`tests/test_channel_identity_toggle.py` against real TimescaleDB.

## 2026-10-22 — layout.lite 013, state channels come from StateMachines (`1c3c69e` on `jm/house-status-projection`, OPS-392)

**What:** the snapshot regenerates from sema `4ff5377` with `layout.lite`
013 and every enum a scada declares in `StateMachines`; the seed no
longer needs the staged allowance, since 013, its closure and
`gw.house.operating.status` are published. `LayoutLite` is 013;
012 moves to `old_versions` and keeps its persist path and the derived
operating status (013 has no mode fields, and a scada on 013 sends the
status word itself, so `project_live` derives nothing from it).
`layout_created_ms` reads `CreatedMs` from 013 and `MessageCreatedMs`
before it, for the layouts row's `sent_at` and the channel sync's era
time. For a 013 layout, `ReportEventPersistor.get_pseudo_channels`
makes one enum pseudo channel per declared machine, typed by the
vendored enum of the declared name (`ENUMS_BY_NAME`); a machine whose
enum the snapshot lacks gets no channel and its states stay in
`messages`. The channel is named `<node>-state`, with the names the
four handle-mapped machines had before kept for the same node and enum
(`top-state`, `local-control-top-state`, the two local-control and the
two LTN mode names) so the stream continues across a roll, and the
pico channels keep `<node>-pico-state`. A report's machine.states row
projects into the hosting node's channel (the handle's last segment)
when that channel's `unit_type` is the row's enum; otherwise it falls
through to the handle map, which a house on 011 or 012 still uses.
Stored values stay the enum index. Tests:
`tests/test_state_machine_channels.py` on real emissions of the sim
House0 and sim Nolan houses (`tests/data/sample_messages/ops392/`).

`gw.scada.commit` joins the seed and the capture set, journaled by the
default path at its own `MessageCreatedMs`, so the row dedupes between
the rabbit path and an S3 import (`tests/test_scada_commit.py`).

The heat-call guard: `ReportEventPersistor.get_pseudo_channels` makes a
`heat-call` pseudo channel only when neither a DataChannel nor a
DerivedChannel of that name is declared (before, only `data_channels`
was checked, so a 013 house with a derived heat-call got a second row
of the same name from the pseudo pass), and
`collect_zone_heat_call_readings` synthesizes nothing from a report that
carries heat-call readings of its own (before, synthetic and reported
rows interleaved). A house whose layout declares no heat-call keeps the
synthesis from its whitewire-pwr readings, and backfills are unchanged
(`tests/test_heat_call_guard.py`, on the willow1 013 layout and a beech
011 layout and report).

**Why:** 013 declares the machines a scada hosts, so the journal no
longer keeps a handle map that the branch's handles (`auto.lc` sending
`gw2.lc.top.state`, `s` sending `gw.top.state`) had already outgrown.
The scada announces its commit at boot right after `layout.lite`, and a
scada on 013 reports its own heat-call channels, so both reach the
journal in the release that digests 013.

## 2026-10-21 — Merge remote-tracking branch 'origin/main' into jm/house-status-projection: the gw.weather words at the station versions the weather service emits (`4279d8c` on `jm/house-status-projection`)

**What:** merges `main` (PR #198, the latest-only gw.weather snapshot with
`retired_versions.py`) into the house-status branch, which had been cut
before it. The seed conflict resolves to `main`'s weather block: every
`gw.weather.*` word at its latest version only (observation 001,
forecast 001, channel.gt 002, bundle.gt 002, location.gt 001,
create.cmd 002, station.gt and seasonal.template.gt 000, cmd.ack/nack
000), the same set and versions `gwwf` vendors. The branch's pin of the
weather words to the 000/001 versions is gone with it. The snapshot
regenerates with `--allow-staged` on sema `a5f9cdb` (dev), so
`gw.house.operating.status` stays in; the regen drops the `gw.alert`
000 sample the merge brought in, since the seed takes `gw.alert` at its
latest version only. The scada-era `weather.forecast` and
`heating.forecast` stay in the seed: both still arrive daily from the
fleet.

**Why:** the journal DB holds only the station-word versions of the
weather words (the older rows left on 2026-10-18), and the journalkeeper
must speak exactly what the weather service speaks; a branch pinned to
the abandoned versions would have reintroduced them on merge.

## 2026-10-21 — house operating status projection: one current status row per house, derived for the old scada code (`b49c94e` on `jm/house-status-projection`)

**What:** `house_status_projection.py` writes `gridworks.house_operating_status`
(gw_data 0.7.0): a live `gw.house.operating.status` upserts the house's
row as `scada`, guarded on the word's `CreatedMs`; a house whose scada
does not send the word gets a `derived` row built from its current
layout and newest snapshot, through the snapshot's own
`GwHouseOperatingStatus` class, and a scada row is never overwritten by
a derived one. The derivation runs on each live `layout.lite` and
`snapshot.spaceheat`, and `python -m gjk.rebuild_house_status` fills the
table from the journal. The sema message persistor reads `CreatedMs`,
else `SendTimeMs`, from any payload before its per-type table. The
snapshot vendors `gw.house.operating.status` (staging, `--allow-staged`
from sema `f8a5e50`); the published-only test reports it off `main`. The
seed pins the gw.weather words to the versions the weather persistors
implement, so a sema move does not drag in a bundle version the journal
has no code for; the newer weather versions enter with that code. The
test fixture is oak's real emission from the 2026-10-20 18:31 window.

**Why:** the dashboard summary nests the operating status and the word is
sent on change only, so readers want the latest row by key. Houses on
the old scada code never send it; deriving their row from what they do
send gives the dashboard one path for both fleets, and retiring the old
code deletes the derivation (OPS-473). The generic time read is step 3
of the sender-time design (OPS-472).

## 2026-10-20 — layouts projection: one current layout row per terminal asset (`d435ff0` on `jm/layouts-projection`)

**What:** `layouts_projection.py` upserts each live `layout.lite` into
`gridworks.layouts` (gw_data 0.6.0, locked from PyPI), keyed on the TerminalAsset GNodeId
looked up in `g_nodes` by the scada's `.ta` alias, with the word's
`MessageCreatedMs` as `sent_at` and an older send time skipped. A new
seam on `MessagePersistenceInfo`, `live_only_db_operations`, runs only
for broker messages, so the `layout.lite` persistor keeps its history
fan-out (the channel sync, replays welcome) and adds a current-state
projection that a persistent-store replay never touches.
`python -m gjk.rebuild_layouts` fills or heals the table from the newest
journaled `layout.lite` per sender, decoded at the version it was sent.
Eight tests: the persistence-info contract, the live-only seam, the
send-time guard with a lower version winning on a later send, an
unregistered terminal asset skipped, a registry-written row kept, and
the rebuild. gw_data pin to 0.6.0.

**Why:** readers of a house's layout scanned the `messages` hypertable
for the newest `layout.lite` with no honest time bound, since a scada
sends it once per run. The row is a key lookup, written the way
`g_nodes` is written from the registry's forest. The `layout.bundle`
word the terminalasset registry will send is staging, and gjk ships
published words only, so its persistor comes with the bundle's
publication.

## 2026-10-18 — gw.weather on the station words, latest versions only; older versions retired (`379501e`, PR #198, OPS-597)

**What:** the seed takes every `gw.weather.*` word at its latest version
only, adding `gw.weather.station.gt` and `gw.weather.seasonal.template.gt`
(both id-keyed, receipt-time keyed on import), and the snapshot
regenerates on sema `05a6f1c`, the registry with the weather words
published, so the snapshot carries no staging index and the
published-only test passes on `main`. `retired_versions.py` names the versions the journal
refuses (channel.gt 000/001, create.cmd 000/001, forecast 000,
bundle.gt 000/001, location.gt 000, observation 000); the live path
drops them before decode with an info line and the importer counts them
`retired`, a fourth outcome beside ok/degraded/failed in the summary and
its JSON. The bundle persistor reads `BindingList` and creates one
reading channel per binding's observation channel (`kmlt-temperature`).
The live-AMQP test publishes the 001/002 samples, observations on the
station alias.

**Why:** the weather service abandoned its first words rather than
converting them, so the journal stops carrying them: the 000 rows leave
the journal DB and stay in the persistent store. Without the table a
replayed 000 message would count as `degraded`, the summary's signal
for "author a new word version", which is the opposite of the truth.
The ten weather words promoted the same day, which was the gate for
this snapshot to ship on `main`.

## 2026-10-17 — test that main only has published sema words (OPS-473, `4a7505f`)

The test no longer looks the snapshot's words up in a sema checkout or a
registry index: the snapshot's own `definitions/registry.yaml` has the
status of every word and version it ships, so it reads that and nothing
outside the repo, and runs the same on a laptop and on GitHub (where a pull
request is judged by its target branch). The earlier form self-skipped on
GitHub, where no sema checkout exists.

## 2026-10-17 — test that main only has published sema words (OPS-473, `695905c`)

`tests/test_sema_snapshot_published.py` looks every word in the
snapshot's expanded seed up in the sema registry index
(`SEMA_PUBLIC_REGISTRY`, else the sibling checkout's
`indexes/public_registry.yaml`) and fails on `main` when one is not
published; off `main` it reports the words and skips, and with no
registry it skips. It reads the registry rather than the snapshot's own
staging marker, so a hand-built snapshot with no marker is caught, as
is a withdrawn word. It is the test gwbase has, with this repo's
snapshot path and release branch.

## 2026-10-15 — The alerter's words are journaled; gwbase 0.6.0; the body is opened by its routing category (`c28fb46`)

Branch `jm/alerter-words-gwbase-0-6-0`. The seed vendors `gw.alert` and
`gw.hack.alert.silences`; `gw.alert` gets a persistor whose created time
is the record's own (RaisedMs for Firing, ResolvedMs for Resolved) so the
two records of one alert are two dedupable rows; the silences snapshot
is a receipt-time-keyed basic type. `dispatch_message` opens the body by
the parsed envelope's category: a `gw` (wrapped) delivery is unwrapped
and its header's MessageType checked against the routing key, an `rj` /
`rjb` delivery is the bare sema JSON; the "Payload if present" guess is
gone. gridworks-base 0.6.0. The regen, from sema `8d0f793`, also
takes what the registry did since June: `gw1.local.control.standby.top.state`
is deleted there (replaced by `gw2.lc.top.state`), so its seed line and the
`local-control-standby-state` pseudo channel go (no scada has reported
that machine in 60 days); `gw.weather.channel.gt`, `forecast.bundle.gt`
and `create.cmd` are pinned to every version so the 000 records the
journal holds still decode and the bundle fan-out keeps its v000, while
001 takes the default path.

**Why:** the alerter has broadcast `gw.alert` on `alertsmic_tx` since
2026-10-08 and `gw.hack.alert.silences` since 2026-10-15; both reached
the ear's eventstore and neither the journal, because JournalKeeper
returns without a word on a type outside its capture set. The alerts page
and the silence history read the journal, so the words have to be here.
gwbase 0.6.0 made the unwrap a framework matter for the Orchestrator
tier; JournalKeeper is an ActorBase tap and does the same thing itself,
by the envelope class rather than by sniffing the body.


## 2026-10-09 — Track gwbase 0.5.15: user_id on every publish (`362cfa4`)

gwbase 0.5.15 stamps `user_id` on every publish with the connection identity, so the broker's validated-user-id check verifies this service's publishes instead of skipping them (OPS-579); the floor and the lock move together so the deployed box installs it.

## 2026-10-06 — Load .env in forest_bootstrap

`python -m gjk.forest_bootstrap` built `Settings()` without reading the
repo's `.env`, so on the gjk box it fell back to the dev default
(`localhost:5433`) and connected to nothing. It now passes
`_env_file=dotenv.find_dotenv()`, as the S3 importer does. The docstring
says the bootstrap is outside normal operation: gnr's daily snapshot
broadcast keeps a running projection current and `gnr snapshot` forces a
resync over the bus. It stays for standing up a journalkeeper against a
fresh database. The prod bootstrap on 2026-10-06 ran with
`uv run --env-file .env` to get around this.

## 2026-10-06 — remove hack script

`hack_reid_g_nodes.py` ran in prod on 2026-10-06: the six hand-seeded
journal-DB g_nodes now carry their registry GNodeIds, and a rerun
reports nothing to do. Its docstring asked for deletion once it had run.

## 2026-10-06 — Re-id g_nodes by copy, not key update

`hack_reid_g_nodes.py --execute` could not work against the journal DB.
The foreign keys from `installations` and `connectivity_edges` into
`g_nodes.id` are NO ACTION and not deferrable, so whichever side changes
first breaks the reference at the end of that statement. The dry run never
reached the updates, so it passed. The script now moves each row by
copying it under its registry id (old alias parked with a `.reid` suffix,
because `alias` is unique), re-pointing the referrers, and deleting the old
row, all in the one transaction. It needs only row privileges, so it still
runs as gw_journalkeeper. Checked against a throwaway TimescaleDB built from
the gridworks-data setup scripts and migrations, at both `a7f151e8163f`
and `c3e8f1a9d2b7`, with the six rows, their installations and edges
seeded. The old script raised `ForeignKeyViolation` and left the database
unchanged. The new one moved all six ids with every other column,
installation and edge intact, and a rerun reported nothing to do.

## 2026-10-05 — Merge main into jm/remove-position-point-pii

Brings the registry-projection branch up to main (15 commits: the
eventstore back-fill, `report.event` 004, `single.pico.state`, gwbase
0.5.14) so it can merge once `gw_data` 0.4.0 is released. Two conflicts
were real. Main split `persist_message` into `persist_in_session` plus a
batched `persist_messages` for the S3 importer, while the branch added the
required `live` flag that keeps replayed history from regressing a
current-state projection. The flag now rides `persist_in_session`;
`persist_messages` is the bulk-import path and always passes `live=False`,
which replaces the branch's per-message `live=False` in the importer. The
dependency floors take the higher of each side (`gridworks-base>=0.5.14`,
`gw_data>=0.4.0`). The sema snapshot is regenerated from the merged seed
against sema `fde7deb`; against main's snapshot it adds only the registry
words. The lock is refreshed to `gw_data` 0.4.0 in a second commit once
the release is on PyPI; the suite passes on both.

## 2026-09-29 — Move to gwbase 0.5.14 (`cd1cbd6`; conftest vhost `8daf405`; merged to main `5d6329b`)

Picks up the gwbase release that stops logging the broker password:
`ActorBase.connect_consumer` logged the full AMQP URL at every connect,
so this service wrote its broker credential into its file log and
journald. Floor raised and lock refreshed. The live AMQP tests move
their testcontainers broker to vhost `d1__1`: gwbase validates the URL
vhost as `universe.run` since 0.5.12, and the container's default `/`
vhost no longer passes.

## 2026-09-15 — read report.event 004 (`c833dc4`)

Branch `jm/report-event-004`. The seed adds `report.event` `004` (published
in sema 2026-05-06) and the snapshot is regenerated: `ReportEvent` is now
004 with the three raising propagation axioms, 003 moves to
`old_versions/report_event_003.py`, and 002's `upgrade()` retargets it.
`ReportEventPersistor` gains `persist_v004`; `persist_v003` is typed on
`ReportEvent003` and the `ReportEventType` union carries both. Readings
project through the same `persist_readings` path as 003, unchanged.
`tests/test_report_event_004.py` covers strict decode, rejection of a
wrapper whose `MessageId`, `TimeCreatedMs` or `Src` disagrees with its
Report, dispatch to `persist_v004`, the messages-row key, and the channel
and pico-state projection. The fixture is the newest real spruce 003
payload in the journal DB that day with the wrapper fields propagated,
because the deployed spruce scada still emitted 003.

**Why:** OPS-329 fixes the scada emitter so `report.event` satisfies the
identity, time and source axioms 003 had dropped; the wire version becomes
004 when that scada deploys. A word the snapshot lacks fails decode and
lands in the rejects log, so the journal must read 004 before the emitter
ships. With the axioms enforced, the messages row's id and timestamp are the
report's own by construction rather than a wrapper's freshly minted pair.

## 2026-09-10 — read single.pico.state (`3a8bc57`)

Branch `jm/single-pico-state-snapshot`. The seed gains the enum
`single.pico.state` (published `000`: Alive, Flatlined, Zombie) and the
snapshot is regenerated from the sema repo with the `layout.lite` 005 and
006 deploy-lag union restored there. Every pico-backed node in a layout
(actor class `ApiTankModule`, `ApiFlowModule`, `ApiBtuMeter`) gets one
enum pseudo channel, `<node>-pico-state`, unit type `single.pico.state`;
a `machine.states` row whose `StateEnum` is `single.pico.state` projects
into the channel named from its handle's last segment, the node name,
with the enum's index as the value (Alive 0, Flatlined 1, Zombie 2), the
way every other state channel is stored. `tests/test_pico_state_channels.py`
covers the channel roster, the dropped tally, and the projection.

**Why:** the spruce scada (`actual-spruce` at `69d5d6ec`) now reports
each pico's health as a `machine.states` row keyed by the pico-backed
actor's handle, so the journal can show which pico flatlined before a
cycle. Rows only decoded as vocabulary would sit in the message payload;
a channel per pico makes them a reading series beside the tank
temperatures. The union on `layout.lite` 005 and 006 was shipped wire
data the back-fill needed and had lived only in the vendored copy;
it is now canonical in sema, so a regen keeps it.
## 2026-08-30 — use gw_journalkeeper for dev and prod (`39c8474`)

`Settings.db_url` still defaulted to the legacy `journaldb_dev` database,
which no longer matches what JK writes. It now defaults to the
gridworks-data local container as `gw_journalkeeper` under the
password-equals-role-name dev convention. README's PostgreSQL section
named roles (`gw_writer`/`gw_reader`) and a database (`gridworks`) that
do not exist; corrected to `gw_journalkeeper`/`gw_visualizer` and `tsdb`.
`gbo_db_url`, `ops_genie_api_key`, `email_sender`, `email_password`,
`visualizer_api_password` were read by nothing and are removed. The
README's four PyPI badges queried a package never published (JK is a
service, not a library) and rendered "not found"; a static
python-version badge replaces them.
Note: `gw_journalkeeper` now carries a 10-second role-level
`statement_timeout` on prod; the S3 importer / back-fill loaders and the
channel-era migration must `SET LOCAL statement_timeout` per transaction
before they next run.

## 2026-08-28 — history cleanup: OPS-498 range squashed to `d1587dc`

The ~20 OPS-498 back-fill commits (from `1b8cbcf` up) were collapsed into a
single commit `d1587dc` on `dev` and `main` via `reset --soft` + force-push,
to tidy the messy merge/duplicate history. The per-change **why** for
everything in `d1587dc` lives in the dated entries below (2026-08-25 →
2026-08-27) — their individual commit SHAs are now rewritten away, but the
narrative stands; read them as the detail behind `d1587dc`.

## 2026-08-27 — log rejections

`974bc21` (log the S3 keys of undecodable messages instead of storing payloads). The S3 importer counted decode failures and moved on, leaving only a log line.
`--rejects-log` now appends each failure as one JSON line
{key, from_alias, type, persisted_at, error} — the S3 key, not the payload:
the eventstore is the durable copy, so a rejected message is re-fetched by key
on demand rather than duplicated here.
Motivated by the load-time `flo.params.house0` finding: the type declares
`InitialTopTempF` / `InitialBottomTempF` as integers (matching gwsproto's
StrictInt across 002–007), but the FLO occasionally emits fractional floats —
a standing int-vs-float design question, not a schema bug, so those messages
are captured for later rather than force-fixed. Clean messages insert
unchanged.

## 2026-08-25 — bulk load driver and flo.params replay as repo scripts

`1342d23`, on `main` at `9f5664f`. `scripts/s3_bulk_load.sh` drives the eventstore back-fill from a box in the
bucket's region: layouts first over the whole span (so every channel era
exists before a report is read), then every other type forward, each type's
range ending the day before its earliest row already in the DB (queried, not
hand-kept — id-less types are not idempotent across the rabbit and S3
paths). `gridworks.event.problem` is never back-filled (its pre-2026 volume is
a device-fault flap) and `gw.weather.*` is skipped (nothing older than the
weather service). `scripts/replay_flo_params.py` re-derives the
`flo.params.house0` v004–006 pseudo-readings for rows the default path
stored before those persistors existed. Both live in the repo because a
deployed box runs committed code only.

## 2026-08-25 — batched commits for the bulk import

`8a26e9e`, branch `jm/ops-498-load`. A 300-message probe from the laptop put the DB at ~9.5 ms per message with
one commit each — as much as the S3 GET — and a `report.event` persist is
three or four round trips, so against Timescale Cloud the database would be
the whole cost of the prod load. `SemaMessagePersistor.persist_messages`
persists a batch in one transaction (`--batch-size`, default 500, in the
importer); a batch that raises is rolled back and replayed one message at a
time so a single bad payload costs only itself. Channel rows are cached on
the session (`db.info`) for the batch and forgotten after a layout sync,
so a run of reports for one house reads `reading_channels` once. The live
path is unchanged: `persist_message` is one message, one transaction.

## 2026-08-26 — go in parallel

`96c832e` on `main` (bulk load: PASS2_END so several drivers can share the
span). Pass 2a runs at ~14 msg/s on the box with the CPU idle: the cost is the
database's insert work per message, not the network (the journal DB is in
the same region). Weeks are independent, so the lever is running several
drivers at once, each on a disjoint span. `PASS2_END` caps pass 2a (and
skips 2b unless the cap reaches the common floor) so a driver can own,
say, one quarter.

## 2026-08-26 — Merge branch 'jm/ops-498-importer-test-fakes'

`38bd6e5` on `main` (importer test fakes learn the receipt-time-keyed set). `be04325` landed with four importer tests red: the fake persistors in
`test_s3_message_importer.py` predate `dedupable_message_types` /
`RECEIPT_TIME_KEYED_TYPES`, and one test still expected the default type
set to be every known type. Fakes and expectation brought in line; no
code change.

## 2026-08-26 — better de-dupe

`be04325` (message ids from the payload's created time; S3 import refuses
receipt-time-keyed types). The `messages` key is `(timestamp, id)`. A message loaded by the S3 import
dedupes against the row the live path wrote only when both halves come
from the payload. `default_message_id` now derives the uuid5 from the
payload's created time (not the receipt time), so every type with a
created time — `snapshot.spaceheat`, `ticklist.*`, `flo.params.house0`,
`weather.forecast`, `glitch`, `heating.forecast`, `energy.instruction`,
`new.command.tree`, `gw.weather.forecast` — is now path-independent like
`layout.lite` and `report.event`. Types with no created time
(`RECEIPT_TIME_KEYED_TYPES`, pinned by a static test) cannot be made
dedupable by the persistor, so the S3 importer refuses them; the live
path still journals them. Also `--alias-prefix` (driver default `hw1.`)
keeps dev-universe traffic out of the back-fill. Rule for the vocabulary:
a word that wants a dedupable journal row or a safe ack MUST carry a
created time.

## 2026-08-26 — Another walkback MISM

`77c5ef6`, on `main` at `77c5ef6` (vendor sema pico.tank union; PASS2_START for the
driver). Snapshot regenerated from sema with the `pico.tank.module.component.gt`
010/011 union on `layout.lite` 005 and 006 (third load-time mismatch: 14
Dec 11–12 2025 layouts from beech, elm, maple). The driver takes
`PASS2_START` so pass 1 can resume from a later day while pass 2 still
starts at the population start; each mismatch stop no longer costs an
hour of re-listing layouts.

## 2026-08-25 — woops

`fb68393`, on `main` at `1c57bd4` (bulk load: floors from a recorded file, not the
live DB). The driver derived each type's floor (the day before its earliest row) from
the DB at every start. After the first pass had loaded 2024–2025 layouts,
the earliest `layout.lite` row was Dec 2024, so a restart computed a floor
of 2024-11-30 and skipped pass 1 entirely, starting pass 2a with half the
layout eras missing. The floors are a property of the live era, captured
once before any back-fill; `FLOORS=<file>` feeds that capture to every
later run, and the DB query is only used (with a warning) when no file is
given.

## 2026-08-25 — vendor sema 371514d: load-time layout.lite mismatches

`5e10955`, on `main` at `9bc5f19`. Snapshot regenerated from sema `371514d` so the bulk load decodes the two
within-version wire shapes it found on its first pass (`ha1.params:000`
with `MaxEwtF`; `relay.actor.config:002` without `StateType`). The two
real payloads are kept as fixtures with a decode test, since the
one-sample-per-version scan is what let them through. The load driver
takes `START` so a pass can resume from a later day after a fix.

## 2026-08-25 — prepping for data backfill

`7ce2a55`, branch `jm/ops-498-load`. Makes the persistors and the S3
importer safe to run over 2024–2025 windows against a prod DB that already
holds the current era.

**Why the sync guard and era rows.** `ReadingChannelSyncProcess` was
last-writer: every active channel absent from the layout being processed got
deactivated, so a 2024 layout loaded into prod would have retired a house's
live channels and dropped its live readings until the next live layout
re-created them. Now a layout older than the newest `layout.lite` in
`messages` for its TA syncs add-only: nothing active is touched, and every
definition it carries that is not the active one becomes an era row —
`deactivated_date` = the earliest newer layout's time. Channel definitions
do change under one name (`buffer-depth1`, `tank*-depth*`: data channel
`WaterTempCTimes1000` through 2025, derived `FahrenheitX100` from 2026), and
the front end scales by `reading_channels.unit`, so readings must land on the
row with their era's unit. `reading_channel_eras.channel_ids_at` does that
lookup (earliest `deactivated_date` after the report time, else the active
row) and `ReportEventPersistor` uses it.

**Why the tallies.** The importer's summary showed decode outcomes only; a
reading whose channel had no row was a silent `continue`. `RunSummary` now
carries dropped readings per `(TA, channel)`, enum values that hit the sha256
fallback, era rows added, and per-day `(from_alias, type, version)` outcome
counts; `--summary-json` writes it for post-load reconciliation. The S3
client takes `settings.aws.region_name` (an instance-role box has no default
region) and `--workers` prefetches GETs on a thread pool.

Tests: `test_channel_eras_backfill.py` replays real beech samples (2026
layout, 2025 layout, reports from 2024/2025/2026) against a TimescaleDB
container and asserts the active set is untouched, the era row exists, and
each report's readings sit on the row with its unit; hermetic tests cover
`channel_ids_at`, the dropped-readings tally and `RunSummary`.

## 2026-08-25 — Type walk-balk to Oct 13 2024

One squashed commit (on `f6e98ed`) for the whole gjk side of the OPS-498
walk-back: the vendored sema snapshot at sema `134a1b1`, the `version_scan`
dispositions, and persistors for every back-filled version.

**Snapshot.** The seed now lists `layout.lite` 001–012 and `report.event`
000/002/003 explicitly, with `scada.params`, `snapshot.spaceheat`, `report`,
`atn.bid`, `flo.params.house0` via `include_all_versions`, so every accepted
`(type, version)` the S3 eventstore carries from 2024-10-13 — the start of
database population, the first full day of the `report.event` era — to the
2026-01-09 floor decodes.

**version_scan.** `IGNORED_TYPE_NAMES` (the proactor event/ping/ack family,
listed explicitly so authored siblings stay visible) keeps the deferred track
out of the `need` list. `REJECTED_TYPE_VERSIONS` is pair-scoped: the
pre-versioning `gridworks.event.problem <no-version>` shape (`TimeNS`, 21 msgs,
one `ng` house) and `snapshot.spaceheat 000` (11 msgs in one week of Sept–Oct
2024, the pre-channel nested `telemetry.snapshot.spaceheat` with hex enum
symbols and dashed aliases; below the population start, where readings ride
`gt.sh.status`, which JK does not accept). Both surface as `rej`, never
authored.

**Persistors.** `persist_vNNN` for every back-filled version, so readings are
extracted rather than falling to the message-only default path:
`report.event 000` (its `report:001` carries `FsmActionList`, no `StateList`,
so machine-state readings are skipped), `layout.lite 001–006` (all synth-era;
`SynthEraLayout` / `DerivedEraLayout` aliases let the sync methods
type-narrow; v001 has no `SynthChannels`, v002's is optional; only the
reported synth channels `required-energy` / `usable-energy` get rows), and
`flo.params.house0 000–006` (v000 has no `BufferAvailableKwh`, v001 has it
optional — that reading is skipped when absent). The v004–v006 flo messages
already in the DB from Jan–Mar 2026 were stored without pseudo-readings; a
replay script in the loading session fixes that.

## 2026-08-23 — README: sema paragraph in canonical language (`f6e98ed`)

The README's Sema note is rewritten in the sema README's own words —
vocabulary registry, boundary contracts, mechanically verifiable — and adds
the scoping sentence (Sema applies only at system boundaries; it does not
prescribe internals). Converging on sema's self-description instead of a
per-repo paraphrase; same text lands in every snapshot-consuming repo. The vendored snapshot is refreshed so its generated README carries the
same scoping sentence (README-only snapshot diff).

## 2026-08-22 — persist layout.lite v006 (`05d1be6`)

(Also carries the version_scan failure-classification below — squashed in.)

The S3 backfill's first incompatible version, layout.lite v006 (Dec 2025 –
mid-Jan 2026 wire), now exists in sema — this teaches JK to load it. Snapshot
regenerated against sema dev (picks up `LayoutLite006` and the new snapshot
README). v006 stays v006: its forward upgrade is context-dependent (007
redesigned the derived layer), so rather than upgrade, `persist_v006`
handles it natively. The channel sync dispatches on a synth-era version set
(`SYNTH_ERA_LAYOUTS`) rather than pinning v006 — earlier versions (v005,
v004, …) also carry SynthChannels and append there as the backfill walks
earlier. Of a layout's synth channels, only the two that ever appear in
report.event readings — `required-energy` and `usable-energy`
(`REPORTED_SYNTH_CHANNELS`) — get `reading_channels` rows, as
`synth.channel.gt`; the other 12 are unreported intermediates whose rows
would never carry data. The two are present from the beginning of the
archive, so their synth-era readings link from the first load; when a
forward load reaches a 007+ layout the standard mismatch step retires the
synth row and creates the derived one, recording the era transition. Also:
the top-level README gains the standard pointer to the vendored snapshot
and the sema repo.

version_scan grows failure classification + `--save-samples`. A version
that fails to decode means one of two different things: the codec does not
know the version (author a new sema word version) or it does and the real
payload still fails (the sema definition mistranslates the wire — a bug to
raise, not a version to add). The summary conflated them as one NO; it now
reports `need` vs `MISM` (with the decode error) so it states directly which
new versions the backfill needs and raises any known version that stops
translating. `--save-samples <dir>` writes each (type, version)'s first
payload as `<type.name>-<version>.json`, the wire evidence the authoring
step works from.

## 2026-08-22 — add s3 version_scan discovery tool (`1b8cbcf`)

Backfilling the S3 event store back to Sept 2024 needs a map of *which
message versions appear when* before any loading — a version outside the
current sema registry decodes degraded and cannot be stored, so it has to be
authored first. Downloading every object to find out is untenable: the
loader's GETs are sequential and cross-region, ~hours per day. `version_scan`
answers the question cheaply instead. The version lives in the JSON envelope
(`Payload.Version`), so it is read with a plain parse, no codec. Because a
type's version is piecewise-constant in time, per `(type, from_alias)` the
scan **downloads all** objects only when a bucket has fewer than 100 in the
span, and otherwise **bisects** to find the version-change boundaries in
`O(log n)` GETs. It reports a `(type_name, version)` timeline — first/last
seen, count, houses — and decodes one sample of each through the codec to
flag the versions that still need a new sema word version authored.

## 2026-08-19 — add summary log to S3 loader (`efb24a9`)

The S3 backfill's real deliverable when reaching back through history is
*which message versions appear* — the codec decodes today's versions and
returns a degraded object for any it doesn't know, so an old version is
invisible except as one warning line per message. Buried in a multi-GB day
that is unusable. The importer now tallies every message by
`(type_name, version)` — decoded-ok / degraded / parse-failed — and prints a
sorted summary at the end, with the degraded versions called out explicitly
as the ones needing new sema word versions authored before they can load.

## 2026-08-13 — production login is `gjk`, not `ubuntu` (`4764f4a`)

The Hetzner migration (gjk moving off AWS onto its own cpx11) is the
moment to retire the AWS-stock-image `ubuntu` login the unit file
carried forward from journalmaker/journalkeeper's original bring-up.
`service/journalkeeper.service` and the README now say `User=gjk` /
`/home/gjk/gridworks-journalkeeper`, matching the box's own name and
the `gjk aliases` decision below (aliases already read `gjk`, not
`jk`) — one short name for the box, the login, and what people type.

## 2026-08-13 — gjk aliases (`3d3e636`)

The box aliases follow the service's real name: `jkstart`/`jkstop`/
`jkrestart`/`jkstatus`/`jklog` become `gjk*` — the box is gjk, the
fingers type gjk. Spelling only; the box picks them up on its next
pull (the login's `~/.bashrc` sources the repo file).

## 2026-08-13 — tracks weather (`3e5f4b9`)

The weather service's vocabulary is in the journal from its FIRST
broadcast (stand-up-weather-forecast, the JK MVP that gates
populate): the nine `gw.weather.*` words — the two stream words
(observation, forecast), the four record words, and the
create-command round (create.cmd + ack/nack twins) — vendor into the
snapshot and join `all_known_message_types()`, all default-path:
messages-table only, no readings projection yet (that rides the
pseudo-channel word-gate and the table-shape conversation). The
forecast's created_at maps from MessageCreatedMs; the four records
use their own uuid as the message id (a record replayed through the
bus dedupes); the observation and the command round ride the basic
path (the observation carries a claim time, not a message-created
time, by design; CommandHash is sha256, not a uuid). The command
round is journaled deliberately — the journal DB carries every
minting act, not only the eventstore. The S3 importer's type list
gains the same nine for backfill parity.

**Observed-series pseudo-channels on bundle creation.** A
`gw.weather.forecast.bundle.gt` record broadcast is the sign its
embedded observation channels are about to flow (gwwf emits per
bundle), so THAT is when gjk ensures each observed series has its
reading channel: a custom persistor (the bundle leaves
`MSG_ID_FIELDS` — its uuid still becomes the message id) whose
post-insert hook creates one `reading_channels` row per embedded
OBSERVATION channel if absent — name = the dash-rendering of the
channel's LRD Name, display name and unit from the record,
`channel_type = gjk.pseudo`. Forecast channels get no reading
channel: readings stay current-weather-only. The series is
fleet-scoped — it belongs to no terminal asset — so on today's
NOT-NULL table shape `terminal_asset_alias` carries the broadcasting
weather GNode's alias (`hw1.weather`), the owning source, matching
the messages rows' from_alias (the rename that name now begs is
OPS-494; reader migration off the per-TA legacy forecast-oat/-ws
rows stays with the JK table-shape conversation). Idempotent for S3
re-import: create-if-absent; a mismatch on an existing row is
logged, never silently mutated.

Two things surfaced by the work, fixed in the same cluster:

- **Narrowing moves from broker bindings to dispatch.** The per-type
  binding (`#.<type>`) assumed the type token is terminal — wrong
  for radio-channeled broadcasts (radio tail follows the type) and
  direct keys (to-class.to-alias follows it): none of the nine would
  ever have reached gjk's queue. The root cause was routing-key
  grammar re-derived locally as binding strings, so gjk stops doing
  broker-side type narrowing entirely: the queue binds `#` (gjk is a
  tap on the full bus — ~37k msgs/day at present, measured 2026-08-11)
  and the capture set applies at dispatch, read off the PARSED
  envelope gwbase hands it — from_alias, type_name, category, radio
  channel all come from the one object that owns the grammar. A
  post-decode gate covers the legacy `broadcast.*` salvage path
  (decodable ≠ captured: the snapshot deliberately holds vocabulary
  gjk does not persist). The `#` bind also delivers the legacy keys
  the salvage recovers — previously they arrived only by accident of
  the type-terminal match. A second live-AMQP test witnesses both
  real shapes — a radio-tailed observation broadcast and a
  direct-key create command — landing as messages rows with their
  senders' aliases intact. Accepted trade: JK downtime now backlogs
  the whole torrent (bounded later by a queue cap policy if needed —
  safe, because the S3 backfill is the designed recovery path).
- **The snapshot regenerates publication-grade.** The previous
  vendored snapshot contained staging versions; the regen gate now
  refuses them, and gjk is a prod service, so the seed pins
  `layout.lite` to its published set (007–012; 013–015 are staging)
  and `new.command.tree` to 000–001. The journal DB confirms prod
  traffic carries only layout.lite 011/012 — nothing live is
  dropped. `persist_v013` retires with its class; regen rebinding
  makes 012 the current `LayoutLite`.

Also deletes `run_weather.py`, a dead remnant of the spun-out legacy
weather service (it imported a module that no longer exists).

## 2026-08-07 — latest gwbase + service-template mechanisms (aliases, logging) (`6635434`, main via PR #175 `eafe946`)

**What:** on `jm/gwbase-template-update` (off dev — deliberately not the
review-gated pii branch). `gridworks-base>=0.5.8` (0.5.7/0.5.8 are
broker-definitions-only — gnr_ear_tx, debug queue — no API delta).
JournalKeeper stops overwriting the ActorBase-built XDG file logger with
a bare module logger — the actor now logs to
`~/.local/state/gridworks/journalkeeper/log/<alias>.log` in the
bijective gwbase format (an injected logger remains an override seam for
harness scripts). `service/` conforms to the ear/gnr template: one
`bash_aliases` (jkstart/jkstop/jkrestart/jkstatus/jklog — pure spelling,
no logic) replaces the six per-verb scripts + install/uninstall; the
unit keeps its box facts and gains the repo-root-CWD env convention. The
15-minute `journalkeeper-restart` timer pair is retired: it re-started
deliberately stopped services, which fights operator intent — the
ear/gnr posture (Restart=always covers crashes; a manual stop stays
stopped).

**Why:** the gwbase/template increment of the integrate-gwbase-sema
thread (OPS-386): gjk was the last gwbase service on the pre-template
service mechanics, and its actor log went to a logger nobody wired to a
sink.

## 2026-08-06 — registry projection into gw_data: fan-out + bootstrap on 006/002, do-not-regress guard; opaque position ids only (`7edf504`)

One commit on `jm/remove-position-point-pii`, squashed/amended from
seven working commits (2026-07-28 → 2026-08-06); the sub-entries keep
the working narrative, their hashes died in the squashes. Dev-rig
verified end to end on current code (all four legs PASS, `created_at ==
SendTimeMs` exact, ear slice capture; reproducer
`experiments/archive/2026-08-05-registry-projection-rig/`). Paired with
gridworks-data 0.4.0's position_points drop + sent_at — the same-named
branch there; reviewed together. Awaiting that review before merge.

### do-not-regress guard on the forest projection (2026-08-06)

**What:** `project_forest` derives
the forest's send time and passes it through the row upserts: a node or
edge write whose send time is older than the row's stored `sent_at` is
skipped (equal passes — replays stay idempotent); rows written with a
send time record it. Forests without one (000-era) write as before and
leave `sent_at` untouched. Requires gw_data's `sent_at` columns (same
branch there).

**Why:** an out-of-order write can no longer regress the projection —
the concrete race being the one-time bootstrap response landing after a
newer live broadcast. Until now only snapshot anti-entropy healed this;
the guard prevents it. (OPS-386 item 5 precondition #2; sender-time's
"order-aware projection" consumer.)

### position-point lifecycle: consume g.node.gt/006 + forest/002 (2026-08-06)

**What:** Vendored snapshot regen picks up
`g.node.gt/006`, `g.node.forest/002`, `g.node.create.cmd/001`,
`g.node.reparent.cmd/002`; the forest persistor gains `persist_v002`
(SendTimeMs is required in 002, so `created_at` is always the sender's
clock — no None branch). 001 moves to `old_versions`; archives still
decode, and a 001 without a SendTimeMs deliberately cannot auto-upgrade
(`UpgradeRequiresContext` — a send time is never fabricated), landing on
the degraded path rather than acquiring an invented timestamp.

Paired with gridworks-data 0.4.0 (position_points table + FK dropped
there): the fan-out stores the registry's opaque `position_point_id`
**verbatim** — the resolve-against-local-table check and its NULL-out go,
`PositionPointSql` leaves the imports, and the pin bumps to
`gw_data>=0.4.0` (local runs use an editable install until 0.4.0
publishes; `uv run --no-sync`).

**Why:** the gjk consumer strand of the position-point-lifecycle design
(OPS-488) — gw_data's projection reads the same forest the registry now
emits, and holds no position content: plaintext never (no PII in the
analytics database), ciphertext deliberately not either; authority is
evident in the gnr → gjk broadcast and code, and the audit trail lives in
the persistent store.

### forest bootstrap: pull the registry forest via the read API (2026-08-05)

**What:** New `src/gjk/forest_bootstrap.py` — one
`g.node.forest.request` per requested root against gnr's read API
(`POST <api-base>/gnr/g-node-forest-request`); each response decodes
through `SemaCodec` (a 000 forest auto-upgrades) and projects through the
same fan-out live broadcasts use — `GNodeForestPersistor.project_forest`,
the fan-out's now-public seam. Projection only, no `messages` row: message
rows witness bus traffic, and an API pull is not bus traffic. `--api-base`
is required (no default aims a projection at the wrong universe's
registry).

**Why:** strand-1 step 3 of the registry-projection design (OPS-443) —
bootstrap/resync populates the `gw_data` projection before the first
broadcast arrives; the periodic snapshot broadcast remains the ongoing
anti-entropy.

### hack script: re-id January-seeded g_nodes to registry GNodeIds (2026-07-30)

**What:** `scripts/hack_reid_g_nodes.py` —
temporary (delete after it runs in prod). The six old→new id pairs are
hardcoded in the script — the mapping IS the reviewable plan (pairs
verified against the live registry read API 2026-07-30). One transaction
re-points `installations.g_node_id`,
`connectivity_edges.from/to_g_node_id`, and the `g_nodes` primary key.
Dry-run by default; `--execute` applies; refuses if the database does not
match the plan (alias check per row; already-applied rows skip
idempotently). DB from `GJK_DB_URL`.

**Why:** step 1 of the disentangle-installations design (OPS-473) and a
deployment precondition of the forest projection (OPS-386 item #5): the
six January-seeded rows carry the right aliases under wrong ids, and the
first live broadcast would collide on the alias unique constraint.
**Verified:** dry run against the live journaldb shows the six intended
re-ids and no unknowns.

### bind all three transport grammars; pin forest projection to the registry (2026-07-30)

Also: the forest persistor takes a required `registry_alias`
(derived at registration from the service alias — `<universe>.gnr`, one
convention, no second literal) and projects only forests from that
sender; anything else is witnessed into `messages` with a warning, never
projected. from_alias is self-asserted in the routing key until the
broker enforces publish-time alias pinning (the mtls-fis-auth design's
new section); the app-side pin is correct now and harmless then.

**What:** on `jm/forest-snapshot`. `bind_queue` binds each known type
exactly once per gwbase transport grammar: `gw.*.to.*.<token>` (wrapped,
type last), `rjb.*.*.<token>.#` (broadcast — the radio channel keeps its
dots, so it is a multi-segment tail and the type sits mid-key; `#`
matches zero segments, covering channel-less broadcasts too), and
six-segment `rj.*.*.<token>.*.*` (direct). The old single `#.<token>`
binding missed both non-type-last grammars — every channel-keyed
broadcast and every rj direct of a known type sailed past the queue
unbound — while over-matching anything type-last. Spec-exact now: keys
outside the three grammars are the ear's to witness, not jk's to
consume, and the S3 import path replays history without touching live
bindings (pre-OPS-387 `broadcast.*` strays included — the parse-error
hack stays for that path).

**Why:** found live, first try of the dev rig — gnr's forest snapshot
broadcast (radio channel = the forest root) never reached d1.journal;
zero rows, zero messages. The in-code tests could not see this: they
publish with type-last keys. The rig is the experiment the projection
needed before any box deploy.
**Verified:** dev rig end-to-end — snapshot broadcast → gjk projects
nodes + edge into gw_data with SendTimeMs as created_at; suite green.

### g.node.forest fan-out into gw_data: live-only projection, persist_v001 send time (2026-07-29)

**What:** New `g_node_forest_persistor.py`
registered in `custom_persistor_lookup` (`g.node.forest` leaves
`BASIC_MSG_TYPES` — the custom path owns it now): upserts forest nodes
into `gridworks.g_nodes` and edges into `gridworks.connectivity_edges`
via the `additional_db_operations` seam, so raw message + projection
commit in one transaction. Keyed on immutable ids; nodes flush before
edges (FK order). Pure upsert converges: gnr's reparent never touches
edge rows (the tree is the alias prefix) and the alias ledger makes
cross-node alias collisions impossible. Missing-endpoint edges skip with
a warning; edge ids are immutable per (from,to) pair, so a new id
claiming an existing pair is an anomaly — skipped with a warning, never
absorbed; an unresolvable `position_point_id` stores NULL with a warning (the
forest carries the reference, not the point — known gap until a
position-point source exists). Tests: hermetic id-determinism +
registration, plus a live-Timescale scenario (project, replay-idempotent,
alias update, endpoint skip, pair supersede). And the live/replay seam:
`persist_message` takes a required `live` keyword (actor True, S3
importer False); each custom persistor declares `fanout_on_import` —
True on the four history fan-outs, False on the forest projection — so
a persistent-store backfill can never regress the current-state
projection (the raw message is stored either way). Replays welcome
everywhere else. Snapshot regenerated for `g.node.forest/001`
(sender-time first adopter): versionless `GNodeForest` rebinds to 001,
000 moves to `old_versions` (archives still decode), and `persist_v001`
turns `SendTimeMs` — the registry's clock at forest assembly — into the
message's `created_at`.

**Why:** OPS-443 strand 1 step 2 — gw_data's registry projection comes
alive, so analytics and the fleet's consumers read GNodes and wiring from
the same store as everything else.
**Verified:** suite 26 passed (incl. ephemeral-TimescaleDB integration);
ruff check clean.

### updated sema snapshot: adding g.node.forest + g.node.forest.request (2026-07-28)

**What:** Seed
gains `g.node.forest` and `g.node.forest.request` (include_all_versions —
closure pulls `g.node.gt/005`, `connectivity.edge.gt`, the
`base.g.node.class`/`g.node.status` enums, and samples); `layout.lite`
pinned to published `["007","012"]`. Snapshot regenerated from sema `dev`
via `scripts/regen_sema_snapshot.sh`. With 012 now the snapshot's latest,
`LayoutLite` rebinds to it: `layout_lite_012` old-version imports drop from
`pseudo_channels.py` and `layout_lite_persistor.py` (persist_v012 takes
`LayoutLite`; dead `persist_v013` deleted — dispatch is
`getattr(f"persist_v{version}")`). `g.node.forest` joins
`BASIC_MSG_TYPES` (no id/created fields), so gjk binds and persists the
broadcast; `g.node.forest.request` is vendored but deliberately not
registered — it is gjk's outbound bootstrap call, not a captured message.
(The sema snapshot CLI now guards its own checkout — clean-tree refusal
and no repo-tree writes live there, not in this repo's regen script.)

**Why:** first step of the registry-projection strand — gjk can decode the
registry's `g.node.forest` broadcast, and `g.node.forest.request` covers
the bootstrap/resync call against gnr's read API. The layout.lite pin: the
sema staging tier (OPS-445) makes published-only snapshots the default, and
the June snapshot had silently vendored what are now staging words
(layout.lite/013 + staging component versions). Nothing live sends 013 —
prod scada emits 011, spruce's running commit 012; 013 exists only on an
unlanded WIP branch. Widen the pin when 013+ promote.
**Verified:** suite 23 passed; ruff check + format --check clean.

## 2026-08-05 — minor; remove wiki references (`3bfc97b`)

**Why:** Repo files stand alone — `scripts/point_at_dev_hack.py` and
`scripts/point_at_prod_observe.py` cited `wiki/gridworks-journalkeeper`
paths a repo reader cannot follow. The docstrings keep their operative
content (what the hack is, when to remove it); only the private-wiki
pointers go.

## 2026-07-09 — ruff format sweep (`4511242`)

**What:** on `jm/heat-call-rollback`. `ruff format .` over the 13 files that
had drifted (persistors, config, importer, scripts, tests). No semantic
change.

**Why:** `ruff format --check` was failing repo-wide; kept as its own commit
so the reformat noise stays out of the semantic diffs either side of it.
**Verified:** ruff check + format --check clean; suite 23 passed.

## 2026-07-09 — remove unused sqlalchemy import; move heat-call pseudo channel into its own module (`c8927d3`)

**What:** on `jm/heat-call-rollback`. `flo_params_house0_persistor.py` drops
`from sqlalchemy import literal, select`, orphaned since the
pseudo-channel-pattern refactor (`e45f197`) deleted the CTE-based
`insert_reading_with_channel` helpers that used them. New
`zone_heat_call_pseudo_channel.py` holds `ZoneHeatCallPseudoChannel`, now a
working class that bakes in the heat-call channel construction
(`"Heat Call"`, `Gw1Unit.Unitless`) the persistor previously spelled out
inline; `report_event_persistor.get_pseudo_channels` uses it. The broken
original (`__init__` referencing undefined names — the F821s ruff flagged)
is gone.

**Why:** salvages the housekeeping from the reverted heat-call-removal
commit while keeping the working synthesis chain it also deleted: the
`whitewire-pwr` → `heat-call` pseudo channels + threshold derivation stay,
because only spruce reports heat-call natively today and the analytics crew
needs JK to synthesize the pseudo channels for the rest of the fleet until
spruce-unlimbo reaches it. Giving the class its own module keeps the
heat-call shim easy to find (and eventually retire) as one piece. dev was
rewritten: `b25e8a9` (PR #173 merge, carrying the removal as `9caf347`) →
`013aea2` + these two commits; the old tip stays reachable on
`jm/systemd-service`.
**Verified:** ruff check + format --check clean; suite 23 passed.

## 2026-07-09 — run journalkeeper under systemd (`013aea2`)

**What:** on `jm/systemd-service`. New `service/` dir mirroring
`gridworks-scada/service/`: `journalkeeper.service` (simple unit,
`Restart=always`, `ubuntu` @ `/home/ubuntu/gridworks-journalkeeper`,
`.venv` python), `journalkeeper-restart.service` + 15-min `.timer`
(catches manual-stop-and-forget), `install`/`uninstall` symlink scripts,
and `jk*` helper commands. New `run_journal_keeper.py` entrypoint at the
repo root (`start()` is non-blocking, so it joins the consuming thread to
hold the process open). README "Production notes" gains the install steps;
spec spoke: `wiki/gridworks-journalkeeper/executor/operational.md`.

**Why:** the new-line production journalkeeper should run under systemd
from day one rather than inheriting the old deployment's tmux habit
(the legacy-branch JK on journalmaker stays untouched as fallback of
record). **Verified:** `run_journal_keeper.py` ran locally against the
production broker for 90 s and persisted 17 messages (15
`snapshot.spaceheat`, 2 `gridworks.event.problem`) into a local gw_data
postgres; the auto-delete queue cleaned up on disconnect. The unit files
themselves await the production host.

## 2026-07-04 — CI trim: drop redundant cache + setup-python steps; prune dead dependabot watchers (`2aa9b74`)

**What:** `tests.yml` loses the manual `actions/cache` step
(`~/.cache/uv`) and the `actions/setup-python` step — `setup-uv` already owns
both (its `enable-cache: true` caches uv keyed on `uv.lock`; its
`python-version: "3.12"` installs Python), so the workflow was double-caching
and double-provisioning. `dependabot.yml` drops the pip watchers on
`/.github/workflows` and `/docs` — those constraint files don't exist
(hypermodern-cookiecutter legacy); the github-actions and root-pip watchers stay.

**Why:** the dependabot triage (PRs #166–#168) surfaced the redundancy — #166
wanted to bump the cache action, but bumping a redundant step is polishing dead
code; #166 closed, the step removed instead (same pattern as gwbase's
`tests.yml`, which runs on `setup-uv` alone). **Verified:** both YAMLs parse;
suite 23 passed locally; the real proof is the PR's own CI run (it exercises the
trimmed workflow).

## 2026-07-04 — PR #169 merged: import improvements (Joe) (`ec7d107`)

**What:** (Joe, `jds/import-improvements`, commits `cd33623`…`d5b5af0` + the
review-fix commits below) the s3 importer grows a real CLI — `--message-path`
(single message), `--start`/`--end` date ranges, `--message-types` include/`~`
exclude filters, `--dry-run`, `--abort-on-error`, `--db-echo`, `-v` — with
continue-past-failures as the default loop behavior. `report.event` `created_at`
/timestamp timezone fixes; weather-forecast unit scales corrected
(`forecast-oat` ×1000 → ×100, matching FahrenheitX100); zone **heat-call**
channels synthesized from `whitewire-pwr` readings (pseudo-channel + per-site
wattage thresholds); `snapshot.spaceheat`, `new.command.tree`, `atn.bid`
re-enabled for persistence; `layout.lite` 010/011 accept the `ha1.params`
versions the fleet actually shipped (paired with sema PR #32); `gw_data` → 0.3.1.

**Why:** the S3 archive backfill path — the journal ingests the historical
eventstore, including the mixed-version layouts real deployments produced.
Carried caveats: pre-fix `forecast-oat` rows remain ×10 (needs backfill —
`on_conflict_do_nothing` skips them on re-import); the heat-call synthesis has a
known interaction with spruce-unlimbo's layout-declared derived channels, parked
with its fix shape in the registry-projection-and-ear-capture design.
**Verified:** 23 passed on the merged state (gwbase 0.5.6 + gw_data 0.3.1 +
regen'd snapshot); CI green.

## 2026-07-04 — review fixes on PR #169 (`8c2ee05`, `338c295`, `fb9200b`)

Three commits on Joe's `jds/import-improvements` from the PR-169 review:

- **s3 importer: fix default type selection + testable CLI parsing** —
  (a) `str(args.message_types)` turned an omitted flag into the truthy "None", so
  the default date-range run selected `{"None"}` and silently imported nothing;
  now `args.message_types` is tested directly and the include-list strips
  whitespace (matching the `~` exclude branch). (b) `main()` → `main(argv=None)`
  + `parse_args(argv)` so pytest's own args can't leak into the parser (the PR's
  one failing test). Adds `test_omitted_message_types_defaults_to_all_known`,
  `test_message_types_include_list_strips_whitespace`; the continue-past-failure
  test passes explicit argv.
- **re-lock gw-data to registry 0.3.1** — the committed lock pinned
  `{ directory = "../gridworks-data" }` (only builds beside a sibling checkout;
  CI/fresh clones fail `uv sync`); `gw_data` 0.3.1 is on PyPI, so the lock now
  resolves from the registry with pinned hashes.
- **regen sema snapshot from jds/import-fixes** — adopts the regen output over
  the PR's hand-edits to generated `src/gjk/sema/` (2 lines: true
  `last_updated`/`generated_at` stamps). With sema PR #32 as source, the
  vendored widening now reproduces exactly under `scripts/regen_sema_snapshot.sh`
  — the "next regen reverts it" hazard is gone.

**Verified:** full gjk suite 22 passed after each step.

## 2026-07-04 — bump to gwbase 0.5.6 (`560035a`)

**What:** `pyproject.toml` `gridworks-base>=0.5.2` → `>=0.5.6`; relocked.

**Why:** stay on the current published gwbase. 0.5.6 adds the `gnrmic_tx → amq.topic`
broadcast bridge (registry `g.node.forest` broadcasts reach MQTT-native actors) and
renames the definitions artifact `prod_definitions.json` → `hybrid_definitions.json`
(vhost = `<universe>__<run>`); nothing in the 0.5.2→0.5.6 span changes this repo's
consumed API. **Verified:** full suite 21 passed on 0.5.6.

## 2026-06-12 — README: document the docker-gated integration test (`e9086c2`)

**What:** README "Run tests" — note the suite includes a Layer-2 liveness test
(`tests/test_live_amqp.py`) that stands up an ephemeral RabbitMQ + TimescaleDB
via `testcontainers`, boots a real JournalKeeper, and round-trips a message
through the broker into the DB; it needs docker and self-skips otherwise. Show
`uv run pytest -m integration` to run it alone.

**Why:** the README must stand alone for a contributor, and the new integration
test has a non-obvious docker prerequisite (and a self-skip) that the bare
`uv run pytest` line didn't convey.

## 2026-06-12 — Live AMQP liveness test: emitter → broker → JournalKeeper → DB (`603d8a9`)

**What:** Add a docker-backed integration test (`tests/test_live_amqp.py` +
`tests/conftest.py`) that stands up an ephemeral RabbitMQ **and** TimescaleDB
(via `testcontainers`), boots a real `JournalKeeper` actor against them, publishes
a `scada.params` sample to **`amq.topic`** (bridged to `ear_tx` by an
exchange-to-exchange binding), and asserts the message routes through the broker,
is consumed + decoded + persisted, and lands as a `gridworks.messages` row — then
tears both containers down. Adds `testcontainers` to dev deps and registers an
`integration` pytest marker; the fixtures self-skip when docker is unavailable.

**Why:** The unit suite deliberately skips `ActorBase.__init__` (constructs JK via
`__new__`), so nothing exercised the real boot → broker-consume → persist path —
the very path the `ServiceSettings` migration (`0b7c2e0`) changed, and where the
prod data-loss bugs lived. This is the first test that actually runs JournalKeeper
end-to-end against a real broker + real DB (Layer 2 of the layered-test-harness
design), and it doubles as the live verification of the tap-tier migration.
`scada.params` is the fixture because its row id (`message_id`) and timestamp
(`unix_time_ms`) are payload-fixed, so republish-until-landed is an idempotent
no-op (`on_conflict_do_nothing`), sidestepping the bind/consume race.

**What:** `src/gjk/config.py` — `Settings(GNodeSettings)` → `Settings(ServiceSettings)`.
Drop the GNode-only fields JK never used (`g_node_alias`, `g_node_id`,
`world_instance_alias`); make `service_alias: LeftRightDot = "d1.journal"`
first-class (overridable via `GJK_SERVICE_ALIAS`) and add
`service_name = "journalkeeper"` (the XDG path segment for logs/state). Scrub the
now-dead `GJK_G_NODE_PATH` plumbing from `template.env` (replaced with a
`GJK_SERVICE_ALIAS` comment) and from the local `.env`. Delete the tracked
`g_node.json` — a `ServiceSettings` tap has no GNode identity file to load.
Drive-by: fix a `test_journal_keeper.py` docstring that still claimed
`ActorBase.__init__` needs `g_node.json` on disk.

**Why:** JK is a *tap*, not a GNode — its actor was already `ActorBase`, but its
settings still inherited `GNodeSettings`, carrying GNode identity (and a
`g.node.gt.json` file) it never loads usefully. `ServiceSettings` is the gwbase
0.5.x tier for riding the rabbit + sema toolkit without GNode identity. This is
[OPS-386](https://linear.app/gridworks/issue/OPS-386) hub item #2 (`integrate-gwbase-sema-updates`, spoke
`gwbase-tier-migration`) — the last open remainder now that gwbase 0.5.2 is on
PyPI and the snapshot regen has landed. Sheds `g_node.json` entirely; logs land
under `state_dir("journalkeeper")`.

## 2026-06-11 — README: gwbase 0.5.2 + the vendored sema snapshot (`8a08ac8`)

**What:** README intro — note JK runs on `gridworks-base ≥ 0.5.2` and decodes
with a restricted, vendored Sema runtime at `src/gjk/sema`, generated from
`src/gjk/sema_seed_request.yaml` by the Sema snapshot toolchain (regenerate
via `scripts/regen_sema_snapshot.sh`); never hand-edit `src/gjk/sema`.

**Why:** the README predated the gwbase-0.5.x / sema-snapshot work
(`integrate-gwbase-sema-updates`, [OPS-386](https://linear.app/gridworks/issue/OPS-386)) — a new contributor had no pointer
to how JK gets its types or how to refresh them.

## 2026-06-10 — Snapshot: seed `bid` (current) alongside `atn.bid` (`d189ba7`)

**What:** Add `bid` to `src/gjk/sema_seed_request.yaml` and regenerate
`src/gjk/sema`. Pulls in `bid` + its dependency closure — notably the
`market_price_unit` / `market_quantity_unit` enums, **structurally via the bid
deps** (no `market.type.name` hand-patch). JK suite green (20 passed).

**Why:** the snapshot covered only the historical frozen `atn.bid`, so a current
`bid` message decoded as degraded. Seeding both keeps old S3 (`atn.bid`) and
current (`bid`) decoding strict. Per the [OPS-386](https://linear.app/gridworks/issue/OPS-386) design
(`integrate-gwbase-sema-updates`), which calls for both.

## 2026-06-10 — Update snapshot: new.command.tree effective-handle axiom (`fa27f1b`)

**What:** Re-run `scripts/regen_sema_snapshot.sh` against the now-current sema
dev. Tight 3-file delta — `new.command.tree/000.yaml`, the regenerated
`new_command_tree.py` (now enforcing `PrefixClosedHandles` over the effective
handle), and the seed index. Suite green at 20 passed.

**Why:** The prior snapshot regen (`d5d2fc7`) predated sema's
`new.command.tree/000` axiom rewrite (sema `668f00f`). This syncs JK to it so its
vendored copy matches sema dev. First real use of the new `regen_sema_snapshot.sh`
runbook — it worked end-to-end.

## 2026-06-10 — Regenerate sema snapshot from sema dev (`d5d2fc7`)

**What:** Rebuild `src/gjk/sema` cleanly via `sema snapshot prepare <seed>` →
`sema snapshot build --package-name gjk` from current sema dev (now carrying
`gw1.unit` **version 002**), replacing the hand-patched vendored snapshot. Drops
the vendored `tests/` (clears the long-standing `test_property_format.py`
failure), ships the round-trip gate + `samples/`, and removes the
`market.type.name` / `property_format.py` hand-patches. Broad diff (~67 files):
the snapshot was stale, so the regen also syncs JK to the [OPS-380](https://linear.app/gridworks/issue/OPS-380)
canonical-formatting landing, not just the 3 new units. Also adds
`scripts/regen_sema_snapshot.sh` (a one-command runbook wiring the gjk-specific
glue — seed path, `--package-name gjk`, the `output/sema` → `src/gjk/sema`
mirror — around the sema CLI) and a header pointer to it on the seed, so the
recipe isn't rediscovered by archaeology next time.

**Why:** First consumer of the merged sema snapshot-improvement ([OPS-380](https://linear.app/gridworks/issue/OPS-380) / PR
#21); part of [OPS-386](https://linear.app/gridworks/issue/OPS-386). The clean regen needed 3 `gw1.unit` members the persistors
hard-reference at class-definition time (`KilowattHoursX1000`, `DollarsX1000`,
`MilesPerHourX1000`), which had only ever been hand-patched into the old
snapshot. Those are now canonical in sema via the additive `gw1.unit/002`
(replays Joe's `jds/dollarsX1000` schema delta onto dev), so the regen carries
them honestly. **Green:** JK suite `17 passed`, round-trip OK on 35 samples.

## 2026-06-10 — Update gwbase (`828d0dc`)

**What:** Bump the `gridworks-base` dependency `>=0.4.0 → >=0.5.2` and `uv lock`.

**Why:** The `legacy_hack` (`2156a31`) overrides
`ActorBase.on_routing_key_parse_error`, a hook that exists only in gwbase 0.5.2.
Pinning 0.5.2 makes the override bind to the real base hook and lets the
previously-`skipif`-skipped fallback test run — JK suite now 8/8 green against
real gwbase 0.5.2. Independent of the JK sema-snapshot regen ([OPS-386](https://linear.app/gridworks/issue/OPS-386)), which is
deliberately not touched here.

## 2026-06-09 — JournalKeeper legacy_hack: persist pre-gwbase broadcast.* keys (`2156a31`)

**What:** Override `ActorBase.on_routing_key_parse_error` (the new gwbase
parse-error hook) so a routing key carrying a `broadcast` token — the
pre-gwbase LTN's `Dst="broadcast"` shape, which is not a valid GridWorks
envelope and which gwbase's parser raises on — is recognized and persisted
rather than dropped. The source alias comes from the wrapped body's
`Header.Src` (the legacy key has no from-alias slot), with a sentinel
fallback. Refactor the decode→persist path out of `dispatch_message` into a
shared `_persist_body(from_alias, body)` used by both the normal path and the
hack. Add unit tests for the broadcast path, the header-missing fallback, and
(skipped until the gwbase branch installs) the non-broadcast log+drop fallback.

**Why:** Live-testing against prod showed `broadcast.glitch` and
`broadcast.flo-next-hour-plans` silently dropped at the gwbase parse step — the
same data-loss class as the short-form `…to.s` keys, but one step earlier
(token[0] is not even a MessageCategory). The durable fix removes the hack at
the LTN source (scada design 'ltn-sends-gw-wrapped'); this `legacy_hack` is kept
**permanently** so historical and replayed `broadcast.*` data still loads.
Depends on the gridworks-base on_message parse-error hook (design
'must-accept-current-ltn-messages') and merges only once that publishes.

## 2026-06-09 — Fix report.event & layout.lite custom-persistor signatures (`3ac3749`, merged `5cd5199` / PR #162)

**What:** Add the `time_received: datetime` parameter to
`ReportEventPersistor.persist_v002/v003` and
`LayoutLitePersistor.persist_v007…v013` so their signatures match the
dispatch seam, which calls every custom persistor as
`persist_vNNN(from_alias, time_received, payload)`
(`sema_message_persistor.py:152`). The two persistors key their id off the
payload's `message_id`, so they accept `time_received` without using it. Add
a real-signature regression guard
(`test_every_custom_persist_method_accepts_time_received`) that asserts each
real custom persistor's `persist_vNNN` third positional param is
`time_received` (the existing seam test used a `MagicMock`, so it could not
catch un-migrated real signatures). Drive-by: ruff removed an unused
`from typing import List`.

**Why:** PR #160 (`fa08423`, 2026-06-07) threaded `time_received` through the
seam but migrated only the `flo.params.house0` and `weather.forecast`
persistors — `report.event` and `layout.lite` were missed. Every live
`report.event` therefore raised `TypeError: persist_vNNN() takes 3 positional
arguments but 4 were given` and was dropped; because `report.event`'s
`additional_db_operations` is what populates `readings`/`reading_channels`,
the telemetry write path has been broken on `dev` since 2026-06-07. Found by
live-testing the updated JournalKeeper against the production broker into a
fresh local `gw_data` DB. Verified: `pytest tests/` → 17 passed (the 4 new
guard cases fail without this fix).

## 2026-06-07 — Resolve gw_data from PyPI instead of local path source (`3631471`, merged `21e5895` / PR #161)

**What:** Remove the `[tool.uv.sources] gw_data = { path =
"../gridworks-data/" }` override from `pyproject.toml` and relock so
`uv.lock` pins `gw-data 0.3.0` from the PyPI registry. (Branch
`jm/gw-data-from-pypi`.)

**Why:** The local path source resolved gw_data from a sibling checkout,
which works on a dev machine but breaks CI: `tests.yml` runs `uv sync
--all-extras --all-groups --locked`, and in CI only this repo is checked
out — there is no `../gridworks-data`, so the locked sync failed before
tests could run. Now that gw_data is published
(https://pypi.org/project/gw-data/, 0.3.0), the dependency
`gw_data>=0.3.0` resolves from PyPI in both CI and local installs.
Verified: `uv sync --locked` resolves and `pytest tests/` → 13 passed.

## 2026-06-07 — custom persistors: deterministic (uuid5) message ids (`fa08423`, merged `af06ef0` / PR #160)

**What:** Route the `flo.params.house0` and `weather.forecast` custom
persistors through a shared `default_message_id(from_alias, type_name,
time_received)` helper (new, in `message_persistence_info.py`) instead of
`uuid.uuid4()`. Thread `time_received` through the dispatch seam
(`SemaMessagePersistor.persist_message` → `custom_fn(from_alias,
time_received, payload)`) and update both persistors' `persist_vNNN`
signatures accordingly. Adds `tests/test_custom_persistor_idempotency.py`
(hermetic: id determinism per persistor + a dispatch-seam regression guard).

**Why:** `57f5340` added the two custom persistors minting `messages.id`
with `uuid4()`, which dodges the `(timestamp, id)` dedupe and **duplicates
the `messages` row** on any re-import — re-introducing for these two types
the exact bug `7308766` fixed for the default path. The custom persistors
couldn't compute the deterministic id because the dispatch never passed them
`time_received`, hence the seam change. The shared helper means a future
third custom persistor can't reintroduce the gap. No schema/model change, no
sema version bump; the `reading.message_id → messages.id` provenance link is
preserved and now deterministic. See
`designs/custom-persistor-idempotency.md` (design since shipped + removed).

## 2026-06-05 — merge jm idempotent-msg-id + importer-robustness PRs (`0e51f9d`, `968216a`)

**What:** PR #157 (`jm/idempotent-msg-id`) and PR #158
(`jm/importer-robustness`) merged onto the integration branch. No new
source beyond the already-logged feature commits — #157 carries `7308766`
(deterministic uuid5 ids) + `4c437ae` (its test); #158 carries `56d2455`
(empty-date guard + log-and-continue).

**Why:** Recorded here only so the branch HEAD (`968216a`) resolves to a
changelog entry. The substance lives in the three feature-commit entries
below; these are the PR merge bubbles, no behaviour change of their own.

## 2026-06-05 — flo.params.house0 + weather.forecast use the pseudo-channel pattern (`e45f197`)

**What:** Reworked `flo_params_house0_persistor.py` and
`weather_forecast_persistor.py` so both follow one division of labour with
`pseudo_channels.py`: **`LayoutLitePersistor` syncs the registered
pseudo-channels into the DB; every other persistor queries the
pseudo-channels back out of the DB and writes readings against them**
(comment in `pseudo_channels.py` rewritten to state this). Also comments
out `new.command.tree` in `MSG_CREATED_AT_FIELDS_MS` until that type
decodes correctly in SEMA.

**Why:** `57f5340` introduced the two custom persistors but each managed
its own pseudo-channel registration inline, duplicating the channel-sync
logic LayoutLite already owns and risking divergent channel rows. Routing
all registration through LayoutLite and making the readings-persistors
read-only consumers of the channel table makes pseudo-channel identity
single-sourced. `new.command.tree` was emitting under a broken SEMA shape,
so it's parked rather than persisted half-formed.

## 2026-06-05 — Fixed a bad SEMA merge (`95d3b89`)

**What:** Removed two stray lines from `src/gjk/sema/enums/__init__.py`.

**Why:** The sema-snapshot merge folded into `57f5340` left a duplicated /
dangling enum re-export in the generated `__init__.py`. Trimmed by hand to
restore a clean import surface; self-corrects on the next `sema snapshot
build`.

## 2026-06-05 — Custom persistence for flo.params.house0 and weather.forecast (`57f5340`)

**What:** Adds `FloParamsHouse0Persistor` and `WeatherForecastPersistor`
and registers them in `SemaMessagePersistor.custom_persistor_lookup`
(keyed by `target_message_type`), joining `LayoutLitePersistor` and
`ReportEventPersistor`. Both new persistors declare their own
`PseudoChannel`s (e.g. `forecast-ws`, `forecast-oat`) and fan their
payloads out into `gw_data` `readings`. Carries a sema-snapshot regen
(drops the `weather` v000 type, `non.empty.string` / `positive.int.as.str`
formats, and the `market.type.name` enum; adds `gw1.unit/002`) plus an s3
importer date-range widening (`2026-01-09 → 2026-06-01`).

**Why:** `flo.params.house0` and `weather.forecast` carry telemetry that
belongs in `readings` keyed by channel, not as opaque JSON blobs in
`messages` — the default persistor can't shape that, so each needs a custom
handler the way `report.event` already has one. Registering them in
`custom_persistor_lookup` means `all_known_message_types()` now binds and
decodes them automatically. The snapshot regen is the vocabulary catching
up to the types these persistors decode. (The pseudo-channel ownership in
this commit is then cleaned up in `e45f197` above.)

## 2026-05-29 — test deterministic uuid5 message ids (`4c437ae`)

**What:** Add `tests/test_uuid5_message_id.py` + a `tests/data/` fixture (a real
captured `gridworks.ack` S3 object). Asserts `persist_message_default` mints a
deterministic `uuid5` — same `from_alias|type|persisted_ms` → same id (matches
the explicit formula), and a different `persisted_ms` → a different id. Hermetic
(no DB/AWS; persistor built via `__new__`).

**Why:** locks in the idempotency guarantee from `7308766` so a re-imported date
stays a true no-op.

## 2026-05-29 — s3 importer: empty-date guard + log-and-continue (`56d2455`)

**What:** `s3_message_importer.py` — (A) `page.get("Contents", [])` so an
empty/missing date folder no longer `KeyError`s; (B) the per-message failure
path `continue`s instead of `return`ing, so one bad object no longer aborts the
whole run.

**Why:** a `Feb 1 → present` backfill will hit empty days (A) and the occasional
undecodable object (B) — either currently kills the importer mid-run. Lifted from
`jm/s3_hack` as a standalone PR for Joe; the C/E/F items and the
`s3_analytics_import` wrapper are intentionally **not** included.

Adds hermetic `tests/test_s3_message_importer.py` (no AWS/DB): A — a page with
no `Contents` yields nothing (no `KeyError`) + a positive parse; B — driving
`main()` with fakes where every download fails, asserting **both** messages are
attempted (the loop `continue`s rather than `return`ing; pre-fix this would be 1).

## 2026-05-29 — deterministic uuid5 message ids for idempotent re-import (`7308766`)

**What:** In `sema_message_persistor.py`, `persist_message_default` now derives
the message `id` as `uuid5(MESSAGE_ID_NAMESPACE, "{from_alias}|{type}|{persisted_ms}")`
instead of `uuid4()` when there is no `MSG_ID_FIELDS` id; `time_received` is
threaded into the default persistor and the `persist_message` dispatch is
restructured; drop the now-unused `Callable` import.

**Why:** `uuid4()` made re-importing a date **duplicate** rows for any type
without a deterministic id (most types) — the `(id, timestamp)` PK +
`on_conflict_do_nothing` can't dedupe a random id. The S3 filename triple is
unique per object, so `uuid5` over it makes re-import a true no-op. No
schema/model change. Lifted from `jm/s3_hack` as a standalone PR for Joe — the
importer A–F changes and the `s3_analytics_import` wrapper are intentionally
**not** included here.

## 2026-05-29 — fix bug (`b19e8c6`) — export MarketTypeName from sema enums __init__

**What:** Add `from gjk.sema.enums.market_type_name import MarketTypeName` and
`"MarketTypeName"` to `__all__` in `src/gjk/sema/enums/__init__.py`.

**Why:** `49c7cb3` vendored `market_type_name.py` and pointed
`property_format.py`'s lazy import at `gjk.sema.enums`, but the generated
`__init__.py` re-export was dropped during the snapshot restore — so
`from gjk.sema.enums import MarketTypeName` raised `ImportError` the moment a
`market.slot.name` value (e.g. inside an `atn.bid`) was validated. Adding the
re-export unblocks decoding `atn.bid` / any `market.slot.name`. Self-corrects on
a clean `sema snapshot build` (the generator emits the export).

## 2026-05-29 — Add market type name (`49c7cb3`)

**What:** Vendor the `market.type.name` enum into the gjk sema snapshot —
`definitions/enums/market.type.name/000.yaml` + generated
`sema/enums/market_type_name.py` — and point `property_format.py`'s
`_market_type_name_enum()` lazy import at `gjk.sema.enums` (was the un-vendored
`sema.runtime.enums`).

**Why:** The `market.slot.name` format's validator (`is_market_name`) needs the
`MarketTypeName` enum, but that's an axiom/validator dependency the `$ref`
closure can't see (formats can't reference vocabulary), so `sema snapshot
prepare` never pulled it — leaving the snapshot importing a non-existent
`sema.runtime` and crashing the importer (`ModuleNotFoundError`) the moment an
`atn.bid` / `latest.price` (both `$ref` `market.slot.name`) is decoded. Seeding
the enum + fixing the import lets those types decode. Deeper fixes — threading
`import_root` through the format generator, and whether a format may reference an
enum at all — are tracked separately. (An earlier two-mode CLI / uuid5 /
take-everything exploration was reverted and is not part of this commit.)

## 2026-05-28 — add back accidentally deleted s3 message importer

**Why:** `src/gjk/s3_message_importer.py` (Joe's S3 event-store → `gw_data`
backfill importer) was lost when `6f93126` ("drop the legacy named_types
cluster") removed it; it survived on `jds/db_v2`. Restored **verbatim** onto
`jm/db_v2` so it's present in jm's PR in working form *before* any change —
the APIs it depends on (`gjk.sema.SemaCodec`/`SemaType`,
`SemaMessagePersistor.all_known_message_types()` / `persist_message()`) still
resolve on this branch. Deliberately unmodified: a two-mode CLI variant
(explicit date-range + rolling N-day-delayed) will be added as a *separate*
module so Joe's original stays his.

## 2026-05-27 — get ci tests working

**Why:** Stage 2 deleted `Makefile`, but `.github/workflows/tests.yml`
still called `make venv` / `make dev` / `make test` — CI broke on the
first push with `make: *** No rule to make target 'venv'`. Replaced
with `uv sync --all-extras --all-groups --locked` + `uv run pytest`.
The `--all-extras` is load-bearing: gjk's pyproject splits dev deps
across `[project.optional-dependencies]` (where pytest lives) and
`[dependency-groups]`; `--all-groups` alone doesn't pull pytest.
Matches gwwf's working pattern; switched `Install uv` to the official
`astral-sh/setup-uv@v6` action while at it.

## 2026-05-27 — minor script added (point_at_prod_observe.py)

**Why:** Companion to `point_at_dev_hack.py`, narrower scope: bind
catch-all on prod broker, count distinct `type_name`s seen over a
fixed window, exit. Used to take an inventory of what journalkeeper
actually receives on prod — the data behind the
"What gjk stores (and doesn't)" section of
`wiki/gridworks-journalkeeper/executor/primary.md` (3-tier breakdown:
stored / degraded / routing-key-rejected). Same temporary-scaffolding
shape as the dev runner; both promote to a library helper when the
test harness lands (see findings F-005). Generic regex-based
password redaction in the URL log line — never hardcode the secret
as a literal even for masking purposes.

## 2026-05-26 — dev-rabbit integration scaffolding

**Why:** Closing out the Stage 1 refactor surfaced a few discrete
chunks that travel together as "post-port polish + a working dev-test
runner":

- **README + template.env rewrite, Makefile delete.** The old
  README/Makefile assumed pre-0.4.0 gwbase + the in-tree
  `weather_service.py`; the env template pointed at the wrong
  postgres port and used `<PASSWORD>` placeholders inconsistently.
  The new README documents the gw-data-pg + dev-rabbit recipe; the
  env template aligns with gridworks-data's port-5433 default and the
  gw_writer role.
- **`scripts/point_at_dev_hack.py`** — the catch-all dev consumer
  used to verify the 2026-05-26 gwwf→gjk weather flow on dev rabbit.
  Binds catch-all on `_consume_exchange`, wraps `dispatch_message` to
  log + capture each body, try/excepts around persistence so receipt
  stays visible if the persistor breaks. Companion to gwwf's
  hack-fictitious mode (now reverted there; F-002 in
  `research/findings.md`). Promote to a library helper
  (`gjk.testing.catchall_runner`) when the harness lands.
- **`g_node.json`** — synthesized dev identity (`d1.journal.dev.…`).
  Transient: gjk is **not** a GNode actor, so this file exists only
  because gwbase 0.4.x's `ActorBase.__init__` requires GNode identity
  fields on disk. Removed once
  [`wiki/gridworks-base/executor/actors.md`](../gridworks-base/executor/actors.md) §5.5
  lands the `ServiceSettings` split (gwbase 0.5.0). A `_note` field in the JSON itself
  captures the same reason for anyone who finds the file before
  reading the wiki.
- **`sema_seed_request.yaml` → `src/gjk/sema_seed_request.yaml`.**
  Same move as gwwf's: snapshot-adjacent in the package, outside the
  regen-managed directory. Proposed sema-wide convention so consumers
  don't litter their repo roots.
- **`journal_keeper.py` + `tests/test_journal_keeper.py` micro-tweaks**
  — small polish that fell out of the integration test (no behaviour
  change to the live AMQP path).

The integration test that motivated this scaffolding (22 weather
messages flowing gwwf → weathermic_tx → ear_tx → JournalKeeper →
`messages` table) is captured in detail at
`wiki/gridworks-journalkeeper/research/findings.md` (F-001 through
F-007) — including the harness recipe this `point_at_dev_hack` is a
template for.

## 2026-05-26 — drop the legacy named_types cluster (Stage 2)

**Why:** Stage 1 ported `journal_keeper.py` onto `SemaCodec +
SemaMessagePersistor`, which made the entire `gjk.named_types` /
`gjk.old_types` / hand-rolled SQLAlchemy `gjk.models` cluster
unreferenced by the live path. The live path now goes
`journal_keeper → sema_message_persistor → {layout_lite_persistor,
report_event_persistor} → gw_data.db.models (sibling) + gjk.sema.*
(snapshot) + gjk.pseudo_channels + gjk.message_persistence_info +
gjk.config`. Everything else in `src/gjk/` was dead weight — a
mutually-dependent legacy island the live path doesn't touch.

Specifically removed: `codec.py`, `property_format.py`, `utils.py`,
`weather_service.py` (ported to gridworks-weather-forecast),
`journal_keeper_hack.py`, `s3_message_importer.py`, `named_types/`,
`old_types/`, `type_helpers/`, `first_season/`, `models/`, `enums/`.
The sema snapshot under `gjk/sema/` stays — that's the live decode
+ DB-shape vocabulary.

This closes the divergence between the live AMQP path and the
backfill path that Stage 1 started to converge: now both go through
the same sema runtime + sibling-repo SQLAlchemy models, and there's
no second copy of message decoding floating in the codebase.

## 2026-05-25 — Add weather (sema snapshot refresh: weather v000)

**Why:** gjk consumes types via
`SemaMessagePersistor.all_known_message_types()`, so a type doesn't
become consumable here until it lands in gjk's local sema snapshot.
With `weather` v000 in the sema repo (alongside two new format words
`non.empty.string` and `positive.int.as.str`), the snapshot needed
regenerating here so the live AMQP bind picks up `weather` and the
persistor knows how to decode + store it. The incidental changes to
`channel.readings/002`, `gw1.tank.temp.calibration.map/000`, and
`relay.actor.config/002+003` are the regen reaching coherence with
the new format words — sema's reverse-dependency closure refreshes
those so existing types stop hand-rolling what the format word now
expresses. Removing `types/gw1_tank_temp_calibration_map.py`
(hand-impl) was part of the same coherence pass; the regenerated form
supersedes it. No live-path code changed — the actor binds the new
type automatically.

## 2026-05-23 — drop obsolete tests; add JournalKeeper smoke tests

**Why:** Most of the existing test suite (`tests/types/`,
`tests/old_types/`, `tests/enums/`, `tests/test_utils.py`) mirrored
modules that the next stage of this refactor deletes. Keeping them
green would have meant either rewriting them against gridworks-base
0.4.0 (wasted effort, since the source files go shortly) or excluding
them with sentinel markers (noise that has to be cleaned up later).
`src/gjk/sema/tests/test_property_format.py` came out for a different
reason: it's a vendored copy of canonical sema's own format-validation
tests; tests for type definitions belong with the type definitions in
`sema/`, not duplicated in every consumer. `src/gjk/__main__.py` +
`tests/test_main.py` were an empty click stub plus a test that
confirmed the stub exited 0 — neither carries any real contract; a
real actor entry point will land with Stage 5's dev-stack smoke. The
new `tests/test_journal_keeper.py` covers the actually-load-bearing
contract — that `dispatch_message` decodes JSON, routes well-formed
SemaTypes to the persistor, swallows malformed JSON without raising
(the live actor must keep running), and skips degraded SemaTypes.

## 2026-05-23 — port journal_keeper.py to SemaCodec + SemaMessagePersistor

**Why:** The live AMQP path and the S3 backfill path were diverged.
The live path used a hand-maintained 18-handler `if/elif` over
`gjk.named_types`; the backfill path (Joe's `s3_message_importer.py`)
already used `SemaCodec.from_dict` + `SemaMessagePersistor`.
Converging both onto the single parse + persist path eliminates the
divergence, lets new types flow through with zero code edits here
(the persistor's `all_known_message_types()` becomes the only source
of truth for what gets bound and persisted), and matches the
construction shape Joe already established. `ActorBase` rather than
`GridworksActor` is the correct base by definition: journalkeeper is
not a GNode actor on the grid — it doesn't participate in
heartbeat/time-coordinator semantics, just persists what crosses the
broker. The in-file S3 utilities went away because
`s3_message_importer.py` does that job; keeping two copies is the
divergence problem in miniature.

## 2026-05-23 — align pyproject with gridworks-base 0.4.0

**Why:** Foundation for the journal_keeper port. The new pika-native
`ActorBase` / `RoutingEnvelope` shape this refactor consumes ships in
gridworks-base 0.4.0; pinning that here was the prerequisite to
landing the port. 0.4.1 / 0.4.2 are failed CI publish attempts with
no functional change — 0.4.0 is what's actually on PyPI. The
hatchling + py3.12-3.14 + classifier choices mirror what
gridworks-base itself uses, so the two repos compose without
toolchain surprises. Lint / style config changes were intentionally
kept out of this commit so the diff is the minimal functional change
needed to consume the new base.
