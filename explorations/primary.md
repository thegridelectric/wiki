# Cross-cutting explorations (primary)

Status: Draft · Pass 0 · Updated 2026-06-07

> What this is: the hub for **cross-cutting explorations** — open design
> questions that don't belong to a single domain. The wiki-root counterpart to
> per-domain `wiki/<domain>/research/explorations/`, the same way `wiki/designs/`
> is the cross-cutting counterpart to per-domain `designs/`.

## What an exploration is

An *exploration* is an open question still being figured out — a curiosity /
uncertainty surface, not a worry (this is the renamed `concern`; see
[`glossary.md`](../conventions/glossary.md) "Where content lives"). It is not a ratified
plan (that's a `design`), not a settled pattern (that's `executor/`), and not
workflow state (that's Linear). When clarity emerges, an exploration graduates
into a design via `/grill-me`.

Cross-cutting explorations live here because they span repos/domains. Per-domain
ones stay under that domain's `research/explorations/`.

## Current explorations

- [`platform-monitoring-practice.md`](platform-monitoring-practice.md) — what
  the SRE workbook and Prometheus practice say about detecting gaps in a
  data pipeline; for the analytics-side monitor (OPS-770).
- [`home-assistant-ltn.md`](home-assistant-ltn.md) — porting proactor/SCADA
  capabilities into a Home Assistant-native form (an "LTN wrapper" on HA).
- [`fleet-planes-pets-to-livestock.md`](fleet-planes-pets-to-livestock.md) —
  authority, control and observability planes for the fleet; the control
  plane as the registry's statement of what runs where, and LTN placement.
- [`ltn-placement-and-comms-loss.md`](ltn-placement-and-comms-loss.md) —
  where the LTNs run against dispatch latency and comms-loss scenarios;
  standby options costed; the local island as the eventual shape.
- [`jessica-learns-k8s.md`](jessica-learns-k8s.md) — a learning note on
  Kubernetes: what the cluster teaches (declared state, the two kinds of
  workload, volumes, secrets, operators) and the order to learn it in;
  the actionable plan is OPS-676.
- [`aggregator.md`](aggregator.md) — the business entity that bids and
  may dispatch for a set of TerminalAssets under their trading rights;
  the rules every form satisfies and the forms still open.
- [`aris-collaboration.md`](aris-collaboration.md) — the Aris Hydronics /
  Jonathon Woolley collaboration and its open business-model questions.
