# gridworks-systems-monitor — rebuild spec

Status: Draft · Pass 0 · Updated 2026-12-09

What this is: the faithful-rebuild spec for `gridworks-systems-monitor`,
the service that watches the platform's own health from the analytics
side: is the data that was published also delivered, and how late.

## Overview

The systems monitor is IT and systems monitoring, as distinct from house
monitoring. The alerter watches houses and the production broker and is
itself part of production. The systems monitor watches the analytics
pipeline: the stream that reaches the analytics broker (the tap), the
journal DB that should hold every message of it, the archive, and the
services between them. It runs beside the tap, consumes there with a
password login, reads the journal DB with an analyst role over its own
connection, and holds no credential on the production broker.

Its findings are sema words published on the tap, where no ear writes
them to S3, and Prometheus metrics on a scrape page. It is a daemon from
the first commit: the checks run on its own timer and the latest result
is held for the scrape.

The method is the one practice settled on: count both ends of a pipeline
over the same window, independently of the pipeline, and report the
difference (`wiki/explorations/platform-monitoring-practice.md`).

## Invariants

- **Analytics side only.** No credential on the production broker; no
  write to the journal DB; read-only on the archive; nothing it
  publishes reaches the archive.
- **Independent of what it measures.** Its connections to the tap and
  to the journal DB are its own, and a check of a path never goes over
  that path.
- **Sema in and out.** Every finding is an instance of a sema word.
- **Scrape-ready.** Metrics in Prometheus shapes: a last-success
  timestamp gauge, a current-window gauge, running counters, attempts
  beside failures, a 0/1 up gauge for the check itself.

## Detectors

Open. The first is journal completeness, in design.

## Glossary

- **Completeness**: the fraction of messages published to the tap that
  a sink holds, fleet-wide, per message type, per window.
- **Freshness**: the lag from a message's publication to its journal
  row.

## TOC

- This file.
