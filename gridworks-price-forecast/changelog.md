# Changelog

A reverse-chronological log of WHY we made each change **in the
`gridworks-price-forecast` code repo**. The matching code-repo commit
holds the WHAT (the diff). Each entry's date and one-line title mirror
that commit.

Newest at the top.

## 2026-12-09 — Price delivery from the residential.tou.tariff word; announce when the channel is up (`524db97`, merge of jm/tariff-from-word, PR #4, OPS-729)

**Why:** `tariff.py` was a hand copy of the Versant A-1 sheet, one of
two in the fleet (the MarketMaker has the other), and the dashboard's
copy disagreed with it on holidays: the negative price of OPS-726. The
seed now vendors `residential.tou.tariff`, and the module reads the
registry's Versant instance from the snapshot's sample, resolving
holidays, observance, season and rung by the word's own reading rule;
the price table, the window hours and the holiday list are gone from
the code. The forecast's test pins its prices through the same reader,
and the tariff tests cover the Thanksgiving hour, the last-Monday
ordinal in a five-Monday May, every observance value and the winter
season's wrap over the year end.

## 2026-12-07 — Announce the kept forecast once at start, not on reconnect (`cdd0b4f`, jm/price-publish-when-consuming, OPS-729)

**Why:** the first cut re-announced the kept document on every
reconnect. The journal already has it, so a reconnect sends nothing;
the kept document is queued for broadcast in the constructor and goes
out once, when the channel is first up after a start. `PriceActor.tick`
is the one place a document is sent from.

## 2026-12-07 — Announce the forecast when the channel is up, after a startup delay (`5cb5a77`, jm/price-publish-when-consuming, OPS-729)

**Why:** the actor's first document is built within a second of start,
and `publish` ran on the watcher's thread with no regard for the
rabbit channel; `send` is fire-and-forget, so the actor logged
"published" while rabbit had either no channel or no bound queue to
deliver to. In the dev-sim pod on 2026-12-07 the document went out at
21:17:51.87 ET and the ear bound its queue at 21:17:52: the journal
never held it, the LTNs' `flo.params` named a forecast the dashboard
could not find, and the price panel stayed empty. A built document is
now held as unannounced and broadcast once the actor's channel is up
and `announce_startup_delay_s` has passed, and a document kept from
before a restart is queued the same way at start. A reconnect sends
nothing: the journal already has the document. The delay is a required
setting, as the registry's snapshot delay is; a deployed `.env` needs
`GWPF_ANNOUNCE_STARTUP_DELAY_S` before the next restart.

## 2026-12-07 — update sema requesting and ci.sh to match general practice (`8788828`, jm/docker-hygiene, PR #3, OPS-760)

**Why:** the vendored snapshot predated `check_staging.py`, so nothing
failed when a staging word reached the closure or the seed drifted from
the build, and the GitHub workflow ran its own ruff and pytest lines
rather than `ci.sh`, so a local pass was not a CI pass. The seed now
states `package_name` and `vendor_dir` and the regen script is one call
to `sema snapshot regen` (sema `53cc1c3`), which puts `check_staging.py`
in the snapshot; `ci.sh` runs it after the format check, and `tests.yml`
runs `ci.sh` and nothing else.

## 2026-12-07 — Every branch publishes its image tag, each platform on its own runner (`a32685f`, jm/docker-hygiene, PR #3, OPS-760)

**Why:** `image.yml` built from `main` alone, so an experiment on the
simulated stack could not pin unmerged code, and it built both platforms
in one job, arm64 under QEMU emulation and without a layer cache. Every
push on any branch now publishes `ghcr.io/thegridelectric/gwpf:<YYYYMMDD>__<short sha>`
and `latest` moves only when the commit is main's tip at merge time; each
platform builds natively on its own runner, caches layers in the Actions
cache, and the two digests merge into one manifest list under the tag.
The pattern and its review are OPS-760.

## 2026-12-03 — The service ships as an image, gwpf, with its identity from the registry's export (`5ac4e8b`, merged `77d09d9`, #2)

**Why:** two changes that touch the same lines, made once. OPS-741: every service the simulated stack runs ships as an image its own repo publishes, so the repo gains a `Dockerfile`, a `.dockerignore` and `image.yml`, which publishes `ghcr.io/thegridelectric/gwpf:<YYYYMMDD>__<short sha>` for amd64 and arm64 on each push to `main` with the full sha inside as `org.opencontainers.image.revision`; the recipe that was `experiments/dev-sim/price.Dockerfile` is now the repo's own. OPS-720 leg 1: the hand-stated `scripts/dev-g.node.gt.json` had a GNodeId the registry's seed never issued, so it is replaced by `dev-universe/d1.price-g.node.gt-006.json`, a copy of the registry's export at `3e9c863` recorded in `dev-universe/REGISTRY_COMMIT`, and the image copies that file. The image sets `GWPF_G_NODE_PATH` to it and `GWPF_DATA_DIR` to a `/data` volume, so a `d1` run sets nothing for identity and keeps its forecast across a restart.

## 2026-11-26 — README and docstrings to the documentation standard (`4eff66b`, jm/readme-executor, OPS-437)

**Why:** the executor's Domain Summary is copied verbatim from the
README, so the README comes first: a summary for a person with no code
words, box names or paths, then what the service speaks, its two
processes and how it runs, install last. Docstrings stop restating the
tariff table and the run commands, which the executor's Boundaries and
Settings rows own, and state each module's purpose.

## 2026-11-14 — Serve and broadcast gw.price.forecast, one per ISO-NE posting (`eecfecc`, squash of jm/price-components, OPS-666)

**Why.** The stopgap service rebuilt its forecast on every hour's first
request and minted a new id each time, so nothing could say which
forecast a FLO ran on, and nothing was journaled. The visualizer's price
panel needs the forecast in force at a past hour, which means each
forecast has to exist once, with a stable id, on the bus.

- The service asks ISO-NE's `/info` what has been posted, every five
  minutes from 12:30 Eastern until tomorrow's prices appear and hourly
  otherwise, and builds one forecast document per posting.
- A document is 72 hours; the HTTP view is its next 48 hours under the
  same id, so every value an LTN pulls is in the broadcast document.
- The service is a gwbase GNode actor (`gwpf rabbit`) that broadcasts
  each new document on the radio channel named for the market. The read
  API serves the kept document and never calls ISO-NE.
- The word is `gw.price.forecast`, vendored published (sema `bba18bc`),
  so the regen script no longer admits staging words and the service may
  run against the `hw1` broker; the stopgap word is gone from the repo.
- The forecast is one price per hour, `PriceX1000List`: the FLO
  optimizes against the sum of the price lists and makes no decision on
  how the price divides. An hour's price is the day-ahead LMP plus the
  delivery price; the tariff alias setting is gone with the parts. The
  snapshot takes `gw.market.product.name` 001 (`rt60gate1`); the
  service, the scada's LTN and the LTN port deploy in one cutover.
- The ISO-NE posting a document was built from, and how many of its
  hours are ISO-NE's own, are kept in a file beside the document. No
  word states a forecast's basis yet; the record names the basis word
  that would retire it. The watcher reads the posting from that file to
  tell whether ISO-NE has posted again.
- A kept file the snapshot cannot decode is ignored and rebuilt. The
  dev run found the actor dying at boot on a kept file in the earlier
  shape, because the snapshot's decode error is not a `ValueError`. A
  test reproduces it.
- The A-1 delivery table is at the Seventeenth Revision (effective
  2026-07-01), with a note naming the missing tariff word.
- The default alias is `d1.price`, a service directly under its
  universe root.

## 2026-10-20 — stopgap price forecast service (`41b51a1`)

**What:** the first code in the repo: a read-only FastAPI serving
`gw.stopgap.price.forecast` for the next 48 hours. Energy is ISO-NE
day-ahead hourly LMP for Keene Rd, with hours past the last published
day repeated by hour of day; delivery is the Versant A-1 total-delivery
table by period, winter and non-winter, with the tariff's holidays. The
last good forecast is kept on disk and served with its past hours
trimmed when ISO-NE cannot be reached. Two routes serve the same word:
the house-pattern `/<hyphenated alias>/latest-forecast` and the legacy
path the LTN has hard-coded. Vendored sema snapshot, ci.sh, the systemd
unit and shell aliases for the forecast box.

**Why:** the price service the LTN FLOs read went with the PriceDb box
and its code survives nowhere, so every hourly FLO has been skipping for
want of a forecast. This is the smallest service that restores it in the
repo and on the box the real service (OPS-437) grows into, with no
database and no LTN change. OPS-610.
