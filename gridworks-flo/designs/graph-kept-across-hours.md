# Graph kept across hours

Status: Draft · Pass 0 · Updated 2026-12-01 · Linear: OPS-732

**EDD: yes** a day of one house's `flo.params` from the journal, replayed
through a warm worker and through today's cold build on the FLO box's
shape (2 vCPU, 8 GB): identical recommendations, time per answer and
resident memory measured for both.

> What this is: the FLO worker keeps, from one hour to the next, the part
> of a house's graph that does not depend on the hour, so a request is the
> new forecasts in and the arrays out. It follows the bruce Rust port
> ([OPS-655](https://linear.app/gridworks/issue/OPS-655/first-bruce-rust-port)),
> which makes the graph small enough to keep. Sharing one pass across the
> houses of a plant shape is the follow-on, named under "Not here".

## What is there now

Each request is a subprocess of its own
(`gridworks-flo/src/gwflo/pool.py`, `gridworks-flo/src/gwflo/build.py`):
it reads the `flo.params` on stdin, loads the transition matrix from
disk, builds the graph, solves, writes the `flo.recommendation` on stdout
and exits, so the OS reclaims the graph. `GWFLO_WORKERS` builds run at
once and the rest queue. The worker's stderr, where bruce logs its
stage times ("Loaded transition matrix", "Created nodes", "Created
edges", "Found shortest path", "Trimmed graph"), is kept only when a
build fails, so production has no record of where the time goes inside
a build.

On the FLO box (`hw1.flo`, 2 vCPU, `GWFLO_WORKERS=2`,
`GWFLO_REPLY_DEADLINE_S=240`), from its log for 2026-11-24 to
2026-12-01, 1264 answers:

| house | answers | mean | min | max |
| --- | --- | --- | --- | --- |
| fir | 150 | 74.9 s | 28.5 s | 198.7 s |
| oak | 160 | 76.8 s | 18.6 s | 152.2 s |
| beech | 149 | 85.5 s | 22.4 s | 135.0 s |
| elm | 24 | 120.0 s | 82.8 s | 207.1 s |

Each hour fir, beech and oak ask within 15 s of each other and are
answered in 57 to 59 s, 75 to 80 s and 87 to 89 s in that order. The
minimums are a build with the box to itself; the rest is two builds
sharing two cores while the third waits for a worker. The time is
measured from the request's arrival to its answer
(`gridworks-flo/src/gwflo/flo_actor.py`, `on_built`), so it includes the
wait in the queue.

## What changes each hour and what does not

For one house:

| kept across hours | recomputed each hour |
| --- | --- |
| the transition matrix: successors and weights per (action, state), already cached on disk by a hash of the plant's physical parameters | the per-step cost array, from the hour's price forecast and weather forecast (RSWT, COP) |
| the state space and the mode set | the backward pass and its outputs: pathcost and best action per step and state, since a dynamic program's value at any step depends on every later step and the horizon has moved by one |
| the allowed-transition mask, where the rule depends only on state and action | the initial state and the bid read from the step-0 and step-1 tables |
| electricity per (action, state) at each outdoor temperature, from the heat pump's COP curve, binned by temperature | |

Nothing in the right column is worth keeping: on arrays the whole
backward pass is tens of milliseconds, and partial reuse of pathcost
across a shifted horizon would add bookkeeping for no saving.

## The design

- **A worker lives across requests.** The pool's workers are long-lived
  processes, each holding a cache keyed by the plant-shape hash and the
  house's heating parameters. The first request for a house loads the
  matrix and builds the kept arrays; later requests reuse them.
- **A request is forecasts in, arrays out.** The worker computes the
  cost arrays from the request's price and weather, runs the backward
  pass, reads the bid and answers. Resident memory per house is the kept
  arrays of the Rust port (OPS-655), tens of megabytes.
- **The cache has a budget and an eviction rule**, so a fleet of houses
  with many plant shapes cannot grow a worker past the unit's
  `MemoryMax`. Least recently asked goes first.
- **A roll clears everything.** The cache is in process memory and
  nothing is written to disk beyond the matrix files that exist today,
  so a new bruce or gwflo version starts cold and warms on the first
  hour. A worker that dies loses only its cache; the pool's refusal
  and loss handling stays as it is.
- **Stage times reach the log on success as well as failure**, so the
  box reports where a build's time goes. This is independent of the
  rest and goes first.

## Not here

- **Sharing across houses.** Houses of one plant shape have the same
  state space and step grid, and Keene's houses share one price forecast
  and one weather forecast, so their backward passes can run as one with
  a batch axis over houses. That is its own design once this one shows
  the warm worker's numbers.
- **The graph's representation.** Graph-as-arrays decides the arrays;
  this design decides their lifetime.

## Verification

1. A day of one house's `flo.params` from the journal, 24 requests in
   order, is the fixture.
2. The 24 answers through today's cold build and through a warm worker
   are byte-identical in their recommendations.
3. Time per answer and resident memory are recorded for both on a
   2 vCPU box, with the 24 requests back to back and with three houses'
   requests interleaved as the fleet sends them.

## Plan

1. Keep the worker's stderr on success and log it with the answer, so the
   stage times appear in `hw1.flo.log`; deploy; read a day.
2. The fixture from the journal.
3. The bruce Rust port merges (OPS-655); the kept and recomputed
   columns above are checked against the arrays it ends with.
4. The long-lived worker in gwflo's pool, with the cache, budget and
   eviction rule; the measurement.
5. The outcome distills into the FLO executor's Overview paragraph on
   the build process and this file is deleted.

## Open

- One worker holding every house, or one worker per plant shape.
- The cache budget as a setting or derived from `MemoryMax` and the
  kept-array size.
- Whether the electricity table is binned by outdoor temperature or
  recomputed per hour; it is one array op either way.

## Do this next

Plan step 1: in `gridworks-flo/src/gwflo/pool.py` keep `done.stderr` on
a successful build and log its stage lines beside the "Answered" line.
