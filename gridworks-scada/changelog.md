# Changelog

A reverse-chronological log of WHY we made each commit **in the
`gridworks-scada` code repo**. The matching git commit (in
`gridworks-scada`) holds the WHAT (the diff). Each entry's date and
one-line title mirror the corresponding code-repo commit.

This changelog does NOT track wiki edits — those live in the wiki
repo's git history.

Newest at the top.

## 2026-12-10 — Pin the RSWT alignment's actor paths and clear the lint (<!-- pending commit -->, td/aligning-rswt, OPS-765)

**Why.** PR 652 moves the load forecast, the room temperature and the
RSWT into `heating_curve.py` for the scada and the LTN alike, and its
pure functions are tested. The actor paths around them were not: the
derived generator's zone walk for the room temperature, the hour it
files the rolling distribution energy under and where the published
forecast starts, and the LTN's `get_RSWT` with its minus-delta-T path.
Each gets a test on the branch so the behaviour the PR adds is pinned
before it merges. The one lint failure on the tip (an unused `data`
after `hold_forecast` took over) goes, and `LoadHistory.update` says
why the scada's and the LTN's histories differ a little: the scada
records the hour at its end from the live channel, the LTN some minutes
before the slot from its copy.

## 2026-12-10 — Aligning energy and RSWT parameters between LTN and Scada (`718d82d1`, PR #652)

**Why.** The LTN and the scada estimated the house's load and required
supply temperature from two parameter sets, `Ha1Params` on the scada and
the FLO's on the LTN, and the two disagreed. One heating curve in the ops
word (`HeatingCurve`: a delta-T line in supply temperature,
`ChcDeltaTInterceptF`, `ChcDeltaTSwtCoeff`, and a mass flow) is read by
both through `heating_curve.py`, which also builds the load forecast from
the recent distribution energy and the weather. The generator holds two
heating forecasts from one load forecast: the house as forecast, which
the leaf ally, the cold watch and the LTN's copy read, and local control's
with the ops word's `LoadOverestimationPercent`. Usable energy runs on
local control's; the cold watch reads the unboosted value. `Ha1Params`
and its word leave the snapshot.

## 2026-12-09 — The derived generator reads every tariff hour through tou_schedule (<!-- pending commit -->, jm/layout-lite-015, OPS-729)

**Why.** `compute_required_energy_wh` and `rwt_f` stated the Versant
tariff by clock: forecast buckets at 7 to 11, 12 to 15 and 16 to 19
o'clock, a weekday-and-hour test for which on-peak windows lie ahead,
the midday gap's length as the 4 in `0.8*4*HpMaxKwEl`, and in `rwt_f`
"afternoon only" as 12 to 19 and "from 16:00". The scada speaks
`residential.tou.tariff` and `tou_schedule` is its one answer to "is it
on-peak", so the generator asks it for the next OnPeak window and its
same-day successor (`onpeak_windows_ahead`), sums the forecast over
those windows, and takes the gap's length and weather from the gap
itself; `rwt_f` splits the tariff's windows by wall time
(`tou_schedule.clock_windows_split`) and counts only the windows still
to come once one has closed. The one number left is
`PREPARE_HORIZON_H = 11`, how long before a window the store prepares,
chosen to keep Sunday charging where it was (the forecast as horizon
would have charged through Sunday's Shoulder hours). An oracle test
holds the pass to the clock rule at every hour of the week on the
fixture tariff; differences are confined to what the clock rule could
not see: a weekday holiday prepares for nothing, a one-window tariff
prepares for its one window, the gap's weather is the gap's and not
every midday in a 48-hour weather forecast, and from inside an
afternoon window `rwt_f` no longer counts the next day's afternoon.

## 2026-12-09 — A hub event the layout expects and no actor reads is a Warning glitch (`91d5838f`, jm/hubitat-unhandled-post-glitch, OPS-771)

**Why.** The Hubitat actor accepted every Maker API POST with a 200 and
dropped any event with no registered handler, in silence. At every
two-pi house the thermostat actors run in the secondary scada and the
hub posts to the primary, so no handler ever exists there and the push
path has been dead at every house without a trace in the log or the
journal (found at beech, 2026-12-09). The actor now knows from the layout
which (device, attribute) pairs its hub is expected to post, and an event
in that set with no handler in its process sends `hubitat-event-unhandled`,
once a day. Events the layout never asked for (humidity, battery) stay
silent. Test in `tests/actors/test_field_glitches.py`.

## 2026-12-04 — Fixing several issues discovered after Elm failure (`b7375e62`, PR #650, OPS-727 and OPS-728)

**Why.** The Nov 27 night at elm (OPS-727) found a leaf ally that could
not wake on a `gw.house0.no.sieg` layout, a `FloRefusal` copied to the
scada that stopped the proactor, and a stores-empty judgment reading
temperatures only the controllers refreshed (OPS-728). The ally's
keep-as-is relay set is conditioned on the layout having a sieg loop,
in both House0 allies, with a test on the hazel no-sieg fixture; the
scada has a case for `FloRefusal` and a test that it does not raise;
`ScadaData.record_latest` is the only writer of latest channel values,
so the cold judgment and the store temperatures read what the sensors
last said; and a temperature that fails to convert is a Warning glitch
from the scada, once per channel and then daily, where the controllers
had sent one every pass.

## 2026-12-07 — Each platform builds on its own runner, with a layer cache (`7c4a697e`, jm/layout-lite-015, OPS-729)

**Why:** the image built both platforms in one job, arm64 under QEMU
emulation and without a layer cache, so every push redid the full
install. `image.yml` now builds each platform natively on its own runner
(GitHub's arm runner is free for a public repo), caches layers per
platform in the Actions cache, and merges the two digests into one
manifest list under the commit's tag.

## 2026-12-07 — Every branch publishes its image tag; latest follows main (`aca32eea`, jm/layout-lite-015, OPS-729)

**Why:** the simulated stack in `experiments/dev-sim` runs pulled images
only, and `image.yml` built them from `main` alone, so an experiment
could not run unmerged code on the pod and the EDD order (experiment,
then merge) was unreachable. A push to any branch now publishes
`ghcr.io/thegridelectric/scada:<YYYYMMDD>__<short sha>` for the branch
commit, and `latest` moves only on `main`, so a pod pin can name a
branch commit and the experiment's record is the PR's evidence.

## 2026-12-03 — The scada publishes its image as scada, with the LTN as a second command (`66f718cf0`, jm/ghcr-image, OPS-741)

**Why:** the simulated stack built the scada from a sibling checkout with
a Dockerfile kept in `experiments/dev-sim`, and the pod's `ltn1` and
`ltn2` ran the same image. The repo now owns it: a `Dockerfile` whose
entrypoint is `gws` (`run` by default, `ltn run` for the MQTT-side LTN),
a `.dockerignore` that admits only what the Dockerfile copies, and
`image.yml`, which pushes `ghcr.io/thegridelectric/scada:<YYYYMMDD>__<short sha>`
and `latest` for amd64 and arm64 on each push to `main`. The runtime
stage keeps the two protocol packages beside the venv because the lock
installs them editable. The Pi driver group is not installed; the image
is for a simulated plant.

## 2026-12-03 — The LTN contract handler drops its hand-copied on-peak test (`6357f9246`, jm/price-stages, OPS-684)

**Why:** the fuel-substitution rule left with the price-stages rebuild and
its `is_onpeak` (weekday hours 7 to 11 and 16 to 19, no holidays) stayed
behind with no caller. It was the one on-peak reader in the scada that did
not go through `tou_schedule.py` on the ops word's tariff.

## 2026-12-03 — A holiday shifted across the year end is read as one (`52324855b`, jm/layout-lite-015, OPS-729)

`tou_schedule.schedule_day` looked a holiday up in the set of the day's
own year. The observance shift can move a holiday across the year end: a
Saturday New Year's Day under SaturdayToFridaySundayToMonday is billed on
the Friday before, a date the previous year's set misses. The set now
spans the years on either side of the day. Found while the alerter's
mirror of this reader was written.

## 2026-12-01 — The scada units turn on Python's faulthandler (`4f2ea9ff`, squash of jm/scada-heap-abort, PR #648, OPS-736)

**Why.** fir (2026-11-24) and elm (2026-12-01) each lost the scada to
glibc heap corruption: `free(): corrupted unsorted chunks`, SIGABRT,
a systemd restart, and nothing in the journal about which code was
running. `Environment=PYTHONFAULTHANDLER=1` in `gwspaceheat.service` and
`gwspaceheat2.service` makes Python write every thread's traceback to
the journal when the process gets SIGABRT, so the next abort names the
native call behind it. The systemd watchdog also kills with SIGABRT, so
a watchdog kill now leaves the same traceback. `tests/test_service_units.py`
pins the setting in both units. A pi picks it up when root reinstalls
the unit files; `roll.sh` refuses to move a pi whose unit files changed
until that is done.

The squash also fixes CI, red on `main` since #647: `test_ltn_zone_is_the_tariff_zone` builds its own LTN settings
and instantiates the app outside the live-test helper, so nothing put
TLS keys in its config dir. The repo's test dotenv turns TLS off, which
is how it passes on the laptop; GitHub CI replaces that dotenv with
`tests/config/.env-ci`, where every link uses TLS, and the LTN's
`scada_mqtt` client failed at `tls_set` for want of a cert. The test now
does what the helper does: when the settings use TLS it copies the test
keys into place (`gwproactor_test.certs.copy_keys`), which CI generates
from its test CA. Reproduced locally with
`GWPROACTOR_TEST_DOTENV_PATH=tests/config/.env-ci` before the fix.

## 2026-12-03 — layout.lite 015: the scada speaks residential.tou.tariff (`41f678c9`, jm/layout-lite-015, OPS-729)

**Why.** The tariff the layout stated, `gw.tou.tariff` 000, had the
on-peak windows and nothing else, so the scada knew no holidays: it ran
the heat pump's on-peak rules on Thanksgiving. `residential.tou.tariff`
000 states the periods as a ladder, the seasons, the delivery prices,
the holidays as date rules with the observance and the day a holiday is
read as, and the sheet's provenance. The snapshot is regenerated from
sema ce2ec76, where the closure and `layout.lite` 015 are published, so
none of them is on the seed's `staging.allow`; the twins are
hand-written with every axiom as a `check_axiom_n` and a refusing test
per clause; `layout.lite` moves to 015 and the operational params point
`Tariff` at the new word, with the four fixtures on the Versant A-1
instance. One reader, `tou_schedule`, answers which period a moment is
in and when the next window of a period opens: a holiday takes the
windows of `HolidayReadAs`, shifted by the observance rule. The actor's
`in_onpeak_window` and the House0 buffer-only machine's readiness check
read it, so the machine's hardcoded 5, 6, 14 and 15 o'clock hours are
gone: a window two hours ahead on the tariff is what makes the buffer
check run, and a holiday or weekend has none. No house rolls to 015
until the journalkeeper, gateway and api hold 015: they hold published
words only and would drop the layout.

## 2026-12-01 — The LTN's zone is the tariff's zone (`f5540625`, squash of jm/ltn-zone-from-tariff, PR #647, OPS-729)

**Why.** The scada and every node actor read the house's zone from
`Tariff.TimezoneStr` in the operational params, while the LTN read a
settings default, `America/New_York`, with two more literals in the
saved-event filename and the dashboard title. One house, one zone: the
LTN reads `self.ops.Tariff.TimezoneStr` like the scada and hands the
zone to its contract handler and dashboard. `LtnSettings.timezone_str`
and its `LTN_TIMEZONE_STR` env line are gone. A test boots an LTN app on
an operational-params file whose tariff names Chicago and asserts the
LTN and its contract handler run on that zone.

## 2026-11-25 — The snapshot takes gw.boiler.backup 001 as published (`8559fc37`, squash of jm/boiler-backup-001-published, PR #644, OPS-716)

**Why.** gw.boiler.backup 001 was promoted in sema (`672c1aa`) so that
every repo that decodes it reads one fixed shape. The seed no longer
allows it as a staging word, and the snapshot is regenerated from that
sema commit. The word's schema is the one the scada already had, so no
code or layout changes.

## 2026-11-25 — gw.boiler.backup names its relay InterceptRelayName (`44bd8271`, squash of jm/intercept-relay, PR #643, OPS-711)

**Why.** Sema renamed `AquastatCtrlRelayName` to `InterceptRelayName` in
gw.boiler.backup 001, in place while the version is staging, because the
old name described the House0 buffer-tank aquastat at plants that have
none. The snapshot is regenerated and the twin, the backup axiom helper
and the three layout fixtures follow it. Nothing the scada does changes:
the field is read in one place, the roster check that every relay a
backup names is a Relay node, and the House0 and Nolan node name
`aquastat-ctrl-relay` stays. A layout written before the rename does not
decode on this line, so a house moves to it by `roll.sh` with the
regenerated tlayouts file.

## 2026-11-24 — The CT ADC twin takes its mux fields (`6c2bd833`, squash of jm/gw108-ct-mux, PR #640, OPS-701)

**Why.** sema `081c944` lets i2c.ct.interface.capability place the CT
ADC behind a board mux, and the spruce Rev C layout now states its CtAdc
that way. The snapshot is regenerated from that commit, and the twins
follow the oracle: `I2cCtInterfaceCapability` gains `MuxName` and
`MuxChannel` with `check_axiom_1` MuxPairing, and the device-type twin's
`check_axiom_4` checks the CtAdc against Muxes as it checks each DAC.
The named-types tests cover both, and gw1.scada.device.type.gt axiom 4
leaves the known-untested allowlist. Today's scada ignored the two
fields on decode, so the layout boots either way; the twin keeps the
scada's conformance sweep honest.

## 2026-11-25 — Proactor pin to v4.1.13+jm4 (`1393c09b`, squash of jm/proactor-jm4, OPS-304)

The fork's jm4 bounds the scada's MQTT recovery: one jittered reconnect
schedule capped at 30 s for a link that never connected and for one
whose connection dropped (paho's own retry is off), reset by an
accepting CONNACK, and the configured keepalive reaching `connect()`
with a 30 s default, so a half-open socket is noticed within a minute.
The 2026-02-12 blackout (Maple and Fir comms-dead ~17 min on a socket
with no RST) and the 2026-10-11 drill's in-phase return are the two
behaviours it ends. Pin and lock only; the fleet picks it up at the
next roll.

## 2026-11-25 — pump doctors check power also (`4c8897c1`, squash of jm/pump-doctor-power-guard, PR #641, OPS-714)

**Why.** Beech, 2026-11-24 11:16: local control closed the store pump
relay for a charge, the pump drew 19 to 24 W and the store hot pipe rose
8 °C, the store flow meter read zero as it has since 2026-10-25, and the
store pump doctor cycled the pump three times and paged Critical "Store
Pump Failed!!". The same replayed at 18:14 until admin took the pump.
The doctors judged a pump by its loop's flow meter alone, so a dead
meter read as a dead pump. Both monitors now read the circulator's
power channel from the layout's `gw.circulator` record for the role:
power above a stall ceiling of 6 W means the pump is running, the
doctor is not triggered, and after 60 s of no flow under a running pump
one Warning glitch goes on the flow meter's node (the channel's
`CapturedByNodeName`) with the power and flow in its details, once per
relay close or zone call. Both doctors count a running draw on two
consecutive polls as a successful attempt, so a stall that clears
counts even with the meter dead. At or below the ceiling the flow meter
decides as before: a stalled ecocirc+ hums at 1 to 5 W, and oak dist
runs at 4 to 5 W at its deployed 5.0 V and keeps its flow-based
verdict. The ceiling is a module constant in
`actors/procedural/pump_power.py`; the per-model figure from the
circulator's device type retires it (design, OPS-714). Tests replay the
beech trace (no doctor, one Warning, no second), the 2026-01-22 stall
(doctor triggered, at 1 W and at the ceiling) and an attempt that
succeeds on power alone, on both pumps and both House0 fixtures. A
bounded chip rolled to beech ahead of the design's Accepted gate, on
the human's go.

## 2026-11-24 — The scada and LTN state the lift COP model: cop.curve 001, flo.params 005, ha1.params 007 (`6460f07e`, jm/flo-params-005, draft PR 639, OPS-710)

**Why.** Since 2026-11-20 the derived generator and bruce compute COP as
`CopIntercept + CopLwtCoeff * max(0, LwtF - OatF)`, while cop.curve 000,
flo.params 004 and ha1.params 006 declare an outdoor-air model in those
field names. The twins move to the versions that state the lift model
(`Intercept`/`CopIntercept` and `LwtMinusOatCoeff`/`CopLwtMinusOatCoeff`)
with their NonPositive lift axioms, and `make_ha1_params` and the LTN's
flo.params fill copy the two fields from the ops. The derived generator's
formula and values are unchanged. `FloParamsHouse0.COP` had no caller
and computed the outdoor-air model; it is removed. The four test ops
files take cop.curve 001 with their intercept and a lift coefficient of
0. The seed allows flo.params and ha1.params while 005 and 007 are
staging; the LTN on this branch sends flo.params 005, so no box runs it
before promotion. Snapshot from sema `749dbd7`.

## 2026-11-24 — gwsproto DeviceType gains Gw108RevC (#638) (`10ace55b`, jm/gw108-revc, OPS-701)

**Why.** Closes the jm/gw108-revc branch spruce ran (`e9bf4a93`). #637 already has the same Gw108RevC change, so the squash changes no file; main is the one branch every pi deploys from.

## 2026-11-24 — The seed states the snapshot's staging policy; ci.sh checks the vendored snapshot against it; gw.boiler.backup twin at 001 (`65b66d4e`, jm/snapshot-staging-policy, OPS-702)

**Why.** Whether the oracle snapshot may hold staging words was decided
by a hard-coded `--allow-staged` in the regen script, one of three
conventions across the six consumers (OPS-702). The seed now states it:
`staging.allow` names the 100 staging words the closure reaches (the
contract, layout and operational-params vocabulary), with `package_name`
and `vendor_dir`, and `scripts/regen_sema_snapshot.sh` is one call to
`sema snapshot regen` with no flag. The snapshot ships its own
`check_staging.py`, which `ci.sh` runs under `python -P` (the vendored
`types/` package would otherwise shadow the standard library): it fails on
a staging word the seed does not allow and on a seed that changed since
the build. The snapshot is regenerated from sema `ac40b4b`, the pushed dev
commit that adds the policy; the only vocabulary change it brings is
`Gw108RevC` in `gw1.device.type`, so the `DeviceType` twin and its test
from `e9bf4a93` come with it, uncommitted here, so the conformance test
passes on main before jm/gw108-revc merges.

One squashed commit. Sema split `gw.boiler.backup`: 000, the relay required, is published as every shipped layout holds it; 001, staging, makes `FailsafeRelayName` optional for a boiler that fires on its own aquastat, and `gw.hydronic` references 001 alone. The twin follows, and the house0, no-sieg and nolan families keep requiring the relay through `check_backup_relays`. The seed, the layout fixtures and the loader-guard test are at 001. A box runs this only after its layout file is regenerated at 001 and rolled. `ci.sh` names no deploy branch, since the scada rolls branches to boxes.

## 2026-11-20 — gwsproto DeviceType gains Gw108RevC (`e9bf4a93`, jm/gw108-revc, OPS-701)

Spruce runs a Gw108 Rev C and its board record names `Gw108RevC`, which
sema's staging `gw1.device.type` now lists. The oracle snapshot is
regenerated from the sema branch that adds only that value (`3b24e54`, on
`cfa2b66`, so the experimental flo knob stays in its own wave) and the
hand-written `DeviceType` twin gains the member. The four device-type
tests that used `Gw108RevC` as their stand-in for a name outside the
vocabulary use `Gw108RevZ`.

## 2026-11-20 — The LTN speaks flo.params 004 and reads flo.recommendation 003 (`abe831f2`, #636, jm/flo-tuning-experimental, OPS-696)

**Why.** `flo.tuning.bruce` 003 and `flo.path.penalties.bruce` 002 move the two unmet-load knobs and their penalty series into an open `Experimental` dict, so a knob under tuning changes bruce and nothing else (OPS-696). The words that nest them follow: `flo.params` 004, `flo.rerun.request` 002, `flo.recommendation` 003, `gw.operational.params` 000 repointed in place. All five are staging in sema (`c8cc461`), so the snapshot is a dev-only staged one until they promote. The oracle snapshot is regenerated; the twins
`FloTuningBruce` and `FloPathPenaltiesBruce` move the fields into
`Experimental` (a `Dict[str, Any]`, the generator's rendering of an open
container) and `FloParams` and `FloRecommendation` take the new versions;
the ops-params fixtures are the tlayouts output at 003. The scada speaks one
version of each word, so a 002 tuning in an ops file is refused at boot.

## 2026-11-19 — Remove minimum RSWT forecast (`2b1aa50d`, #633)

**Why.** The LTN's FLO request clamped every forecast required source
water temperature to at least 100 F before sending it. The clamp hid the
RSWT curve's own answer from bruce; the curve is the place to fix a low
value (OPS-646), so the request sends the forecast as computed.

## 2026-11-18 — Plant seam: device actors reach their hardware through a plant (`2b2028f0`, #630, OPS-692)

**Why:** a device actor (relay, GPIO sensor, thermistor reader, power
meter, 0-10 V output) now reaches its hardware through a drive the layout
chooses per node: a real drive on a real board, or a link to a plant that
stands in for the hardware when the layout says a component is simulated.
That is what lets a simulated house run the production scada against a
plant instead of a sim-flagged code path, the ground the simulated-world
work stands on. PR 630 took PR 618 (the plant seam as authored) and added
what the scada protocol asks of a sculpt: main merged in, the sema
snapshot regenerated from sema `dev` cfa2b66, and the five behaviour
differences an independent line-by-line comparison found against main
each fixed or kept with a test (the entries below from `jm/plant-seam`
record them one by one). The I2C sequences are unchanged. Spruce ran the
branch from 19:15 ET with a clean boot, the fleet's one GPIO relay
actuating under the pico cycler and every channel reporting, and the
fleet then rolled to the merged main house by house
(`experiments/2026-11-18-spruce-plant-seam-roll/`).

## 2026-11-18 — The relay pin's in-use warning is dropped at its setup (`1c8f686c`, jm/plant-seam, OPS-692)

**Why:** RPi.GPIO warns `This channel is already in use` whenever a pin is
already configured, and the relay pin always is after a scada restart: the
previous process leaves it driven on exit so the restart never drops the
relay, which is what we want. The warning fires on every restart and
cannot tell that from another process holding the pin, so it says
nothing. `GpioRelayDrive.attach` drops that one warning around its one
`setup` call under a `warnings.catch_warnings` filter, with the reason
beside it; the global `setwarnings(False)` would also hide the sensor
pins' warnings. One test in `tests/test_plant.py` stubs `RPi.GPIO` to warn
at setup and asserts the relay drive is silent while a sensor pin still
warns.

## 2026-11-18 — shut up the known code-update API hits (`4b65110d`, #632)

**Why:** every pico posts `/<node>/code-update` on each boot to announce
its firmware, and the pico cycler reboots the picos on purpose, so the
unserved-post catch-all logged a warning and sent an `unserved-post`
glitch per path on every cycle (eight at spruce's boot on `jm/plant-seam`,
six more at its first cycler reboot at 19:21). The post says nothing the
box does not already know. The handler now answers a path ending in
`/code-update` with 404 and neither logs nor reports it; the pico's
firmware returns without updating on anything but a 200 with content, so
its behaviour is unchanged. The in-field upgrade path is slated for
retirement, so this is a suffix check, not a served route. One test posts
a `new.code` body and asserts 404, no glitch, no log line.

## 2026-11-18 — sema_to_dc maps one TypeName/Version pair onto each data class; the flo.tuning lift is deleted (`89adfb69`, #631)

**Why:** the scada speaks one version of each sema word and stays in
lock-step with tlayouts. PR 629 added `_lift_flo_tuning_bruce` in
`sema_to_dc.py`, which rewrote a nested `flo.tuning.bruce` 001 to 002
with the penalty off before validation, so a scada could boot on the
fleet's unregenerated ops files. That turned a stale layout pair, a
fault the scada knows before any relay moves, into a silent default:
every house ran with the unmet-load penalty off, and oak and beech
never charged. The lift is deleted; `decode_operational_params`
validates the file as authored, and a 001 tuning fails the decode and
the boot. The test that asserted the lift becomes one that asserts the
refusal (`tests/named_types/test_flo_tuning.py`). The 002 pairs the
decode demands come from tlayouts, regenerated and rolled house by
house.

## 2026-11-18 — Adding unmet load penalty (`2105d874`, #629)

**Why:** the FLO gains an unmet-load penalty. The snapshot is
regenerated against sema: `flo.params` 003, `flo.path.penalties.bruce`
001, `flo.recommendation` 002 and `flo.tuning.bruce` 002, which adds
`UnmetLoadPenaltyEnabled` and `UnmetLoadPenaltyWeight`; the gwsproto
twins and the test ops fixtures follow. The commit also added a
hand-written lift of a nested 001 tuning to 002 in
`decode_operational_params`, so the scada would boot on the fleet's
unregenerated ops files with the penalty defaulted off. That lift is
reversed in the entry above.

## 2026-11-18 — A device says where it is for the log; the empty bus result is pinned (`4d8f93e9`, jm/plant-seam, OPS-692)

**Why:** the second and fourth of the five behaviour differences PR 618
does not list, and the third, which turned out to be already tested.
Main's log lines named the BCM pin ("Setting pin 22 to High",
"GpioSensor started on GPIO 22"); the branch's actor no longer knows
its pin, the drive does, so the lines read "Energize set" and
"GpioSensor started". The GPIO drive, the GPIO pin input and the two
plant-link devices now print where they are (`GPIO 22`, `plant relay
vdc-relay`, `plant pin opto-input`) and the two log lines use it; a
test in `tests/test_plant.py`. The fourth: a bus reply of success with
no value. Main passed `None` into the level arithmetic, which returned
`None` on an active-high board and raised `TypeError` on an active-low
one; the branch's drive reads it as a failed read with the bus's words
or "bus op failed". That is the right behaviour and is now pinned,
with the refused op and the timeout, in the same file. The third, a
GPIO sensor publishing the first value after a run of failed reads
whatever `AsyncCapture` says, has no counterpart on main (a raising
read there ended the sensor's task) and was already asserted by
`tests/actors/test_gpio_sensor.py` ("the first value after the outage
is a change"); kept.

## 2026-11-18 — A GPIO relay reports a failure after the write as a Critical glitch (`224ea39a`, jm/plant-seam, OPS-692)

**Why:** the first of the five behaviour differences PR 618 does not
list. Main wrote a GPIO relay's pin inline in `process_message`, on the
proactor's loop, where hardware work does not belong; an exception
there escaped to the scada's generic catch as an `actor-raised` Error
glitch. The branch actuates as a task, like the I2C relays, and the
drive hands a refused write back as data, which the actor reports as a
Critical `relay-actuation-failed` glitch. That is better. But a task
has nobody above it to catch what the rest of the coroutine raises, so
a failure in the pin report, `send_state` or the full report died
unseen ("Task exception was never retrieved"). The reporting now runs
under one catch that sends a Critical `relay-report-failed` glitch
naming the event, the exception, the trigger and the state the machine
holds. Two tests in `tests/actors/test_relay_gpio_actuation.py`, on
Nolan's `vdc-relay`: a refused write, and a step after the write that
raises. The second failed before the fix with the exception in the
task's repr and no glitch. The task object the proactor keeps per
command is OPS-694.

## 2026-11-18 — Merge main into jm/plant-seam: flo.params 003, snapshot regenerated for axiom 6 BusUniqueness (`1607446b`, OPS-692)

**Why:** main's PR #629 moves the scada to `flo.params 003`,
`flo.recommendation 002` and `flo.tuning.bruce 002`, the versions
sema `dev` now has `gw.operational.params 000` refer to. With that in,
one snapshot can again hold one version of each word, so the branch's
snapshot is regenerated from sema `dev` cfa2b66 inside the merge: the
only conflicts were in two generated snapshot files, and the regen is
their resolution. Against main's snapshot the diff is the branch's
`sim.plant.flux` and `sim.plant.actuation` words with the format they
pull in, and axiom 6 of `gw1.scada.device.type.gt` as BusUniqueness.

## 2026-11-18 — Axiom 6 is BusUniqueness; the bus actor checks for one bus itself (`952c1373`, jm/plant-seam, OPS-692)

**Why:** sema's `gw1.scada.device.type.gt` axiom 6 is now BusUniqueness
(every `BusList` Name and BusNumber unique) in place of SingleBus, which
held a board record to one bus with a reason about the scada process.
The gwsproto twin's `check_axiom_6` mirrors the new clauses, with a
test per clause and one that a record with two distinct buses is
accepted. The bus actor read `BusList[0]` on the strength of the old
axiom; it now checks the record declares exactly one bus and fails the
boot with the reason (this actor drives one adapter and has no rule for
which to open until each bus node binds to its own entry), tested in
`tests/actors/test_i2c_bus.py`. The scada's sema snapshot is not yet
regenerated: sema `dev` also moved `gw.operational.params 000` to
`flo.tuning.bruce 002` while the seed pins `flo.params 002`, which
refs `001`, so one snapshot cannot hold one version; the scada adopts
`flo.params 003` under OPS-683 first, then this branch regenerates.

## 2026-11-18 — Each scada routes devices for the ShNodes under its own top node (s or s2) (`25d9ef3e`, jm/plant-seam, OPS-692)

**Why:** One of the five behaviour differences PR 618 does not list:
`route_devices` resolved every node in the layout, so bad board data on
a node this process does not run failed its boot, and the secondary
scada built an empty plant, so a device node under `s2` would have
failed the secondary's boot on its first `my_device`. The proactor
builds actors for the nodes under its own scada node and no others.
`route_devices` now takes that node (`run_by`) and routes by the same
rule; the primary passes `s` and the secondary `s2`. Three tests in
`tests/test_plant.py`: a thermistor reader under the primary with a
config the layout word accepts and the resolver rejects fails the boot
(the device contract); the same reader under `s2` leaves the primary's
boot alone; and on a real board the reader under `s2` is in the
secondary's plant and the relays in the primary's. Today's House0
layouts put only thermostats and the TSnap `MultipurposeSensor` under
`s2`, which route nothing, so no house was exposed.

## 2026-11-18 — Merge remote-tracking branch 'origin/main' into jm/plant-seam (`567736ef`, OPS-692)

**Why:** PR 618 (device actors reach their hardware through a plant)
forked from main on 2026-11-09 and main has nine commits since. The
branch is cut from the PR's tip and main is merged in, so the plant seam
can be checked, run on a bench Pi and tried in the field against the
code the houses run now. Two resolutions. `strat_protect.py` is main's:
the PR's blind-reason log line read `hp_turned_off_time`, which the sieg
homing change removed, and main logs the reason at the same place; the
PR's test of that line goes with it. The sema snapshot is regenerated
from the two seed requests merged, which adds `sim.plant.flux` and
`sim.plant.actuation` to main's vocabulary and changes nothing else.

## 2026-11-16 — Remove the sieg valve's at-the-stop shortcut (`341090c1`, main, OPS-392)

**Why:** `97cb4440` made a strategy move to a stop the valve already
stood on send nothing. A move queued and superseded in the same call
(Blind to HpStartingUp to HpHasLift on a TurnOn while the compressor
ran out an off) was then never cancelled, and at maple on 2026-11-16
03:30 ET the park ran with the compressor on and the state saying
HpHasLift, the loop shut for six minutes to 141.8 F. The shortcut is
gone; a move to a stop runs the motor against it for the overshoot as
before, and the superseding move cancels the queued one. Two tests pin
the night: an off the heat pump runs through keeps the valve at the
send stop until the draw stops, and a TurnOn during that run never runs
the park.

## 2026-11-16 — Jm/sieg init homing (#625) (`e26011b1`, main, OPS-392)

**Why:** the squash merge of jm/sieg-init-homing to `main`: the homed
valve and the loop's own atomic (`e0b3a465`, `504e32c2`), the parked
start (`a5bfa62b`) and the off the heat pump runs through (`97cb4440`),
each with its entry below. Maple has run the branch since 2026-11-11;
beech, fir and oak take it at their next roll, and beech's is the LG's
first run of the parked start.

## 2026-11-16 — An off the heat pump runs through leaves the sieg loop open until the draw stops (`97cb4440`, jm/sieg-init-homing, OPS-392)

**Why:** a heat pump honours an off on its own clock: the Ecodan runs
about six minutes from a compressor start whatever the call does, and
on 2026-11-13 two offs seconds after a start met a valve at full keep
and took the loop to 138 and 140 F. The interim start of `a5bfa62b` had
cut the loop's one defence, leaving Blind the moment hp-boss said off,
so the running-after-off line could never move the valve. Now, with
hp-boss off, the one thing the loop looks at is the outdoor unit's draw:
over the idle line the valve is at full send (Blind) and stays there
with no motor if it is already at the stop; under it the loop rests at
keep. The 120 s off timer is gone with it, since both House0 heat pumps
honour a steady-run off within about ten seconds (Ecodan p90 10 s, LG
p90 10 s over 58 offs) and a dwell would only run the motor toward keep
and back. With hp-boss off a missing reading no longer blinds the loop:
it rests at keep as before. A strategy move to an endpoint the valve
already stands on sends no relay command. The rest at send of
`basic-sieg` change 6 is not built: the maple journal shows the primary
pump running through every off since the 2026-11-13 pump setting, with
a 30 s stop at the call opening, so the keep rest stays.

## 2026-11-16 — A timestep scada loads its stored contract at the first step; every scada contract time is pinned (`1a704150`, jm/price-stages, OPS-684)

**Why:** an independent line-by-line read of the plant-clock commit
found one regression under the coordinator's clock: `start_tasks` loaded
the stored contract before the first `sim.timestep` arrived, the clock
raised because it had no time yet, and `load_heartbeat`'s catch-all
logged that as a load error and dropped a live contract on every
simulated boot. A scada on a `TimestepClock` now loads the contract at
the first step (`TimestepClock.first_step`, `Scada.load_at_first_step`);
a box on the wall clock loads at start as before. The load reads its
clock outside the try, so a clock fault fails the load instead of
passing as a bad file. The read also found four differences of the
plant-clock commit with no pinning test: the completion guard, the
amend, re-ack and terminate stamps, the rejection stamp, and the grace
check with the two end-of-contract waits. `test_contract_handler_clock.py`
pins the handler's; the new `test_contract_timing_clock.py` runs a
scada in process on a `ManualClock` for the waits, the grace check and
the rejection, and on a `TimestepClock` for the deferred load. The
resume path's four-second settle and the blind bound stay on the wall:
they bound IO, not plant time.

## 2026-11-16 — moving to the plant clock (`bab8a082`, jm/price-stages, OPS-684)

**Why:** the LTN reads plant time from the app's one clock, but the
scada's side of the contract read the wall: expiry, the completion
guard, the heartbeat stamps, the energy integration, the grace check
and the end-of-contract waits. On a coordinator's clock the pair
disagreed about which slot was live, so the price-stage scenarios could
not run in simulated time. `ContractHandler` now takes the app's clock
at construction and every contract time goes through it; in `scada.py`
the grace check and the two waits in `handle_contract_timing` run on it
too. On a box the clock is `WallClock`, whose `now()` is `time.time()`,
so deployed behaviour is unchanged. Report and snapshot cadence and the
non-contract stamps (`layout.lite`, operating status, control
capabilities) stay on the wall. `tests/actors/test_contract_handler_clock.py`
pins expiry, the stamps and the energy accrual on a `ManualClock`.

## 2026-11-16 — The LTN reconciles a desired offer against the contract the scada holds (`d5b9f356`, jm/price-stages, OPS-684)

**Why:** the LTN's contract path was a chain of request and reply steps,
each incoming message doing the next thing, and the flag-based rule for
the maker's two price stages broke under every out-of-order arrival: a
Final before the ack, a lost completion reply, a restart between the
stages. The LTN now keeps two persisted records for the slot, the
desired offer (`actors/ltn/desired_offer.py`: the Wh it wants the
contract to say, the stage, the Provisional reading, the one amendment
sent) and the scada's last heartbeat, and one reconcile step on every
price, scada heartbeat and tick sends the one message the difference
calls for: completion of an expired held contract and the slot's Created
in the same step, Amended once when the acked body differs from the
desired offer, the Provisional promoted to Final at the terms' deadline
on the plant clock. The handler reads one injected clock. Reading the
scada for the resend case found that a contract after the first of a
wake was never acked: the ally suits up once per wake and goes dormant
only at an auto-state change, so no SuitUp came and the scada's Created
handling matched no branch. The scada now acks a Created at once when
the ally is awake, a resent Created with a fresh heartbeat at the held
status, and an amendment it does not take with a fresh heartbeat at the
body held, so the two records converge. The LTN's fuel-substitution
settings and rule are gone with the oil field. `hp_is_off` starts off in
the Ltn as in the handler, the ReduceOnly-safe guess. A Provisional more
than 10 s after the hour makes no contract and says so in a glitch, as
heartbeat axiom 1 stamps a Created within 10 s of the slot start.
`tests/actors/test_ltn_offer_rule.py` pins each difference of the
design's list; `test_contract_amendment.py` the scada's re-acks.

## 2026-11-16 — The scada speaks the contract with its dispatch terms, the heartbeat with Amended (`978119d1`, jm/price-stages, OPS-684, OPS-686)

**Why:** the MarketMaker states a slot's price twice, a Provisional at
the top of the hour and a Final when ISO-NE posts the slot's first
interval, and the hour's contract is an instance of a standing agreement
the LTN may amend once at the Final. The snapshot is pinned to
`latest.price` 002, `price.stage` 000, `slow.dispatch.contract` 001,
`slow.contract.heartbeat` 003, the status enum 001 and the
`dispatch.terms.first.isone.hack` constant; the twins follow, the
constant's twin among them, and the heartbeat's axiom 2 refusals name
their clause. The contract states electrical power only: `OilBoilerOn`
is gone from the word (sema `24a20d4`), from the twin, from the LTN's
offer and from the allies' reading of a contract, with the LTN's
fuel-substitution settings and rule, which were off on every LTN; the
allies' non-electric backup state stays, with nothing that enters it
from a contract. The named-types tests cover the unknown-stage default,
the missing stage, the missing terms, an amendment from the wrong party
and one without a cause. The scada takes one amendment of the contract
it holds under the terms the contract names. The LTN half is interim: it
acts on each stage through flags set in message order, and the next
cluster replaces it with a reconciler of a desired offer against the
contract the scada holds, since an independent read found the flags
wrong under every out-of-order arrival.

## 2026-11-14 — The LTN reads latest.price 001 (`7e8e52f4`, squash of jm/latest-price-001, PR #624, OPS-666)

**Why:** the MarketMaker publishes `latest.price` 001 (maker `db25c3f`),
the price in its parts with the tariff it was computed under, and the
LTN's 000 twin refused a 001 body on its `Version` literal. The protocol
snapshot seeds `latest.price` 001; the gwsproto twin follows with its
three axioms (parts sum to the price, named parts distinct, `TariffAlias`
present exactly with a `Delivery` part) and the `price.component` and
`price.component.name` twins it depends on. The LTN clears against
`PriceX1000` as it did against `PriceTimes1000`; the parts are decoded
and kept, not yet read. The LTN houses roll before the maker deploys.

## 2026-11-14 — layout.lite 014: the scada states its tariff (`95f32696`, squash of jm/layout-lite-tariff, PR #623, OPS-666)

**Why:** the dashboard shades a house's on-peak hours from the tariff the
house is billed on, and the only source that knows it is the running
scada's operational params. `layout_lite` now fills the published
`layout.lite` 014's `Tariff` from `self.ops.Tariff`; the protocol
snapshot moves from 013 to 014 and the gwsproto twin follows. The four
`layout.lite` axioms that the coverage allowlist had excused get their
rejecting tests, so the allowlist shrinks by four. The browser already
reads a 014 row's `Tariff` and falls back to the fleet's one tariff for
older rows; that fallback retires when every house runs 014.

## 2026-11-14 — The Ltn reads gw.price.forecast and asks the FLO with flo.params 002 (`bd249306`, squash of jm/price-forecast-word, PR #622, OPS-666)

**Why:** the LTN decodes `gw.price.forecast` from the price service's
route through its snapshot, keeps the word's bytes in its data dir as
the copy it reads when the service is unreachable, and builds
`flo.params` 002 (one `PriceUsdMwhList`, a `PriceForecastId`) from the
forecast's slots starting at the request's own; a forecast without that
slot refuses the request. The `flo.previous.run` word (#620) takes its
`NextSlotPriceX1000` from that one list. The protocol snapshot is regenerated with the price
words now published (sema `bba18bc`); it keeps `--allow-staged` because
the scada's hardware vocabulary is still staging.

## 2026-11-14 — The LTN starts with no previous run when `previous_run.json` cannot be read (`df2962b9`, squash of jm/stale-previous-run, PR #621, OPS-665)

**Why.** `load_previous_run` validated whatever file it found and raised
in the LTN's constructor, so an LTN rolled onto a new shape of
`flo.previous.run` with a file from the old shape crashed on every start
until a person deleted the file; beech and oak needed that hand step at
the 2026-11-14 roll. The loader now logs a warning naming the file and
returns nothing, so the LTN starts without a previous run and writes a
fresh file at its next clearing. A test writes a stale-shape file and a
non-JSON file and pins both outcomes.

## 2026-11-14 — flo.recommendation 001 with store state and penalties; the LTN keeps its cleared run as flo.previous.run (`ab3442ac`, squash of jm/flo-plot-words, PR #620, OPS-665)

**Why.** The FLO-plot words are published on sema `dev`:
`flo.tank.store.path` 000 and `flo.path.penalties.bruce` 000 state the
store's `EmptyStoreWh` and `FullStoreWh` on each path's `StoreWhList`
reference and the path's terminal and total cost, and
`flo.recommendation` 001 lists them beside each path. The scada's
snapshot is regenerated at those words from sema `dev` at `b5064f9`, the
hand-written twins follow, and the LTN decodes the FLO's answer at 001.
When the LTN clears a run it keeps it as `flo.previous.run` 000, the
word behind its stability penalty on the next request, and publishes it
so the journal has the run the penalty was judged against.

The branch merged main before the squash: the house-parameter work
(`03ff59bb`) and this one both touch `ltn.py`, and the merge keeps the
`FloPreviousRun` type beside main's `last_four_dist_kwh` and
`last_four_oat_f` lists. The rollout order is publisher first: the flo
box runs gridworks-flo at 001 before a house rolls to this main.

## 2026-11-14 — FLO uses new house parameters (`03ff59bb`, squash of td/new-house-params, PR #609)

The squash of PR #609 onto `main`, authored by Thomas. The branch's own
entries below (`16b6e5d4` and the earlier td/new-house-params commits)
hold the why; this entry records the merge.

**What the line now runs.** `heating.curve` 000 with the baseline
coefficients renamed `Baseline*`, seven regression coefficients,
`RhoTimes100`, `DdRoomTempF` and `MassFlowKgH`; the LTN's FLO request
builds its load and RSWT forecasts from them (`actors/ltn/flo_request.py`),
and local control reads only the baseline half through `Ha1Params`, so a
house whose regression is the fleet placeholder behaves as before under
local control. `last-hour-dist-energy` is a derived channel on every
house0 layout. The matching tlayouts merge is PR #5 (`6c315f5`). Rolled to
main the same day: beech, oak, fir. The drift check
(`wiki/tools/check-drift.sh` "Unfit load model") flags a house that
dispatches on the placeholder regression.

## 2026-11-14 — Test: dist temps read on scada2 reach the rolling dist energy; flo_request notes (`16b6e5d4`, td/new-house-params, PR #609, OPS-665)

One commit for the whole step: the snapshot regen, the twin, the enum, the
two tests and the notes.

**Why.** The sema side of the house parameters (sema PR #37) gave
`heating.curve` 000 two anchor axioms and made `RhoTimes100` positive, so
the scada snapshot is regenerated from `dev` at `3f98f67` and the
hand-written twin follows: `PositiveInt` for rho, `check_axiom_1` and
`check_axiom_2`, and a rejecting test for each. The regen also brings
`gw.market.product.name` 001 (`rt60gate1`), so the gwsproto enum twin
moves to 001.

The branch's own fix (`57cec45d`) gets the test it lacked. A capturer the
primary scada runs posts its readings to the derived generator itself,
but one on scada2 cannot, and at the installed houses `dist-swt` and
`dist-rwt` are read on scada2, so the rolling distribution energy stayed
at zero (oak, all day). The primary now posts the synced readings scada2
forwards it on to the generator when they feed a derived channel.
`tests/actors/test_dist_energy_from_scada2.py` re-parents the two sensors
under scada2 on the orange pair, feeds flow from the power meter, and
reads about 13 kWh after an hour on a manual clock; it fails with the
forwarding off. A second test holds that a capturer the primary runs is
not posted twice.

The three `TODO`s in `flo_request.py` become notes on what is: solar is
zero until the weather forecast word has a solar field; the radiator
exponent and minimum RSWT are module constants.

## 2026-11-13 — The Ltn reads gw.price.forecast and asks the FLO with flo.params 002 (`a9f6ba88`, jm/price-forecast-word, OPS-666)

**Why.** The price service's route now serves `gw.price.forecast`: one
price per slot with a `PriceUnit`, a stable `ForecastUid` and the
market's product. The LTN read the stopgap word off raw JSON
(`LmpList`, `DistList`) and kept a CSV as its fallback, so it breaks
the moment the service deploys. It decodes the word through its
protocol twin instead, keeps the decoded word on disk as the fallback,
and writes the one price list and `PriceForecastId` into `flo.params`
002, which is what lets the visualizer draw the forecast a house's FLO
used. The protocol snapshot moves to flo.params 002, gw.price.forecast
000 and `gw.market.product.name` 001 (`rt60gate1`), and the gwsproto
twins with it: `FloParams` 002, a `PriceForecast` twin with its two
axioms, the enum's new value. A request whose slot the forecast does not
hold is refused. Also in the commit: the DAC bench path in the end-to-end
sim test's comment points at `experiments/archive/`.

## 2026-11-11 — Jm/roll compare fix (`9992a539`, PR #619)

Merges `jm/roll-compare-fix`: roll_compare compares every field of the params file.

The exclusion in `patch the roll` (`6f0e0eac`) kept
`DispatchHold.ServiceContractBroken` out of the compare so a box's cold
latch would survive a roll. That hides the latch: a roll would pass a box
whose latch is set against a committed file that says the service
contract is whole, and the record and the box would disagree unseen.
The compare now covers every field. A set latch shows as a difference at
the roll, and the person at the prompt decides whether the committed
file goes on; clearing the latch is that person's act, made in tlayouts
and rolled.

## 2026-11-11 — patch the roll (`6f0e0eac`)

`roll_compare.py` ignored the whole `DispatchHold` block, so a change to
`OperatorHold` in the committed tlayouts JSON never reached a box: the
roll reported a match and offered no install. Found when the operator
hold placed on oak at 16:19 on 2026-11-11 (by hand, against the rule
that the committed pair is the only source of a box's params) could not
be lifted by two rolls of the corrected tlayouts main. The exclusion
narrows to `DispatchHold.ServiceContractBroken`, the one field the scada
writes itself, so every other field differs when the box is behind the
record.

## 2026-11-11 — A start clears the off timer, parks on the cusp and opens as the heat pump starts running (`a5bfa62b`, jm/sieg-init-homing, OPS-392)

Every maple start on record reached full send through `Blind`, never
`HpHasLift`: all five starts of 2026-09-22 and the 12:00 ET start of
2026-11-10 went `HpStartingUp -> Blind` within one tick of the outdoor
unit's power crossing 500 W, about four minutes into the start as the
Ecodan's compressor ramps. The cause is the off timer in `StratProtect`:
`hp_turned_off_time` was set when hp-boss reported off and never
cleared, so from the second run on, "drawing power long after an off
command" was true of every ordinary run. The timer came over whole from
the simple control machine of April (`332cdbfc`) through the Sept 25
package move; basic-sieg change 6 names it as defect 1.

Now a report from hp-boss of any state but `HpOff` clears the timer, and
the brain logs the blind reason on the line before `DoneInitializingBlind`
and `BecameBlind`, which the 2026-11-10 log could not say.

With Blind out of the way the start would have waited at just keep until
LWT or EWT passed `MaxEwtF` minus 20, the placeholder in the simple
machine that no house ever reached. The start now parks the valve at
just keep (`t2`, keep complete, where the first second of an open sends
water) when hp-boss prepares to turn on, and opens to full send when the
outdoor unit draws more than an idle heat pump does (`IDLE_POWER_W`, the
same 500 W line the off-settle check uses). A heat pump that never draws
leaves the loop parked: a backup timer was tried and dropped, since it
would open the loop on its own once the open is reckoned less
conservatively. The rest posture stays at the keep stop,
where the valve is homed and provably not sending; holding at `t2`
through an off period was rejected because a timed position drifts
without a stop and an error toward send trickles into the buffer top all
night. `MaxEwtF` leaves the loop. A reckoned open replaces the power line
when the plant model says when the valve should move. Tests: a second
run after a stop, the compressor coming on past the off-settle window,
opens as `HpHasLift` with no blind reason; a start from the keep stop
parks at `t2` and opens on power; a start whose outdoor unit never draws
power stays parked; the heat pump turned off while parked returns the
valve to the keep stop.

## 2026-11-10 — The loop's own atomic names its move, and the fsm.atomic.report twin checks its axioms (`504e32c2`, jm/sieg-init-homing, OPS-619)

Every maple report.event with a valve move the strategy chose was refused
at the JournalKeeper today (16:30Z, 16:45Z, 17:05Z, 17:10Z, 17:25Z,
17:30Z, 18:35Z; oak at 14:15Z), each on Axiom 2 of `fsm.atomic.report`:
the sieg loop's own atomic was an Event report with no event. The journal
lost the five minutes of readings around each move and the alerter raised
NoData on maple at 12:10 ET.

The loop's own atomic now reports the move the strategy chose in the
vocabulary the boss would have used: `move.sieg.valve` with
`MoveToFullKeep` for a run toward keep and `MoveToFullSend` toward send,
taken from the run's direction (`Move.toward`, set when the run starts);
a commanded move reports the command. hp-boss's two-minute
sieg-ready timeout reports `TurnOff`, which is what it does, and
`transition` takes an event always. The twin's two axiom stubs are
implemented to match the snapshot's generated bodies, so the scada
refuses to build such a report itself. Tests: the sieg test that pinned
the empty event asserts the direction, a named-types test file for the
twin against the sema oracle, and an hp-boss test for the timeout path.

## 2026-11-10 — cleaning up the StratProtect strategy for the sieg loop (`e0b3a465`, jm/sieg-init-homing)

Maple ran twelve days at full send (the Sept 25 test gen change to
HoldFullSend reached the box on the Oct 29 roll), and the buffer
destratified every heat pump off period because the Mitsubishi's primary
pump never stops. Rolling StratProtect back exposed two defects in the
loop's first minute, reconstructed from the box log of the 11:25 ET
restart.

The valve model booted assuming FullyKeep at keep_seconds 94 with nothing
to make it true, and the brain's first decision was Blind (no temperatures
in the first second), so the valve ran toward send and only then, on the
first tick, back toward keep. That keep run was sized from keep_seconds
before the send run settled, 10 s instead of 40, leaving the valve in
SteadyBlend. On a box whose valve really was at send this ends 10 s from
the send stop, before keep onset, with the heat pump off: the Nov 9
destratification on every boot. Today it did no harm because the valve
had been put at keep under admin that morning.

Now `move_to_full_send`, `move_to_full_keep` and `move_to_just_keep` are
positions, and the run length is computed after the run in flight has
settled from the clock. The brain leaves Initializing only once hp-boss
has reported (the default HpOn at construction is gone), HpOff wins over
Blind since Blind protects a running heat pump and there is none, and
until the valve is homed every automatic move is one full run to the stop
the state wants: keep with the heat pump off, send when it is running
unseen. The valve owns `homed`, which means keep_seconds can be trusted:
False at boot, True from the end of the first run whose measured motor
time in one direction is at least the full range plus the overshoot, since
that reaches the stop from any starting position, and True from then on.
So a state change during the homing run starts another full run, a
commanded full run homes the valve too, and a nacked run does not. The existing
settle test passed by an artifact: a 70 s clock step measured a 10 s run
as 70 and clamped to the stop; the new tests advance a second at a time.

## 2026-11-09 — Drop the PyPI board package: Blinka provides the board module (`da268051`, main, PR 617)

The `board` name on PyPI is an unrelated package; Adafruit Blinka
provides the `board` module the pico and I2C drivers import. The
dependency comes out of `pyproject.toml` and `uv.lock` so a fresh uv
venv resolves the right module.

## 2026-11-09 — Drop the FLO-era dev packages: pandas, openpyxl, matplotlib, pika (`8ad6d059`, PR #614)

The four were in the dev set only for the in-process FLO. With the FLO a
service (#605, #615) nothing imports them, so they and their transitive
dependencies leave the lock. `scripts/plot_ram.py` imports matplotlib only
when run and now says to run it with `uv run --with matplotlib`.

## 2026-11-09 — The scada is a uv project: pyproject dependencies, uv.lock, .venv (`303c675a`, PR #614)

The pip-tools requirement files compiled per environment had drifted
apart: the Pi's `drivers.txt` and the laptop's `dev.txt` pinned different
versions of 25 shared packages (pyModbusTCP 0.2 vs 0.3), and the Pi's
platform-marker dependencies (sysv-ipc) were never pinned because the
files were compiled off the Pi. One universal `uv.lock` now gives every
environment the same versions, matching the gridworks-terminalasset layout
(dependencies in `pyproject.toml`, a `dev` group, `uv sync --locked` in CI).
`ci.sh` runs through uv: `uv sync --locked`, `ruff check`, pytest. mypy
stays out of the gate until the transitions triggers are declared.

Pi choices. The lock was seeded from `drivers.txt`, so the Pi keeps the
versions it runs, with two exceptions: multidict (6.0.4 to 6.5.1) and
frozenlist (1.4.0 to 1.7.0), which had no Python 3.12 wheels at all and
need a C toolchain to build. `required-environments` holds the lock to
aarch64 Linux. The Pi-only hardware packages are the `drivers` group;
`tools/mkenv-pi.sh` syncs `--no-dev --group drivers`, so gridworks-admin
and the test tools stay off the box. The units call `.venv/bin/python`
directly, so the Pi needs uv only to build the venv. The venv moves from
`gw_spaceheat/venv` to `.venv`, so a box rolled back to a pip line still
has its old venv. `roll.sh` compares `uv.lock` beside the requirements
files that pip lines still carry.

## 2026-11-09 — flo.recommendation 001 with store state and penalties; the LTN keeps its cleared run as flo.previous.run (`e8c29f33`, jm/flo-plot-words, OPS-665)

Seed pins `flo.recommendation` 001 and `flo.previous.run` 000; the
snapshot at sema `58a55b4` (the published flo plot words) brings
`flo.tank.store.path` and `flo.path.penalties.bruce` through the closure.
The scada's seed still reaches other staging words (layout and contract
vocabulary), so its staging index stays. The twins follow: three new
hand-written twins with their axiom tests, and `FloRecommendation` at 001
with the two optional annotation lists and axioms 6 and 7.
`FloTankStorePath` has `EmptyStoreWh` and `FullStoreWh` with
`check_axiom_3` (EmptyBelowFull); `FloPathPenaltiesBruce` has
`TerminalCostEmptyStoreUsd` and `PathCostUsd` with `check_axiom_2`
(TerminalCostBound). The scada passes a recommendation through and reads
none of these fields, but its codec decodes the word; without this a 001
recommendation from the FLO service fails to decode at the MQTT LTN.

The scada's LTN mirrors `gridworks-ltn`: the cleared run is one
`flo.previous.run` (the path, the cleared pair and its index, the units,
the next slot's forecast price times 1000) saved to `previous_run.json`
as its word and sent to the scada in place of the bare path; the request
builder divides the price back to USD per MWh. The scada's match arm
passes the word through like the path it replaces, so the broker journals
it. `ci.sh` green.

## 2026-11-09 — Clear behaviour-preserving ruff findings (`d5a25248`, main, PR 613, from PR 608)

Twenty-seven files, no behaviour change: unused imports, empty
f-strings, two `not in` checks, the `ScadaBoardComponent` re-export in
`__all__`, `type(warning) is` for the eGauge disconnect check. The LTN
imports move above the optional `bruce` import (a missing package still
sets `recommend_bytes` to `None`), and the BTU multichannel snapshot is
parsed once, with a failure response returned without parsing when the
body is missing. Clears the way for `ci.sh` to run ruff check as a gate.

## 2026-11-08 — vscode settings: no bruce analysis path (`0fe5d8c9`, main, PR 612, OPS-514)

The tracked `.vscode/settings.json` listed `../optimal-flexibility/src`
among the editor's analysis paths, the last reference to the bruce
sibling in the repo after PR 611. Gone; the paths are the scada source
and the two packages.

## 2026-11-08 — with flo as a service, no more bruce in the scada/ltn roll.sh (`7d87cfae`, main, PR 611, OPS-514)

The FLO answers over the broker from `hw1.flo` since PR 605, and
`tools/mkenv.sh` on main no longer installs `optimal-flexibility`
editable, but `roll.sh` still fast-forwarded (or cloned) the sibling
checkout on the LTN box and refused to restart the unit unless the venv
had bruce editable. On a house with no sibling (fir, maple, spruce) a
roll to main would therefore have moved the pis and then stopped before
the LTN restart. The sibling block and both `bruce:` report lines are
gone; `check` and `to` report the scada and the LTN only.

## 2026-11-07 — LTN uses flo as a service at hw1.flo (`792fa867`, main, PR 605, OPS-514)

The squash of `jm/flo-over-the-broker` onto main. The why is in the
branch's entries below, from "roll.sh: oak rolls back to legacy like the
other House0 houses" (2026-11-06) up to "The LTN reads one clock": the
FLO as a broker service answering `flo.params` with `flo.recommendation`
or `flo.refusal`, the scada announcing its posture when the LTN link
activates, the review follow-ups. Oak ran the branch tip through the
09:00 slot on 2026-11-07 before the merge: ask, bid, latest price,
contract, no glitches. The runtime requirements did not change on the
branch, so no venv rebuild on a roll.

## 2026-11-06 — The LTN reads one clock (`05863872`, jm/flo-over-the-broker, PR 605, OPS-514)

Review of PR #605 asked why the LTN mixed `plant_clock.now()` with
`time.time()`. A transition artifact: the FLO request moved to the plant
clock and the rest did not. Now every read is the plant clock, so a
simulated run under a timestep clock sees one time everywhere. The two
logic sites became functions that take `now_s`, so they are tested with a
number: `market.slot_is_current` (the bid-hour check in
`latest_contract_is_live`) and `ltn.price_forecast_from` (the saved
price-CSV crop and 48-hour extension, kept until the price forecast
arrives as a word). The glitch and report `CreatedMs` stamps read
`plant_clock.now_ms()`. The stubbed `Ltn` in `test_ltn_flo_exchange.py`
gains a wall plant clock beside its other stubbed properties. Tests:
`test_market.py` (a slot is current for its own hour),
`test_ltn_price_forecast.py` (drop begun hours, repeat the last hour,
refuse an all-past file).

## 2026-11-06 — The scada and the LTN know their GNode alias, and the storage model typed as it returns (`d3f1c504`, jm/flo-over-the-broker, PR 605, OPS-514)

Two more from the review of PR #605. The LTN app's FLO subscription
derived the FLO alias through a cast of the hardware layout to
`HydronicLayout` for its `ltn_g_node_alias`. The review asked whether
the proactor's `publication_name` would do; it is the same string, but
that is a transport name, and the code is where a developer learns the
architecture: the scada and the LTN are GNodes, the fundamental building
block, and their code should say so. `Scada`, `ScadaApp`, `Ltn` and
`LtnApp` each have a `g_node_alias` property defined as their own alias
in the layout (the layout is the one source of a proactor's identity;
`_get_name` already builds the proactor name from it, so no `.env` copy
and no boot check, unlike gridworks-ltn where gwbase needs the alias
before the layout). Every `self.layout.<x>_g_node_alias` read in the two
actors (FromGNodeAlias on glitches and reports, the FLO request's
`g_node_alias`, snapshot and layout.lite fields, log lines) now says
`self.g_node_alias`; the FLO subscription calls
`flo_alias(self.g_node_alias)`, and `LtnApp.hardware_layout` is typed
`HydronicLayout` as `ScadaApp`'s is. `get_three_layer_storage_model`
was annotated as returning `int` middle and bottom temperatures, but the
BufferOnly path rounds to one decimal and the tank paths return whatever
`round` gives: `StoreState` takes floats, and the annotation now says so.

## 2026-11-06 — The LTN logs service mode race instead of glitching (`a3bac74f`, jm/flo-over-the-broker, PR 605, OPS-514)

Review of PR #605: `ask_the_flo` re-tests `accepts_dispatch` and
`service_mode` after fetching the forecasts, and the main loop had
already tested them before calling. The re-test stays, because the
scada's posture can change during the two network awaits, but that is a
known, occasional race in a polling actor, not a field event: the
"Summer!!" Warning glitch becomes a log line naming the slot. The
polling shape itself is the subject of a later change in gridworks-ltn.

## 2026-11-06 — The scada announces its posture when the LTN link activates and on send.layout (`d9a798aa`, jm/flo-over-the-broker, OPS-514)

An LTN rebooted at oak on 2026-11-06 and sat idle ("waiting for
gw.house.operating.status from SCADA") until a field at the house
happened to change. The scada sent the status only on change, and its
one unsolicited resend, layout.lite from `recv_activated`, is driven by
the scada's own link state: that state leaves `active` only on a broker
disconnect or an ack timeout, and an LTN restart inside one 60 s ping
period never produces one (oak's scada logged no transition). The LTN's
`send.layout` on boot was reaching the scada, but was answered with the
layout alone.

`Scada.announce_posture` sends the layout.lite and the operating status,
the status whether or not it changed, and is called from `recv_activated`
on the upstream link and in answer to the LTN's `send.layout`; the
admin's `send.layout` still gets the layout alone. `report_operating_status`
keeps its send-on-change rule. Tests: `tests/actors/test_announce_posture.py`
(the posture twice with nothing changed, the LTN's and the admin's
request, the announcement on link activation). `send.layout` stays as
the LTN's boot request: a word of its own for the posture would cost a
published word, a twin and both LTN repos moving together, for a name.

## 2026-11-06 — The LTN hears flo.refusal (`2703d6fb`, jm/flo-over-the-broker, OPS-514)

The FLO answers a request it cannot serve with `flo.refusal` (sema
`cb422c1`), and until now the LTN had no twin for it: the refusal
reached its queue and was dropped as an unknown type, so a slot with
no FLO bid looked the same as a FLO that never answered. Snapshot
regenerated from sema `cb422c1` with `flo.refusal` 000 in the seed
(the snapshot also now shows `slow.contract.rejection` published, as
sema has it). Twins `FloRefusalReason` (default `Unknown`) and
`FloRefusal` in gwsproto; `flo_refusal_topic` beside the
recommendation topic and a second subscription in the LTN app;
`process_flo_refusal` pairs the refusal with the request held by
bidder and slot as the recommendation handler does, copies it to the
scada for the record and sends a Warning glitch naming the reason, and
drops one for another request. The bid is untouched: the LTN bids as
it does when no answer comes. Tests: the twin against the oracle's
example with and without Detail and an unknown reason decoding to the
default; the handler with services stubbed, for the request held, for
another bidder or slot, and with no request; and a live test that
publishes a wrapped refusal on the FLO's topic over mosquitto and
waits for the LTN to hear it.

## 2026-11-06 — heating.curve and gw.operational.params back on 000 (`0bc58f4c`, td/new-house-params, PR 609)

**Why.** The sema side folded the new house parameters into the two
staging words in place, so the seed asks for `["000"]` of each again,
the snapshot is regenerated from Thomas's sema branch, the two twins
return to `Version "000"`, and the four test ops files say 000 at both
levels. No field changes: the twins keep the regression and radiator
fields.

## 2026-11-06 — Tests for the LTN's load history and forecast functions (`825c59d1`, td/new-house-params, PR 609)

**Why.** The regression inputs had no test, which is where the three
history defects lived. `tests/actors/test_ltn_load_history.py` pins
the four-hour window (four slots keep four hours, a fifth drops the
oldest), the outdoor-temperature history filling from the nearest slice
when the forecast starts at the slot, the design-day anchor returning
its own RSWT, and a full history leaving the baseline model. The three
history tests fail on the code before `591aa67e`.

## 2026-11-06 — LTN load history: four real hours, nearest OAT slice, history before the buffer (`591aa67e`, td/new-house-params, PR 609)

**Why.** Three review findings on the LTN's new regression inputs. The
staleness filter dropped an entry at exactly four hours old, so the
"four-hour" means fed to the epsilon and eta coefficients were
three-hour means. The outdoor-temperature history looked for a forecast
slice starting exactly at the finished hour and stayed empty when the
forecast began at the coming hour, which left the regression branch
dead; it now takes the nearest slice. The buffer's available energy was
computed before the histories were updated, so its RSWT ran on the
previous slot's history; the updates now come first.

## 2026-11-06 — Jm/roll: roll.sh check and to, tlayouts paired by branch name (`de6e4849`, main, PR 610)

**Why.** Every house runs `main` or a branch off it; nothing runs
`legacy` or `actual-spruce` any more, and the tlayouts `legacy` branch
and the laptop's `scada-legacy` worktree are gone with them. The script
is down to `check` and `to <branch>`, where `to` is the pushed tip of
the named branch, and every line reads the ops word and needs the deed.
A scada branch now pairs with the tlayouts branch of the same name when
one is pushed, and with tlayouts `main` otherwise, so a branch that
changes the ops word (a new `heating.curve` shape, say) can be tried on
a house without putting a wrong pair on tlayouts `main`; `check` and
`to` say which pair they resolved. The winter-hack enable/disable goes
with `actual-spruce`. The process stays temporary: a UI for updating
layouts and operational params replaces it. `running.md` "Rolling a
house between lines", `environment.md` and `scada-CLAUDE.md` say the
same.

## 2026-11-06 — Adding rolling distribution energy use (hourly) (`f554c8e3`, main, PR 606)

**Why.** The LTN's house load forecast wants the last hours of
distribution energy as a regression input. The derived generator gains
a `rolling-dist-energy` strategy: it integrates dist-flow and the
dist-swt/dist-rwt delta minute by minute and emits the trailing hour in
watt-hours on a periodic derived channel (`last-hour-dist-energy` in
the layouts that declare it; the three House0 test layouts and beech
do). A layout declaring the strategy must name exactly those three
inputs and WattHours, or the generator refuses at boot.

## 2026-11-06 — roll.sh: oak rolls back to legacy like the other House0 houses (`84946112`, jm/flo-over-the-broker, PR 605, OPS-514)

`td/generalized-flo` was oak's roll-back line while its LTN ran the FLO
work from that branch. Oak runs `main` now, so
the script's roll-back rule is the same for every House0 house: `legacy`,
whose tlayouts branch has an oak pair. The `THOMAS_LTN` list and the
branch's tlayouts mapping go with it; `running.md` "Rolling a house
between lines" says the same.

## 2026-11-05 — The LTN bids LTN_BID_LEAD_S seconds before the slot (`008280ec`, jm/flo-over-the-broker, PR 605, OPS-514)

**Why.** The LTN asked the FLO at minute 57 of the hour, a literal in
`actors/ltn/ltn.py`. The time is now `LtnSettings.bid_lead_s` (default
180), counted back from the start of the next market slot, so a dev run
of the flo-as-a-service harness sets the lead short and sees a round
trip in minutes, and the same rule serves a 5-minute market when the
slot shortens. The slot facts the rule needs, an hour long and starting
on the hour, are one hard-coded constant (`MARKET_SLOT_S` in
`actors/ltn/market.py`) with a note that they are the market's facts;
the setting must be less than it, and the actor refuses a lead at or
below its 61 s loop sleep, which could pass between two wakes.
`minute_of_hour` is gone and `seconds_to_slot_start` replaces it; the
tests are `test_ltn_bid_lead.py` and the slot test in
`test_flo_request.py`. Two unused imports in `config.py` dropped. A
cross-cutting design moves the slot facts to the ops word and to what
the MarketMaker posts about its market. The same change is on
`gridworks-ltn`.

## 2026-11-05 — mkenv.sh points at scada-to-uv (`c9e843fc`, pin-python-version, PR 607, OPS-661)

**Why.** The TODO block in `tools/mkenv.sh` from PR 607 was the best
statement anyone had written of what a uv port has to keep working. A
migration plan is not a shell script's to hold.

**What.** The block becomes a two-line pointer to OPS-661, whose
description and design hold the constraints. Pushed onto Olly's PR 607
branch, so the merge takes the pointer rather than the plan.

## 2026-11-04 — LTN uses flo as a service at hw1.flo (`bf0a2219`, jm/flo-over-the-broker, OPS-514)

**Why.** The FLO is a service now (`gridworks-flo`, the GNode
`<universe>.flo`), so the LTN no longer runs bruce in a child process on
its own box. The LTN sends its `flo.params` gw-wrapped on the scada
broker addressed to the flo class, the way its bid goes to the maker,
and the service answers with a `flo.recommendation` wrapped on its own
topic. The LTN keeps the answer that matches the request it holds (the
bidder and the slot) and bids off it. The bruce sibling checkout, its
install in `mkenv.sh`, its roll in `roll.sh` and the BidRunner thread
with its forkserver child all go with the in-process run.

**What.** `actors/ltn/flo_service.py` names the FLO (`<universe>.flo`
from the LTN's own alias), the flo destination token and the reply
topic. `Ltn.send_flo_params` publishes the request to the flo class with
a copy to the scada; `Ltn.process_flo_recommendation` turns a matching
answer into the bid and drops one for another bidder, another slot, no
request held or a request already answered. The codec accepts the FLO's
alias as a source and `LtnApp` subscribes the scada link to the FLO's
topic. Tests: `test_ltn_flo_exchange.py` (the exchange, stubbed) and
`test_ltn_flo_recommendation.py` (the answer over the local broker).


## 2026-11-02 — roll.sh takes BRUCE_LINE for the sibling (`5c861380`, jm/bruce-sibling, OPS-654)

This and the two entries below squashed to main as `871f7e37` (PR #603, 2026-11-03).

**Why.** Oak needs the bruce that speaks `flo.params` 001 before that
change is on upstream main, and a roll always fast-forwards the sibling
to main. Naming the pushed bruce branch for one roll keeps the roll the
only path onto the box; the next plain roll takes the sibling back to
main.

**What.** `roll.sh` reads `BRUCE_LINE` (default `main`): `roll_bruce`
refuses a line the sibling's remote lacks, checks it out and
fast-forwards to its pushed tip; `check` reports the branch the sibling
sits on and how far behind its own origin it is.

## 2026-11-02 — The LTN sends the FLO's recommendation to its scada (`2f3669bf`, jm/bruce-sibling, OPS-654)

**Why.** The LTN already sends each `flo.params` to its scada; sending
the FLO's answer the same way puts both sides of the FLO boundary on the
wire, so the ear sees them and the journal keeps them, with the bruce
commit each recommendation records.

**What.** `ltn.py` publishes each `flo.recommendation` to the scada as
it publishes the request, with a test on a stubbed actor.

## 2026-11-02 — bruce editable from the sibling, flo.params 001 (`b51631ef`, jm/bruce-sibling, OPS-654)

**Why.** The one bruce repo is Thomas's, MIT-licensed, and a box runs it
editable from a sibling checkout that tracks its main, so a bruce update
is a pull and every recommendation records the commit that answered;
the tag on the GridWorks fork retires. `flo.tuning.bruce` 001 states
the store model's `NumLayers`, so the request is `flo.params` 001.

**What.** gwsproto twins at 001 (`FloTuningBruce` gains `NumLayers`,
`FloParams` repoints), seed and snapshot regenerated, the four ops
fixtures state nine layers. `tools/mkenv.sh` installs bruce editable
from `../optimal-flexibility` by default; `no_flo` skips it. `roll.sh`
brings the house's sibling to upstream main before the LTN restarts,
clones it for a house that has none, and refuses a venv that does not
install bruce editable; `check` reports the sibling.

## 2026-11-02 — Logging FLO params (`0f80182b`, main, OPS-654)

**What.** The LTN logs each `flo.params` it sends, as the wire JSON, one
line in `ltn.py`. Reading the request beside the FLO's answer in the LTN
journal while the bruce slots on oak are watched.

## 2026-11-02 — scada reboot accepts its stored contract (`b984b554`, jm/resume-waits-for-fresh, OPS-654)

**Why.** Oak's scada was restarted at 04:04 ET on 2026-11-02 with the
hour's contract in its store. The resume ran 9 s after boot, asked
`dispatch_refusal`, got `ScadaBlind` because the buffer picos had not
posted yet (the buffer went fresh 22 s after boot), and ended the
contract with `TerminatedByScada`. The LTN had reloaded the same
contract and kept heartbeating it; it then sat with no contract until
the next slot. The point of storing the contract is to take it up
again after a restart, and the blindness of the first seconds is not a
refusal.

**What.** `resume_at_first_forecast` awaits `buffer_fresh_once` after
the first forecast, bounded by `Scada.RESUME_BLIND_BOUND_S` (120 s); a
buffer still unread at the bound ends the contract with `ScadaBlind` as
before. Two tests in `tests/actors/test_startup_contract_load.py`: the
field case, with willow's simulated buffer pico held so the scada is
blind past the startup seconds, then released; and the bound, with the
pico held and the bound at 1 s. The reproducer fails on `main` with
"the resumed contract was given up while blind".

## 2026-11-02 — The LTN bids through the bruce FLO (`c7f893b9`, squash of jm/flo-tuning-ops, PR #600, OPS-654)

**Why.** The LTNs run against the new scada code and bid through
Thomas's bruce optimizer, and the seam between the LTN and its FLO is a
boundary contract: one `flo.params` out, one `flo.recommendation`
back, both sema words, nothing of the FLO's held in between. The
branch's own commits each have an entry below (`2057d6cd` through
`213ac3a0`); this entry is the squash as a whole. Thomas's FLO
commits on td/bruce, which the branch was cut from, have none.

**What.** bruce is installed into the venv from the GridWorks fork at
a tag (`tools/mkenv.sh`, `v0.1.0+gw2`); the FLO child calls
`bruce.service.recommend_bytes` and nothing else. The LTN builds its
request from the ops word, the layout's water store, the operating
status and the forecast (`actors/ltn/flo_request.py`), measures the
store at :57, runs the FLO once and bids off the answer; the clearing
rule picks the lowest-priced pair at or above the cleared price and
keeps that pair's path as the next request's `PreviousOptimalPath`.
The slot start is whole hours of UTC seconds. `LtnSettings.ha1_params`,
`.market_maker_alias`, `.monitor_only`, `.create_graph_minute` and
`.seasonal_storage_mode`, `actors/ltn/flo_tuning.py`, the two-event
`BidRunner`, the third FLO call and the `flo.next.hour.plans`,
`MarketTypeName` and `market.maker.ack` twins are gone. The snapshot is
at sema `fe60b58` with the FLO words and axiom 7 on the ops word; the
four `tests/config` pairs gain ops words. First live slot on oak
2026-11-02 02:57 ET, clean on both boxes.

## 2026-11-02 — retiring MarketTypeName, add axiom 7 to ops params (`213ac3a0`, jm/flo-tuning-ops off td/bruce, OPS-392)

**Why.** Two gwsproto twins had no reader: sema froze `market.type.name`
in June 2026, replaced by `gw.market.product.name`, which the ops word
already names, and the scada kept its twin only because the `MarketName`
format read it, whose one user was the `market.maker.ack` twin that
nothing decodes or sends. And sema's `gw.operational.params` 000 gained
axiom 7 (`fe60b58`): bruce on a House0 family excludes
`SiegLoopStrategy` LwtControl, since the bruce FLO models one heat pump
charging one stratified store and a loop targeting its own leaving
temperature is not that plant.

**What.** The `MarketTypeName` and `MarketMakerAck` twins, the
`MarketName` format and the seed's `market.type.name` pin are gone, and
`market.maker.ack` leaves the conformance sweep's no-word list; the
`bid.recommendation` axiom docstring names the market product instead
of the frozen enum. The slot-name check is unchanged: it was already
sema's maker-agnostic pattern. Snapshot regenerated at `fe60b58`,
`check_axiom_7` on the `OperationalParams` twin, a rejecting test on the
orange fixture for clause a and an accepting one for alice on the same
loop.

## 2026-11-02 — The operating status is the LTN's only word on running its FLO (`07ec6e7f`, jm/flo-tuning-ops off td/bruce, OPS-392)

**Why.** `LtnSettings.monitor_only` sat before the hold check in the
LTN's main loop, and `LTN_MONITOR_ONLY=True` was set in the box `.env` of
five of the six LTNs, so five houses skipped their FLO for a reason no
word on the broker or in the layout pair stated. The ops word's
`DispatchHold.OperatorHold`, reported by the scada on
`gw.house.operating.status`, says the same thing with authority.

**What.** The setting and its branch are gone; the main loop idles on
`accepts_dispatch` alone. New test: with the operator's hold on, the main
loop logs idle every tick and never runs the FLO. The five `.env` lines
come out on the next roll (ltn instance-README).

## 2026-11-02 — remove some logs; back to regular time (`715b916d`, jm/flo-tuning-ops off td/bruce, OPS-392)

**Why.** Two lines filled the scada journal with nothing a reader acts
on: the derived generator's "[HeatCall periodic]" line on every
five-minute heat-call emit, one per zone, and the sieg loop's
"sieg-view" strip every tick. The bid minute goes back to :57 after the
oak trial at :27.

**What.** The HeatCall periodic log is gone; the boundary still advances.
The two `log_view()` calls are commented out, so the strip comes back
with two lines for a test-drive; `view()` itself and its tests stay. The
test that every tick writes a view line goes with the calls (the next
commit). `send_bid_minute` is 57.

## 2026-11-02 — async status update when no longer blind (`eb251bcc`, jm/flo-tuning-ops off td/bruce, OPS-392)

**Why.** The first roll of jm/flo-tuning-ops onto oak missed its 01:57
bid. The scada's first operating status, answering the LTN's layout
request six seconds after the restart, said `ScadaBlind` because the
buffer pico had not posted yet; the buffer was fresh 13 seconds later,
but the only path that re-evaluated the status was the report tick,
every 300 s, so the LTN held `AcceptsDispatch` false until 01:59:58 and
skipped the FLO. The dispatch-gate spec already says the derived fact
moves with the sensing.

**What.** The reading path's freshness hook (`note_reading_for_buffer_fresh`,
the one-shot's home) also re-reports the operating status when the
buffer's freshness differs from the last status sent, in either
direction. `test_operating_status_follows_buffer_freshness` boots a
scada with no buffer reading, sees the blind startup status, and asserts
the fresh reading re-reports at once, a second fresh reading sends
nothing, and a stale finding re-reports blind. The bid minute moves to
:27 in the same commit for the live oak trial (then :17); it goes back to
:57 before the squash to main.

## 2026-11-02 — The LTN runs its FLO in one call at the bid minute (`8909bd11`, jm/flo-tuning-ops off td/bruce, OPS-392)

**Why.** The LTN built and solved the graph at `create_graph_minute`,
pickled the trimmed graph, and at :57 updated it with the measured
store and generated the bid. The split existed to spread minutes-long
builds across the hour; on the ltn box a build is 14 s and a bid 11 s.
It cost: the stability gates evaluated against the :05 store and baked
into edge costs; the previous run lost when the minute-0 tick came
before the price; held state going inconsistent for five hours at the
fall-back change; `stop` unable to reach a run blocked in a wait, so
systemd killed the unit; and a copy of bruce's `recommend` loop with
an allow-list of what may change between phases. The contract that
came out of it is the LTN executor's `flo-boundary.md`.

**What.** At the bid minute the LTN measures the store, builds
`flo.params` for the next slot (`next_slot_start_s`, whole hours of
the epoch, so a clock change does not move it) with the previous run
attached, copies the request to the scada, and runs bruce's
`recommend_bytes` in one child (`_flo_worker`); the `BidRunner` turns
the recommendation into the bid and polls its child every second so
`stop` ends it, and `Ltn.stop` calls it. The request stays until the
next slot's replaces it, so the clearing price at :00 finds it.
`_flo_build_worker`, `_recommendation_on`, `_flo_bid_worker`,
`with_store_state`, `sent_bid`, `LtnSettings.create_graph_minute` and
`LtnSettings.seasonal_storage_mode` (read only by a log line; the mode
comes from the operating status) are gone. Tests: the FLO round trip
against bruce in the venv replaces the empty `test_ltn.py`; a stop
during a run (`test_bid_runner.py`); the slot helpers with the
fall-back and spring-forward instants.

## 2026-11-02 — The LTN keeps the cleared path as the next run's previous run (`aa2f200d`, jm/flo-tuning-ops off td/bruce, OPS-392)

**Why.** bruce's recommendation already answers, beside every pair, the
path that pair's first-step edge leads to. The LTN still ran a third
child process against the pickled graph to ask for the plan at the
cleared price, as its own `flo.next.hour.plans` word, and never handed
the answer back as `PreviousOptimalPath`, so on this branch the
stability penalty saw no previous plan.

**What.** The bid child answers the whole `flo.recommendation` (bruce's
`recommend` loop on the graph built at :05, since bruce's own call
builds its graph in the same call). The LTN holds it, and at the
cleared price takes the cleared pair's index (`cleared_pair_index`, the
clearing rule now answering an index) and its path: saved as the
`PreviousRun` in `previous_run.json` beside the layout, handed to the
next request when the path's first step ends at that request's start,
and sent to the scada under the LTN's alias so the broker journals it.
The plans child, its event, the `flo.next.hour.plans` word and twin go;
the scada ignores the LTN's `flo.optimal.path` and `flo.params` instead
of raising on them. `_cleanup_bid_runner` keeps `flo_params`, read at
clearing for the price the request forecast for the slot after.
Tests: the clearing rule on the same breakpoints as an index, the
previous run's slot match and disk round trip. `tools/mkenv.sh` pins
bruce at `v0.1.0+gw2`, the tag with the previous plan aligned from the
path's second step.

## 2026-11-02 — The LTN clears its bid by the FLO's segment rule (`a7bda953`, jm/flo-tuning-ops off td/bruce, OPS-392)

**Why.** The FLO's bid curve partitions the price range: a pair holds
for every price above the next lower pair's price, up to and including
its own, so the pair that applies to a cleared price is the
lowest-priced one at or above it. The LTN read it the other way, as
the highest-priced pair strictly below the cleared price, which is the
quantity of the segment one step down, more energy than the FLO chose
at that price, and certainly wrong on a breakpoint. Nothing had gone
wrong in the field because the deployed bruce sweep emits one pair per
bid; the forked sweep emits real curves, so the rule goes in with it.

**What.** `cleared_quantity_x1000` in `actors/ltn/market.py` is the
rule, a pure function over the bid's `PqPairs`; `ltn.py` calls it where
the loop was and keeps its three log lines. `tests/actors/test_ltn_clearing.py`
sits on each breakpoint of a three-pair curve, above the ceiling, below
the floor, and on the one-pair bid oak sends today.

## 2026-11-01 — The LTN speaks words to its FLO and its market: flo.params, the slot from the ops word, no best-effort publish (`a30145f3`, jm/flo-tuning-ops off td/bruce, OPS-392)

**What:** `actors/ltn/flo_request.py` holds `build_flo_params`, a pure
function from the house's facts to one `flo.params`: the curves,
`HpMaxKwEl`, `HpTurnOnMinutes` and `FloTuning` from the ops word; the
tank facts from the layout's `gw.water.store`; the tanks modeled from
`SeasonalStorageMode`; the heat load and RSWT per hour from the heating
curve (moved here from the actor); `WeatherForecastId` from the forecast's
`ForecastUid`; thermoclines as sensor-layer counts, which is bruce's
layer unit. A forecast with a seasonal-fill series raises
`SeasonalFillForecast` and the LTN skips that hour's run. The FLO child
validates the bytes with bruce's own `FloParams` and maps them through
`bruce.service.params_from_request`, so the LTN no longer spells bruce's
request. `with_store_state` refreshes the measured store at bid time
through the word. Gone: `LtnSettings.ha1_params`, `actors/ltn/flo_tuning.py`,
`TANK_GALLONS`, the `getattr` lookups of the app's clock and weather
source. New `ltn_app_interface.py`: `LtnAppInterface` declares
`settings`, `hardware_layout`, `clock`, `weather_source` and
`operational_params`; `LtnApp` implements it and loads the ops word once;
the LTN dispatches on `isinstance`. `load_operational_params` takes
`ScadaPathsSettings`, which is all it reads, so the `Any` cast goes.
Tests: `tests/actors/test_flo_request.py` (the facts, BufferOnly models
one tank, the horizon is the shortest of asked, cap, forecast and prices,
a seasonal fill is refused, the buffer's energy comes off the first
hours, a previous run is handed on, the measured store revalidates);
the two `ha1_params` settings tests go with the setting.

**Why:** the FLO boundary is one sema word each way. The LTN's request
was bruce's own `HeatPumpWaterTankParams`, built in the actor from a
settings-held `ha1.params`, module constants and a hard-coded tank size,
with no TypeName to publish. The ops word on the LTN box states every
house fact the FLO needs, and the tuning word states the FLO's knobs.
The price bounds stay as two constants until the MarketMaker's product
word states them; `PreviousOptimalPath` is handed on only once the plans
worker produces one (next step), so the stability penalty sees no
previous plan until then.

**Also in this commit, the market facts and the publish path.**
`actors/ltn/market.py` holds `market_slot_name(ops, slot_start_s)` (the
energy slot on the ops word's `MarketMakerAlias` and `MarketProductName`,
validated as a `market.slot.name`) and `latest_price_topic`, moved off
the `Ltn` class; `BidRunner` takes the ops word in place of the settings;
the latest.price source check reads the ops word; `LtnSettings.market_maker_alias`
goes and the LTN's one use of the `MarketTypeName` enum with it (the twin
itself stays: `market.maker.ack` and the slot-name format read it, and
retiring it is a sema wave). `_message_for_scada_publish` is the plain
publish of a `GwsprotoSemaType` with the gw envelope deriving
`MessageType` from the payload; the try/except that swallowed every
failure (commit `e1392b6a`, wrapped after a payload without a TypeName
killed the LTN's main task on oak at 2026-10-31 17:57:54Z) goes, since
every payload on that path is a word now. Tests:
`tests/actors/test_market.py` (the slot and the topic from the willow ops
word), `tests/actors/test_ltn_scada_publish.py` (a payload without a
TypeName is refused when the message is built; a word wraps under its own
TypeName), and the live latest-price test forms its slot and topic from
the ops word.

**And the bruce pin.** `tools/mkenv.sh` installs `bruce-energy` from
`git+https://github.com/thegridelectric/optimal-flexibility` at the tag
`v0.1.0+gw1` by default (`editable_flo` installs the sibling checkout,
`no_flo` skips it): the FLO child calls `bruce.service.params_from_request`,
which exists only from that tag, a box's venv must not depend on which
branch a sibling checkout sits on, and pip records the VCS pin so
`bruce_git_commit()` names the tagged commit in every request. The fork
is public, so the https URL installs unattended.

## 2026-11-01 — new ltn <-> FLO words, also minor weather forecast update (`2057d6cd`, jm/flo-tuning-ops off td/bruce, OPS-392)

**What:** the sema snapshot regenerated at sema `03a949d`; the seed pins
`flo.params` and `flo.recommendation` 000, whose closure brings
`flo.optimal.path`, the two tuning words and `gw.market.product.name`.
New twins `FloParams` (replacing the 001 base class nothing derived
from), `FloRecommendation`, `FloOptimalPath`, `FloTuningAlice` and
`FloTuningBruce`, every axiom a `check_axiom_<n>`, with tests of each
word's example and one rejecting test per axiom clause against the
snapshot oracle; `flo.params` leaves the conformance no-word list.
`OperationalParams` gains the required `FloTuning`, discriminated by
TypeName as `FamilyParams` is, `check_axiom_6` (alice requires
`DispatchHold.OperatorHold`), and the required `MarketMakerAlias` and
`MarketProductName`, the latter the new `MarketProductName` enum twin.
`WaterStore` gains `GallonsPerTank` and `TempSensorsPerTank`. A
`NonEmptyString` property format mirrors `non.empty.string`. The four
ops fixtures under `tests/config` take bruce with the fleet's knob values
and the market facts, and the four layout fixtures 120 gallons and 3
sensors per tank. `gw.weather.forecast` moves from 001 to 002, the
version the forecast box publishes: the twin gains the required `ForecastUid`, the seasonal
fill mints one for the forecast it builds itself, and the moose fixture
is the 002 message. The twins `GwWeatherForecast` and
`GwWeatherForecastSeries` take their local names `WeatherForecast` and
`WeatherForecastSeries`, as the snapshot classes and every other weather
twin already have.

**Why:** the ops word is where the tuning and the market live at rest,
so the scada decodes them at boot: an alice file without the operator
hold fails the boot instead of letting an LTN bid on an empty tuning,
and the LTN forms its slot name and its latest-price topic from the ops
word rather than from a settings default and a constant. The store facts
let the LTN state the modeled store in `flo.params` from the layout
rather than from constants in `ltn.py`. The reply twins are the LTN's
side of the FLO boundary: one request, one reply complete over prices.
The LTN reading these, and the deletion of `flo_tuning.py`,
`TANK_GALLONS` and `LtnSettings.ha1_params`, are the next commit on the
branch.

## 2026-10-31 — Cleaning up after bid (`7328a0f8`, td/bruce)

**What:** when the LTN's bid-runner thread exits, success or failure,
the LTN clears its FLO params and its sent-bid flag along with the
runner.

**Why:** a bid hour left its params and flag set, so the next hour
started from the last hour's state. The cleanup is the one place the
runner's exit is known.

## 2026-10-31 — Hack SCADA MQTT publish so FLO/bid cannot kill LTN (`e1392b6a`, td/bruce)

**What:** the LTN's gw-wrapped copies to the scada over MQTT (the FLO
next-hour plans and the forwarded payloads) go through one best-effort
method that takes the message type off the payload, logs a failed
publish and goes on.

**Why:** a publish that raised stopped the FLO run and the bid with it.
The copy to the scada is a courtesy on the interim path (OPS-387) and
must never cost the bid.

## 2026-10-31 — Add weather service to LTN (`dcbdc1d9`, td/bruce)

**What:** the LTN app builds its own clock and weather source from its
settings (`clock_source`, `weather_source`, the GWWF URL and pull
timeout, with the operational params for the bundle), and the LTN
actor reads the forecast and the clock from whichever app it runs in
rather than asserting a scada app.

**Why:** the LTN runs on its own box and needs the forecast pair to run
FLO there; until now it could only get weather through a scada app's
source.

## 2026-10-30 — patch roll back to legacy (`9abbe159`, main via PR #599 `c1e7ef06`)

**What:** `scripts/roll_compare.py reqs` compares two editable
packages' `pyproject.toml` outside their version line and their pins on
the sibling editable packages (checked once against the two lines'
files and a bumped third-party pin; the check is not kept in the repo);
`roll.sh`'s requirements guard
runs on the laptop's checkout between the box's SHA and the pushed
target and uses it for `packages/*/pyproject.toml`. An installed layout
or ops file is no longer copied to `<stem>.<date>-pre-roll.json`, and a
roll removes the event folder's contents instead of setting them aside
as `event.<date>-pre-roll-to-<branch>/`; both kinds of copy an earlier
roll left are removed.

**Why:** `back` to `legacy` stopped at the requirements guard on every
house: gwsproto 1.3.0 and admin 1.3.1 on `main` against 1.2.3 and
1.2.5 on `legacy`, a release bump that changes nothing a venv of
editable installs resolves. The set-aside events and layout copies had
become the fleet drift report's standing item (three to four folders a
house) and no one reads them: the committed tlayouts JSON is the record
of a line's pair and the journal has every acked event.

## 2026-10-29 — BufferOnly usable energy is one tank of water (`485fb1fe`, main via PR #598 `6106170b`)

**What:** `compute_usable_energy_wh` sizes each layer from the vessels
the storage mode discharges: the store tanks in AllTanks, the buffer
alone in BufferOnly. A test on a two-tank house asserts the buffer-only
estimate is half the all-tanks one.

**Why:** the layer mass was `GALLONS_PER_TANK × store tanks ÷ layers`
whatever the mode, so a three-tank house in BufferOnly counted its
buffer as 360 gallons and usable energy ran about three times high
(fir read 41 kWh from a 128 F buffer top on 2026-10-29). The same
formula sat in the legacy line. Required energy and the LTN's FLO
params already counted one tank in BufferOnly.

## 2026-10-29 — gridworks-admin 1.3.1 pins gridworks-scada-protocol>=1.3.0 (`a9343909`, merged to main in `78a06838`)

**What:** `packages/gridworks-admin` requires `gridworks-scada-protocol>=1.3.0`,
moves to 1.3.1 and refreshes its lock (which had recorded gwsproto 1.2.1).

**Why:** the second half of the gwa fix: admin 1.3.0 resolved the March
gwsproto 1.2.3 from PyPI and died on `gwsproto.names`. With gwsproto
1.3.0 published, the pin makes the dependency honest so
`uv tool upgrade gridworks-admin` resolves a gwsproto that has what
admin imports.

## 2026-10-29 — Bump gridworks-scada-protocol to 1.3.0 (`7ad7cf60`, merged to main in `b9a460c9`)

**What:** `packages/gridworks-scada-protocol` version 1.2.3 → 1.3.0
(pyproject and its lock). Follow-up commit: `packages/gridworks-admin`
pins `gridworks-scada-protocol>=1.3.0`, moves to 1.3.1 and refreshes
its lock.

**Why:** `uv tool upgrade gridworks-admin` fails at import
(`No module named 'gwsproto.names'`). Admin 1.3.0 merged and published
today against the repo's gwsproto, but CI publishes gwsproto only
when its version changes, and the version stayed 1.2.3 since the
March release while the package gained `names`, many enums and the
hydronic layout. The PyPI resolve pulls the March 1.2.3, which admin
cannot import. The bump ships the current vocabulary; the admin pin
then makes the dependency honest.

## 2026-10-29 — Admin's TurnOn to hp-boss hands the secondary pump back (`d8c8f3a1`, OPS-613)

**What:** `admin_returns` beside `admin_takes` in `scada.py`: a TurnOn
addressed to hp-boss while admin has a taken relay moves every taken
relay back under hp-boss, publishes the tree, sends hp-boss `WakeUp`
and then forwards the TurnOn. hp-boss's Busy refusal stays as the
guard; its test now reaches it directly, and a new test covers the
hand-back and the start.

**Why:** found on elm the same evening: with the pump taken, the
panel's TurnOn was refused Busy whatever the pump was doing, and the
only way to the heat pump was release and re-take. The operator's
TurnOn says they want hp-boss driving the pump, so the scada does
that for them.

## 2026-10-29 — admin can indepedently control secondary pump (`c7b3ae8f`, merged to main in `0a59e6ca`, OPS-613)

**What:** the scada snapshot moves to `gw.command.interface` 001 and
`scada.control.capabilities` 003 and the gwsproto twins follow
(`AdminMayTake`, axiom 4 clause c). The layout names the relays admin
may take (`admin_may_take`: the secondary pump, and the hack relay on
`gw.house0.no.sieg`); the capabilities cover lists them with a flagged
interface while owned; `process_admin_dispatch` moves such a relay to
`admin.<name>` on the first event when hp-boss last reported `HpOff`
and nacks Busy otherwise; hp-boss nacks `TurnOn` and commands the pump
nothing while the pump is not under it, and re-enforces from hp-watch
on the `WakeUp` the scada sends at admin's exit. gwadmin 1.3.0: the
pump row offers the relay pair with no row-logic change. Tests in
`test_hp_boss.py`, the panel row file, the named-types twins and the
live chain in `test_hp_watch_live.py`.

**Why:** the pump followed hp-watch in every top state, so the
circulator alone with the heat pump off was unreachable from the panel
and a secondary-loop field session had to stop the scada. The move
keeps the call relay and its turn-on strategy under hp-boss, which is
the only thing that can refuse a TurnOn while the circulator is away.

## 2026-10-29 — add new gw.circulator word to the layout (`ab44b5c2`, jm/circulators, OPS-628)

The layout now declares its pumps instead of a consumer inferring them
from node names. gwsproto mirrors sema's `gw.circulator.role` enum
(`CirculatorRole`) and `gw.circulator` type (`Circulator`, axiom
`InputDeclared`), `Hydronic` gains the required `Circulators` list and
axiom 5 `CirculatorDistinctness`, and the three layout twins get
`CirculatorRunningChannels` through one shared helper
(`type_helpers/circulator_axioms.py`): every circulator's running channel
is a `circulator-running` DerivedChannel from `derived-generator` reading
the declared power channel, else the CT channel. On `House0NoSiegLayout`
it replaces axiom 38's secondary-pump special case; `House0Layout` gets
axiom 39 and `NolanLayout` axiom 36. `HydronicSpaceheatChannelNames`
names the four `<pump>-running` channels. The sema snapshot is regenerated
with the two new words pinned, the four test layout pairs are regenerated
from tlayouts with their circulator lists and running channels, and the
power-meter test now expects the pump power channels among the meter's
derived inputs. `ThresholdW` stays a parameter the running channel reads
until the operational params carry the threshold.

## 2026-10-28 — The pump doctors zero their 0-10 V output from the command node. Used Claude Fable 5.1 (`9dc764b8`, jm/pump-doctor-dispatch, OPS-628)

Why the doctors stopped working: `06dcfc3a` (2026-09-13) deleted the
scada's analog-dispatch rebuild as uncalled, and the doctors were its one
in-process caller. Their zeroing dispatch, addressed to the scada, fell
to the dispatcher's default case, which raises inside the scada's own
message loop, and the proactor stopped (elm, 2026-10-28 04:15 ET, eight
boots). `f0fa7e3a` addressed the output instead, but with the host's own
node (`lc`) as wire source against a FromHandle of `auto.lc.n`, so the
output dropped it as `bad_sender` and the zeroing step did nothing.

The fix is one host method, `set_010_level(dfr_node, volts_times_ten,
command_node)` on `House0Hydronic` beside `set_010_defaults` (which now
loops over it): it authors the dispatch from the command node and sends
it with the command node as wire source, the form every relay helper
already uses. Both doctors call it; the unused `primary_scada` leaves
the `ProceduralHost` protocol and the test double. The new test
(`test_pump_doctors.py`) delivers the doctor's dispatch through the
scada's router the way the proactor does, and asserts the scada's handler
did not raise, the output took the zero and acked the command node, and
no glitch came from the output; it fails on the raise against the
pre-patch doctors and on `bad_sender` against `f0fa7e3a`. The account of
why the legacy form worked and what the procedures are inside the
command tree is the new executor `procedural-interrupts.md`.

## 2026-10-28 — A tank pico's params post that differs from the answer sends an Info glitch (`13041021` on jm/more-patches, cherry-picked as `00fb7ceb` to jm/circulators, OPS-628)

A pico posts at boot the capture values it runs and is answered with the
layout's; nothing compared the two, so a pico still on an old threshold
was invisible. The tank actor now sends an Info glitch naming each of
CapturePeriodS, Samples, NumSampleAverages and AsyncCaptureDeltaMicroVolts
that the post and the answer disagree on, with both values in the
details. A fresh pico's first post differs by design (the firmware
defaults), which is why the level is Info. The answered values come from
one place, `answered_params`, used by the handler and the check.

## 2026-10-28 — The tank pico's capture delta is authored in temperature and translated at 130 °F (`6ecb3b04`, main via PR #592 `7627d030`, OPS-628)

**Why.** The component words lost `AsyncCaptureDeltaMicroVolts` in sema
(`2c9625b`): how often a pico reports is operational, and a human gets a
tenth of a degree right where a micro-volt count means nothing without
the module's beta. The scada now reads the delta from the ops word's
`tankN-depthM-device` tunings (CelsiusTimes100) and answers a tank pico's
params post with the divider drop across it at 130 °F through the
component's beta, so one authored number means the same thing on every
module. The assembly step refuses a micro-volt tuning that states a
delta, a temperature channel without one, or depths that disagree,
since the pico has one threshold. The snapshot is regenerated,
the two twins and their tests lose the field, the four fixture pairs
author 14 (about 3900 µV at beta 3977, near the 2000 µV the fleet runs)
and no micro-volt delta. tlayouts follows on its own branch.

Also removed: `tests/test_misc/test_roll_ltn.py` and
`tests/test_misc/test_roll_compare.py`, the tests of the temporary
`scripts/roll.sh` and its compare rules. The script stays until the
layout words are published; its tests were a third of the suite's slow
tail (six of the twenty-five slowest tests, about 50 s) for a tool that
is leaving.

## 2026-10-28 — Fix pump doctors (`f0fa7e3a`, main via PR #590, OPS-628)

The dist and store pump doctors sent their AnalogDispatch to the scada
instead of to the 0-10 V node, and the scada raises on a payload it does
not expect, which stopped the proactor. At elm the dist-flow startup
check tripped at 04:15 ET on 2026-10-28 and the scada crashed eight
times in a row until the service was stopped by hand; this commit sends
the dispatch to `dist-010v` and `store-010v`. The dispatch still names
the command node as its FromHandle, which the 0-10 V actor refuses as a
`bad_sender` glitch; that is open.

## 2026-10-27 — gw.house0.no.sieg set up for elm (`e55faa2d`, main via PR #589 `3abba580`, OPS-628)

The `jm/arctic` line squashed to one commit and merged to `main`. The
six entries below, from `4b0f6b95` through `6f8dd3b9`, are its history:
their hashes are the branch's, which no longer exists, and their why
stands for this commit. Elm runs this on `main` from tonight; fir and
oak move to the no.sieg word once elm has heated its buffer from the
Arctic under local control.

## 2026-10-27 — local control on a no-sieg plant: relay init asks the layout (`6f8dd3b9`, jm/arctic, OPS-628)

Elm's first boot on `jm/arctic` (16:11 ET) left local control dead:
House0's relay initialization named the sieg loop's on/off relay in the
set it leaves alone, and a `gw.house0.no.sieg` layout raises when asked
for it, on every ActuatorsReady and SyncedReadings. The scada ran on
with hp-boss sensing the unit, so no heat call could ever come; elm
rolled back to legacy at 16:17. The excluded set is now the two relays
local control switches itself plus every relay in the layout's
`fixed_subtrees`, the same answer the scada and the command tree read,
so no sieg name is in local control. The loader selects the House0
machines for the two House0 words by name, with the fall-through
raising, so a new word fails loudly at boot. Test
`test_no_sieg_buffer_only_initializes_relays` on the hazel pair,
BufferOnly as elm runs: it reproduced the DcError before the fix.
Also in this commit: `oil_boiler` and `oil_boiler_pwr` join the
hydronic spaceheat names. The House0 backup's node and power channel
were spelled as strings in every House0 gen and in the LTN dashboard;
the name now has one home.

## 2026-10-27 — roll.sh: a branch off main is on the main line (`f0bb68bd`, jm/arctic, OPS-628)

A scada branch not in the line table now rolls onto a house with the
tlayouts `main` pair, the ops word and the deed, so a bring-up branch
(elm on `jm/arctic`) is tried on the box by the one roll path instead
of a merge to `main` per field iteration. The tlayouts branch follows
the house's line, and the scada branch name plays no part in choosing
it: a layout change the branch needs goes to tlayouts `main` first. `tl_branch` maps every other
branch to `main` and `reads_ops` follows it; the unreachable "no
tlayouts branch" refusals go. Test
`test_to_a_branch_off_main_reads_the_main_record`.

## 2026-10-27 — hp-boss energizes secondary-pump-hack-relay with the pump on gw.house0.no.sieg (`961b9406`, jm/arctic, OPS-628)

**Why.** At elm the secondary pump's feed still passes through the
contacts of Krida 12, the House0 primary-pump failsafe, which is not
wired out yet; de-energized, it leaves the pump on its heat-pump side and
closing Krida 11 reaches nothing. The no.sieg word now requires
`secondary-pump-hack-relay` under hp-boss (axioms 9a and 32), the
layout class gives it to hp-boss as a third fixed relay on that word
alone, and `enforce_pump` sends it every command the pump relay gets,
each under its own id, forwarding its report as the pump's. Removed in
one change when the relay is wired out.


## 2026-10-27 — roll.sh compares runtime requirements only (`267dc7d8`, jm/roll-runtime-requirements, OPS-628)

**What:** the roll's requirements guard reads `RUNTIME_REQS`
(`requirements/base.txt`, `requirements/drivers.txt`, the packages'
`pyproject.toml`) in place of the whole `requirements/` folder, on the
LTN and on each pi.

**Why:** `legacy` and `main` differ only by pyyaml in `test.in`,
`test.txt` and `dev.txt`, which the sema conformance checker imports and
the scada does not, and that difference stopped elm's roll to `main`
with a venv rebuild on every roll in either direction. A house moves
between lines without touching its venv unless what the box runs
changed.

## 2026-10-27 — no.sieg twin without hp-idu; the Arctic HP_TRAITS row (`d54c6806`, jm/arctic, OPS-628)

**What:** the snapshot takes sema `10faa2b` (`gw.house0.no.sieg` without
`hp-idu`; the Arctic value's monobloc prose). `House0NoSiegLayout`'s
`check_axiom_7`, `_10`, `_11` and `_31` follow, and the axiom 10 and 11
tests mutate hp-odu. The hazel pair in `tests/config/` is regenerated
without its hp-idu node and channel. `HP_TRAITS` gains
`ArcticMAHRW030ZA`: on above 700 W, off below 400 W, call-open lead
120 s; `tests/actors/test_hp_traits.py` checks each row's lines against
the unit's measured standby and first-running samples. `scripts/roll.sh`
knows the no.sieg pair's committed filenames
(`gw.house0.no.sieg.json`, `gw.house0.no.sieg.operational.params.json`).

**Why:** the word stopped naming an indoor unit, so the twin must not
require one. The Arctic lines sit between the measured standby draw at
elm (up to 66 W with the crankcase heater on) and the first running
sample (1131 W); the lead is the Samsung value until the stop lag is
measured.

## 2026-10-27 — gw.house0.no.sieg twin, the hazel sim pair, secondary-pump names shared (`4b0f6b95`, jm/arctic, OPS-628)

**What:** the snapshot takes `gw.house0.no.sieg` 000 and
`gw.house0.no.sieg.family.params` 000 (and, from sema `jm/arctic`, the
Arctic DeviceType and the Nolan word's command classes without
SiegLoop). `House0NoSiegLayout` is the hand-written twin, 39
`check_axiom_<n>` methods; `tests/named_types/test_gw_house0_no_sieg.py`
rejects each on the hazel sim pair (`tests/config/gw.house0.no.sieg.hazel.*`,
generated by tlayouts `hazel_sim_gen.py`). `command_tree_axioms` takes the
command-class set per word (`COMMAND_CLASSES` without SiegLoop for the
Nolan and no.sieg twins, `COMMAND_CLASSES_WITH_SIEG_LOOP` for House0 and
new.command.tree). `secondary_pump_relay` and the secondary BTU names move
to the shared hydronic names classes; `has_secondary_pump` and
`secondary_pump_relay` on the runtime layout read the node, not the
family. The loader pairs the new word with House0FamilyParams; the
runtime layout gains `is_house0_no_sieg`, and the House0 relay accessors
elm has take either House0 word. The derived generator gains the
`circulator-running` strategy (`handle_circulator_running`): one PowerW
input, `Parameters.ThresholdW`, 1 above the threshold and 0 at or below
it, emitted on change and on the period boundary; the runtime layout's
strategy check admits it with the same shape. Tests: the handler on the
hazel pair in `test_derived_generator_house0.py`, and a sim-meter test in
`test_power_meter.py` beside the willow heat-call one. The runtime
layout gains `has_sieg_loop` (a sieg-loop node is in the layout); hp-boss
waits for the loop's ready signal on a turn-on only where the layout has
a loop and the ops strategy is StratProtect. `test_hp_boss.py` runs on
the hazel pair as well, and the hazel fixture has an hp-watch node. `House0NoSiegFamilyParams` is
the twin of `gw.house0.no.sieg.family.params` (KeepBufferFull,
SeasonalStorageMode), admitted by the ops word's FamilyParams and
checked by the conformance sweep. The loader pairs `gw.house0.no.sieg`
with it, and the hazel ops fixture names it, as the tlayouts gen emits
it.

**Why:** elm comes back as the first House0 home with a heat exchanger
and an Arctic heat pump, on a word that stops requiring the sieg surface
(OPS-628 step 1). `is_house0` keeps meaning exactly `gw.house0.layout`
so elm can get its own code later if it needs it; the sieg and
primary-pump accessors stay House0-only. `circulator-running` is the
first of the design's on-or-off derived channels, so the pump's running
state is a layout fact rather than a threshold in actor code (step 3). The sieg-less word
shares House0FamilyParams, whose SiegLoopStrategy hp-boss read as "a
loop protects the start": on hazel a turn-on sat in PreparingToTurnOn
waiting for a sieg loop that does not exist. Whether a plant has a loop
is the layout's fact; the strategy only says how a loop runs.

## 2026-10-26 — patch requirements and gridflo stub for CI (`1615d363`, OPS-392)

**What:** `.github/workflows/ci.yaml` installs Python 3.12 through
`setup-python@v5` in both jobs; `requirements/test.in` declares `pyyaml`
and `test.txt` and `dev.txt` pin it.

**Why:** every CI run on `jm/spruce-unlimbo` since 2026-08-11 failed,
for two reasons in turn. The sema conformance checker
(`gwsproto_sema_conformance.py`) reads the snapshot indexes with
`yaml`, which the laptop venvs had by hand and no requirements file
declared, so 47 test modules failed to import on the runner. Then the
runner's Ubuntu image moved to 26.04, which has no Python 3.11.9 build,
so the install step failed before the tests ran. The boxes' venvs run
3.12, so CI now does too. The branch becomes `main` only with CI green.

## 2026-10-26 — Merge legacy into jm/spruce-unlimbo; roll.sh knows the post-swap lines (`988ebab4`, OPS-392)

**What:** `jm/spruce-unlimbo` takes `origin/legacy` (the old `main` plus
one dev commit) by a merge, every conflict resolved to the branch's
side; `layout_gen/flow.py`, `layout_gen/layout_db.py`,
`tests/test_misc/test_layout_gen.py` and main's
`tests/actors/test_api_tank_module.py` are dropped; `.vscode/settings.json`
takes main's `packages/` paths. `scripts/roll.sh` names the lines after
the swap: `forward` goes to `main`, `back` to `legacy` for a House0
house, `legacy` and `td/generalized-flo` read tlayouts `legacy`, and
`main` is the line that reads the ops word; `tests/test_misc/test_roll_ltn.py`
follows, with a `back` and a `forward` test.

**Why:** the branch becomes `main`. A box moves only by fast-forward
(`checkout main && merge --ff-only origin/main`), so the new `main` has
to contain the old one, which means the merge runs on the branch first.
Each of the eleven commits `main` took since the branch point was read
against the branch and found present in another form or superseded
(present: the AllyGivesUp heartbeat guard `3d83bfdc`, `tank.module.params`
200 `4d5375a7`, the pico-code twins `f83a0b77`, the proactor pin
`55b2dc29`; superseded: the Standby fix `2ed4466a`, the WifiOrEthernet
series `310509a3` `a02a7c4b` `cc360e37`, the `layout_gen` patches
`ce05fcd5` `95ed3027`, the liveness margin `e0768309`); main's new
tank-module test targets names the branch retired, and the branch's
`test_pico_liveness.py` covers the same behavior. The roll script
has to know the new line names before the first roll after the swap.

## 2026-10-25 — minor (`8251eb89`)

Landed under the title "minor": roll.sh stops the restart timer with
the service and starts it after.

**What:** `scripts/roll.sh` stops `<svc>-restart.timer` together with the
scada service before setting the stored events aside, and starts the
timer after the service, the order `gwstop` and `gwstart` use;
`tests/test_misc/test_roll_ltn.py` asserts the commands for one pi and
for a house with a second pi.

**Why:** the timer fires at every quarter hour and would start the
service on its own while the roll still has the event folder half
moved. Stopping only the service left that window open.

## 2026-10-23 — roll.sh includes the second pi with the first (`e127ad63`)

**What:** `scripts/roll.sh` puts a house's second pi (`<house>2`, scada2)
back inside the roll, on the same footing as the first pi: `check` reports
it and fails when it is on another line or SHA than the first pi; `to`
guards it the same way (clean tree, pushed target, unit files under
`service2/`, requirements diff), checks it out, verifies and installs the
committed pair byte for byte in `~/.config/gridworks/scada2/`, and after
the LTN restarts, stops gwspaceheat2, sets its events aside from
`~/.local/share/gridworks/scada2/event/` and starts it. The ta.deed check
stays with the first pi. spruce has one pi. `tests/test_misc/test_roll_ltn.py`
gains the two-pi house (maple).

**Why:** the 013 cutover of oak and maple (2026-10-23, 01:42 and 03:15
windows) journaled dist-swt, hp-lwt and the other ADS temperatures ten
times too large. The first pi ran `jm/spruce-unlimbo` with the jm/spruce
layout, which declares those channels `CelsiusTimes100`, and its
layout.lite v013 said so; the second pi, which reads the ADS board, stayed
on `main` at `a70c10ea` with a layout declaring `WaterTempCTimes1000`, and
sent 56 C as 56041. SyncedReadings name the channel and give the value
with no encoding, so the first pi had nothing to check and reported the
values under its own declaration. The emitter code is right
(`5a30da67`): a producer encodes by its channel's declared telemetry. The
roll that moved the first pi and the LTN alone (`d6a75d6e`, the same
night) is what let the two pis diverge.

## 2026-10-23 — tlayouts: maple's 4 tank picos are PicoWiznetEth2040 (`be8edfb`, OPS-392)

Maple's first boot on the branch (03:12 ET) warned four times that a
tank pico's `PicoBoardVariant` differs from the layout: buffer, tank1,
tank2 and tank3 all posted `PicoWiznetEth2040` and the layout said
`PicoWiznetEth2350`. The picos are the record of what is installed, so
`maple_gen.py` now declares 2040 for the four and the pair is
regenerated; the layout differs in those four lines only.

## 2026-10-23 — pico identiy glitch summary names the posted and the layout board (`50b1b3c7`, OPS-392)

The glitch summary, the line that reaches the log, now names the
posted and the layout board; the journal's Details already did. The
same commit changes `roll.sh back`:

A forward roll keeps the box's file as `<stem>.<date>-pre-roll.json`
before installing the committed pair, so a roll back has it. The roll
back installs that same file again from the tlayouts remote, and the
file it replaces is the committed file of the line rolled forward to, so
after a roll back every pre-roll copy is a file git already has. `back`
now removes the pre-roll copies the forward roll left (on the pi and in
the LTN's folder) and keeps none of its own. The date-only stamp stays.

## 2026-10-23 — roll.sh rolls the pi and the LTN only; the second pi is outside the roll (`d6a75d6e`, OPS-392)

The first roll of a House0 house (oak, 2026-10-23) would have stopped at
the second pi: the roll compared what scada2 senses against the target
line's committed layout, and that compare was written for the main-shaped
file (components keyed to attribute classes). The `gw.house0.layout`
word has no Cacs, so the compare crashed and the roll read the crash as
"what scada2 senses differs" and refused. The decision is to take the
second pi out of the roll altogether: scada2 stays on its own line and
its file is not compared. `roll_compare.py` keeps the layout and ops
modes; the sensed mode and its tests go.

## 2026-10-23 — more tweaking the rollout script (`f4892edd`, OPS-392)

The spruce roll showed the LTN crash-looping on the branch because
its own layout pair, under `~/ltn-<house>/.config/gridworks/ltn/`,
was still the old file; the roll had verified only the pi's. `check`
now reports each checkout's distance behind the pushed tip of its
branch and fails when a box is behind, when the pi's and the LTN's
SHAs differ, or when the LTN's pair differs from the committed JSON;
`to` verifies and on a y installs the LTN's pair before restarting
its unit. `forward` is `to jm/spruce-unlimbo`, the one line a house
rolls forward to. The pair check is one function for pi and LTN.

## 2026-10-23 — roll.sh checks only the unit files a pi installs (`adb443b5`, OPS-392)

The first spruce roll to `jm/spruce-unlimbo` refused before any
checkout: the pi-side unit-file check named `service/*.service`, which
matched the new `gwltn@.service`, the ltn box's unit. The pi installs
three units (`service/install`), and the check now names exactly those.
No test: the roll scripts are a temporary hack until deployment is
redone.

## 2026-10-22 — snapshot takes the five relay state enums; the machine store keys by node (`044b0eef`, OPS-392)

The snapshot is regenerated from sema `4ff5377` (013 and its closure
published), so the conformance
sweep checks the twins of `aquastat.control.state`, `heat.pump.control`,
`primary.pump.control`, `store.flow.relay` and `hp.loop.keep.send`
against the oracle, and the five leave the no-word allowlist in
`test_gwsproto_sema_conformance.py`.

The scada's machine store keys every path by the hosting node, the
handle's last segment. `process_single_machine_state` keyed
`recent_machine_states` by the whole handle, so a command-tree change
inside a report window (admin taking the tree and releasing it) split
one relay's states across two StateList rows, and the LTN, which reads
the last row naming `hp-scada-ops-relay`, could take its heat-pump
belief from the stale one. The enum-conflict check now runs per node on
both paths. Test: `tests/actors/test_machine_state_store_keys.py`.

## 2026-10-22 — layout.lite 13; published (`e38efebe`, OPS-392)

`LayoutLite` matches `layout.lite/013` as finished in sema: the pico
component lists, `TMap`, `I2cRelayComponent`, `KeepBufferFull`,
`Ha1Params` and `TotalStoreTanks` are gone, and `MessageCreatedMs` is
`CreatedMs`. The builder in `actors/scada.py` fills only the layout
facts. The Krida pair leaves gwsproto with its field: the two twins,
the `I2cMultichannelDtRelayComponent` dataclass, their exports, their
two named-types tests and their two seed entries; relays read
`i2c.relay.component.gt`, not the Krida word. The LTN takes
`ha1_params` (the `ha1.params` word as JSON in `LTN_HA1_PARAMS`) and
`keep_buffer_full` from `LtnSettings`, and its store-tank count from
its own hardware layout; `LayoutLiteDc.total_store_tanks` counts the
tank reader nodes in `ShNodes`. Tests: `tests/actors/test_ltn_settings.py`
and the rewritten `tests/named_types/test_layout_lite.py`. Every LTN
box's `.env` needs `LTN_HA1_PARAMS` before it rolls to the branch. The
snapshot is regenerated from sema `67f575c`, and the Krida allowlist
lines leave `test_axiom_coverage.py`.

`StateMachines` is filled: a `GwStateMachine` twin, the `sema.version`
format, axiom 5 on `LayoutLite`, and `actors/state_machines.py`, which
derives the declaration from what selects each machine rather than from
running actors: the actor class of each node (scada, hp-boss, five-v
boss, pico cycler, sieg loop, hp-watch, local control's top machine),
a relay config's `StateType`, the pico roster (one `single.pico.state`
per pico-backed node), and the ops word's selection of the leaf-ally
machine and the local control's normal-node machine (none under
standby), plus `gw1.main.auto.state` on `auto`. `hp.loop.keep.send`
gets its `enum_version`. Tests: `tests/actors/test_state_machines.py`
checks the declaration names each node once and conforms to the
snapshot on willow, orange and nolan in and out of standby, and boots
willow and nolan to check every machine the actors report is declared
with its enum; `test_gw_state_machine.py` and the axiom 5 rejections in
`test_layout_lite.py`. The seed adds the five relay state enums the
declaration names, and `HpLoopKeepSend` gets the `Sema:` docstring the
other twins have.

## 2026-10-22 — total_energy docstring: dp and lmp only (`11c5659d`, OPS-392)

Mirror of `c510772e` on `td/generalized-flo`. The `PriceForecast.total_energy`
docstring claimed to sum a reg component the sum never included. On
`td/generalized-flo` the reg lists are dead and Thomas removed them too; on
`jm/spruce-unlimbo` they fill `RegPriceForecast` in `flo.params.house0`, so
only the docstring changes here.

## 2026-10-22 — roll.sh moves the LTN with the scada; LTN runs as gwltn@<house> (`a133c702`, OPS-392)

A house's LTN and scada run on exactly the same branch at the same
pushed SHA. The spruce rehearsal moved the pi alone and the
`actual-spruce` LTN never acked a branch Report, so the link flapped for
as long as the pair stood. `scripts/roll.sh` gets an ltn leg: `check`
reports the LTN checkout beside the pis and fails when the two are on
different lines; `to` moves `~/ltn-<house>/gridworks-scada` on the ltn
box under the same guards as a pi's checkout and restarts its unit
before the pi's service. The LTN's REPL-in-tmux start retires: it stood
in for the web page's real-time view, and `service/gwltn@.service` runs
`LtnApp.main` with the dashboard off. Tests:
`tests/test_misc/test_roll_ltn.py`, a stub `ssh` standing in for the
boxes.

## 2026-10-22 — listen to real market maker (`9daaee08`, OPS-615)

The same change as `2647b3d8` below, applied to the spruce-unlimbo
epic branch. One difference: this branch builds the bid's slot name
inside the private `gridflo` package, so the maker alias it bids on is
set there; the in-repo `flo.py` is a stub that raises on construction
and keeps its old constant untouched.

## 2026-10-22 — LTN hears latest.price from Market Maker; fake market maker deleted (`2647b3d8`, OPS-615, on `jm/td-flo-latest-price` off `td/generalized-flo`)

**What:** the LTN's scada link subscribes to the MarketMaker's broadcast
topic, `rjb/<maker-alias>/mm/latest-price`, and the LTN codec decodes
the bare `latest.price` word that arrives there into a message for
`process_latest_price`. The maker's alias is a setting,
`market_maker_alias` (`LTN_MARKET_MAKER_ALIAS`), default
`hw1.isone.me.versant.keene`, and names the slot the LTN bids on. The
`fake_market_maker` task, `send_latest_price`, `get_real_time_price`,
`read_forecasted_price_for_now` and the `P_NODE` constant go. A live
test publishes the word on the topic through mosquitto and waits for the
contract handler to hold it.

**Why:** a cleared price is a market fact and the MarketMaker states it;
the stopgap maker (gridworks-marketmaker) now publishes one
`latest.price` per hour on its mic exchange, and gwbase 0.6.1 bridges
that broadcast to the MQTT side. With the LTN listening, every house
clears the hour against the same published price and the series is
journaled, where the fake maker gave each house its own fetched number
that reached no one else. The alias `hw1.isone.ver.keene` was never
registered; the maker's registered alias replaces it.

## 2026-10-22 — the ScadaParams path taken out (`9b2b4d44`, OPS-392)

**What:** `scada.params` leaves the scada's vocabulary: the gwsproto
twin, its named-types test and the seed line go, the snapshot is
regenerated without it. The scada drops the dispatch case,
`process_scada_params` and `update_env_variable`; the derived generator
drops its re-run trigger; the LTN drops `process_scada_params`,
`send_new_params` and the nine `set_*` setters that fed it.
`airtable_pat` goes from the settings and `.env-template`. A test
shows the scada's decoder rejects a `scada.params` message while a
`send.layout` on the same path decodes.

**Why:** the path rewrote `SCADA_ALPHA` and eight siblings into a
hard-coded box `.env` that nothing reads: `ha1_params` is built from the
ops word's `HeatingCurve`. With it gone, `.env` is connection settings
only, and the LTN's one source of `Ha1Params` is `layout.lite` until the
settings block replaces it.

## 2026-10-22 — roll script - toggling between the spruce-unlimbo branch and the old summer code (`eea7f97c`, OPS-392)

**What:** `scripts/roll.sh <house> check | to <scada-branch> | back`
runs from the laptop: it maps the scada branch to its tlayouts branch,
reads the committed pair from the tlayouts remote, fast-forwards the
first pi's checkout to the pushed SHA, verifies the box's layout byte
for byte and (on `jm/spruce-unlimbo`) the ops file outside its
`DispatchHold` block, installs the committed file only on a y with the
box's kept as a dated pre-roll copy, swaps spruce's winter hack with
the line, sets the stored events aside as
`event.<date>-pre-roll-to-<branch>/`, and restarts the service. It
stops before the checkout when requirements or unit files differ. A
second pi is left alone: its checkout does not move, its service is not
restarted, and its layout is compared on the part scada2 senses (the
`s2` node and its hierarchy, their components and cacs, the channels
those nodes capture), a difference there stopping the roll. Every `ssh`
takes `-n`. `scripts/roll_compare.py` holds the match rules and the
sensed-part projection, with tests.

**Why:** the branch runs under the box service for long stretches now,
and roll-back to `main` (or `actual-spruce`) has to be as trustworthy
as roll-forward. What makes either trustworthy is that the box runs the
layout its line's tlayouts branch has committed, and that only pushed
JSON and pushed SHAs reach a box. A second pi's file is a copy of the
house file from whenever it was last placed, and the primary's side of
it drifts without meaning anything to scada2: byte-for-byte comparison
read maple2, oak2 and fir2 as stale when only oak2 differed in what it
senses. The first live roll (spruce, 2026-10-22) found the last two
rules: driven through a pipe, the inner `ssh` calls swallowed the
answers meant for the install prompts; and the branch scada's first
`report.event` went unacked by the `actual-spruce` LTN, so the link
flapped every five seconds and kept flapping after the roll back, the
old scada resending the same stored event. An event one line wrote is
not the other line's to deliver.

## 2026-10-22 — sieg-loop derived channel strategy is a spaceheat name (`9956250a`, OPS-392)

**What:** `layout_gen/layout_db.py` names the `hp-keep-seconds-x-10`
derived channel's `Strategy` `integrate-relay-motion`; a test builds a
layout with the sieg loop on, writes it and loads it.

**Why:** `DerivedChannelGt.Strategy` is a `SpaceheatName`, and the
string "Integrate relay motion" fails it, so a layout gen with the sieg
loop on could not run on `main` at all. Maple is the only sieg-on house
on `main`, so its gen has been unrunnable since the channel was added
and its deployed layout predates the channel. On a `jm/` branch off
`main`, not on `jm/spruce-unlimbo`: `main` is the roll-back line for the
House0 boxes and its gens have to run.

## 2026-10-22 — improving relay feedback (`aa3b0709`)

A failed I2C actuation checks its expander now and retries soon; the
Nolan iso valve stays open.

Why: in the 2026-10-21 spruce window expander 0x21 reset during the boot
posture, and the scada took a minute to notice and the secondary-pump
relay forty seconds to recover, because the only detector was the bus
actor's 60 s heartbeat and the only retry the 300 s verify pass. The
relay that met the fault told the bus nothing, and the failed readback
dropped its error text, so the moment that could have shown the reset
left no evidence.

- A relay whose `_assert_pin` fails (write error, readback error,
  readback mismatch) sends its bus actor `ExpanderCheckRequested`; the
  bus runs the config-register check for that one expander at once (the
  same confirm re-read as the heartbeat, one check in flight per
  address) and `ExpanderReinitialized` re-asserts every relay on it. A
  reset met by an actuation is now found and repaired inside a second.
- The relay retries a failed command on its own at 2 s and 10 s
  (`RETRY_BACKOFF_S`) before the verify pass owns it; one Critical per
  failing streak as before; a newer command ends the retries.
- The readback-failed branch keeps the bus error text and takes the
  register forensics, as the mismatch branch already did.
- Tests: `tests/actors/test_relay_i2c.py` (requested check, backoff
  retry, superseded retry, readback error and forensics, debounce, the
  garbled-read guard on a requested check).

A relay write spacing for the gw108 rev B board was built and dropped
the same day: the 2026-08-23 relay stress run had already shown that
spacing does not prevent the 0x21 reset.

**The Nolan iso valve stays open.** `NolanBufferOnlyTou` commands
`OpenValve` to `iso-valve-relay` in the boot posture and nothing closes
it. The idle-closed rule (closed with the call open and hp-watch saying
off, "against the convection loop off the buffer top") goes, with
`iso_wanted`, `enforce_iso`, `iso_open`, the machine's hp-watch
subscription and `on_hp_watch_state`, whose only reader it was.
**Why:** the rule was an experiment against the buffer-top convection
loop and did not solve it, and in the 2026-10-21 spruce window it left
the iso closed under admin while the heat pump ran, since local
control stops enforcing in Dormant and hp-boss does not hold the
valve. With the store unused at spruce the iso is open. Tests:
`tests/actors/test_local_control_nolan.py` (boot posture and the wake
re-boot assert `ISO_OPEN`; the follow-the-watch, dormant-state and
subscribe tests are gone with the rule; `test_hp_watch_live.py` no
longer reads the machine's hp-watch state).

## 2026-10-21 — secondary pump reports to HpBoss (`a9acd401`, OPS-392)

One commit, two concerns (logical-unit commits are suspended on
`jm/spruce-unlimbo`).

*HouseOperatingStatus takes CreatedMs.*

**What:** the gwsproto `HouseOperatingStatus` twin's sender-clock field
is `CreatedMs`, matching `gw.house.operating.status` 000 in the
regenerated snapshot (sema `f8a5e50`); the scada's builder, its
changed-field compare and the two tests follow.

**Why:** the snapshot regen for the secondary-pump wave brought the
word's sender-time rename into the oracle, and the conformance sweep
refuses a twin whose shape drifts from it. The journalkeeper reads the
same word from its own snapshot and converges on its next regen.

*The secondary pump belongs to hp-boss.*

**What:** `secondary-pump-relay` is hp-boss's fixed relay. The layout
dc declares its fixed sub-trees (`fixed_subtrees`: hp-boss with the
call relay and, where the plant has one, the secondary pump; sieg-loop
with the loop pair) and both `set_command_tree` rewrites walk that
list. hp-boss subscribes to hp-watch and runs the pump on the watch
alone: on while the unit is sensed running and while the watch does
not know, off while it is sensed off, the call playing no part; each
pump command under its own id, the pump relay's report passed to the scada
as it is. `NolanBufferOnlyTou` keeps the iso valve only, open with the
call closed or the unit not sensed off. The gwsproto Nolan twin's axiom
30 pins the handle; the Nolan test fixture moves the relay under
hp-boss. The sema snapshot regenerated onto `a5f9cdb`; the gwsproto
`DeviceType` twin gains fir's Samsung pair. Tests: the pump and report tests in `test_hp_boss.py`, the iso
test in `test_local_control_nolan.py`, the tree, capabilities and
live-chain tests updated.

**Why:** at spruce on 2026-10-18 the heat pump restarted under admin
with the secondary pump off and ran six minutes into a loop with no
sink, because the pump floated with the tree and only local control
drove it. The pump is the heat pump's whoever holds the tree, and it
runs on the unit's measured power as the original Nolan local control
ran it: we do not trust the primary pump in either direction, so the
call says nothing about whether the secondary pump should run. The
valves stay floating: the admin panel keeps the iso open, its default.
Tests: the pump test in `test_hp_boss.py` and the admin chain in
`test_hp_watch_live.py`.

## 2026-10-21 — The energy estimate does not depend on the dispatch hold (`b49f4e94`, OPS-392)

**Why.** `compute_usable_energy_wh` returned nothing under
`OperatorHold` or `ServiceContractBroken`, so a held house, the one an
operator is watching, published no `usable-energy`. The estimate is a
fact about the plant and the hold is a fact about dispatch. The guard
keeps service mode, buffer freshness and the forecast and drops the two
hold clauses; `executor/dispatch-gate.md` "The answer" says so. Test:
a House0 scada under both holds with hot tanks and a forecast
publishes `usable-energy`.

## 2026-10-21 — A post no actor serves is a Warning glitch (`5a598be2`, OPS-392)

**Why.** Oak's two beta windows on 2026-10-20 never heard its three
flow picos: the oak gen had declared them hall while they are reed, so
the actor registered only the hall routes and the reed posts got a
silent 404. What a pico posts, and as which node, is known only once it
posts, seconds after the cycler toggles the 5 V bus, so this cannot fail
the boot; and a per-actor check would still assume the layout has the
node name right. So the app registers one catch-all POST route after
every actor's routes (`actors/unserved_post.py`): a post nothing serves
is an `unserved-post` Warning glitch from the scada node, one per path
per day, naming the path and whatever HwUid, TypeName and Version the
body says, with a log line on every post. A served path still wins; a
GET to an unknown path is unchanged. Tests: the catch-all is the last
route; a reed post to a hall node and a post for a node the layout
lacks each glitch once a day by path.

## 2026-10-20 — A FromTHermostat zone is not cold right after a thermostat raise (`b3b71004`, OPS-392)

**Why.** Oak started heating on 2026-10-17 with its upstairs zone 9 F
under its setpoint and the cold watch paged after five minutes while the
house warmed at the 4 F an hour a called zone manages. The judgment now
gives a `FromThermostat` zone a warm-up allowance of its deficit (capped
at 10 F) over `WARM_UP_F_PER_H` at three starts: a boot, a raise of the
thermostat setpoint, and the pass after the local control leaves
`InBackup` or `ColdOverride`, which the watch sees on its top-state
subscription. Until it runs out the zone is not cold; after it the
judgment and the five-minute latch run as before. A thermostat lowered
counts at once and a `Learned` zone keeps its calling-under-the-record
rule. `cold_critical_zones` and `is_system_cold` take the time of the
pass, as the watch already does. Spec: `executor/cold-house.md` "The
judgment".

## 2026-10-18 — The scada reads weather forecast 001 on bundle 002; a missing wind series fills from the template with a warning glitch (`52a9eb0a`, OPS-597)

**Why.** The weather service moved to station-based records and
list-shaped words (forecast 001 with `SeriesList`, bundle 002 with
`BindingList`, channel 002 with `StationAlias`) and now emits the
`us.me.millinocket.raccoon` bundle. The scada's weather source read
the fixed temperature-and-wind pair of forecast 000 and bundle 001,
which the service no longer emits, so the scada moves to the new words
in one step: the snapshot regenerated at the published versions, the
twins rewritten (two new: `GwWeatherForecastSeries`,
`WeatherForecastBinding`), and `weather_source.py` reading each series
by Quantity through the bundle's bindings, with the X10 and W/m²
units unscaled. One bundle may now bind any set of quantities, so the
scada states what it reads: temperature and wind. A message without a
wind series, or a bundle that binds no wind channel, is filled from
the seasonal template with calm wind and the derived generator raises
the Warning glitch `weather-series-missing`; a bundle that binds no
temperature channel refuses at boot like a missing template. Config
dir filenames take their version from the twin. Test ops params name
moose, the 96-slice NWS temperature and wind pair the scada reads;
the bundle fixture is the minted record and the forecast fixture is
the first production moose message (2026-10-18 20:01 UTC).


## 2026-10-15 — Every gwsproto enum has a default and the sema ones match sema; the conformance report runs from the command line; thirteen axiom refusals go through the oracle (`eb73e305`)

What: `test_every_enum_has_a_default` requires every gwsproto enum to
declare a `default()` that is one of its own values, and
`KNOWN_ENUM_DEFAULT_DRIFT` is empty. `DeviceType` defaults to
`EgaugePowerMeter`, `SimDeviceType` to `SimSensor` and `PicoCyclerEvent`
to `WakeUp`, as their sema words say; `LocalControlTopEvent`, which has
no sema word, defaults to `TopGoDormant`. `AnyDeviceType` resolves a
name by exact membership in one of the two device vocabularies
(`device_type_by_membership`) and refuses a name outside both at the
field. `gwsproto_sema_conformance.py` `main()` counts shape drift as a
list of its keys when it sums the failures. The plain axiom refusals in
`test_command_interface.py`, `test_scada_control_capabilities.py`,
`test_scada_device_type_gt.py`, `test_async_btu_params.py` and
`test_tank_module_params.py` call `assert_refused` instead of a bare
`pytest.raises`; the two other-version wire-shape refusals in the params
tests stay bare and say why.

Why: the sema enum rule makes the default the forward-compatibility
fallback (an unknown value decodes to it), and the scada makes no
exception to it for any enum. `b9b57467` had removed the two device-type
defaults because, with them, the bare `DeviceType | SimDeviceType` union
let `GwStrEnum._missing_` turn a sim name into `EgaugePowerMeter` before
pydantic tried `SimDeviceType`; the membership validator keeps the stale-
name refusal at the field, where that commit put it, with the defaults
in place. `b94d05ca` made shape drift a dict keyed `type/version`, so the
command-line report died on the list-plus-dict sum while the pytest path
stayed green. The thirteen refusals were a miss from the conformance
build; all five words are in the snapshot, so each refusal now has its
snapshot leg.

## 2026-10-15 — hand-rolled gwsproto now forced to match sema versions (`dccde298`)

What: the hand-written twins and their fixtures move to the pinned
snapshot. `Unit` 003 (`WattsPerSquareMeter`, `MilesPerHourX10`,
`FahrenheitX10`), `Quantity` 003 (`Irradiance`, `Currency`),
`UNIT_TO_QUANTITY` rows for the six units 002 and 003 added,
`UnitQuantityProjection` 001, `DerivedChannelGt` 003, `DataChannelGt`
004, `SpaceheatTelemetryQuantityProjection` 001, `WeatherChannelGt` 001,
`WeatherForecastBundleGt` 001. The scada's stored bundle record is the
001 file (`weather_source.py`); the captured Millinocket bundle fixture
under `tests/config` is at 001 with its two observation channels; the
three layout fixtures and every inline test payload carry data channels
at 004 and derived channels at 003. The axiom-coverage known-set keys
its untested derived-channel and projection axioms to the versions the
twins speak.

Why: with the snapshot holding one version per word, the twins as a set
are for the first time one closure sema itself publishes; before, each
twin matched its word's latest version independently, and those latest
versions did not form a closure (`DerivedChannelGt` 002 beside `Unit`
002 while sema bound derived.channel.gt 002 to unit 001). A box runs
this only after the weather service serves 001 bundle records: the scada
provisions its bundle from the service at boot when the stored 001 file
is absent, and a 000 record from the service fails the twin.

## 2026-10-15 — The conformance test requires one version per word and checks enum defaults (`b94d05ca`)

What: `gwsproto_sema_conformance.py` measures version drift against the
seed pin rather than the snapshot's latest, reports `multi-version` (a
word the snapshot holds at more than one version, each version with its
users) and `default-drift` (twin `default()` against the snapshot enum's
`default`). The test asserts `multi-version` is empty with no known-set,
and records the three enum default drifts as debt to resolve.

Why: a scada speaks exactly one version of each word, so a second
version in the snapshot is never acceptable debt; it is a sema-side
dependent bound off the pin, and the test says so without an allowlist
to grow into. The test is red between this commit and the twins commit
that follows.

## 2026-10-15 — The sema seed pins one version per word; the snapshot holds each word at one version (`e47889f4`)

What: `sema_seed_request.yaml` names a version for every type and every
versioned enum (`versions: ["NNN"]`) instead of asking for the registry's
latest, with the weather channel and bundle records at 001,
`data.channel.gt` at 004 and the telemetry projection at 001. The
snapshot is regenerated from the pinned seed off sema `86e041c`:
`gw1.unit` and `gw1.quantity` at 003 only, `derived.channel.gt` at 003
only, the tank calibration pair at 001 only.

Why: the proactor can only speak one version of each word, and a
latest-by-default seed let the dependency closure pull a second version
silently (gw1.unit 000/001/002 were all in the snapshot, with
derived.channel.gt:002 bound to Unit001 while the twin and the weather
words use 002). Pinning makes the closure's disagreements visible in the
regen instead of in a box. The weather records move with the unit line
because they are the only words that bound gw1.unit 002 into the scada.

## 2026-10-14 — The allies do not swallow a raise; the Nolan layout declares no energy channel (`84aac8b3`)

What: `process_slow_dispatch_contract` in both House0 allies runs
without a try/except, so a contract whose handling raises reaches the
scada's in-process dispatch, which logs it and sends an Error glitch
(`actor-raised`) to the LTN and keeps serving messages. Test, written
to fail first (`tests/actors/test_actor_raised.py`): an ally whose
`wake_up` raises on a contract produces exactly one Error glitch naming
the ally and the payload, and the ally then takes the next message.
The derived generator drops its family gate (`energy_models_apply`):
the layered energy models run wherever the layout declares a
system-model channel, and the Nolan fixture declares none, so the
first-forecast energy update is gated on the system-model roster.
The gwsproto `NolanLayout` twin loses axiom 22 (SystemModelEnergyChannels)
with its named-types test, mirroring the sema word; the Nolan fixture is
regenerated from the tlayouts spruce sim gen without `usable-energy`
and `required-energy`; the sema snapshot is regenerated on sema
`275bb41`. The channel-freshness test moves to the willow
layout, which keeps a 60 s energy channel. The hydronic layout data
class loses its House0 system-model check, which ran on every layout
and duplicated the House0 twin's axiom 22. `ScadaData` no longer seeds
`usable-energy` with a fresh reading of 0 on every layout; its readers
already default to 0.

Why: a swallowed raise dropped a contract silently (the spoke's first
to-do); the layered models are House0's, so a Nolan layout declaring
their channels promised a value nothing sends, and the generator's
family check was covering for a layout that should not have declared
them.

## 2026-10-14 — Live-test scadas serve their web APIs on free ports; the failure dump names shutdown and problem events

What: `ScadaLiveTest` gives every web server a child scada's layout
declares a port free at construction, so a live test never depends on
what else listens on the laptop. The instrumented scada records each
`ShutdownEvent` and `ProblemEvent` it generates, and the failure dump
prints them with their reason. Test, written to fail first
(`tests/test_misc/test_live_test_harness.py`): with port 8000 held by
the test itself, a Nolan scada boots, stays up through several poll
periods, and the dump of a stopped scada names the reason.

Why: nine live tests failed for a day with a timeout and a dump of
cancelled tasks, with no line saying why. The Nolan fixture layout
declares its web server on 8000, a `pico_testapi` held the port, the
bind failed, the proactor shut the scada down half a second after boot,
and the reason reached only the lifecycle log. A fixed port is a
deployed-box fact, not a test fact; and a dump that names the shutdown
reason turns a day of diagnosis into one grep.


## 2026-10-14 — Admin ends a live contract with InAdmin; InAdmin is the fifth refusal reason; scada-ltn-contract.md explains the scada-LTN contract (`82b5f64b`)

What: `dispatch_refusal` returns `InAdmin` when the top state is Admin,
after `ScadaBlind` in the permanence order. `end_contract(reason, cause)`
on the scada sends, stores and flushes the terminating heartbeat and
cancels the contract task; `process_ally_gives_up` calls it after its
auto transition, and `admin_wakes_up` calls it with `InAdmin` before
`AutoGoesDormant`. The silent resume in `auto_wakes_up` and the
"Ignoring new contract, in Admin" branch go, both unreachable. Tests,
written to fail first (`tests/actors/test_dispatch_refusal_gate.py`):
the precedence table's InAdmin rows; Admin mid-contract sends the LTN
`TerminatedByScada` with `InAdmin`, an offer during Admin is rejected
with `InAdmin`, and after Admin times out the scada is in LocalControl
with no contract and takes the next offer. `scada-ltn-contract.md` at
the repo top level is the human-readable explainer of the scada-LTN
dispatch contract: the sources of authority in permanence order, how
the LTN sees the answer, admin, startup.

Why: the LTN must not believe it holds dispatch while a person runs the
house, and an offer during Admin deserves an answer with a reason. The
scada owns these transitions; the ally's give-up is one caller of the
scada's own helper, and Admin does not detour through LocalControl to
end a contract. The re-offer latency (local control until the next
hour) is accepted: 5-minute contracts may come, and occasional Admin is
not a problem at scale.


## 2026-10-14 — The ally awaits its inputs: initialize is the one Initializing judgment; the announcement and the resume await the first forecast; sim weather pins (`9fecbb27`)

What: `SimWeatherSource` gains three pins (`release` holds a fetch open,
`misses_left` answers None per miss, `fetches` counts). The contract
store's file name is `CONTRACT_FILE_NAME`. Tests, written to fail first
(`tests/actors/test_ally_initialize.py`, and the resume test in
`test_startup_contract_load.py`): the ally judges once its inputs are
in, GoDormant cancels the judgment, the announcement and the resume
await the first forecast, the first forecast is retried with a Warning
per miss, the roster glitch names a disabled dispatch channel.
`ops_word_with` composes typed values on the word (no dict keys) and
authors a broken service contract. `fixture_config_dir` lays a config
dir out in the test's tmp dir (layout and deed under their deployed
names); the cold-handling `make_app` boots off it instead of the
fixture dir, which a boot wrote a `ta-deed.json` into.

The build: both House0 allies spawn `initialize` on `wake_up` and on
`StopNonElectricBackup`, the one Initializing judgment (awaits
`first_forecast` and `buffer_fresh_once`, then judges if still
Initializing); the contract handler and `main` skip Initializing; the
`SyncedReadings` re-judgment and the scada's first-buffer-reading
forward to the ally go. `engage_brain` in Initializing with no forecast
is a Warning (`judged-without-forecast`); a task that ends in an
exception is an Error (`leaf-ally-initialize-failed`). The derived
generator sends `no-weather-forecast` per missed fetch while no heating
forecast is held. The scada's announcement awaits `first_forecast`; the
resume is its own task (`resume_at_first_forecast`) and continuation
heartbeats are dropped while it is pending; `send_contract_to_ally`
checks the refusal first and is the one sender. The daily roster glitch
says which disabled channels dispatch needs.

Why: contract-refusal.md "The ally awaits its inputs" and "The startup
order"; the three build steps are one cluster, tests first.

## 2026-10-14 — Two readiness events on ScadaData; buffer_temps_available retires in favor of buffer_fresh; the energy models are House0's (`f9514410`)

What: `ScadaData` gains `first_forecast` and `buffer_fresh_once`, two
one-shot `asyncio.Event`s; the derived generator sets the first after it
stores the first heating forecast, the scada sets the second on its
reading path the first time `buffer_fresh` is true. `buffer_temps_available`
goes: its readers (derived generator, House0 local controls, both House0
allies) ask `buffer_fresh`. The family switch moves from `Scada.buffer_fresh`
to `hydronic/shared.py` with both dispatch-channel sets, so a non-hydronic
actor can ask it. Lint tidy in the touched House0 control files: three
f-strings with no placeholders, an unused import, and the de-energize
failure log now names the exception it swallows.

The derived generator's layered energy models are declared House0's
(`energy_models_apply`): on a Nolan layout the system-model channel the
layout declares is registered and never evaluated.

Why: the ally's `initialize` awaits these two facts before its first
judgment (contract-refusal.md "The ally awaits its inputs"). Two words
for buffer availability was one too many. The older one was written only
on the House0 surface, so a Nolan scada never set it, and that accident
was the only thing keeping the House0 energy models from running on
spruce, where their store and on-peak assumptions mean nothing; the
explicit gate replaces the accident.

## 2026-10-14 — fix forecast bug (`477e5604`)

What: the main loop of `derived_generator.py` re-fetches weather and
rebuilds the heating forecast when there is none, when the forecast's
first hour is behind the clock, or when new ScadaParams arrived; the
`received_new_params` flag is read again. A test advances the clock past
the forecast's first hour and sees the second fetch.

Why: the refetch was dropped in `5b539860` (2026-02-02, the tank-module
refactor) on the renovation line and never restored; `main` has it.
`actual-spruce` carries the loss, so spruce has judged the buffer against
boot-day weather between restarts. Found while planning the ally's
startup order (contract-refusal.md).

## 2026-10-14 — The scada answers dispatch at the offer: dispatch_refusal, buffer_fresh, deed_grants_dispatch; the ally's gates go; tests author the ops word through ops_word_with (`8c6078fa`)

What: `Scada.dispatch_refusal` is the one reason the scada will not take
or keep a dispatch contract, in the order NoTaDeed (`deed_grants_dispatch`
in `sema_to_dc.py`: the deed's TaId and TaAlias name the layout's
terminal asset and its ValidationState is not UnValidated), OperatorHold
and ServiceContractBroken (the ops word's `DispatchHold`), ScadaBlind
(`buffer_fresh`), else None. The offer handler answers a refused offer
with `slow.contract.rejection` naming the Reason and nothing else moves;
the per-heartbeat check under a held contract and `resume_loaded_contract`
give the contract up with it; `house_operating_status` derives
AcceptsDispatch and DispatchRefusalReason from it and fills ScadaBlind,
and the main loop re-reports the status each pass.
`process_break_service_contract` writes `DispatchHold.ServiceContractBroken`
on the ops word, which the refusal then reads; the derived generator
reads the hold. `buffer_fresh`: `channels_fresh` in `hydronic/shared.py`
(every named channel enabled in the layout and read inside its nyquist
bound), House0 on the effective buffer channels, Nolan on the band; it
replaces Nolan local control's private 300 s clock. `AllyGivesUp` 001
takes the Reason enum plus a Cause, and the terminating heartbeat names
the Reason. Gone: the loader wrapper's gate, the cold decline at an offer
(`declines_offer_for_cold`), and the House0 allies' forecast condition,
five-minute bail clock, `missing_inputs` and required-energy wait in
Initializing. Admin is as before: an offer during Admin is ignored
without a message, and a held contract resumes when Admin times out.
Tests: the precedence table and offer-time rejection per reason over the
LTN+scada pair (`test_dispatch_refusal_gate.py`); fixtures author
`DispatchHold`; `seed_deed` and `fresh_buffer` helpers; `ops_word_with`
authors the ops word from a fixture through `OperationalParams` with typed
selections, and the five tests that edited it as a JSON dict use it (the
two sites that author an invalid word on purpose keep the raw dict).
`contract-refusal.md` leaves the repo root.

Why: contract-refusal.md "The model: three authorities, one answer" and
"The build", items 1, 2, 3 and the gates half of 5. The ally's forecast
and required-energy gates were a boot-race hack; the scada answers
offers, the ally only breaks contracts. Item 4 (Admin ends a live
contract) was built and then taken back out so the Admin decision can be
made on its own; the design paragraph that describes it stays open. A
test that hand-edits the word as a dict is the sema failure mode the
rules name; it also let two relays-boot rows write Standby without the
operator hold, which the word refuses. The root file was a design
explainer committed into the code repo. Suite 1581 passed, 1 skipped.

## 2026-10-14 — Snapshot regen picks up clause-named refusals; per-type positive round-trips that repeat the sample check go (`5e659524`)

**What:** `scripts/regen_sema_snapshot.sh` against sema `064300f`: the
snapshot's `g.node.gt` and `gw1.scada.device.type.gt` refusals name their
clause (`Axiom 1 (ClassConsistency, clause a) failed:`). The
`test_<word>_generated` tests in `tests/named_types/` whose round-trip
equals the snapshot sample are deleted, with whatever they alone used; the
conformance sweep's `test_no_sample_reject` and `test_no_dump_drift`
already decode every snapshot sample through the twin and require a
byte-equal re-dump. `sema_oracle.py`'s snapshot leg matches the axiom
number as a whole number (`Axiom 1\b`), so a word with ten or more axioms
cannot pass on the wrong one.

**Why:** sema proves axiom refusal by mutation now, through its own
test-side helper; snapshots ship data, not test code, so the scada keeps
its own oracle. The hand-copied example in a per-type positive test drifts
from the sample and nothing regenerates it; the sweep's input is the
sample itself. The mutation tests and `test_axiom_coverage.py` stay: they
are the only check that reaches a hand-written twin's axiom bodies, until
the proactor port generates the twins.

## 2026-10-14 — patch for pico liveness (`cda464ba`, `actual-spruce`)

**What:** the same change as `e0768309` on `main`, on the `actual-spruce`
branch spruce runs: `ApiTankModule.missing()` with the 2.1 nyquist margin,
`report_missing_if_due` with the elapsed-time report gate, and the three
tests in `tests/actors/test_api_tank_module.py`.

**Why:** spruce has the same zero-margin rule and trips it rarely (Pico W
on wifi, a narrower late window), two reboots in the storm window. One
rule on both field branches. OPS-592.

## 2026-10-14 — The tank-module actor gives pico liveness the nyquist margin and reports a missing pico once a minute (`e0768309`)

**What:** on `main` (branch `jm/pico-liveness-margin`), `ApiTankModule.missing()`
is `now - last_heard > NYQUIST_MULTIPLE * CapturePeriodS` with
`NYQUIST_MULTIPLE = 2.1`, the same multiple the actor's watchdog already
used; the report check in the keepalive loop becomes
`report_missing_if_due`, an elapsed-time test against `FLATLINE_REPORT_S`.
Three tests in `tests/actors/test_api_tank_module.py`: a post 60.8 s after
the previous one is not missing; silence past the bound is; the report
repeats once a minute, not every tick.

**Why:** the rule had no margin, so the first post more than 60.0 s after
the previous one sent `PicoMissing` and the cycler opened the 5 V relay.
The 2026-09-15 pico build posts after its ADC burst instead of from the
timer callback, so one post in five from a Wiznet tank pico arrives about
0.8 s late, and the four ethernet houses were rebooting their buses 100 to
250 times a day (`experiments/practices/pico-power-cycling/2026-10-14-reboot-storm/`).
The report compare was `last_error_report > 60`, a timestamp against a
count, always true, so a missing pico was re-reported every 10 s. OPS-592.

## 2026-10-14 — gwsproto twins drop defaults on fields sema requires; the scada speaks flow.hall.params 101 (`b3ba95f4`)

**What:** the sema seed pins `flow.hall.params` at 101, the published
version every hall flow pico in the field posts, and the snapshot is
regenerated at it; `FlowHallParams` is the 101 shape (no PicoBoardVariant,
no MicropythonVersion). The flow actor decodes every hall params post with
the twin and answers in kind; its local 101 class, the 200 branch and the
board-and-MicroPython identity check for flow modules go, with the two
tests of that check. Tank modules and BTU meters keep theirs.

**What:** the eight array fields of `gw1.scada.device.type.gt/000` the
word lists as required (TelemetryNameList, NativeGpioInputs,
NativeGpioOutputs, Expanders, Muxes, I2cRelays, ThermistorAdcs, Dacs)
lose their `= []` defaults on the gwsproto twin; the Krida board record
and the device-type test helper spell their empty lists out; the
`KNOWN_SHAPE_DRIFT` entry goes. `LinearOneDimensionalCalibration` likewise
loses `M = 1.0` / `B = 0` (the identity calibration as a hidden default) and
its docstring shrinks to the `Sema:` line; only tlayouts builds it, passing
both. `Glitch.CreatedMs` and the `ReportEvent` envelope (MessageId,
TimeCreatedMs, Src, inherited with defaults from gwproto's `EventBase`)
become required on the wire; a custom `__init__` marked
`__pydantic_base_init__` stamps the clock (Glitch) or derives the envelope
from the Report (ReportEvent) on direct construction only, so the ~40 actor
`Glitch(...)` sites stand and `model_validate` refuses a payload without
them. `SlowContractHeartbeat` takes the same idiom: IsAuthoritative and
SignedProof required on the wire, construction defaults to authoritative and
the `SIGNED_PROOF_STUB` constant; the test that asserted decode fills them
goes, replaced by one for each path. `HeatingForecast.ForecastCreatedS`
likewise: required on the wire, the clock at construction. Tests cover both
paths. The three Hubitat words (`hubitat.gt/000`, `hubitat.poller.gt/001`,
`maker.api.attribute.gt/001`) lose twelve defaults between them, plain
deletions: tlayouts spells every field out, the hub stub builder gains
`WebListenEnabled=True`, and three actor-test helpers spell out the
attribute fields. The pico flow and tank component twins, real and sim,
lose their FlowMeterType, SendHz, SendGallons, SendTickLists and
SerialNumber defaults; only tlayouts builds them and passes every field.
`FloParamsHouse0` loses all thirty defaults on fields `flo.params.house0/007`
requires (the uuid factories, the clock, the tuning constants, `FloGitCommit
= 'Unknown'`); the LTN, its only builder, passes every field: identity and
clock at the call site, `HpTurnOnMinutes`, `HpMaxElecKw` and `TimezoneStr`
from `ha1.params` and its settings, the FLO tuning constants from
`actors/ltn/flo_tuning.py`, where the Unknown commit marker also lives. The
`KNOWN_SHAPE_DRIFT` allowlist is empty. `HpMaxElecKw` is the one behavior
change in the cluster: the twin's class default of 9.66 had filled it at
every house, so the FLO now sees the house's `HpMaxKwEl` (10.0 at beech and
maple).

**Why:** a pydantic default makes the field optional on decode, so the
twin accepted a record sema refuses. "This board has no DACs" is a fact
the record states, not a value the reader fills in; a convenience default
belongs in a constructor helper, never on the model field. First of the
staging-word drift entries burned down.

## 2026-10-13 — The scada vendors its own sema snapshot as the conformance oracle

**What:** `packages/gridworks-scada-protocol/sema_seed_request.yaml` names
every gwsproto twin that has a sema word, at the version the scada speaks
(the three pico params words pinned at 100 / 200 / 200);
`scripts/regen_sema_snapshot.sh` (the sema template instance,
`--allow-staged`) builds the snapshot into `sema_snapshot/sema` beside
gwsproto, committed. The conformance sweep reads the snapshot instead of
the sibling sema checkout and the hand-copied tlayouts closure registry:
version pins, a snapshot class required at every pinned version, a shape
check (serialized field names and required set against the snapshot
class), the canonical samples decoded and re-dumped byte-equal, enum
values, formats, and every snapshot word mirrored. Allowlists record the
exact drift, keyed `type/version` with the field lists, so a listed word
that drifts any other way fails; the shape list records sixteen twins
that default a field sema requires or lack one, and one closure enum with
no twin. `tests/named_types/sema_oracle.py` adds `assert_conforms` and
`assert_refused`: an instance a test builds must decode through the
snapshot codec and re-encode identically, and a payload the twin refuses
the snapshot must refuse on the same axiom, by number or name. Every
single-statement `pytest.raises` around a `model_validate` in
`tests/named_types` became `assert_refused` (88 sites) and every
dump-equality assert gained `assert_conforms` (5). `sema_closure/` is
gone, with its Stop hook; the package README says what the sweep checks.

**Why:** the twins stay hand-written until the proactor refactor, and the
old sweep checked axioms only as far as a positive example reached,
covered the layout closure only, and skipped without a sibling sema. The
snapshot's generated classes carry the sema runtime's own axiom bodies,
so it is `sema validate` as a local test against the vendored copy, for
every word the scada speaks, in any checkout.

## 2026-10-13 — gwsproto twins for gw.dispatch.hold, refusal reason and heartbeat 002; contract-refusal.md (`e71dca4e`)

**What:** the gwsproto twins of the contract-refusal words on sema
`550b57a`: `DispatchHold` (new), `OperationalParams` states `DispatchHold`
in place of `AcceptsDispatch` and a reason (axiom 3 becomes
StandbyImpliesOperatorHold, the posture and full-send axioms renumber to
4 and 5), `SlowContractRejection` says `Reason: DispatchRefusalReason` in
place of a validation state, `SlowContractHeartbeat` moves to 002 with
`Reason` and the six sema axioms mirrored by number (`DecimalDigit`
format for the digits; axiom 5 is a presence check both ways), the status
enum gains the leading `Unknown` default and its `enum_name` says
`gw1.slow.dispatch.contract.status`, `HouseOperatingStatus` gains
`ScadaBlind` and refuses Standby as `OperatorHold`. The closure copy
follows the tlayouts snapshot; the three ops-params fixtures say
`DispatchHold`; named-types tests for the heartbeat and the contract are
new. `Scada._send_to` wraps an actor's `process_message` in a try/except
that logs and sends an `actor-raised` Error glitch. A top-level
`contract-refusal.md` is the human-facing explanation of the dispatch
gate: the three files that decide before boot, what the running scada
observes, the precedence table and the two messages.

**Why:** the refusal logic was spread over the ops word, the ally and the
rejection, and a person on a box had nowhere to read why a house does
not dispatch; the sema words give the scada one vocabulary for declining
or ending dispatch and the twins must say the same. The actor call was
bare, so an exception in any actor propagated into whatever scada
handler sent the message; the Nolan leaf ally is about to raise on a
contract by design and the scada must survive that and say so.

## 2026-10-12 — gwsproto OperationalParams mirrors axiom 6: Standby holds a House0 loop at full send (OPS-392, `99cedc4e`)

**What:** the vendored closure registry is refreshed to the tlayouts
snapshot of 2026-10-10 (`82620c5` there), which adds axiom 6 to
`gw.operational.params` 000 with `sieg.loop.strategy` as an axiom
dependency. `OperationalParams.check_axiom_6` mirrors it: a House0
family in Standby must carry `SiegLoopStrategy` HoldFullSend; a Nolan
family has no loop and is unconstrained. Tests cover both families.

**Why:** the closure test requires every snapshot word at its version to
have a gwsproto twin, and the Stop hook blocks while the copy and the
snapshot differ. The snapshot moved on 2026-10-10 without the mirror.

## 2026-10-09 — nysquist interval for derived channels uses actual reporting period, not hard-coded 60 s (OPS-392, `b2bec9aa`)

**What:** `ScadaData.capture_seconds` takes a derived channel's freshness
period from the channel itself: its `EmitPeriodS`, or for an on-trigger
channel the longest period among the inputs it is derived from
(`derived_seconds`). Test
`test_a_derived_channel_ages_on_its_own_emit_period`
(`tests/actors/test_unknown_channel_logging.py`) pins a 300 s heat call
fresh at 200 s, a 60 s periodic channel stale, and an identity derived
ageing with its device channel. **Why:** the first spruce Nolan window
(`experiments/2026-10-09-nolan-local-control-windows/`) showed the heat
call and setpoint channels flapping stale about two minutes after every
300 s publish: every derived channel carried a hard-coded 60 s period,
so the 2.1 Nyquist bound fell at 126 s and the snapshot dropped them
for 174 s of every 300.

## 2026-10-08 — Proactor pin to v4.1.13+jm3 (OPS-422, `97ea5806`)

The fork's `v4.1.13+jm3` makes the upstream link's MQTT `client_id` a
uuid4 minted once per process, which FIS reads as the GNodeInstanceId;
the `+jm2` id was a stripped uuid FIS denies as malformed, so without
this pin every house connect over MQTT would be refused once the gate
goes on. The tag moves by hand in the five `requirements/` files that
carry it (`base.in`, `base.txt`, `dev.in`, `dev.txt`, `drivers.txt`),
so nothing else in the pins moves. The laptop venv runs the fork as
an editable install and is unaffected; a box picks the tag up at its
next reinstall.

## 2026-10-08 — The scada announces the commit it is running (OPS-7, `2b01bb46`)

**What:** `send_startup_announcements` sends a fourth message after the
operating status: `gw.scada.commit` (ScadaAlias, GitCommit,
MessageCreatedMs). `git_commit_of` reads the full HEAD hash of the
scada's own checkout and suffixes `-dirty` when tracked files differ
from HEAD; a run from a directory with no `.git` sends nothing and logs
why. gwsproto gains the `ScadaCommit` twin and the `git.commit`
property format (`sema validate`: OK), the conformance map names the
format, and the startup-announcement tests cover the fourth message,
the no-checkout case and the dirty suffix. **Why:** nothing in the
persistent store said which scada code was running; beech's design
night had to be reconstructed from branch history. The commit is a
fact about the running code, so it is its own word rather than a
`layout.lite` field. JournalKeeper takes the word in the same change
that takes `layout.lite` 013.

## 2026-10-07 — The scada fills from the weather service's seasonal template (OPS-392, `109d4404`)

**What:** The hand-kept `COLDEST_OAT_BY_MONTH` list is gone.
`GwwfWeatherSource` keeps a third record beside the forecast and the
bundle, the location's `gw.weather.seasonal.template.gt`
(`<alias>-gw.weather.seasonal.template.gt-000.json`). The bundle record
and the template are provisioning: boot reads both from the config dir,
pulls whichever is missing from the facade (`/bundles`,
`/seasonal-templates`, the location's latest Start at or before plant
time) and raises `WeatherProvisioningError` when a record is neither
stored nor obtainable, so the scada does not start. `seasonal_fill`
takes the template and lays each slice at its UTC month's value.
gwsproto gains the `WeatherSeasonalTemplateGt` twin with axiom 1
(`sema validate`: OK), the Millinocket template is a `tests/config`
fixture, the test conftest seeds the bundle record and the template into
every per-test config dir beside the ops params and the deed, and the
weather-source tests cover the records provisioned at boot and kept, the
fill from a stored template, and the three does-not-boot cases.

**Why:** the fill is the weather service's own record, minted and
served like the location and bundle, so no scada carries a Millinocket
row in code and a new location needs no scada change. Boot, not the
first outage, is where a missing record shows: a box installed without
the service fails loudly on day one rather than silently years later.

## 2026-10-07 — The derived generator and the LTN read the sema forecast (OPS-392, `ac9e0828`)

**What:** `WeatherSource.forecast` returns the `gw.weather.forecast`
message and its `gw.weather.forecast.bundle.gt` record as a pair, or
None when no bundle record is stored or reachable; the pair derives
slice start times and unscaled °F / mph on request. The derived
generator and the LTN hold the pair and read their hourly series off
it; the derived generator no longer forwards a weather message to the
LTN. The coldest-of-month fill is a `gw.weather.forecast` of Fidelity
`SeasonalTemplate` on the stored bundle record. `SimWeatherSource`
returns the same pair on a simulated bundle. The `weather.forecast`
gwsproto twin, its test and its axiom-coverage allowlist rows are gone;
`heating.forecast` keeps a fresh WeatherUid per forecast since the
weather word carries no id. The weather source logs under the scada's
base logger (`<base>.weather_source`): WARNING for a failed pull or a
fill, INFO for a pull. Plant time in the weather path is read from
`services.clock` (coverage, fill, the sim source's slices, the
consumers' slicing); only the pull timeouts are wall time.

**Why:** the legacy `weather.forecast` shape was a translation layer
kept so the consumers were unchanged; with the service pull in place
the consumers read the sema words themselves and the scada emits no
word it does not own.

## 2026-10-07 — The scada pulls its forecast from the weather service (OPS-392)

**What:** `weather_source.py` gains `GwwfWeatherSource` and loses the NWS
source. The kinds are `Gwwf` (the default) and `Sim`. The source pulls
`latest-forecast/<WeatherBundleName>` from the facade the new
`weather_api_url` setting names, with `weather_pull_timeout_s` bounding
each request; it keeps the message and the bundle record in the config
dir as sema JSON (`<bundle>-gw.weather.forecast-000.json`,
`<bundle>-gw.weather.forecast.bundle.gt-000.json`), reads them before any
network call, derives slice times from the record's `SliceDurationSList`,
unscales per the channel Unit, and returns the legacy `weather.forecast`
shape so the derived generator is unchanged; fewer than 48 future slices
falls to the coldest-of-month list. The LTN's own NWS pull is replaced by
a call to the same source. `latitude`/`longitude` leave both settings
classes. gwsproto gains twins for `gw.weather.forecast` (as
`GwWeatherForecast`), `gw.weather.forecast.bundle.gt`,
`gw.weather.forecast.channel.gt`, `gw.weather.channel.gt` and the
`gw.weather.forecast.fidelity` enum, with axioms ported and counterexample
tests; the live Millinocket payloads are the fixtures.

**Why:** a scada should not source weather itself; gwwf publishes the
bundle every ops word now names, and the persisted pair read first is the
fix for a slow pull ending a resumed contract. No NWS kind remains because
the six boxes move together and raw NWS access is not wanted.

## 2026-10-07 — The ops word's WeatherBundleName reaches gwsproto and the closure (OPS-392)

**What:** `OperationalParams.WeatherBundleName: LeftRightDotStr`; the
three ops fixtures carry `us.me.millinocket.forecast.nws.hourly96`; the
vendored closure registry is refreshed from the tlayouts snapshot so the
conformance test sees the field at version 000.

**Why:** the mirror wave of the sema edit. The scada's weather pull from
gwwf (step 4 of the nolan-local-control weather design) reads this field
for the bundle it pulls and persists.

## 2026-10-07 — the leaf ally waits for a forecast instead of refusing the contract (OPS-392, `e55cc073`)

**What:** both house0 allies take a contract into Initializing with no
heating forecast in hand and wait there; the five-minute bail that
already covered missing buffer temperatures now covers the forecast
and the required energy too, and its AllyGivesUp reason names what
was missing (`missing_inputs`). Two live tests in
`tests/actors/test_startup_contract_load.py`: a forecast arriving
after the resume wait leaves the resumed contract live; one that never
arrives ends it after the wait with the forecast named. The settings
defaults test gains the `weather_source` field from the last commit.

**Why:** the ally refused any contract while `heating_forecast` was
`None`, so a scada restarting under a live contract gave it up whenever
the weather pull took longer than the four-second resume wait. The
forecast arrives seconds after the weather does, and Initializing is
already the state that waits for the ally's inputs with a bound; the
refusal was the only input treated as fatal at once.

## 2026-10-07 — WIP improve weather (OPS-392, `489aacba`)

**What:** `weather_source.py` holds the derived generator's forecast
source behind one interface: `NwsWeatherSource` is the api.weather.gov
pull moved out of the actor, file cache and coldest-of-month fallback
with it; `SimWeatherSource` returns a forecast the test sets after a
delay the test sets. `ScadaSettings.weather_source` picks the kind and
the apps build it beside the clock; `ScadaLiveTest` sets every child
scada to the simulated source. One new test,
`test_a_slow_weather_fetch_does_not_end_a_resumed_contract`, is red:
a forecast arriving after the four-second resume wait loses the
resumed contract.

**Why:** the suite reached a live weather API on every live test, and
`test_a_live_stored_contract_is_taken_up_again_after_a_restart` passed
or failed on how fast NWS answered. The red test is the field bug
written down first: the leaf ally refuses a contract with no forecast
in hand, so a scada restarting under a live contract gives it up
whenever the weather pull is slow or down. The fix follows in the next
commit.

## 2026-10-07 — hp-watch warns when HpDetectedOn holds between the lines (OPS-392, `6618a82b`)

**What:** `HpWatch` raises one Warning glitch `hp-watch-held-on` per
spell when `HpDetectedOn` has held for `HELD_ON_S` (600 s) with every
read between the on and off lines, measured from the first such read;
the state is unchanged. Two tests in `tests/actors/test_hp_watch.py`.

**Why:** the watch is a latch that goes Off only on a read below the
off line. Spruce's standby draw (62 to 68 W) clears the 80 W line by 10 W
and has not been measured below freezing; standby above the line would
hold On after every stop and run the secondary pump between cycles with
nothing noticing. The power history shows the unit never sits between
the lines for more than a minute, so ten minutes there while On is a
stopped unit. Report, not a line change: the lines are right for the
data we have.

## 2026-10-07 — improved words for contract termination (OPS-392, `7199cd76`)

Every scada-side end of a dispatch contract goes through
`process_ally_gives_up`, which prefixed the cause with "Ally Gives up:"
and logged "LeafAlly giving up" whoever decided: the cold watch breaking
the contract and the scada refusing dispatch at a restart were reported
to the LTN as the ally's doing. The handler is the one termination path
for any decider; it now carries the Reason as given and logs that
dispatch is ending. The two live tests that end a contract from the
scada assert the cause starts with the refusal reason.

The ally's own give-up for a blind buffer said "Missing temperatures
required for operation", naming neither the store nor the channels. The
availability it judges is the buffer's effective channels all reading,
so the reason now says "Missing buffer temperatures:" and lists the
absent channels, from `missing_buffer_temperatures` on the House0
hydronic judgment, pinned in `tests/actors/test_hydronic_house0.py`.

## 2026-10-07 — The backup pair check runs at load, for both families (OPS-392, `7a059dbe`)

`UsesBackupWhenCold` true with no usable backup booted: Nolan refused
in the machine's constructor, after other actors were built, and
House0 booted and raised at its first `HouseCold`, or with a `Backup`
out of service went to `InBackup` and commanded it. The check is now
`check_backup_when_cold` in `sema_to_dc.py`, beside the other pair
checks that run before any actor is built: a `Hydronic.Backup` with
`InService` true, an element backup at a Nolan layout. The Nolan
constructor's refusal and its test go; the loader-guard tests hold the
check for both fixture pairs, the out-of-service case, the Nolan
boiler case, and the allow case with `UsesBackupWhenCold` false.

## 2026-10-07 — The watch says cold on every pass; a blind house that is cold takes its cold state (OPS-392, `3fdfb362`)

`HouseCold` was sent once per cold spell and acted on only from
`Normal`, so a house cold with its stores empty while `ScadaBlind`, or
`Dormant` under the contract the same look ends, ran on with no cold
state until it warmed and went cold again. The watch now sends
`HouseCold` on every pass the latch holds with the stores empty
(`BreakServiceContract` still once per spell, `HouseWarm` once after),
and both machines take `SystemCold` / `SystemColdNoBackup` from
`ScadaBlind` as from `Normal`; a repeat in a cold state moves nothing.
Nolan's cold entry skips `CallGoDormant` when the call machine is
already dormant. Tests: the watch's every-pass send, Nolan cold from a
blind band, House0's tree from blind to backup, the transition tables
from both sources, and the live House0-under-contract test now waits
for the woken local control to take its cold state. Three Nolan tests
that said "warm on-peak holds" read the wall clock; they pin the
tariff.

## 2026-10-06 — Nolan goes to InBackup on its elements; spruce's elements are in service (OPS-392, `903b83d6`)

`NolanBufferOnlyTou` gains the `SystemCold` transition into `InBackup`
and the way out, like House0's. On `HouseCold` with `UsesBackupWhenCold`
true the tree moves under `backup`, the call machine goes `Dormant`,
the call is opened if closed, and the relays the layout's
`gw.element.backup` names are closed from `backup`; the boot pass opens
them, so the warm off-peak return and the wake after admin both end
with the elements open. The machine refuses to construct with
`UsesBackupWhenCold` true and no element backup. The Nolan fixture is
regenerated from `spruce_sim_gen` with the buffer elements `InService`
true: spruce's elements are wired and the scada holds them off; with
`UsesBackupWhenCold` false no path closes one, which a test pins.

## 2026-10-06 — The cold watch tells the local control; Nolan goes to ColdOverride (OPS-392, `9afbd2e9`)

The cold watch is the one judge of a cold house. At its latch with the
stores empty it sends the local control the in-process `HouseCold`
beside the `BreakServiceContract` it sends the scada, and the warm pass
that ends such a spell sends `HouseWarm`. Both machines react on
receipt: House0 leaves `Normal` for `InBackup` or `ColdOverride` and
returns on `HouseWarm` off-peak (else at the first off-peak loop);
Nolan gains `ColdOverride`, where the tree sits under `cold-override`,
the call machine is `Dormant`, the call is closed whatever the tariff
and the pump follows the hp-watch, and returns to `Normal` through a
boot. House0's own cold polling goes: `SYSTEM_COLD_MINUTES`,
`system_cold_since`, the abstract `time_to_trigger_system_cold` and its
two strategy implementations. The machine never judged cold better than
the watch, only a minute later, and a second latch on a polling loop is
not responsive. The executor's "The top state", the Nolan machine
section and `cold-house.md`'s latch, backup and tests sections state
the new shape.

## 2026-10-06 — House0 goes to InBackup or ColdOverride when cold; constructor checks that repeat layout axioms go (OPS-392, `56a740a4`)

The House0 top machine gains `ColdOverride`. A cold house with its
stores empty leaves `Normal` by one of two events, chosen by the ops
word's `UsesBackupWhenCold`: `SystemCold` to `InBackup`, commanding from
`backup` (store pump off, store valved to discharge, failsafe to the
aquastat, aquastat control to the boiler), or the new
`SystemColdNoBackup` to `ColdOverride`, commanding from `cold-override`
(store pump off, store valved to discharge, heat pump on). The relay
commands of each branch are what the single state sent before; what
changes is the state reported and the node that holds the tree. Either
state returns to `Normal` warm and off-peak and goes `Dormant` for admin.
`LocalControlTopEvent`, a scada-only enum, carries the new event.

Constructor checks that repeat layout axioms go: the House0 local
control's three state-node checks, the two loaders' node and actor-class
checks, the two House0 leaf allies' `la` check, and the scada's boot-boss
check, which now reads the typed layout accessors. Axioms 2 and 3 of
both layout words hold those facts. `local_control_backup_node` no longer
refuses a Nolan layout: the node exists in either family exactly when the
layout declares a `Backup`. Tests: the live SystemCold test names the
state and node of each case and holds each cold state through the peak;
the top-machine test pins the two events and their destinations; the
tree test gets a `ColdOverride` twin and a House0 layout with no backup
boots and goes to `ColdOverride`.

## 2026-10-06 — gwsproto mirrors the backup words and the cold override (OPS-392, `529ad152`)

Mirrors sema `6da94a4`, with the closure copy refreshed from the
tlayouts snapshot. `BoilerBackup` and `ElementBackup` are new, with
their axioms; `Hydronic.Backup` is the two, discriminated by TypeName.
`LocalControlTopState` appends `ColdOverride` and `CoreNodeNames` gains
`cold-override`. Both layout words require the `cold-override` node,
take the `backup` node exactly when `Hydronic.Backup` is present, and
check `BackupRelays`; `type_helpers/backup_axioms.py` holds the one
implementation of the backup checks. `OperationalParams` carries
`UsesBackupWhenCold` in place of `OilBoilerBackup`, and the House0
local control reads it at the same two points, so behaviour is
unchanged: a House0 house goes to its boiler when cold. The six
`tests/config` fixtures are regenerated from the sim gens; the live
SystemCold test names its second case for a house that does not use its
backup. `LocalControlTopEvent` drops its sema URL, which cited a word that
does not exist.

## 2026-10-06 — The closure copy carries gw2.lc.top.state with InBackup (OPS-392, `66907132`)

`sema_closure/registry.yaml` is refreshed from the tlayouts snapshot
regenerated off sema `2be3031`: `gw2.lc.top.state` 000 is staging and
lists `InBackup` in place of `UsingNonElectricBackup`, which the
gwsproto twin already mirrors. The conformance test stays green.

## 2026-10-06 — InBackup top state; backup and ScadaBlind use the full command tree (OPS-392, `1c08d7d2`)

`LocalControlTopState` mirrors `gw2.lc.top.state` 000 as sema now has
it: `UsingNonElectricBackup` is gone and `InBackup` takes its place, in
the House0 top machine, the Nolan machine's state list, the cold watch's
backup flag and both layout mirrors' `ActuatorLeaves` text. A top state
says what the local control is doing; which kind of backup a house has
is a layout fact, and the old name put one house's oil boiler into the
state every family reports. The rename changes no transition or
actuator action.

A cold House0 house with no boiler now turns its heat pump on. Entering
backup or ScadaBlind used `set_limited_command_tree`, which put every
actuator directly under the state node and left `hp-boss` under `n`, so
the `TurnOn` from `backup` to `hp-boss` failed the event's immediate-boss
rule and was only logged. `dev` has the same fault at houses with the
Siegenthaler loop. The function dates from when backup commanded the
heat pump's relay directly and was not updated when the heat pump moved
behind `hp-boss`. It is removed: both states call `set_command_tree`,
so `hp-boss` and `sieg-loop` stay in the tree under `backup` and
`scada-blind` as they do under `n`. `test_system_cold_live.py` drives
`SystemCold` on a running willow, with and without a boiler, and checks
the tree and the commands the backup node sends; the no-boiler case
failed before the change. `test_local_control_tree_by_top_state.py`
checks the whole tree after every top-state transition of each local
control on the three authored pairs, that the published tree is that
tree, and that no command in the transition was dropped for want of the
rights, the silent drop that hid the fault.

## 2026-10-06 — Standby commands from its own node and goes Dormant when another node holds the tree (OPS-392)

Standby had no top machine and borrowed `n`, which broke the symmetry
the other local controls keep: the command tree read the same in standby
as in Normal, the state stayed `Standby` while admin held the tree, every
`WakeUp` set the posture again with nothing to guard on, and the scada's
auto-state check carried an exemption for it.

- **The `standby` node.** `CoreNodeNames.local_control_standby`, a
  `NoActor` at `auto.lc.standby`, required by both layout mirrors and
  allowed by the shared `ActuatorLeaves` check. `StandbyLocalControl`
  claims the tree under it and commands the posture from it. The scada's
  boot tree hangs under it when the ops word says `Standby`.
- **A two-state top machine.** `Standby` to `Dormant` on `TopGoDormant`
  and back on `TopWakeUp`, each reported with its cause. A `WakeUp` in
  any state but `Dormant` is ignored.
- **No exemption.** `enforce_auto_state_consistency` treats a standby
  local control as any other: `GoDormant` when it is not dormant under
  admin, `WakeUp` when it is dormant under auto local control.
- **The Nolan machine lists `UsingNonElectricBackup`** with no
  transition into it, so every family's heating machine has a state for
  each of `n`, `backup` and `scada-blind`, and a test holds the state
  nodes and the commanding top states in step.
- **Acks reach the actor.** A relay acks its commander by node name, and
  the state nodes have no actor of their own. Both `_send_to`
  implementations deliver a message for any of the four state nodes to
  the local control actor. Only `n` was routed, so an ack to
  `scada-blind` or `backup` was published on the local MQTT link.
- **Fixtures and closure.** The three layout fixtures in `tests/config/`
  carry the node and are what the tlayouts sim generators write. The
  vendored `sema_closure/registry.yaml` is the tlayouts snapshot registry
  built from sema `8c1feec`.

## 2026-10-06 — hp-watch replaces hp-sensor, the local control top state is gw2.lc.top.state, Standby is a state with no machine, and a refusing scada ends its stored contract (OPS-392)

Sema `9ad04ab` renames the `HpSensor` actor class to `HpWatch` and its
node to `hp-watch` (`gw1.actor.class` 014, `gw.nolan.layout` axiom 32),
and publishes `gw2.lc.top.state` 000, which replaces both
`gw1.lc.top.state` and `gw1.local.control.standby.top.state`.

- **hp-watch.** The actor is `HpWatch` in `actors/hp_watch.py`; the
  gwsproto `ActorClass` value, the `HSNN.hp_watch` name, `NolanLayout`
  axiom 32 and the Nolan fixture follow. The fixture is what
  `spruce_sim_gen.py` writes; the node keeps its ShNodeId.
- **One top-state enum.** `LocalControlTopState` is the twin of
  `gw2.lc.top.state` 000: `Monitor` is gone and `Standby` is in, so a
  consumer reads one enum for the local control whatever runs. Each
  heating machine lists its own states: the Nolan machine has no
  `UsingNonElectricBackup`, and neither has `Standby`.
- **Standby is a state, not a machine.** A house is in standby or it is
  not, and moving between the two is new operational params and a
  restart, so a machine toggling `EverythingOff` and `Dormant` reported
  something that does not happen. `StandbyLocalControl` has no
  `transitions` machine: its state is `Standby`, reported once at start,
  and it stays `Standby` while admin holds the tree. Every `WakeUp`
  re-claims the tree and sets the posture.
  `LocalControlStandbyTopState` and `LocalControlStandbyTopEvent` are
  deleted. `enforce_auto_state_consistency` reads a `Standby` local
  control as consistent with every auto state; without that it would
  send `GoDormant` on every check while admin holds the tree
  (`test_relays_boot.py`, `test_local_control_top_machines.py`).
- **A refusing scada ends the stored contract.** `resume_loaded_contract`
  put the leaf ally back in charge of a live stored contract without
  reading `AcceptsDispatch`; the refusal gate sat only on a newly offered
  contract. A scada restarted into standby, or with any other refusal,
  while a contract was live would have handed the tree to the leaf ally.
  It now ends the contract through `process_ally_gives_up`, the path
  the cold-house refusal uses: the contract is terminated, stored and
  flushed, and the LTN gets the terminating heartbeat with the refusal
  reason (`test_startup_contract_load.py`). `test_operating_status.py`
  waits for the scada's tasks to start before it offers a contract; its
  standby rows had offered one before the store was read, and passed
  only because the resume then delivered that offer to the leaf ally.
- **The closure copy** is the tlayouts registry regenerated from sema
  `9ad04ab`, which now carries `gw2.lc.top.state`, so the conformance
  test checks its twin.

## 2026-10-05 — The stored contract loads at start, Monitor and the Nolan cooling machine come out, and a standby house raises no critical-zone-cold (OPS-392)

Four steps toward a Nolan house running a heating season on its local
control.

**The startup contract load.** The scada read its stored contract four
seconds into its run. An offer inside those seconds was stored and then
read back: the LTN got the heartbeat again, the leaf ally got the
heartbeat and the contract again, and a contract the ally had already
given up was adopted again from the file. `start_tasks` now loads the
store before any message is processed, and `resume_loaded_contract`
(replacing `initialize_contracts`) does only the sends after the delay,
skipping them when an offer has replaced the loaded contract or the
loaded contract is no longer the live one. The two tests that waited
for the load before offering no longer do.

**Monitor.** `MonitorOnly` is a standby posture, so nothing sent the
`MonitorOnly` / `MonitorAndControl` events and no machine reached the
`Monitor` top state. Both heating machines drop the state and its
transitions, `LocalControlTopEvent` drops the two events, and the
House0 loop loses the guard that skipped control in `Monitor`. The
value stays in `LocalControlTopState`: `gw1.lc.top.state` 001 is
published.

**The cooling machine.** `NolanBufferOnlyCoolingTou` was a port of the
summer loop with no state machine, its schedule and held circuits in
constants, and a paced sequence that kept commanding after the tree was
taken. The module and its tests are removed; a Nolan layout out of
standby authoring `Cooling` raises `NotImplementedError` at the loader,
naming the summer loop in `starter-scripts`. The Nolan test fixture
authors `Heating`, as every generated house does, and the
required-node crash test rides the heating machine.

**The cold watch in standby.** A standby house may be unheated on
purpose, so paging on-call for a cold critical zone there is noise. The
watch reads `Standby` from the ops params and raises no
`critical-zone-cold`; `zone-freezing` is raised as before.

**Two contract fixes found on the way.** `load_heartbeat` took any
stored scada heartbeat whose contract had not ended as the live one, so
a contract the ally had given up came back after a restart; a heartbeat
in a done state is now kept as `prev` and not loaded. And
`dispatch_contract_live` sent the leaf ally the contract twice from
`LocalControl`, once inside the transition and once after it; the
transition is now the only sender on that path.

Tests: `test_startup_contract_load.py`,
`test_local_control_top_machines.py`, `test_local_control_nolan.py`,
`test_cold_handling.py`, `test_machine_state_announce.py`.

## 2026-10-05 — One cold-house judgment for every family, a cold-watch actor with its latch and glitches, and zones judged through their primary circuit, the water store as its own word, and circuits looked up rather than named by position (OPS-392; `44b79f58`)

`actors/hydronic/cold.py` holds a new tier, `ColdJudgmentNode`, between
the shared hydronic tier and both family tiers; `is_system_cold` and
`refresh_setpoints_at_onpeak_start` move into it from
`hydronic/shared.py`. A critical zone is cold 2 °F or more under its
setpoint (the comparison read 1 °F). A zone is judged through its
primary circuit: that circuit's `TempChannelName`,
`SetpointChannelName`, `SetpointSource`, and the heat-call channel
found by its whitewire. A `FromThermostat` circuit keeps the
on-peak-start rule; a `Learned` circuit is cold only while calling,
against the last value its setpoint channel carried, which the scada
keeps in `recorded-setpoints.json` in its data directory
(`gw.recorded.setpoints`, now a sema word, so it leaves the conformance
test's no-word list). `zone_channels` in `hydronic/shared.py` had no
other caller and is deleted. The circuit's heat-call lookup lives on
`HydronicLayout` as `heat_call_channel`.
`ColdWatch`, a new actor at the `cold-watch` core node, extends the
tier and calls `cold_watch` once a minute on its own loop; it learns
"in backup" from the local control's top state through
`MachineStateSubscribe`. Five minutes cold raises the Critical glitch
`critical-zone-cold`. Five minutes cold with the stores empty (the
buffer, and the store too when `SeasonalStorageMode` is AllTanks;
`stores_empty` in `cold.py`) sends the scada the in-process
`BreakServiceContract`, once per cold spell. An hour still cold in
backup raises `still-cold-in-backup`, and a circuit under 40 °F raises
`zone-freezing`. A scada holding a dispatch contract handles the break:
it sets `AcceptsDispatch` false with `ServiceContractBroken` in the
params it runs, writes its operational-params file (temp file and
rename), reports the operating status and ends the contract through
`process_ally_gives_up`. A scada holding no contract changes nothing.
`is_buffer_empty`, `is_storage_empty` and `usable_kwh` move unchanged
from `House0Hydronic` to `HydronicNode`, since they read only shared
data. House0's own move to backup is unchanged. The House0 leaf allies'
in-loop cold give-ups are removed, because the watch ends a contract for
cold. At an offer they decline through `declines_offer_for_cold` in
`cold.py`: a house cold now with its stores empty gives up, as before,
and latches nothing. **Why:** a cold house said
nothing. House0 moved to backup without a glitch, and only with its
stores empty; a Nolan house had no cold handling at all; and at a
learned-setpoint house the judgment went quiet in the cases it exists
for, a restart inside a long heat call and a setpoint the generator had
withdrawn. A house cold under a dispatch contract with heat still in
its stores can keep the contract; cold with the stores empty, it has
broken it, and a person looks before it takes dispatch again. The
refusal is written to
the params file because that file is the only thing a restart reads,
and the latch has to outlive one. The watch is its own actor because a
watch inside a local control's loop runs only while that local control
is the one selected, and it reads circuits because the thermistor and
the setpoint belong to a thermostat, of which a zone can have two
(spruce's living room); names built from a zone's index judged a
Honeywell house on the GridWorks thermistor instead of the reading the
thermostat acts on.
gwsproto mirrors sema `ec35d40`: `ColdWatch` in `gw1.actor.class` 014;
`gw1.hvac.zone` carries `PrimaryCircuitPosition` and no
`TempChannelName`; `gw1.zone.call.circuit` carries `Name`,
`SetpointChannelName`, `TempChannelName` and axiom 3; `gw.hydronic`
axiom 2 b and c and axioms 3 and 4; both layout words take the
`cold-watch` core pair, `CircuitTempChannelResolution`,
`CircuitSetpointChannel` and `ReadThermostatChannels`, whose bodies
live in `type_helpers/circuit_channel_axioms.py`
(`zone_temp_channel_resolution.py` is deleted). `CoreNodeNames` gains
`cold_watch`. The three sim layout fixtures and the two House0 sim
params fixtures are the regenerated tlayouts outputs.
Tests: `test_cold_handling.py` (in-process, both families, the Nolan
two-circuit living room), `test_cold_handling_live.py` (a running scada
of each family with the watch on its own loop), rejecting tests for
each new axiom and `test_recorded_setpoints.py`; the cold cases leave
`test_hydronic_shared.py`. The two "circuits required" layout tests now
expect `gw.hydronic` axiom 3, which refuses an empty circuit list.
`scada_data.py`'s two late imports move to the top (ruff E402).
gwsproto mirrors sema `2a222f6`: the new `WaterStore` (`gw.water.store`
000, `TotalStoreTanks` 1 to 6) and `gw.hydronic` carrying it as the
optional `WaterStore` in place of `TotalStoreTanks`; `gw.nolan.layout`
axiom 9 and `gw.house0.layout` axiom 37 require it; the store-tank-temps
axioms count its tanks. The RequiredActuators check in each layout word no longer
refuses an empty circuit list, which `gw.hydronic` axiom 3 already
refuses. `HydronicLayout.total_store_tanks` reads the word's count, 0
when there is no water store, and no longer repeats the 1-to-6 bound.
The vendored `sema_closure/registry.yaml` and the three sim layout
fixtures are the regenerated tlayouts outputs. **Why:** a store is not
always water tanks (a fall layout stores heat in a cement slab), so the
scada does not assume tanks exist; the count belongs to a word that a
layout includes only when its store is water tanks.
Circuits are looked up, not named by position. The relay lookups and the
four zone-relay commands in `hydronic/shared.py` (and their
`ProceduralHost` signatures) take a `ZoneCallCircuit` and read its
`FailsafeRelayNode` / `OpsRelayNode`. The dist-pump doctor loops over
`ZoneCallCircuits`, and the dist-pump monitor reads each circuit's
heat-call channel through `HydronicLayout.heat_call_channel`. House0
local control's dist-pump recovery check requires only `dist-010v`,
since the circuits' relays are required actuators. The relay actor's
non-I2C branch takes the stat relay names from the circuits. **Why:**
`zone{i}-…` names built from a zone's index miss a zone's second circuit
(spruce's `living-rm-fancoil`, circuit 5 serving zone 2) and break when
a circuit's place differs from its zone's. Tests: the monitor reads a
call on that circuit, the doctor commands every circuit's relays, and
`test_hydronic_shared.py` runs the commands over every circuit on the
House0 and Nolan sim pairs.
The dist-pump doctor's "No zones found" guard is deleted, since
`gw.hydronic` requires a zone. Unused imports leave `tou_base.py`,
`store_pump_monitor.py` and `leaf_ally/house0/all_tanks.py`.

## 2026-10-04 — The Nolan sim deed fixture is ValidatedSimulatedAsset again (OPS-392; `387e42df`)

`tests/config/gw.nolan.ta.deed.json` goes back to
`ValidatedSimulatedAsset`, formatted as the other deed fixtures are.
**Why:** `d1362178` committed it as one line reading
`ValidatedRealAssetIncorrectGps`. While that change was being written,
an intermediate `ScadaLiveTest` pointed the settings' deed path at the
fixture itself, and an operating-status test that rewrites the deed
wrote through to it; the committed helper copies the deed into the
test's config dir, so no test reaches the fixture now.

## 2026-10-04 — A deed binds only the layout's own terminal asset (OPS-392; `d1362178`)

`ScadaAppInterface.ta_deed` returns the deed on file only when its
`TaId` is the layout's TerminalAsset GNodeId; `deed_on_file` is the file
as read. A deed naming another terminal asset is no deed: the scada is
UnValidated, refuses every LTN contract offer, does not send the deed,
and its startup announcement carries a Warning glitch
`ta-deed-wrong-asset` with both ids and aliases in place of
`no-ta-deed`. The Nolan sim deed fixture's `TaId` becomes its layout's
TerminalAsset GNodeId. `ScadaLiveTest` copies the fixture deed issued
to the test layout's terminal asset over the seeded Nolan one, so a
House0 test runs on its own deed. Tests in
`tests/actors/test_startup_announcements.py`.
**Why:** the word says `TaId` is the terminal asset's GNodeId, the
anchor the deed binds to, and nothing compared it with the layout: the
Nolan fixture carried an unrelated id and every test still ran
validated. A deed copied to the wrong house would have let that house
trade on another asset's attestation.

## 2026-10-04 — Deed fixtures for the two House0 sim pairs (OPS-392; `b3965939`)

`tests/config/gw.house0.orange.ta.deed.json` and
`gw.house0.willow.ta.deed.json`: a `ValidatedSimulatedAsset` `ta.deed`
for each House0 sim layout, `TaId` and `TaAlias` taken from the layout's
TerminalAsset GNode. **Why:** only the Nolan pair had a deed, so a sim
House0 scada run in dev would be UnValidated and refuse every LTN
contract offer.

## 2026-10-04 — .env-template names no layout paths (OPS-392; `69505959`)

The two `*_PATHS__HARDWARE_LAYOUT` lines leave `.env-template`.
**Why:** they named `tests/config/hardware-layout.json`, which is not in
the repo, and a checkout run that points at fixtures by name skips the
default resolution every box uses (the layout, `operational-params.json`
and `ta-deed.json` side by side in the config folder), which is how a
sim Nolan scada on the dev broker came up with no deed. The laptop's
config folders are seeded with the sim fixtures under the deployed names
instead.

## 2026-10-04 — rwt_f going into a weekend takes the tariff's clock hours on any day; required energy names a missing weather forecast (OPS-392; `7dd5dd57`)

`rwt_f` took its required supply temperature as the `max` over the
forecast hours inside the ops tariff's on-peak windows. From Friday
19:00 to Saturday 06:59 and Saturday 12:00 to 15:59 the 48-hour forecast
holds no such hour that counts, and `max` raised on an empty list on
every main-loop pass. Now, when none counts, the windows' clock hours
count on any day (`ShNodeActor.in_onpeak_clock_hours`).
`compute_required_energy_wh` raises a named `RuntimeError` when it holds
a heating forecast with no weather forecast, at every hour, where it
used to fail with an attribute error only in the evening branch. The
tests pin the clock and run the pass at every hour of every weekday.
**Why:** `2902b3bf` moved `rwt_f` from clock-hour lists (`7-11`,
`16-19`, any day, as `main` and `dev` have it) to the tariff's windows,
which honour weekdays; the any-day fallback gives the weekend the
behaviour `main` has had for two years. The every-hour test exists
because `test_main_loop_pass_survives_the_first_forecast` ran on the
real clock and passed by day and failed by night.

## 2026-10-04 — Standby rows check the command nodes' relays; a listed command-node relay stops the scada at load (OPS-392; `a37c0975`)

Tests only, in `tests/actors/test_relays_boot.py`. The standby rows
(willow, Nolan) and the restore-after-admin test now also wait for the
relays standby does not command: the call relay open after hp-boss's
`TurnOff` (energized on House0's normally-closed wiring, de-energized on
Nolan's normally-open), the 5 V relay closed under the pico cycler with
five-v-boss at rest, and on House0 the two loop relays as the valve's
run to full send has them. A new test boots `ScadaApp` with a params
file whose `EnergizedStandbyRelays` lists a command node's relay, six
cases across both families, and expects the load to raise. **Why:**
standby's claim is that it reaches a command node's relay only through
that node; the tests checked the relays under `n` and hp-boss's state
but not the relays themselves, and the load check was tested only by
calling the function, not through a boot.

## 2026-10-04 — Live test: the pump follows the heat pump through both subscriptions (OPS-392; `679c24cd`)

`tests/actors/test_hp_sensor_live.py` boots the sim Nolan pair with the
heating machine selected and drives the sim power meter: 0 W, 700 W,
0 W, then `hp-odu-pwr` returning no value. At each step it waits for the
`hp-sensor` actor, the state the scada holds, the heating machine's copy
and the secondary pump relay to agree. **Why:** the subscription work
was tested by calling handlers directly; this runs the same chain with
the actors started, covering the subscribe-at-start sends, the hop
through the `LocalControl` loader, and the power meter's real messages.

## 2026-10-04 — NolanBufferOnlyTou's pump follows the hp-sensor state (OPS-392; `f4310252`)

`NolanBufferOnlyTou` subscribes to `hp-sensor` at start, keeps the last
`spruce.hack.hp.state` it was sent (`Unknown` before any), and commands
the secondary pump and iso valve the moment a state arrives: off in
`HpDetectedOff`, on otherwise. `pump_wanted` no longer reads `hp-odu-pwr`
or the traits' power lines. A state that arrives in Dormant or Monitor is
kept and commands nothing; the boot on wake commands the pump by it.
**Why:** the threshold judgment has one owner, `HpSensor`, and the pump
moves on the transition rather than up to a check interval later.

## 2026-10-04 — HpSensor runs the heat-pump threshold machine on forwarded hp-odu power (OPS-392; `625b89ba`)

`HpSensor` subscribes to `hp-odu-pwr` at start and reports
`spruce.hack.hp.state` under `hp-sensor`: `Unknown` at start,
`HpDetectedOn` on a read above the heat pump's on line, `HpDetectedOff`
on a read below its off line, held in between, `Unknown` again on the
channel's flatline, one `SingleMachineState` per transition. The lines
come from the `HP_TRAITS` row for the layout's `hp-odu` device type.
**Why:** the secondary pump has to follow what the unit is doing, not
what the call says, and the latch between the two lines is memory, so
the judgment is a machine with one owner that others subscribe to. A
first read between the lines, with no earlier state to hold, is
`HpDetectedOff`: running the pump when the system is not hot
destratifies the buffer.
`test_a_recovered_meter_channel_reports_on_that_poll` waits for both of
the meter's sends: the meter thread sends to the scada first, so the
scada could hold the value before the send to the derived generator was
recorded, and the test failed about one run in two.

## 2026-10-04 — Channel and machine-state subscriptions: actors ask the scada, the scada forwards (OPS-392; `72ec96ce`)

`actors/in_process_messages.py` holds `ChannelSubscribe` and
`MachineStateSubscribe`. The scada keeps `channel_subscribers` and
`machine_state_subscribers`, raises on a subscription to a channel or
node the layout lacks, and forwards: a subscribed channel's reading as a
`SingleReading` (from `SingleReading` or `SyncedReadings`), its
`ChannelFlatlined` as received, and a node's `SingleMachineState` as
received, with the latest held state sent on subscription. The sieg
loop subscribes to hp-boss at start; `actors/subscription_handler.py`,
the empty `channel_subscriptions` dict and the constructor's hard-coded
sieg-loop entry go. **Why:** the heat-pump threshold machine needs
`hp-odu-pwr` as it arrives and the Nolan pump needs the machine's
states, and neither should poll or reach into another actor. **Why the
node name:** a command node's handle moves with the command tree, so a
handle-keyed subscription would lose hp-boss's states whenever the tree
changes hands; the node name holds under every tree.

## 2026-10-04 — Heat-pump tables sema-typed; a Nolan heat pump with no traits row stops the scada at load; NolanBufferOnlyTou call events a local enum (OPS-392; `ee1d94d8`)

`HP_TRAITS` and `DEFROST_SIGNATURES` are keyed by `AnyDeviceType`
members, their records' watt and second fields take `NonNegativeInt`,
and both tables go through a `TypeAdapter` at import; `HP_TRAITS` also
raises on a row whose off line is not below its on line. `sema_to_dc.check_hp_traits` raises at load when a
`gw.nolan.layout`'s `hp-odu` device type has no row, naming the device
type, the supported heat pumps and the file to add the row to; the
raise in `NolanBufferOnlyTou`'s constructor goes. The heating
machine's call events are `NolanLcBufferOnlyEvent`, a `SemaEnum` local
to the machine and not published in sema, and both of its transition
tables name their triggers and states by enum member. **Why:** these
are interior structures with no published word, and they follow the
sema discipline anyway: typed keys and fields, constants validated at
import, no bare strings for vocabulary-shaped values. **Why the load
check:** the
threshold machine runs under every local-control selection, so a
missing row has to stop the scada before any actor is built, not only
when the heating machine is selected. Adding a heat pump is a code
change, so this is a load check and not a layout axiom.

## 2026-10-04 — HpSensor actor at hp-sensor; gwsproto mirrors gw.nolan.layout axiom 32 and the HpDetected values (OPS-392; `6a7b3238`)

`ActorClass` takes `HpSensor`, and `actors.HpSensor` is the actor at the
`hp-sensor` node, a no-op for now: it subscribes to nothing and reports
nothing. `NolanLayout.check_axiom_32` mirrors HpSensorNode with two
rejecting tests, `HSNN.hp_sensor` names the node, ActuatorLeaves gains
clause c on both layouts, `SpruceHackHpState` takes `HpDetectedOn` /
`HpDetectedOff`, the sema closure takes the tlayouts registry, and the
Nolan test fixture is the regenerated spruce-sim layout. **Why:** the
heat-pump threshold machine reports under `hp-sensor`, and the actor
that will run it is that node, which keeps sensing out of hp-boss. The
loader resolves every layout ActorClass to an actor, so the Nolan
layouts boot only once the class exists. The state values are named
apart from hp-boss's own `HpOn` / `HpOff`, which name the commanded
call.

## 2026-10-04 — gwsproto SpruceHackHpState; the Nolan state-machine enums join the sema closure (OPS-392; `f593b271`)

`gwsproto.enums.SpruceHackHpState` mirrors the staging sema enum
`spruce.hack.hp.state` 000 (`Unknown`, `HpOn`, `HpOff`, default
`Unknown`), and `sema_closure/registry.yaml` takes the regenerated
tlayouts snapshot registry, which now carries it and
`gw1.nolan.lc.buffer.only.state` 000 (twin `NolanLcBufferOnlyState`). **Why:** hp-boss's
heat-pump threshold machine on Nolan layouts reports each transition as
a `SingleMachineState` of this enum; the closure mirror keeps the twin
checked against the vocabulary consumers read.

## 2026-10-04 — NolanBufferOnlyCoolingTou: the Nolan cooling machine selected for BufferOnly only (OPS-392; `ddaa8e64`)

`NolanCoolingTou` becomes `NolanBufferOnlyCoolingTou`, in
`local_control/nolan/buffer_only_cooling_tou.py`. The loader selects it
for a Nolan layout with `ServiceMode` Cooling and `SeasonalStorageMode`
BufferOnly; a Nolan layout authoring AllTanks has no machine in either
service mode and raises at selection
(`test_nolan_all_tanks_selects_no_machine`). The Nolan ops fixture
authors BufferOnly, and the boot-test row for the cooling machine
follows. **Why:** the cooling loop never uses the store, so BufferOnly
is the only storage mode it serves; the name says so, and a Nolan
AllTanks machine is a later machine of its own rather than an alias of
this one.

## 2026-10-04 — Nolan machines in local_control/nolan/; turn_on_hp / turn_off_hp on HydronicNode (OPS-392; `55be2758`)

The two Nolan machines move into `actors/local_control/nolan/`, matching
`house0/`: `nolan.py` becomes `nolan/cooling_tou.py` (`NolanCoolingTou`)
and `nolan_buffer_only_tou.py` becomes `nolan/buffer_only_tou.py`; the
loader and the two test imports follow. `turn_on_hp`, `turn_off_hp` and
the `hp_boss` property move from `House0Node` to `HydronicNode`, renamed
from `turn_on_HP` / `turn_off_HP`; the House0 local controls and leaf
allies call the new names. Standby's hand-built hp-boss `TurnOff` and
`NolanBufferOnlyTou.command_call` call the shared primitives. The cooling
loop's paced sequences become `sequence_hp_on` / `sequence_hp_off`, which
call the primitive for the hp-boss step and keep their order and 15 s
pacing. **Why:** every layout has an hp-boss, so turning the heat pump on
or off is a shared action; one method serves standby, both families'
local controls and the allies, and the cooling loop's async sequences no
longer shadow it with a different signature.

## 2026-10-02 — minor tweak for beech. throwaway (`95ed3027`, merged to main in #579)

Commit title as landed. `actors/derived_generator.py`: the info glitch sent when SyncedReadings
arrive from a tank-module node that is neither buffer nor tankN is
commented out; the early return stays. Beech's new pipe-thermistor
modules `dist` and `sieg` post every 60 s and on every 2000 µV move, and
on main each post was a Glitch to the LTN, about 3,000 a day for the
pair before async captures. A field hotfix off `main`, against the
scada protocol's rule that topic branches cut off `jm/spruce-unlimbo`,
because beech runs main until unlimbo merges in the coming days; the
unlimbo derived-generator handles these nodes through declared
strategies and does not have this branch. No test covers the path.

## 2026-10-01 — NolanBufferOnlyTou: the Nolan heating machine (OPS-392; `6b3e284f` WIP hp boss + `f47e58c1` squash)

`actors/local_control/nolan_buffer_only_tou.py` is new: the buffer-only
heating machine for a Nolan layout, selected by the loader for Nolan +
Heating + BufferOnly. Its states are `gw1.nolan.lc.buffer.only.state`
(Initializing, HpCallOn, HpCallOff, Dormant), each transition reported
as a `SingleMachineState`. The call closes off-peak (ops `Tariff`) while
the buffer band wants charge and opens on-peak or when the band is full;
the band is a latch on buffer depth3 at or above `BufferFullF` and
depth1 below `BufferChargeF`. Either channel older than five minutes
blinds the band: the top machine goes ScadaBlind, the scada-blind node
takes the tree and drives the call on the schedule alone, and both fresh
again re-boots Normal. The postures (zones on their thermostats with the
scada relays open, store circuit closed, secondary pump and iso valve
following hp-odu power with unknown power meaning on) are derived each
check and commanded on change. `actors/hp_boss/` is now a package: the actor
in `hp_boss.py`, and `sensing.py` holding what the scada knows about each
kind of heat pump by hp-odu device type, the `HP_TRAITS` table the Nolan
machine reads and the `DEFROST_SIGNATURES` table House0 reads (moved from
`hydronic/house0.py`; `test_hydronic_house0.py` and
`test_sensor_freshness.py` patch the table where it now lives), with the module note on where the surface is going
(the unit's sensed state, Off / Charging / Defrost, on hp-boss). The traits
table (Samsung AE055 and `SimHpOdu`): the pump thresholds
(500/80 W) and the call-open lead, the time before an on-peak window
opens that the call opens so the compressor has stopped drawing by the
boundary (120 s, provisional until the stop lag is measured; the window
end is not padded); a layout with no row fails construction naming the
device type; `sieg_loop/strat_protect.py` notes that its idle-draw
line and lag are the same heat-pump facts spelled again. GoDormant
parks both machines; WakeUp re-boots, never resumes a call.
`tests/actors/test_local_control_nolan.py` gains the eight heating tests
(selection, the unknown heat pump, boot posture, band latch, call, the
call-open lead, pump, ScadaBlind, dormant and wake) and `test_relays_boot.py` boots the new
row; `tests/named_types/test_operational_params_axioms.py` gains the
rejecting test for the band axiom (charge below full), which the
axiom-coverage test required of the mirror wave. **Why:** the loop that runs a Nolan house through a heating season
is the winter hack on the spruce box as scada behavior, with the same
three rules; the machine's state now rides the snapshot and the journal.

## 2026-09-30 — tests 3 and 6 of the Nolan spoke: standby after admin, the operating status once per change; the contract timing starts with the contract; the buffer band mirror (OPS-392, `72aa0f15` on jm/spruce-unlimbo)

`tests/actors/test_relays_boot.py` gains the standby-after-admin test on
the two Standby rows (willow, nolan): boot to the posture, admin turns
the heat pump on and energizes a relay the ops word does not list,
release; hp-boss is HpOff and the posture is back.
`tests/actors/test_operating_status.py` is new: on each Standby ×
ServiceMode cell the loader selects, the startup status carries the ops
word's facts, a repeated report sends nothing, admin's take and release
move TopState alone, two contracts back to back raise `LtnDispatching`
on the first Active heartbeat and drop it once the second has ended
past the warning window (a Standby cell refuses the offer and sends
nothing), and a swapped deed shows on the next report. The contract's
end and the warning and grace windows are shortened to seconds through
test seams. In `actors/scada.py`, `process_new_contract` (the
end-of-contract timing) now also runs when the scada starts a contract,
not only on the ally's SuitUp. gwsproto's `NolanFamilyParams` gains
`BufferFullF` and `BufferChargeF` with `check_axiom_1` (charge below
full), the Nolan ops fixture authors 130 and 90, and the vendored
closure registry refreshes from the tlayouts snapshot (sema `dev`
`ebde45d`). **Why:** the ally suits up once per wake,
so a contract that follows another back to back had no timing, no
warning to the LTN, and an `LtnDispatching` that never fell; the test
written for the emitter found it.

## 2026-09-30 — the mirror wave: standby, dispatch refusal and the operating status replace actuation authority (OPS-392, `5fd53523` on jm/spruce-unlimbo)

gwsproto mirrors the sema pass on `jm/operating-status`: `ActuationAuthority`
leaves `gw.operational.params` and `layout.lite`; `Standby`,
`StandbyPosture`, `EnergizedStandbyRelays`, `AcceptsDispatch` and
`DispatchRefusalReason` arrive with `check_axiom_3..5`; `layout.lite` 013
drops `ServiceMode` and `SeasonalStorageMode` too; `gw.house.operating.status`,
`gw.standby.posture`, `gw.dispatch.refusal.reason` and
`gw1.nolan.lc.buffer.only.state` get twins; `top.state` is `gw.top.state`.
The three ops fixtures carry the new fields (the Nolan one authors
`ServiceMode` Cooling, the only Nolan machine that exists). The loader
derives the machine from `Standby`, family, storage mode and service mode
and raises on a row it has no machine for; `local_control/standby.py` is
one standby machine for every family on `HydronicNode` (the House0 one is
gone), setting the posture from `EnergizedStandbyRelays` at ActuatorsReady
and on every WakeUp; assembly checks each listed name is a relay the normal
node claims. The LeafAlly wrapper is the one dispatch-refusal gate (the two
gates inside the House0 allies are gone). The scada sends the operating
status after its startup announcements and on every change (top state,
`LtnDispatching` from the first Active heartbeat until no contract has been
active past a completion's warning window); the LTN reads posture, service
and storage mode from it alone and refuses to dispatch until the first one
arrives. The Nolan loop is `NolanCoolingTou` with its review note. Tests:
the boot rows are the selection table with the standby posture asserted on
both families; the axiom and assembly rejections; the refusal gate on both
families and every reason.

**Why:** an authored machine name can disagree with the three facts that
select it, and `layout.lite` carrying the posture facts gave the LTN two
sources that could disagree after a live params update (OPS-392).
The vendored closure registry is refreshed from the regenerated tlayouts
snapshot. Not in this landing: the standby-after-admin and
operating-status-emission tests.

## 2026-09-28 — sieg valve: the measured positions of maple's valve

The valve's constants were guesses: a 100 s range, keep onset at 26 s
and keep complete at 82 s. The full travels of the four 2026-09-28
maple windows measure them from the two flow meters: keep onset about
26 s, keep complete about 56 s, the keep stop about 94 s, with a 4 s
answer lag in the meters taken out. `FULL_RANGE_S` and `t2` change;
`t2` sets the "just keep" park of HpStartingUp, which now waits where
the flow has just become fully kept rather than 26 s further on. The
numbers are one valve's and belong in the layout as parameters; the
comment says so. The older admin-row test, superseded by
`test_admin_sieg_row.py` in the previous commit and still expecting
the old offers, is removed; its one case the new file lacked, that the
loop's two relays offer nothing, moves there.

## 2026-09-28 — admin panel: the sieg row offers the two commands the valve can use

The panel draws two command buttons per row, and the sieg row mid-travel
offered all three `MoveSiegValve` commands, so StopValve took the third
slot and never appeared; the Action cell, 25 characters wide, also cut
"MoveToFullSend / StopValve" to 25. The row now offers what the valve can
usefully do from its observed state: at a stop, the move to the other
stop; in a steady blend, both moves; travelling, StopValve and the move
to the other stop, since the motor is already headed for this one. The
Action cell joins commands with a bare slash so the longest pair fits.
`test_admin_sieg_row.py` pins the offers per state on the willow
layout. Found on the first maple StopValve window, 2026-09-28.

## 2026-09-28 — sieg-loop takes StopValve: stop the motor mid-travel and hold the blend (`798c7f22`)

Three maple windows on 2026-09-28 showed the valve's flow settling 24 to
31 s before a 110 s run ends and the opening leg not moving for the first
30 s, and a full run restarted from mid-travel overshooting the flow by
84 s of motor. Finding the valve's real stops needs a command that stops
the motor where it is. `move.sieg.valve` 001 (staging, in sema) adds
`StopValve`; the gwsproto twin follows to 001. The valve records which
command cancelled its run (`SiegValve.stopping`), so a stop and a new move
are told apart explicitly: a stop settles `keep_seconds` from the clock,
lands on SteadyBlend (or a stop), commands the hold under the stop's
TriggerId and waits on the relay's report; the cut-short run reports
under its own id first. With the motor at rest a stop acks and reports
the state as it stands. The loop's dispatch is an explicit three-way with
an unknown value raising; the scada command table maps StopValve to
SteadyBlend; the `sieg-view` strip prints `keep=<s>` after the state.
Tests first (red then green), full suite 1244 passed. Left as is: the
panel offers StopValve at a stop, and a stop arriving before the run
starts or after the motor stops is treated as "at rest".

## 2026-09-28 — power meter creates transactive-power; boot holds every derived creator to its claim (OPS-392, `eae6078e` on jm/spruce-unlimbo)

Round five at maple showed `transactive-power` with no value in the
snapshot and absent from both reports: the layout names `power-meter`
its creator and the meter computes the aggregate for `PowerWatts`, but
nothing sent a reading on the channel. `report_aggregated_power_w` now
sends a `SingleReading` on `transactive-power` to the scada beside each
`PowerWatts`, and the aggregate reports on the 300 s boundary of the
transactive inputs' capture period as well as on change, so the channel
rides the periodic post like the metered inputs. The gap is a class, a
named creator nothing checks, so `ScadaApp.assert_derived_creators`
compares each creating actor's `derived_channels_created()` with the
layout's `CreatedByNodeName`s after the actors load and refuses a layout
with an unclaimed channel or an undeclared claim; parametrized over the
orange, willow and nolan fixtures with one negative case. The derived
generator's init raise on an unknown strategy stays.

## 2026-09-27 — power meter reports on the period boundary (OPS-392, `b9679d4e` on jm/spruce-unlimbo)

The meter's periodic report was due CapturePeriodS after a channel's
last report, so the 300 s channels posted at a boot-relative moment
(18:32:56, 18:37:56, 18:42:56 at maple's round-five window) and the
zone heat-calls, whose periodic emission rides the meter's post, ran 176
s behind the five-minute boundary. A channel's periodic report is now
due when the wall clock crosses the next multiple of its CapturePeriodS,
so every channel on one period posts together at the top of that
period, in one synced reading to the scada and one to the derived
generator. Test: with a patched clock, a channel reported 10 s past a
boundary is not due at 290 s and is due at 301 s, then again at 600 s.

## 2026-09-27 — derived generator takes a flow pico's channel readings; axiom 8 twin requires the four sieg channels (OPS-392, `92b4e5d1` on jm/spruce-unlimbo)

A hall flow pico posts its gpm to the derived generator as
`channel.readings`, a list per channel, and the generator matched only
`single.reading` and `synced.readings`, so every hall flow post it was
sent went nowhere. The simulated houses never showed it: a sim sensor
posts synced readings. At beech the derived `sieg-send-flow` fired only
when the primary BTU meter posted, with `sieg-flow` read from the
scada's cache; at maple the identity over `sieg-send` would never have
fired and `primary-flow` never summed. The generator now takes each
reading of a `channel.readings` in order, as a single reading. Test: a
primary-flow list from the flow pico node fires the difference once per
reading, on orange.

The sema word `gw.house0.layout` 000 axiom 8 names `sieg-cold`,
`sieg-hot`, `sieg-flow` and `sieg-send-flow`, each in DataChannels or
DerivedChannels; the gwsproto twin checked only the first and third, so
a layout the registry rejects could load on the scada. The twin now
mirrors the word. Test: a fixture stripped of `sieg-send-flow` from both
lists is rejected, on willow (measures it) and orange (derives it).

## 2026-09-27 — derived generator feeds its own readings onward; identity passes a flow through (OPS-392, `3f301321` on jm/spruce-unlimbo)

Maple's send-line pico posts as `sieg-send`, so its layout makes
`sieg-send-flow` an identity DerivedChannel over that channel and
`primary-flow` a sum over the identity (basic-sieg change 4d). Two
things stood in the way. `handle_identity` ran every input through the
temperature converter, which raises on a flow; a reading whose encoding
is the channel's OutputUnit now passes through unchanged. And the
generator sent its outputs only to the scada, so a derived channel with
a derived input never fired; every handler now emits through
`emit_derived`, which sends to the scada and then dispatches the reading
to the derived channels that take it, the same per-channel lookup a
device reading gets. The sum and difference registration checks compare
encodings through the GpmTimes100 = GpmX100 pairing, since a
DataChannel's unit is a TelemetryName and a DerivedChannel's a Unit.
Heat-call keeps its own dispatch. Tests: identity passes a GpmTimes100
reading through; one primary-flow reading fires an identity and a sum
over that identity.

## 2026-09-27 — one full report per command, folded at the command nodes (OPS-392, `e4bd4b77` on jm/spruce-unlimbo)

The scada keys its recent full reports by TriggerId, so the
control-hierarchy rule that every actuator reports straight to the scada
would have a relay's report and its folding boss's collide under one id,
and under admin the relay's report went to the panel and never to the
journal. The rule now (control-hierarchy "One full report per command,
folded at the command nodes"): a report goes to the commander when the
commander is an interior command node, which folds it into its own under
the command's id, else to the scada. `command_reply` carries the class
set and `report_destination`; the relay routes both its GPIO and I2C
reports through it; the pico-cycler and five-v-boss fold their relay's
atomics into the cycle's or hold's report; hp-boss passes the command's
id to the call relay, keeps its own transitions as atomics, folds the
relay's report and sends one report to the scada, minting an id for its
boot open and the start timeout. Every command node now takes its
relay's ack silently and glitches a nack as an Error (`relay_nack`).
Tests: a relay under admin reports to the scada; the cycler's, the
hold's and hp-boss's reports carry the relay's atomics; one nack test
per node.

## 2026-09-27 — sieg loop confirms its relay moves and reports every move in full (OPS-392, `7c3b5531` on jm/spruce-unlimbo)

basic-sieg change 4c, second item. The loop's two relays answered it
with a dispatch ack and a full report, and the loop logged both as
unexpected; a nack was invisible, and an automatic move left no full
report at all. Now every move carries one TriggerId, the commander's
when commanded and one the loop mints when automatic; the two relay
commands ride under it; the loop waits for both relays' full reports
before the motor clock starts (five seconds on the scada's clock, then a
warning glitch and the clock starts anyway, since enforcement below the
loop keeps retrying a failed write); a nack ends the move with an error
glitch; and when the motor stops one `fsm.full.report` goes to the scada
with the relays' atomics and the loop's own under that id. The
choreography on House0Hydronic takes the id as a required argument.
Tests in `tests/actors/test_sieg_loop.py`: the capture helper answers
relay commands as a relay would, and new tests cover the shared id, the
folded report, a nack, a silent relay, and an automatic move's report.

## 2026-09-27 — every direct boss boots its relays: hp-boss opens the call relay, local control discharges the store (OPS-392, `6296ec89` on jm/spruce-unlimbo)

basic-sieg change 4c, first item. On a Krida board a relay actor's boot
adoption stays Unknown and writes nothing to the bus, so a relay asserts
a posture only when its boss commands one. At maple on 2026-09-25
`hp-scada-ops-relay` and `charge-discharge-relay` sent nothing at boot:
hp-boss started by reporting HpOff without commanding its relay, and
local control's `initialize_actuators` excluded the store relay in
AllTanks mode for no recorded reason. `HpBoss.start` now commands
OpenRelay beside the HpOff report (the relay defers the command until
its boot adoption completes), and the AllTanks exclusion is gone: local
control always boots the store relay to DischargeStore, which on House0
is iso valve open and valved to discharge, the posture every fallback
commands; AllTanks re-commands ChargeStore at its first state decision.
Test first, `tests/actors/test_relays_boot.py`: a 1-wise covering of
the axes (three House0 local-control strategies, both loop strategies,
both House0 layouts) in three live boots plus Nolan, each asserting
every relay leaves Unknown within ten seconds; two House0 rows failed
before the fix on exactly those two relays. The hp-boss boot test now
expects the OpenRelay command.

## 2026-09-26 — relay actor reports its energization as a channel reading (OPS-392, `c32108bd` on jm/spruce-unlimbo)

basic-sieg change 4b. Since the Krida multiplexer went, the per-relay
actor sent only `SingleMachineState`, so every relay's `RelayState`
channel read no value on the strip and in the journal's readings
tables, the loop's two relays included (maple, 2026-09-25). `send_state`
in `actors/relay.py` now also sends a `SingleReading` on the relay's
channel, 1 energized and 0 de-energized, with the same time as the
state, wherever it sends the state: the boot report after adoption,
each confirmed command, each verify pass. Unknown still sends neither.
The scada already forwards relay readings to the admin panel. Tests
first: the House0 sim rig asserts a reading beside every state after
each command and none while Unknown
(`test_house0_relay_reports_its_energization_as_a_reading`); the Nolan
readback rig asserts the boot reading (`test_por_boot_adopts_deenergized`).

## 2026-09-26 — secondary scada resends its readings when its link to primary scada goes active (OPS-392, `183c3759` on jm/spruce-unlimbo)

basic-sieg change 4a. scada2's readings travel to the scada as
`SyncedReadings` at QoS 0 with no ack, so a report the scada is not
ready for is gone, and after a scada restart or a link bounce the scada
had no `hp-lwt` / `hp-ewt` until the next change past the delta or the
next capture, up to five minutes (maple, 2026-09-25: first `hp-lwt`
exactly 300 s after boot). `SecondaryScada.forward_synced_readings` now
keeps the latest reading of each channel it has forwarded
(`ForwardedReading`: source node, value, read time), and
`recv_activated` re-sends them, batched by source and read time, every
time the local link goes active, with the original read times so the
scada sees their true age. No ack added: the path flaps. Test first in
`tests/actors/test_secondary_scada.py`: a reading forwarded, the link
forced down and back, the scada holds both channels again with the
original read time within a second; it timed out before the fix.

## 2026-09-25 — Add some debug logging (OPS-392, `2c2350f6` on jm/spruce-unlimbo)

basic-sieg change 4, debug output for the maple test-drives and removed
after them. The loop's log showed its decisions and not the picture they
were made from; in the 2025 season channel values came and went from
the plant's latest values with no record of which or why. `SiegLoop.view`
writes one `sieg-view` line: the valve state, every channel of
`VIEW_CHANNELS` the layout names with its value in the house's units (or
`--`) and the reading's age, `*` on a derived channel, then lift, total
power, and `blind=<reason>` when the strategy is blind. Logged from the
tick and from `report_valve_state`. `blind_reason()` joins the strategy
interface (None by default) and `StratProtect.is_blind` reads it, so the
line and the control state agree by construction. Four tests on the
House0 fixtures. Change 3 (hp-lwt/hp-ewt in the sim layouts) was
already built; the spoke marks it.

## 2026-09-25 — admin panel: only the sieg row offers both stops mid-transition (OPS-392, `bc426922` on jm/spruce-unlimbo)

The panel's `offered_commands` had generalised to "every command whose
result differs from the observed state" for the sieg valve mid-travel,
and five-v-boss, sharing the rule, showed TurnOff and TurnOn together
for the seconds it was turning. The two nodes differ: the sieg loop
takes a move mid-travel, five-v-boss nacks Busy. The rule is back to
the first such command, except for vocabularies in the panel's
`MID_TRANSITION_VOCABULARIES` (today `move.sieg.valve`), which offer
every one. The constant is hand-kept until `gw.command.interface`
carries the fact per vocabulary (basic-sieg "Sema work"). The
five-v-boss row test asserts one button while turning again.

## 2026-09-25 — sieg-loop is a command node: MoveToFullSend / MoveToFullKeep from the boss (OPS-392, `010ec939` on jm/spruce-unlimbo)

basic-sieg change 2, second half. `sieg-loop` joins the command nodes
(`Scada.COMMAND_NODE_CLASSES`, one `move.sieg.valve` vocabulary in
`COMMAND_NODE_INTERFACES`: `MoveToFullSend` → `FullySend`,
`MoveToFullKeep` → `FullyKeep`). The facade's `process_fsm_event`
follows five-v-boss: sender and handle checks, `UnknownEvent` for any
other vocabulary, ack, then a full run of the valve (the whole range
plus the overshoot whatever keep-seconds says, so a command to the stop
the valve is already on re-homes it). A command holds the loop: the
strategies' moves are withheld until the tree changes hands, noticed on
the tick, when the strategy resumes its posture (`resume()` on the
strategy interface). The move's end sends `fsm.full.report` under the
commander's `TriggerId` with one atomic report from the valve state the
command found to the one it left. A run that ends on a stop fires the
reset triggers, so the valve machine reaches `FullySend` / `FullyKeep`
rather than `SteadyBlend`; `valve.py` uses the gwsproto `SiegValveState`
twin in place of a local copy. The admin panel offers every command of a
vocabulary when the observed state is no command's result (a valve
mid-travel; five-v-boss mid-transition now offers both hold commands).
Tests: the admin move acked, run in full and held across ticks with its
report; the hold released when the tree changes hands; mis-sendered,
stale-handle and wrong-type commands moving nothing; the capability
cover; the panel's sieg-loop row at a stop and mid-travel.

## 2026-09-25 — actors/sieg_loop/: the package, HoldFullSend, StratProtect and the valve on the clock (OPS-392, `151bcfc0` on jm/spruce-unlimbo)

basic-sieg change 2, first half. `actors/sieg_loop/` replaces `sieg_loop.py`:
the facade picks the strategy from the ops word once (`strategy.py`:
Standby runs `HoldFullSend` whatever the field says, `LwtControl` is
refused) and owns the valve, the tick, the watchdog pat and the hp-boss
subscription; `valve.py` is the only code addressing relays 14 and 15,
its motor runs timed on `services.clock` with keep-seconds settled from
`now()` when the motor stops, one sleep per travel (sim-time migration
step 2); `hold_full_send.py` makes one move to send after
`ActuatorsReady`; `strat_protect.py` is today's control machine moved
whole. The sieg-loop handle reports the valve state (`sieg.valve.state`,
on change) and the control state no longer rides `single.machine.state`.
`SiegLoopReady` lives in the package (hp-boss imports it; the reverse
import was a cycle). Every `use_sieg_loop` read goes: the tree builders,
the subscription and the actuator dependents key on the layout's
sieg-loop node, HpBoss reads the strategy, standby's relay-14 energize
goes with the loop owning the relay in every mode, and the loader's
bridge and `ScadaData.use_sieg_loop` are deleted. The valve machine
gains the two missing start transitions from a stop (FullyKeep toward
keep, FullySend toward send), which a re-home needs. Tests: HoldFullSend's
one move and nothing after, the Standby selection, LwtControl refused,
a cancelled travel settling from the clock, one valve report per change.

## 2026-09-25 — clock.py: one clock behind services.clock, Wall, Timestep or Manual (OPS-392, `be2a860f` on jm/spruce-unlimbo)

Sim-time migration step 1. `gw_spaceheat/clock.py` holds the abstract
`Clock` (`now`, `now_ms`, `local_now`, `sleep`) with `WallClock`,
`TimestepClock` and `ManualClock` behind it; `sim_time.py` goes, its
paho listener becoming the transport inside `TimestepClock`, whose
`on_step` callback carries the scada's keepalive ping. `ScadaSettings.clock_source`
(Wall, Timestep; default Wall) selects on a box; `Timestep` refuses a
layout with no simulated component. `ScadaAppInterface.clock` is
abstract and both scada apps implement it; the app takes an optional
`clock` so a test can inject a `ManualClock`, the only way onto it.
No actor converts here; the sieg package is the first.

## 2026-09-25 — SiegLoopStrategy replaces UseSiegLoop in gwsproto and the loader (OPS-392, `abfd67e0` on jm/spruce-unlimbo)

The House0 family params twin carries the three-value strategy in place
of the flag, with the enum twin registered. The loader reads the strategy:
`StratProtect` is today's loop control and `HoldFullSend` is today's
no-loop path, so every actor's read is unchanged until the sieg-loop
package takes the reads out; `LwtControl` is refused at load since it is
not built. The pairing check between the flag and a SiegLoop node goes:
the layout word's axiom 3 carries the node unconditionally. The closure
copy mirrors the tlayouts snapshot regenerated on sema `5ca82f8`, which
clears the two conformance rejects the flag left; the five remaining
sweep failures are the pre-existing quantity and unit drifts.

## 2026-09-25 — I2cBus opens the adapter its board record names; gwsproto mirrors axiom 6 SingleBus (OPS-392, `8adfdd00` on jm/spruce-unlimbo)

The bus actor opened `/dev/i2c-1` by literal, so the record's `BusNumber`
was declared and never read; it now takes the record's one `BusList`
entry. The record word holds `BusList` to exactly one entry (sema
`d11ba68`, axiom 6 `SingleBus`), mirrored as `check_axiom_6` with a
reject test, `BusList` required on the twin as on the word (its `[]`
default would fail the axiom), and the closure copy follows the tlayouts
snapshot. One
scada process drives one bus today, stated where the layout is validated
rather than found at boot. Multi-bus layouts are the spruce-settled
`multi-bus-layouts.md` spoke.

## 2026-09-25 — gwsproto SimDeviceType follows sema ab309a2: no SimRelayBank, no SimDac (OPS-392, `7d1723ba` on jm/spruce-unlimbo)

Dropped the two enum values from `SimDeviceType`; both named sim words
that never had a scada actor (a sim relay or DAC is the real word on a
sim board, selected in `I2cBus`). The closure copy is unchanged: neither
word was in the layout closure.

## 2026-09-24 — gwsproto follows sema c6c23ab: no component Enabled, Serve, hubitat words at 001, three axiom mirrors (OPS-392, `41dbb647` on jm/spruce-unlimbo)

**What.** `sema_closure/registry.yaml` follows the tlayouts snapshot and
the three sim pairs in `tests/config` are the regenerated gen output.
`Enabled` leaves the six pico component twins; `WebServerGt` is
gwsproto's own with `Serve` (`scada.py` reads it); `HubitatPollerGt` and
`MakerAPIAttributeGt` are at `001` without `Enabled`, and the poller's
`enabled` reads give way to the layout's `node_disabled` /
`channel_disabled` already beside them. Mirrors: `check_axiom_34` /
`check_axiom_31` `HeatCallChannelBelongsToCircuit`; `check_axiom_28` /
`check_axiom_26` gain the actuator clauses; `check_axiom_6` /
`check_axiom_1` the disabled-input clause. Reject tests for each, and the
disabled-list tests pick a sensor off the meter so the new clauses do
not trip first. The two power-meter tests drop `secondary-pump-pwr`
from the sim-spruce transactive set (six channels, 22350 W nameplate),
and the async test waits for the metered readings as well as the
aggregate, which the driver thread queues first.
`sema validate` OK on `hubitat.poller.gt`, `maker.api.attribute.gt` and
`web.server.component.gt` instances.

**Why.** The layout's disabled lists are the one place a missing sensor
is declared, so a per-component flag saying the same thing is two places
to disagree; the actors already read the lists (`7f629931`). The web
server's flag is a different idea and takes its own name.

## 2026-09-24 — gwsproto mirrors CommandNodeHandles; sim fixtures declare the authored tree (OPS-392, `45a902c6` on jm/spruce-unlimbo)

**What.** `House0Layout.check_axiom_33` and `NolanLayout.check_axiom_30`
mirror the new sema axiom `CommandNodeHandles`; the `n` handle check
leaves `check_axiom_3` / `check_axiom_4`. `sema_closure/registry.yaml`
follows the tlayouts snapshot. The three sim pairs in `tests/config` are
the regenerated gen output with `hp-boss` (and `sieg-loop`) under `auto`
and the fixed relays under their owners. Named-type tests: three reject
tests per word for the new axiom; the twin and stray-leaf mutations
declare their nodes under `auto.hp-boss`.

**Why.** The authored handles are the initial command tree, and until now
they were half claimed by local control (`auto.lc.n.hp-boss`) with two of
the three fixed sub-trees missing. The tree builders already produce the
live shape, so no actor code changes; the live tree the LTN and the panel
see is unchanged.

## 2026-09-24 — 5b7b6d9f update sieg enums (OPS-392, on jm/spruce-unlimbo)

**What.** gwsproto twins of the two published sema enums, `MoveSiegValve`
and `SiegValveState`, exported from `gwsproto/enums`.

**Why.** basic-sieg change 2: `sieg-loop` joins hp-boss and five-v-boss as
a command node so an operator can move the valve from the admin panel
and see where it is.

## 2026-09-24 — 13d5cebe sieg-loop is the one owner of relays 14 and 15

**What.** The `sieg_valve_hold` calls at initialization in local control
(`tou_base.py`) and both leaf allies (`all_tanks.py`, `buffer_only.py`) go.
`test_sieg_loop.py` gains three tests: the loop relays hang under
`sieg-loop` in the auto, admin and rebuilt trees; a boss-side `fsm.event`
to a loop relay fails axiom 2; local control and the leaf ally call none
of the four loop methods at initialization on either sim pair.

**Why.** basic-sieg change 1. Those calls never reached the relays: the
tree hangs relays 14 and 15 under `sieg-loop`, and `fsm.event` axiom 2
rejects a sender that is not the relay's immediate boss, so each call
raised a `ValidationError` the plant swallowed with a "didn't have the
rights" line. Dead by construction, live the day a tree change put the
relays back under the boss. Standby's relay 14 energize stays: it runs
only when the ops word does not use the loop, where no loop owns the
relay.

## 2026-09-24 — 7f629931 Layout disabled lists reach the actors; component Enabled retired

**What.** `HydronicLayout` exposes `DisabledNodeNames` / `DisabledChannelNames`
as typed sets; every sensing actor filters its channels at discovery, a
disabled node's actor is built but idle, the derived generator skips
disabled DerivedChannels, `unreported_channels` and the UnknownChannels
line leave them out; the pico actors and the cycler stop reading
`component.gt.Enabled`. Tests convert `test_pico_disabled.py` to the lists
and pin the sim-pico and zero-flow leaks.

**Why.** Round four showed declared-disabled channels producing
`ChannelFlatlined` every minute, daily quiet-channel warnings and
UnknownChannels lines. The layout word is the one home for "the house
cannot serve this"; the component flag was the same idea one level down
and never stopped the actor being built.

## 2026-09-24 — gwsproto mirrors the heat-pump facts on gw.hydronic (OPS-392, `aca3a111` on jm/spruce-unlimbo)

Closure copy at sema `e54adcd`. `Hydronic` gains `PrimaryPumpOwner`
(`gw.primary.pump.owner`: HeatPump, Scada) and `RefrigerantCycle`
(`gw.refrigerant.cycle`: Single, Cascade), both new gwsproto enums.
House0 `check_axiom_10` and `check_axiom_30` drop the primary-pump relay
pair and `primary-010v`; `check_axiom_31` PrimaryPumpActuators requires
the three nodes and channels under Scada and forbids them under HeatPump;
`check_axiom_32` and Nolan `check_axiom_29` PrimaryPumpRecordAgreement
refuse Scada ownership against a joined record whose pump ships inside
the unit with no override. Rejecting tests for each. The sim fixture
pairs (orange, willow, spruce) regenerated with the two facts; the
`hp_idu` node-name comment states what the indoor unit is without a
compressor claim. Why: the layout now states who owns the primary pump
and what refrigerant cycle the heat pump runs, and a House0 home without
scada-driven primary-pump actuators (maple) must validate.

## 2026-09-24 — gwsproto mirrors ActuatorChannels (OPS-392, `75d67805` on jm/spruce-unlimbo)

`House0Layout.check_axiom_30` and `NolanLayout.check_axiom_28` mirror
sema `ActuatorChannels` (each `RequiredActuators` node has a DataChannel
of its own Name, about and captured by it, with `RelayState` /
`VoltsTimesTen` by actor class), with a rejecting test per clause in
`tests/named_types/`; `check_axiom_8` drops the two hp-loop relays.
Closure copy follows the tlayouts snapshot. Why: the layout is decoded
through gwsproto, so a word edit gwsproto does not mirror is a layout
the field accepts and sema refuses.

## 2026-09-24 — minor: conformance test records the pico params words staged ahead of the firmware; closure copy follows sema `0cf5f28` (OPS-392, `e61089d3` on jm/spruce-unlimbo)

`sema_closure/registry.yaml` is the tlayouts snapshot registry rebuilt
from sema `0cf5f28` (stamp only; `flow.hall.params` is not in the
closure). `KNOWN_TYPE_VERSION_DRIFT` names `async.btu.params`, `flow.hall.params`
and `tank.module.params`: sema stages 110 / 210 / 210 with
`FirmwareCommit` while every pico in the field posts 100 / 200 / 200 and no
firmware stamps a commit; gwsproto tracks the wire and moves up with the
firmware. Why: the test read gwsproto's field-matching versions as drift
to burn down, when the record is sema ahead of hardware.

## 2026-09-24 — add a glitch limit, AND btu meter reports an impluasible or quiet channel as a daily Warning glitch (OPS-392, `208b2769` on jm/spruce-unlimbo)

One commit, two concerns.

**BTU meter.** 
`ApiBtuMeter` drops a `CelsiusTimes100` reading outside
`IMPLAUSIBLE_BELOW_C`..`IMPLAUSIBLE_ABOVE_C` (-40..130 C) from the
`SyncedReadings` it sends, reporting `open-thermistor` naming the
channel, and reports `quiet-channel` when a channel stops arriving while
the pico posts its other channels, beside the `ChannelFlatlined` the
scada already gets each minute; each at most once per channel per day
through `GlitchLimit`. A snapshot with every temperature dropped sends no
readings. Test: `tests/actors/test_btu_open_thermistor.py`. Why: the pico
drops a thermistor at either rail before it posts (`celsius_from_volts`
returns None at ≤0.001 V or ≥3.299 V), so a dead pipe sensor at spruce's
`store-btu` reached the scada as an absent channel and was never named;
one near a rail gets past that guard as an impossible temperature. The
tank module has had the same catch on its rail volts; the BTU meter only
sees converted temperatures.

**Power meter and Hubitat actors.** The power meter's driver thread, the Hubitat web listener and the Hubitat
poller send glitches to the primary scada, which forwards them upstream,
each at most once per key per day (`actors/glitch_limit.py`,
`REPEAT_GLITCH_S`). Warning: the meter's start warnings and start
error (the actor still asks for shutdown), a meter HwUid that differs
from the layout's, meter read warnings (keyed per channel and warning
type), an unreadable or undecodable Hubitat post, a missing or
unconvertible Hubitat attribute (keyed per node, attribute and kind),
and a Hubitat reply that does not decode. Error: a failure building the
meter's `SyncedReadings`, the one site where the scada's own code fails.
The poller reports attribute warnings before it returns the readings, so
a missing attribute is reported even when another converts; it was
dropped whenever any value converted. `HWUidMismatch` and the thread's
`_report_problems` are gone. Tests: `tests/actors/test_field_glitches.py`.
Why: scada reports conditions as glitches, and the meter's read warnings
and the poller's attribute warnings repeat on every read or poll, so as
problem events they were acked and persisted once per read.

## 2026-09-24 — pico actors report a refused, unreadable or unknown-pico post as a daily Warning glitch (OPS-392, `89d3463f` on jm/spruce-unlimbo)

The tank, BTU and flow actors report a post they refuse through
`actors/pico_post_refusal.py`: a Warning glitch whose Summary is the
condition (`params-version`, `refused-post`, `unreadable-post`,
`unknown-pico`) and whose Details name the pico and the cause, at most
once per pico and condition per day (`REFUSED_POST_REPORT_S`). The web
handler runs on the IO loop, so the glitch reaches the actor through
`send_threadsafe` and the actor sends it upstream. Each actor's
`_report_post_error` and the problem event in `_get_text` are gone; the
unknown-pico branches (tank, BTU, both flow params) report instead of only
logging; a BTU snapshot that does not decode reports instead of only
logging; a params handler whose body could not be read stops there instead
of also reporting it as malformed. Tests: `tests/actors/test_pico_post_refusal.py`.
Why: problem events are acked and persisted, and a 110 tank pico's refused
params came once per boot per pico, so beech's pico-cycler reboots turned
into four problem events a minute. A refused post is a field condition,
which the scada reports as a Warning glitch.

## 2026-09-23 — layout words at the axiom tables: closure copy, gwsproto mirrors, sieg names (OPS-392, `847d9ca9` on jm/spruce-unlimbo)

The vendored closure copy follows the tlayouts snapshot built from sema
`9326dde`. `ZoneCallCircuit` carries `EmitterType` (`GwZoneEmitterType`:
`Other`/`RadiantSlab`/`FanCoil`) and an optional `FloorTempChannelName`
in place of `ActuatorKind` and `Role`, whose enums are deleted.
`House0Layout` and `NolanLayout` carry `DisabledNodeNames` and
`DisabledChannelNames`; `RequiredSensing`, `RequiredActuators`,
`CommandNodes` and `BufferTank` match the words' lists, and the new
axioms are mirrored as `check_axiom_<n>` (House0 24–29, Nolan 20–27),
each with a rejecting test. The sieg names live in `House0NodeNames` /
`House0ChannelNames` (with `sieg-hot`), and `backup` / `scada-blind` in
`CoreNodeNames`, since both words require them. The sim fixture pairs
in `tests/config` are regenerated. Why: the scada decodes the layout
through gwsproto, so a word edit that gwsproto does not mirror is a
layout the field accepts and the sema runtime refuses.

## 2026-09-23 — patch small bug in layout gen (GRI-6, `ce05fcd5` on dev)

`layout_gen/flow.py` looked up a flow module's ComponentId under the bound
method `component_display_name` instead of its result, so the alias never
matched the reference layout and every regen minted three fresh ids for the
flow-module components (the BTU meter code calls the method). Found
regenerating beech's production layout on 2026-09-22: sieg-flow, store-flow
and dist-flow2 came back with new ComponentIds while every other id held.
The three call sites now call the method; a test pins a flow module to the
id its reference layout carries. On `jm/flow-component-id-alias` off `dev`,
the branch the boxes run.

## 2026-09-21 — remove some debug glitches (OPS-392, `61919085` on jm/spruce-unlimbo)

The Debug `pico-identity-matches` glitch is gone. A pico posting params that
match the layout now sends nothing; a mismatch still sends a Warning
`Glitch` per differing field, once per scada run (`PicoIdentity.differences`
is unchanged). The match glitch was DEBUG-gated, so a deployed scada never
sent it — in a `--debug` field window it was noise on the upstream stream.
The three `send_debug("pico-identity-matches")` calls go, in
`api_tank_module`, `api_btu_meter` and `api_flow_module`; that orphans the
match helpers `PicoIdentity.first_match`, `matches` and the `match_reported`
state, which go too. `send_debug` stays as a method. Tests updated.

## 2026-09-21 — heat pump accessors and pico channels go unknown when their sensor stops (OPS-392, `b86da812` on jm/spruce-unlimbo)

The rest of the sensor-freshness work after `6e0efaac`.

`lwt()`, `ewt()`, `hp_odu_pwr_w()` and `hp_idu_pwr_w()` returned the last
value whatever its age. They return `None` for a channel the layout lacks
or that `ScadaData.flatlined` calls stale (`ShNodeActor.channel_is_live`),
so `lift_f()` and `total_hp_pwr_w()` do too. This backstops every capturing
actor that sends no `ChannelFlatlined`. `hp_in_defrost()` is the exception:
`False` lets local control and the leaf ally valve the heat pump onto the
store, so a meter lost mid-defrost must not end the defrost. It answers
from `ScadaData.last_real_value`, the latest value or the one a flush
cleared (`last_real_channel_values`); the callers' 20-minute defrost
timeout bounds it. `channel_temperature` is untouched, so zone and tank
readers behave as before.

`ApiBtuMeter` and `ApiTankModule` judged liveness per pico, so a BTU pico
that kept posting flow and dropped a thermistor channel was never noticed
(spruce store pipes, 2026-09-21). Each keeps a `PicoLiveness` per captured
channel, fed by the posts that carry the channel; a channel quiet for 2.5
capture periods gets a `ChannelFlatlined` and no `PicoMissing`, and a
missing pico is not also reported channel by channel. `check_liveness` is
`main`'s check made callable. `SimPicoSource` takes a `without` function
and an `omitted_names` set so a test can drop one channel from the sim
post.

## 2026-09-21 — a lost power meter channel reads as unknown (OPS-392, `6e0efaac` on jm/spruce-unlimbo)

Control code treats `None` from `total_hp_pwr_w()`, `lwt()`, `ewt()` and
`lift_f()` as "unknown", and none of them went to `None` when the sensor
behind it stopped. This commit is the power meter's part. The driver
thread re-sent its last good watts with a fresh read time every capture
period when the eGauge could not be reached, so a meter lost mid-run read
as steady power. It now keeps the monotonic time of each channel's last
read that returned a value; past `power_meter_lost_after_s` (10 s) the
channel's values go to `None`, aggregate power is re-armed if the channel
is transactive, and the scada gets one `ChannelFlatlined`. The first good
read reports on that poll. The sim meter driver gains
`no_value_channel_names` so the loss can be staged; four live tests on
the willow sim cover loss, a short gap, recovery to the scada and the
derived generator, and aggregate power after recovery at the same watts.

For the field check, `SCADA_UNKNOWN_CHANNEL_LOGGING=true` has the scada
log every 15 s which channels have no value and which have one older than
the flatline bound (`ScadaData.unknown_channels`).

## 2026-09-20 — minor (OPS-392, `8f76cf68` on jm/spruce-unlimbo)

The test that goes with `631233c0`, which carried the removal alone:
`test_layout_word_guards_the_loader.py` gives `ops_and_sema_to_dc` a layout
whose identity channel names no creating node, on the Nolan and House0
pairs, and sees `DerivedChannelCreatorResolution` clause a refuse it.

## 2026-09-20 — the loader leaves derived-channel creator existence to the layout word (OPS-392, `631233c0` on jm/spruce-unlimbo)

`HydronicLayout.make_derived_channel` raised when a DerivedChannel's
`CreatedByNodeName` named no node, after the layout word had already
decoded. The words state it (`DerivedChannelCreatorResolution` clause a)
and every load path decodes through the word first, so the raise could
never fire and is removed; the lookup indexes the node map directly. A
load-path test gives `ops_and_sema_to_dc` a layout whose derived channel
names no creating node and sees the word's axiom refuse it; the test is
the entry above, its own commit.

## 2026-09-20 — the loader leaves data-channel node existence to the layout word (OPS-392, `faa4b138` on jm/spruce-unlimbo)

`HydronicLayout.make_channel` raised when a DataChannel's `AboutNodeName`
or `CapturedByNodeName` named no node, after the layout word had already
decoded. The words state it (`DataChannelNodeResolution` clauses a and b)
and every load path decodes through the word first, so the raise could
never fire and is removed; the lookups index the node map directly.
Load-path tests give `ops_and_sema_to_dc` a layout with each field naming
no node and see the word's axiom refuse it.

## 2026-09-20 — a simulated GPIO pin a test can set (OPS-392, `5842c0a9` on jm/spruce-unlimbo)

On a simulated board `GpioSensor.read_pin` returned a constant 1, so no
sim house ever saw an opto input change and the path from pin to derived
`-heat-call` ran only on a real box; the first-reading bug the 2026-09-19
spruce window found could not have been caught locally. `GpioSensor` takes
`sim_pin_value`, read where the constant was and starting at 1, so a sim
house behaves as before until a test or the plant sets it. Live tests on
the Nolan pair drive a zone's pin to calling and back and watch
`zone1-bedrooms-heat-call` follow, and boot a scada with the pin already
calling and see the heat call at boot.

## 2026-09-20 — the loader leaves derived-input existence to the layout word (OPS-392, `e6a27678` on jm/spruce-unlimbo)

`HydronicLayout.validate_derived_channels` checked that every
DerivedChannel input names a channel, after the layout word had already
decoded. The words now state it (`DerivedChannelInputsAcyclic` clause a),
every load path decodes through the word before a data class is built, so
the loop could never fire and is removed. A load-path test gives
`ops_and_sema_to_dc` a layout whose derived input names no channel and
sees the word's axiom refuse it. The strategy-specific checks in the same
method are in no word and stay.

## 2026-09-20 — layout types mirror the four channel axioms (OPS-392, in `3b0412ae` on jm/spruce-unlimbo)

Sema `2f7c0d1` gives both layout words `DerivedChannelCreatorResolution`,
`DataChannelNodeResolution`, `DerivedChannelInputsAcyclic` and
`ChannelNameUniqueness`. `NolanLayout` (16-19) and `House0Layout` (20-23)
take the `check_axiom_<n>` twins, their bodies shared in
`type_helpers/channel_integrity_axioms.py`, and `sema_closure/registry.yaml`
is refreshed from the tlayouts snapshot. One rejecting test per clause in
both layout test files, each mutating the vanilla fixture and matching on
the axiom number anchored at its opening parenthesis, so `Axiom 2` cannot
be satisfied by `Axiom 20`.

## 2026-09-20 — field-window fixes: whitewire heat calls, GPIO first reading, open thermistor glitch, a pico out of service (OPS-392, `3b0412ae` on jm/spruce-unlimbo)

Five things the 2026-09-19 field windows on beech and spruce showed.
`GpioSensor` started `latest_value` at 0 and published on change or at the
300 s capture boundary; the spruce optos are `DigitalZeroIsActive`, so a
zone already calling at boot read 0, matched the initial value, and sent no
`-opto-input` and no derived `-heat-call` for up to five minutes. The values
now start at None and the first reading always publishes, to the scada and
to the derived generator. An open thermistor sits at the pico's 3.3 V rail
and `simple_beta` divided by zero there, raising a `gridworks.event.problem`
on every microvolts post; `ApiTankModule` now sends no temperature for a
depth at or above the rail and one `open-thermistor` Warning glitch per
depth per day (a thermistor left open keeps saying so, a flapping one does
not flood), and the remaining volts-to-temp failure is a
`volts-to-temp-problem` Warning glitch, because glitches are the preferred
report and the error channel should stay quiet. The `no-ta-deed` Warning
went to the LTN without a box-log line, since `Scada` is not a
`ShNodeActor` and builds the glitch itself; it now logs `Warning Glitch:
no-ta-deed` as the actor senders do. A House0 zone's `heat-call` is derived from its `-whitewire-pwr`
channel, which the power meter captures, and the power meter sent its
readings to the scada only, so no whitewire house ever derived a heat call
and `dist_pump_monitor` read nothing; the sim pairs have the same shape and
no test asserted the heat call. The meter thread now also posts a
`SyncedReadings` of the channels that feed the derived generator, from
`report_sampled_telemetry_values`, above the driver, so any meter device
gets it. `HydronicLayout.feeds_derived` counts only DerivedChannels the
derived generator creates: the `transactive-power` channel is the power
meter's own, the generator has no handler for it, and its inputs must not
be sent there. A live test on the willow pair steps the sim meter to 50 W
and back and watches `zone1-main-heat-call` follow.
A pico component's `Enabled` gated only the web routes, so a dead pico
(spruce floor1, bricked by a remote firmware download) was still listed by
the pico-cycler and still reported missing, and the cycler cut the VDC rail
for the whole bank about every 65 s on its account. `Enabled` false now
means out of service: the three pico actors gate their missing report on
it and the cycler leaves the pico out of its list, while the layout keeps
the nodes and channels (`test_pico_disabled.py`, new; executor
`components.md` "A pico out of service").
Tests: `test_gpio_sensor.py` (new),
and additions to `test_power_meter.py`, `test_feeds_derived.py`,
`test_temperature_producers.py` and `test_startup_announcements.py`.

## 2026-09-19 — a scada announces its layout and deed once per run (OPS-392, `dfc35644` on jm/spruce-unlimbo)

A scada's deed state was read only when a contract offer arrived, so a
house with no `ta-deed.json` looked like a validated one until then, and
`layout.lite` went up only when an LTN activated the link, so a window with
no LTN recorded neither. `Scada.announce_at_first_broker_link` waits until
the upstream link can carry a publish (`active` or `awaiting_peer`) and
then calls `send_startup_announcements` once for the run: `layout.lite`,
and the home's `ta.deed` as its own message or a `no-ta-deed` Warning
glitch when there is none. `ScadaAppInterface.ta_deed` is the one read of
the deed file and `validation_state` derives from it;
`upstream_is_send_capable` is the app's typed view of the link state.

## 2026-09-19 — a matching pico identity says so at DEBUG (OPS-392, `7e8c53e2` on jm/spruce-unlimbo)

The pico identity check warned on a difference and was silent otherwise, so
in a field window a pico that matched, a pico that never posted params and
a sim component with no identity all looked the same in the capture.
`SHNodeActor.send_debug` sends a `Glitch` of `LogLevel.Debug` only while
the scada's logger is enabled for DEBUG, so a deployed scada at its default
level sends none. Each pico actor's `check_pico_identity` sends
`pico-identity-matches` once per scada run when a post matches the layout;
`PicoIdentity.first_match` holds the once.

## 2026-09-18 — layout twins check every circuit's whitewire channel and heat call (OPS-539, `cd34f5ef` on jm/spruce-unlimbo)

A layout could lose a circuit's heat call, or name a whitewire channel
that does not exist, and still decode: the House0 twin checked heat calls
per zone by constructed name, and the Nolan twin did not check them at all.
Both twins now mirror the sema words' `CircuitWhitewireChannelResolution`
(Nolan 14, House0 19) and `CircuitHeatCallChannel` (Nolan 15; House0 4,
replacing `ZoneHeatCallChannel`) through one shared axiom body each, with a
test per axiom that a broken layout fails to decode. The vendored closure
refreshes with the tlayouts snapshot.

## 2026-09-18 — DeviceType is the enum on the gwsproto twins (OPS-539, `b9b57467` on jm/spruce-unlimbo)

The sema words leave `DeviceType` an open `pascal.case` string so other
organizations can use the schemas. Inside this repo every value comes from
the two closed lists we own (`gw1.device.type`, `gw1.sim.device.type`), and
the only checks were at authoring points and string equality at bind time,
so a stale name bound to nothing and failed late in the loader.
`DeviceComponentBase` and the five device-type record twins now type the
field `AnyDeviceType` (`DeviceType | SimDeviceType`), so a stale name raises
at construction. The two enums lose their `default()` override: with it,
`GwStrEnum._missing_` turned an unknown name into `EgaugePowerMeter` instead
of raising. The union keeps the two sema words apart, as the conformance
test's value-drift check requires. Wire output is unchanged.
`SimDeviceType` gains `SimDac` with sema's `gw1.sim.device.type`, and the
vendored closure refreshes with the tlayouts snapshot.

## 2026-09-18 — pico twins enforce every sema axiom (OPS-539, `2bdbd681` on jm/spruce-unlimbo)

Two gaps between the pico component twins and their words. The tank-module
twins (`PicoTankModuleComponentGt`, `SimPicoTankModuleComponentGt`) carried
`check_axiom_3` (SensorOrderPermutation) without the `@model_validator`
decorator, so it never ran and a layout with a non-permutation
`SensorOrder` loaded. The BTU twins follow the words' new axioms: axiom 1
`ReadCtVoltageIffCtVoltsDelta` (the real twin's former `check_axiom_2`) and
axiom 2 `ReadCtVoltageIffCtChannelName`, on the real and the sim twin alike.
The vendored layout closure refreshes with the tlayouts snapshot. Each
validator has a test.

## 2026-09-18 — Delete the boiler-scada-ops-relay name (OPS-539, `cf39238b` on jm/spruce-unlimbo)

A reserved-slot name from the 2024 House0 design (Krida position 10) that
never got a relay wired, a node, a generator row or a caller; the fleet's
boiler is on relay 8 alone. `House0NodeNames.boiler_scada_ops`,
`House0ChannelNames.boiler_scada_ops_relay_state` and
`HydronicLayout.boiler_scada_ops` go together. The name returns with a
generator row and a caller if a house gets a direct boiler-call relay.

## 2026-09-18 — The LTN snapshot log and the dashboard read temperatures through Temperature (OPS-539, `7abe964c` on jm/spruce-unlimbo)

Every temperature DataChannel is `CelsiusTimes100` since `9a8372e2`, and two
LTN displays still recognised temperatures by hand-kept lists of the
`x1000` encodings, so they showed raw integers.

- `Ltn.snapshot_str` converted `WaterTempCTimes1000` alone, with its own
  arithmetic. It builds a `Temperature` through the channel registry and
  prints `.f` or `.c` by the `c_to_f` setting; a channel whose encoding is
  not a temperature prints raw, as before.
- The dashboard's `OddsAndEnds` kept a list that lacked `CelsiusTimes100`.
  It constructs a `Temperature` and falls back to the raw display when the
  encoding is not one. `Temperature`'s own construction is the one test of
  "is this encoding a temperature", so the next encoding needs no display
  edit. `channels/channel.py` keeps its list: it raises on a channel
  configured as a temperature that is not one, which is a different job.
- `Temperature.c` beside `.f`, for the Celsius log line.
- First tests of both displays (`tests/actors/test_ltn_temperature_display.py`):
  the snapshot line on all three sim pairs in both settings, the table in
  four encodings, and a non-temperature reading staying raw.

## 2026-09-18 — Pico actors hold a params post's board and MicroPython version against the layout (OPS-539, `73a26728` on jm/spruce-unlimbo)

The tank and BTU params posts carry `PicoBoardVariant` and
`MicropythonVersion`, and the actors echoed them back unread, so a wrong
board in a layout was never noticed. The layout value is what the house
was provisioned with; the scada reports a difference and never writes it.

- `actors/pico_identity.py`: `PicoIdentity` holds the component's two
  values and returns each difference from a post once per scada run (picos
  re-post params at every boot and the pico-cycler reboots them). A layout
  that states no `MicropythonVersion` holds the post to none, which is
  every gen today. Pure, like `PicoLiveness`.
- The tank, BTU and flow actors queue an accepted params post to
  themselves (`send_threadsafe`, as readings already travel) and
  `process_message` sends a Warning `Glitch` per difference
  (`ShNodeActor.send_warning`). The web handler runs off the proactor
  thread, so nothing is sent from it. The pico gets its params answer
  either way; identity is still the `HwUid`. A sim pico component carries
  no board and is held to nothing.
- The BTU component twin is `use_enum_values=True`, so the actor restates
  its board value as the enum before comparing.
- `FlowHallParams` is a gwsproto twin of `flow.hall.params` 200 (`sema
  validate` OK). The flow actor answers a 200 post in 200 and checks its
  identity; a 101 post, which is what deployed flow firmware sends, is
  answered in 101 through the actor's local `FlowHallParams101` and
  checked for nothing. `flow.reed.params` has no version that carries
  identity.
- `ApiFlowModule` read `component.gt.ConfigList` at construction, which
  the flow component word and twin do not carry, so it raised on every
  House0 deployment layout; no fixture booted the actor, so the suite
  never saw it. The two channel checks that used it are deleted: the gpm
  channel's tuning and the hz channel are both already looked up earlier
  in construction, and the actor reads no hz tuning.
- First tests of the three params handlers and the flow actor's boot
  (`tests/actors/test_pico_identity.py`): sim layouts with one component
  restated as the word it simulates, and a House0 pair with `dist-flow`
  read by a hall flow pico.

## 2026-09-18 — HVAC zones require TempChannelName; ZoneTempChannelResolution on both layout twins (OPS-539, `9a8372e2` on jm/spruce-unlimbo)

The tlayouts snapshot regenerated at sema `8bc9fc4`, and the vendored
closure copy moves with it in the same wave.

- `sema_closure/registry.yaml` is the regenerated snapshot registry.
- `HvacZone.TempChannelName` is required (`Optional` dropped); `house0_layout.py`
  and `nolan_layout.py` each gain `ZoneTempChannelResolution`
  (`check_axiom_18` / `check_axiom_13`) over one shared body
  (`type_helpers/zone_temp_channel_resolution.py`); `hydronic.py` drops its
  now-subsumed axiom 3 (`LearnedNeedsTempChannel`). `is_system_cold` loses
  its "names no temperature channel" branch — every zone names one now.
- The three sim pairs in `tests/config` are the regenerated gen output:
  temperature DataChannels in `CelsiusTimes100` with capture deltas scaled
  to match, and the Nolan pair carrying a `-set` DerivedChannel per zone in
  `FahrenheitX100`. `test_hydronic_shared.py` states degrees F through the
  registry so the cold-judgment tests hold in any encoding, and the Nolan
  test asserts the `-set` channel where it used to assert its absence.

## 2026-09-18 — ApiBtuMeter runs over a sim pico BTU component (OPS-539, `43a5ece9` on jm/spruce-unlimbo)

The sim pairs ran the real tank actor over a sim pico but stood a generic
`SimSensorActor` in for every BTU meter, so `ApiBtuMeter`'s own code path
had no fixture that booted it.

- `SimPicoSource` moves to `actors/sim_pico_source.py` and holds the one
  fixed reading its actor built it with (`MicroVolts` or
  `MultichannelSnapshot`); the schedule (capture period, `SimLifeS`,
  `SimRebootS`, the vdc relay) is unchanged and the tank actor builds its
  microvolt profile as before.
- `ApiBtuMeter` accepts `SimPicoBtuMeterComponent` (new data class; device
  type `SimSensor`) and runs the source the way the tank actor does,
  posting a standing snapshot to itself: 4 gpm, both pipes 50 C, the values
  the sim sensor gave those channels, plus zero CT volts when the meter
  reads a CT.
- The pico cycler tracks a sim BTU pico by its `HwUid`.
- `tests/config/gw.nolan.layout.json` is the regenerated spruce-sim output:
  its four BTU meters are the sim word under `ApiBtuMeter`. The BTU
  producer test boots that fixture and drops its swapped-in component.

## 2026-09-18 — Temperature producers emit by their channel's declared encoding (OPS-539, `5a30da67` on jm/spruce-unlimbo)

A channel's `TelemetryName` declares what its producer emits, and most
producers never read it: each hard-codes a scale. A gen that declares
`CelsiusTimes100` over such a producer puts values ten times off on the
wire with nothing failing, so the producers move before any gen does.

- `Temperature.from_c` / `from_f` and `ChannelRegistry.temperature_from_c`
  / `temperature_from_f` are the write-side twin of the `Temperature`
  reader: a measurement in degrees, rounded into the channel's encoding.
  Rounding, where the producers truncated, because a whole-degree F
  setpoint has to survive `CelsiusTimes100` (69 F is 2056, not 2055).
- `api_tank_module` and `api_btu_meter` encode through the registry; the
  BTU meter no longer scales the pico's `CelsiusTimes100` up by ten.
- The tsnap driver accepts `CelsiusTimes100` on its device-type record and
  its channels and encodes through `Temperature.from_c`. `voltage_to_f`
  is deleted: it did arithmetic on a `Result` and would have raised on its
  first call, and no layout declares a Fahrenheit tsnap channel.
- The derived generator's affine check asks `convert_temp_to_f` whether the
  input is a temperature, the way the identity check does, in place of a
  hand-kept list that lacked `CelsiusTimes100`.
- The Hubitat poller converts an attribute whose `Unit` is Fahrenheit or
  Celcius through the registry, so a Fahrenheit thermostat can feed a
  `CelsiusTimes100` channel; the attribute's `Exponent` scales only
  non-temperature numbers. A temperature attribute over a channel that is
  not a temperature is refused when the converter is made.
- `tests/actors/test_temperature_producers.py` holds one test per
  producer, each run under today's encoding and `CelsiusTimes100`. No sim
  pair boots an `ApiBtuMeter`, a tsnap or a Hubitat, so those tests swap a
  component in or stub the hardware libraries.

## 2026-09-18 — Temperature readers return Temperature; the cold judgment reads each zone's TempChannelName (OPS-539, `2663b944` on jm/spruce-unlimbo)

The `ShNodeActor` temperature readers each fetched a raw value, asked the
registry for its unit and called `convert_temp_to_f`, the same five lines
eight times, and returned bare F floats whose unit lived in a `_f` suffix.
`is_system_cold` built the zone temperature channel's name by convention
(`zone{i}-{label}-temp`) while every layout zone already names its own
`TempChannelName`, so a Nolan house, whose zones read `-gw-temp`, could
never be judged.

- `channel_temperature` moves from `HydronicNode` up to `ShNodeActor`,
  where the readers live.
- `lwt()`, `ewt()`, `hottest_store_temp()`, `coldest_store_temp()` return
  `Temperature | None` through it. `lift_f` keeps its name and its float:
  a lift is a difference, not a temperature.
- `sieg_cold_f`, `hottest_buffer_temp_f` and `coldest_buffer_temp_f` had
  no callers anywhere and are deleted.
- `SiegLoop.hp_loop_is_getting_hot` tests the pairs for `None` (a bare
  `not lwt` also read 0 F as missing) and takes `.f` against the
  `MaxEwtF` threshold.
- `is_system_cold` walks `layout.hydronic.Zones` and reads each critical
  zone's `TempChannelName`; a zone that names none is logged and skipped.
- The House0 temperature pass reads each channel through
  `channel_temperature`; no actor pairs `channel_registry.unit` with
  `convert_temp_to_f` by hand any more.
- `HydronicNode.latest_temps_f`, a second name for
  `data.latest_temperatures_f`, is deleted and its 39 readers name the
  data attribute. The LTN's own `latest_temps_f` attribute is untouched.
- Tests: the Nolan sim pair judged cold and not cold from `-gw-temp` in
  `CelsiusTimes100` against a setpoint in `FahrenheitX100`.

## 2026-09-18 — Temperatures carry their unit: the Temperature record, the cold judgment on Temperature pairs (OPS-539, `a3e8e6a6` on jm/spruce-unlimbo)

`is_system_cold` compared raw channel integers and subtracted a literal
1000 as "1F in millidegrees", which is right only while the zone
temperature and setpoint channels both happen to be F x 1000. The layout
already states each channel's encoding; the comparison did not read it.

- `Temperature` (`gwsproto/conversions/temperature.py`): a channel's raw
  value with its declared `TelemetryName` or `Unit`. It refuses a
  non-temperature encoding at construction, answers `.f`, and orders
  across encodings so `min` works on a Celsius and a Fahrenheit value.
- `ChannelRegistry.temperature(name, raw)` builds it; the registry's
  `get`, `unit` and `temperature` take a `SpaceheatName`.
- `HydronicNode.channel_temperature(name)` is the one reader;
  `setpoints_at_onpeak_start` holds `Temperature` per zone and
  `is_system_cold` compares the pairs, with `.f` only at the 1.0 F
  margin, which is a difference and not a temperature.
- Tests: every encoding through the record, a whole-degree F setpoint
  through `CelsiusTimes100` within a hundredth, ordering across
  encodings; the cold judgment on both House0 sim pairs with a setpoint
  held in Celsius against a zone read in Fahrenheit; the Nolan sim pair's
  `-gw-temp` read in `CelsiusTimes100` and its cold judgment finding no
  setpoint.

## 2026-09-18 — Scada timezone and rwt_f's on-peak hours come from the ops tariff; the timezone setting retired (OPS-539, `2902b3bf` on jm/spruce-unlimbo)

The timezone was a `ScadaSettings` default while the ops word already
carries `Tariff.TimezoneStr`, the zone the on-peak windows are written in:
two sources for one fact, and the settings one silently wins on a house
outside Eastern time.

- `ShNodeActor` and `Scada` build `self.timezone` from
  `ops.Tariff.TimezoneStr`; `DerivedGenerator` and `NolanLocalControl`
  drop their duplicate assignments and inherit it.
- The scada `ContractHandler` takes `timezone` as a required argument
  from its owner.
- `ScadaSettings.timezone_str` deleted (settings load with
  `extra="ignore"`, so a leftover `SCADA_TIMEZONE_STR` on a box is inert).
- The LTN's own `timezone_str` and its readers are untouched: the LTN does
  not hold the ops word.
- `in_onpeak_window` moves from `HydronicNode` to `ShNodeActor`: it reads
  only `self.ops`, and `DerivedGenerator` is not a hydronic node.
- `DerivedGenerator.rwt_f` asks `in_onpeak_window` which forecast hours
  count, in place of two hour lists; a weekend forecast hour no longer
  counts. Its two clock-hour tests stay. `compute_required_energy_wh` is
  unchanged. Both carry a docstring note that their hours assume the
  weekday 07:00-12:00 + 16:00-20:00 tariff and can clash with the word;
  settling that is OPS-551.
- Tests: `rwt_f` on both House0 sim pairs (weekday, weekend, midday, a
  changed window); the existing main-loop test now runs on both pairs.

## 2026-09-18 — The multichannel relay, dfr and generic sim relay components leave the layout unions; dfr and sim relay twins deleted (OPS-539, `aca2617f` on jm/spruce-unlimbo)

The sema layout words dropped these three component types (House0 axiom
16, the Nolan word's union), and no fixture carries one, but the gwsproto
unions still admitted them, so gwsproto accepted layouts sema rejects.

- `House0Component` and `NolanComponent` lose
  `I2cMultichannelDtRelayComponentGt` and `SimRelayComponentGt`;
  `House0Component` also loses `DfrComponentGt`.
- Deleted with nothing left reading them: `DfrComponentGt`, the
  `DfrComponent` dataclass, `SimRelayComponentGt`, their exports, and
  their two `KNOWN_UNTESTED_AXIOMS` entries.
- `I2cMultichannelDtRelayComponentGt`, its dataclass and
  `RelayActorConfig` stay: `LayoutLite.I2cRelayComponent` still carries
  the type, mirroring `layout.lite/013`. They go when that word drops the
  field.

## 2026-09-18 — One ops word with a family block and a tariff; pico identity on the component twins; House0 axioms 16 and 17; loader checks ScadaAlias (OPS-539, `ebc52612` on jm/spruce-unlimbo)

The sema side moved to one `gw.operational.params` with a `FamilyParams`
block and a `Tariff`, and the tlayouts gens already emit it, so the scada
could not load its own fixtures until gwsproto and the loader followed.

- `tests/config`: the orange, willow and nolan operational-params
  fixtures regenerated by the tlayouts gens as `gw.operational.params`
  (family block + `Tariff`); the two House0 sim layouts gain each zone's
  `-set` channel on the zone's sim sensor.
- `sema_closure/registry.yaml` refreshed from the tlayouts snapshot.
- gwsproto twins, new: `OperationalParams`, `House0FamilyParams`,
  `NolanFamilyParams` (`FamilyParams` is discriminated on `TypeName`),
  `TouTariff` (the per-day window axiom moved onto it as axiom 1),
  `SimPicoFlowModuleComponentGt`, `SimPicoBtuMeterComponentGt` (both in
  the two layout words' component unions), the `IanaTimezoneStr` format.
  `House0PrimaryFlowSource` is `PrimaryFlowSource`
  (`gw.primary.flow.source`). `House0OperationalParams` and
  `NolanOperationalParams` are deleted.
- The three pico component twins carry `PicoBoardVariant` (required) and
  `MicropythonVersion`: what the house was provisioned with.
- `LayoutLite.BufferShortCycling` is `KeepBufferFull` (layout.lite 013);
  the LTN attribute follows.
- Axioms: House0 16 (BoardResolution) and 17 (BufferTank); Nolan 2 covers
  every component carrying a `BoardComponentId`, i2c relays and DAC
  outputs included; both run one shared body,
  `type_helpers/board_resolution.py`. `Hydronic` axiom 1a keeps only the
  upper bound, so `TotalStoreTanks` may be zero (a slab house), and
  `ZoneCallCircuits` is required.
- Loader (`sema_to_dc.py`): the approved pairing is layout word to
  family-params word, read off `FamilyParams.TypeName`; a new check
  refuses a pair whose ops `ScadaAlias` is not the alias of the layout's
  Scada GNode, so one home's tuning cannot boot another home's plant.
- Readers: `SeasonalStorageMode` and `KeepBufferFull` through
  `ops.FamilyParams`; on-peak windows through `ops.Tariff`.
- Tests: the pairing (crossed families, another Scada's alias, a retired
  ops TypeName), both new House0 axioms, hydronic axiom 1 on zero and
  seven tanks, the tariff axiom, the family discriminator, the sim flow
  word.

## 2026-09-17 — A layout answers its own store tanks; H0N/H0CN retired; on-peak from the ops word (`51534eb7` on jm/spruce-unlimbo)

`LayoutLiteDc.h0cn` still built `H0CN(total_store_tanks=…, zone_list=…)`
after the zone rosters left that constructor, so every LayoutLite tank
read raised `TypeError` (the LTN's store-tank temperature channels) and
no test held it. Behind it, `H0N`, `H0CN` and `helpers.Tanks` re-spelt
the store-tank names from a count, the assumption a slab house with no
water tanks breaks. One lookup replaces them: `store_tanks(node_names)`
in the hydronic-tier `helpers.py` reads the tank reader nodes
(`tank1 .. tank6`) a layout carries and returns the per-tank
`TankChannelNames`; `HydronicLayout` and `LayoutLiteDc` expose it as
`store_tanks` / `has_store_tanks`, and every reader (sh node actor,
derived generator, House0 hydronic, all-tanks leaf ally, LTN) goes
through the layout. The hottest / coldest store readers answer None
without tanks instead of raising. `house_0_names.py` is deleted, the
`House0ChannelNames` instance part with it (the class is constants
only), and `LtnData.h0cn`, an uncalled pass-through, goes. Tests: the
LayoutLite data class on all three fixture pairs through the scada's
own `layout_lite`, the same layouts with their tank readers stripped,
the helper on bare node names, and the store readers with tanks emptied.

`ApiFlowModule` and `ApiBtuMeter` forwarded readings to the derived
generator only when the node was named `sieg-flow` / `sieg-btu` and the
sieg-loop flag was on, while the sim sensor, GPIO sensor and I2C
thermistor reader each carried their own copy of the layout rule. One
method, `HydronicLayout.feeds_derived(channel_names)` (true when a
DerivedChannel consumes one of them), now decides it for all five, with
a test on both sim pairs.

`shared.py` (rung 8 of the House0 correction): `get_zone_setpoints` and
`is_system_cold` read the zone `-set` / `-temp` channels through
`HydronicSpaceheatZoneChannelNames` instead of a substring scrape and
hand-built names; `is_onpeak` / `just_before_onpeak` read the ops word's
`OnPeakWindows` (the Versant hours were a table in the actor, and the
"just before" test fired at 16:58, inside the evening peak, instead of
15:58 before it); the dead `command_node is None` branch in
`heatcall_ctrl_to_scada` is gone; the all-tanks TOU impl's copy of the
clock line calls `just_before_onpeak`. The setpoint memory is
`setpoints_at_onpeak_start` (was `zone_setpoints`), refreshed by
`refresh_setpoints_at_onpeak_start`; the leaf ally's all-tanks and
buffer-only impls refreshed it on every pass before judging cold, so
the memory was always the current setpoint and a thermostat raised
on-peak read as a cold house; those calls are gone. Tests swap the
windows to prove the word is read and pin the corrected clock.

## 2026-09-15 — Dist pump monitor reads the derived heat-call; zone rosters retired (`dc40bacf` on jm/spruce-unlimbo)

`DistPumpMonitor._any_zones_calling` read each zone's `whitewire-pwr`
against `settings.whitewire_threshold_watts`, so on an opto-sourced
layout (spruce) it saw no zone calling at all, and on a power-sourced
one it kept a second threshold beside the 10 W the derived channel
already carries. It now reads `zone{i}-{label}-heat-call`, the derived
channel every layout computes from whichever raw source it has, through
the hydronic-tier zone channel names; first tests on both sim pairs,
including whitewire power run through the derived generator into the
shared scada data (no signal, low power, high power).
That was the last reader of `H0CN.zone` and of the setting, so both go,
with the `ZoneChannelNames` class behind the roster, the unread
`HydronicSpaceheatZones` helper, and the `zones` instance part of
`House0ChannelNames` (`House0ZoneChannelNames` with it). `ProceduralHost`
no longer promises `h0cn`. The Nolan and simple-sim names modules import
the zone classes from their own modules rather than through `helpers`.

## 2026-09-15 — Zone failsafe relays speak ZoneCallSource; heat-call enums retired (`4e792481` on jm/spruce-unlimbo)

The two House0 sim fixtures pinned the zone failsafe relays to the
`heatcall.source` / `change.heatcall.source` pair while the Nolan
fixture and the I2C relay path already spoke `zone.call.source` /
`change.zone.call.source`, so the GPIO relay FSM, the hydronic
`heatcall_ctrl_*` senders and the relay-actor-config axiom tables each
kept two names for one meaning. The fixtures regenerate from the House0
gen with the zone-call pair, `relay.py`, `hydronic/shared.py` and
`relay_actor_config.py` read only that pair, and `HeatcallSource` /
`ChangeHeatcallSource` are deleted from gwsproto with their exports.
The words stay in the sema registry; nothing in this repo pins them
any more. Same behaviour on the wire: both pairs carry the same values.
`channel_names.py` takes the repo-wide `HSNN` alias in place of its lone
`HNN`.

## 2026-09-15 — ZoneNodes retired; zone relay names come from the hydronic tier (`fedfc863` on jm/spruce-unlimbo)

`ZoneNodes` in `house_0_names.py` spelled the same five zone node names
as the hydronic-tier `HydronicSpaceheatZoneNodeNames`; two classes for
one spelling is the duplication the names retirement removes. `relay.py`
(`initialize_fsm`) and `tou_base.py` (the dist-pump recovery gate) now
build the zone's failsafe and ops relay names through the hydronic-tier
class, as `hydronic/shared.py` already did, and `H0N` drops its zone
roster along with the `zone_list` argument: the tank roster is all it
still carries. No runtime behaviour changes; the suite is green.

## 2026-09-15 — ScadaWeb to the core tier; hubitat to the hydronic tier (`65262e85` on jm/spruce-unlimbo)

`ScadaWeb.DEFAULT_SERVER_NAME` is the proactor web-server key every
house's pico and Hubitat actors post through, not a House0 name, so the
class moves from `house_0_names.py` to `names/core/node_names.py`.
`hubitat` serves more than one layout family, so it leaves
`House0NodeNames` for `HydronicSpaceheatNodeNames`, under a comment
marking the rarely used older names. No runtime behaviour changes.

## 2026-09-15 — H0N/H0CN class-level rosters retired to the names tiers (`0693fcd3` on jm/spruce-unlimbo)

The plant-node members of `H0N` (heat pump, pumps, pipes, flows, 0-10V
outputs, BTU meters, sieg, oat, the buffer) and every class-level
channel alias of `H0CN` (pipe, flow, power and energy channels, the
buffer, the relay-state channels) are deleted and each reader repointed
to the hydronic tier, or the House0 channel tier for the House0-only
relay states. Instance-path reads of a class member (`self.h0cn.buffer`,
`self.h0cn.hp_ewt`) are repointed the same way. What is left of `H0N`
and `H0CN` is the per-layout tank and zone naming built in `__init__`,
which retires when readers ask the layout instead.

Two tier corrections ride along: `hp-scada-ops-relay`'s relay-state
channel moves from the House0 channel tier to the hydronic one, matching
its node; and `sieg-flow` gains its channel alias in the hydronic tier
beside `sieg-send-flow`. `H0CN.channel_stubs()` and the `ChannelStub`
model, never called, are deleted; the concept (a channel required by
name, about-node and unit) returns as layout-word axioms, and the last
version is at `a721dc3b`. No runtime behaviour changes.

## 2026-09-15 — H0N relay roster retired to its tiers (`7a5ebc8e` on jm/spruce-unlimbo)

The eleven relay members of `H0N` are deleted and every reader repointed
to the tier the names package assigns: `vdc-relay` and
`hp-scada-ops-relay` to `HydronicSpaceheatNodeNames`, the other nine to
`House0NodeNames`. `H0CN`'s relay-state channel aliases, which spelled
their names through `H0N`, read the tier classes directly. The `Literal`
types the relay members carried were read nowhere. No runtime behaviour
changes.

## 2026-09-15 — H0N system-actor names retired to their tiers, a few more tests added (`a721dc3b` on jm/spruce-unlimbo)

Every House0 has a buffer tank; what varies is which of its temperature
channels report. The four buffer predicates (`is_buffer_empty`,
`is_buffer_full`, `is_buffer_charge_limited`,
`is_storage_colder_than_buffer`) walk a fixed channel preference list,
fall through to pipe proxies, and answer False when nothing on the list
reports. That behaviour is unchanged; it is now recorded in the executor
(`control-hierarchy.md` "The node-actor partition") and pinned by tests
in `tests/actors/test_hydronic_house0.py` so the names retirement cannot
move it silently.

The fifteen system-actor members of `H0N` (`primary_scada`, `ltn`,
`admin`, `five_v_boss`, `pico_cycler`, `hp_boss`, ...) are deleted and
every reader repointed to the tier the names package already assigns:
`CoreNodeNames` for the ten actors every plant has, `House0NodeNames`
for the two House0 local-control states, `HydronicSpaceheatNodeNames`
for the three hydronic bosses. The one spelling change is the power
meter, which the core tier calls `asset_power_meter`. A name a layout
family does not have can no longer be reached through the House0 roster;
no runtime behaviour changes.

## 2026-09-15 — Nolan sim fixture refreshed from spruce_sim_gen; secondary-pump named (`1887f1a4` on jm/spruce-unlimbo)

The committed Nolan sim pair had fallen a week behind the spruce sim gen:
no fancoil, floor1 or pipes1 tank modules, and `dist-pump` /
`dist-pump-pwr` where spruce has metered the secondary pump on its own
eGauge port since 2026-09-09. The fixture is the gen's output again
(the gen fixed on the way: its extra tank modules came out as real
`pico.tank.module` components under a sim config; now
`sim.pico.tank.module`, which the sim pico tests require). The pump gets
its names, `HydronicSpaceheatNodeNames.secondary_pump` and
`HydronicSpaceheatChannelNames.secondary_pump_pwr` (the hydronic tier, beside
`dist_pump`: a pump name is vocabulary any layout may use), and the power-meter and scada
tests read it through them where they had used the House0 alias
`H0CN.dist_pump_pwr` against a Nolan layout. Handles in the fixture are
flat under `auto` as of the previous commit.

## 2026-09-15 — pump doctors restore the 0-10V defaults from the command node; layouts declare actuators flat under auto (`4a7dcc06` on jm/spruce-unlimbo)

The dist and store pump doctors ended with `set_010_defaults()` with no
command node, which defaults to the host's own node. Under local control
that node is `lc` while the outputs report to `n`, so the restore found no
direct reports and sent nothing: after a doctor run the pump stayed at the
doctor's level. Both doctors now pass `command_node=h.command_node`, the
node they dispatched from (the heat-call restore on the next line already
did). The leaf ally's two no-argument copies of `set_010_defaults`
(`all_tanks.py`, `buffer_only.py`) go; the hydronic method with its
default covers the ally, whose own node is the boss. First tests
(`test_pump_doctors.py`, both House0 pairs): each doctor's run ends with
the three power-on levels sent from `auto.lc.n`, and the no-argument
call from local control sends nothing.

The boot-time tree is now pinned by a test on all three pairs
(`test_command_tree_prefix_closed.py`): `Scada.__init__` runs
`set_command_tree(n)`, which hangs every relay and 0-10V output under
`auto.lc.n` except the ones an interior node owns (hp-scada-ops-relay
under hp-boss, vdc-relay in the five-v-boss subtree, the sieg pair under
sieg-loop). With that pinned, the layout's declared handles are a
placeholder the scada overwrites, and the gens declare every actuator
flat under `auto` (the shape the deployed beech and fir layouts and the
dev fixture already had for the 0-10V outputs); the orange and willow
fixture copies regenerated, handle lines only. The Nolan fixture was not
refreshed: the committed `gw.nolan.*` pair has drifted from
`spruce_sim_gen.py`'s output well beyond handles (the secondary-pump
rename among it), a separate reconciliation.

## 2026-09-15 — store temps: one scrub-and-fill pass for scada and LTN, no invented 70 F; defrost keyed on the layout's hp-odu, HpModel setting gone (`c29673a1` on jm/spruce-unlimbo)

Two findings of the `house0.py` review (rung 5 of correct-house0, OPS-392).
The info glitch `is_buffer_full` sends when it infers "full" from a proxy
printed the boolean `used_proxy` ("using True"); it now names
`buffer-depth3` as missing and the proxy channel used. Behavior unchanged:
the fall-through to `buffer-cold-pipe`, `store-cold-pipe` and `hp-ewt`
stays, by decision (recorded in the executor's node-actor partition
section).

The store temperature pass becomes one function both the scada and the
LTN run (`actors/hydronic/store_temps.py`): scrub layers outside 35–200 F,
fill each missing layer from the layer below, baseline the bottom-most
gap on the store cold pipe when it reports, else the coldest reporting
layer; with no layer reporting, fill nothing. Before, the scrub lived
inside the fill and ran only when a layer was missing (an all-reporting
250 F stood), the floor was 70 F while a summer store sits at 60–65 F
(oak, 2026-09-15), and that same 70 F was the fill baseline, so one
dropped layer rewrote a whole cold store to 70 F; the LTN carried its own
copy with a 0 F baseline. `MIN_USED_TANK_TEMP_F` / `MAX_VALID_TANK_TEMP_F`
leave `sh_node_actor.py` for the module. First tests for the pass
(`test_store_temps.py`) and the house0 temperature pass updated. Also the
four standing ruff findings in `ltn.py` and `sh_node_actor.py`: a bare
`except` narrowed to `Exception`, two unused locals dropped, one
semicolon split.

`hp_in_defrost` keys on the hp-odu component's `DeviceType` instead of
`settings.hp_model`: a hand-kept table (`DEFROST_SIGNATURES`: which draw,
idu or idu+odu, and the watt line; LG Multi V under 8.4 kW total, the
Samsung AE055 hydro-kit pairing at fir under 4 kW idu; an unlisted unit
is never judged in defrost) until `hp.device.type.gt` carries the
signature. With that the
setting, its LTN copy, hp-boss's never-read assignment, the `HpModel`
enum (gwsproto-only, removed from the conformance allowlist) and the
duplicate asserting power readers `odu_pwr` / `idu_pwr` go.

## 2026-09-15 — hydronic house0: first tests on both sim pairs; store-flow predicates survive a missing relay state (`5243b0a0`)

`actors/hydronic/house0.py`, the House0 plant surface, gets its first tests
(`tests/actors/test_hydronic_house0.py`), run on both generated House0 sim
pairs: all twenty plant commands land on the right relay with the right
event from their boss (the loop pair from sieg-loop) and nothing is sent
from a non-boss; the sieg-loop node gate; the energy, power and defrost
readers; the store-flow predicates; and the temperature pass with the
stratified fill and its plausibility scrub. The tests caught
`discharging_store` and `flowing_from_hp_to_house` raising on `None.State`
before the charge/discharge relay had reported; both now answer False
until it has. Rung 5 of correct-house0 (OPS-392), the `house0.py` review.

## 2026-09-15 — hydronic shared: first tests on both sim pairs; stat_ops_relay raises DcError (`bdd1b55c`)

`actors/hydronic/shared.py`, the family-neutral hydronic surface, gets its
first tests (`tests/actors/test_hydronic_shared.py`), run on both generated
House0 sim pairs: zone-relay lookup by zone name, the four zone-relay
commands from the boss (and nothing sent from a non-boss or for an unknown
zone), the vdc pair from pico-cycler, `get_zone_setpoints`, the
`is_system_cold` lower-of-two-setpoints rule, and the TOU clock. The tests
caught `stat_ops_relay` raising a bare `Exception` with a copy-pasted
message naming `stat_failsafe_relay` where the docstring promised
`DcError`; it now raises `DcError` naming itself. Rung 5 of correct-house0
(OPS-392), the `shared.py` review.

## 2026-09-15 — sieg-send-flow: hydronic name + `difference` derived strategy (`e398dc57`)

`sieg-send` becomes the hydronic-tier name `sieg-send-flow` (node and
channel), fitting the `<position>-flow` grammar every other flow meter
follows; the bare constant had no readers. The derived generator gains a
`difference` strategy (`InputChannelNames[0] - InputChannelNames[1]`,
the same one-shared-unit contract as `sum`, exactly two inputs), with its
first tests — and `sum`'s first. A sieg-loop house that measures
primary-flow (beech) derives `sieg-send-flow = primary-flow - sieg-flow`;
one that derives primary (maple) sums `sieg-send-flow + sieg-flow`. The
gwsproto `House0Layout.check_axiom_8` mirror drops `sieg-flow-hz` with the
word (sema `8e56c4e`) and the vendored closure registry refreshes from the
tlayouts snapshot. Rung 4 of correct-house0 (OPS-392).

## 2026-09-15 — Two generated simulated House0 fixtures, one per sieg-flow pattern (`61022bc6`)

The scada suite's House0 fixtures are two generated all-simulated pairs from
the tlayouts sim gens, `sema validate` green, one per sieg-flow pattern:
**orange** (`gw.house0.orange.*`, was `gw.house0.sim.*`) measures
`primary-flow` and derives `sieg-send-flow` by difference (beech's pattern);
**willow** (`gw.house0.willow.*`, a second little house with its own GNode
identity, no id shared with orange) measures `sieg-send-flow` and derives
`primary-flow` by sum (maple's pattern). The hand-kept `gw.house0.layout.json`
pair, a hodge-podge of real and simulated devices with 944 validate errors,
is deleted; every test that read it as its "house0" case now runs on
`house0-orange` and `house0-willow`. The GP8403 wire-byte test (the 10 V →
0 V regression from beech) keeps its arm by loading a `tmp_path` copy of the
willow layout whose board record's DACs are declared GP8403, the one field
the chip arm turns on. The gwsproto layout loader gains the `difference`
DerivedChannel case (exactly two inputs, OnTrigger) that `e398dc57` gave the
actor but not the loader; the first layout carrying one (orange's regen)
could not load without it. The sim sensor actor posts to the derived
generator as well as the scada whenever a DerivedChannel consumes one of its
channels (a pico-fed device actor's rule, name-free) and carries standing
flow values (`GpmTimes100`, `MicroHz`) instead of idle zeros; a new test
posts every sim flow sensor's readings through the real routing on both
fixtures and checks each house emits exactly the one sieg flow it does not
measure, with the value the readings imply. Rung 4 of correct-house0
(OPS-539).

## 2026-09-14 — Updates for new Pico codes (#575, `f83a0b77` on dev)

The scada side of the pico firmware that reports its board and
micropython version. `async.btu.params` goes to version 100 and gains
`PicoBoardVariant` and `MicropythonVersion`; `baseurl.failure.alert` goes
to version 100; both gwsproto types carry the `Sema:` docstring.
`ApiTankModule` moves from `ShNodeActor` to `PicoActorBase`, the base the
other pico actors share. `test_async_btu_params.py` is rewritten for the
new version. `test_tank_module_params.py` loses
`test_conforms_to_sema_runtime`, which shelled out to `sema validate`;
scada tests do not call sema.

## 2026-09-14 — command_reply docstring: bossable nodes, not "command nodes" (`ade7bed2`)

The `command_reply.py` docstring called the DispatchAck/Nack repliers "the
four command nodes (relay, 0-10V outputer, pico-cycler, hp-boss)" — wrong on
two counts against the sema `new.command.tree` `ActuatorLeaves` definition:
relays and 0-10V outputers are actuators, NOT command nodes, and five-v-boss
also replies. Reworded to "the two replies a bossable node owes its boss …
relays, 0-10V outputers and the interior command nodes (pico-cycler, hp-boss,
five-v-boss)" — consistent with the existing sema vocabulary. Docstring only;
the deeper "command node" overload across the words stays tracked in the HOLD
spoke (command-node-vocabulary), unresolved.

## 2026-09-14 — House0 sim fixture display names follow the tlayouts gen (`293b0215`)

Regenerated from the tlayouts House0 gen after its board axis change:
the three 0-10V nodes and channels take the caption form the Nolan
outputs use (`Dist Pump 010V`, channel `Dist Pump 010V Level`) instead
of the hardware-named `Dist DFR` / `Dist 010V`; every id unchanged.
Captions only; the suite is the check. Rung 2 of correct-house0
(OPS-539).

## 2026-09-14 — House0 sim fixture pair regenerated from the tlayouts gen (`0944df35`)

`tests/config/gw.house0.sim.layout.json` and its operational params
are now the House0 gen's output verbatim, not a hand-patched file.
Content is unchanged (every node, component, channel and id the same;
only list order and key order moved), so the suite is the check. From
here the sim pair is never edited by hand: a fixture change is a gen
change in tlayouts, regenerated here. Rung 1 of correct-house0
(OPS-539); the real House0 fixture is still hand-kept until rung 2.

## 2026-09-13 — Scada narrows its services to ScadaAppInterface; the all-tanks advisory compares kWh with kWh (`b89020ec`)

`Scada` sits on the proactor's `PrimeActor`, whose `services` is typed
as the proactor `AppInterface`; the reads of `is_simulated` and
`validation_state` were attribute errors under mypy even though the
runtime object is always a `ScadaAppInterface`. The same one-line
cast `ShNodeActor` already carries. Those two are scada concepts (the
sim-time bridge, the TA deed) and stay off the proactor interface.
No behavior change; the mypy sweep is the check.

Also `DerivedGenerator.evaluate_strategy`: the buffer's usable energy
(kWh) was compared against the required-energy channel (Wh), so the
"consider all tanks" advisory fired a thousand times too readily; the
same on `dev` in the field all season. The channel value is now
divided by 1000 before the comparison, as the message text already
did. Advisory only, no control path.

## 2026-09-13 — patch DAC bug (`6bfa2bf9`)

The 0-10V code clamps at the chip's top code: full scale wrote 0 V on
the GP8403.

The beech witness of the per-output 0-10V arm (2026-09-13) drove the
dist pump cleanly at 2, 5 and 8 V, and at 10 V the pump fell to its
lost-signal speed: `code_from_volts_times_ten` rounds full scale to
4096, one past the last 12-bit code, and `gp8403.encode_word` masks
it to 0. The retired multiplexer's `int(4095 * value / 100)` never
reached 4096. One clamp to `codes - 1` where the code is derived; the
MCP4728 tops at code 4000 at 10 V and was never exposed. The GP8403
wire-byte test now pins level 100 (word `0xFFF0`), and the gw108 sim
rig gets a full-scale dispatch test.

## 2026-09-13 — The LTN's remaining dev senders go (keep-seconds reset, valve send/keep harder, LWT control params) (`2a93b51e`)

Four more hand-authored senders on the LTN, uncalled and addressing the
leaf ally by a `ltn.leaf-ally` handle the tree never produces: written
for troubleshooting the Siegenthaler loop before the admin panel
existed. Deleted with the analog senders' reasoning. The scada-side
receivers stay. What the three loop senders did is recorded in the sieg
command-tree design; the LWT control-params sender is recorded with the
publish-layouts-and-operational-params design, since a controller's
parameters coming down from the LTN is an operational-params question,
not a command.

## 2026-09-13 — One sender rule for five command nodes; the analog-dispatch rebuild and the LTN's analog senders go (`06dcfc3a`)

Every command node now checks the sender the same way: the transport
header names who put the message on the wire, the payload's FromHandle
names who the sender claims to be, and a mismatch is logged, glitched
(`bad_sender`) and dropped before anything actuates. hp-boss used to log
the mismatch and keep processing; five-v-boss never checked; the 0-10V
outputer looked its sender up by the payload's own FromHandle, checking
the claim against itself. The outputer's message handler now resolves the
header source and hands the node to the command handler like the other
four. A stale ToHandle keeps its NotMyBoss nack but no longer also
glitches `bad_boss`: the nack is the report.

The scada's analog-dispatch rebuild (the HUGE HACK) is deleted. It
re-authored the admin's AnalogDispatch under the scada's own name with a
derived FromHandle, which is why the wire source could never be checked
against the claim. The admin's dispatch is now forwarded in-process with
header source admin and the payload untouched, the way AdminDispatch relay
events already were; the admin client authors FromHandle admin and
ToHandle the output's handle under admin, so nothing needs rebuilding.
With it go the LTN's four analog senders (keep-seconds, dist, primary and
store 0-10V) and the scada's wire branch accepting AnalogDispatch from the
LTN: written before the admin panel existed, uncalled, and authoring
handles ("auto.dist-010v") that break the command tree by construction.
The outputer test rig had been sending as `lc` while the boot boss is the
local-control normal node; it now sends as the boss it names.

## 2026-09-13 — House0 layout mirror: axiom 10 clause c and axiom 15 ComponentBinding; the real House0 fixture gets its web-server node (`e6d5b39b`)

`House0Layout` mirrors the word's two additions (`check_axiom_10` clause
c, `check_axiom_15`). The hand-kept real House0 fixture had a web-server
component no node referenced, the one binding violation left after the
krida retirement; it gains the `web-server` NoActor node the sim and Nolan
fixtures already have. The skipped ComponentBinding test becomes the
axiom-15 reject test (orphan the web server), and a clause-c test rebinds
`dist-010v` to the wrong component kind. Both House0 fixtures and Nolan
pass; suite 541. The closure registry copy is refreshed from the tlayouts
snapshot in the same wave.

## 2026-09-13 — Partition residue: SiegLoop onto House0Hydronic, DerivedGenerator reads its data directly, orig sieg loop deleted (`3f607f8c`)

The partition (`bd13a371`) moved 82 defs off `ShNodeActor` and left two
plain-base readers unrepointed. `DerivedGenerator` died on
`latest_temps_f` a minute into every boot once a forecast arrived and
its watchdog stopped the scada (the 0-10V witness's dev rung caught it);
it now reads `self.data` directly and stays a producer outside the
command tree. `SiegLoop` lost six choreography names and its movement
error was swallowed, so the valve silently never moved; it inherits
`House0Hydronic` as an interim, with the sieg tier and admin surface to
be designed before the fall layouts. `orig_sieg_loop.py` goes per the
signed-off kill list; `sieg_loop.py` points at `c55fe9eb` where the
original still ran. Each fix carries its first test.

## 2026-09-12 — House0's three 0-10V outputs on per-output components against the Krida record; the GP8403 arm; the multiplexer retired (`17e277d3`)

**What.** Both House0 fixtures: the `zero-ten-multiplexer` node and its
`dfr.component.gt` are gone; each `*-010v` node carries an
`i2c.dac.output.component.gt` naming the Krida board and its DAC
(`Dfr1` A/B, `Dfr2` A, the multiplexer's output indices 1–3) with a
wiring-only `dac.output.config`; the three `VoltsTimesTen` channels are
captured by their own node; the real record gains the two `Gp8403`
entries (94, 95) verbatim from the tlayouts `scada.krida` file, the sim
record two `Mcp4728` entries at the same addresses. `ZeroTenOutputer`
has one arm: the chip branch is in the write path (`write_register`
shared; MCP4728 command bytes vs the GP8403 output register, code in
bits 4–15, low byte first — byte for byte the multiplexer's
`write_word_data`), and the one-time boot step is `prepare_chip`
(EEPROM verify on the MCP4728, the 0-10 V range register on the
GP8403, which keeps nothing across a power-up); `resolve_dac` checks
the channel against the DAC's `Channels`. `SimI2c` places MCP4728s
directly on the bus (`muxless_dacs`, by address) beside the muxed
family; the bus actor builds both from the record. Retired:
`actors/i2c_zero_ten_multiplexer.py`, the `zero_ten_out_multiplexer`
names, the DFR-config lookups in `House0Hydronic.set_010_defaults` and
the two leaf allies (they now read the ops word through
`zero_ten_power_on_volts_times_ten`). The scada's required actuators
are the `ZeroTenOutputer` nodes, and each reports `ActuatorsReady` when
its heartbeat task starts. Tests: per-output resolution on both House0
fixtures, the sim pair driving muxless DACs through the real bus actor,
the GP8403 wire bytes, the ready report; `ScadaLiveTest` gains
`ops_path` so a live test on a non-Nolan layout boots the primary scada
with its pair's ops artifact.

**Why.** The Krida move repeated for the 0-10V side (OPS-392): one
component word and one actor arm for every output in both families,
the vendor difference inside the board record and the driver, no I2C
writer outside the bus actor. The multiplexer was the sole sender of
the scada's actuator-ready signal; with it gone every 0-10V output
reports for itself, the same place in its lifecycle. The live-test
harness seeds every config dir with the Nolan ops file, which the
House0 outputs tolerated only while they had no component to resolve;
naming the pair's ops in the test is the honest boot. The DFR words'
gwsproto twins and `DfrComponent` stay until the House0 gen moves off
them.

## 2026-09-12 — The 0-10V power-on level comes from the ops word; chip facts are driver tables; gwsproto twins for the sitting (`f9d67f30`)

**What.** gwsproto: `ZeroTenPowerOn` (axiom 1 TenVoltCeiling), both
operational-params twins gain `ZeroTenPowerOnList` with axiom 2
ZeroTenPowerOnNodeUniqueness (the window axiom renumbers to 3),
`DacOutputConfig` is wiring only (its EepromRanges axiom gone),
`I2cDacType` gains `Gp8403`, `I2cDacVref` deleted (out of the closure,
no user), the closure registry mirrored from the tlayouts snapshot.
Scada: `drivers/mcp4728.py` carries the chip facts (4096 codes, internal
reference, gain 1, 10.24 V full scale behind the gw108 output stage,
stores a power-on value); new `drivers/gp8403.py` (register map, 10 V
full scale, stores nothing). `ZeroTenOutputer` keeps a `DAC_FACTS` table
keyed on the board record's `DacType`, takes its power-on code from the
ops word through `sema_to_dc.zero_ten_power_on_volts_times_ten`
(boot fails when the ops word names no level), skips the EEPROM verify
when the chip cannot store, and refuses a `Gp8403` DAC with a plain
message until the House0 arm lands; `GW108_OUTPUT_GAIN` and the Vdd
refusal go. Fixtures: the Nolan `secondary-010v` config loses its three
fields; the three ops-params artifacts gain the list (spruce 76,
House0 20/40/0). Tests: rejecting tests for the ops axioms 2 and 3 and
for `zero.ten.power.on` (the two ops `:2` allowlist entries retired), the
outputer tests on 3040 (7.6 V) with the bench chip bytes now read as a
code mismatch, the DAC output component tests without the EEPROM
fields. Suite 526 passed.

**Why.** The power-on level is what a pump does with the scada down, a
per-house choice, so it is tunable and belongs in the ops word in the
unit the dispatch and the reporting channel already use; facts fixed by
the choice of chip and board stay in scada drivers, keyed on the record's
`DacType`, since sema carries what crosses a boundary or varies per
house. Spruce's pump moves from 7.55 V to 7.6 V: the bench chip bytes
that once verified clean now reprogram once at the next boot, which is
the one EEPROM-touching path doing its job. House0's own outputs follow
on this same arm in the next cluster. Design: OPS-392.

## 2026-09-12 — The contract refusal and the LTN takeover are tested on both sim fixtures (`9e9a61d8`)

**What.** `tests/actors/test_contract_rejection.py` (no deed: the
offer is refused) and `tests/actors/test_auto_state.py` (deed present:
the scada goes LocalControl to LeafTransactiveNode and the heartbeats
read Received both ways) run on the Nolan and the House0-sim layout
pairs (the five-v-boss two-pair pattern), loading each through
`load_layout` and handing it to `ScadaLiveTest`, with an alias assert
proving the rig booted the pair it was given.

**Why.** The deed gate and the takeover are layout-independent by
design, and the partition's single focus is both sim houses green with
real coverage; one fixture proved only Nolan. The House0 sim had never
been seen taking an LTN contract; it does, and its derived generator
publishes the heating forecast the leaf ally needs in time. The in-process rig is the witness for
the is-simulated decompression chunk in place of a broker run: the
path it exercises (a real LTN offer, the scada's rejection word, the
LTN dropping its pending contract) is the same on either transport,
and a live LTN cannot be asked to offer on demand (it creates
contracts only inside ten seconds of the top of the hour, with a price
and a FLO figure in hand).

## 2026-09-12 — eGauge driver constructs on pyModbusTCP 0.3.0; async.btu.params and baseurl.failure.alert twins at 100 (`58ee6df7`)

**What.** The `debug` field is gone from the eGauge driver's
`ModbusClientSettings` (and the explicit argument from the watch
utility). gwsproto `AsyncBtuParams` is version 100 with
`PicoBoardVariant` and `MicropythonVersion`; `BaseurlFailureAlert` is
version 100; both carry the `Sema:` docstring and leave the
conformance test's gwsproto-only allowlist. Tests for both params
types taken from `td/new-pico-codes` (the subprocess-to-sema test
dropped).

**Why.** The beech window (experiments `2026-09-10-beech-krida-witness`)
booted the real eGauge driver from a dev.txt venv for the first time
and it failed at construction: dev.txt pins pyModbusTCP 0.3.0 (since
2026-02-17), which removed the `debug` constructor argument, while
base.txt and drivers.txt keep 0.2.0, so every deployed scada and the
older spruce window venv were fine. The field was always `False` and
the library now logs frames through `pyModbusTCP.client` instead;
nothing is lost. The pin disagreement itself stays for base's next
bump. The two type bumps are the pico firmware's current wire shape,
published in sema on 2026-09-11 and 2026-09-12 and already on
`td/new-pico-codes` off `actual-spruce`.

## 2026-09-12 — publish baseurl.failure.alert; patch tests (`16df0b25`)

**What:** `test_conforms_to_sema_runtime` removed from the tank.module.params
and async.btu.params named-type tests; the wire-shape, axiom, enum-coercion
and old-version tests stay. `BaseurlFailureAlert` gains the `Sema:` docstring
for `baseurl.failure.alert/100`. On `td/new-pico-codes`.

**Why:** the test called `python -m sema validate`, but sema has no
`__main__`, so it always failed with "No module named sema.__main__" and the
skip guard matched that text: it never ran anywhere, CI included. Making it
real would mean scada CI depending on the live sema repo, which is not the
house pattern (consumers vendor a snapshot and test against the copy, as
jm/spruce-unlimbo does with the closure registry). `sema validate` stays an
authoring step run from the sema checkout. The `baseurl.failure.alert/100`
word now exists (published 2026-09-12), so the twin names it like the other
pico params types.

## 2026-09-10 — House0 relays on per-relay components against the Krida board record; one I2C actuation path (`1a7a41d1`)

**What:** both House0 fixtures (`tests/config/gw.house0.layout.json`,
`gw.house0.sim.layout.json`) carry a `scada.board.component.gt` for the
Krida panel (keeping the old multichannel component's id, with
`I2cAddressList [32, 33]`), a `krida` NoActor board node, an `i2c-bus`
node and one `i2c.relay.component.gt` per relay (`Relay<RelayIdx>`, the
`relay.actor.config` carried over as `relay.control.config/000`), each
relay node and its state channel pointing at the relay itself; the
multichannel component and the `relay-multiplexer` node are gone. The
real file gains the Krida `gw1.scada.device.type.gt` record; the sim
file's record is `SimKridaDoubleRelayBoard16`. `ScadaBoardComponent.
expander_address` resolves a field-addressed expander from the
component's list (checked against `AllowedI2cAddressList`);
the gwsproto `ScadaDeviceTypeGt` twin gains the required
`RelayEnergizedLevel` with `check_axiom_5` (0 or 1), and the Krida record
declares 0; the three fixtures' board records carry it by hand (gw108 1,
Krida 0) until the tlayouts regen; the vendored closure registry is
refreshed from the regenerated tlayouts snapshot and the conformance test
passes against it. `relay.py` has one I2C path: `I2cActuation` carries the expander
type and energizing level, logical pin values translate to the board's
level at the write and the readback, a PCF8575 has no config register,
and the config-driven FSM maps register every relay vocabulary House0
declares (aquastat, heat-pump, heatcall, keep-send, primary-pump,
store-flow). `i2c_bus.py` keys expanders by resolved address, runs the
TCA9555 init and reset guard on TCA9555 addresses only, and drives a
PCF8575 through `_receive_bytes`/`_send_bytes` as one two-byte port
word; `SimPcf8575` beside `SimTca9555`. The `i2c_relay_multiplexer`
actor and every reference (`required_actuators`, the `Scada` property,
the LayoutLite source, `H0N.relay_multiplexer` in both names modules,
`relay_multiplexer_logging_level`, the `command_node` cast) are deleted.
Tests: `tests/actors/test_relay_i2c_house0.py` (all thirteen relays
resolve on both fixtures, the sim bus is PCF8575-only, vdc-relay
energizes low and reports), `test_sim_i2c.py` PCF8575 cases,
`test_krida_record.py` against the record alone. Suite 516 passed.

**Why:** House0 relays were the last hardware realization hard-coded in
actor code (the second arm of `relay.py`), and the Krida arm never
reported back, so a House0 relay's boss saw no confirmation. With every
relay a thin component against a board record, "which board" is a layout
axis and maple and beech run the same relay code as spruce. The panel's
polarity had lived only in the multiplexer's private enums (Energize =
0); it now lives on the board record as `RelayEnergizedLevel` (sema
changelog, same date), a fact of the board's driver circuit rather than
its expander chip, so the relay actor looks it up instead of hand-mapping
by DeviceType. The gwsproto multichannel twins
stay until the sema wave drops them from the House0 word (the vendored
closure still carries them). Not touched: the real House0 fixture was
already `sema validate`-invalid before this change (1392 errors: old
meter `Exponent`, channel `InPowerMetering`, hubitat shapes) and stays
so; that is the House0 tlayouts regen's to fix. Four touched files were
already outside `ruff format` at HEAD and were not reformatted.

## 2026-09-10 — gwsproto twins for i2c.expander.type, ExpanderType and SimKridaDoubleRelayBoard16 (`aadf5d0a`)

**What:** `gwsproto/enums/i2c_expander_type.py` (new twin, exported),
`I2cExpander.ExpanderType` required, `SimDeviceType.SimKridaDoubleRelayBoard16`,
the Krida board record declares `Pcf8575` on both expanders. The Nolan and
House0-sim fixtures carry `ExpanderType` on their board records by hand
(Tca9555 / Pcf8575) until the tlayouts regen reproduces them; the vendored
closure copy is refreshed from the tlayouts snapshot in the same wave.

**Why:** mirrors the sema round of the same date (wiki/sema changelog);
the first step of krida-retirement rung 3, which needs the expander chip
on the board record before `relay.py` can drive Krida relays through the
bus actor.


## 2026-09-10 — Non-admin admin messages are dropped, not executed (`b3cf3426`)

**What:** `gw_spaceheat/actors/scada.py` — `process_admin_dispatch`,
`process_admin_analog_dispatch` and `process_admin_keep_alive` now
`return` after logging "Ignoring … Expected admin!"; before, the branch
logged the refusal and fell through to wake Admin, renew the timeout and
route the event anyway. `tests/actors/test_admin_on_nolan.py::
test_non_admin_sender_is_refused` sends all three from hp-boss and
asserts TopState stays Auto and nothing is routed.

**Why:** the handlers said one thing and did another; a message from any
node could put the scada in Admin and drive an actuator. Found reading the
admin path for the peer-liveness chunk (`sh-node-actor-partition`); this
commit closes that chunk.

Also in the commit, docstring only, on `actors/api_tank_module.py`
`SimPicoSource`: the tick loop, the vdc-relay power coupling, the
SimLifeS / SimRebootS script and its layout source, and the limits (fixed
readings, scheduled death, reboots always succeed, no HTTP). **Why:** the
sim picos were read as "tests only"; the class runs in every sim layout,
and what it does and does not simulate should be readable at the class.

---

## 2026-09-10 — gwadmin offers every command a row's vocabularies allow, and owned rows indent

Commit `ca53f6d2` on `jm/spruce-unlimbo`. `RelayWidgetConfig.next_command` (one command per row) becomes
`offered_commands`: per vocabulary (`event_type`), a two-command
vocabulary offers the command whose `to_state` differs from the observed
state and a one-command vocabulary is offered when the observed state
equals its target. On `five-v-boss` in `PicoCycler` that is `TurnOff`
and `RebootPicos`; in `FiveVOff` it is `TurnOn` alone; mid-transition
nothing. The panel grows a second button, `p`, for the second offer
(`n` stays the first); both keys bind on the `Relays` widget, and the
second button is hidden when the row has one offer, so those rows keep
their single full-width button. The Name cell of an owned node indents
one step, whatever its depth, so pico-cycler and vdc-relay line up
under five-v-boss. Tests: `tests/test_misc/
test_admin_five_v_boss_row.py` (offers per state, the relay row, the
cycler row) and the indent assertion in `test_admin_row_order.py`. Also deleted:
`gwadmin/watch/widgets/relay_state_text.py`, a `RelayStateText` widget
no module imported, rendering through a `RelayWidgetConfig` method that
no longer existed.

**Why:** the spruce window (`experiments/archive/2026-09-08-five-v-boss-hold/`)
showed the five-v-boss row offering only `TurnOff`: `next_command`
picked the first command leading elsewhere, and `RebootPicos` leads to
`PicoCycler`, so in `PicoCycler` it was never chosen. The hold and the
reboot are both meant to be one keypress from the row.

## 2026-09-09 — pico-cycler reports each pico's state through machine.states (actual-spruce line)

Branch `jm/pico-state-reporting`, cut from `actual-spruce` (`30fc7f59`).
The replica of `d367ece5` on `jm/spruce-unlimbo` for the line running
on the house: gwsproto gains `SinglePicoState` (the published
`single.pico.state/000`: Alive, Flatlined, Zombie; default Flatlined),
the cycler drops its private two-value enum and sends one
`machine.states` row per pico, keyed by the pico-backed actor's handle,
at start, on every flip, and with each periodic report;
`tests/actors/test_pico_roster.py` witnesses the rows on both test
layouts. For that the cycler's pico discovery also accepts
`SimPicoTankModuleComponent`, as `api_tank_module.py` on this line
already does; the house layout has only real pico components, so the
box's roster is unchanged by it. No command, no `TriggerId` adoption,
no `Startup`; nothing else on the actor moves.

**Why:** which pico provoked a cycle was a log line the journal never
saw. The flatline row is sent before the cycle it provokes, so the
journal can read a cycle's cause off the pico whose row flipped just
before it, this season, without touching the report words.

## 2026-09-09 — is-simulated decompression: TaDeed read into a ValidationState; UnValidated refuses LTN offers (`4bb46035`)

Branch `jm/spruce-unlimbo`. gwsproto gains the twins of the three new
staging words (`ta.validation.state`, `ta.deed`, `slow.contract.rejection`)
with their tests and the deed axiom's rejecting test. The scada reads the
deed file at `settings.paths.tadeed` into a `validation_state`
(`UnValidated` when the file is absent), and `is_simulated` now answers
only from the layout (`has_simulated_component`), its sim-time job. In
`process_slow_contract_heartbeat` an `UnValidated` scada answers a
`Created` offer with `slow.contract.rejection` to the LTN and starts
nothing; the LTN logs the rejection and drops its pending contract. The
Krida and DFR multiplexers read the layout fact directly instead of the
scada bit. The test config dir gains a `ValidatedSimulatedAsset` deed
fixture copied beside the layout, so the existing LTN rig keeps passing;
`test_contract_rejection.py` deletes it and witnesses the refusal.

**Why:** the placeholder file's existence was standing in for three
different questions. Which silicon to drive went to the board record on
2026-09-05; this takes the trading question to a real word, so a bench
or a fresh install cannot enter an LTN contract until a validator has
attested it, and the LTN learns why instead of timing out.

## 2026-09-08 — remove a few gw prefixes (`d9f372e3`)

Branch `jm/spruce-unlimbo`. `GwCommandInterface`, `GwCommandTransition` and
`GwScadaCmdRefusalReason` become `CommandInterface`, `CommandTransition`
and `ScadaCmdRefusalReason`, modules renamed to match, across gwsproto,
the scada actors, gwadmin and the tests. The wire TypeNames
(`gw.command.interface`, `gw.command.transition`,
`gw.scada.cmd.refusal.reason`) are unchanged, and so are the rejecting
tests' function names: `test_axiom_coverage.py` keys them to the sema
TypeName (`test_gw_command_interface_axiom_<n>`), not the class.

**Why:** gwsproto's local names strip the `gw`/`gw1` namespace segment,
the same rule the snapshot consumers apply through sema's `local_names`;
these three were the only twins that kept it.

## 2026-09-08 — five-v-boss rung fixes: gwadmin row vocabularies, atomic labels, cycler Dormant row (`6cdf8a1d`)

Branch `jm/spruce-unlimbo`. The five-v-boss dev-broker rung
(`experiments/archive/2026-09-08-five-v-boss-hold/`) stopped at its first
command: the panel's row for five-v-boss took only `RebootPicos`.
`RelayWatchClient._get_relay_configs` keyed the scada's command
interfaces by node name, so a node with two vocabularies kept whichever
came last, and the row's single `event_type` could not have carried
both anyway. Each `CommandTransition` now carries its own event type
and a row's commands are the union over its node's interfaces; sending
looks the event type up from the command. The in-process test covers
the three commands and two event types the five-v-boss row offers.
Same run, the journal side: five-v-boss's off path reported its second
atomic as `TurnOn:TurningOff->FiveVOff`; each half of a path is now
labelled by the command that caused it (the vocabulary has no
confirmation event).
And the cycler's `GoDormant` ran the raw transition, so its Dormant
row reached the scada only on the next periodic report (72 s after the
command in one run, past 90 s in another); it now goes through
`trigger_event` like `WakeUp`, which sends the row at the transition.
Same commit, the leak the rung's tests surfaced: on a simulated layout the scada's constructor
started the sim-time paho thread against the broker, so every in-process
`ScadaApp.instantiate()` in the tests (22 files) leaked a thread that
churned while the live tests later in the run waited for their links,
timing some out. The listener is still built in the constructor but
starts in `Scada.start_tasks`, which only a running scada reaches; the
in-process tests never start it and nothing has to stop it. The
five-v-boss test file's own teardown for the leak is gone with it. A
teardown fixture that stopped every started listener was tried first
and cost the suite 27 s in thread joins.

## 2026-09-08 — five-v-boss: a hold on the 5 V above the pico-cycler (`4daec1ab`)

Branch `jm/spruce-unlimbo`. On site the 5 V supply had to be pulled by
hand for a pico swap: the panel could reboot the picos but not hold
them powered down while someone worked on the board. The cycler is
field-tested and stays as it is; the hold lives in a new command node
above it, `five-v-boss`, under the tree's root in every layout. At rest
the cycler owns `vdc-relay` under it (`auto.five-v-boss.pico-cycler.vdc-relay`);
on `TurnOff` the boss sends the cycler dormant, reparents the relay
under itself, opens it and holds `FiveVOff`; on `TurnOn` (or the
scada's `AutoWakesUp`, so LocalControl never inherits a dark fleet) it
closes the relay, hands it back and wakes the cycler. `RebootPicos` is
forwarded to the cycler under the command's TriggerId and the reply
passed back. gwsproto mirrors the seven staging words of the sema wave
(`turn.5v.on.off`, `five.v.boss.state`, `gw1.actor.class/014`,
`spaceheat.node.gt/303`, `new.command.tree/003`,
`scada.control.capabilities/002` with axiom 4b now unique on
(ActorName, EventType), the layout words' axiom 4); the tlayouts
snapshot and the closure registry refresh in the same wave (sema
`a241693`, tlayouts `c31414a`); both sim gens emit the node and the fixtures regenerate,
the hand-kept beech fixture by hand. `Scada.set_command_tree` reparents
`five-v-boss` under the root and shapes its subtree from the boss's
last reported state through the one `shape_five_v_subtree` the actor
also uses, replacing the hard-coded vdc-under-cycler lines; the scada's
AutoWakesUp sends it `wake.up`. `COMMAND_NODE_CLASSES` (the rows the
panel sees and whose state it gets live: five-v-boss, pico-cycler,
hp-boss) is split from `COMMAND_NODE_INTERFACES` (the vocabularies,
one entry per vocabulary; FiveVBoss has two, PicoCycler none). gwadmin
sorts rows by the owner chain from the top, so vdc-relay sits under the
cycler under five-v-boss. Tests: `tests/actors/test_five_v_boss.py`, 18
cases on both sim fixtures (the tree under every boss, each transition
and its reports, Busy / NotMyBoss / UnknownEvent, the forwarded reboot
end to end through the real cycler, a PicoMissing during the hold, the
wake-up paths); its fixture stops the sim-time listener on teardown,
the leak that was timing out the live tests once enough in-process apps
had been instantiated. The cycler, admin and prefix-closed tests move
to the new handles.

## 2026-09-08 — hp-boss hack assuming it starts in HpOff (`cdce340b`)

Branch `jm/spruce-unlimbo`. On the spruce admin window the hp-boss row
sat at `?` for the whole session and offered no button: the boss
constructed itself in `HpOn` and only reported a state on a change, so
with the call relay open at boot nothing ever reached the scada's
latest-state list, and a two-command row with no observed state offers
nothing. Worse for heating: LocalControl's TurnOn into that default was
treated as already done, and the relay never closed. The boss now boots
`HpOff`, matching the relay's boot posture, and reports that state in
`start()` the way the pico-cycler reports its roster. Test covers the
boot state and the start report.

## 2026-09-08 — command nodes answer their boss: DispatchAck on take, DispatchNack on refusal (`ea3365b5`)

Branch `jm/spruce-unlimbo`. The admin panel already tracks each
command it sends by TriggerId and toasts the reply, but no scada actor
sent one, so a click was never answered and a refusal (the cycler
mid-cycle) was invisible. The relay, the 0-10V outputer, the
pico-cycler and hp-boss now send `DispatchAck` to the commander once
the command is taken, before actuation, and `DispatchNack` with the
reason on the refusal paths that only logged: UnknownEvent for a wrong
event type or an event name the node's machine does not take, Busy for
the cycler outside PicosLive / AllZombies, OutOfRange for a DAC value.
hp-boss no longer treats an unknown event name as TurnOn, and acks the
idempotent TurnOn while already HpOn. NotMyBoss (a stale or wrong
handle) still only logs: the nack word's axiom 1 (ToHandle is the boss
of FromHandle) cannot hold for a reply to a sender that is not the
boss; that is the staging-word edit already decided in the design, and
those paths gain their nack when it ships. Tests:
`tests/actors/test_dispatch_replies.py`, one ack and one refusal case
per actor on both sim fixtures. gwadmin's toasts, in the same commit:
one line per reply to a command this panel sent,
"admin.buffer-bottom-elt-relay took OpenRelay" or "… refused
RebootPicos: Busy" (a DAC set reads "took set 65"); a reply to a command
this panel did not send is silent; the keep-alive toasts are gone, the
timer display already shows the renewal.

Squashed in after the 2026-09-08 spruce window: `Scada.process_admin_dispatch`
logged only the event name (`AdminDispatch event is CloseRelay`), and an
expander relay dispatch left no trace of which node it went to, since only
GPIO relays log their pin moves; reading the window meant inferring the
target from flow and the report's state rows. The line now carries the
event's ToHandle. Log text only; no test. The window itself ran on the
pre-squash tree `c8555abe` (this commit minus that line).

## 2026-09-08 — pico liveness: one rule for the three api actors, and the cycler guards from the open (`e0029d3d`)

Branch `jm/spruce-unlimbo`. Two paired flaws behind spurious pico
flatlines. The tank, BTU and flow actors each kept their own copy of
"is my pico posting": the tank module's rate limit compared its
last-report timestamp to 60 rather than the elapsed time, so once
missing it sent PicoMissing every 10 s loop tick, and its threshold was
one capture period where the other two used 2.5, so a single slow post
read as missing. A false PicoMissing is expensive: the cycler answers
it by power-cycling the shared VDC bus, every pico on the house reboots
and rejoins wifi as a herd (the 2026-08 pico gap analysis). All three
now hold a `PicoLiveness` (`actors/pico_liveness.py`, pure, clock
passed in): missing after 2.5 expected post periods, first report at
the crossing, one a minute while the silence lasts, a post resets it;
each actor contributes its expected post period and its channel list.
The flow module raises on a device type it has no period for instead
of returning None. The second flaw: the cycler's "ignore PicoMissing
within a minute of a cycle" guard stamped its clock at the relay close,
leaving the 5 s open window unguarded, so a pico cut by a commanded
cycle was marked Flatlined; the clock now starts at the relay-open
confirmation. Tests: `tests/actors/test_pico_liveness.py` (the rule,
and the tank module wired to it on both sim fixtures), the guard case
in `test_pico_cycler_command.py`. The BTU and flow actors have no
fixture layout; their wiring is covered by the shared class only.

## 2026-09-08 — admin panel follows the pico-cycler live (`adbd1d6f`)

Branch `jm/spruce-unlimbo`. The dev-broker witness for the Nolan admin
panel: a Reboot picos click showed PicosRebooting on the panel many
seconds late, because the cycler reports its transitions (and the
per-pico Alive/Flatlined roster) as `machine.states`, and the scada
forwards only `single.machine.state` to the admin link, so those rows
moved on the 30 s snapshot while relay and hp-boss rows moved live. The
scada's `machine.states` handler now forwards the latest state it
already builds through the same admin forward; the forward is limited
to a node's own state (the reported handle ends in the sender's name),
so the cycler's per-pico roster rows stay on the snapshot. gwadmin: the
command button's label is the event alone (the `n` key hint is gone); the
relay table groups a relay owned by an interior node directly under its
owner (vdc-relay under pico-cycler, hp-scada-ops-relay under hp-boss)
instead of sorting by name.

## 2026-09-08 — tank.module.params 200: pico reports its board and MicroPython version (`de477fd5` on jm/spruce-unlimbo; same change committed by hand on main, jm/spruce, actual-spruce)

Branch `jm/spruce-unlimbo`. gwsproto's `TankModuleParams` moves from the
twinless 110 to sema's `tank.module.params/200`, mirroring sema `d103725`:
required `PicoBoardVariant` (new enum twin `pico.board.variant`, default
`Unknown`) and `MicropythonVersion`, axiom 1 kept. The api-tank-module
actor echoes both back in its params reply. 200 is the only version the
scada accepts: a pico still on 110 firmware has its params post rejected
(a problem event per post) but its microvolts keep flowing, since that
path is gated on the layout's PicoHwUid and never on the handshake; what
it loses until reflash is the capture offset. Dual-version support was
not worth three divergent branches for a window that closes at the fleet
flash. `tank.module.params` leaves the conformance allowlist. The same
change goes to `dev` and `actual-spruce` by hand, since the two files
differ on each.

## 2026-09-07 — command interface for admin added (`cc6f3382`)

Branch `jm/spruce-unlimbo`. The gwadmin TUI showed no relays and no DACs
for a Nolan layout: the capabilities builder dereferenced the House0
`relay_multiplexer` node unguarded and the word required a Krida
component. gwsproto now mirrors sema `343fc9e`: `GwCommandInterface`,
`GwCommandTransition`, the `HpBossState` twin re-pointed at
`hp.boss.state` (no `gw1`), and `ScadaControlCapabilities` reshaped with
`CommandNodes` and `CommandInterfaces` and the cover axiom (an interface
for every relay or command node not under an interior command node).
Three rows leave the conformance allowlist. `Scada.control_capabilities`
builds the cover from the layout: relay interfaces from each relay's own
config (thin component on Nolan, Krida config list on House0), hp-boss and
the pico-cycler from the vocabulary the actors hard-code today (rung 2 of
the krida-retirement spoke moves that into the layout word). The scada
forwards `single.machine.state` to the admin link the way it forwards
relay readings, so interior rows follow live. gwadmin keeps one table: the
pico-cycler and hp-boss are rows beside the relays, each toggled in its
own vocabulary; the hp-boss rewrite pair, `relay_idx`, and the separate
Reboot picos button go. `test_control_capabilities_on_nolan` loses its
xfail and asserts the two interior rows.

## 2026-09-07 — gwsproto and gwadmin carry the dispatch ack/nack pair


Branch `jm/spruce-unlimbo`. gwsproto mirrors the sema words landed in sema
`f2168ed`: `DispatchAck` / `DispatchNack` (`gw.dispatch.ack` /
`gw.dispatch.nack`, axiom 1 ToHandleIsBoss), the
`GwScadaCmdRefusalReason` enum, and `AnalogDispatch` now carries its sema
docstring; `analog.dispatch`, `reboot.picos` and `pico.cycler.event` leave
the conformance allowlists. gwadmin's relay and DAC clients remember each
dispatch they publish by `TriggerId`, decode the pair off the admin link,
and hand the panel taken / refused with the reason, so an operator sees a
dropped command instead of silence. Why now: the acknowledgement decision
of 2026-09-07 (the node answers its boss directly; the scada-side senders
follow in the next commit).

## 2026-09-07 — dev-broker rung fixes: sim GPIO relay reports; cycler waits tied to their cycle

**What:** two fixes the pico-cycler dev-broker rung found. (1)
`Relay._gpio_actuate_and_report` skipped the pin write AND the report
when the board is simulated; it now skips only the pin write. The pin
atomic report, `send_state` and the `fsm.full.report` to the boss go out
as on a real board. `tests/actors/test_relay_gpio_sim.py`: the nolan
pair's vdc-relay, commanded by the pico-cycler, answers with the full
report under the command's `TriggerId`. (2) The cycler's relay-open and
pico-reboot waits capture the cycle's `TriggerId` when spawned and do
nothing if a different cycle is running when they fire; two tests in
`tests/actors/test_pico_cycler_command.py` pin each wait to its cycle.

**Why:** the dev-broker rung for the pico-cycler command
(`experiments/archive/2026-09-07-admin-reboots-picos/`) stalled in run 1 at its
first cycle: the cycler waits for the relay's confirmation before
closing it again, so on a sim board no cycle ever completed and no sim
pico ever rebooted; the relay's state had committed, only its word to
the boss was missing. With that fixed, run 2 showed the commanded cycle
confirmed rebooted 3 s after its close: the self-provoked cycle's 60 s
wait fired into it. Cycles closer than 60 s apart (a command or a zombie
shake after a flatline cycle) got a false `ConfirmRebooted` and an early
`fsm.full.report`.

## 2026-09-07 — gwadmin: a Reboot picos button beside the relay list

**What:** `RelayWatchClient.send_reboot_picos` publishes `admin.dispatch`
whose trigger is `fsm.event` `admin` → `admin.pico-cycler`, `EventType`
`reboot.picos`, fresh `TriggerId`; a `RebootPicosButton` in the relays
section sends it with the usual timeout and restarts the admin timer,
`p` is its key. No scada change: `process_admin_dispatch` already routes
any `fsm.event` to the actor named by `ToHandle`'s last segment.
`tests/actors/test_admin_reboots_picos.py` runs gwadmin's client method
against a capturing admin client and feeds the dispatch it published
through `Scada.process_admin_dispatch`: the cycler ends in RelayOpening
and the relay open carries the dispatch's `TriggerId` (both sim
fixtures). The loop's second half (relay cycling, sim picos dying and
rebooting, the full report journaled) is the dev-broker rung.

**Why:** with the cycler awake under admin, a sick pico during a long
admin window (the 2026-09-06 sweep lost nineteen minutes to one) needs
a hand on the cycler from the same screen that holds the relays.

## 2026-09-07 — pico-cycler takes one command from its boss: reboot the picos

**What:** the cycler accepts `fsm.event` with `EventType` `reboot.picos`
addressed to its live handle from its immediate boss (under admin,
`admin` → `admin.pico-cycler`), maps it onto the existing `ShakeZombies`
transition and adopts the commander's `TriggerId`, so the cycle's
`fsm.full.report` carries the command's id, as a relay's does. Any other
commander, handle, or event type is refused the way `relay.py` refuses
one (a `bad_boss` glitch, nothing else). The boot-time cycle enters
through a new `Startup` event instead of `PicoMissing`, so the journal
stops recording a missing pico that was never missing. Both enum words
(`reboot.picos`, new; `pico.cycler.event` gaining `Startup`) exist in
gwsproto only for now and sit on the conformance test's no-word
allowlist; registering them in sema is deferred (spoke note).
`tests/actors/test_pico_cycler_command.py` witnesses, on both sim
fixtures, the accepted command with the adopted id, the three refusals,
and the `Startup` entry.

**Why:** with the cycler awake under admin (the interior-subtree rule),
nothing let admin ask it for anything; a long admin window with a sick
pico needed a way to provoke a cycle without reaching through to the
relay. The provocation stays structured: the entering event says what
kind, the `TriggerId` says who, the per-pico rows say which pico.

## 2026-09-07 — pico-cycler reports each pico's state through machine.states

**What:** `single.pico.state` (Alive / Flatlined / Zombie) mirrored in
gwsproto; the cycler's in-process two-value enum goes. The cycler sends a
`machine.states` row per pico, `MachineHandle` the pico-backed actor's
node handle, at start, on every change (a pico flatlines before the
cycle it provokes is triggered; comes back alive; crosses the zombie
threshold), and in its periodic state report. The scada already folds
machine states into `report`, so the roster reaches the journal with no
new plumbing. `tests/actors/test_pico_roster.py` witnesses, on both sim
fixtures, that the flatlined pico's row is sent before the cycler's own
transition and that the others read Alive.

**Why:** "which pico provoked this power cycle" is read off state, not a
prose comment: the journal shows the roster at the moment the cycle
fired, and a cycle's cause is the pico whose row flipped just before it.

## 2026-09-07 — sim tank picos post readings, live, and die on a schedule

**What:** `ApiTankModule` runs a simulated pico when its component is
`sim.pico.tank.module.component.gt`: `SimPicoSource` (in
`api_tank_module.py`) posts a fixed stratified microvolt profile to the
actor itself at the channel's capture period, goes silent `SimLifeS`
after each boot, loses power when the vdc relay opens, and boots again
`SimRebootS` after the relay closes following an open. The actor's
`sim_pico_main` task ticks it once a second and feeds it each new
`vdc-relay` row of the scada's `latest_machine_state`. Both fields are
optional on the sim word and mirrored on the gwsproto twin; absence means
no scripted death and no reboot. The sema closure copy and the two sim
fixtures (`gw.house0.sim.layout.json`, `gw.nolan.layout.json`, 120 / 20
on every sim tank) refresh from tlayouts. `tests/actors/test_sim_pico.py`
drives the source with explicit instants (no clock tricks) and checks the
actor builds and feeds it on both sim fixtures.

**Why:** Every sim layout declares a sim pico per tank and nothing feeds
it, so sim tank actors went silent after the 60 s capture period and
sim houses have never had tank temperatures. The pico-cycler now sees
sim picos, and its loop (flatline, cycle, rejoin, zombie) needs a pico
that actually posts, dies, and reboots to be witnessed; the full loop is
the next rung on the dev broker. The source lives in the actor, not the
plant, as a choice to re-evaluate once the terminal-asset plant carries
tank physics.

## 2026-09-07 — pico-cycler keeps its subtree under every boss; vdc hack retired

**What:** `Scada.set_command_tree` reparents the pico-cycler as an interior
node under the tree's root (`admin.pico-cycler` when admin holds the tree,
`auto.pico-cycler` otherwise) and keeps `vdc-relay` under it, the same
shape hp-boss already has; `HACK_VDC_RELAY_NAME` and the HACK comments on
the dormancy transitions go. The cycler is not sent `GoDormant` or
`WakeUp` on the Auto transitions: it runs in every top state. Tests in
`tests/actors/test_command_tree_prefix_closed.py` pin the admin shape on
all three fixtures and witness a flatlined pico being cycled while admin
holds the tree (the cycler's `FsmEvent` to `admin.pico-cycler.vdc-relay`
constructs and is addressed to the relay's live handle). Writing that
witness found the cycler's pico discovery skipped
`SimPicoTankModuleComponent`, so on every sim layout it held no picos; it
now accepts the sim class as the tank-module actor already did.

**Why:** An interior node keeps its subtree; tree rewrites reparent
delegates and never reach through them. The 2026-09-06 spruce sweep lost
nineteen minutes of window because admin's tree had taken the relay away
from a dormant cycler and a flatlined BTU-meter pico stayed down. The
cycler's boss is the tree root rather than local-control or leaf-ally
because neither of those ever commands it; admin will (a `RebootPicos`
command, next), and the scada itself does in auto. Dormant keeps its one
meaning, "this node became a leaf", for a future mode that touches no
relay at all.

## 2026-09-07 — hp-boss admin drive becomes a live test

**What:** `tests/actors/test_hp_boss_live.py`: a running Nolan scada on the
test mosquitto, the admin package's own `AdminClient` on the admin side.
Admin dispatches TurnOff then TurnOn to `admin.hp-boss` and releases; the
test waits for the scada to wake into Admin, hp-boss to command the call
relay at its handle under admin (the relay confirms at the sim pin and
reports back to hp-boss), and LocalControl to return to Normal after
release. The House0 pairs are present but commented out.

**Why:** The local sim drive of 2026-09-07 (experiments repo) proved the
path once against the dev rabbit; a proof that runs in CI has to ride the
repo's mosquitto, which the admin tests already do. Admin is a real MQTT
client here rather than an in-process `process_scada_message`, so the wire
shape the TUI sends is what the scada decodes. The House0 pairs wait: the
TurnOn leg there needs a `SiegLoopReady` from a sieg-loop actor that has
never run unsupervised, so those rows come back with the sieg refactor.

## 2026-09-07 — hp-boss drops its actuators-ready gate; Nolan LC wakes to Normal

**What:** `HpBoss` no longer waits for `ActuatorsReady` before acting on a
command, and the scada no longer lists it as an actuators-ready dependent.
`NolanLocalControl`'s `TopWakeUp` lands in `Normal` instead of `Monitor`
(HACK, marked in the transition table). Tests: the hp-boss tests stop
setting `actuators_ready` by hand; the Nolan top-machine round trip
expects `Normal` after wake.

**Why:** The local sim drive (2026-09-07) showed hp-boss ignoring every
command, admin's and LocalControl's alike, with "actuators not ready":
the scada's `ActuatorsReady` fires only once the Krida relay multiplexer
and the zero-ten multiplexer report, and a Nolan layout has neither node.
The gate added nothing on a gw108, where the relay actor defers a command
until its boot adoption completes and retries through the verify loop.
The board-generic required-actuator set is krida-retirement's. The
in-process test had hidden the gap by setting the flag. The Monitor
landing left the Nolan TOU loop idle after every admin release; waking to
Normal is a hack until ops selects the strategy (control-strategy
selection).

## 2026-09-07 — hp-boss is the heat pump's command node in every layout

**What:** Both command-tree rewrites (`Scada.set_command_tree`,
`CommandNode.set_command_tree`) place hp-boss under the boss and
`hp-scada-ops-relay` under hp-boss in every layout; the sieg-loop pair
rides only when the ops word says the loop is used. The two `hp_boss`
properties lose their sieg gate; hp-boss joins the actuator-ready
dependents everywhere. `send_state_command` learns hp-boss's vocabulary
(`TurnHpOnOff`), so House0 `turn_on_HP`/`turn_off_HP` and the Nolan TOU
sequences command hp-boss instead of the relay. The admin `to_name ==
"hp-boss"` rewrite in `scada.py` is deleted. `HpBoss.process_fsm_event`
returns after the `bad_boss` glitch and, in the sieg-less strategy, sets
and reports `HpOn` on TurnOn; its four copies of the state report collapse
into `report_state`. First hp-boss tests
(`tests/actors/test_hp_boss.py`): tree placement for every boss on all
three fixtures, both strategies, a stale-boss command changing nothing,
and admin turning the heat pump on and off through hp-boss on the Nolan
fixture. Nolan sequencing test targets updated.

**Why:** hp-boss was conditional on the sieg loop everywhere, so a
sieg-less house had no heat-pump command node and admin's dispatch was
re-addressed to a relay handle that does not exist under admin in a sieg
layout (the relay rejects it). The layout words already require the
hp-boss node in every family; the actor now matches: it always runs, and
`UseSiegLoop` selects its strategy rather than its existence. The
missing `return` let a mis-addressed command execute after being logged
as ignored; the sieg-less TurnOn left the reported state at `HpOff`.

## 2026-09-07 — Rename sieg_valve_dormant to sieg_valve_hold

**What:** `HydronicHouse0Base.sieg_valve_dormant` becomes `sieg_valve_hold`
(five call sites: sieg_loop, tou_base, both House0 leaf allies).

**Why:** In scada code "Dormant" names one thing: an actor whose node is a
leaf of the current command tree (LocalControl and LeafAlly top states,
pico-cycler). The sieg valve method used the same word for "stop driving
the valve", a second meaning that would blur the tree invariant the
command-tree matrix tests. Renamed before that work starts.

---

## 2026-09-08 — conformance: report.event no longer drifts (`609e4085`)

Branch `jm/spruce-unlimbo`. `report.event/004` is published in sema, so
gwsproto's pin matches the registry and the conformance test's known
type-version drift list empties. layout.lite keeps being sent: the
journal on hw1-1 reads it to interpret the data channels, so a scada
that sends none produces readings nothing downstream can name; spruce
stays off rmqbot until `layout.lite` is published with its closure.

## 2026-09-08 — a command to the wrong handle gets a NotMyBoss nack (`a22c4cc7`)

Branch `jm/spruce-unlimbo`. The four command nodes (relay, 0-10V
outputer, pico-cycler, hp-boss) answered every refusal but one: a
command addressed to a handle that is not the node's live handle
(admin sending to `admin.relay` while the relay lives at `auto.relay`)
was logged and dropped, and the sender saw nothing. Each such branch
now sends `gw.dispatch.nack` with reason NotMyBoss back to the sender,
through the same `command_reply.nack` path as the other refusals. That
reply goes to a sender who is by definition not the node's boss, so the
gwsproto `DispatchNack` mirror drops `check_axiom_1` and its test in
step with the sema word, which dropped the axiom in place. One
NotMyBoss test per actor in `tests/actors/test_dispatch_replies.py`.

## 2026-09-06 — HACK: vdc-relay stays under the pico-cycler when admin takes the tree (`829038b2`)

The spruce pump-speed window lost a whole run's flow data: the window
boot power-cycled the picos, the secondary BTU pico did not rejoin, and
the pico-cycler, sent dormant when admin woke the scada, could not cycle
it back (`pico-cycler-command.md` "Field evidence"). Until the cycler
has a command interface admin can talk to, this hack keeps the cycler
running in every top state and leaves `vdc-relay` under
`auto.pico-cycler` when `Scada.set_command_tree` rewrites the forest for
admin, so admin talks to neither the cycler nor its relay. Hard-coded
by name and marked as the hack it is; the design removes it by giving
the cycler a boss command and reparenting the interior node. Tested on
all three fixtures: admin's tree keeps `auto.pico-cycler.vdc-relay`, and
`AutoGoesDormant` sends `GoDormant` to leaf-ally and local-control only.

## 2026-09-06 — patch linear.one.dimensional.calibration snafu (`a6833464`)

Rehearsing the spruce pump-speed window on the laptop, the regenerated
spruce artifact refused to boot: `DerivedGenerator` rejected its four
affine depth channels, whose `linear.one.dimensional.calibration` said
Version `001` while gwsproto pins `000` (sema's only version since the
2026-08-13 staging squash; tlayouts hand-built the dict with the old
version). Nothing caught it: `derived.channel.gt/002` types
`Parameters` as a bare object and declares no dependency on the
calibration word, so the word was outside the layout closure and the
reverse conformance check never saw it, and the Nolan fixture (sim
tanks, identity throughout) had no affine channel for the artifact-boot
test to trip on. Decided with Jessica: no sema change; tlayouts seeds
the word into its snapshot and constructs the calibration through the
class. This commit is the scada side: the vendored closure copy
refreshed from that snapshot, so the standing reverse check now covers
the word (twin at `000`, verified); the Nolan fixture is the regenerated
sim pair, whose sim tanks carry spruce's calibration so four affine
channels boot in the suite; the mirror's docstring names `/000`, the
version it pins.

## 2026-09-05 — is_simulated docstring names its future job: the clock

Docstring only. After the decompression the property has one reader, the
sim-time bridge. The note says validation (`ValidationState`, from the
TaDeed) and silicon (the board record) are no longer its business, and
that its future is choosing between `time.time()` and the coordinator's
simulated timestep, so nobody deletes it as dead.

## 2026-09-05 — Board-resident actors pick real or fake silicon from the board record; the fake control-input branches go

The honeysuckle bench (`experiments/archive/2026-09-05-dac-output-bench/`) could
not reach the real MCP4728: `I2cBus` chose `SimI2c` because the derived
`is_simulated` was true (no TaDeed, two sim tank modules), even though
the layout's board record is a real `Gw108RevB`. That bit answers "is
this scada a real terminal asset", and hardware backend selection is a
different question the layout already answers per device. Now the board
component exposes `simulated` (its record's DeviceType is in
`gw1.sim.device.type`, i.e. `SimGw108`) and the four gw108 actors read
it: `I2cBus` picks `SimI2c` or smbus2 from `layout.scada_board()`,
`Relay` (GPIO relays) and `GpioSensor` import RPi.GPIO only on a real
board, and `I2cThermistorReader` loses its dummy-volts branch and always
reads through the bus; `SimI2c` gains a `SimAds1115` at the board's
thermistor ADC addresses so a sim read still classifies. The Krida and
DFR multiplexers keep the derived bit for now: the House0 component
vocabulary has no sim twin for them, and both retire in the krida shift.
Tests drop their `is_simulated = False` overrides; a new test pins the
selection on the Nolan fixture (SimGw108) and the sim ADC read path.

The same bit also faked control inputs: House0 set every tank to 70 F,
`HydronicNode` skipped zone setpoints and reported never cold, and the LTN
pinned tank temps two different ways (60000 raw in the snapshot handler,
140 F in its temperature pass) under its own `LtnSettings.is_simulated`.
None of that was a simulation fact. The code beneath already handles
absent data (partial dicts, `fill_missing_store_temps`, an empty setpoint
scan meaning not cold), and the sim fixtures now deliver readings from
sim sensors, so the constants only hid the plant from the control logic
and gave a sim house with a dead sensor the opposite behavior of a real
one. All four branches, `SIMULATED_TANK_TEMP_F` and the LTN flag are
deleted. `tests/test_sim_terminal_asset_end_to_end.py` is an all-comment
placeholder for the largest test the simulated-test-environment design
builds toward, with the functional requirements it can carry and how the
DAC bench rung would run under it. `DerivedGenerator` and `TouBase` also
copied the bit into `self.is_simulated` only to log it; those reads are
deleted too, so the remaining readers (Scada's sim-time bridge, the Krida
and DFR multiplexers) are the whole list.

## 2026-09-05 — Admin seam on Nolan: capabilities and dispatch tests; outputer names its dispatch and its EEPROM read; proactor pin to v4.1.13+jm2

The 2026-09-05 honeysuckle bench (`experiments/archive/2026-09-05-dac-output-bench/`)
reported the admin dispatch never reaching `ZeroTenOutputer` and the
EEPROM verify reprogramming every boot. Both traced to one cause the log
named in its first lines: the pi booted `SIMULATED`, so `I2cBus` ran the
fake chip (the honeysuckle layout carries sim tank modules and the box
has no TaDeed, and realness is derived from both). The comparison and the
routing were right; the success paths were silent. `tests/actors/
test_admin_on_nolan.py` pins the routing on a live Nolan scada (an
`AdminAnalogDispatch` in the admin client's wire shape lands in the
outputer under the admin tree and the level reports on the channel) and
pins the capabilities projection on Nolan as a strict xfail: it fails on
the House0 relay-multiplexer lookup until `scada.control.capabilities`
stops requiring a Krida component. `test_zero_ten_outputer.py` feeds the verify
the 24 bytes captured on the bench and asserts no mismatch. The outputer
logs an accepted dispatch (handle, volts x10, code) and the reprogram
glitch names the (code, vref, gain) read against the layout's, so the
next bench log shows what the chip held.

The bench also ran the admin link with the wrong password key, and the
scada log said "connected" then dropped, every cycle, with no cause.
The fix is in the proactor fork (`3e5087f`, tag `v4.1.13+jm2`): a
refused CONNACK now rides the connect-failed edge and is logged with its
reason code (the proactor changelog has the mechanism and the
real-broker run). The pin moves in every `requirements/*.in` and the
compiled `*.txt` that carry it, by editing the tag rather than
recompiling, so nothing else in the pins moves.

## 2026-09-04 — Nolan axiom 5 clause c mirrored; reverse allowlist empty (`5940d1b9`)

`NolanLayout.check_axiom_5` gains clause c (`secondary-010v` with
ActorClass `ZeroTenOutputer` and a ComponentId that is an
`I2cDacOutputComponentGt` in Components) with a rejecting test per
failure; the closure copy at `sema_closure/registry.yaml` refreshes to
the tlayouts snapshot at sema `d6f59e7`, and the reverse-conformance
allowlist empties: the writer trio the layout words admitted with no
gwsproto twin is out of their unions. The Nolan sim pair in
`tests/config` regenerates from tlayouts.

## 2026-09-04 — DAC output actuator: ZeroTenOutputer drives the gw108 DAC (`341c99de`)

The 0-10V output on the gw108 becomes an actuator on the relay pattern:
one node, one board-resident component, one leaf in the command tree.
gwsproto mirrors `i2c.dac.output.component.gt` and `dac.output.config`
(the reverse conformance allowlist empties) and drops the three writer
mirrors sema orphaned in `912660c` with the writer data class and the
`I2cDacWriter` actor, which held EEPROM defaults but took no command.
`ZeroTenOutputer` now keys its mechanism on the component the way
`Relay` does: an `I2cDacOutputComponent` resolves its DAC channel
against the board record and drives it through `I2cBus` (boot EEPROM
verify, Multi-Write of the last commanded level, 60 s re-assert), while
a node with no component keeps the House0 path through the DFR
multiplexer. `AnalogDispatch.Value` stays volts times ten (0-100), the
unit the multiplexer and the House0 senders already use, and a
successful write reports the channel. The Nolan fixture regenerates from
tlayouts with `secondary-010v` in place of `gw108-dac2-writer`;
`test_zero_ten_outputer.py` replaces the writer test on the sim chip.
The reverse conformance allowlist now names the orphaned writer trio
instead: the layout words' Components unions in sema still admit them,
so the closure reaches words the scada no longer decodes — a sema-side
union edit clears it.

---

## 2026-09-04 — conformance sweep checks the layout closure in reverse (`8166acc6`)

The gwsproto ↔ sema sweep ran one direction only: every gwsproto pin
against sema's latest. A word landing in sema with no gwsproto twin
was invisible to it, which is how the DAC output words
(`dac.output.config`, `i2c.dac.output.component.gt`, sema `912660c`)
sat two sessions without mirrors. The package now vendors a copy of
the tlayouts snapshot registry (`sema_closure/registry.yaml`, the
layout words' dependency closure) and the tool reports every closure
type or enum with no gwsproto twin or an off-version one; the standing
test requires the copy to exist and carries exact-match allowlists for
the two DAC words (burn down with the actuator move) and the two enums
the closure still reaches at 001. The copy is kept in step with the
snapshot by a Stop hook in the wiki tools. The class enumerator also
learned to see snake-field types (`type_name`), so the Hubitat poller
pair now takes the forward checks too.

---

## 2026-09-03 — add command tree axioms (`cc44c626`)

The three axioms sema landed in `998b9c7` get their gwsproto validators
and rejecting tests, and leave the coverage allowlists: `House0Layout`
axiom 12 and `NolanLayout` axiom 10 (`CommandableHeatPump`, both
clauses), the two `RequiredHeatpumpEquipment` checks skipping the
declared node, and `NewCommandTree` axiom 2 (`ActuatorLeaves`).
`HydronicLayout.actuators` returns the declared heat-pump node beside
the relays and 0-10V outputs, so tree code that walks actuators sees
the twin without knowing its name. Fixtures stay undeclared. The layout
words also took the tree word's two shape axioms (House0 13 and 14,
Nolan 11 and 12), so one implementation of PrefixClosedHandles and
ActuatorLeaves now lives in `type_helpers/command_tree_axioms.py` and
all three types call it with their own axiom label.

---

## 2026-09-03 — Adjust gw.hydronic type - doesn't have strategy, DOES have HpCommandNodeName (`cd6244dd`)

`FlowManifoldVariant` was a three-value gwsproto enum with no sema word
that had collapsed to a has-sieg bool with a family name (its Nolan
value was never assigned). It is deleted with its conformance allowlist
entry and nothing replaces it: a `gw.house0.layout` plant has the loop
by definition (axiom 3), so the dc-side sieg-manifold channel check it
gated (a name-for-name duplicate of the word's axiom 8) goes too, and
`House0LoadArgs`, left with no fields, collapses into `LoadArgs`. Family
facts live in the layout word, not in per-family load args. `Hydronic.Strategy`
leaves the sema word (invariant per layout word), so the LocalControl
loader picks the Nolan implementation by `isinstance` on the loaded
layout word instead of a string compare; the mirror drops the field and
gains sema's optional `HpCommandNodeName`. The three new sema axioms
(CommandableHeatPump on both layout words, ActuatorLeaves on
new.command.tree) are recorded as known unported debt in the coverage
allowlist until their port lands. Fixtures drop the Hydronic Strategy.

---

## 2026-09-03 — LayoutLite carries HardwareLayoutTypeName instead of Strategy (`0d4ec979`)

Mirrors sema `7c3e0bd`. The projection's `Strategy` was filled from the
runtime layout's flow-manifold variant, an enum with no sema word whose
Nolan value was never assigned, so a Nolan scada announced itself as
House0. The scada now sends the TypeName of the layout word it loaded
(`HydronicLayout.layout_type_name`), the family every consumer of the
projection branches on. `FlowManifoldVariant` keeps one reader, the
has-sieg gate in the layout's House0 validation.

---

## 2026-09-03 — sieg loop information comes from layout and operational params (`d4faae53`)

Mirrors sema's hydronic sieg split. `Hydronic` loses `SiegLoopPlumbed`,
`UseSiegLoop` and axiom 1 (the remaining axioms renumber);
`House0OperationalParams` gains `UseSiegLoop`. The runtime layout's
`flow_manifold_variant` now follows the presence of a SiegLoop-classed
node, and every `layout.use_sieg_loop` read moves to the operational
params through one accessor on `ScadaData` (false for Nolan, whose word
has no flag). Hydronic axiom 1 lands as an assembly check in
`sema_to_dc`: ops saying use the loop while the layout has no SiegLoop
node refuses the boot. The dc-side sieg actor checks retire with it —
"not using ⇒ no sieg-loop node" was the HAS/USING conflation the House0
word already dropped (sieg-loop is an unconditional command node,
dormant when unused). All three layout fixtures and both House0 ops
fixtures move the flag.

---

## 2026-09-02 — sim-House0 pair boots beside beech; SimHpIdu (`31a97366`)

The tlayouts sim-House0 pair lands as `tests/config/gw.house0.sim.*`:
the beech family word in its all-sim shape (mechanical-dial zone with a
sim temperature sensor, sim sensors behind every flow position and the
sieg cold side, non-descript sim heat-pump parts, no Hubitat). The
prefix-closed command-tree test and the House0 layout named-type tests
run over both House0 pairs. `SimDeviceType` gains `SimHpIdu`.

## 2026-09-02 — hubitat_interface: import time to ungate async polling (`98291cb6`)

`HubitatWebEventHandler.__call__` stamps its SyncedReadings with
`time.time()` but the module never imported `time`; the bare except
around it swallowed the NameError, so every Hubitat web-listen event
(the thermostat's push on a state change) was dropped silently, on
`main` and in the field. Only the periodic MakerAPI poll has ever
delivered thermostat readings. The import alone does not revive the
path: the stat node runs under `s2` and the hub's web server under
`s`, so handler registration still never meets. That, a sim
thermostat, setpoint-discovery cleanup and coverage are queued in the
spruce-unlimbo design.

## 2026-09-02 — gw.house0.layout axioms 10-11 mirrored; House0 fixture declares its zone circuit and LG heat-pump parts (`050fdd54`)

`House0Layout` mirrors the House0 word's new `RequiredActuators`
(axiom 10) and `RequiredHeatpumpEquipment` (axiom 11), with a rejecting
test per clause; the Components union admits `DeviceComponentGt` and the
DeviceTypes union `HpDeviceTypeGt`. The hand-kept `gw.house0` fixture
now represents beech in the real shape: `hp-odu` binds an LG
`ARUM048GSS5` component, a new `hp-idu` node binds the LG Hydro Kit
`ARNH423K3A4`, and the main zone declares its call circuit —
`FromThermostat` through the Honeywell T6 poller (Thermostat.ComponentId
the poller component), whitewire on the eGauge `zone1-main-whitewire-pwr`
channel, zone TempChannelName `zone1-main-temp`. Under `sema validate`
the fixture's error set is byte-identical before and after this change:
three DataChannels still carry the retired InPowerMetering flag and the
electric-meter, web-server, hubitat and poller components predate their
words' current config shape. That is the pre-existing gap the House0
generator fold-in closes; the scada suite validates through the mirror.

## 2026-09-02 — gw.nolan.layout axioms 3-9 mirrored; tank1 element names; sim device types are a vocabulary (`0311749b`)

Mirrors sema's Nolan reshape: `NolanLayout` carries the nine axioms in
the names-tier order (Core / CommandNodes / RequiredActuators /
RequiredHeatpumpEquipment / ComponentBinding / RequiredSensing /
SingleStoreTank), with two small helpers for the exact-match and
effective-handle checks the core and command axioms share.
`tests/named_types/test_gw_nolan_layout.py` gets a rejecting case per
clause; the former standalone component-binding test is axiom 7 now.

Store-tank element names go per tank: `TankNodeNames` gains `top_elt`,
`bottom_elt` and their relays, `TankChannelNames` the element power and
relay-state channels; the flat store-elt constants leave
`HydronicSpaceheatNodeNames` / `HydronicSpaceheatChannelNames` and the
Nolan copies leave `NolanNodeNames`, with the layout's two store-relay
properties repointed through `TankNodeNames(1)`. The buffer element
power channels are named on the hydronic tier.

Simulated devices are their own vocabulary (`gw1.sim.device.type`):
`SimDeviceType` joins the enums, the four `GridworksSim*` values leave
`DeviceType`, and `has_simulated_component` tests membership in the
sim vocabulary instead of matching a name prefix. The sim power-meter
driver keys on `SimDeviceType.SimPowerMeter`. `DeviceType` gains the
maple Ecodan and beech/oak LG nameplates. The Nolan fixture pair
regenerates from tlayouts; the hand-maintained House0 fixture takes the
two sim value renames by hand.

## 2026-08-31 — gw.nolan.layout axioms 3-8 mirrored; fixture pair on the required Nolan surface (`bca080f7`)

The fixture pair regenerates under gw.nolan.layout axioms 3-8 (sema
`44937ad`, tlayouts `4be7fdc`): nine plant relays incl. the charge valve;
hp-odu/hp-ctrl-box forced with their power channels; hp-boss / backup /
scada-blind leave the Nolan skeleton; the HP parts ride
`device.component.gt` with the hp device-type records. gwsproto mirrors:
new `DeviceComponentGt`, hp record classes join `NolanDeviceType`, axiom 3
renamed RequiredRelays, axioms 4-8 ported.
`tests/named_types/test_gw_nolan_layout.py` carries a rejecting test per
axiom (chosen so the intended axiom fires, not an earlier one). The i2c
bus/thermistor fixtures stop appending their own bus node — the layout now
declares it, and appending tripped axiom 6's exactly-one (the axiom's
first catch: a test harness lying). The hand-touched `gw.house0` fixture
edits (thermistor-common removal) ride along. (`4d5e552a` "squash": a
one-line relay test fixup.)

## 2026-08-31 — nolan sim pair authored in tlayouts; sim_boot/sim_layout retire (`617b5370`)

The suite's Nolan pair is the tlayouts-emitted sim-spruce artifact
(sim tanks/BTUs, `GridworksSimGw108` board twin,
`d1.isone.me.versant.keene.spruce.*`), so `sim_boot.py` and
`sim_layout.py` are deleted: layout transformation was authoring-time work
(now the generator's), the boot is the ordinary `ScadaApp` path (a
simulated scada differs only by its artifacts — sim components + no
`tadeed.json` — per the derived `is_simulated`), and the bounded-run check
is queued as an `experiments/` harness over the normal entrypoint.
`test_spruce_sim_boot.py` → `test_artifact_instantiation.py` (it never
used sim_boot; it instantiates the ordinary app on the pair). Tests that
encoded the old bench-flavored fixture move to the sim-spruce truth: zone
names, the seven-channel transactive boundary (22430 W aggregate),
nameplates, the sim board DeviceType.

## 2026-09-02 — Gw108 is now rev B, various minor (`963ccddc`)

Three layouts exist in the field: gw.house0.layout (has a siegenthaler
loop — beech, maple), gw.nolan.layout, and the sieg-less house0 topology
(oak, fir, elm — the coming gw.house0.no.sieg). The test fixture had been
quietly modeling the third (UseSiegLoop false), so it moves to the family
the word now means: sieg surface hand-authored in (sieg-loop node with
SiegLoop actor, sieg-cold / sieg-flow / sieg-flow-hz, plus the missing
dist-flow / store-flow), UseSiegLoop/SiegLoopPlumbed true, five new
capture tunings in the ops fixture. gwsproto mirrors the sema in-place
staging reshape (same sitting, sema `jm/layout-word-axioms`): House0
axioms renumbered 1-9 — Core/Command Name+ActorClass contracts (hp-boss
and sieg-loop unconditional command nodes, dormant when unused; HAS-sieg
is topology, USING it is operational), RequiredSensing, unconditional
SiegManifoldChannels; SiegActorConsistency dropped. Nolan drops
RequiredBoardActors (layouts do not determine sensing/actuation
hardware) and RequiredSensing gains the four resistive-element power
channels, moves pico-cycler RequiredActors→RequiredCommandNodes, and
adds hp-boss there — a required command node in EVERY layout; the Nolan
fixture pair regenerates from tlayouts with the hp-boss node (HpBoss,
auto.lc.n.hp-boss), which the app instantiates cleanly. New rejecting
tests for House0 axioms 2/3/7/8, the Nolan elt-pwr clause, and Nolan's
hp-boss requirement; axiom-coverage allowlists updated to the moved
debt. gwsproto now mirrors EVERY sema axiom — the KNOWN_UNPORTED
allowlist is empty: House0 6 (TransactivePowerChannel) and 9
(SystemModelEnergyChannels) ported, gw.hydronic 3 (CircuitResolution)
and 4 (LearnedNeedsTempChannel) ported, each with a rejecting test.
`ActorClass` mirror gains HpTwin; `Gw1DeviceType` mirror renames
GridworksScadaGw108 → Gw108RevB, and `scada_gw108.py` is DELETED — the
gw108 board record's authoring source is tlayouts' vendored sema
instance, scada only decodes it out of layout artifacts (the round-trip
test keeps its krida half). The Nolan pair resynced to the
regen through the rebuilt tlayouts snapshot (now 85 nodes: the gw108
board's and web server's equipment nodes arrived — every Nolan
component is HAD by exactly one ShNode, the ComponentBinding shape).
`CoreNodeNames` gains `web_server`; ComponentBinding tests guard both
fixture pairs (House0's skipped until the krida retirement unwinds the
14-node multichannel component). Suite 242 passed /
1 skipped. Known: the House0 fixture still carries one pre-existing
sema-validate failure (WebServerComponentGt.I2cAddressList extra
field) — queued.

## 2026-09-01 — sh_node_actor partition + disjoint names tiers (`bd13a371`)

One commit, two interleaved concerns (a clean split stopped being
possible mid-stream; suite green at 231/1 throughout).

**The partition:** the five-strata god base splits per the partition
spoke: `sh_node_actor.py` keeps actor infrastructure (A); command-tree
mechanics (B) move to `actors/command_node.py`, inherited by interior
tree nodes only, with the three `new.command.tree` construction sites
funneled through one `publish_command_tree()`; actuation choreography +
plant judgment (C+D) move to the hydronic tier, inherited by control
impls only (the relay actor and readers stop carrying `turn_on_HP` /
`is_buffer_full`): family-neutral `actors/hydronic/shared.py` (blessed;
shared = "every layout we can imagine has this"), `hydronic/house0.py`,
seed `hydronic/nolan.py`. PicoCycler rebases onto the shared tier. Role
dirs gain family subdirs (`local_control/house0/`, `leaf_ally/house0/`).
Generic relay-commanding mechanics (`send_state_command`, `energize`,
`de_energize`, `actuator_config`) sit on CommandNode. Signed-off
deletions executed: `direct_reports` ×2, `is_buffer_full_alt`,
`HouseStrategy`, `House0RelayIdx`, `run_scada.py`.

**The names tiers** (grilled 2026-09-01, decisions in the partition
spoke): node/channel names live in disjoint vocabulary tiers —
`CoreNodeNames`, `HydronicSpaceheatNodeNames`, one class per family — a
names class is vocabulary ("if a layout has the thing, this is its
name"), requiredness stays in the layout words' axioms. H0N/H0CN retire
incrementally in tandem with each settled name (not wholesale).
Settled and landed here: `store-pump-relay` is the universal name
(House0's `store-pump-failsafe-relay` was it, poorly named — constants
deleted, call sites repointed, House0 fixture pair renamed);
`thermistor-common-relay` fully gone; `backup`/`scada-blind` move
core→House0 (House0-only LC states); BTUs move House0→hydronic (both
families meter them); no `Literal` annotations in names classes;
`charge-discharge-relay` stays firmly House0. The tank1-elt renames are
decided but land as their own follow-on commit (sema word edit +
sim-pair regen). (38 files, +1938/−1789; verified against `git show`.)

## 2026-08-28 — gwsproto: every sema axiom is a validator and a test; report.event v004

gwsproto cannot vendor the sema snapshot, so nothing regenerates its
validators; `new.command.tree` axiom 1 (PrefixClosedHandles) had been a
stub that constructed any tree and let it go on the wire, where a consumer
that does implement the axiom (JournalKeeper) drops it silently. Ported as
`check_axiom_1` (a `model_validator`, mirroring JK's), so an orphan-prefix
handle assignment now fails at the scada's emit sites instead of downstream.
`tests/actors/test_command_tree_prefix_closed.py` drives the scada's real
`set_command_tree` for admin / local-control / leaf-ally bosses on both
authored pairs.

New `tests/named_types/test_axiom_coverage.py` makes the obligation
structural: for every exported gwsproto type with a sema word, the class
carries `check_axiom_<n>` for exactly sema's axiom numbers (no stubs, no
validators sema never declared) and `tests/named_types/` holds a
`test_<type>_axiom_<n>` rejecting test. Known debt is allowlisted and
exact-matched so it can only shrink (burn-down: OPS-513): 6 unported
(house0 layout 5–8, hydronic 3–4), 4 gwsproto-only validators sema does
not declare (`fsm.event` 2, `heating.forecast` 2,
`pico.btu.meter.component.gt` 2, `gw1.tank.temp.calibration.map` 1 —
candidate sema axioms, word-gate), and ~100 axioms without a rejecting test.

`ReportEvent` moves to `report.event/004` (OPS-329), restoring the
identity/time axioms v003 had dropped: 1 `MessageId == Report.Id`, 2
`TimeCreatedMs == Report.MessageCreatedMs`, 3 `Src == Report.FromGNodeAlias`,
each a raising `check_axiom_<n>` (the type does not default the fields from
the report — a validator that repairs would hide an emitter that lies).
`Scada.send_report` passes `MessageId`, `TimeCreatedMs` and `Src` from the
report instead of letting `EventBase` mint a fresh uuid and clock read,
which is why every report.event ever emitted failed axioms 1–2 (the ~1 ms
skew caught in the spruce eventstore). The proactor re-stamps none of the
three; it fills `Src` only when empty. A `ValidationError` inside
`send_report` re-fires every loop tick with no backoff (the comm tests spun
at 100 % CPU before the emitter fix). Sema's `004.yaml` is an unpromoted
draft (registry latest still 003), so the conformance test carries an
exact-matched `KNOWN_TYPE_VERSION_DRIFT = {"report.event"}`; promoting 004
in sema retires it.

Also: `ElectricMeterComponentGt` loses three no-op validators for
constraints sema never declared and gains its `Sema:` docstring;
`energy.instruction` and `pico.flow.module.component.gt` validators renamed
to `check_axiom_1`; `SpaceheatNodeGt` docstring pinned to 302 (303 does not
exist in sema).

## 2026-08-27 — actors declare their own strategy

The scada no longer seeds the LeafAlly / LocalControl rows of
`latest_machine_state` at construction, and so no longer branches on
`SeasonalStorageMode` to do it; `initialize_hierarchical_state_data` seeds
only the scada's own TopState. Each machine announces its state in
`start()` with the same `SingleMachineState` it sends on transitions (the
three LeafAlly impls, `tou_base` and `standby` local control; Nolan local
control follows with its rewrite). The seed existed so a snapshot before
the first transition still carried an ally row (2025-03-03); it had grown a
strategy branch in the 2026-01 rename and misreported Standby (which
speaks `LocalControlStandbyTopState`) and `Monitor` starts. Ops chooses the
machine; the machine owns its state. `scada.py`'s `LayoutLite` builder
follows the `gw1.system.mode` split (`ActuationAuthority` + `ServiceMode`).
New `tests/actors/test_machine_state_announce.py` runs both authored pairs.

Also: the dead `close_/open_thermistor_common_relay` methods and the layout's
`thermistor_common_relay` property are deleted (the House0 board's second
thermostat-common relay was never wired; only `tstat-common-relay` is);
`sema_to_dc` calls `HydronicLayout.from_sema`; `show_layout` and
`test_admin` read `layout.sema_layout`.

## 2026-08-16 — derive is_simulated (remove the flag); simulated until proven real

Deletes the `SCADA_IS_SIMULATED` env var and the `ScadaSettings.is_simulated`
field; simulation is now DERIVED, never stored (simulated-actors design,
"remove is_simulated — derive it"). `ScadaAppInterface.is_simulated` is a
concrete property: **simulated unless a TaDeed is present AND the layout has no
simulated device** — real must be proven, so a missing proof or any sim device
means simulated. The two derivation inputs:

- `HydronicLayout.has_simulated_component()` — True if any component TypeName is
  `sim.*` or any DeviceType value is `GridworksSim*` (component or device type).
- `ScadaPaths.tadeed` — the scada's proof-of-real, a currently-fake placeholder
  file beside the hardware layout; absent ⇒ simulated.

Every scada-side reader moves from `self.settings.is_simulated` to
`self.services.is_simulated` (the derived property): `scada`, `sh_node_actor`,
`i2c_bus`, `i2c_dac_writer`, `i2c_relay_multiplexer`, `i2c_thermistor_reader`,
`i2c_zero_ten_multiplexer`, `relay`, `gpio_sensor`, `derived_generator`,
`local_control/tou_base`. `sim_boot` no longer sets any flag — its swapped-in
`sim.sensor.component.gt` components (and absent TaDeed) derive True on their
own. Tests drop their `settings.is_simulated = True` write-sites (an absent
TaDeed makes them simulated); actor-instance overrides (`actor.is_simulated =
False`) are kept. The **LTN keeps its own `LtnSettings.is_simulated`** — a
separate app, out of scope here. Verified: suite green (201 passed) and
`sim_boot` boots on gw-dev-rabbit with no flag.

## 2026-08-16 — various renames (`7415be73`)

The app/actor consumption side of the HydronicLayout collapse — terminology and
call-site alignment, no behavior change. The `HydronicLayout as House0Dc` /
`House0Layout as House0Sema` aliases are dropped for the real names; the ~110
relay/system-actor call sites across the actors read `self.layout.X` (resolution
in one place); `scada2_gnode_name` → `scada2_g_node_name`; the apps
(`scada_app`, `scada2_app`, `ltn_app`, `command_line_utils`, `show_layout`,
`scada_app_interface`) load through `load_layout`. The dead `house0_bijection.py`
round-trip tool is deleted (114 lines). Excludes the deeper actor changes held
for a careful one-file-at-a-time pass (`sh_node_actor`, `scada`, `scada_data`,
`local_control/nolan`, `leaf_ally/nolan`).

## 2026-08-16 — HydronicLayout.from_word: word-native construction; sema_to_dc loads via the word (`c418c10e`)

The runtime layout is built from its authored sema word, not a re-bucketed dict.
`HydronicLayout.from_word(word, capture_tuning=...)` becomes the sole
constructor: it holds `self.word`, indexes GNodes by `GNodeClass` for the
g-node accessors, sets `layout_type_name` from `word.TypeName`, and consumes the
word's already-typed sub-objects directly (no `sema_to_layout_dict` shred, no
`load`/`load_dict`). `sema_to_dc` collapses to `load_layout` →
`ops_and_sema_to_dc` → `from_word`; `APPROVED_PAIRS` is typed
`dict[LeftRightDotStr, LeftRightDotStr]` validated through a `TypeAdapter`; the
dead review tools (`diff_against_fixture`, `sema_to_dc()`) are gone. Same change
carries the semafy sweep of the data class (`Exception`→`DcError`, format-typed
g-node accessors, `GNodeClass` enum-keyed lookup, dead-local removal). Net
+173/-411 lines across the two files.

## 2026-08-16 — gwsproto in conformance with sema; improved layout alignment (`f39a57ba`)

Brings the gwsproto named-types, enums, and property-formats into conformance
with the sema contract, verified by a new standing test.

- **Version drift removed.** Four types were pinned off sema's latest after the
  2026-08-13 staging squash: `spaceheat.node.gt` 303→302,
  `i2c.multichannel.dt.relay.component.gt` 005→004,
  `electric.meter.component.gt` 002→001, `linear.one.dimensional.calibration`
  001→000 — Version literals and the fixture-embedded versions both corrected.
- **Enums aligned to sema.** Seven local-control state enums bump 000→001
  (same values); `gw1.device.type`→000 gains `GridworksSimGw108`,
  `gw1.quantity`→002 gains `WindSpeed`, `gw1.unit`→002 gains `DollarsX1000`,
  `KilowattHoursX1000`, `MilesPerHourX1000` — values gwsproto was missing.
  New `GNodeClass` enum mirrors published `gw.g.node.class`.
- **Format bugs fixed.** `is_hex_char` now requires exactly one char (the empty
  string slipped through Python's substring `in`); `is_market_slot_name`
  validates sema's maker-agnostic regex instead of enforcing `MarketTypeName`
  membership + slot divisibility (the market maker's concern, per the sema
  format). Dead `MarketMinutes` removed.
- **Layout unions + sim DAC.** `House0Component`/`NolanComponent` admit the
  sim.* components (mirrors the sema union change in `2f8922f`), including the
  new `SimDacWriterComponentGt`. Fixtures reconciled (house0 ops pair completed,
  transactive-power channel added — see the operational-params-cleanup spoke).
- **The conformance sweep is now a test** (`tests/named_types/
  test_gwsproto_sema_conformance.py`): fails on any type/enum version drift,
  example-reject, dump-drift, enum value-drift, or format accept/reject
  mismatch; allowlists the legitimately gwsproto-only vocabulary (37 types, 27
  enums, 6 unmirrored formats). Skips if the sibling sema checkout is absent.


## 2026-08-15 — refactor sema types so they can call type_name_value() (`cb7190ff`)

The titular change is a shared identity base for gwsproto sema words, but
the commit also carries the gwsproto half of the HydronicLayout collapse
and the removal of a dead mirror — three things under a title that names
one (the app half of the collapse follows in the next commit; the commit
message undersells the diff).

**The lay-over.** gwsproto words gain `GwsprotoSemaType`, giving every one
`type_name_value()` / `version_value()`. Sema's own runtime has such a base
(`SemaType`) and gwbase vendored it; gwsproto was the outlier, offering
only a free function, so code holding a word instance could not ask its
type name without passing the class to a helper — and could not ask *is
this a sema word* except by `hasattr`, the dispatch antipattern. The base
is fieldless and config-less, and both halves are required, not tidiness:
gwproto's payload discovery admits a class only if it declares a field
literally named `TypeName` annotated `Literal`, so a base with no
`TypeName` stays invisible to the discriminated union while its subclasses
are found normally; and pydantic MERGES a base's `model_config` into every
subclass, so a `frozen`/`extra=forbid` base would have silently
reconfigured all 145 words. Carrying no fields is also why the FLAT note
does not bite — this is an accessor, not a schema hierarchy. Words reach it
three ways: 136 declarations rewrite from `BaseModel`; the 19 component
words are untouched, inheriting through one edit to `ComponentBase`; the
two on gwproto's `EventBase` take it as a second base (MRO `ReportEvent` →
`EventBase` → `GwsprotoSemaType` → `BaseModel`). The free function
`type_name_literal` is deleted; its call sites inside gwsproto now ask the
word. Verified by experiment
(`experiments/archive/2026-08-15-gwsproto-sema-layover/`, re-runnable): against a
patched copy of the whole package the message union is identical by
TypeName set, no word's `model_config` changed, wire form is byte-identical,
and the suite is green — the first run caught the two `EventBase` words the
sweep had missed.

**Collapse, gwsproto side.** `HardwareLayout` and `House0Layout` merge into
`hydronic_layout.py` (`HydronicLayout`, git-tracked as a rename off
`hardware_layout.py`; `house_0_layout.py` deleted). Three dead members
(`required_topology_nodes`, `required_system_actor_nodes`,
`optional_channels`) go. `codec_factories.py` rides along as the one app
file, its factory typing following the rename. The app-side repointing of
~110 relay call sites to `self.layout.X` is the next commit.

**Dead mirror removed.** `synth.channel.gt`'s gwsproto mirror
(`SynthChannelGt`) is deleted: nothing in the repo constructed, imported or
decoded it, no fixture carried the wire form, and the concept was
superseded by `derived.channel.gt` (which the layouts carry). The sema word
stays published and untouched; only the unused decode surface goes, taking
the message union 145 → 144.

## 2026-08-14 — removed layout gen, WIP various node names (`488b9439`)

`layout_gen` is gone — 18 modules, ~3,200 lines. It built runtime-shaped
layout dicts, and layouts are now authored in tlayouts as sema layout
words through tlayouts' own vendored snapshot. Keeping the generator
would have meant maintaining a second way to produce the artifact whose
only remaining consumers were homes not yet migrated. It also carried an
undeclared cross-repo coupling: tlayouts' older per-home generators
imported `layout_gen` from `gw_spaceheat` on `sys.path`, with no
dependency declaring it. Those generators are commented out in tlayouts
with the note that they are the translation source for the homes that
still need a sema-authored generator; oak and spruce, which have both
forms, are the worked pairs.

What survived is inspection: `gws layout show` was a thin typer wrapper
over `show_layout.main()` and independent of generation, so it moved to
`layout_cli.py`. `layout mktest` did not survive — it wrote
`tests/config/house0-layout.json` through `fixture_layouts`, and that
path stopped existing when the fixtures consolidated to the four sema
artifacts, so it had been writing to a deleted target. Its test case and
`test_layout_gen.py` (both tests already skipped) went with it. Two
runtime log messages that told an operator to "go to layout_gen" now
name the component to edit instead — a repo should not send someone to a
module it no longer has.

The four node-name classes are now **disjoint**, which is the property
that makes them usable: a name is declared in exactly one of
`CoreNodeNames`, `HydronicSpaceheatNodeNames`, `House0NodeNames`,
`NolanNodeNames`. Three collisions were resolved by moving each name to
its shared home rather than picking a winner. `vdc_relay` was declared in
both House0 and hydronic, contradicting House0's own docstring;
`hp_scada_ops_relay` was declared identically in House0 and Nolan;
`local_control_normal` sat in both hydronic and core, so core now owns
the whole local-control family. `House0ZoneNodeNames` was deleted
outright: both families name zone relays `zone{i}-{label}-failsafe-relay`
/ `-ops-relay`, so that pair belongs to the shared zone class and the
House0 one had nothing left. `NolanZoneNodeNames` had been declaring a
different spelling again (`zone{i}-failsafe`) that matched no layout and
nothing read.

Nolan's VDC relay takes the shared name. It was `vdc-relay-gpio-23`,
encoding the gw108 pin in the node name; the pin is the component's
business (`GpioName: "Vdc"`) and the name states function, so it is now
plain `vdc-relay` — the name hydronic already had. That deleted
`House0Layout.vdc_relay_name` and its `Strategy` branch entirely, along
with two relay properties nothing called.

The Nolan fixture gains four relays — the store tank's two element
relays, the store pump, and the discharge valve — each with its gw108
board role, a `RelayState` channel and a capture-tuning entry. Nolan's
discharge valve is an open/close valve (`change.valve.state`), not
House0's two-way charge/discharge valve.

**Incomplete as committed.** `actors/scada_data.py` still imports
`gwsproto.type_helpers.channel_config_base`, deleted in `f15f7dd7`, so
the committed tree does not import — as it has not since that commit.
The fix is in the working tree along with the rest of the relay-concept
work (`sh_node_actor.py`, `sema_to_dc.py`, `scada.py`,
`local_control/nolan.py`, the two `procedural/` files) and the still
untracked `actors/leaf_ally/nolan.py`, which the committed
`leaf_ally_loader` imports.

## 2026-08-14 — Capture tuning moves to operational params; layout ⊕ ops pair enforced; fixtures consolidate to the two sema pairs (`f15f7dd7`)

Capture tuning stops living on components. It was reaching them by a
splice: `assemble_runtime_layout` copied each channel's capture params
onto the component's `ConfigList` at load, rebuilding the list from
scratch for components that had none. That made every component look
like it owned tuning it does not own, and it hid a family mismatch —
a layout paired with another home's ops file still assembled, because
the splice only ever wrote what it found. Tuning now stays on the ops
artifact's `CaptureTuningList` and is read through one lookup,
`HardwareLayout.capture_tuning_by_channel`. The seven actors that read
`.CapturePeriodS` / `.AsyncCapture` / `.PollPeriodMs` off a component
config read it there instead.

That let `ChannelConfigBase` go. Sema had already dropped the capture
fields from the five board-config words (`ads.channel.config`,
`dfr.config`, `electric.meter.channel.config`,
`i2c.thermistor.channel.config`, `relay.control.config`), but gwsproto
still inherited them from the shared base, so the Python types
described a shape sema no longer had. Each word is flat now, listing
its own board-specific fields. `ConfigList` itself is gone from the
nine components whose sema word has none; the ten that do keep theirs,
because those carry per-channel identity and binding (relay wiring, DAC
channel assignment) rather than tuning. Where the base was doing real
work — telling a config that names a channel from one that does not,
such as `i2c.dac.channel.config` — a structural `ChannelNamed`
protocol replaces it.

The pairing is now checked. `load_layout` takes both artifacts as
arguments, taken from `settings.paths`, and neither filename is
constructed outside `actors/config.py`. `APPROVED_PAIRS` names the only
two combinations a scada may boot and refuses anything else outright,
so a crossed pair fails at load with both TypeNames named rather than
starving a control path later. Ops decode is family-dispatched to
match. The legacy runtime-shaped load path is deleted: a layout SHALL
be sema-authored, and the error says where to generate the pair.

`SystemMode` is retired for the `ActuationAuthority` × `ServiceMode`
split (authority dominates; service mode is inert outside Active), and
`day.of.week` / `gw.tou.window` arrive for the cooling schedule. Local
class names drop the `Gw` prefix — `House0OperationalParams`,
`NolanOperationalParams`, `Hydronic` — while the sema `TypeName` values
are untouched.

`tests/config` was eight per-home folders each holding one ops file
named after a layout beside it; it is now four sema-named fixtures, one
per sema word. Several carried versions that no longer exist after
sema's staging squash (`pico.btu.meter.component.gt` 001,
`web.server.component.gt` 002, `i2c.thermistor.reader.component.gt`
003, and the four channel-config words), and several still embedded the
capture fields sema had removed; both are corrected. All tests run
against the Nolan pair for now, and conftest copies the ops fixture in
beside the layout under the fixed name rather than pinning it by env
var — so the same-folder default resolution is exercised instead of
bypassed, which is how the old subdirectory bug survived unseen.

`test_admin_relay_set` and `test_admin_dac_set` are commented out, with
the reasoning in the file: `scada.control.capabilities` requires an
`i2c.multichannel.dt.relay.component.gt`, which only a House0/Krida
layout has, and it fuses the dispatch node with the channel's about
node — a fusion its own axioms make normative, and which admin already
works around by hardcoding the `hp-scada-ops-relay` → `hp-boss` case.

The sema counterpart is `d2b163f` in the sema repo.

**Incomplete as committed:** `gw_spaceheat/actors/leaf_ally/nolan.py`
is referenced by `leaf_ally_loader` but was not included, so a Nolan
boot raises `ModuleNotFoundError` until the follow-up lands.


**Folded into this commit — the 2026-08-12 local-control round** (TOU cooling in NolanLocalControl.Normal; layout contract replaces runtime guards; modern pinned fixture). Originally drafted as its own entry; it landed here uncommitted-separately:


Step 7's first increment, shaped by four design decisions made in
review. (1) **Normal runs TOU cooling** — weekend-ON / weekday
off-peak schedule (on-peak 07–12, 16–20), transition sequencing
(ON: iso valve open → secondary pump on → cool call closed; OFF:
call open → pump off; the DAC writer holds speed autonomously),
zone holds on circuit positions 1/2/4 — replacing the scripted
witness (gate met same day). The loop commands posture CHANGES;
the relay layer's assert-then-verify enforces in between.
(2) **All commands are state-machine events** in each actuator's
own vocabulary (`change.valve.state` OpenValve,
`change.relay.state` CloseRelay/OpenRelay,
`change.zone.call.source` SwitchToScada): `ShNodeActor` gains
`send_state_command` as the single FsmEvent construction site, with
`energize`/`de_energize` demoted to pin-level wrappers for lower
layers. (3) **Crash prevention lives in the layout contract, not
runtime cleverness**: `gw.nolan.layout` axiom 3 (LocalControlPlant,
sema-side commit) forces the plant NODES — iso-valve-relay,
secondary-pump-relay, hp-scada-ops-relay, by their spaceheat NAMES,
never board-record RelayNames — plus non-empty circuits with
resolvable relay nodes; the gwsproto `NolanLayout` mirror enforces
it at decode, and actors declare a `REQUIRED_NODES` list up top,
double-checked at construction via `check_required_nodes` /
`required_node` (Glitch, then crash — never a Monitor segue, never
partially blind). The layout word in the crash message derives from
the layout itself (`layout_type_name`, stamped by the loader).
(4) **The pinned Nolan fixture is replaced**: the legacy-format
`nolan-layout.json` (pre-sema single artifact) gives way to the
regenerated honeysuckle artifact — circuits, plant relays, DAC
writer, a sim-uid primary BTU (layout.lite axiom 1 rejects
NoActor-captured channels — a bench-only bug the fixture
surfaced; spruce was already clean via primary-btu) — so the suite
default can run the TOU loop. Fallout ripples: `sema_to_dc` gains
the uniform `load_layout` entry point (sniffs TypeName;
sema assembly vs legacy) now used by scada/scada2/ltn apps,
show_layout, and tests — the LTN's legacy-only load was a real gap;
`LtnSettings` gains `operational_params_path`. H0N-clearing began:
`CoreNodeNames.local_control_normal`, plant names in
`gwsproto/names/nolan`. The relay-i2c test fixture now speaks the
words instead of hand-built dicts: the artifact pair decodes through
`NolanLayout` (on the boot assembly path) + `GwHouse0OperationalParams`,
and the fixture asserts the layout rides a gw108 board (a nolan layout
does not imply one). The synthetic Misc1 relay append is gone
entirely — axiom 3 forces the zone-circuit relays to exist, so the
rig adopts the first circuit's failsafe relay and takes the physical
address (expander, registers, bit) from the actor's own board-record
resolution instead of hardcoding it (an OFI in the test notes the
simulated-Krida-board variant for the both-cases gate).

Same cluster, the ops-params round: `ScadaSettings`/`LtnSettings`
gain `ScadaPaths(Paths)` — the loose `operational_params_path: str`
field and its `operational_params_path()` free-function resolver are
gone, replaced by `paths.operational_params`, a proper `Paths`
subclass field with its own default-derivation validator (mirroring
`hardware_layout`'s own pattern), plus `duplicate`/`with_paths`
overrides so `update_paths_name` and the live-test harness don't
silently downgrade it back to base `Paths`. Settings regain
`latitude`/`longitude` (dev's pattern, verbatim) now that they've
left the sema ops word. `SystemMode` is fully gone from scada and
gwsproto — every consumer (`scada.py`, `ltn.py`, `nolan.py`,
`standby.py`, `buffer_only.py`, `all_tanks.py`,
`local_control_loader.py`) now reads `ActuationAuthority`/
`ServiceMode`; the dead `SystemMode` enum mirror is deleted.
`layout.lite`'s gwsproto mirror follows the sema squash to `013`
(its component imports were already current — only `SystemMode` and
a stale `enums/`-vs-`types/` docstring URL needed fixing).
`House0OperationalParams`/`NolanOperationalParams` were briefly given a shared
`OperationalParamsCoreBase` Python base (since removed; each mirror is flat) (ScadaAlias,
CaptureTuningList, ActuationAuthority, ServiceMode, CopCurve,
HeatingCurve) — code reuse only, matching the `ComponentBase`
precedent; each word's sema schema stays flat. Verified: `sema
validate` on a gwsproto-constructed `gw.nolan.operational.params`
instance (`OK`); full suite green (202 passed, 3 skipped).

Queued, not done this round (`operational-params-cleanup.md`
"Cleanup queue"): `.ops` still types as
`GwHouse0OperationalParams` alone across `scada.py`/
`sh_node_actor.py`/`ScadaData` though `GwNolanOperationalParams` now
exists — `ScadaData.__init__` would crash on a Nolan-shaped `ops`
today (eager `HeatingCurve`/`CopCurve`-derived `ha1_params` build);
and retiring `layout.lite`'s field-projection in favor of sending the
raw layout + ops sema types directly (no new envelope type needed —
`Message` already carries identity, and `TotalStoreTanks`/`ZoneList`/
`CriticalZoneList` are already on/derivable from the layout's own
`Hydronic`). Spruce's actual boot keeps decoding through
`GwHouse0OperationalParams` until the union-typing work lands; the
Nolan ops fixture exists and is sema-validated but is not yet
load-bearing for a real boot. Suite 202 green (was 197).

## 2026-08-12 — Spruce fixtures carry the native DAC writer node; test drops its append (`72285a29`)

(The tlayouts side landed as tlayouts `355045e` — the
`dac_channel_power_on_raw` gen axis + snapshot rebuild on
actor.class 013; tlayouts has no wiki domain, so this entry carries
the pointer.)

The frozen spruce artifacts refresh from tlayouts (post the sema
partition correction `91385fe`, tlayouts snapshot on actor.class
013): the gen now emits the `gw108-dac2-writer` node natively, so
the DAC-writer test fixture stops hand-appending one and boots the
artifact as-is — the same shape the bench rung ran
(`experiments/archive/2026-08-12-dac-bus-bench/`, EDD gate met).

## 2026-08-12 — EEPROM write-cycle settle in the DAC verify; sim models the busy window (`12d6a1bc`)

The bench rung's finding (`experiments/archive/2026-08-12-dac-bus-bench/`):
the MCP4728 is busy ~25–50 ms per EEPROM write and reads meanwhile
return the old data, so the boot verify's immediate re-read saw
stale values and convergence took three heartbeat passes instead of
one (containment held; no misbehavior, just slow). The verify now
sleeps `EEPROM_WRITE_TIME_S` (new chip fact in `drivers/mcp4728.py`)
after each Single Write. `SimMcp4728` gains the busy window
(mid-cycle reads return old EEPROM data), which makes the existing
verify test the regression net for exactly the failure the sim
could not previously express — the fidelity dial turned one notch
by real-hardware evidence.

## 2026-08-12 — DAC writer rides I2cBus: layout-resolved, Multi-Write assertion, EEPROM verify; delete I2cRelayBoard skeleton (`e551c2e1`)

The DAC leg of the summer-hack takeover (order settled 2026-08-12:
DAC before local control, so step 7 lands at full hack parity with
DAC drift enforcement included). gwsproto mirrors the sema DAC-ops
vocabulary (sema `1883372`): `I2cWriteByte` + `I2cReadBytes` named
types, `I2cResult` → 001 (optional Bytes), `I2cOperation` → 001,
`ActorClass` → 013 (+I2cDacWriter); all `sema validate`d. `I2cBus`
gains the two handlers — the bare receive is `i2c_rdwr` on real
smbus2 (`read_i2c_block_data` speaks the wrong wire protocol) and a
native read on the sim. `I2cDacWriter` is rewritten: standard
`(name, services)` construction, everything resolved from the
layout (DacName → board-record DAC capability → device address +
mux binding; ConfigList → per-channel targets), every op through
the bus owner. Routine assertion switches to MCP4728 Multi-Write —
the old actor's Single Write (0x58) programmed EEPROM on EVERY
write including the 60 s heartbeat: finite endurance spent
(~525k cycles/yr) and the provisioned power-on default silently
replaced by the last commanded value. EEPROM is now touched only by
the boot verify: read → compare to the layout's PowerOn values →
reprogram → re-verify. The actor asserts the layout targets; a
runtime dispatch surface waits on a channel-binding field for
`i2c.dac.channel.config` (noted in the actor docstring). New
`drivers/mcp4728.py` holds the chip constants/codec, shared by the
actor and the SimI2c register model, which grows a chip-faithful
MCP4728 + TCA9548A-mux stage for the suite. The unused
`I2cRelayBoard` skeleton actor is deleted — superseded by relay
actors + the bus owner; `gw1.actor.class/012` carries the defunct
note (sema `3524b73`). Suite 197 green (was 189); the bench rung
(real MCP4728s, zero cooling stakes) rides the next honeysuckle
boot. Still ahead for the leg: tlayouts emits the writer node
(snapshot reseed on actor.class 013).

## 2026-08-12 — Window #1 fixes: scada_data walker, spruce sim-boot test, paths-root verify (`1ccb4c1a`)

The three fixes out of the first spruce window (see the experiment
record; the window died without actuating anything). (1)
`scada_data.py:195` was the THIRD ConfigList walker assuming every
entry is channel-shaped — it hit the DAC writer's
`i2c.dac.channel.config` on the first snapshot tick and its catching
loop spun at sub-ms cadence (420k log lines in ~4 min), starving the
event loop: no snapshots, the scripted witness never ran. Same
`isinstance(config, ChannelConfigBase)` filter as the other two. (2)
The suite now boots the ASSEMBLED spruce artifact in sim (tests keep a
frozen copy under tests/config/) — the test that would have caught
this on the laptop, since the pinned Nolan fixture has no DAC writer;
it asserts a snapshot actually builds. (3) `window_boot.py`'s
paths-root isolation is now explicit and ASSERTED at boot (the
`SCADA_PATHS__NAME` env override silently did not apply — the app
forces the paths name after settings parse — which is how the window's
dying shutdown event landed in the shared event dir and rode the
deployed scada's reupload to prod); the boot refuses to run if the
event dir or log dir resolve outside the experiment root — the fix is
a `WindowScadaApp` subclass overriding `paths_name()`, the only
override that survives app construction. Canary tests
(`test_paths_isolation.py`) pin both halves: the discard behavior that
bit us, and the subclass mechanism the harness depends on — if
gwproactor's behavior changes, the suite says so before a window does.

---

## 2026-08-12 — NolanLocalControl: layout-family selection, Normal scripted witness (`690d584e`)

The LocalControl loader gains the missing selection axis: layout
family FIRST (`Hydronic.Strategy == "Nolan"` →
`local_control/nolan.py`), then the ops-artifact mode within the
family (House0 selection untouched). Until now a Nolan layout got
`AllTanksTouLocalControl` — the mismatched pairing behind the
2026-08-11 spruce-window crash (ScadaBlind entry touching store-pump
nodes the layout doesn't have). `NolanLocalControl` is observe-only:
top machine on the existing `LocalControlTopState` vocabulary
(Monitor ↔ Dormant — the Monitor value already existed), command tree
set, actuators inherited at their adopted states and never commanded
(deployed on spruce it must NOT disturb the hack's latched holds),
watchdog + top-state reporting. The hack-parity TOU/zone logic (build
step 7) lands inside it incrementally. Suite-wide effect: the pinned
Nolan fixture now selects NolanLocalControl.

Second pass the same day (Jessica): **Normal joins the top machine and
carries the scripted witness** — NolanLocalControl boots into Normal,
runs the first spruce-window experiment sequence (fancoil circuit
takeover → call ON, held across the Caleffi zone-control box's
seconds-to-half-minute latency → call OFF → release; secondary pump
ON → OFF), then segues to Monitor via the existing MonitorOnly event
(MonitorAndControl arms it again; both values already existed in
local.control.top.event). The sequence is record-driven: the fancoil
circuit resolves from `Hydronic.ZoneCallCircuits` by ActuatorKind and
the pump from its board-record RelayName — no node-name scanning —
which required catching the `GwHydronic` mirror up to sema's
gw.hydronic (optional ZoneCallCircuits, added to the word with the
zone-words work). The vocabulary-generic energize/de_energize helpers
already speak each relay's own config events. On a layout without the
target records (the pinned fixture) the script skips cleanly to
Monitor — asserted in the actor tests along with the
Normal→Monitor→Normal→Dormant round trip.

---

## 2026-08-12 — Immediate relay re-assert after expander reset repair (`98ce53f1`)

Closes the repair-to-re-assert window (was: relays re-converged on
their 5-minute verify loops — unacceptable with 0x21 carrying the
critical cooling actuators): after `_clear_then_configure` repairs a
reset expander, `I2cBus` sends `ExpanderReinitialized` (a typed
process-internal payload carrying the expander address — intra-app
signal, never crosses the broker, so no sema word) to every
i2c-relay node it resolved at init; a relay on that address runs its
verify pass immediately, re-asserting its held command or confirmed
state within the same second. Choreography test extended: reset →
repair → poke → pin restored with no manual verify call.

---

## 2026-08-12 — Sim i2c backend, bus init-guard, GRI-11 failure tests (`4828a8d6`)

The register-level fidelity dial ratified into the
simulated-test-environment design: `drivers/sim_i2c.py` is a fake-chip
smbus backend (per-address register store; TCA9555 semantics at the
expander addresses — POR defaults, input ports mirror output
flip-flops only when configured; EIO + garbled-read fault injection).
`I2cBus` selects its backend once at init (interim `is_simulated`
branch in the bus actor ONLY, graduating to a `Sim*` board DeviceType
when the sema word lands) and drops the per-handler sim faking — a
real-mode boot without smbus now errors ops loudly instead of faking
success. The OPS-452 init-guard lands in the bus actor: adopt-or-init
at start (config regs already outputs ⇒ warm takeover so relay
pin-adoption inherits latched holds; POR/odd state ⇒ the hack's
clear-then-configure to safe-off — POR outputs are all-1s, so
configure-first would drive every relay ON), ops error "initializing"
until the guard completes, and a config-register guard each heartbeat
(confirm re-read, Critical with the both-expander register snapshot,
re-init; relays re-converge via their verify loops). The relay actor's
three i2c `is_simulated` short-circuits are deleted (the
simulated-actors spoke's clean-out task, i2c slice) — sim now runs the
full confirm/verify choreography. Actor-level tests cover the GRI-11
catalog: POR boot-adopt, warm-takeover latched holds, confirmed
actuation, transient-EIO heal via held-command retry, permanent-EIO
glitch-per-streak, mid-run reset detect + repair + re-assert, and the
garbled-read false-positive guard.

---

## 2026-08-12 — Relay actor i2c path: board-record resolution, confirmed state (`3372d6c6`)

The relay path of spruce-unlimbo build step 6: `Relay` accepts
`I2cRelayComponent`, resolves its physical facts once at init
(RelayName → board record `I2cRelays` → expander address/register/bit;
bus node by ActorClass), and actuates via `I2cWriteBit` through the
`i2c-bus` actor with per-op pin-readback confirm on the TCA9555 input
register (`drivers/tca9555.py` carries the chip's register map). State
semantics per the zone spoke's "relay actor, adjusted": reported state
is pin-CONFIRMED, committed only after readback matches; boot adopts
state from the pins (`SupportsPinReadback` boards) instead of assuming
de-energized; internal `Unknown` is never published (enum coercion
would decode it as the failsafe posture); the 5-minute loop is
assert-then-verify — unconditional re-assert of the target (the
hack's enforce behavior; enforcement must not depend on readback
truthfulness), output-register pre-read for drift evidence, pin
confirm after, and any disagreeing-with-expectation pin read is
confirmed by a second read 0.5 s later before anyone acts on it (the
hack's OPS-452 false-positive guard). A commanded transition that
fails confirmation is held as the enforcement target (`I2cCommand`,
scada-internal, wire-mirroring field formats) and retried every pass
until confirmed — transient EIOs heal without the boss re-commanding,
the hack's dac3-recovery behavior; glitches throttle per failure
streak. Event/state FSM
vocabulary now resolves from the config's EventType/StateType
(layout-driven — `ChangeZoneCallSource`/`ChangeValveState`/
`ChangeRelayState` map), not node-name matching. Krida correction
found by `test_admin_relay_set`: only the report ROUND-TRIP was dead
(the commented-out `_process_atomic_report` dispatch — deleted); the
actuation leg was live and the House0 admin path exercises it, so it
stays as `_krida_actuate` (commanded belief, no FsmFullReport to the
boss, multiplexer reports state on its own channels), with the
`relay_multiplexer` lookup now scoped to that component type instead
of unconditional (the Nolan-layout crash point). Also:
`ValveOpenOrClosed` enum `__init__` export, missed in `4ad067d2`'s
registrations. Suite exercises the GPIO and krida paths unchanged; the
i2c path's behavioral witness is the honeysuckle bench boot (EDD
ladder).

---

## 2026-08-11 — Layout-decode surface for the hack-parity relay roster (`4ad067d2`)

The emitted spruce layout (tlayouts `jm/spruce`, 2026-08-11) carries 13
`i2c.relay.component.gt` components and the Dac2
`i2c.dac.writer.component.gt`, but gwsproto could not decode it: the
`NolanComponent` union and the component-decoder registry lacked both
types, and three control-vocabulary enums had no mirror. This commit is
the decode surface only (the relay actor path is the next cluster):
`I2cRelayComponentGt` named type (ExactlyOneConfig axiom) + hand-written
enum mirrors `ChangeZoneCallSource`, `ChangeValveState`,
`ValveOpenOrClosed`; the `I2cRelayComponent` and `I2cDacWriterComponent`
board-resident data classes (the `ComponentOnly` fallback cannot take
`board_component`, so a board-resident gt without its own dc fails to
load); registrations in `named_types/components.py`, the `__init__`
re-exports, and the `NolanComponent` union. Two ConfigList walkers
assumed every entry is channel-shaped and broke on the DAC writer's
`i2c.dac.channel.config` entries (power-on defaults, no ChannelName):
the ops splice in `sema_to_dc.py` now skips entries without ChannelName,
and `hardware_layout.py`'s channel-consistency check filters
`isinstance(config, ChannelConfigBase)`. Round-trip + ExactlyOneConfig
negative tests added. Witness: the spruce artifact loads end-to-end (13
relays + DAC writer, board-anchored); the static relay-component
instance is `sema validate` green (the assembled runtime shape carries
the known ChannelConfigBase capture-field divergence, as
`i2c.thermistor.channel.config` does — proactor port sweeps it).

---

## 2026-08-11 — gwsproto mirrors of the zone vocabulary (`78751cf8`)

Hand-written gwsproto mirrors of the zone/circuit words (sema
`1744a71`): the 10 enums (circuit + governance FSM pairs,
`ZoneCallSource`, `SetpointPhase`, `ZoneActuatorKind`,
`ZoneCircuitRole`, `ZoneSetpointSource`, `ThermostatKind`) and 4 named
types (`ZoneThermostat`, `ZoneCallCircuit`, `ZoneCircuitGovernanceCmd`,
`SetpointBelief`) with `check_axiom_<n>` validators mirroring the sema
axioms; `HvacZone` gains optional `TempChannelName`;
`ScadaDeviceTypeGt` gains required `SupportsPinReadback` (gw108 true,
krida false — required-field fallout in the board constants and the
oak/nolan layout fixtures). PascalCase-native fields per the sibling
mirrors. All new/changed types `sema validate` green; round-trip +
per-axiom-clause negative tests added. Not yet mirrored:
`change.zone.call.source` (authored later the same day) — joins with
the relay-actor work, as do the roster-named zone relay constants
(`NolanZoneNodeNames` still carries the pre-roster
`zone<idx>-failsafe/-scada` names; constants and their actor call
sites move together).

Also in this commit: the README Testing section's Homebrew note now
says WHY `brew services` is the wrong autostart path, not just "stop
it first" — it always launches the formula's own single-listener
config and cannot be pointed at `tests/config/local_mosquitto.conf`
(the tests need the 18831 listener too), so the natural-looking
`brew services start mosquitto` quietly provides the wrong broker; a
user LaunchAgent / systemd user unit running the repo config directly
is the across-reboots path.

## 2026-08-10 — GNodeGt mirror to g.node.gt/006 (`7b734d85`)

**What:** on `jm/spruce-unlimbo`: the `GNodeGt` named type moves to
published `g.node.gt/006` — Version literal + axiom 2 now
activation-conditioned (an Active physical GNode must carry
`PositionPointId`; a Pending one may be locationless). Every test
fixture's embedded 005 GNodes flipped to 006 (all fleet layout + ops
fixtures).

**Why:** the regenerated tlayouts artifacts carry 006 GNodes (sema
published 006 on 2026-08-06); the 005-pinned mirror refused them at
boot — found by the honeysuckle bench boot of the
ads-declared-rate experiment, exactly the kind of catch the
pre-promote ladder exists for.

## 2026-08-10 — gwsproto mirrors: i2c mux, DAC EEPROM defaults, ADS data rates (`87c1768f`)

**What:** on `jm/spruce-unlimbo`, mirroring sema `1d02655`. New named
types `I2cMux`, `I2cDacChannelConfig`, `I2cDacWriterComponentGt` +
enums `I2cMuxType`, `I2cDacChannel`, `I2cDacVref`. `I2cDacCapability`
gains optional `MuxName`/`MuxChannel` + the MuxPairing axiom;
`I2cThermistorInterfaceCapability` gains required
`SupportedDataRatesSps`; `I2cThermistorReaderComponentGt` gains
required `DataRateSps`; `ScadaDeviceTypeGt` gains `Muxes`, folds
muxes into BusMembership + BoardIdentifierUniqueness, and adds the
three-clause MuxConsistency axiom. The gw108 board record
(`scada_gw108.py`) and the nolan test layout gain the new required
facts (`DataRateSps: 8` — the 8 SPS @ 1 Hz decision,
`wiki/hardware/gw108-provisioning.md`).

**Why:** step 2 of running the summer hack through the scada on the
sema-fied layout: the wire contracts must say what the hack knows —
which DAC the secondary pump rides (dac2 behind mux channel 2), the
EEPROM power-on defaults the scada will verify at startup, and the
ADS data rate as declared configuration instead of the adafruit
default.

---

## 2026-08-05 — minor (`e5d879ef`)

**Why:** Repo files stand alone, and the docstring's pointer at "the
sim-time spoke of the simulated-test-environment design
(wiki/gridworks-scada)" broke two rules at once — repos don't cite the
wiki, and nothing may name a design file (designs are deleted on
completion). The docstring keeps the interim-module rationale in place.

## 2026-08-03 — Begin i2c DAC writer (`1d21b49a`)

**What:** new `actors/i2c_dac_writer.py` — drives one MCP4728 channel
behind the TCA9548A mux (the gw108 0-10V outputs) from `AnalogDispatch`,
with per-write containment: any i2c failure becomes a Critical `Glitch`
(`i2c-dac-write-failed`) and the actor keeps its last commanded value,
re-asserting on a periodic heartbeat — a failed write never crashes
anything and heals itself. Direct smbus2 for now (documented interim): the
mux select is a bare-byte write the published reg-op vocabulary cannot
express, so routing DAC ops through `I2cBus` waits on that vocabulary
conversation. Not yet layout-connected — instantiation needs an
`actor.class` value, same conversation. Tests cover the write choreography
(mux select + single-write bytes), failure containment, and heartbeat
re-assert after failure.

**Why:** the 2026-07-30 03:10 field incident — a DAC write through the mux
raised `OSError`, escaped the summer hack's `enforce()`, and killed the
whole process; the expander reset that landed in the restart window then
went undetected for the full 5-minute enforce cadence. The actor shape
this epic builds (per-op containment, immediate glitch reporting, retained
state + re-assert) is precisely what that failure mode calls for; this
lands the DAC leg of it ahead of full wiring (OPS-392).

---

## 2026-07-30 — MVP i2c thermistor reader sends to bus (`09e0f917`)

**What:** `I2cThermistorReader` drives the ADS1115 single-shot sequence
(config write → conversion wait → conversion read) through `I2cBus` reg ops
instead of blinka/adafruit-direct; the blinka path is deleted. The ADS
choreography lives in a shared helper (`drivers/ads1115.py` register/config
constants + volts conversion) so later ADC consumers (CT reader) reuse it
rather than repeating the sequence. The reader resolves its bus node from
the layout by ActorClass (no hardcoded name) and correlates results by
`TriggerId` with per-op timeouts feeding the existing warning paths. The
nolan layout gen (tlayouts) authors the `i2c-bus` node; regenerated
honeysuckle artifacts carry it. Actor-level reader↔bus pair tests replace
the fake-blinka sanity harness (deleted in `e569dffd`, below).

The component data classes now mirror the gt families in
`type_helpers.component_base`: `DeviceComponent` (gt carries DeviceType,
device_type is the joined record) and `BoardResidentComponent` (gt anchors
to a board by BoardComponentId; `board_component` is linked by
`load_components` after all components load, and a dangling id fails the
load). The pairing is enforced: bounded TypeVars statically, isinstance guards at
construction. Nothing on the board chain is Optional — `load_components`
builds boards first and constructs each board-resident component WITH its
resolved board, and `ScadaBoardComponent` requires its gw.scada.device.type
record at construction. The guarantees come from the layout's
BoardResolution axiom (gw.nolan.layout axiom 2: board exists, record
exists, and the component's AdcName/GpioName is in the record), so
`_resolve_adc_capability` carries no fallback error path — a bad layout
fails at sema validation or dc load, never at actor runtime on a pi.

The read sequence carries a config-readback gate (the OPS-452 readback
ethic applied to the ADS): after the conversion wait the reader reads the
config register back and requires it to equal the written word (OS bit set
= conversion done, MUX/PGA/DR unchanged) before trusting the conversion
register — one confirm retry after a second wait, then the read fails into
the warning path. Without it, a garbled config write or a mid-sequence chip
reset silently attributes the PREVIOUS channel's conversion to the wrong
channel. `ScadaBoardComponent` types its record as `ScadaDeviceTypeGt` — the
only board device types today are gw.scada.device.type records. On this
chain `_resolve_adc_capability` resolves AdcName against THIS component's
board record (`component.board_component.device_type.ThermistorAdcs`, typed
attributes throughout) — replacing a `getattr("ThermistorAdcs")` scan
across all device-type records, which would have conflated same-named ADCs
on different boards. The DeviceType join in `load_components` also
dispatches on `isinstance(DeviceComponentBase)` instead of a `getattr`
string.

**Why:** single-bus-owner (spruce-relay-control spoke): exactly one actor
owns `/dev/i2c-1` inside the scada, the precondition for scada-driven i2c
relays on the same bus. Reg ops over a new ADC wire-primitive because the
published vocabulary already expresses the sequence — no new sema word
(OPS-392).

---

## 2026-07-29 — Thermistor reader reads through the I2cBus (`e569dffd`)

**What:** deletes `sanity_i2c_thermistor_reader.py`. (Title names the
reader→bus move; the rest of that work landed as `09e0f917`, above.)

**Why:** the script's fake-blinka harness covered exactly the
blinka-direct read path the reader→bus move removes; its job passes to the
actor-level reader↔bus pair tests.

---

## 2026-07-29 — I2cBus speaks the published reg-op vocabulary and replies to its caller (`bab6a4a0`)

**What:** `actors/i2c_bus.py` rewritten against the published sema words it
claims to speak: `I2cWriteBit`/`I2cReadBit` carry an `I2cBitAddress` block
(the old code read flat fields that don't exist), `I2cResult` carries only
its published fields with `Operation` as the `I2cOperation` enum (the old
code passed `I2cAddress`/`Register`/`BitIndex` kwargs `i2c.result/000` does
not have — it would crash on first use). Adds the `I2cWriteReg`/`I2cReadReg`
handlers (NumBytes 1–2; 2-byte ops big-endian via `i2c_rdwr`, matching
ADS-style register devices, not SMBus little-endian word order). Replies go
to the requesting node (`Header.Src`), not hardcoded `primary_scada`.
`I2cBus` registered in `actors/__init__.py`. First actor-level i2c tests.

**Why:** single-bus-owner (spruce-relay-control spoke): before the scada
drives i2c relays, its ADS reads must route through the one serialized bus
owner. The reg-op path is the fork resolution — the published vocabulary
already expresses the ADS sequence, so no new sema word is needed; the
shared read choreography lives scada-side. Reply-to makes the bus usable by
any actor, which the thermistor reader (next commit) requires (OPS-392).

---

## 2026-07-29 — Boot assembles the sema-authored artifact pair (`c755195b`)

**What:** `scada_app._load_layout` detects a sema-authored static
artifact by TypeName and assembles it with the home's operational-params
artifact (`sema_to_dc.ops_and_sema_to_dc`) instead of requiring a
runtime-shaped layout file. `sema_to_dc` dispatches the sema model by
TypeName (`SEMA_LAYOUT_BY_TYPENAME`: `gw.house0.layout` → `House0Layout`,
`gw.nolan.layout` → `NolanLayout`) — `NolanLayout` was authored but never
exported or referenced; now exported from `named_types`. The ops-artifact
path resolution is extracted as `scada_data.operational_params_path` and
shared by the loader and `load_operational_params`.

**Why:** the honeysuckle bench pi carries the two authored tlayouts
artifacts verbatim; the boot path only accepted pre-assembled layouts, so
the bench experiment could not boot. With this the scada consumes exactly
what the gen emits — no hand-assembled intermediate on any box (OPS-392).
Verified: suite green + a bounded local sim-boot of the honeysuckle pair on
`gw-dev-rabbit` populated 20/42 channels, incl. all four bench-zone
thermistor channels (sim values).

---

## 2026-07-28 — GwHydronic: the hydronic block is strategy-shared (`822dbab7`)

**What:** gwsproto mirrors the `gw.hydronic` rename: `House0Hydronic` →
`GwHydronic` (`named_types/gw_hydronic.py`, TypeName `gw.hydronic`),
`NolanLayout.Hydronic` goes from `dict` to the typed block, and every
committed fixture's Hydronic TypeName follows (oak, beech, elm, maple, fir,
house0-layout, gw.house0.layout, nolan-layout). The assemble→validate→load
chain works for nolan artifacts with no special-casing.

**Why:** Nolan is a hydronic heating system; the layout words now share the
typed hydronic block across strategies, matching the names hierarchy
(OPS-392).

---

## 2026-07-27 — gwsproto mirrors the board-resident model (`58c3d08d`)

**What (this cluster):** the component-base hierarchy splits per the sema
model — `ComponentBase` (common fields, no DeviceType), `DeviceComponentBase`
(components that are their own device), `BoardResidentComponentBase`
(required BoardComponentId, no DeviceType) — with the three board-resident
classes re-based and 14 device classes on the device base. New
`ScadaBoardComponentGt` (+ dc wrapper + decoder registration) and
`I2cCtInterfaceCapability` (replacing `I2cAdcCapability`; the gw108 record's
CtAdc re-typed with `AdcReferenceVolts=3.3`). `ScadaDeviceTypeGt` mirrors
axiom 3 (BoardIdentifierUniqueness); `NolanLayout` mirrors axiom 2
(BoardResolution) and its union gains the board component. `SendToDerived`
is gone from `GpioSensorComponentGt` and `I2cThermistorChannelConfig`; the
gpio-sensor and thermistor-reader actors compute derived routing from
DerivedChannel InputChannelNames. The layout loader's device-type join and
show_layout tolerate DeviceType-less components. The nolan fixture gains its
first `scada.board.component.gt` instance; sensor/relay/reader records carry
BoardComponentId.

**What:** gwsproto adopts the modern sema gpio words: `GpioRelayComponentGt`
(`gpio.relay.component.gt/000`, GpioName + one `relay.control.config`) and
`GpioSensorComponentGt` (`gpio.sensor.component.gt/000`, GpioName + SenseMode
+ SendToDerived) replace the Gw108VdcRelay/Gw108GpioSensor classes; new
`RelayControlConfig` named type (word axioms 1–3 mirrored); actors resolve
the physical BCM pin by GpioName against the board record's
NativeGpioOutputs/Inputs (the AdcName pattern); the retired `layout_gen`
nolan slice (gw108_nolan_zones.py, add_nolan_relays, make_nolan_fixture_layout,
mktest nolan option) is deleted — the sema-native gen in tlayouts supersedes
it; `tests/config/nolan-layout.json` transformed to the modern shapes.
Includes the earlier steps of the same cluster: NolanLayout's `check_axiom_1`
(TransactivePowerChannel), the canonical `Sema: <url>` docstring, and the
stale 38-axiom comment stash removed (sema `stash_axioms.md` owns it).

**Why:** function (Vdc) belongs to the board's pin registry and the
node/channel names, not the vocabulary word — the sema modernization retired
the gw108-prefixed words for the board-generic pair, and gwsproto must carry
the full sema definitions, axioms included. Verified: NolanLayout validates
the transformed fixture and axiom 1 fires on a violating layout; targeted
suite (59 tests) green; the transformed components validate via
`sema validate` (static projections, per the two-artifact split).

---

## 2026-07-19 — thermistor reader /003: board-record resolution; DeviceType enum to /001 (`75746bfe`)

**What:** on `jm/spruce-unlimbo`, companion to sema `e9b050f`. `I2cThermistorReaderComponentGt`
twin → `/003` (drops `Bus`/`AdcAddress`/`AdcReferenceVolts`/`SeriesResistanceKOhms`, adds
required `AdcName`; the redundant ConfigUniqueness axiom and the now-moot AddressValidity axiom
deleted with their fields). The actor resolves address/reference/series from the board record's
`ThermistorAdcs` entry via `AdcName` — the krida pin-resolution pattern; no more per-component
physical facts. `DeviceType` enum aligned to `gw1.device.type/001` +5 values (the two Gw108
relays it was missing, the two SamsungAE055 values, `Gw108Adc`). The nolan gen emits the FULL
`gw108_device_type` record (was a bare DeviceType+DisplayName stub — the record gains its
`DisplayName` at source) and constructs the /003 reader with `AdcName` from the record; stale
pre-strip `Unit=`/`Exponent=` kwargs (incl. nonexistent `Unit.Celcius`) removed from the nolan
gen path. `nolan-layout.json` patched surgically (reader → /003 + full board record) because
the fixture and its generator have drifted — wholesale regen would revert the
`transactive-power` DerivedChannel and Hydronic facts (dangler logged in the
i2c-board-components spoke). Twin tests → /003. Verified: `sema validate` OK on the
(pre-ops-merge) reader payload and the board record; layout check clean
(transactive-power intact); non-broker suite green (96 + 59); conformance sweep count
unchanged (the reader stays in the known ChannelConfigBase transitional class).

**Why:** the single-bus-owner prerequisite (spruce-relay-control spoke): the board record is
the single source of physical truth, and the fixture's 5.6 kΩ vs the record's 5.65 kΩ series
resistance was live proof of the double-bookkeeping this ends. Next: the reader actor off
blinka/adafruit onto `I2cBus` bus-ops with reply-to routing (the bench gw108 rig is the
witness), then the relay path.

## 2026-07-19 — gwsproto: HpDeviceTypeGt + HpControlBoxDeviceTypeGt twins (`a7716865`)

**What:** on `jm/spruce-unlimbo`. Two hand-written gwsproto named types mirroring the new
sema words (`hp.device.type.gt/000`, `hp.control.box.device.type.gt/000`, sema `69bcac8`):
PascalCase-native, `Sema:`-URL docstrings, `extra="allow"`, no axioms to mirror. Exported
via `named_types/__init__.py` + `named_types/device_types.py`, which enrolls them in the
`DeviceTypeDecoder` union (regex `.*\.device\.type\.gt`). Verified: serialized instances
pass `sema validate` (both OK); the decoder resolves both TypeNames; the conformance
sweep reports both words fully conformant (canonical sema example → twin decode →
canonical re-serialization). Suite: 108 passed; the 10 failures are the broker-dependent
link/live/admin tests with no local broker running — environmental, untouched by this
change.

**Why:** hp-device-types spoke, first scada-side follow-on step: the twins are the
landing pad for retiring `HpModel` + `ScadaSettings.hp_max_kw_el` (the remaining
consumer-call-site and thin-component work is its own gating).

## 2026-07-15 — names: hp-ctrl-box for the monobloc indoor box; hp-odu/hp-idu doc comments; drop unused heat-pump entry (`1ded34cc`)

**What:** on `jm/spruce-unlimbo`, in `gwsproto/names/hydronic_spaceheat/`. The unused
`idu = "idu"` node-name entry becomes `hp_ctrl_box = "hp-ctrl-box"` — a monobloc's indoor
box (control electronics + water-pump feed + backup heater, no compressor; confirmed
against the spruce Samsung AE055FEYMCG nameplate) — with the companion
`hp_ctrl_box_pwr` channel name (the metered circuit is the box's feed; that it ≈
primary-pump power is an interpretation, so the channel is deliberately not
primary-pump-pwr). Doc comments added for `hp_odu` (a monobloc IS its hp-odu; multi-
outdoor-compressor systems index hp-odu1/hp-odu2) and `hp_idu` (indoor units with their
own refrigerant cycle — the cascade hydro kits). The tentative
`heat_pump = "heat-pump"` entry and its `heat_pump_pwr` channel are deleted — dead
vocabulary under the settled naming (a monobloc is named hp-odu).

**Why:** spruce-relay-control (OPS-392) — canonize the spruce/monobloc naming before the
CT channel and layout entries land. Neither `idu` nor `heat-pump` had any consumer or
fixture usage; suite parity verified (the 10 failures pre-exist the change — same set
fails with the change stashed; link-wait timeouts), imports + named-type/enum tests
green (74 passed).

## 2026-07-15 — scada reads the ops artifact: control-block read sites migrated off settings (`82caac3e`)

**What:** on `jm/spruce-unlimbo`. The running scada now LOADS the authored
`gw.house0.operational.params.json` at startup — `load_operational_params` in
`actors/scada_data.py`, path from the new `ScadaSettings.operational_params_path` (empty means
the per-home sibling dir of the hardware layout, mirroring the tlayouts output shape); the
artifact is REQUIRED, with a clear error when absent. `ScadaData` holds it as `.ops` and builds
`Ha1Params` from it directly (the scaled ints come pre-scaled; `HpMaxKwEl` stays on settings —
layout-destined nameplate). Every actor reaches it via a new `ShNodeActor.ops` /
`Scada.ops` property; 45 read sites across 12 actor files re-pointed
(`settings.system_mode` → `ops.SystemMode`, seasonal mode, short-cycle buffer, oil-boiler
backup, HP turn-on minutes, load overestimation, lat/lon). The 22 migrated fields are DELETED
from `ScadaSettings` in the same change. Test wiring: per-home ops fixtures in
`tests/config/<home>/gw.house0.operational.params.json` for the seven boot-able layouts — oak's
is the authored tlayouts artifact; the others are mechanical bridges (capture tunings from the
fixture's inline params + the control values these homes ran with), superseded home-by-home by
the fleet gen. The nolan fixture deliberately uses the house0 word as a dev bridge until
`gw.nolan.operational.params` drafts. `tests/conftest.py` pins the env var to the nolan ops
fixture; `sim_boot` derives the ops path from the layout it boots. LTN settings untouched
(its artifact path is OPS-408's transport question; Ha1Params still flows to it on the wire).

**Why:** the operational-params spoke's read-site migration: one authored home per value, no
defaults hiding required declarations — deployment config keeps only what is genuinely
deployment (brokers, logging, simulation flag, the layout-destined TODOs). Suite 118 passed /
3 skipped, oak + maple sim-boot green on `gw-dev-rabbit`, ruff at parity (remaining findings
pre-exist). Deploy note: every pile needs its ops artifact placed (or
`SCADA_OPERATIONAL_PARAMS_PATH` set) before taking this commit.

## 2026-07-13 — gwsproto: CopCurve + HeatingCurve; operational-params control block (`ce2522c8`)

**What:** on `jm/spruce-unlimbo`. New `CopCurve` and `HeatingCurve` named types mirroring the
new sema words (`heating.curve` scaled ints as StrictInt, powers as PositiveFloat, anchors as
PositiveInt); `GwHouse0OperationalParams` gains the required control/optimization block
(SystemMode, SeasonalStorageMode, CopCurve, HeatingCurve, HpTurnOnMinutes, ShortCycleBuffer,
LoadOverestimationPercent, OilBoilerBackup, HorizonHours, Latitude, Longitude). The
`SeasonalStorageMode` docstring's misspelled sema URL (`stoarge`) fixed. The regenerated oak
ops artifact decodes clean through the extended type and `sema validate`; the assembly path is
untouched (it reads only CaptureTuningList), oracle still at 0 diffs.

**Why:** hardware-layout-pass-one (OPS-407) — the gwsproto twin of the sema ops-params
extension. Read-site migration (actors still reading these values off `actors/config.py`
Settings) is deliberately NOT in this commit; the artifact side lands first, forward-only, so
the migration has a verified target. Suite 118 passed / 3 skipped, ruff clean, oak sim-boots.

## 2026-07-09 — relay mux resolves pins from the krida device-type record (`ba6c6e65`)

**What:** on `jm/spruce-unlimbo`. `I2cRelayMultiplexer` gains `relay_pin_map()` — RelayIdx →
(board, PCF8575 pin) resolved from the layout's `KridaDoubleRelayBoard16`
`gw1.scada.device.type.gt` record when the layout carries it (RelayName `Relay{k}` = the panel
marking; ExpanderIdx + RegisterIndex/BitIndex carry the position, first-bank inversion included),
with the legacy `gw_to_pin` arithmetic as the fallback for layouts that predate the record (it
retires with the fleet regen). `initialize_boards` iterates the map per board instead of the
hardcoded `range(1,17)` × `num_boards = 2` (board count now follows `I2cAddressList`). Dead
helpers `krida_to_gw` / `gw_to_board_idx` deleted. New `tests/test_misc/test_krida_record.py`
pins the record against the legacy arithmetic for all 32 markings (the sim path never exercises
real pins, so this equivalence test is the guard) and asserts the DIP-selectable expander shape.

**Why:** the physical label→pin truth now lives in one declared, mechanically-checkable place —
the device-type record the layouts carry — instead of driver arithmetic. No wire change. Suite
118 passed / 3 skipped, ruff clean, oak sim-boots green.

## 2026-07-09 — oak fixture: krida device-type record in DeviceTypes (`7000d3a7`)

**What:** on `jm/spruce-unlimbo`. `tests/config/oak.json` re-adopted from the regenerated
tlayouts gen output: the `KridaDoubleRelayBoard16` `gw1.scada.device.type.gt` record joins
`DeviceTypes` (474 added lines — the 32 relay capabilities with the basement markings +
first-bank inversion as pin data, the two DIP-addressable expanders). Nothing else changes;
running code does not yet read the record (the mux still uses `gw_to_pin` — its record-based
rewrite is the flagged next bite).

**Why:** the layout becomes the carrier of the krida panel's physical truth, per the
capability-round decisions. Verified: dc loads, diff-and-adopt oracle at 0 diffs, oak sim-boots
on `gw-dev-rabbit`, suite 116 passed / 3 skipped.

## 2026-07-09 — functional relay names + capability board records; adopt sema-authored oak (`4182d88c`)

**What:** on `jm/spruce-unlimbo`. Three connected moves.

*Functional relay names.* Relay node names go functional and equal to their relay-state channel
name (`relay1` → `vdc-relay`, `relay17` → `zone1-<zone>-failsafe-relay`); the krida board position
lives in `House0RelayIdx` / `relay.actor.config.RelayIdx`, not the name. Flipped in both name
systems (`data_classes/house_0_names.py` H0N + H0CN — the H0CN relay-state entries collapse to
direct H0N references — and `names/house0/`, whose zone class now takes the zone name; the orphaned
`krida_*_relay_suffix` helpers deleted; the latent `boiler-scada_ops-relay` underscore fixed —
SpaceheatName forbids `_`). The four actor sites that built `relay{idx}` strings (`relay.py`,
`sh_node_actor.py` via ZoneNodes, `ltn.py`, `scada.py` admin dispatch) now use the name classes.
All seven old-convention fixtures bridge-renamed mechanically (nodes, handles, channels — UUIDs
untouched); the fleet regen from the sema gen supersedes them. `gwadmin` reads the board position
from the config's `RelayIdx` instead of parsing the channel-name suffix (the physical `Relay N`
markings stay visible to field support), suffix parse kept for old-named deployments.

*Capability board records (gwsproto side of the sema round).* `I2cRelayConfig` →
`I2cRelayCapability` (position now expander-relative: ExpanderIdx + Register/Bit, no address);
new `I2cExpander` (fixed vs DIP-selectable addressing, axiom-enforced exactly-one);
`I2cAdcConfig`/`I2cDacConfig`/`I2cThermistorInterfaceConfig` → `*Capability`; `ScadaDeviceTypeGt`
gains `Expanders` + Axiom 2 ExpanderMembership. `scada_gw108.py` rewritten to the new shape;
new `scada_krida.py`: the `KridaDoubleRelayBoard16` record — the two-board GridWorks panel as one
device, `Relay1`–`Relay32` matching the basement markings, the first-bank inversion written down
as pin data (harvested from `gw_to_pin`), DIP range 0x20–0x27 on both expanders. Both records
validate through `sema validate`.

*Oak adoption + sim net.* `tests/config/oak.json` regenerated from the sema gen: the 4 per-zone
heat-call DerivedChannels land with frozen UUIDs, relay nodes/channels functional (ShNodeIds
preserved via an old-name fallback in the gen id map), empty `SynthChannels` dropped.
`sim_layout.simulate_sensors` emits `ConfigList: []` on swapped sim components — the dc
channel-set equality check in `hardware_layout.check_data_channel_consistency` relaxes to a
subset check (component references ⊆ declared channels), since `DataChannel.CapturedByNodeName`
is the sole channel→node binding and `SimSensorActor` needs no ConfigList.

**Why:** hardware-layout-pass-one (OPS-407). The gw108 board replaces the krida panel at beech
next week — `relay1`-style positional names become ambiguous, so the naming slice of pass-two's
relay decommission was pulled forward, and the krida panel's field markings (`Relay1`–`Relay32`,
inversion included) got canonized as declared data in the device-type record rather than driver
arithmetic. Verified: scada suite 116 passed / 3 skipped, oak + maple sim-boot green on
`gw-dev-rabbit`, ruff at parity (all findings pre-existing). Companion sema commit on
`jm/i2c-relay-capability` (see `wiki/sema/changelog.md`); tlayouts catches up next (gwsproto.names
dependency replaces its names mirror, gen emits the krida record into `DeviceTypes`).

## 2026-07-07 — conformance sweep: --release-gate + move into the protocol package + README docs (`d8c920e5`)

**What:** on `jm/spruce-unlimbo`. `gwsproto_sema_conformance.py` gains `--release-gate`: every
gwsproto-pinned (TypeName, Version) must carry sema status `published`; staging, draft, and
unregistered pins land in a new UNPUBLISHED PIN section and fail the exit code. The sweep moves
from `gw_spaceheat/` into the protocol package (`packages/gridworks-scada-protocol/`, beside
`src/`, not in the wheel) — its only project import is `gwsproto.named_types`, so it is a
property of the package, runnable there via `uv run`. It also gets its first human-facing docs:
a "Sema conformance" section in the gwsproto sub-README (twin-of-sema contract, how to run, the
two modes) plus a pointer section in the repo README — previously the script's docstring was the
only place a teammate could learn it exists. (Companion 4-line change in the tlayouts repo,
`2a52de4`: `build_tlayouts_snapshot.sh` passes `--allow-staged`, since the layout closure is
staging until it promotes.)

**Why:** OPS-445 — staging vocabulary runs on dev brokers only, and the sweep is where scada
checks itself against sema, so the deploy gate lives there: a non-dev deploy must pass
`--release-gate`. Run against the branch it correctly reports 40 unpublished pins — exactly the
staging layout vocabulary this branch's gwsproto tracks — i.e. spruce-unlimbo cannot ship beyond
dev until the layout words promote. Ruff clean.

## 2026-07-06 — NewCommandTree: relabel 001 → 002 (sema numbering) (`25d8249e`)

**What:** on `jm/spruce-unlimbo`. `gwsproto/named_types/new_command_tree.py` `Version`
Literal `"001"` → `"002"` + the protocol `Sema:` docstring (`…/new.command.tree/002`); the type's
test fixture bumped to match. No shape change — the class already carried 303 nodes, i.e. sema
002's contract; only the label had drifted.

**Why:** the conformance sweep surfaced that gwsproto's "001" label was a scada-side bump
(2026-01-28, `46739eaa`) that sema never registered, and the branch's shape had since drifted to
what sema registered as 002. The historical wire version — spruce's 001-with-301-nodes — is now
retroactively registered sema-side (sema `aa6ca2b`), so the archive stays decodable; this commit
aligns the forward-going label. Spruce keeps emitting 001 until spruce-unlimbo deploys there.
**Verified:** a serialized instance passes the canonical runtime (`sema validate` → `OK:
new.command.tree (version 002)`); scada suite green (116 passed / 3 skipped); ruff clean; the
sweep's new.command.tree version-drift finding is gone (layout.lite + scada.control.capabilities
remain, known catch-ups).

## 2026-07-04 — gwsproto ↔ sema conformance sweep (`8b696943`)

**What:** new `gw_spaceheat/gwsproto_sema_conformance.py` — walks every class in
`gwsproto.named_types` and reports it against the sibling sema checkout (branch printed for
provenance): **no-word** (gwsproto TypeName absent from the registry), **version-drift** (gwsproto
`Version` ≠ sema `latest_version`), **example-reject** (the sema example for the gwsproto-declared
version fails `model_validate`), **dump-drift** (decodes but the `by_alias`/`exclude_none` re-dump
≠ the example document), **no-example** (informational). `--cli` additionally pushes each clean
re-dump through `uv run sema validate`. YAML is read via one subprocess into the sema repo's uv env
— the scada venv stays yaml-free. Exit 1 when any non-informational category is non-empty.

**Why:** the "update gwsproto by checking all of its types against the sema cli" sweep — makes
gwsproto↔sema drift mechanically visible instead of discovered at decode time. First run
(sema @ `jm/sim-vocab`): 34 fully conformant, 39 without a sema word, 3 version drifts
(`layout.lite` 013→015, `scada.control.capabilities` 000→002, `new.command.tree` pinned to an
unregistered 001), 23 example-rejects — dominated by the deliberate runtime-vs-authoring split on
the channel-config family (gwsproto requires the capture params sema stripped), plus the two
version-drift types. **Verified:** sweep runs clean on the scada venv; ruff check + format clean.

## 2026-07-04 — gen machinery moves to tlayouts; sema_to_dc gains ops_and_sema_to_dc (`e3160e1f`)

**What:** on `jm/spruce-unlimbo`. `house0_sema_gen.py` and `house0_sema_gen_check.py`
leave gw_spaceheat — the gen now lives in tlayouts on the sema snapshot (`tlayouts.house0_sema_gen`,
no gwsproto, no scada venv; per-home configs moved into `gen_oak_sema.py` / `gen_house0_stub_sema.py`
there; the equivalence-check harness retires with the move, its `_canon` oracle absorbed into
`sema_to_dc.py`). The ported gen builds the STATIC sema shape natively (the snapshot types reject
capture params — the reshape enforced structurally) and accumulates `capture.tuning` as the emitters
run; `gen_artifacts(config, reference)` returns the (static layout, operational params) pair.
`sema_to_dc.py` reworks around the consuming side: `assemble_runtime_layout(static ⊕ ops)` splices
each channel's tuning back onto its component's ConfigList (bare components get theirs rebuilt from
the channels their nodes capture), carrying the two assembly checks — **coverage** (ops covers every
declared channel) and the **poll floor** (`PollPeriodMs ≥ MinPollPeriodMs` via the layout's device
types); `ops_and_sema_to_dc(static_path, ops_path)` → dc; `diff_against_fixture` now reads the
authored tlayouts files instead of running the gen in-process.

**Why:** the gen is authoring-side and belongs with the per-home gen files on the snapshot (the
seed request's contract: tlayouts needs no gwsproto, no scada venv); scada keeps only the consuming
half — which forced building the operational-params spoke's step 4 (`ops_and_sema_to_dc`) now.
**Verified:** ported-gen oak artifacts semantically identical to the pre-port ones (only the four
per-zone heat-call DerivedChannel UUIDs differ — random each run, since the frozen reference lacks
those channels; pre-existing); house0-stub gen exercises the sim emitters (36 tunings); the full
cross-repo loop runs — tlayouts authors → `sema_to_dc.py oak` assembles → dc LOADS OK with only the
known 19-vs-15 DerivedChannels fixture diff; scada suite green (116 passed / 3 skipped); ruff check
+ format clean on `sema_to_dc.py`. One authored-value fix surfaced by the snapshot's strict formats:
the house0-stub hubitat mac lowercased (`mac.address` format).

## 2026-07-04 — gwsproto GNodeGt: track g.node.gt v005 (axiom 6, ≥2-word alias) (`221d3645`)

**What:** `gwsproto/named_types/g_node_gt.py` — docstring → `Sema: …/g.node.gt/005`,
`Version` Literal `"004"` → `"005"`, new `check_axiom_6` (GNodeAliasHasBody: `Alias` — and
`PrevAlias` when present — SHALL have ≥2 dotted words; the universe segment is a namespace, not a
GNodeAlias). The 24 embedded GNode instances in the 8 `tests/config` fixtures (3 per layout) bumped
`"Version": "004"` → `"005"` — the Literal would reject them otherwise; all fixture aliases already
have ≥2 words.

**Why:** sema `g.node.gt/005` landed (`e5f4141`) and the three layout types now `$ref` it
(sema `b901ee1`); the hand-written gwsproto twin must mirror the current sema contract per the
scada protocol (axioms as `check_axiom_n`, validated via `sema validate`). **Verified:** a
serialized instance passes the canonical runtime (`sema validate` → `OK: g.node.gt (version 005)`);
a one-word `Alias` and a one-word `PrevAlias` are each rejected with the Axiom 6 message; scada
suite green (116 passed / 3 skipped — the async-MQTT flake passed this run).

## 2026-07-02 — gwsproto: CaptureTuning + operational.params; drop ChannelConfig/ComponentGt/rest.poller (`9fe86665`)

**What:** Added two hand-written gwsproto named-types mirroring the reshaped sema —
`CaptureTuning` (`capture.tuning/000`) and `GwHouse0OperationalParams`
(`gw.house0.operational.params/000`); both validate clean through the canonical sema runtime
(`sema validate`). Replaced the generic `channel.config` with `CaptureTuning` as the unified
"ChannelName + capture params" simple-config: retyped `ComponentBase.ConfigList` and all 9 bare
components/their construction sites, then deleted `channel_config.py`. Removed the two gwsproto-only
legacy types that had no sema counterpart — generic `ComponentGt` (now `ComponentBase` serves as the
decode fallback + umbrella annotation) and dead `RESTPollerComponentGt` (kept `rest_poller_gt.py`,
which Hubitat uses). Bumped the 7 live `tests/config` fixtures' ConfigList entries
`channel.config/001` → `capture.tuning/000`. Suite green (115 passed / 3 skipped; the lone failure is
a pre-existing async-MQTT timing flake, passes in isolation).

**Why:** hardware-layout-pass-one operational-params reshape (OPS-407), Next-move steps 1–3. The sema
authoring schema stripped the per-channel capture params off the `channel.config` family into
`capture.tuning`; under **approach A** the gwsproto types are the *assembled runtime* shape, so they
keep the params (filled at assembly time) and the ~23 actor read sites stay unchanged — gwsproto
deliberately does not mirror the stripped sema on those fields. `channel.config`, generic
`component.gt`, and `rest.poller.component.gt` have no sema counterpart, so dropping them moves
gwsproto closer to sema. Next: build `ops_and_sema_to_dc` (step 4) + verify on oak / boot sim (step 5).

## 2026-06-29 — Universe guardrail: alias↔broker coherence check at boot (`822b150c`)

**What:** New `gw_spaceheat/universe.py` (`universe_of_alias` = first dotted segment;
`universe_of_host` = DNS first-label before `-`, `localhost ⇒ d1`; `assert_universe_coherence`).
Wired into `ScadaApp.make_app_for_cli` (the real `cli.py run` boot path — **not** generic
construction, so unit tests that load `hw1` fixtures on localhost are unaffected) so the scada
refuses to boot when its GNode-alias universe disagrees with the `gridworks_mqtt` broker host's.
`sim_layout.py` now also **dev-ifies** the GNodeAliases (→ `d1`) so a simulated layout is coherent
with the dev broker, and `sim_boot` builds the simulated layout in-memory (no on-disk fixture).
Unit test for the helpers + the mismatch refusal.

**Why:** the `universe-guardrail` spoke — stop a `d1.*` scada landing on the `hw1` broker (the
honest-misconfiguration guard Joe asked for). Cooperative check; the hard server-side boundary is
`gridworks-base` rabbit permissions (tracked in the simulated-test-environment gleanings).
([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-29 — SimSensorActor: self-generating sim sensor + simulated house0 layout (`d8ce5570`)

**What:** New generic `SimSensorActor` (`actors/sim_sensor.py`) driving `sim.sensor.component.gt`
— on a timer it emits synthetic `SyncedReadings` for its `ConfigList` channels (values keyed by
each channel's `TelemetryName`) to the primary scada, so a layout's sensor channels populate with
**no pico and no faked HTTP transport**. New `SimSensorComponent` data class
(`data_classes/components`) + registrations (`actors/__init__`, `components/__init__`,
`ActorClass.SimSensorActor` already present). Plus `sim_layout.py`, a transform that swaps the
pico-fed sensor actors (tanks/flow/BTU/multipurpose) for `SimSensorActor`s to build a **simulated
house0 layout** (booted on `gw-dev-rabbit` via the existing `sim_boot` harness — 55 of 92 channels
populate vs 20 with real pico actors).

**Why:** milestone 2 of the sim-run behavioral gate ([`sim-run.md`](https://linear.app/gridworks/issue/OPS-407))
— self-faked sensor input was the genuinely-new bit (real device actors wait for pico HTTP posts
that never come in sim). A self-generating actor is simpler than simulating a pico, and is
**layout-agnostic** — reusable for every home's simulated variant.
([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-29 — Minimal sim-run boot harness on gw-dev-rabbit (`b4623fe1`)

**What:** New `gw_spaceheat/sim_boot.py` — boots a real `ScadaApp` standalone against the dev
rabbit broker (MQTT `1885`), `is_simulated=True`, no LTN parent → LocalControl, runs the actor
tree for a bounded number of seconds (drives `proactor.run_forever()` under
`asyncio.wait_for` so the harness returns cleanly), and reports how many channel values
populated. Also dropped three leftover debug `print()`s in `Scada.__init__`
(`actors/scada.py` — PrimeActor/Scada `__slots__` + MRO) that the boot surfaced.

**Why:** the behavioral safety net for hardware-layout-pass-one (the `sim-run` spoke) — the
EDD gate the rest of the pass verifies *through*. Proven on `maple.json`: the scada boots,
LocalControl runs in simulation (`set all temperatures to 70 degF`), ~20 relay/channel values
populate, clean shutdown. Confirms the live boot path is `ScadaApp.main()`/`run_forever`, not
the stale `command_line_utils.get_scada`.
([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-29 — sema_to_dc projection + forward diff-and-adopt oracle (proven on oak) (`5094aaed`)

**What:** New durable `gw_spaceheat/sema_to_dc.py`: `sema_to_dc(House0Sema) -> House0Dc`
(the forward partner of `sema_gen`) plus `sema_to_layout_dict` moved out of the retiring
`house0_bijection.py` EDD harness (and the vestigial unused `gnode_src` kwarg dropped, per
no-dead-code). A forward diff-and-adopt oracle canon-compares `sema_to_dc(sema_gen(home))`
against the frozen `tests/config/<home>.json` fixture as a review aid.

**Why:** gen-pipeline spoke — sema is authored, the dc layout is a generated output. The
forward path `per-home config → sema_gen → sema_to_dc → loadable dc` now runs end-to-end on
oak (a real 4-zone/3-tank home). The oracle shows the gen is *ahead* of the stale fixture
(adds oak's 4 per-zone `heat-call` DerivedChannels) — the diff is the adopt worklist, not a
bug. `dc_to_sema` retirement is a separate follow-on (it still backs the gwta round-trip).
([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-28 — simple_sim: hp-relay node + relay-state channel names (`62d7d86f`)

**What:** Added the sim's single heat-pump relay to the `simple_sim` names. New
`SimpleSimNodeNames.hp_relay = "hp-relay"` (one `Relay` ShNode — the minimal control
surface for the sim-run) in `names/simple_sim/node_names.py`, and the matching
`SimpleSimChannelNames.hp_relay_state = "hp-relay"` (TelemetryName `RelayState`,
`AboutNodeName` = the `hp-relay` node) in `names/simple_sim/channel_names.py`. Per the
Nolan convention the relay-state channel name equals the relay node name.

**Why:** Groundwork for the hardware-layout-pass-one sim-run — LocalControl (via
hp-boss) actuates this relay to turn the heat pump on/off; in the sim a documented
LocalControl fake does little/nothing at first and grows by iteration. The relay
actuation path is deferred to iteration after the minimal boot works.
([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-26 — Channel-config overhaul: drop Unit/Exponent/InPowerMetering, transactive-power DerivedChannel + layout axiom (`6e7dd24c`)

**What:** Dropped `Unit`+`Exponent` from the six `ChannelConfigBase`-family types (bumped
`channel.config`/`ads.channel.config`/`electric.meter.channel.config`/`dfr.config` →001,
`i2c.thermistor.channel.config` →002, `relay.actor.config` →004) and `InPowerMetering` from
`spaceheat.node.gt` (→303) + `data.channel.gt` (→003). Replaced the per-node/per-channel
`InPowerMetering` flag with a single `transactive-power` `derived.channel.gt`: the power-meter actor
reads its `InputChannelNames` to know the metered set (`power_meter.py`), and a new layout axiom
(`hardware_layout.check_transactive_metering_consistency`) requires exactly one such channel whose
inputs resolve to `PowerW` DataChannels with nameplate-bearing about-nodes. The sim/eGauge gen
declares the metered set (no defaulted nameplate); `CoreChannelNames.transactive_power` added; gen
channel/node names routed through `names/` (new `FlowNodeNames`/`FlowChannelNames`). Deleted dead
`TelemetryTuple` + four unused `HardwareLayout` properties and the `asset-electric-power` name.
Migrated the fleet fixtures and the named-type tests.

**Why:** The components carrying these fields had new, still-unpublished versions, so fixing the
shape was an in-place edit rather than a future migration. Identity belongs to `TelemetryName` (it
already encodes scaling) and routing to the consuming DerivedChannel — stop scattering them as flags
on every config/node. Scada suite green (112), sema green (241). Relay functional-name transition and
the heat-call fixture/gate work are carried forward in the hardware-layout-pass-one design.
([OPS-427](https://linear.app/gridworks/issue/OPS-427).)

## 2026-06-23 — house0_sema_gen: heat-call + source axis + primary-flow emission (`1ad69983`)

**What:** Taught the sema-native gen to satisfy axioms 3 + 4. (1) Per-zone `heat-call` DerivedChannel
(Strategy `heat-call`) with a new `heat_call_source` config axis — `power` (whitewire-pwr,
`GreaterThanThreshold`) or `opto` (opto-input, `DigitalZeroIsActive`). The sim power meter emits the
per-zone `whitewire-pwr` source (node + DataChannel + ConfigList) only when power-sourced. (2)
`emit_primary_flow` wires the existing `primary_flow_source` axis: `Measured` emits a `primary-flow`
node + DataChannel (`DerivedSiegSum` lands with the sieg emitters).

**Why:** Phase-1 prerequisite — the gen must produce axiom-valid `gw.house0.layout` instances; the stub
now does (`GEN OK`, `sema validate OK`). The `opto` source branch is wired but its source emitter (a
gw108 opto sensor) is the next chunk; until then an opto config trips axiom 3's missing-source check.
([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-23 — house0 heat-call axiom 3 (gwsproto) + source names to hydronic (`91db0a90`)

**What:** (1) Rewrote gwsproto `House0Layout.check_axiom_3` from `ZoneWhitewirePwrChannel` to
`ZoneHeatCallChannel`, mirroring the sema runtime: each zone needs a `zone{i}-{name}-heat-call`
DerivedChannel (Strategy `heat-call`) plus a per-zone source DataChannel (`whitewire-pwr` or
`opto-input`). (2) Moved the heat-call *source* channel names onto `HydronicSpaceheatZoneChannelNames`
(shared, known-optional, per-zone): `opto_input` and `whitewire_pwr`; removed `whitewire_pwr` from
`House0ZoneChannelNames` (no call-sites on the new class). (3) Updated `tests/config/gw.house0.layout.json`
to add the `zone1-main-heat-call` derived channel. The nolan/sim `opto_input` copies stay for now (5
old-`layout_gen` call-sites) — de-duped in the names sweep.

**Why:** require the semantic signal (heat-call) the control logic needs, not a specific sensor; its
source is a per-zone hardware choice (power ⇒ eGauge whitewire, opto ⇒ gw108). gw108 opto sensing is
cross-family (house0/nolan/sim going forward), so the source names belong on the shared hydronic zone,
revising the executor's earlier "families add their own raw-input names" split. Pairs with the sema
axiom-3 rewrite (sema changelog). ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-23 — house0_sema_gen uses correct SpaceheatUnit (`a3f187eb`)

**What:** Fixed the sema-native house0 gen's stale unit references: channel-config `Unit` fields now use
`SpaceheatUnit` (`W`/`Fahrenheit`/`Celcius`/`VoltsRms`/`Gpm`/`Unitless`/`ThermostatStateEnum` — the values
the ConfigList serializes), while DerivedChannel `OutputUnit` keeps the gw1 `Unit` enum
(`WattHours`/`FahrenheitX100`). Removed the duplicate `Unit` import.

**Why:** a sema regen had renamed the gw1 unit members (`W`→`Watts`, `Fahrenheit`→`FahrenheitX100`),
which crashed the gen on `Unit.W` before it emitted anything; the channel configs need the old
`spaceheat.unit` values for now, so they bind to `SpaceheatUnit`. The gen now runs end-to-end and builds a
`House0Layout` — surfacing the next real gap (it does not emit per-zone `whitewire-pwr`, which the new
axiom 3 catches). ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-23 — house0 layout axioms in gwsproto + odu-only fixture (`1ab30c6f`)

**What:** Ported the `gw.house0.layout` sema axioms to the gwsproto `House0Layout` type as
`check_axiom_1..4` (GlobalIdUniqueness, EssentialNodesExistence, ZoneWhitewirePwrChannel,
PrimaryFlowSourceChannelAgreement) and added `check_axiom_2` (Cardinality) to `House0Hydronic`
(axiom 1, SiegLoopControlImpliesPlumbed, was already present) — each mirrors the sema runtime logic
with PascalCase field accessors. Added `tests/config/gw.house0.layout.json`: a minimal sema-convention
`gw.house0.layout` instance — one zone (`main`), outdoor unit only (no `hp-idu`), no sieg loop,
`PrimaryFlowSource=Measured`.

**Why:** the EDD bar for house0 — gwsproto producers now enforce the same layout contract the sema
runtime does, and the fixture is the valid base we mutate to author each axiom's counterexample. Built
via the `dc_to_sema(House0Dc.load(...))` path (the in-flight `house0_sema_gen` is broken on a stale
`Unit.W`); the two "minor modifications" the bare stub needed to pass the existing axioms were a
`zone1-main-whitewire-pwr` channel (axiom 3) and a `primary-flow` DataChannel (axiom 4). Validates
`OK` against the sema runtime; all five axioms verified firing on mutated payloads. ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-22 — pytest self-contained via pythonpath (`98aa12f5`)

**What:** Added `pythonpath = ["gw_spaceheat"]` to `[tool.pytest.ini_options]` in `pyproject.toml`.
Also settled the two `scada_gw108.py` `QUESTION FOR JESSICA` comments into plain statements (no value
change): the gw108's I²C peripherals share one bus (`/dev/i2c-1`), and the thermistor
`AdcReferenceVolts=3.3` is the divider pull-up supply.

**Why:** the test suite imports top-level `gw_spaceheat` modules (`show_layout`, `ltn_app`, …), so it
only collected when `gw_spaceheat` was on `sys.path` — previously supplied by the `gw` shell alias's
`PYTHONPATH`, which broke after the Coding→GridWorks checkout move. With this, `pytest` collects from the
repo root with no external `PYTHONPATH` (117 tests collected with `PYTHONPATH` unset). The gw108 comments
were the open hardware questions, now confirmed. ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-22 — Batch 3 i2c: the gw1.scada.device.type.gt board (`e0325686`)

**What:** The capstone of the gwsproto→sema conformance sweep. Two new sub-types `I2cBus`
(`Name`/`BusNumber`) and `NativeGpioPin` (`Name`/`BcmPin`), and `ScadaDeviceTypeGt` rewritten to mirror
the sema `gw1.scada.device.type.gt/000` schema — composing `BusList`, `NativeGpioInputs`/`Outputs`,
`I2cRelays`, `CtAdc`, `ThermistorAdcs`, `Dacs`, `TelemetryNameList`, with the `BusMembership` axiom as a
`check_axiom_1` method (every I2cBus a config references must be a Name in BusList). The old nested
`BaseModel`s in `scada_device_type_gt.py` are retired. Local class name stays `ScadaDeviceTypeGt` while
the wire `TypeName` is `gw1.scada.device.type.gt`; the in-flight `Gw1ScadaDeviceTypeGt` name is renamed
back to `ScadaDeviceTypeGt` across `nolan_layout.py`, `relay.py`, `gw108_nolan_zones.py`, and the three
new names are exported from the package `__init__`. `scada_gw108.py` rebuilt against the new structure
(dict→list, `Register`→`RegisterIndex`, every config given `Name`/`I2cBus`, one `DefaultBus`).

**Why:** the board descriptor is the type the whole i2c family was built to compose; with it the sweep
covers the full hardware-layout vocabulary. The serialized gw108 is the schema's example, confirmed
against the sema runtime (`sema validate` → OK) and its `BusMembership` rejection. Two gw108 hardware
values had no prior field and are flagged in-code for Jessica (single-bus assumption;
`AdcReferenceVolts=3.3`). ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-22 — Batch 2 i2c (`75da8146`)

**What:** Added the gwsproto i2c config family (Batch 2 of the gwsproto→sema conformance sweep):
new types `I2cRelayConfig`, `I2cAdcConfig`, `I2cDacConfig`, `I2cThermistorInterfaceConfig` + the
`I2cAdcType` (Ads1115/Ads1015) and `I2cDacType` (Mcp4728/Mcp4725) enums. Introduced a shared
`PascalCase` format in `property_format.py` (alongside `NonNegativeInt`) and applied it to the config
name/bus fields (`RelayName`, `I2cBus`, `Name`, `DacName`). Reworked the Batch 1 bus-op types so each
sema schema axiom is mirrored as a `@model_validator(mode="after")` `check_axiom_n` method — replacing
the `Literal[0,1]`/`Literal[1,2]` shortcuts — covering `BitValueRange` (write.bit), `NumBytesRange`
(read.reg/write.reg), `ValueFitsNumBytes` (write.reg), and `ErrorIffFailure` (result).

**Why:** the configs are the per-chip descriptors the board (Batch 3) composes; the `PascalCase` format
keeps device/bus names wire-conformant rather than free `str`; axioms-as-methods is the standing rule
(see `base-CLAUDE.md`) — value-range constraints belong in a numbered `check_axiom_n` that mirrors
the sema axiom, not buried in a `Literal`, so the gwsproto producer and the sema runtime enforce the
same contract. Each type's emitted payload was confirmed against the sema runtime (`sema validate`)
before its example was added schema-side. ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-22 — alphabetizing the gwsproto inits (`7201e5a4`)

**What:** Alphabetized the import blocks and `__all__` lists of `gwsproto/named_types/__init__.py`
and `gwsproto/enums/__init__.py` (ruff `I` + `RUF022`). This was only safe after the prior commit's
fix to the three modules that imported siblings *via the package `__init__`* — alphabetical order had
reordered an importer ahead of its dependency, triggering a partially-initialized-module circular
import.

**Why:** import hygiene, and it enforces the rule that a `named_types` module must never import from
the package `gwsproto.named_types` (always from the specific sibling module). ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-22 — batch 1 i2c sema words (`210ed585`)

**What:** Aligned the gwsproto i2c bus-op family to the sema schemas (Batch 1 of the
gwsproto→sema conformance sweep). New types `I2cBitAddress`, `I2cRegAddress`, `I2cReadReg`,
`I2cWriteReg` + the `I2cOperation` enum; `I2cReadBit`/`I2cWriteBit`/`I2cResult` rewritten from
their old flat shape to **compose** the address sub-types (`Address: I2cBitAddress`/`I2cRegAddress`)
— `i2c.result` now carries `Operation: I2cOperation` (was a `Literal`), a widened `Value`, and no
address echo. Added a non-coercive `NonNegativeInt` to `property_format` (the i2c types import it,
replacing inline `Annotated[StrictInt, Field(ge=0)]`). Exported all new types/enum. Also fixed three
modules that imported siblings via the package `__init__` (`slow_contract_heartbeat`,
`gw108_gpio_sensor_component_gt`, `snapshot_spaceheat`) to import from the specific module — a
package-self-import is a latent circular-import trap.

**Why:** sema is the source of truth and these hand-written gwsproto types must match it; each was
verified by building a sample and decoding it through the sema runtime (`sema validate`), and the
validated sample became the schema's example. The composed/address shape mirrors sema's
`$ref`-composition. ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

**What:** Three things. (1) Moved the shared component base out of `named_types/`
into `gwsproto/type_helpers/component_base.py` and fixed its long-standing
class-name typo `CommponentBase` → `ComponentBase`; re-added `ComponentGt` (the
generic concrete component, `TypeName` `component.gt`) as a flat named type
inheriting `ComponentBase`. Repointed every concrete `*ComponentGt`, `decoders.py`
(fallback instantiates `ComponentGt`), `data_classes/hardware_layout.py`, and
`data_classes/components/component.py` to `ComponentBase` from `type_helpers`;
re-exported `ComponentGt` from `named_types`. (2) Implemented the
Channel-Name-uniqueness axiom as `check_axiom_1` in **each** concrete component
(removed the no-op stub from `ComponentBase`); existing per-component axioms
renumbered up. (3) Deleted unused components — `fibaro_smart_implant` (dead IoT
device, no field instances) and `resistive_heater` (both the named-type and the
data-class wrapper). 29 files.

**Why:** sema types do not inherit from one another, so the base belongs in
`type_helpers`, not the `named_types` sema-word namespace, and each component
owns its own axioms — the gwsproto half of honoring the flat-sema law (paying
down the "gwsproto inheritance is a flaw, left for the proactor port" interim
note). The matching sema-side axioms land separately (sema `2823a2b`). ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-17 — name shuffle (`2ca8f730`)

**What:** Second pass of the sema-native name cleanup begun in `beb964e8`.
Renamed the generated zone type `Gw1HvacZone` → `HvacZone` (module
`gw1_hvac_zone.py` → `hvac_zone.py`) and the unit enum `Unit` → `SpaceheatUnit`,
updating every import site in `gw_spaceheat/` (house0 sema-gen, the `layout_gen/`
generators, `house0_bijection.py`) and gwsproto (`house0_hydronic`,
`house0_layout`, `unit_quantity_projection`, `device_types`). Also stripped the
redundant "Values:/links" docstring blocks from ~25 generated enum modules and
alphabetized the `SpaceheatUnit` import in `enums/__init__.py`. 68 files,
net −210 lines.

**Why:** the generated sema-native symbols should read by their bare domain names,
and the enum docstrings duplicated the schema_url already on each class — a sema
type's docstring is the `Sema:` URL and nothing else. Pure rename/cleanup; no
wire-format or schema change. ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-16 — renaming (`beb964e8`)

**What:** Strip the `Gw1`/`Gw` prefixes from the generated sema-native names so
the generated symbols read by their bare domain names: `Gw1DeviceType` →
`DeviceType`, `GwQuantity` → `Quantity`, `GwHouse0Hydronic` → `House0Hydronic`,
and the module/class `gw1_scada_gw108` → `scada_gw108`. Mechanical rename swept
across the `layout_gen/` emitters, the actor drivers, `house0_sema_gen.py`,
`house0_bijection.py`, and the gwsproto data classes — no behavior change.

**Why:** The `Gw1`/`Gw` prefixes were legacy noise carried over from the old
naming; the sema-native convention names the type by its domain meaning alone.
Continuation of the house0_sema_gen naming-hygiene pass.

## 2026-06-16 — House0 names hold only House0-specific names (`63795377`)

**What:** Extended the sema-native gen with the fleet builders the sim stub never exercised, and got a
real production home (`oak.json`: 4 zones, 3 tanks, no sieg) to `sema_gen(config) == dc_to_sema(load)`
content+id-equal. New generic, config-driven emitters: eGauge power meter (`PwrChannelSpec` — modbus
register map + pump/boiler/whitewire about-nodes), ADS analog-temp (`AdsChannelSpec` — pipe temps; the
`GridworksTsnap1ScadaBoard` i2c map is an invariant constant), Reed flow meters (`FlowSpec`), real
`pico.tank.module` tanks vs the sim stub (`tank_kind` axis + `TankSpec`) with affine depth calibration
(depths 1&3 affine M·x+B, depth 2 identity). Surfaced bespoke-per-home knobs as config: web-server
`Port`, relay `I2cAddressList`, poller DisplayName uses the zone index (not device id), and three-way
zone-label casing. The diff harness (`house0_sema_gen_check.py`) gained an order-INSENSITIVE comparison
(`_canon` sorts each collection before `==`) — list position in a layout is historical load order, not
semantic, so the gen emits a canonical order and a fixture adopts it on migration.

**Why:** Task a of hardware-layout-pass-one — proving the gen reproduces a real fleet home (not just
the sim stub) end to end, with UUIDs preserved and on the new naming convention. Remaining fleet homes:
elm/fir (same no-sieg shape, different device maps), then beech/maple (the sieg loop).

**Names hygiene — `House0*` classes hold ONLY House0-specific names.** The name classes stay
flat/separate and do NOT compose from one another; the **consumer picks the appropriate class** per
name. Removed every name from `House0ChannelNames`/`House0NodeNames` that duplicates a
`core`/`hydronic_spaceheat` name: `House0ChannelNames` now carries only the 12 House0 krida relay-state
channels (dropped the power/pipe-temp/flow/010V/energy channels and `vdc-relay`), and `House0NodeNames`
only the krida relay nodes + House0 instrumentation (`hubitat`, `analog-temp`, `relay-multiplexer`,
`zero-ten-multiplexer`, the BTU nodes) — dropping the system actors, pumps, pipe temps, flows, 010V,
buffer, oat. `House0ZoneChannelNames` likewise keeps only `whitewire_pwr`/`stat_temp`. The generator
now references `CoreNodeNames`/`HydronicSpaceheatNodeNames` (and the channel equivalents) directly for
the shared names, and the `House0*` classes only for House0-specific ones. Verified: both gen configs
(house0 + oak) stay `GEN OK`, all fleet layouts still load, maple round-trip green. ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-16 — house0_sema_gen relay bank + uuid-preserving new-convention naming (`cad3962c`)

**What:** Built the relay bank in the sema-native gen (`house0_sema_gen.py`): `emit_relays` emits the
i2c Krida `I2cMultichannelDtRelayComponentGt` (14 `relay.actor.config` in exact layout order, krida idx
12 before 11), the relay-multiplexer node, the 14 relay nodes (with their handles/display names), and
the 14 relay-state DataChannels — driven by compact `_RELAY_KINDS` / `_NONZONE_RELAYS` spec tables plus
a per-zone failsafe/ops pair. The gen now emits the **new `names/` convention**, whose one systematic
House0 change is that relay-state channels drop the trailing relay-index (`vdc-relay1` → `vdc-relay`).
UUIDs are preserved across that rename: the gen indexes a reference layout's channel ids by their
*stripped* (new) name (`strip_relay_idx`), so an emitted new name inherits the frozen fixture's existing
UUID — the `LayoutIDMap` "maintain uuids from an existing layout" feature extended across the rename.
The diff harness (`house0_sema_gen_check.py`) applies the same rename to its comparison target. Also
fixed two `names/` defects surfaced here: `House0ChannelNames.store_flow` (was a copy-paste of
`primary-flow`) and `HydronicSpaceheatNodeNames.vdc_relay` (`vdc_relay` → `vdc-relay`, a malformed
SpaceheatName); and added the zone relay-state channel names to `House0ZoneChannelNames`.

**Why:** Task a of hardware-layout-pass-one, executing the decision to adopt the new naming conventions
now while keeping existing production-layout UUIDs. The relay bank is the largest builder; landing it
proves the new-convention + uuid-preservation approach end to end (verified: the gen's `vdc-relay`
carries the fixture's `vdc-relay1` UUID, zero content diff on relay nodes/channels). Remaining gen
builders (web-server, hubitat+poller, sim tanks, dfr, the 8 derived channels) follow. ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-16 — prep for house0_sema_gen (`7697db49`)

**What:** Added the sema-native House0 layout generator and its diff harness in `gw_spaceheat/`.
`house0_sema_gen.py` builds a `gw.house0.layout` Sema object directly from a config
(`sema_gen(config, reference)`), pulling stable IDs by name from a reference layout via `LayoutIDMap`
(the same mechanism the old dc gen uses); this skeleton emits GNodes, the Hydronic block, the 14
invariant system-actor nodes, and the power-meter device-type/component/nodes/`*-pwr` channels.
`house0_sema_gen_check.py` diffs `sema_gen(config) == dc_to_sema(load(reference))` and prints the
field-level gap. Also fixed two bugs in the `gwsproto/names/` hierarchy surfaced by running the gen:
`House0NodeNames.__init__` called `House0ZoneNodeNames(zone, idx+1)` (arity mismatch — the class takes
only `idx`); and `HydronicSpaceheatNodeNames` carried malformed SpaceheatNames `hp_idu`/`primary_flow`
(underscores → hyphens, which fail the SpaceheatName format).

**Why:** Task a of hardware-layout-pass-one — a sema-native gen is the **fixture factory** for the
layout-axiom counterexample tests (only it can emit a layout that *violates* a `gw.house0.layout`
axiom, since the dc loader's Python guards raise before the sema codec runs) and the parallel the
`sema_gen == dc_to_sema(load(...))` equivalence is checked against. The diff harness is the EDD driver:
generate → observe the gap → close it. The names fixes are the underscore-format bugs the design
predicted this pass would surface. ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-16 — mark required-node layout properties as design-brainstorm, not used yet (`a82e714c`)

**What:** Added "DESIGN BRAINSTORM — NOT USED YET" docstrings to `House0Layout.required_topology_nodes`
and `required_system_actor_nodes` (`data_classes/house_0_layout.py`), noting they are enforced
nowhere, are written in legacy `H0N` terms, and are already known too strict (maple runs `hp_odu`-only,
no `hp_idu`, yet is still House0).

**Why:** these two properties are a first-guess spec of what the five production homes need to run, to
be reworked into real per-layout sema axioms in hardware-layout-pass-2 (after `H0N` is dropped). The
docstrings stop a reader mistaking them for live validation. ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-15 — bring back thoughts on scada device type gt (`d4608cfd`)

**What:** Added two gwsproto files sketching the gw108 SCADA-board device type. `named_types/
scada_device_type_gt.py` defines `ScadaDeviceTypeGt` (`gw1.scada.device.type.gt/001`, a transitional
type extending `ComponentAttributeClassGt`) plus its config sub-models — `I2cBitAddress`
(I2cAddress/Register/BitIndex), `I2cRelayConfig` (address + `SupportedWiringConfigs` + Notes),
`I2cAdcConfig`, `I2cThermistorInterfaceConfig`, `I2cDacConfig`, `NativeGpioConfig` (name→BCM-pin
in/out maps). `data_classes/device_types/gw1_scada_gw108.py` is the concrete `gw108_device_type`
instance: native GPIO (zone whitewires + shutdown in; tstat-power/Vdc/watchdog/power-off out), the
full I2C relay bank on expanders `0x20`/`0x21` (zone failsafe + scada relays, buffer/store heating
elements, heat-pump enable, boiler-buffer valve, misc), the CT ADC (`0x48`, ADS1115), one thermistor
ADC (`0x49`, 5.65 kΩ pullup), and the zones DAC (`0x60`, MCP4728).

**Why:** captures how the gw108 hardware board is actually wired and how the Nolan relay structure
should be fleshed out — the device-type record the hardware-layout pass-one work points at as the
lens for the Nolan layout refactor. Brought back as reference for that build-out; not yet wired into
a layout. ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-15 — patch layout roundtrip script (`e48393be`)

**What:** Flipped the focused layout round-trip to **scada-originated**: removed the scada returner
(`gw_spaceheat/layout_roundtrip_return.py`) and added a driver (`gw_spaceheat/layout_roundtrip.py`)
that loads a real dc layout JSON (default `tests/config/maple.json`), converts it to the
`gw.house0.layout` sema type via the house0 bijection, ships it to gwta (shelling out to the
terminalasset venv), decodes the return through gwsproto, and compares — with a channel-level diff
reporter (the thing that surfaced the `SecondsX10` degradation).

**Why:** the round-trip should start from a real deployed-style layout (a dc), not a gwta-built
minimal instance — so it proves scada↔gwta wire agreement end-to-end from `maple.json`. Pairs with the
gwta returner (gridworks-terminalasset `a83b8614`).

## 2026-06-15 — cleaning up gwsproto enums (`096c5f21`)

**What:** Brought the gwsproto enums and `derived.channel.gt` into faithful agreement with the gwta
snapshot. Enums: bumped `gw1.unit` 000→001 (added `Seconds`, `SecondsX10`, `Milliseconds`), `gw1.quantity`
000→001 (added `Time`), `gw1.actor.class` 011→012 (added `SimSensorActor`, `SimRelayActor`); ported the
missing `i2c.adc.channel` (v000); added the matching `UNIT_TO_QUANTITY` rows (the three time units →
`Time`). Normalized every gwsproto enum so its docstring `Sema:` URL version equals its `enum_version()`
classmethod (added the method where only `version()` or a bare docstring existed; left genuinely
version-less enums alone). Ported `gw1.unit.quantity.projection` as `UnitQuantityProjection`
(`named_types/unit_quantity_projection.py`). `derived.channel.gt`: made `OutputUnit`/`OutputQuantity`/
`InputChannelNames` required and replaced the bespoke validators with `check_axiom_1..4` copied verbatim
from gwta (PascalCase); the sieg `hp-keep-seconds-x-10` channel now carries `OutputUnit=SecondsX10`
(→ `OutputQuantity=Time`); gens set `OutputQuantity=UnitQuantityProjection.project(OutputUnit)` at each
site. Also finished the `AslEnum`→`SemaEnum` rename (three straggler refs in `actors/relay.py`,
`actors/i2c_relay_multiplexer.py`, the `gw_str_enum.py` docstring) and regenerated the sieg-loop
fixtures (`maple`, `beech`).

**Why:** the earlier `derived.channel.gt` "Optional OutputUnit" was a symptom of gwsproto's `gw1.unit`
lagging gwta — it lacked `SecondsX10`, so the one trigger-only channel had no unit to name. Syncing the
enums makes the unit expressible and lets the type match gwta's contract exactly (required fields + the
unit↔quantity projection axiom), closing the last ⚠️ in the hardware-layout pass-one type checklist.
Scada suite green (114 passed, 3 skipped; the lone `test_async_power_update` failure is a pre-existing
timing flake, passes in isolation). ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-15 — rip out all cac references; update components (`9e258d01`)

**What:** Deleted the legacy ComponentAttributeClass ("cac") machinery from `gwsproto` and switched
the loader + gens to the device-type model. Gone: `CacDecoder` (→ `DeviceTypeDecoder`, regex
`.*\.device\.type\.gt`), the `*.cac.gt` types (`ads111x.based.cac.gt`, `electric.meter.cac.gt`,
`resistive.heater.cac.gt`), `ComponentAttributeClassGt` / `component.attribute.class.gt`, the
`cacs.py` union, and every `ComponentAttributeClassId`. The loader's `cacs`/`load_cacs`/`.cac` became
`device_types`/`load_device_types`/`.device_type`; the four `*Cacs` layout buckets collapsed to the
single gwta `DeviceTypes` list; `layout_db.add_cacs` → `add_device_types`. Record-bearing families
(ads111x, electric.meter, gw1.scada) emit real `*.device.type.gt` records; record-less families read
identity off `component.gt.DeviceType`. Also: `derived.channel.gt` bumped v001→v002 (`OutputQuantity`,
auto-derived from `OutputUnit`); `web.server.component.gt` pinned to v002; the divergent
`scada_device_type_gt.py` (v001) dropped for the new `gw1_scada_device_type_gt.py` (v000);
`house0_bijection` `DeviceTypes` is now a trivial passthrough. Incidental: `vdc_relay_name` reads
`self.hydronic.Strategy` (fixes a latent break fixture-regen exposed).

**Why:** every gwsproto component type already carried the open `DeviceType` string and the loader
already keyed "cacs" by `DeviceType` — the cac layer was dead weight pretending to be a contract that
no gwta type matches. Removing it makes `dc_to_sema` trivial (the round-trip blocker) and aligns
gwsproto to the gwta `gw.house0.layout` wire shape. Scada suite green (114 passed, 3 skipped),
dc→sema→dc bijection lossless, all six gens load. One open divergence: gwta `derived.channel.gt` v002
makes `OutputUnit`/`OutputQuantity` required, gwsproto keeps them Optional for trigger-only channels —
flagged in the hardware-layout pass-one checklist for a decision. ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-15 — Support maple sieg-loop config: sum + integrate-relay-motion derived-channel strategies (`fe4e1794`)

**What:** Two changes so the `use_sieg_loop=True` (config-3) gen path works (maple is the first
layout to exercise it): (1) `hardware_layout.validate_derived_channels` gained `case "sum"`
(validate ≥2 `InputChannelNames` + `EmissionMethod.OnTrigger` — maple's derived `primary-flow =
sieg-send + sieg-flow`) and `case "integrate-relay-motion"` (the SiegLoop-produced
`hp-keep-seconds-x-10` channel; derived-generator skips it). (2) Fixed that channel's definition in
`layout_db.add_stub_scadas` — `Strategy` was `"Integrate relay motion"` (invalid `SpaceheatName`,
spaces) and `EmissionMethod` was missing; now `"integrate-relay-motion"` + `OnTrigger`.

**Why:** the sieg-loop gen path was never validated before (no layout ran `use_sieg_loop=True`); both
were latent breaks the maple config-3 build-out surfaced. With them, maple's dc gen loads, the full
actor stack instantiates, and `dc_to_sema` produces a clean sema layout (`PrimaryFlowSource=
DerivedSiegSum`, the `sum` `primary-flow` channel). Scada suite green (114). (hardware-layout
pass-one, [OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-15 — add hydronic to layout in layout_gen (`d31b2918`)

**What:** `LayoutDb.dict()` now folds the flat hydronic keys the per-device builders write
(`ZoneList`/`CriticalZoneList`/`ZoneKwhPerDegFList`/`TotalStoreTanks`/`FlowManifoldVariant`/
`UseSiegLoop`/`Strategy`) into the typed nested `"Hydronic"` block (`gw.house0.hydronic` shape:
`Zones` of `gw1.hvac.zone`, `SiegLoopPlumbed`, `PrimaryFlowSource`, …) via a new `_nest_hydronic`.
The builders keep reading the flat `misc` keys during generation (e.g. `add_house0_relays` reads
`misc["ZoneList"]`), so only the *output* shape changed. Added `StubConfig.primary_flow_source`
(default `"Measured"`).

**Why:** the generated/deployed layout now carries the same typed `Hydronic` structure the dc + sema
use, so `gen → dc.load → dc_to_sema → gwta` runs on the typed shape end-to-end. Verified: gen produces
a nested layout, the dc reads `self.hydronic`, `dc_to_sema` has no gaps; committed flat fixtures still
load via the dc dual-read; scada suite green (114). (hardware-layout pass-one, [OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-15 — House0 dataclass: carry typed gw.house0.hydronic; bijection writes nested Hydronic; add sieg_send name (`1efa487c`)

**What:** `House0Layout` (data class) now builds and carries `self.hydronic: GwHouse0Hydronic`
(`_build_hydronic`): it reads the nested `"Hydronic"` block if present, else builds the typed
hydronic from the legacy flat top-level keys (`ZoneList`/`FlowManifoldVariant`/… — transitional,
dual-read). The flat accessors (`self.zone_list`, `self.critical_zone_list`,
`self.zone_kwh_per_deg_f_list`, `self.total_store_tanks`, `self.use_sieg_loop`,
`self.flow_manifold_variant`) are now **derived from `self.hydronic`** so the actor sites are
untouched (a later sweep moves those references onto `self.hydronic.*`). `load_args` reads the sieg
topology from the typed `Hydronic` too. The dc→sema map (`house0_bijection.dc_to_sema`) now just uses
`dc.hydronic`, and `sema_to_layout_dict` writes the nested `"Hydronic"` block (not flat keys), so
`dc → sema → dc` is lossless again (it broke when `House0Layout.Hydronic` became typed). Also fixed a
`sieg_send` typo (`HNN.seig_send` → `HNN.sieg_send`) in `hydronic_spaceheat/channel_names.py`.

**Why:** the dc structure now matches the sema layout (the hydronic type lives on the dataclass), so
the dc→sema bridge — the validation reference for the forthcoming parallel sema gen — is clean and
the bijection round-trip holds. `dc → sema → dc` lossless, scada ↔ gwta round-trip green, scada suite
green (114). (hardware-layout pass-one, [OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-15 — gwsproto: port gw1.hvac.zone + gw.house0.hydronic + primary-flow-source enum; type House0Layout.Hydronic (`964f32b8`)

**What:** Hand-ported the three new sema words into gwsproto to match the gwta snapshot:
`enums/gw_house0_primary_flow_source.py` (`GwHouse0PrimaryFlowSource`: `Measured` | `DerivedSiegSum`,
an `AslEnum`), `named_types/gw1_hvac_zone.py` (`Gw1HvacZone`: `Name`/`Critical`/`KwhPerDegF`), and
`named_types/gw_house0_hydronic.py` (`GwHouse0Hydronic`: `Zones`/`TotalStoreTanks`/`UseSiegLoop`/
`SiegLoopPlumbed`/`PrimaryFlowSource`/`Strategy` + axiom `UseSiegLoop ⟹ SiegLoopPlumbed`). Changed
`House0Layout.Hydronic` from `Optional[dict]` to `Optional[GwHouse0Hydronic]`. Exports added.

**Why:** the gwsproto wire type now mirrors the gwta snapshot's typed `gw.house0.layout` (the
hand-port step of the sema→gwta→gwsproto loop) instead of passing Hydronic through as a freeform
dict. Full typed Hydronic decodes + re-encodes PascalCase, the axiom fires, the house0 + simple.sim
round-trips stay green, scada suite green (114). Nolan's Hydronic stays freeform in both gwta and
gwsproto (unchanged) — it adopts `gw1.hvac.zone` when its hydronic is promoted. (hardware-layout
pass-one, [OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-15 — derived_generator: add the `sum` derived-channel strategy (`9fb6d584`)

**What:** Added `handle_sum` to `DerivedGenerator` (registered as strategy `"sum"`, with an
init-time check that the inputs share one unit). It emits `dc.Name = Σ InputChannelNames` — reading
the fresh input payload plus the cached latest of the other inputs (`self.data.latest_channel_values`)
and waiting, emitting nothing, until every input has been seen. Generic (no per-house names).

**Why:** the active path needs a `sum` strategy so a Siegenthaler-loop house can derive
`primary-flow = sieg-send + sieg-flow` (replacing the removed `hack_maple_primary_flow`). This is the
strategy half; the per-house *wiring* (declaring the derived channel in the gen) is separate and
currently blocked on a domain question (no house's gen is in the derived-sum config yet — see the
design). `test_derived` green; scada suite green (`test_power_meter::test_async_power_update` is a
pre-existing async-timing flake, unrelated). (hardware-layout pass-one, [OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-15 — Serialize layout poller by_alias (PascalCase) in bijection + round-trip adapters (`4c0d497b`)

**What:** Added `by_alias=True` to the layout `model_dump(...)` calls in `gw_spaceheat/house0_bijection.py`
(the dc→sema bijection adapter) and `gw_spaceheat/layout_roundtrip_return.py` (the scada round-trip
return). The Hubitat poller types (`HubitatPollerGt` / `maker.api.attribute.gt`) use snake_case
python fields with `alias_generator=snake_to_camel`, so a plain `model_dump` emitted snake_case keys
(`hubitat_component_id`, `attribute_name`, …); `by_alias=True` emits the PascalCase wire names. GNode
types are PascalCase-native (no alias) so the GNode round-trip stays identical.

**Why:** the parked "bijection adapter serializes the poller by_alias" gap — snake_case poller keys
are non-PascalCase and were what fed the bad `gw.house0.layout` sema example (since corrected). The
deployed-layout writer (`LayoutDb.dict()`) already uses `by_alias=True`, so deployed fixtures +
tlayouts outputs were already PascalCase (no regen needed); this aligns the bijection/round-trip
adapters. Bijection harness green (GNode round-trip identical, poller now PascalCase); scada suite
green (114 passed); house0 + simple.sim round-trips green. (hardware-layout pass-one, [OPS-407](https://linear.app/gridworks/issue/OPS-407).)

**What (calibration v001):** Aligned gwsproto with the sema v001 calibration:
`LinearOneDimensionalCalibration`, `TankTempCalibration`, `TankTempCalibrationMap` → v001 with
`B`/`Depth*B` as **integer in the OutputUnit (FahrenheitX100)** domain. Fixed
`derived_generator.handle_affine` to compute `temp_x100 = int(M·(x_f·100) + B)` (apply B in
FahrenheitX100) — byte-identical to dev's working `int((M·x_f + B_f)·100)` with `B = B_f·100`.
Regenerated all 7 fixtures; the five real homes' calibrations are George's exact values sourced from
**dev/main × 100** (fixing the jm/spruce hand-shift, e.g. beech tank3 depth1 −481 → −108).

**What (retire stored map):** The layout no longer stores a `TankTempCalibrationMap` — each tank
depth's calibration lives in its (`identity`/`affine`) derived channel, the single source of truth.
Dropped the required key + loading + cross-check in `house_0_layout.py` (replaced
`validate_tank_temp_calibration_consistency` with a per-depth well-formed-derived-channel check);
`layout_db` stops writing `misc["TankTempCalibrationMap"]` (tmap stays a generation-time input);
`scada.py` stops passing `TMap` into `LayoutLite` (the Optional field now defaults None — a later
`layout.lite` bump can remove it). Removed the dead `process_synced_readings` / `_depth_calibration`
/ `hack_maple_primary_flow` cluster (the orphaned `self.tmap` path — `process_synced_readings` was
never dispatched; the active path is `handle_input_reading → _dispatch_derived_input → handle_affine`).

**Why:** the prior state mis-calibrated (B hand-shifted to FahrenheitX100 ints but `handle_affine`
applied it as °F); v001 makes value + code consistent, and the derived channels become the lone
calibration home. **Carried caveat:** removing `hack_maple_primary_flow` leaves maple's `primary-flow`
(= `sieg-send + sieg-flow`) **uncomputed** — see the design TODO (the `sum` strategy). Scada suite
green (114); gen scripts in the tlayouts repo.

## 2026-06-15 — WIP: add pico.btu.meter to House0Layout Components union (`fbebebc1`)

**What:** Added `PicoBtuMeterComponentGt` to the gwsproto `House0Layout` Components union (beech/
maple carry btu meters). WIP slice of the house0-layout build-up.

## 2026-06-15 — Add real-home runtime fixtures (beech/oak/maple/elm/fir) (`640a0d33`)

**What:** Added `tests/config/{beech,oak,maple,elm,fir}.json` — the five real House0 homes regenerated
from the (whipped-into-shape) tlayouts `gen_*.py` against the current scada layout_gen. Each loads as
`House0Layout` (beech 83 nodes/76 ch, oak 85/82, maple 78/73, elm 86/83, fir 87/84; 14 derived each)
and carries valid `g.node.gt` GNodes (promoted from the legacy flat shape, key-derived
BaseClass/GNodeClass + PositionPointId). Suite green (114).

**Why:** real per-home layouts as runtime test fixtures, replacing reliance on only the synthetic
nolan/house0 fixtures. The generators live in the tlayouts repo; this commit is just the generated
fixtures consumed by the scada tests.

## 2026-06-15 — Promote layout GNodes to g.node.gt; House0 dc↔sema bijection harness (`69ab5564`)

**What:** Promoted the layout's GNode representation to `g.node.gt/004`. `layout_db.py` emission and
both fixtures (`house0`/`nolan-layout.json`) now carry `g.node.gt`-shaped GNode entries —
`BaseClass` + `GNodeClass` aligned (axiom 1), `GNodeStatus → Status`, `PositionPointId` for the
non-Logical LTN/TA (axiom 2), Scada as `BaseClass: Logical`, and legacy `AtomicTNode →
LeafTransactiveNode`. The `g_node_alias`/`_id` accessors read `Alias`/`GNodeId` and were untouched.
Added `gw_spaceheat/house0_bijection.py` — the `dc → sema → dc` EDD harness.

**Why:** the bijection is the EDD proof that `gw.house0.layout` encodes every part of the
production House0 data-class layout. It showed all categories encoded except GNodes (loose legacy
dicts); promoting them to `g.node.gt` closes it — the harness now reports all 7 categories encode
and the GNode round-trip is identical. Scada suite green (114).

## 2026-06-15 — House0Layout + SimpleSimLayout layout types; layout round-trip return (`d1f5b0e6`)

**What:** Hand-ported the three layout types into gwsproto to match the Sema snapshot (Sema is the
source of truth). `House0Layout` (`gw.house0.layout`) carries the full shape mirroring the sema type
— optional `GNodes`/`ShNodes`/`DataChannels`/`DerivedChannels`/`Components` (House0 oneOf union) /
`DeviceTypes` (`ComponentAttributeClassGt` stand-in, like the Nolan scaffold) / `Hydronic`, with
only TypeName+Version required. `SimpleSimLayout` (`gw1.simple.sim.layout`) is the minimal stub. The
existing Nolan scaffold class was renamed `GwNolanLayout` → `NolanLayout` (file → `nolan_layout.py`)
for the agreed short local names; `House0Layout` + `SimpleSimLayout` registered in
`named_types/__init__`. Added `gw_spaceheat/layout_roundtrip_return.py` — the scada side of the
bidirectional layout round-trip (decodes + re-encodes a sent layout through gwsproto).

**Why:** Completes the sema→snapshot→gwsproto loop for the layout baselines; the round-trip
(`gridworks-terminalasset/layout_roundtrip.py` ↔ this return script) is green for house0 +
simple.sim. Scada suite green (114).

## 2026-06-14 — layout_gen: rebuild simulated tanks (new device-type model); green the suite (`955869b7`)

**What:** Greened the scada suite after the cac→DeviceType migration. (1) Rebuilt
`layout_gen/simulated_tanks.py` in the new device-type model — the deleted file used the gone
`MakeModel.GRIDWORKS__SIMMULTITEMP` / `ComponentAttributeClassId` / `make_cac_id` /
`CACS_BY_MAKE_MODEL` APIs; the rewrite registers a `gw1.device.type` record
(`GridworksSimSensor`) and emits `SimPicoTankModuleComponentGt(DeviceType=…)`, mirroring the
already-migrated `tank3.py`. (2) Re-wired `add_simulated_tanks` + the per-tank loop back into
both `fixture_layouts.py` builders, so the `*-depth{i}-device` channels the
`add_house0_derived_channels` tank-depth derived channels depend on exist again (buffer + tank1,
matching `TotalStoreTanks=1`). (3) Regenerated `tests/config/{nolan,house0}-layout.json` to the
DeviceType shape via `genlayout mktest`. (4) Fixed `show_layout.py`'s `print_component_dicts` to
join cacs by `DeviceType` (was `ComponentAttributeClassId`). (5) Fixed the `tests/named_types/*`
sample dicts — `ComponentAttributeClassId` → `DeviceType`, and bumped the stale `Version`
literals to the single current runtime version (`spaceheat.node.gt` 301→302, i2c.thermistor
001→002, i2c.multichannel 004→005, pico.tank 011→012, pico.flow 000→001).

**Why:** the in-suite `layout_gen`-green for both real layouts is the sub-gate of the
hardware-layout pass-one EDD bar (the real verification is the gwta round-trip). Suite now
114 passed / 3 skipped. The sim tank module's purpose is to exercise the `api_tank_module.py`
actor in unit tests. [OPS-407](https://linear.app/gridworks/issue/OPS-407).

## 2026-06-15 — gwsproto: add g.node.gt + its enums; GwNolanLayout scaffold (`a0210a00`)

**What:** Hand-ported from the gwta sema snapshot runtime: `GNodeGt` (`g.node.gt/004`, with all
5 axioms — ClassConsistency / PhysicalGNodeLocations / AliasTransitionConsistency /
GNodeClassNamespacing / AliasSuffixSemantics) and its two enums `BaseGNodeClass`
(`base.g.node.class`) + `GNodeStatus` (`g.node.status`), in gwsproto idiom (AslEnum / BaseModel /
property_format, PascalCase fields). Registered in the enum + named_type `__init__`. Also added a
`GwNolanLayout` scaffold (`gw.nolan.layout`, full structure, axioms as a commented TODO block;
`GNodes` now typed `List[GNodeGt]`). And `ads111x.based.component.gt`: the `OpenVoltageByAds`
Near5 field-validator became `check_axiom_1` (OpenVoltageByAdsRange [4.5, 5.5]) mirroring the new
sema axiom — the Near5 property format is retired.

**Why:** the layout types' `GNodes` field needs `g.node.gt`, which had no gwsproto class. Verified
end-to-end: gwsproto `GNodeGt` validates the snapshot's `g.node.gt` sample (axioms pass) → re-emits
→ `gwta.sema` decodes it back. Imports + collection clean (117 tests). Next session: the
`gw.house0.layout` + `gw1.simple.sim.layout` sema types, then copy all 3 layout runtimes into
gwsproto. [OPS-407](https://linear.app/gridworks/issue/OPS-407).

## 2026-06-14 — gwsproto: align all 27 types to the sema snapshot (`62cf522d`)

**What:** Brought gwsproto into full version + shape parity with the terminal-asset sema
snapshot (the rule: a gwsproto type's `Version` equals its sema word's version). (1) Bumped 10
lagging `Version` literals the cac→DeviceType migration left behind — `spaceheat.node.gt`
301→302; electric.meter / gw108.* / i2c.thermistor.reader 001→002; i2c.multichannel 004→005;
pico.tank 011→012; pico.btu / pico.flow / sim.pico.tank →001 (sim.pico also `SimulatesVersion`
011→012). Shapes already matched — version-only. (2) Created `SimSensorComponentGt` +
`SimRelayComponentGt` (were missing). (3) Gave the Hubitat nested sub-types
(`HubitatGt`, `HubitatPollerGt`, `MakerAPIAttributeGt`) `TypeName`/`Version` so they are proper
sema objects. All five exported from `named_types/__init__`.

**Why:** so scada can emit every snapshot type and gridworks-terminalasset's `gwta.sema` codec
decodes it. Verified end-to-end: each type built in gwsproto → serialized → decoded through
`gwta.sema` = **27/27**. Imports + collection clean (117 tests). The remaining suite reds are
the pre-existing old-shape layout fixtures (separate gate). [OPS-407](https://linear.app/gridworks/issue/OPS-407).

## 2026-06-14 — gwsproto: Hubitat components declare Version 000 (`609e098f`)

**What:** `HubitatComponentGt` and `HubitatPollerComponentGt` now declare
`Version: Literal["000"] = "000"` instead of inheriting `ComponentGt`'s `"002"`
(dfr/ads component types already had this override).

**Why:** A round-trip experiment (generate from gwsproto → publish to the dev
rabbit broker → capture → decode through the sema runtime) caught the bug: the
sema words `hubitat.component.gt` / `hubitat.poller.component.gt` are version
`000`, so the inherited `002` made the sema decoder reject the messages
("Unsupported version 002"). With the override both components decode clean
(2/2). EDD paying off — the contract mismatch was invisible to in-process tests
that don't cross the sema boundary.

## 2026-06-14 — gwsproto: remove MakeModel; relay AsyncCaptureDelta; names/simple_sim (`b23b07af`)

**What:** Completed the `make_model` removal at the gwsproto type level: `AdsChannelConfig`
and `multi.py`'s TSnap config moved `ThermistorMakeModel: MakeModel` →
`ThermistorDeviceType: str`; `btu.py`/`flow.py` moved `FlowMeterType: MakeModel` → `str`
(`Gw1DeviceType.SaierFlowSensor` / `.EkmFlowMeter`); the `MakeModel` enum was deleted and
unexported, one test dict key renamed. Also: added `AsyncCaptureDelta=1` to the 14 house0
relay configs in `relay.py` (they set `AsyncCapture=True` but RelayActorConfig v003's Axiom 1
now requires the delta — the generator had drifted from the committed fixture). Added a new
`names/simple_sim/` package (`opto_input` + `gw_temp`, mirroring nolan).

**Why:** `make_model` is retired across the hardware-layout vocabulary — device identity is the
`gw1.device.type` `DeviceType` now (sema side merged in PR #27). Doing the gwsproto type
migration cleanly first makes the eventual sema-generated upgrade graceful. The relay fix
unblocks house0 layout generation; `names/simple_sim/` seeds the third layout family. Imports
green, 117 tests collect. The umbrella `tlayouts/gen_*.py` hand-scripts still import
`MakeModel` and will break until folded into the new builders (expected — they are being
retired). [OPS-407](https://linear.app/gridworks/issue/OPS-407).

**What:** Docstrings only (no functional change) on `HubitatGt` and `HubitatComponentGt`:
record that the MakerAPI URL helpers (`url_config` / `maker_api_url_config` / `refresh_url` …)
are computed in app code, are NOT part of the `hubitat.gt` / `hubitat.component.gt` sema
contract, and will NOT be generated when these types are regenerated from sema in the proactor
port — they must keep living in app code.

**Why:** The matching sema words were just authored (sema `b7d2cae`); the URL machinery turned
out to be derived helpers, not serialized state. The note keeps the next agent (and the proactor
port) from assuming a sema-generated dataclass will carry these methods. Also flags that this
vocabulary serves the five legacy House0 homes with no forward expansion.

## 2026-06-14 — Hardware-layout pass one: cac_id → DeviceType migration (WIP `b0f03292`, `b358a676`)

**What:** The scada side of the cac→DeviceType migration, landed as two WIP commits (to be
squashed). `b0f03292`: `ComponentGt` drops `ComponentAttributeClassId` and carries
`DeviceType: str` (v002); `ComponentAttributeClassGt` becomes the device-type-record base keyed
by `DeviceType` (its `CACS_BY_MAKE_MODEL` Axiom-1 + the UUID gone); `hardware_layout` resolution
joins by `DeviceType` with the specialized record now optional; `layout_db` + the 12 `layout_gen`
generators restructured; new `Gw1DeviceType` enum (app-code only — the gwsproto sema types keep
an open `DeviceType: str`). `b358a676` ("remove cac_id"): the ~9 actor/driver dispatches moved
`cac.MakeModel → DeviceType`; the generators re-swept onto `Gw1DeviceType.X`; the `MakeModel`
field removed from the record base; `show_layout` fixed; `pico_flow`/`pico_btu` `FlowMeterType`
retyped to `str`; and `cacs_by_make_model.py` + the transitional `device_type_by_make_model.py`
deleted.

**Why:** Retire UUID device identity (`cac_id`) and make/model-as-CAC across the scada hardware
layout in favour of a readable `gw1.device.type` `DeviceType`. A device is now fully described by
its `DeviceType` plus its own fields; the `CACS_BY_MAKE_MODEL` bijection evaporates, the silent
type-alignment guard it provided moves to a layout axiom, and `make_model` as a phrase leaves
scada app code. Matches the sema contract in `2d55705` / `0cd2175`. Test fixtures are not yet
regenerated — regenerating them + greening the suite is the next step.

## 2026-06-13 — Rip out UNKNOWN device handling + the sim-multi-temp tank gen (`fc5f4d14`)

**What:** Deleted `unknown_power_meter_driver.py`, `unknown_multipurpose_sensor_driver.py`,
and `layout_gen/simulated_tanks.py`. `power_meter.py` / `multipurpose_sensor.py` no longer
fall back to an Unknown driver — an unrecognized device (or missing i2c/adafruit libs) now
raises `NotImplementedError`. `fixture_layouts.py` no longer adds simulated tanks to the
house0/nolan fixtures; dropped the obsolete (already-skipped) `test_tank_device_capture_period`.

**Why:** [OPS-407](https://linear.app/gridworks/issue/OPS-407) (hardware-layout-pass-one). The scada should loudly refuse unknown hardware
rather than run silently against it. The sim multi-temp tank (`GRIDWORKS__SIMMULTITEMP` /
`SimPicoTankModuleComponentGt`) is superseded by the all-purpose `GridworksSimSensor`
(configured from its Component `ConfigList`), so the old sim-tank layout-gen goes — matching
the `gw1.device.type` enum dropping `UnknownDeviceType` + `GridworksSimMultiTemp`. Fixtures
are temporarily tankless until `GridworksSimSensor` is wired (later in [OPS-407](https://linear.app/gridworks/issue/OPS-407)). `pytest`
green (114 passed).

## 2026-06-13 — docstring warning about aging stuff (`6989180f`)

**What:** Added a warning docstring to `gwsproto/named_types/scada_device_type_gt.py`
(`ScadaDeviceTypeGt`, `gw1.scada.device.type.gt`).

**Why:** The simulated-test-environment design resolved (Jessica, 2026-06-13) that
the generic device-type is `gw1.device.type.gt` (UUID-primary identity +
`MakeModel: string` descriptor), distinct from this **board-specific** type
(NativeGpio / I2cRelays / CtAdc / ThermistorAdcs / Dacs). The docstring marks that
boundary at the type so the two are never conflated — conflation would re-couple the
generic, version-stable, cross-company identity to SCADA-board hardware specifics. It
also flags that this type is gwsproto-only (not in sema — `gw.nolan.layout` dropped
its ref, sema `6f73174`/`af2bf49`) and that its `ComponentAttributeClassGt`
inheritance is the proactor-port flatten flaw, not a pattern to mirror.

## 2026-06-11 — Green the test suite: House0 AsyncCaptureDelta + local test dotenv wiring (`b3cf2c4b`)

**What:** Two coupled fixes landed together so `pytest` passes both
locally and in CI on `jm/spruce-unlimbo`:

1. **AsyncCaptureDelta restored to House0 layout.** `dab55d20` bumped
   `RelayActorConfig` to `003`, which *enforces* Axiom 1 (if
   `AsyncCapture` is true, `AsyncCaptureDelta` must exist — and the
   check is `not AsyncCaptureDelta`, so both absent and `null` fail),
   but only `nolan-layout.json` got the values. Added
   `AsyncCaptureDelta: 1` to the 14 relay configs in
   `tests/config/house0-layout.json` that lacked the key (relays are
   binary state, so a delta of 1 captures every change, matching
   nolan's relays). This is the bug behind CI's two `value_error`
   failures on `relay18`. `tests/config/layout-lite.json` carries the
   same `null` deltas but is loaded through the lite path, which does
   not exercise the axiom in any test — left untouched on purpose, since
   the goal was a green suite, not a speculative edit.

2. **Local test dotenv actually loads now.** `tests/conftest.py` declared
   `TEST_DOTENV_PATH` / `TEST_DOTENV_PATH_VAR` but never wired them, so
   `gwproactor_test` fell back to its own default name and loaded nothing.
   The LTN broker (`scada_mqtt = MQTTClient()`, `tls.use_tls` defaults
   True) then tried TLS against the plain local mosquitto and hung —
   every scada↔LTN link test timed out after 10 s. conftest now sets
   `GWPROACTOR_TEST_DOTENV_PATH` so the repo's local config loads, and
   `tests/.env-gw-spaceheat-test` is committed (copied from
   `tests/config/.env-local`, TLS off) and removed from `.gitignore` —
   the test rig should travel with the repo, not be hand-created per
   checkout. CI still overwrites it from `.env-ci` (TLS on, with certs),
   so CI keeps exercising the TLS path.

**Why:** the branch's tests were red both locally (link timeouts) and in
CI (the axiom failures). The merge `bb4f6294` was an early suspect but
was a red herring — the regression is the config-version bump that
enforced the axiom without backfilling House0, plus a long-standing dead
dotenv wiring that only bites a fresh checkout with no local rig.

## 2026-06-11 — Sim-time bridge: scada-side sim.timestep listener (OFI) (`aa802567`, PR #571)

**What:** On branch `jm/sim-time-bridge` (off `jm/spruce-unlimbo`): a
minimal listener that subscribes over MQTT to the time coordinator's
`sim.timestep` broadcasts, parses the JSON directly (deliberately
bypassing the gwsproto codec — OFI: interim, dies in the uv/AllyLink
rebuild), tracks latest sim time, and triggers the link keepalive per
the bridge plan (1-minute timesteps feed ping/ack; existing scada/LTN
stay wall-clock).

**Why:** the sim-time spoke of the simulated-test-environment design
([OPS-40](https://linear.app/gridworks/issue/OPS-40), hub + spoke Accepted · Pass 1 2026-06-11) — the simplest
scada-side hook for the bridge, per the decision to keep scada sim-time
machinery minimal until the rebuild.

## 2026-06-11 — Merge branch 'dev' into jm/spruce-unlimbo (`bb4f6294`)

**What:** Merge commit bringing the branch up to current dev (docs
additions, standby/ltn/sieg_loop updates). One conflict,
`tests/config/nolan-layout.json` (both-added): resolved keeping the
branch's version-bumped copy — RelayActorConfig `003` /
I2cThermistorChannelConfig `001` — over dev's stale `002`/`000`; only
those four Version lines differed.

**Why:** keep the spruce-unlimbo working branch current with dev per
its own design ("merge dev forward regularly"), and as the base for
the upcoming sim-time bridge work, which branches off
`jm/spruce-unlimbo`. The branch's bumped config versions are the ones
its post-glean code requires (the poison-message lesson: stale-version
payloads against post-bump code).

## 2026-06-10 — Bump nolan-layout config versions to match RelayActorConfig 003 / I2cThermistorChannelConfig 001 (`77d882ac`)

**What:** In `tests/config/nolan-layout.json`: the
`gw108.vdc.relay.component.gt` ConfigList entry 002→003
(RelayActorConfig) and the `i2c.thermistor.reader.component.gt`
component 000→001 + its two ConfigList entries 000→001
(I2cThermistorChannelConfig). Version strings only; the bumped types
added validators, no new required fields.

**Why:** The `2b603cc0` glean cherry-pick bumped these type versions and
updated `house0-layout.json`, but `nolan-layout.json` didn't exist on
`jm/spruce-new`, so the pick couldn't touch it — leaving every
nolan-layout load (and therefore `gws run` and the whole test suite,
which conftest points at this file) failing pydantic validation. Found
via `gws run --dry-run`; both scada and LTN dry-runs pass after the fix.

## 2026-06-10 — Bump channel config versions for RelayActorConfig and I2cThermistorChannelConfig (`dab55d20`, cherry-pick of `2b603cc0` onto `jm/spruce-unlimbo`)

**What:** Second of two cherry-picks gleaning `jm/spruce-new` onto
`jm/spruce-unlimbo` (the spruce-unlimbo working branch, cut from
`td/orig-pred-set`). Adds `ChannelConfigBase` type helper, bumps
RelayActorConfig / I2cThermistorChannelConfig (+ related channel-config
named types) versions, adds named-type tests, and adds the
`airtable_pat` setting + `.env-template` lines. Conflict resolved in
`.env-template` only (union of both sides; the pick's truncated
real-prefix Airtable PAT replaced with an empty placeholder).

**Why:** Branch-reconciliation step of the spruce-unlimbo design: these
two commits were the only content in `jm/spruce-new` not already in
`td/orig-pred-set` (which contains `jm/spruce` as an ancestor). After
this lands, `jm/spruce` and `jm/spruce-new` are fully gleaned and can be
deleted.

## 2026-06-10 — docstring for actors/scada.py (`a5451f43`, cherry-pick of `62bc7218`)

**What:** Replaces scada.py's one-line module docstring with one
explaining that Scada is the prime actor in a gwproactor app: child
actors load from the hardware layout + actor registry, so layout
`ActorClass` values must resolve through `gw_spaceheat/actors/__init__.py`
exports or the proactor cannot instantiate them.

**Why:** First of the two `jm/spruce-new` glean cherry-picks onto
`jm/spruce-unlimbo` (see entry above). The docstring captures the
layout→registry coupling that bit during spruce bring-up.

## 2026-06-10 — OFI comment (`8a0e1689`)

**What:** Add an OFI comment in `gw_spaceheat/actors/sieg_loop.py`
`moving_to_hp_off_valve_position` pointing at [OPS-400](https://linear.app/gridworks/issue/OPS-400)
`sieg-semantic-harmonization`. No behavior change.

**Why:** Flags in-code that, after `e6ba4f51`, control state `HpOff` no longer
uniquely determines valve posture (it branches on static `settings.system_mode`
with no disambiguating telemetry), and that default-when-off is per-heat-pump
(Maple Mitsubishi vs Beech LG) and not yet parameterized — so the next reader
sees the seam and the tracking issue without spelunking the changelog.

## 2026-06-10 — Open sieg valve in Standby (`e6ba4f51`, PR #570)

**What:** In `gw_spaceheat/actors/sieg_loop.py`, the transition into
`SiegControlState.HpOff` no longer hard-codes `moving_to_full_keep` (loop
CLOSED). It now routes through a new `moving_to_hp_off_valve_position(event)`
that branches on `self.settings.system_mode`: `Standby` → `moving_to_full_send`
(valve OPEN); anything else → `moving_to_full_keep` (CLOSED — heating-season
behavior unchanged). Authored + merged by Thomas.

**Why:** The simple sieg code keeps the loop closed whenever the heat pump is
off — correct for the heating season, wrong for summer/Standby (especially when
the valve is otherwise not moving). Maple sat in Standby with the loop closed
post-incident; the first action is putting the loop in full send. SiegLoop
learns posture from the **static startup config** `settings.system_mode` (env
`SCADA_SYSTEM_MODE`), so the new posture takes effect on the restart that
switches a SCADA to Standby (which also rebuilds the LocalControl tree). Design
`sieg-summer-posture`, [OPS-395](https://linear.app/gridworks/issue/OPS-395). Known OFI (`sieg-semantic-harmonization`,
[OPS-400](https://linear.app/gridworks/issue/OPS-400)): control state `HpOff` no longer uniquely determines valve posture and
telemetry can't disambiguate (valve-state `SingleMachineState` still TODO); and
default-when-off is per-heat-pump (Maple Mitsubishi vs Beech LG), not yet
parameterized.

## 2026-06-09 — ltn sends correct scada wrapped (`981f0939`)

**What:** Replace the five `Message(..., Dst="broadcast", ...)` publishes in
`gw_spaceheat/actors/ltn/ltn.py` with real proactor-peer addressing: `Bid` → the
MarketMaker (`Dst="mm"`); `FloNextHourPlans`, `Glitch`, and both
`FloParamsHouse0` sends → the scada (`Dst=self.scada.name`, i.e. `"s"`). Each
site carries a HACK comment to revert to a real `rjb` broadcast once the LTN is a
gwbase actor (it leaves the scada lexicon).

**Why:** `Dst="broadcast"` is a magic string the proactor turns into a wire
routing key with no valid GridWorks envelope, so a gwbase consumer
(JournalKeeper) drops it at parse — silent data loss (prod saw `broadcast.glitch`
/ `broadcast.flo-next-hour-plans`). Addressing a real peer makes a valid
`gw.<src>.to.<peer>.<type>` key that gwbase parses (tolerant short-form parse,
gridworks-base design `must-accept-current-ltn-messages`). `"mm"` is deliberately
the gwbase `RoutingClass.MarketMaker` token, so the key already matches the
new/future rabbit structure. Design `ltn-sends-gw-wrapped`, [OPS-387](https://linear.app/gridworks/issue/OPS-387); depends on
the gridworks-base parser change publishing.

## 2026-05-14 — Add back a much-pruned docs folder (`c05a7625`, merged `6734aa0f` / PR #562)

**What:** Restores a `docs/` folder to the scada repo with three focused,
hand-pruned documents — `docs/editor-setup.md` (109 lines),
`docs/provisioning.md` (257 lines), and `docs/tls.md` (123 lines). No code
changes; docs only. Authored 2026-05-07, merged to `dev` on 2026-05-14.

**Why:** The repo's earlier `docs/` had been removed; this brings back a
deliberately slimmed-down subset covering the three things a human setting
up scada actually needs — editor setup, device provisioning, and TLS — as
repo-standalone docs (a repo's own docs stand alone for a human and don't
reference the wiki). Curated-minimum rather than the full former tree.
