# journal-completeness

Status: Accepted · Pass 1 · Updated 2026-12-09 · Linear: OPS-772

**EDD: yes** verified on the dev stack: a scada simulator posts
reports every five minutes while the dev journalkeeper is stopped for
twenty minutes and restarted; the detector reports one completeness
record per window with the missing ids, the span matches the stop, and
the metrics page shows the hole open and then closed. A second run with
nothing stopped reports every window complete. A third run cuts the
simulator's link for twenty minutes instead: the reports arrive late,
and no hole is reported. The archive leg is verified against the real
bucket, read-only, for 2026-12-07: given that day's journal and
listings, the detector yields the journal records for 10:45 to 11:00
and no archive record.

> What this is: the first detector of the systems monitor. It checks
> that every report each scada published to the analytics broker
> reached both sinks, the journal and the S3 archive, over its own
> connections to each, and reports every miss as a sema word and as
> Prometheus metrics. Born from the
> 2026-12-07 journal hole (OPS-770).

## Why

On 2026-12-07 the journal lost fifteen minutes of every house while the
broker and the houses ran normally, and nobody knew until a person
noticed the gap two days later. The journalkeeper cannot report its own
hole: its connection was the thing that failed. The alerter watches
houses and the production broker, which were fine. What was missing is
the check practice prescribes for a pipeline: count what was published
and what was delivered, over the same window, from a system that is
neither (`wiki/explorations/platform-monitoring-practice.md`).

## The two indicators

- **Completeness**: of the reports a scada published in a window, the
  fraction the journal holds. The objective: every report the tap
  hears, 100 percent per sink per day. A report is the house's critical
  data and there are 288 a day per house, so one missing is a hole
  worth knowing about. The 12-07 hole was three reports per house.
- **Freshness**: the lag from the tap hearing a report to its journal
  row. The objective: every window reconciled within one minute past the
  persist margin. The journalkeeper's late writes of 12-07 (fifteen
  minutes) would have breached it.

`report.event` is the counted type: the scada's five-minute report
(`seconds_per_report` in the scada's config, 300), which holds the
readings and states the journal exists for. Both cadences are scada
settings with defaults (`seconds_per_report` 300, `seconds_per_snapshot`
30, `gw_spaceheat/actors/config.py`); the report's is the one taken as
canonical, the snapshot's is not canonized here. The check itself needs no
cadence: it asks of each report heard whether the journal has it, so a
house that reports more or less often is still checked exactly.
Cadence enters only in the objective and in the window size.

## The shape

```
tap broker ──ear_tx──► detector ◄──SELECT── journal DB (analyst role)
                         │
                         ├─► gw.delivery.completeness on the tap
                         └─► /metrics
```

1. **Hear the published side.** The detector is a gwbase actor on the
   analytics broker with a password login of its own, bound to `ear_tx`
   for `report.event` from every scada. For each message it keeps the
   message id, the sender and the time it was heard, bucketed into
   hourly windows by the time heard. A window holds about twelve ids per
   house.
2. **Check the delivered side.** Two minutes after a window closes (the
   persist margin), it reads `gridworks.messages` for that window's ids
   over its own read-only connection, bounded by the window's time
   range, and marks each present or missing. The tick is five minutes,
   so a hole is known within about seven minutes of its start; the
   hourly record is published when its window completes and corrected
   if late rows turn up at a later tick.
3. **Publish the record.** One `gw.delivery.completeness` per sink per
   window on the tap, fleet-wide: published count, delivered count, the
   assets heard and the assets with a miss, persist lag. The record is
   counts only. At ten thousand homes a window hears about 120,000 ids
   and a broker fault loses all of them, so a list of missing ids or
   affected houses cannot be in the message. Which houses and which ids
   is forensics: the detector logs them on every miss. The tap has no
   ear, so nothing reaches S3.

Bucketing by the time heard, not by the report's own timestamp, is what
keeps an internet outage from looking like a journal hole. During an
all-Millinocket outage nothing reaches the tap, so there is nothing to
check; when the link returns the scadas resend their stored reports,
the tap hears them late, and each is checked against the journal from
then.

## Who speaks: the fault partition

A report can be in three places after the scada sends it: the tap (via
the production broker and the shovel), the S3 archive (via the
production broker and the ear) and the journal (via the production
broker and the journalkeeper). The detector checks both sinks against
the tap and reports every miss in either; it is silent only when the
tap itself heard nothing.

| tap heard it | S3 has it | journal has it | meaning | who speaks |
| --- | --- | --- | --- | --- |
| no | – | – | the house, its link or the production broker is down; the report arrives later | the alerter; the detector says nothing |
| yes | yes | yes | complete | nobody |
| yes | yes | no | a journal miss: the journalkeeper or the DB lost what the broker delivered | the detector, one record with Sink journal |
| yes | no | no | both production consumers lost what the tap saw; a broker-side fault (12-07's `auto_delete` queues would do this to the ear too) | the detector, two records, Sink journal and Sink archive |
| yes | no | yes | an archive miss: the ear lost it and the journalkeeper did not | the detector, one record with Sink archive |

One record per sink per window, so a reader tells the three cases
apart by which sink's record shows a miss. The archive check is the same
count-first shape as the journal's: one listing of the house's prefix
for the window, `hw1__1/eventstore/<YYYYMMDD>/<from-alias>-report.event-…`
(the eventstore key grammar, gridworks-infra `persistent-store.md`),
counted against the heard ids, and the key names read only on a
mismatch. It runs once per house per window with a read-only credential
on the bucket: six listings an hour today, a hundred at a hundred
homes, which is nothing to S3. The 2026-12-07 hole is the third row: S3
holds every report of the window and the journal none.
4. **Expose the metrics.** Per sink, with no house label, so the
   series count is the same at six homes and at ten thousand:
   `sysmon_delivery_published_total`, `sysmon_delivery_missing_total`
   (counters), `sysmon_delivery_window_missing` (gauge, current window),
   `sysmon_delivery_missing_assets` (gauge, houses with a miss in the
   current window, which tells one house from everyone),
   `sysmon_delivery_lag_seconds` (gauge), and for the detector itself `sysmon_last_success_timestamp_seconds`, `sysmon_up` (0/1),
   `sysmon_check_duration_seconds`, `sysmon_check_errors_total`.
5. **Into the journal, and the morning report.** A second journalkeeper
   instance runs on the tap, bound only to the systems monitor's types,
   and writes its records to `gridworks.messages`. The journalkeeper is
   the one component whose job is writing journal rows, so this is
   configuration, and the detector keeps no write credential on the DB
   it audits. The web backend adds `gw.delivery.completeness` to the
   morning report's message types and the frontend renders a row per
   record, with a daily sum per sink. The detector raises no `glitch`:
   a glitch means production, and this is systems monitoring. A page,
   when Alertmanager exists, only for a window still missing after the
   margin plus one more tick.

## The sema word

No word covers this: `gw.channel.gap.stats` is per channel over archived
readings and excludes whole-house silence by design. The word is
`gw.delivery.completeness` v000, in the vocabulary the SRE workbook's
Spotify case uses (published, delivered, completeness) so the word reads
the same as the literature and the metric names. One record per source,
sink, message type and window, fleet-wide: `Source` (where publication
is witnessed: the tap), `Sink` (what delivery means: the journal, the
archive), `MessageTypeName` (the counted type), `WindowStartUnixMs`,
`WindowEndUnixMs` (the window in time heard at the source),
`PublishedCount`, `DeliveredCount`, `AssetCount` (terminal assets heard
in the window), `MissingAssetCount` (of those, assets with at least one
miss), `MaxDeliveryLagS`, `CreatedMs`, `TypeName`, `Version`. Counts
rather than a ratio, so the consumer sums windows into a day. The word
has no terminal asset and no id list: it is the same size at any fleet
size, and its only dimension beyond the window is the sink. One word
serves both sinks and the Prometheus names follow it, labelled by sink.

An offline house is in no count. Every count is over messages the tap
heard in the window, so a silent house lowers `AssetCount` and is
otherwise absent; who is down is the alerter's question.

The drill-down, which house and which ids, is a sparse companion word
and not a finer version of this one: one record per affected asset per
window, emitted only on a miss, with the alias and the missing ids. Its
volume scales with faults rather than with the fleet. It is the first
follow-on once the detector runs on the dev stack, because by then the
detector's internal miss record exists and the word serializes it.

## Load on the journal DB

The detector's only query is one lookup every five minutes: the ids
heard since the last tick and older than the persist margin, against
`gridworks.messages`, bounded by a timestamp range. That is 288 queries
a day of about six ids each (one report per house per tick), and under
a hundred ids with a long tick after a restart. Measured 2026-12-09
from the laptop: 72 ids bounded to a two-hour range in 31 ms, mostly
the round trip. The bound matters: `messages` is a hypertable with 113
chunks and its primary key is `(id, timestamp)`, so a lookup by id
alone visits every chunk's index (3.8 s cold, 73 ms warm). Every query
the detector issues carries the window's time range. For scale: the
journalkeeper inserts about 1,700 reports and 17,000 snapshots a day,
and gwalert re-derives every house's conditions from the DB every five
minutes; the detector's reads are a small fraction of either. A
statement timeout of a few seconds on its connection keeps a DB stall
from stalling the detector.

How it grows with the fleet: the number of queries stays at 288 a day;
only their size grows, one id per house per tick. An id lookup bounded
by time is a handful of B-tree probes per id in the one or two chunks
the range touches, so the cost is linear in the houses and logarithmic
in the rows per chunk; a thousand ids in one `= ANY` is still
milliseconds. Before that point the detector switches to the pattern
the reconciliation guides give, count first and drill down only on a
mismatch: one `GROUP BY from_alias` count over the window for the
counted type, compared with the heard counts, and the id lookup only
for a house whose counts differ. The count query's cost is the rows in
the window, the same order as what the journalkeeper wrote in it, so
the detector's read load stays a fixed small fraction of the write
load at any fleet size. Sampling houses is not needed; if the tick ever
has to lengthen, it lengthens, and detection latency grows with it.

## Where it runs

On rmqtap beside the analytics broker, a password login scoped to
consume on `ear_tx`, and the journal DB's analyst role over its own
connection. The gridworks-infra instance README for rmqtap gains the
service and its login. When the platform moves to k8s it becomes a
scrape target by service discovery with no change to the metrics.

## Open

- The published side is held in memory, so a restart of the detector
  loses the open window and the first record after a restart is partial.
  Acceptable for now; the record could say so with a flag.
- Whether to count `snapshot.spaceheat` and `power.watts` as well once
  the report check runs clean.
- The sparse per-asset miss word (alias and missing ids, only on a
  miss): its name and when the morning report needs it.
- The archive's margin: the ear writes within seconds, but the listing
  is checked at the same two-minute margin as the journal, and a
  late object moves a miss to late at the next tick like a late row.
- Whether the journal DB read goes through the analyst role or a role
  of its own; the DB access table in gridworks-infra decides.

## Next move

The EDD run of Plan step 4 on the dev stack: the detector against the
dev broker and `gw-data-pg` with a scada simulator posting reports every
five minutes while the dev journalkeeper is stopped for twenty minutes
and restarted; the witness is one record per window with the counts and
the stop's span, corrected at the next tick after the restart. Before
it, one decision for the deploy step: publishing on the tap needs a
`sysmonmic_tx` exchange bound `#` into `ear_tx` and a `sysmon` login
that may publish only there, with a SystemsMonitor transport class in
gwbase. The gridworks-base pika 1.5 fix (a local `as_bytes`, version
0.7.5) is built on `jm/pika-1-5`; once released, the systems monitor
drops its `pika<1.5` pin.

## Plan

1. The sema word, under the sema protocol. ~1 h. Done 2026-12-10, sema `1324c93`.
2. The actor, the window store, the DB read and the record. ~3 h. Built 2026-12-10, in-process tests; the EDD run is step 4.
3. The archive leg: the listing, the count and the drill-down. ~1 h.
4. The metrics page and the EDD runs. ~2 h.
5. Deploy on rmqtap, the logins and the instance README. ~1 h.
6. The tap-side journalkeeper instance, and the two web changes. ~2 h.

Effort: 4 h point, 2 to 8 at 90 percent (quoted 10, 7 to 14; logged 4, 2 to 8).
