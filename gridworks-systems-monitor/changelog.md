# Changelog

A reverse-chronological log of WHY we made each change in the
`gridworks-systems-monitor` code repo. The matching code-repo commit holds
the WHAT (the diff). Each entry's date and one-line title mirror the
corresponding code-repo commit.

Newest at the top.

<!-- pending commit -->
## 2026-12-10 — Journal-completeness detector: heard store, journal read, record (OPS-772)

The first detector, against a dev stack. A gwbase tap binds `#.report.event`
on `ear_tx` and keeps each report's `MessageId`, sender and
`TimeCreatedMs`, bucketed into hourly windows by the time heard. Two
minutes after a window closes it reads `gridworks.messages` by id for that
window's reports, bounded by their created-time span because a resent
report was created long before it was heard and the table is a hypertable
on `timestamp`, and reconciles into one fleet-wide
`gw.delivery.completeness` per window for the journal sink. The record goes
to the log as its wire form; a miss is logged per message and the window is
re-checked each tick for a day. The journalkeeper writes a `report.event`
row with the report's `MessageId` as its id and `TimeCreatedMs` as its
timestamp (checked on the production journal 2026-12-10: every row of the
last day). The sema snapshot is vendored from the seed with
`gw.delivery.completeness` allowed as staging, and CI refuses a staging
snapshot on `main`, so the word is published before the service deploys.
pika is pinned below 1.5: pika 1.5.0 (2026-11-17) removed `pika.compat`,
whose `as_bytes` gridworks-base 0.7.4 imports in `credentials.py`; the fix
is a three-line local helper in gridworks-base.

Not yet: the metrics page, the archive sink, and publishing the record on
the tap. The tap's only publishable exchange is the shovel's, so publishing
there is an infra decision for the deploy step.

## 2026-12-09 — Repo scaffold: README, pyproject, ci.sh (`8d14170`, OPS-772)

The repo is born from the 2026-12-07 journal hole (OPS-770). The
scaffold states the remit and the toolchain; the first detector waits on
its design.
