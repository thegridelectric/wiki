# journal-db-access — querying the prod journal DB

Status: Draft · Pass 0 · Updated 2026-12-03

> What this is: how to reach and query the production journal DB — the
> immutable store experiments pull from (see
> [`primary.md`](primary.md) "The three-layer data model").

## Where the DB is

The prod journal DB is **Timescale Cloud** (database `tsdb`), not on
the gjk box itself. Access path:

1. `ssh gjk` (journalkeeper.electricity.works; host alias in
   `~/.ssh/config`).
2. Read `GJK_DB_URL` from `~/gridworks-journalkeeper/.env` on the box.
3. `psql` that URL **directly from the laptop** — the DB is
   cloud-reachable (`sslmode=require`); no tunnel needed.

Trap: local repo `.env`s (gridworks-journalkeeper, gridworks-data)
point at `localhost:5433` dev containers that are usually not running.
Those are dev-only; don't chase them for prod data.

## Key tables

All in schema `gridworks`:

- `messages` — journaled wire messages: `message_type_name`,
  `from_alias`, `created_at`, `payload` (jsonb, PascalCase keys — the
  sema wire form).
- `reading_channels` — one row per (name, definition) of a house's
  channel; `channel_type` is a `gw.channel.kind` value (`DataChannel`,
  `DerivedChannel`, `StateMachine`, `WeatherObserved`, and the
  journal's own `HeatCallSynth`, `WeatherForecast`, `FloParams`), with
  `unit`, `unit_type`, `terminal_asset_alias`, `deactivated_date`, and
  `channel_id`, the layout's channel Id (see "Following a channel across
  layout changes").
- `readings` — values by (`channel_id`, `timestamp`), each row linked
  to its source message via `message_id`. `readings.channel_id` is
  `reading_channels.id`, the row's surrogate key, and not the layout's
  channel Id.

Read-only SELECTs only; this is the production store.

## Following a channel across layout changes

A channel's readings are spread over several `reading_channels` rows
when the house's layout changed. A row is one (name, unit, unit type,
kind) of one house; a layout that renames a channel, or expresses it in
another unit, retires the old row (`deactivated_date` set) and makes a
new one. The rows of one channel are its lineage, and the key that joins
them is `reading_channels.channel_id`, the layout's channel Id, which a
rename keeps and a change of unit does not. A query that filters on
`name` alone sees one era; a query that filters on `channel_id` sees the
whole lineage, in whatever units its rows declare.

Spruce's resistive elements are the worked case. `elt-buffer-top-pwr`
(readings from 2026-01-24) and `buffer-top-elt-pwr` (readings from
2026-10-23) are two rows with one `channel_id`,
`1b88b69d-30ca-4a07-9632-5b087b0e11cb`, both PowerW. The other three
elements follow the same pattern (`elt-buffer-bottom-pwr` →
`buffer-bottom-elt-pwr`, `elt-store-top-pwr` → `tank1-top-elt-pwr`,
`elt-store-bottom-pwr` → `tank1-bottom-elt-pwr`). The query:

```sql
-- every row of the lineage that holds the channel's current name
select r.timestamp, r.value, rc.name, rc.unit
from gridworks.readings r
join gridworks.reading_channels rc on rc.id = r.channel_id
where rc.channel_id = (
    select channel_id from gridworks.reading_channels
    where terminal_asset_alias = 'hw1.isone.me.versant.keene.spruce.ta'
      and name = 'buffer-top-elt-pwr' and deactivated_date is null)
  and r.timestamp between '2026-10-01' and '2026-11-01'
order by r.timestamp;
```

Rows of one lineage can differ in `unit` (a temperature in
`WaterTempCTimes1000` in one era and `CelsiusTimes100` in the next), so
a reader converts each row's values into one unit before joining them.
The web backend does this for the csv and the visualizer bundle
(`gridworks-web-backend/api/v2/readings_units.py`); the hourly
functions do it through the `unit_scale` table (gridworks-data). A
state-machine row has no `channel_id`: its `unit_type` is the enum name
and its `unit` the enum version, and a version bump is a new row that
the name joins.

A pseudo row (a kind the journal declares, such as `HeatCallSynth`) has
no `channel_id` either; its lineage is its name.
