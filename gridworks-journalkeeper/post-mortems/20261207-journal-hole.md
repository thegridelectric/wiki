# The journal hole of 2026-12-07, 10:45 to 11:00 ET

Status: Draft · Pass 0 · Updated 2026-12-09 · Linear: OPS-770

> Post-mortem of the fifteen minutes with no journal rows on 2026-12-07.
> It reads the journalkeeper, broker and alerts-box logs and the S3
> eventstore listing against gwbase and gjk on `main`.

## What worked

The field kept running and the record is complete. All six scadas posted
every 30 seconds through the window, the broker stayed up, and the ear
wrote every message to S3. The journalkeeper recovered on its own inside
one TCP timeout and has persisted normally since. The alerts box saw the
same DB stall and also recovered on its own. Nothing was lost that the
S3 importer cannot put back.

## What to do

1. **Fill the hole** with the S3 importer for 2026-12-07 10:40 to 11:05
   ET (gridworks-journalkeeper executor "s3-backfill").
2. **Check for holes on an ongoing basis.** This is systems monitoring
   of analytics data, so it belongs beside the analytics broker (the
   tap), not on the production broker and not in the alerter. Open: the
   service, its sema word, and where its findings go. Scadas post a
   snapshot every 30 s and a `report.event` every 5 min, so the cadence
   to check against is the snapshot's.
3. **Ask Timescale Cloud what happened** to the service at 15:44 UTC on
   2026-12-07: the console's event history for the journal DB service.
4. **Three fixes, each its own design.** A consumer queue that survives
   the connection (gwbase; the ear has the same exposure). A statement
   timeout or TCP keepalive on the journal-DB connection (gjk). The
   persist off the pika I/O thread (gjk).

## What happened

The hole is 10:45:00 to 11:00:25 ET and is in the journal only.

- **10:44:30 ET.** The journalkeeper's write to the journal DB stopped
  getting answers. Its file log shows nothing until 11:00:20, when
  psycopg2 returned `could not receive data from server: Connection
  timed out` for a maple snapshot. That interval, about 15 min 50 s, is
  the Linux TCP retransmission timeout, so the DB side stopped answering
  and never sent a reset.
- **10:47:21 ET.** The persist runs inside the pika I/O thread, so a
  blocked write means no AMQP heartbeats. The broker log on rmq1 at
  15:47:21 UTC reads `missed heartbeats from client, timeout: 60s` and
  closes the journalkeeper's connection after three days up.
- **The queue went with the connection.** gwbase declares the consumer
  queue `auto_delete=True` (`actor_base.py` `setup_queue`). The broker
  deleted it with everything waiting in it, and from 10:47 to 11:00 the
  messages had no queue to go to.
- **11:00:20 ET.** The DB call failed, the I/O loop resumed, the eight
  prefetched messages (10:44:30 snapshots and 10:45:00 report.events)
  were persisted fifteen minutes late, the dead AMQP socket was noticed
  (`SSLEOFError`, 11:00:24) and the journalkeeper bound a fresh, empty
  queue. Normal persistence from 11:00:25.

## The DB side

Postgres did not restart: the postmaster has been up since 2026-11-25.
The alerts box in Helsinki hung on the same DB the same way. Its check
that started 10:47:41 ET got the same `Connection timed out` at
11:04:47, seventeen minutes later, then ran normally at 11:09. Two
clients on two continents lost established connections to one service
at the same minute, which places the fault at Timescale Cloud, a proxy
or host event. The Tiger console's event history is the next source.

## The S3 sample

`s3://gwdev/hw1__1/eventstore/20261207/` has 835 objects stamped 10:40
to 11:05 ET: `report.event`, `snapshot.spaceheat` and `power.watts`
every 30 s from beech, elm, fir, maple, oak and spruce, plus LTN pings,
acks and `slow.contract.heartbeat`s, flo and weather. The broker and
the houses were up for the whole window.

## Why the hole was fifteen minutes and not one

Three independent choices each extended it, and any one of them changed
would have cut it.

- **The queue is tied to the connection.** A queue that outlives its
  consumer would have held the messages on the broker until the
  journalkeeper came back, and the hole would have been zero. The ear
  declares the same queue shape, so an S3 stall would lose messages the
  same way.
- **The DB connection has no timeout of its own.** Without a statement
  timeout or TCP keepalive, a silent peer is a sixteen-minute wait.
- **The persist shares the I/O thread with heartbeats.** A slow DB
  therefore looks to the broker like a dead client.
