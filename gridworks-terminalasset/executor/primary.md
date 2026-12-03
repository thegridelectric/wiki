# gridworks-terminalasset — executor hub

Status: Draft · Pass 0 · Updated 2026-12-01

What this is: the rebuild spec for `gridworks-terminalasset`, the repo
holding terminal asset GNode actors — simulated terminal assets first
(the plant behind a simulated scada, seed of the live hybrid fleet).
This hub records what the hello-world increment
([OPS-404](https://linear.app/gridworks/issue/OPS-404), shipped
2026-06-11) settled; the plant is its own sub-spec.

## Overview

A terminal asset is the GNode avatar for a real-world transactive
device. This repo's actors are built on gridworks-base
(`GridworksActor`), AMQP-native on the rabbit routing fabric. Two run:
`gwta.hello`, a heartbeat-only actor proving the comms plumbing, and
`ta-plant`, the simulated plant that runs a house's physics from a
Modelica FMU and exchanges `sim.plant.flux` and `sim.plant.actuation`
with the house's scada ([`simulated-plant.md`](simulated-plant.md)).

## Settled facts (verified by the hello-world live run, 2026-06-11)

- **Naming.** PyPI/repo `gridworks-terminalasset`, module `gwta`,
  console script `ta-hello` — following the gridworks-base → `gwbase`
  precedent. uv project, src layout, Python `>=3.12,<3.14`.
- **Dependency.** `gridworks-base>=0.7.3` from PyPI, the floor the lock
  resolves to; the actor declares `GwGNodeClass.TerminalAsset` and gwbase
  derives the transport class from it.
- **Transport.** `TransportClass.TerminalAsset` exists in gwbase's
  closed taxonomy; routing class short name `ta` (consume exchange
  `ta_tx`, publish `tamic_tx`). Verified live against `gw-dev-rabbit`
  (the dockerized dev broker, AMQP 5672): connect, passive assert of
  `ta_tx`, per-instance queue, `heartbeat.a` broadcast
  (`gwta/hello.py`).
- **Identity.** TerminalAsset is a *physical* GNode class: its
  `g.node.gt.json` has `BaseClass: TerminalAsset` + a
  `PositionPointId`. The hello actor self-mints a throwaway identity
  (`ensure_g_node_json`); the plant writes its identity from the
  layout's TerminalAsset GNode, whose ids come from the registry's d1
  seed through tlayouts; real assets get provisioned. Binding
  invariant: `GNodeGt.alias == settings.service_alias` (enforced by
  gwbase at boot).
- **Provisioning.** The exchange fabric is declared idempotently from
  the public `gwbase.topology` specs (`provision_topology` in
  `gwta/hello.py`) — no dependence on gwbase test stubs.
- **Config.** `GwtaSettings` (`gwta/config.py`) subclasses gwbase
  `GNodeSettings` with the repo's own `GWTA_` env prefix
  (`GWTA_RABBIT__URL` for broker coordinates, `GWTA_SUPER_ALIAS`,
  `GWTA_TIME_COORDINATOR_ALIAS`); one `.env`, one prefix. `service_name`
  `terminalasset` puts the identity file under XDG
  `~/.config/gridworks/terminalasset/`.
- **Tests.** Offline smoke tests by default; broker-needing tests are
  marked `live` and deselected unless `pytest -m live`.

## Sub-specs

- [`simulated-plant.md`](simulated-plant.md): `ta-plant`, the simulated
  terminal asset that runs a house's physics from a compiled Modelica
  model and exchanges `sim.plant.flux` and `sim.plant.actuation` with
  its scada.

## Open

- GNode registry: when a terminal asset stops writing its own identity
  file and gets a real provisioned identity (from the hello-world
  design).
- The plant's own open points are in
  [`simulated-plant.md`](simulated-plant.md) "Questions" and "Open".
