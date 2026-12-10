# What practice says about monitoring an analytics pipeline

Status: Draft · Pass 0 · Updated 2026-12-09

> What this is: a short research pass on how established teams detect
> gaps in a data pipeline and how a custom detector fits a Prometheus
> stack. Done for the service that will watch the journal from the
> analytics broker (first case: the 2026-12-07 journal hole, OPS-770).
> Research, not normative; the design under the new service's domain
> cites it.

## The discipline has a name and two measures

Google's SRE workbook treats a pipeline's reliability as two service
level indicators, and says availability and latency are the wrong ones
for pipelines.

- **Freshness**: how long until data is processed. Three shapes:
  "X% of data processed in Y [seconds, days, minutes]", "The oldest
  data is no older than Y", "The pipeline job has completed
  successfully within Y."
- **Correctness**, which the Spotify case study splits into
  **completeness** and **skewness**. "We define completeness as the
  percentage of events that are delivered after they are successfully
  published to the system." Skewness is "the maximal percentage of
  data that can be misplaced on a daily basis."

The 2026-12-07 hole is a completeness failure with normal freshness:
every snapshot was published, and about 1,800 were never delivered to
the journal.

The vendor literature calls the same field data observability, with
five pillars: freshness, volume, distribution, schema, lineage. Volume
is the pillar the hole falls under: "Unexpected increases or drops in
data volume are usually good indicators of undetected issues."

## How completeness is measured: count both ends, independently

Spotify: "we use an internal auditing system that compares the counts
for all published and delivered events", and "we measure all SLOs
using independent external systems." They "report on skewness and
completeness daily. Any mismatch is reported".

The reconciliation guides agree on the method: count rows on both
sides over the same window with the same cutoff, so records still in
flight are not flagged as missing; when counts differ, drill down to
keys to find which records are missing. One-way comparison finds only
records missing from the sink, so keep a master to tell lost from
rejected.

The workbook's reason for the end-to-end check: "each stage in your
pipeline could report that all is well" while the whole is wrong, and
"customers only care about the SLO for the sum of all stages."

Applied here: the analytics broker is the published side, the journal
DB is the delivered side, and a service that reads both over its own
connections is the independent external system. Every GridWorks
message has an id, so the drill-down from a count mismatch to the
missing ids is a join, not a guess.

## How a detector fits Prometheus

The Prometheus practice docs place a check that runs every few
minutes with daemons, not batch jobs: jobs running "more often than
every 15 minutes" should be "converted into daemons", and "Usually,
the only valid use case for the Pushgateway is for capturing the
outcome of a service-level batch job." So the service is a long-lived
process that exposes `/metrics` and is scraped; it runs the check on
its own timer and holds the latest result, which the exporter guide
allows when the HELP string says so.

Metric shapes the docs prescribe:

- "The key metric of a batch job is the last time it succeeded":
  a gauge holding the Unix timestamp, and "export the Unix timestamp
  at which it happened - not the time since it happened." The alert
  is `time() - last_success_seconds`.
- "if the value can go down, it is a gauge." A count of missing
  messages in the current window is a gauge; a running total of
  missing messages ever seen is a counter, read with `increase()`.
- Expose both attempts and failures so the ratio is one division.
- A 0/1 `<service>_up` gauge for "the check itself could not run",
  beside a duration gauge and an error count, rather than a 5xx.
- Base units, ratios not percentages, `snake_case`, the service name
  as prefix, `_total` only on counters. "try to keep the cardinality
  of your metrics below 10"; six houses is fine, per-channel is not.

Alerting: an absence rule (`absent()` or `absent_over_time()`) beside
every presence rule, since a sub-metric vanishing does not make `up`
go to zero; `for` at least 5m and at most 1h. And the stack's own
liveness is checked by a dead man's switch: an always-firing Watchdog
alert routed to an external heartbeat receiver, which pages when the
heartbeat stops. That is the only way the monitoring stack's failure
is noticed by something other than itself, the same principle as
"never report on a path over that path".

## What this changes for the design

1. Name the two SLIs and state the SLO: completeness per house per
   day, with a floor; freshness as journal persist lag. The sema word
   is the completeness record: one terminal asset, one window,
   published count, delivered count, missing ids or span.
2. The detector reads both ends on its own connections and runs
   beside the analytics broker. Daily report by default; a page only
   when a hole is still open after the persist lag plus a margin.
3. It is a daemon with `/metrics`, with the shapes above, from the
   first commit. Prometheus and Alertmanager (OPS-547) are the
   consumers; until they run, the metrics page is still readable by
   hand and the sema word still goes to the tap.
4. A hole has a fill path: the S3 importer is the "reprocess the
   data if necessary" step, and the record of a hole names the window
   to refill.

## Sources

- Google SRE workbook, "Data Processing Pipelines",
  https://sre.google/workbook/data-processing/
  (quotes above; "We define completeness as the percentage of events")
- Google Cloud SLO monitoring, data processing SLIs,
  https://docs.cloud.google.com/stackdriver/docs/solutions/slo-monitoring/sli-metrics/data-proc-metrics
  ("Correctness, a measure of how many processing errors")
- Prometheus practices, instrumentation,
  https://prometheus.io/docs/practices/instrumentation/
  ("The key metric of a batch job is the last time it succeeded")
- Prometheus practices, pushing, https://prometheus.io/docs/practices/pushing/
  ("the only valid use case for the Pushgateway")
- Prometheus, writing exporters,
  https://prometheus.io/docs/instrumenting/writing_exporters/
  ("try to keep the cardinality of your metrics below 10")
- PromLabs, end-to-end watchdog alerts,
  https://training.promlabs.com/training/monitoring-and-debugging-prometheus/metrics-based-meta-monitoring/end-to-end-watchdog-alerts/
  (quote not captured; read before citing)
- TechTarget, the 5 pillars of data observability,
  https://www.techtarget.com/data-technologies/tip/The-5-pillars-of-data-observability
  ("Unexpected increases or drops in data volume")
- Spotify engineering, "Reliable export of Cloud Pub/Sub streams to
  Cloud Storage",
  https://engineering.atspotify.com/2017/4/reliable-export-of-cloud-pubsub-streams-to-cloud-storage
  (quote not captured; read before citing)
