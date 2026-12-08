# Python 3.14

Status: Draft · Pass 0 · Updated 2026-12-07 · Linear: OPS-758

**EDD: no** a toolchain move; verified by each repo's CI green on 3.14
and each box's service healthy after its restart on a 3.14 venv.

> What this is: gridworks-base and every service that runs on a GridWorks
> box move from Python 3.12 to 3.14, one interpreter for the fleet, with
> the box Python supplied by uv rather than the OS.

## Why

Every repo says `>=3.12` and four of them cap below 3.13; gridworks-base
allows `<3.14` but its CI tests only 3.12. Every box venv is on the OS
Python: `/usr/bin/python3.12` (3.12.3) from Ubuntu 24.04 on eleven
venvs, pyenv 3.12.5 on web-api2. Python 3.12 leaves support in October
2028; 3.14 (October 2025) in October 2029, and the dependency set is
ready: with the ceiling raised to `<3.15`, `uv lock --python 3.14`
resolves for all thirteen repos (base, scada, registry, flo, ear,
marketmaker, journalkeeper, price, weather, shovel, alerts, web-backend,
cert; scratch copies, 2026-12-07).

Ubuntu 24.04 has no 3.14 package, so the box interpreter becomes a
uv-managed Python (`uv python install 3.14`), which bundles its own
OpenSSL. That is also the client move OPS-742 Step 3 asks of every
native service, so the two are one change per box.

## Decisions

- **3.14, not 3.13.** Both are open; 3.14 saves doing the pins, locks
  and box installs twice. 3.15 is not considered until its first
  bug-fix releases.
- **The box Python is uv's.** Each service repo gets a `.python-version`
  of `3.14`; `uv sync --frozen` on the box installs the managed
  interpreter and builds the venv on it. The OS Python stays for the OS.
  gridworks-base is a library and keeps `.python-version` gitignored; its
  CI matrix is where both rows run.
- **Ceilings say `<3.15`.** A repo that caps below the next minor caps
  on purpose; the four `<3.13` caps have no recorded reason and lift.
- **Images follow the repos.** A Dockerfile moves to
  `python:3.14-slim-trixie` when its repo moves (the base the
  containerized ear takes first, OPS-676 and OPS-742).
- **The pis are not in this design.** The six scada pis run pyenv 3.12.4
  on bookworm and move with the January 2027 card image; the scada repo
  still raises its ceiling here so the image can be built on 3.14.

## Plan

1. **gridworks-base.** `requires-python = ">=3.12,<3.15"`, CI matrix
   3.12 and 3.14, lockfile regenerated, a release. Consumers on 3.12
   are unaffected.
2. **Each service repo**, one PR each: ceiling `<3.15`, `.python-version`
   `3.14`, `uv.lock` regenerated, CI `python-version` 3.14, Dockerfile
   base `python:3.14-slim-trixie`. Order: ear (it goes first in
   OPS-676), then registry, journalkeeper, flo, marketmaker, price,
   weather, shovel, alerts, web-backend, cert, scada.
3. **Each box**, from its instance-README: pull, `uv python install
   3.14`, `uv sync --frozen`, restart, check. One box at a time; the
   restart is the same cert and the same instance, so the FIS lease is
   unaffected. Record `python --version` and `ssl.OPENSSL_VERSION` from
   the venv in the box's instance-README. Boxes: gnr, ear (both logins),
   gjk, flo, mm, forecast, alerts, rmqtap (shovel), web-api2. The
   certbot box has no GridWorks venv (checked 2026-12-07) and is not in
   the list.
4. **Then** OPS-742's Step 3 checks the hybrid group from one box once
   the broker is on 4.4.

## Verification

- Every repo's CI green on 3.14.
- Every box venv reports 3.14 and its service is healthy after restart;
  the recorded OpenSSL is 3.5 or later.
- No `<3.13` or `<3.14` ceiling remains in a service repo.

## Open

- The weekly patch run (OPS-675) patches the OS; a uv-managed Python is
  patched by `uv python upgrade`, which no box routine runs yet. Where
  it belongs is decided before the first box moves.
- web-api2's pyenv is retired by the move, or kept for a reason stated
  in its instance-README.

## Do this next

Step 1 is committed on gridworks-base branch `jm/python-3-14` as
`f56044e`, `ci.sh` green on Python 3.14.8; the PR and the 0.7.4 release
are next.
Then step 2 starts with the ear: ceiling `<3.15`, `.python-version`
3.14, `uv lock`, CI `python-version` 3.14, Dockerfile base
`python:3.14-slim-trixie`, on a `jm/python-3-14` branch of gridworks-ear.
