# Changelog

A reverse-chronological log of WHY we made each commit **in the
`gridworks-marketmaker` code repo**. The matching git commit holds the
WHAT (the diff). Each entry's date and one-line title mirror the
corresponding code-repo commit.

This changelog does NOT track wiki edits.

## 2026-12-09 — Price delivery from the residential.tou.tariff word (`602736a`, squash of jm/tariff-from-word, PR #88, OPS-729)

**Why:** `tariff.py` was a hand copy of the Versant A-1 sheet, the twin
of the price service's, and the two were kept equal by hand. The seed
now vendors `residential.tou.tariff`, and the module reads the
registry's Versant instance from the snapshot's sample by the word's
own reading rule, with holidays, observance, season and rung; the price
table, the window hours and the holiday list are gone from the code,
and `latest.price` names the tariff by the instance's own Alias. The
tariff tests mirror the price service's: the Thanksgiving hour, the
last-Monday ordinal in a five-Monday May, every observance value and
the winter season's wrap over the year end.

## 2026-12-07 — The snapshot's staging check runs in CI, on the regen the seed states (`7971026`, squash of jm/sema-staging-check, PR #87, OPS-760)

**Why:** the vendored snapshot predated `check_staging.py`, so nothing
failed when a staging word reached the closure or the seed drifted from
the build. The seed now states `package_name` and `vendor_dir` and the
regen script is one call to `sema snapshot regen` (sema `53cc1c3`),
which puts `check_staging.py` in the snapshot; `ci.sh` runs it after
pyright, and `tests.yml` already runs `ci.sh`.

## 2026-12-07 — Every branch publishes its image tag, each platform on its own runner (`f7c1c8f`, squash of jm/docker-hygiene, PR #86, OPS-760)

**Why:** `image.yml` built from `main` alone, so an experiment on the
simulated stack could not pin unmerged code, and it built both platforms
in one job, arm64 under QEMU emulation and without a layer cache. Every
push on any branch now publishes `ghcr.io/thegridelectric/gwmm:<YYYYMMDD>__<short sha>`
and `latest` moves only when the commit is main's tip at merge time; each
platform builds natively on its own runner, caches layers in the Actions
cache, and the two digests merge into one manifest list under the tag.
The pattern and its review are OPS-760.

## 2026-12-03 — The maker's d1 identity is the registry's export, inside the image (`e7943f7`, #85)

**Why:** OPS-720 leg 1. The hand-stated `scripts/dev-g.node.gt.json` said the Keene market maker was `7f1c4d2e…`, Pending, with no position; the registry's seed says `12dfcbf4…`, Active, at Keene's PositionPointId, and the seed is the one source of d1 identity. The file is replaced by `dev-universe/d1.isone.me.versant.keene-g.node.gt-006.json`, a copy of the registry's export at `3e9c863` recorded in `dev-universe/REGISTRY_COMMIT`; `template.env` and the suite's fixture point at it, and the image copies it to `/mm/g.node.gt.json` and sets `GWMM_G_NODE_PATH`, so a `d1` run sets nothing for identity and another universe mounts its own file (OPS-741's shape for every service image).

## 2026-12-03 — The image is gwmm, tagged <YYYYMMDD>__<short sha> (`8cc1d46`, #84)

The maker's image follows the one grammar OPS-741 settles for every GridWorks service image: the name is the Python package in the repo, so `ghcr.io/thegridelectric/gwmm`, and the tag is `<YYYYMMDD>__<short sha>` (`20261126__93933ef`), the commit's UTC date and seven hex with the two-underscore separator the broker vhosts use. A bare short sha, which the maker's first workflow published, says nothing about when; the date makes a pin readable. The full sha is inside the image as `org.opencontainers.image.revision`, and a local build takes the same tag with `__dirty`. The old `marketmaker` package on GHCR keeps its tags until nothing pins them.

## 2026-11-26 — The maker ships as an image: Dockerfile, GHCR workflow (`93933ef`, #83)

The simulated stack and the sim box have been building every GridWorks
service image from source on whatever machine runs the pod, which ties
the image to that machine's CPU (an arm64 laptop cannot pack for an x86
box) and leaves "how images reach the box" unwritten. The marketmaker is
the first service to publish its own image, on the pattern gridworks-base
set with `dev-rabbit`: a `Dockerfile` in the repo, built for amd64 and
arm64 by CI on every push and PR and pushed to
`ghcr.io/thegridelectric/marketmaker:<short-sha>` and `:latest` from
`main`. Unlike the dev-sim `mm.Dockerfile` it replaces, the image bakes
in no identity: the g.node.gt file is mounted at run time and named by
`GWMM_G_NODE_PATH`, so one image serves every universe. Base images are
named with their registry, because a fresh Ubuntu podman has no
unqualified-search registries.

## 2026-11-15 — The price in two stages: Provisional at the top of the hour, Final on ISO-NE's posting (`b19764c`, jm/price-at-slot-open, OPS-684)

**Why:** a house must act at the top of an on-peak hour and ISO-NE posts
the hour's first interval 21 to 34 s in. The gate now publishes twice a
slot: the Provisional at the slot's open, from the wholesale parts it
last published plus this hour's delivery, with no fetch, and the Final
on the slot's own interval. At the 240 s deadline the Final takes the
provisional value with the critical fault, so the contract binds; a
cold maker's first slot gets a Final alone. Snapshot regenerated on
`latest.price` 002 and `price.stage` with `--allow-staged`, dev-only
until the two words are promoted after the verifying window. The gate
tests on the fake clock pin each stage; `gwmm show` prints the stage.

## 2026-11-15 — The slot's price is its first 5-minute interval, published when ISO-NE posts it (`a6f6119`, jm/price-at-slot-open, OPS-666)

**Why.** The maker fetched ISO-NE's current 5-minute LMP 20 s before
the hour and published it at the top of the hour, so every slot's
wholesale price was the previous hour's :55 interval. A check of
2026-11-15 against ISO-NE's posted prices for Keene Rd showed exactly
that: each published wholesale part equalled the :55 sample, and the
first hour missed ISO-NE's hourly real-time LMP by 20 USD/MWh because
the hour opened with a spike the :55 sample came before. The market's
real-time hourly price is defined as the hour's first 5-minute price,
the interval that begins as the slot opens. ISO-NE posts an interval
about 25 s after it begins (measured 2026-11-15 at the 09:45 and 09:50
boundaries: 23.5 s both times, by polling `fiveminutelmp/current` once
a second), so the gate now asks on every tick (1 s) from the top of the
hour until the current interval is the slot's own and publishes on it; `fetch_deadline_s` (240 s) without it
publishes stale with the critical glitch as before. `fetch_lead_s` is
gone. The README names the A-1 tariff sheet it copies.

## 2026-11-15 — README to the repo pattern; module docstrings to the documentation convention (`a6f6119`, jm/price-at-slot-open, OPS-617)

**Why:** the executor's Domain Summary is copied verbatim from the
README, so the README comes first: a summary for a person with no code
words, box names or paths, then what the maker speaks and how it runs,
install last. Docstrings stop narrating literals the executor's
Boundaries rows now own (the tariff table, the routing key) and state
each module's purpose for a reader who has not read the code.

## 2026-11-15 — upgrade to 0.7.3 gwbase (`b393fa0`, merge of jm/log-tz, PR #81)

**Why:** gwbase 0.7.3 renders log timestamps in a configured zone
(`log_tz`), and the maker's hour is the market's hour; `template.env`
sets `GWMM_LOG_TZ=America/New_York` so a log line and a slot name read
on the same clock.

## 2026-11-14 — latest.price 001: the price in its parts, delivery at latest Versant A1 (`db25c3f`, squash of jm/latest-price-001, PR #80, OPS-666)

**Why:** the price the LTN faces is the sum of parts that settle with
different counterparties, and `latest.price` 000 gave no way to recover
them. The maker now publishes `latest.price` 001: the ISO-NE five-minute
LMP's energy, congestion and loss components as three `WholesaleEnergy`
/ `WholesaleCongestion` / `WholesaleLoss` parts, the Versant A-1
delivery price as the `Delivery` part with `TariffAlias`
`versant.a1.home.eco.bonus`, and the price as their exact integer sum.
Prices travel as integers times 1000 from the ISO-NE parse onward, so
the sum axiom holds by construction. The A-1 table moves to the
Seventeenth Revision (effective 2026-07-01), the same numbers the
price-forecast service uses, so a realized price and its forecast agree
on delivery. The stale-fetch fallback republishes the last wholesale
parts with the hour's delivery price, as before. `gwmm show` prints the
parts.

## 2026-11-04 — The maker declares GwGNodeClass.MarketMaker; ci.sh is the one gate (`4f02d29`, PR #79 `28e45fa`)

gridworks-base 0.7.1 makes `GridworksActor` take its class from
`gw.g.node.class`, check the identity file against it at boot and derive
its transport class from it. The maker passes `GwGNodeClass.MarketMaker`
and nothing else about its class, and pins the new gwbase; the
enum is imported from gwbase's snapshot, not seeded here. The gate
follows sema and gjk: `ci.sh` owns the steps and exports the dev broker
URL when a broker answers on 5672, so the broker test runs locally as in
CI; the workflow is checkout, uv and `./ci.sh` with the dev-rabbit
service; `ruff check` runs with `--no-fix`.

## 2026-10-22 — The maker publishes only at the top of the hour (`4ab796e`, OPS-615)

A maker that boots mid-slot no longer publishes for the open slot; its
first publish is the next top of the hour. The LTN clears against a
price only when its bid is in, at the top of the hour, and holds its
running contract across a restart from `slow_dispatch_contract.json`,
so a mid-hour price has no reader. The dev run showed the boot publish
as a second `latest.price` for the 11:00 slot with a different LMP than
a top-of-hour publish would have had; one price per slot is the rule
the stopgap keeps.

## 2026-10-22 — launch stopgap marketmaker 2026-2027 season (`3e28a96`, OPS-615)

The repo is gutted and rebuilt on gwbase 0.6 and uv, as the launch
design locked. What remains is one gwbase actor with the MarketMaker
transport class that publishes `latest.price` for the Keene `rt60gate5`
slot at the top of every hour, as the broadcast
`rjb.<maker-alias>.mm.latest-price`: ISO-NE's current 5-minute LMP at
Keene Rd plus the Versant A-1 delivery price for the hour. When ISO-NE
does not answer, it publishes the last price and raises a Critical
glitch. Bids are received and dropped. The first-pass simulation code
that never ran, its XSLT code generation, poetry and docs are gone; the
old repo is in git history as design intent.
