# Changelog

A reverse-chronological log of WHY we made each commit **in the
`gridworks-data` code repo**. The matching git commit (in
`gridworks-data`) holds the WHAT (the diff). Each entry's date and
one-line title mirror the corresponding code-repo commit.

This changelog does NOT track wiki edits — those live in the wiki
repo's git history.

Newest at the top.

## 2026-12-03 — update README re channels (#20)

Commit `ec1f272`.

A reader querying the journal DB for one channel over months found the
readings split across several `reading_channels` rows (a layout rename,
spruce's resistive elements on 2026-10-25) and read it as "channel names
change". The join key, `reading_channels.channel_id`, was documented
only in the web-backend and journalkeeper specs. The README now states
the rule beside the other queries, with the spruce query validated on
prod, and points at the queries file by its real name.

## 2026-11-22 — The hourly weather columns read the station, then the gridpoint, then the forecast (`beb5147`, jm/hourly-weather-columns, OPS-630)

**Why:** `calc_hourly_data`'s `oat_f` and `ws_mph` read the house's own
`forecast-oat` and `forecast-ws`, a forecast standing in for an
observation. The weather GNode's observed channels are in the journal
from 2024-10-01 (OPS-603, OPS-688): KMLT's temperature and wind, and the
model gridpoint's temperature, wind and irradiance. The columns are now
the station's hourly observation, the gridpoint's where the station has
none (KMLT's dark weeks), and the forecast only where neither exists;
`oat_source` and `ws_source` name the channel each hour's value was
read from, so the fallback is visible in the table and the hourly CSV;
`ghi_w_m2` is the gridpoint's irradiance. The weather GNode alias and
the channel names are constants in the function with a note naming the
missing word (a house-to-station binding). Migration `e3f5a7b9c1d2`
appends the three columns to `cached_hourly_data` and drops the
function before re-creating it, since its return table changes; the
`hp_kwh_el` migration drops it too, so a chain upgraded from before it
no longer fails on the changed return type. The boundary test gains the
weather GNode's channels across its three hours.

## 2026-11-22 — .gitignore: temporary.env (`4047d0e`, jm/ignore-temporary-env)

**Why:** `temporary.env` is where the journal DB's role credentials sit
on a laptop for a hand-run migration or backfill. Ignored, so it can
never be staged and the working tree reads clean while it exists.

## 2026-11-22 — hp_kwh_el is the sum of the heat pump units the house has (`849cebc`, jm/hp-kwh-el-without-idu, OPS-630)

**Why:** `calc_hourly_data` summed the indoor and outdoor unit power, so a
house whose heat pump has no indoor unit had no `hp_kwh_el` at all: elm's
Arctic, from the 2026-10-28 roll, has only `hp-odu-pwr`, and the column
was null for every hour, which the hourly electricity view shows as
zero. The column is now the sum of whichever units reported, null only
when neither did. The boundary test's third hour drops the indoor unit
and expects the outdoor unit's energy; it fails on the plain sum.
Migration `d2e4f6a8b0c1` re-creates the function; elm's hours since
2026-10-25 are refilled by hand.

## 2026-11-22 — update README (`b7bdc22`, jm/readme-hourly-refresh, OPS-630)

The README gains "The cached hourly table".

**Why:** `cached_hourly_data` had two fillers and no documentation of
either: the 30-minute TimescaleDB job over the last two days, and
`refresh_all_cached_hourly_data.py` for everything older, whose only
account was its docstring. The OPS-630 migration is the first of several
that change `calc_hourly_data` behind the job's window (the weather
columns are next), and each needs the backfill after it, so the README
now says what the table is, what fills it, how to run the backfill and
when it is required.

## 2026-11-21 — The hourly functions read each reading's unit from unit_scale (`26aa0e5`, jm/hourly-unit-scale, OPS-630)

**Why:** `calc_energy_1hr` and `calc_hourly_data` selected readings by a
unit literal, so a channel in the other enum or the other era fell out
of its column: Maple's derived `primary-flow`, every house's tank depths
before 2026-01-09, and hp, dist and store temperatures after the
2026-10 roll. Both now join `readings` to `gridworks.unit_scale` on
`(unit_type, unit)`, select by channel name and quantity, and convert
through `gridworks.in_unit`; no unit literal remains. A migration
creates `in_unit`, re-creates `retrieve_readings_1s` and both functions
after `unit_scale` (the 2026-06 migration stops creating the two
functions), with the return tables unchanged.

The one-second reader gap-filled each `(channel, unit)` series on its
own and held a series' last value to the end of the window, so once
both spellings of a channel are read, a retired row's last reading was
averaged with the live row's for the rest of the window: on a seven-day
window oak's `dist_kwh` came out three times the old function's over
three days. The old function had the mirror fault unseen: after a
house's roll its one spelling went quiet and the stale value stood in
for the live one, so the post-roll hourly energies on prod are stale,
not empty. The reader now returns one row per channel per second, the
lineage's latest reading with that reading's unit, so a row's last
value stops at the next row's first reading.

Verified by an old-versus-new diff over every hour in `tsdb_tap`, with
beech's two boundary windows and a Maple window copied from prod: old
and new agree wherever the old literal matched a live series, the new
fills the empty hours, and the only hours that differ are the roll-night
glitch windows (executor `data-glitches.md`) and hours the old function
filled from a stale series. A local test runs one house across a unit
boundary with the temperatures stepping at the boundary; it fails on
the old bodies and on the per-series reader.
`refresh_all_cached_hourly_data.py` takes its window from the command
line and deletes each day before inserting it; the table has no key, so
the insert-only loop would have doubled every hour it refreshed.

A second pass read the change against every boundary kind in prod's
channel table: 30 more house-hours in `tsdb_tap` (the January rename at
oak and fir, maple's `primary-flow`, each house's real October roll,
the straggler hour each old row has a day later), 61 house-hours
diffed, no fault. The test's third hour steps the new-era series again
after the boundary, so a retired series extended through the hourly
aggregate's LAG and LEAD past its end fails that hour. The refresh
over a full day of six houses on the tap took 5.8 s.

## 2026-11-16 — unit_scale: what a reading's stored integer means, per unit enum value (`150ab92`, jm/hourly-unit-scale, OPS-630)

**Why:** the hourly functions select readings by a unit literal, so a
channel recorded in one unit enum and the same channel recorded in
another (Maple's derived `primary-flow`, the tank depths before
2026-01-09, the hp and dist temperatures after the 2026-10 roll) fall
out of the hourly columns. `gridworks.unit_scale` gives every value of
`gw1.unit` and `spaceheat.telemetry.name` its `gw1.quantity`, base unit
and scale, so the functions can join on `(unit_type, unit)` and select
by quantity. The quantity is the vocabulary's: the snapshot grows by the
two published projection words and the generator calls their
`project()`. Base unit and scale are read off the value's name with a
hand-kept map, since no sema word states them yet. The migration
creates and fills the table; `scripts/write_unit_scale.py` rewrites it
after a snapshot regen; the test asserts every enum value and every
`(unit_type, unit)` pair the journal records today resolves to a row.

## 2026-11-16 — calc_energy_1hr: the repo states the deployed primary-flow unit filter (`32e07a2`, jm/hourly-unit-scale, OPS-630)

**Why:** on 2026-10-26 the production function was edited in place to
`unit IN ('GpmTimes100', 'GpmX100')` for `primary-flow`, so Maple's
derived flow channel (`GpmX100`) fed `hp_kwh_th` (OPS-608). The repo
file kept the single literal. Compared against `pg_get_functiondef` on
prod on 2026-11-16: this one clause is the only difference in either
hourly function. The journal-DB rule is one SQL script in the repo, so
the file catches up before the unit join replaces every literal.

## 2026-11-01 — Hand SQL: the forecast rows journaled before bundle-keyed ids (`f766fb9`, PR #16 `ffc1d53`, OPS-622)

**Why:** the journal kept the weather service's `gw.weather.forecast`
001 rows under an id of sender, type and created time, one bundle an
hour; the journalkeeper now keys those rows with the bundle name, and an
eventstore load re-journals the same sends under that id. The script
deletes the old-id rows so the load holds one row per bundle per hour,
and refuses to run again once bundle-keyed 001 rows are present. Run on
tsdb_tap and then production on 2026-11-01; the run is recorded on the
journal-DB page in gridworks-infra.

## 2026-10-25 — reading_channels.channel_type: from TypeNames and `gjk.pseudo` to gw.channel.kind values (`jm/channel-type-synth-to-derived` 70900cb, OPS-542)

**Why:** the column held three sema TypeNames and the marker `gjk.pseudo`,
which covered four different things; the journalkeeper now writes
`gw.channel.kind` values. The rows already in the journal are renamed by
the hand-run script `src/gw_data/db/scripts/misc/channel_type_to_kind.sql`:
the TypeNames one to one (a `synth.channel.gt` row is a DerivedChannel,
the list's name before layout.lite 007), `gjk.pseudo` split by unit type
(outside `gw1.unit` is StateMachine) and by the persistors' names under
it, and the weather GNode's observed rows taking WeatherObserved and the
record's Id as `channel_id`. It opens a transaction, prints the before and
after distributions and any uncovered row, and leaves COMMIT to the
operator; it runs on `tsdb_tap` first, then once on production, both
operators consenting. There is one journal DB, and a data rewrite that
runs once is a script, not an alembic step (alembic is for schema); the
alembic revision `a9e2c4d6f8b1` committed earlier today as `c0c0620` is
reverted.

## 2026-10-23 — reading_channels.channel_id: the layout's channel Id as a column (`b0cea6d`, PR #15, `gw_data` 0.8.0, OPS-618)

**Why:** a row's primary key is a surrogate, and the readers need the
lineage: a renamed channel (oak's `vdc-relay1` becomes `vdc-relay` in
layout 013 under the same Id) is two rows with two names, and a unit
change under one name is two rows with two Ids. `channel_id` is the
layout's channel Id for the row's (terminal asset, name, unit), NULL on a
state-machine pseudo row and on a unit history gave no Id of its own.
Migration `f7c3d1a2b4e5` adds the nullable indexed column and applies a
map (row id to channel_id) from the csv beside it, failing loud on any
non-pseudo row the csv does not cover. The map comes from
`scripts/channel_id_backfill_map.py`: tlayouts `jm/spruce` first, then
tlayouts `main`, then the newest journaled layout.lite that declares the
pair, regenerated against the live table right before the migration runs.
Of 1,817 rows, 918 have a `channel_id` other than their primary key: the
rows minted before the Id rule, whose ids are uuid4s no layout names.

## 2026-10-21 — house_operating_status: the current operating status of each house (`32c8164`, PR #14, `gw_data` 0.7.0)

**What:** a `house_operating_status` table, one row per TerminalAsset
keyed on its GNodeId: the latest `gw.house.operating.status` word for
the house, verbatim, with the scada alias, the word's name and version,
the journaled message it came from, the sender's `CreatedMs` as
`created_at`, and a `source` column that says whether the scada sent
the row or gjk derived it from the layout and snapshot of a house still
on the old scada code. Migration `d4a7c9e1b2f3`; `gw_data` 0.7.0. Both migration tests now
walk to head and back below their own revision first, so they pass in
any order.

**Why:** the dashboard summary nests the operating status, and the
status word is sent on change only, so a reader wants the latest row by
key and never a window over `messages`; the same shape as `layouts`.
The `source` column is for operators: the dashboard reads the payload
either way, and retiring the old scada code deletes the derivation and
leaves every row `scada` (OPS-473).

## 2026-10-20 — layouts: the current layout of each terminal asset (`0b938ca`, merged to `main` by PR)

**What:** a `layouts` table, one row per TerminalAsset keyed on its
GNodeId: the latest layout word the journal has seen for it, verbatim,
with the sender, the word's name and version, the journaled message it
came from and the sender's clock (`sent_at`). Model `LayoutSql`,
migration `b7d2e4f6a8c1`, a migration test, `gw_data` 0.6.0. The
retire-installations test now starts from an empty chain so it holds in
any test order.

**Why:** every reader of a house's layout scanned the `messages`
hypertable for the newest `layout.lite`, with no honest time bound
since a scada sends it once per run. The row is a key lookup. gjk
writes it the way it writes `g_nodes` from the registry's forest, and
the terminalasset registry's layout bundle fills it when that exists.

## 2026-10-15 — retire installations: customers, installers and installations leave journaldb (`4faa726` on `jm/retire-installations`)

What: migration `e5a1c2d3f4b6` re-keys `user_installation_roles` from
`installation_id` to a plain `ta_g_node_id` (mapped through the g_nodes
projection, failing loudly on a role it cannot map) and drops the three
tables; the three models go, the roles model follows, the dev seed seeds
the LTN and TA g_nodes per house and nothing about a person. First
tests in the repo: the migration chain on a testcontainers TimescaleDB,
the re-key, model-versus-head drift, and the downgrade. `gw_data` 0.5.0.

Why: OPS-473, second spoke. The households are in the private customer
store; the analytics database hands out read credentials and must hold
nothing about a person. The JSONB layout, params and ops copies are
deleted rather than moved because the journal's words hold the first
two and alert state belongs to the alerting rework.

## 2026-10-15 — gwpii: seed from journaldb, dev households, optional contact fields (repo `gridworks-pii`, `f3a2139`)

What: customer email and phone and the installer's contact fields are
optional in the baseline. `gwpii.seed.journaldb` plus
`scripts/seed_from_journaldb.py` move the six households out of
journaldb with a row-level check; `gwpii.seed.dev` plus
`scripts/seed_dev.py` fill a development store with deterministic bogus
households; `docker-compose.yaml` runs that store on 5441. Tests cover
both seeds against a fake journaldb schema.

Why: the real rows have no email for five of six customers and a bare
string for the installer, so the shape follows the data; the baseline is edited rather than
migrated because the store held no rows and was rebuilt on the box. journaldb's
`installations.g_node_id` is the LeafTransactiveNode's id; the seed
maps it to the TA GNodeId through the layouts, cross-checked with the
registry. The dev seed exists so the dashboard and the retire step can
be exercised end to end without a real person in any dev database.

## 2026-10-15 — gwpii package skeleton: pii schema, baseline migration, add-customer CLI (repo `gridworks-pii`, `3ab8da5` on `jm/pii-skeleton`)

What: the private `gridworks-pii` repo opens with the `gwpii` package
(SQLAlchemy models for the `pii` schema, pydantic records, alembic
baseline), partner-label minting, and the `gwpii` CLI with
`add-scheme`, `add-customer` and `show`. Tests run against a
testcontainers Postgres: a customer round-trips, a second
`add-customer` for the same TA GNodeId is refused, labels never repeat,
and the baseline migration matches the models.

Why: the first spoke of OPS-473. Customer PII and the customer-to-house
link leave journaldb for a store that is outside the production system:
never on the broker, never a sema word, reachable only by the operator
CLI over a tunnel. The TerminalAsset GNodeId is the only anchor; the
partner label is the only name a partner ever sees. Box and seed from
journaldb follow once the package works locally.

## 2026-09-14 — README: the database is observability, never a control dependency (`28a144b`; PR #10 merge `1b1d79c`)

**Why:** A design for automated house-parameter fitting was about to
have the LTN's estimator read the journal DB, which would make
production depend on the analytics database. The rule that production
keeps running when this database is down was held in people's heads,
not written where a newcomer to this repo would see it. The README now
states it standalone (repos do not cite the wiki); the canonical wiki
statement is `glossary.md` "Control plane vs. observability plane", with
matching invariants in the gridworks-data and journalkeeper executor
specs.

## 2026-09-01 — set refresh window to the 2024-10-13 ..2026-01-09 (`f0e3f28`)

Post-import step 2 for the eventstore back-fill: point
`refresh_all_cached_hourly_data.py` at the imported window so
`cached_hourly_data` covers it (step 1, the `readings_1hr`
continuous-aggregate refresh, was already run). The hand-edited-dates
pattern is kept deliberately; date-range parameterization is deferred
until the retention plans (OPS-503) settle.

## 2026-08-31 — patch release issue (`f2a0d6c`)

The release workflow's `setup-uv` post-job step errored ("Cache path …
does not exist") because the job installs nothing worth caching;
`enable-cache: false` removes the step. The scripts keep `gw_visualizer`
at 10 s (the target); prod runs a hand-set interim 2 min until the web
backend's `SET LOCAL` patches deploy — recorded in
`gridworks-infra/databases/journaldb.md`.

## 2026-08-30 — gw_alerts & gw_analyst roles; role timeouts; dev user setup with password = role name (`2574756`)

Every GridWorks consumer of the journal DB ships a working dev default
URL, and a default can only work if the dev container's passwords are
knowable. The interactive `1_db_user_setup.psql` left them to the
developer, so no repo could ship one. Also adds two read-only roles,
named by consumer like the existing ones: `gw_alerts` (gwalert) and
`gw_analyst` (people, ad-hoc analysis), each with a 2-minute statement
timeout; `gw_visualizer`/`gw_journalkeeper` get 10 seconds (long jobs
use `SET LOCAL statement_timeout` per transaction), and the database
gets `idle_in_transaction_session_timeout = 5min` for every role. Known gap: prod
`gw_visualizer` also holds UPDATE on `gridworks.users` (last login),
granted by hand; it belongs in an alembic migration here. `1_db_user_setup_dev.psql` creates
the five roles non-interactively with password = role name
(`gw_admin`/`gw_admin`, …) for the LOCAL container only; the interactive
script stays the production path. README states the convention and that
consumers' defaults (gjk, gwalert) assume it.

## 2026-08-06 — registry projection tables: drop position_points, add sent_at (`cb7f35c`, on `jm/remove-position-point-pii`, rebased onto main 2026-09-28)

One commit on `jm/remove-position-point-pii` (amended to fold both
changes into the single 0.4.0 migration `c3e8f1a9d2b7`); the sub-entries
keep the working narrative.

### sent_at on the registry projection tables

**What:** nullable `sent_at` (timestamptz) on `g_nodes` and
`connectivity_edges` — the registry's clock (the forest's `SendTimeMs`)
when the row's state was asserted.

**Why:** the per-row memory for the projection's do-not-regress guard
(gjk skips a write whose send time is older than what the row already
holds — the bootstrap-vs-live race and any out-of-order delivery). One
reviewed schema release instead of two back-to-back. (Precondition #2 of
the forest-projection deployment, OPS-386 item 5; the sender-time
design's consumer guard.)

### drop position_points: gw_data holds no position content

**What:** The `position_points` table
and the `g_nodes` FK go — the migration drops the constraint and the
table, keeping the opaque `position_point_id` column verbatim.
`PositionPointSql` and the vendored `position.point.gt` leave the
package; the snapshot regen also picks up `g.node.gt/006`. Version 0.4.0.

**Why:** gw_data is an analytics projection of the registry's bus
interface, and the bus never carries position content — plaintext never,
and ciphertext deliberately not either: the ears' immutable archives
would immortalize every ciphertext version, defeating key rotation, and
a leaked private key with no ciphertext to apply it to yields nothing.
No PII in the analytics database; authority is evident in the
gnr → gjk broadcast and code; the audit trail lives in the persistent
store. The projection keeps only the opaque id.
(Position-point-lifecycle design, OPS-488.)

## 2026-07-16 — Added UserInstallationRole to the index, and removed the lazy loading (#6) (`76cbccf`)

**What:** exports `UserInstallationRoleSql` from the models index; drops
the lazy-loading config on the relationship; 0.3.2. (Landed by PR
without an entry; backfilled from the diff.)

## 2026-07-01 — Support for importing and for hourly data calculation at the DB level (#5) (`0b7ba26`)

**What:** DB-level import support + hourly-data calculation (cached
hourly refresh scripts, visualizer-facing). (Landed by PR without an
entry; backfilled from the diff's shape — see the commit for detail.)

---

## 2026-06-07 — Add Release workflow to publish gw_data to PyPI (`0a41d0c`, merged `29194a1` / PR #4)

**Why:** gw_data had no publish pipeline and had never been on PyPI —
the only consumer (gridworks-journalkeeper) pulled it via a local
`[tool.uv.sources]` path (`../gridworks-data`), which works on a dev
machine but breaks journalkeeper's CI (`uv sync --locked` finds no
sibling checkout). To let downstream repos resolve `gw_data` from PyPI,
we need it published. This adds `.github/workflows/release.yml`, modeled
on gridworks-base's release workflow but trimmed to the PyPI path only
(no TestPyPI dev-release, no release-drafter): on a push to `main`,
`salsify/detect-and-tag` compares the pyproject version against existing
git tags and — only when the version is new — tags `vX.Y.Z`, builds, and
`uv publish`es to PyPI. Requires one repo secret, `PYPI_TOKEN`. First
publish (0.3.0) landed at https://pypi.org/project/gw-data/.

## 2026-06-05 — Bump version to 0.3.0

**Why:** Cut the first published release. 0.3.0 carries the prod-schema
changes below and is the first version pushed to PyPI, so downstream
repos can depend on `gw_data>=0.3.0` instead of a local path source.

## 2026-06-04 — Prod changes: private `gridworks` schema, `tsdb` database, superuser-free setup

**Why:** Make gw_data deployable on a managed Tiger Cloud instance (and
align local dev with prod). Three coupled changes:

- **Private schema.** All tables, enums, indexes, FKs, and the alembic
  version table move from `public` to a dedicated `gridworks` schema
  (`Base.metadata = MetaData(schema="gridworks")`; `alembic/env.py` gains
  `version_table_schema` + an `include_name` filter so autogenerate only
  tracks our schema; the initial migration is rewritten fully
  schema-qualified, with enums marked `inherit_schema=True`). Keeps our
  objects out of `public` on a shared managed server. New migration
  revision `1220f2f941dd` supersedes `fa719a767a1e`.
- **`tsdb` database.** The target DB is renamed `gridworks` → `tsdb`
  (Tiger Cloud's default database name), so the same connection string
  shape works locally and managed.
- **Superuser-free setup.** The single interactive `0_server_init.psql`
  is split into a numbered sequence runnable without superuser: a
  local-only `0_db_create`, then `1_db_user_setup` /
  `2_db_schema_setup` / `3_db_alembic_upgrade.sh` / `4_db_seed` that run
  as `gw_admin` (or Tiger Cloud's `tsdbadmin`). Roles are renamed by
  consumer: `gw_writer` → `gw_journalkeeper`, `gw_reader` →
  `gw_visualizer`. README rewritten to cover both local and Tiger Cloud.

## 2026-05-23 — README: clarify postgres setup walkthrough

**Why:** First end-to-end walkthrough of the setup (during the
gridworks-journalkeeper → base 0.4.2 refactor) exposed several friction
points that stopped a fresh reader cold: typo'd IP and script
filename; no concrete `docker run` example; the two interactive
prompts (`\password` in `0_server_init.psql`, `getpass` in
`1_db_seed.py`) were undocumented and broke `psql -f` / piped
execution; only `gw_admin` was mentioned even though the script also
creates `gw_writer` and `gw_reader`; no verify step and no enumeration
of what `alembic upgrade head` produces. The edits replace abstract
instructions with the concrete commands that actually worked, and
hoist Docker/psql/Python prereqs into a single block so the reader
isn't reverse-engineering them from §1/§2.
