# Timestep and barrier: the coordinator advances to the next event

Status: Draft · Pass 0 · Updated 2026-12-08 · Linear: OPS-763

**EDD: yes** verified when the coordinator and the simulated terminal
asset alone on the dev broker run a simulated day in seconds with
on-change flux, the steps leaping between the plant's model events and
the journal stamps on the coordinator's time.

> What this is: step 2 of the simulated-world exploration
> `coordinated-signals-and-simulated-time.md`. The time coordinator grows from the
> free-running metronome `tc-hello` is into a next-event coordinator:
> new versions of `sim.timestep` and `sim.ready`, a drafted `sim.jump`,
> a Ready barrier over the gating set, the fabric fixes, and the plant
> as the first gating participant. The vision this builds toward
> (gating and free participants, next-event advance, the coordinator
> tree, timeline jumping, the fast physics in one process) is in the
> the exploration design until this one is Accepted, when it moves here.

## Why

Today nothing answers Ready, the coordinator waits for nothing, and the
words are seconds-resolution with no step id, no next wake and no epoch.
Every follower built against them (the scada's `TimestepClock` parses
the payload by hand) would be rebuilt when they change, so the words
change before more followers exist.

## Decisions

1. **The words.** `sim.timestep`: `TimeUnixMs` replacing `TimeUnixS`,
   `StepId` (monotonic per coordinator), `Tier` (the coordinator's level
   in the tree), `GvtUnixMs` (equal to `TimeUnixMs` in conservative
   mode). `sim.ready`: `StepId`, `TimeUnixMs` (the sender's local time),
   `NextWakeUnixMs`, `Epoch` (0 until jumping exists), `Role` (Gating or
   Free; the first Ready enrolls). `sim.jump`: sender, `FromTimeUnixMs`,
   `NewEpoch`; drafted, used by nothing.
2. **The close rule.** A step closes when every gating participant has
   answered Ready for its `StepId` and the fabric has been quiet for a
   wall grace; a participant that receives a message after its Ready
   processes it and sends Ready again; re-opens per step are capped and
   a chain that will not settle is logged.
3. **The leap.** The next step is the earliest `NextWakeUnixMs` over the
   Readies received, capped by a maximum leap (`--step-seconds` becomes
   that cap).
4. **Stragglers.** A gating straggler gets the legacy policy: re-broadcast
   after 2 s, exponential backoff, pause and name it after a bound. A
   free straggler is left behind after the grace.
5. **Pacing.** `--pace` of as-fast-as-ready or a real-time ratio
   replaces `--beat-seconds`. No forced grants for gating participants.
6. **Same-instant order.** The model's own step completes before an
   actuation stamped at that instant is applied.

## Plan

1. The words, in sema with the registry rules (`sema-CLAUDE.md`); the
   gwbase snapshot regenerated; `on_simulated_time` and `send_ready`
   updated for the new fields.
2. The barrier and the leap in `gwtc`, on a fake clock first, then
   against `gw-dev-rabbit`.
3. The fabric: a TerminalAsset to coordinator edge in gwbase
   `topology.py`; the coordinator alias in the scada's `TimestepClock`
   (`gridworks-scada/gw_spaceheat/clock.py:31`).
4. The plant as the first gating participant: `now_ms` from the
   coordinator instead of `wall_ms`, Ready with its next model event or
   capture period, the actuation-stamp comparison then on one clock.
5. The experiment at the top, kept under `experiments/`.

## Do this next

Read the gwbase `sim.timestep` and `sim.ready` definitions in
`sema/definitions/` and draft the new versions with the read-receipt
`sema-CLAUDE.md` asks for.

## Open

- Whether the gating set is read from the registry (class TerminalAsset
  under this coordinator) as well as from Ready roles.
- Whether the stamp needs a microstep or a tie-break by message id is
  enough.
- The grace and the re-open cap as settings or constants.
- Both faces (`--parent`) and GVT up the tree: later steps, in the exploration's
  coordinator list.
