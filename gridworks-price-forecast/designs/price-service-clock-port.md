# Price service clock port: the forecast on the coordinator's clock

Status: Draft · Pass 0 · Updated 2026-12-08 · Linear: OPS-764

**EDD: yes** verified when a Timestep run on the dev broker with the
coordinator stepping hours writes the forecast documents on simulated
days, each day-ahead posting appearing at its scenario publication time
and not before, and every step answered with `sim.ready`.

> What this is: step 3 of the simulated-world exploration
> `coordinated-signals-and-simulated-time.md`. The price service takes its time from
> a clock in the weather service's shape, answers each step with Ready,
> and reads a scenario source behind the `forecast.py` protocol. It
> extends the OPS-437 standup and is built against the words OPS-763
> defines.

## Why

The price service watches ISO-NE for today on the wall clock, so no run
can show a past or invented week. The seam is already there: the
`forecast.py` protocol (`info()`, `day_ahead(day)`) that `IsoneClient`
implements, and `watcher.step(time.time())` as the one clock read that
drives it.

## Decisions

1. **The clock is the weather service's shape**: `Clock` with `now()`
   and `wait()`; `WallClock`; `TimestepClock` fed by gwbase's
   `on_simulated_time`; `ManualClock` for tests; `GwpfSettings.clock_source`
   of Wall or Timestep, Manual injected only in code.
2. **Ready after the tick**, as OPS-723 settled for the weather actor:
   each step wakes the watcher, the step's work runs, `send_ready` runs
   in a `finally`.
3. **A free participant.** The price service's Ready says `Role: Free`;
   its next wake is its next publication time.
4. **The scenario source** implements the `forecast.py` protocol from
   the scenario record (OPS-762), under a `GWPF_` source setting;
   nothing changes on the wire.

## Plan

1. `gwpf/clock.py` and the setting; `watcher.step` on the clock's now;
   the scheduler tests on `ManualClock`.
2. The scenario source and its setting; a test that a posting is not
   served before its publication time.
3. The experiment at the top, kept under `experiments/`.

## Do this next

Wait for OPS-763's words. Meanwhile read `gwwf/clock.py` and the price
service's `watcher.py` and list every wall-clock read in the service.

## Open

- Whether `gw.price.forecast` takes a fidelity marker (the exploration decision
  6).
