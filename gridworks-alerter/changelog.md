# gridworks-alerter changelog

One entry per commit in `thegridelectric/gridworks-alerter`,
`thegridelectric/gridworks-alerts` and `thegridelectric/gridworks-alert-manager`
(git = the what, this = the why).

## 2026-12-07 — gwalert ignores spruce (pending commit, jm/ignore-spruce, gridworks-alerts)
<!-- pending commit -->

**Why:** spruce is not to page Opsgenie for now. The alerter's silence is
the box's silences file, which took `hw1.isone.me.versant.keene.spruce.ta`
beside elm on 2026-12-07 at 20:00 ET and re-read it within the tick
(`gw.hack.alert.silences: 2 house(s) silenced`). gwalert has no silence
file: its ignore list is the constant in `AlertGenerator.__init__`, and
an ignored house is dropped at ingest so none of its detectors run.
Spruce joins moss and orange there. The `TODO` to move the list to the
`.env` stands; this change does not take it up.

## 2026-12-07 — gwalert drops its zone-below-setpoint detector (`7c25535`, gridworks-alerts, OPS-602)

`check_zone_below_setpoint`, its per-house temperature-role table and its
tests go. The scada's cold watch is the detector for a cold critical
zone: `critical-zone-cold` is a Critical glitch, judged against a
setpoint the scada keeps itself, and at a `Learned` zone only while the
thermostat is calling. gwalert read the setpoint channel's latest sample
as current, which at a learned zone is the value the scada withdrew when
it suspected the thermostat was moved. The two pages of the night of
2026-12-06 were that: spruce zone2 paged on a 73 F setpoint the renters
had turned down (the scada went to SuspectZoneAboveSetpoint at 22:36 ET
and stopped emitting), and elm paged a true cold zone the scada had
already paged twice (`critical-zone-cold` 23:06, `still-cold-in-backup`
00:08). The detector-port's zone-below-setpoint spoke is therefore not a
port: the critical-glitch spoke relays the scada's word.

## 2026-12-03 — HpRunningOnpeak reads the tariff's holidays; the alerter reads the two latest layout.lite versions (`33b759e`, gridworks-alerter, OPS-602 and OPS-729)

`HpRunningOnpeak` is the port of gwalert's on-peak detector, the one that
paged on Thanksgiving 2026. It reads the heat pump's power channels named
in the house's layout (`hp-odu-pwr`, `hp-idu-pwr`; a monobloc names the
outdoor unit alone) and the `OnPeak` windows of the tariff the layout
states, through `tou_schedule.py`, the alerter's mirror of the scada's
reader: a holiday takes the windows of `HolidayReadAs` after the
observance shift, so a weekday holiday has no on-peak and never fires.
The alert raises when the latest reading inside a window, past the
two-minute grace at its start, is at or above `hp_on_kw`, and resolves
when the reading drops below or the window ends. A house whose layout is
014, or names no heat pump power channel, is left alone. One reader
difference from the scada's `tou_schedule.py`: the holiday set spans the
years on either side of the day, since the observance shift can move a
Saturday New Year's Day onto the Friday before.

`layout.lite` is pinned at 014 and 015 instead of the bare latest
published version, so the alerter reads every house while a rollout moves
through the scadas; the store and the actor keep a 014 layout by its own
class. The snapshot regenerates at sema `53cc1c3`.

## 2026-12-03 — gwalert drops its on-peak detector (`eeddfe2`, gridworks-alerts, OPS-602)

`check_hp_on_during_onpeak` and its fixed weekday hour list go: the kind
is on the alerter, read from the tariff.

## 2026-11-26 — gwalert does not run the hp_onpeak check (`8afe035`, gridworks-alerts)

The legacy detector's loop skips `check_hp_on_during_onpeak`; the
method stays for the port to read. Why: the check knows on-peak as a
fixed weekday list, so it paged on Thanksgiving, a tariff holiday with
no on-peak, and would have paged on the next holiday too. The alerter
takes the kind over with the tariff's holidays stated in the layout
(`gw.tou.tariff` 001), the detector-port design's active spoke
(OPS-602).

## 2026-11-25 — The alerter decodes the layout.lite the fleet sends (`715ccc0`, PR #16, gridworks-alerter)

The seed names `layout.lite` bare, so a regen takes the latest published
version, 014 today; 011 and 012 leave the snapshot and the listener and
store handle the one version. Why: the fleet has sent 013 since
2026-10-22 and 014 since 2026-11-15, and the alerter dropped each one
with `Unsupported version`, 856 error lines on the box by 2026-11-25.
The whole fleet moves to a new layout version within a day, so one
version is enough, and a bare target makes the next move a regen with no
seed or code edit. No page was missed, because an arrival counts before
the decode and nothing reads the stored layout yet; the reboot-loop and
heat pump kinds will read it.

## 2026-11-25 — CI runs the sema snapshot staging check (`e141762`, merged `eb0e466`, PR #15, gridworks-alerter)

`ci.sh` and the workflow's lint job run the snapshot's
`check_staging.py` against the committed seed with `--deploy-branch
main`. Why: the snapshot shipped the check but nothing ran it, so a
staging word reaching the closure, or a seed edited without a regen,
would have passed CI on main. The seed has no `staging:` block; with
none, no staging word is allowed.

## 2026-11-25 — The alerter relays the scada's Critical glitches; gwbase 0.7.3, logs in local time (`5b2ef4b`, gridworks-alerter)

`CriticalGlitch` is live on the alerter: a Critical `glitch` from a
tracked scada raises with the glitch's summary and node, a Warning does
not, a repeat inside `critical_glitch_hold_s` (7200 s) extends, the hold
resolves, a different summary supersedes. The `glitch` word joins the
seed. gwbase moves to 0.7.3 and the template gains `GWALERTER_LOG_TZ`
(America/New_York on the box), so the alerter's log reads in the fleet's
time like the other services. Why: the Critical pages were gwalert's
only remaining useful path, and the port is the detector-port design's
next spoke; the UTC log cost a misread of this morning's incident.

## 2026-11-25 — drop glitch and dist pump/store pump checks (`06ba09c`, gridworks-alerts)

`check_for_glitches` moves to the alerter as `CriticalGlitch`.
`check_dist_pump` and `check_store_pump` go with their thresholds and
the pump channels: they keyed relays by the trailing digit of the old
channel names (`relay9`, `relay5`) and have skipped every pass since the
layout words renamed them, and the scada's own pump doctors now judge
flow against pump power and glitch the meter or page. The unused
`Glitch` type goes with them.

## 2026-10-20 — The tap reads Opsgenie's listing every tap_listing_s (`3b7968b`, merged `356abb7`, PR #13)

`tap_listing_s` (default 300 s) sets how often the tap reads the listing
of what Opsgenie holds open from this alerter; the first pass reads it,
the passes between read the store alone and the told set stands as
creates and closes left it. The store read stays at `tap_reconcile_s`,
so a page still waits at most ten seconds. Spec: tap axiom 4a is now the
cadence, clause 4a a transition on it, Settings and Bindings follow.
Why: the listing was read every pass, 8,640 times a day, and on
2026-10-20 Opsgenie rate-limited about one in eight of them (1,025
refusals) while the houses were silent after the Millinocket power cut.
The listing is for what a pass cannot see (a tap restart, a failed
close, a close made by hand), none of which needs a ten-second answer.

## 2026-10-20 — gwalert drops its no-data check (`38ad620`, merged `f717956`, gridworks-alerts PR #12)

The legacy detector's `check_no_data`, its freshness query and the
fields they shared are gone, with the test and the docs section. Why:
the alerter's no-data rule has paged on silence since 2026-10-19, so on
2026-10-20 each silent house was paged twice, and gwalert never closed
its own pages, leaving four open. The box README's watch cue follows
the log lines that remain.

## 2026-10-19 — Three silence kinds, the tap headline names the kind (`6ad12e3`, merged `890d802`, PR #12)

One squashed commit, three clusters.

**The kinds.** The no-data rule raises `ScadaSilent`, `LtnSilent` or
`NoData` by which of the house's two parties is speaking, on `gw.alert`
001; an open alert whose cause moves is rewritten under its `AlertId`
with the new kind, and the store's kind column follows. The tap headline
is `[house] [Kind] summary`. Opsgenie's listing is read through a model
of its own shape and constructed as `gw.opsgenie.alert`. The README's
kinds entry is the three kinds. Why: the cause was written into the
Summary as prose and parsed back off its opening words to see whether
it had moved. The cause is enum-shaped, so it is now the kind, which the
tap can show and a manager can filter on. The listing had hand-built a
sema-shaped dict with typed `TypeName` and `Version` literals; the
generated class is the typed constructor.

**The resolve from the store.** One definition of heard, in one method
on the detector thread. A house's last-heard is the arrival of its
latest report, as a query over the readings; the layout is out of that
query. On each tick the rule first resolves any open silence alert
whose house has a report arrived since the raise, with `ResolvedMs`
that arrival and the report's readings regrouped from the store as
evidence, then raises and rewrites as before. The actor's dispatch no
longer calls into the rule; `on_arrival` and `clear_on_arrival` are
gone, and the rule tests that drove them are tick tests. The store
gains `report_readings`, the readings that arrived from a scada at one
instant. Resolve latency is at most one tick. Why: the raise side and
the resolve side had two definitions of heard. The raise read the
store, where a layout counted; the resolve ran in dispatch on a report
or a layout. A scada rebooting with no LTN got a fresh threshold from
its layout and a resolve from it, then re-raised. One definition,
readings only, ends that, and takes the rule off the dispatch path so
it reads one place. The layout is kept for meaning (units, relay roles,
critical zones); the fleet is moving from `layout.lite` to the sema
layout words, so nothing new depends on it.

**The docstrings.** The docstrings of the rule, the actor, the tap, the
store and the prober, and the module docstrings of each, rewritten to
the documentation convention: one or two sentences on what the caller
gets, the precondition and the failure, in present tense. Rationale a
reader cannot see from the code moves to a comment on the line it
explains (the entity of an Opsgenie create, the tracked statuses, the
probe's own principal). The store's `HouseRecord` names the sema
liveness word that retires it. The seed request's header is the one
paragraph a reader needs, and the regen script names the sema template
it instances. Why: the docstrings narrated the code, listed callers and
consumers, named setting keys and literal values, and in the prober's
case declared what the tap does. All of that goes stale silently; the
contract does not.

## 2026-10-18 — the tap reads back what Opsgenie holds open (`babb87d`, merged `f894b1b`, PR #11)

**What:** each reconcile pass opens with a listing of the alerts
Opsgenie holds open from this alerter (`GET /v2/alerts`, query
`status:open AND source:"<alias>"`, paged by 100), each item read as
`gw.opsgenie.alert`; the listed aliases are the told set. A listed alias
the store neither holds open nor has resolved is closed with a fixed
note; an alias the store holds open and unsilenced that the listing no
longer has is created again. When the listing cannot be read the told
set stands as creates and closes left it, empty at boot. The told set
becomes a set of aliases; `Tap.close` takes the close word. Five tap
tests added, the recording Opsgenie now holds and lists what it was
told. README paragraph on the tap rewritten.

**Why:** the seed named `gw.opsgenie.alert` and nothing spoke it; the
word was made for this read-back when the Opsgenie words were created.
Reading Opsgenie makes the reconcile real in both directions: a tap
restart no longer re-creates every open alert on the strength of
Opsgenie's alias dedup, a failed close heals on the next pass, and a
close made by hand while the condition holds is undone, which is what
"the alerter owns open and closed" means. Written against a Draft Pass 0
executor on Jessica's say-so (the implementation gate asks for
Accepted Pass 1); the executor's tap concern was updated first.

## 2026-10-17 — various cleanups (`949e416`, merged `f894b1b`, PR #11)

Branch `jm/simplify`.

**What:** `cli.py` opens the store through one `open_store(settings)`
and configures logging once; the actor's `read_silences` / `load_silences`
pair becomes one `load_silences` returning the file's state (loaded,
missing, unreadable), logged once per change; the two hand-built
`Resolved` `Alert(...)` records in `no_data.py` and `prober.py` share
one `resolved_of(firing, ...)` in `records.py`; `Store.latest_reading`,
`HouseRecord.layout_received_ms` and the tap's `clock` /
`last_reconcile` / `reconcile_due` go (nothing read them; the loop
already waited on its stop event). Tests follow. `README.md` is
rewritten: it opens with the alerter's summary as a person reads it,
describes the two kinds, the store, the listener, silences and the tap
as they are, and no longer names the legacy alerter, lists kinds not
raised, restates the alert word's fields, or says the MQTT probe accepts
any CONNACK (it requires an accepted one).

**Why:** the alerter changes hands; the review before the handover found
no bug but found the code doing more than the spec asks in these four
places. No behaviour changes: a missing file still silences nothing, an
unreadable file still leaves the last list standing, each state change is
still logged once.

## 2026-10-15 — shorter better summaries for no data alerts (`380f754`)

Branch `jm/short-summaries`. Every alert Summary and tap text is rewritten
to one short clause with the duration in minutes and the GNode alias last,
in parens: `scada silent for 10.1 minutes (…beech.ta)`; `ltn silent for
10.1 minutes; scada does not send up reports with no ltn (…)`; `no
reports for 10.1 minutes, scada and ltn both speaking (…)`; `data again
after 23.4 minutes (…)`; the broker door lines carry the down time and
probe count; the tap's headline prefix is the capitalized short name
(`[Beech]`) and its silenced close note is `Silenced after N minutes (…)`.
A scada that is silent reads the same whether or not the LTN is also
silent, so the open alert no longer re-fires when the LTN follows the
scada into silence; the cause comparison is on the clause, not the
Summary string.

**Why:** the first live pages (beech, 2026-10-15) read as a sentence of
timestamps and the LTN's state, which a reader does not need when the
scada is the one that stopped. A page is read on a phone; the duration
and the house are what a person acts on, and the alias at the end is
what they search by. The LTN line teaches the one fact a reader cannot
be presumed to know: a scada sends up no reports without its LTN.

## 2026-10-15 — The houses the tap does not page: gw.hack.alert.silences from one file, stored, applied in the tap, broadcast (`5a4b64c`)

Branch `jm/alert-silences`, OPS-598. The seed vendors
`gw.hack.alert.silences` 000; the store gains a `silences` table that is
replaced wholesale from each snapshot; the actor reads the one file
named by the sema file convention in its config folder at boot and on
the detector tick and broadcasts the list on its mic exchange at boot and
on change; the tap's reconcile skips open alerts about a listed house.
Settings gain the required `silences_path`; a missing file silences
nothing and a file that does not decode leaves the last list standing.
Tests first for each (store, tap, actor); the resume test now expects
the startup snapshot. The regen also takes sema's in-place sample
corrections to `layout.lite` and `ha1.params` into the vendored
snapshot.

**Why:** elm is weeks into a heat pump install and the tap would page
it first. Detectors and the alert record are untouched, so the journal
and the alerts page still see elm's NoData; only the page is withheld,
and a house dropped from the file pages on the next pass.

## 2026-10-15 — layout.lite 011 is stored at its sent version (`8af47ad`)

Branch `jm/layout-lite-011`. The actor's layout branch matches
`LayoutLite011` as well as `LayoutLite`, and the store's `record_layout`
takes either; a new test sends the 011 sample and expects a stored row and
a tracked house, and failed against the old actor before the change.

**Why:** the seed vendors both published layout.lite versions on purpose,
and the codec decoded 011 cleanly, but the dispatch matched the 012 class
only, so every layout from the fleet on `main` (beech, fir, maple, oak;
spruce on `actual-spruce` sends 012) fell to the catch-all and was logged
"Tracked type layout.lite decoded as LayoutLite011; not stored", a few
times a day since 2026-10-09. The projection had no layout rows for those
four houses. The same omission the report.event branch avoids by listing
every vendored version. The store keeps the row at version 011; the codec
upgrades it to 012 on read.

## 2026-10-15 — the forest arrives bare: gwbase 0.6.0 unwraps, the actor decodes the body (`c751fc9`)

Branch `jm/forest-bare-broadcast`. `gridworks-base>=0.6.0`;
`process_message` takes the new `header` parameter and decodes `body`
straight through the codec, with no `unwrap_bytes` of its own. The forest
test sends `g.node.forest` as a bare `rjb` broadcast, the way the registry
publishes it, and failed against the old actor before the change.

**Why:** the actor unwrapped every tracked type as a `gw` envelope, which
the scadas' report.event and layout.lite are and the registry's
g.node.forest is not, so every live forest broadcast was dropped
("Expected TypeName 'gw', got 'g.node.forest'", alerts box log 2026-10-14
22:02Z) and the forest projection only refreshed at boot. gwbase 0.6.0
opens the envelope in `dispatch_message` (OPS-596), so the actor sees the
bare sema body in every routing category and the branch it forgot no
longer exists.

## 2026-10-10 — the MQTT probe requires an accepted CONNACK (`d831851`)

`mqtt_connack` reads the CONNACK's return code and fails the probe on
anything but 0. Tests: a one-shot listener answering accepted passes,
answering refused (codes 2 and 5) fails.

**Why:** the check was "any CONNACK means the door is open", and with
the gate on the broker answered the prober with a refusal every minute
for a day and a half while the check passed. A door that refuses
everyone, FIS down or the gate broken, is the outage that locks the
whole fleet out, and the old check would have called it open. Now that
the prober holds a lease on the MQTT door an accepted CONNACK is
reachable, and it is the condition the scadas need. The witness that
verified the prober (`experiments/2026-10-07-alerter-broker-down/`) ran
against the dev broker, which has no gate; a pass condition weaker than
what the fleet needs went through because nothing in the run could
refuse it.

## 2026-10-10 — MQTT probe needs to send a UUID instance id (`c158d95`)

`mqtt_connack` takes the client id, and `doors()` gives both doors the
one instance id the process mints: the AMQPS claims carry it and the
MQTT CONNECT presents it. The fixed `gwalerter-probe` client id goes.

**Why:** the gate reads an MQTT client id as the instance id and
refuses one that is not a uuid4 as malformed, so every probe since the
box went up logged a FIS deny and a broker "access refused" a minute.
The probe counted the refused CONNACK as an open door, so no false
alarm, only noise that hid real refusals. One uuid4 on both doors is
the only shape that neither trips the malformed check nor supersedes
the prober's own AMQPS lease.

## 2026-10-10 — sanity check for the prober (`cc10999`)

The prober reads the store's latest arrival from any alias each tick
(`Store.latest_arrival`); while anything arrived inside the last
`heard_period_s`, a failing door is logged but not counted, nothing is
raised, and an open `BrokerUnreachable` resolves with a summary naming
the fault as the prober's own. Failures count only while the fleet is
unheard. Test first: `test_fleet_data_arriving_outranks_a_failing_probe`.

**Why:** on 2026-10-09 the hw1 broker began refusing the prober's own
AMQPS login at 17:53Z (ACCESS_REFUSED on the GRIDWORKS mechanism) while
the actor's login on the same door, and every house's data through it,
kept working. The prober raised `BrokerUnreachable` on 5671 at 17:55:59Z
and the NoData rule's hold on it blinded the alerter for the rest of
the day: beech and spruce were each down thirty minutes from 19:25Z and
the alerter raised nothing, while gwalert paged both. A door refusing
the prober with the fleet's data flowing is the prober's fault, never
the fleet's, and the data is the evidence.

## 2026-10-09 — the NoData summary names the cause from the envelope arrivals (`40f62cd`)

A new `arrivals` table (migration `0002`) holds the latest arrival from
each alias under the fleet roots, any message type, written by the actor
off the routing envelope for every message, body undecoded and type
unread. The NoData rule reads two of them for the house, its scada and
its LTN, each "speaking" when heard inside `heard_period_s` (60) times
the Nyquist factor 2.1 (`NYQUIST`, the scada's own constant), and
appends one of four clauses to the summary, from "scada and ltn both
silent" to "scada and ltn both speaking; reports not arriving". The
clause is re-read every tick; when it moves, the open alert's `Firing`
record is rewritten in the store (`Store.update_alert`) and broadcast
again under its `AlertId`. Resolve is unchanged.

**Why:** the shadow week's spruce finding raised the question of what
NoData means. A report is an Event the scada publishes only while its
link to the LTN is active, so a stopped report covers the LTN being
down as much as the scada, and nothing else may count as an arrival for
the rule. What the other signals can do is say which side stopped: a
listener on the hw1 ear exchange (beech, 2026-10-09 17:54 to 17:59Z)
showed snapshots every 30 s, LTN pings every 60 s with the scada's ack
of each, and the report every 5 min, none of it journaled but the
report. The count is per alias and not per type, with one window: the
scada's snapshot cadence is configurable and the scada-LTN exchange will
change, so the alerter assumes only that each party is heard at least
once a minute, and sizes silence as that period times Nyquist, the way
the scada sizes its monitored-name timeouts. Not the silence threshold,
because a scada dead for nine minutes still has an arrival inside
600 s. Tests
first: the four rows, a party outside the window, the summary following
the cause, and the actor counting an untracked type's envelope.

## 2026-10-09 — a report counts at its sent version; the seed pins `report.event` 002 through 004 (`42b4681`)

The actor decodes each tracked message with auto-upgrade off and accepts
`ReportEvent`, `ReportEvent003` and `ReportEvent002` alike; the store's
`record_report` takes the union. The seed names `report.event` versions
002, 003 and 004 (the versions the fleet sends) instead of every version,
so the snapshot drops 000 and its `report` 001 dependency.

**Why:** the shadow week's first finding (2026-10-09): the alerter never
saw spruce. Production spruce sends `report.event` 003 with the envelope
MessageId differing from Report.Id, legal in 003 (no identity axiom) and
journaled as such; the codec's default upgrade rewrote it to 004 and
failed 004's reinstated ReportIdentityPropagation axiom, so every spruce
report was dropped and a House NoData stood open from the first boot. The
other five houses send 002 with equal ids. An arrival is an arrival at
its sent version. Test first: `test_report_counts_at_its_sent_version`
(a 003 report whose ids differ reaches the store and sets last-heard).

## 2026-10-09 — Track gwbase 0.5.15: user_id on every publish (`6c0e9df`)

gwbase 0.5.15 stamps `user_id` on every publish with the connection identity, so the broker's validated-user-id check verifies this service's publishes instead of skipping them (OPS-579); the floor and the lock move together so the deployed box installs it.

## 2026-10-08 — the MQTT door verifies against the probe's CA (`47f9826`)

`mqtt_ssl_context` builds the MQTT door's TLS context from the
`probe_amqp.tls` block (the GridWorks CA as trust root, the probe cert
presented) and `mqtt_connack` takes that context; without a tls block the
system store stands, as before.

**Why:** the first live run of `alerter-probe` on the alerts box (2026-10-09
01:33 UTC) counted 8883 unreachable three times, `CERTIFICATE_VERIFY_FAILED:
self-signed certificate in certificate chain`, and fired a BrokerUnreachable
into the store at 01:35:29: the broker's cert chains to the GridWorks CA,
which the system trust store does not hold, and the door had no way to be
told. The AMQP door already used the block. The tap was off, so nothing
paged; the alert resolves on the door's first success. Test first:
`test_mqtt_door_trusts_the_probe_ca` (a throwaway CA from openssl).

## 2026-10-08 — the prober connects on its own cert and claims; `probe_amqp` is a broker-client block (`7b8b5c7`)

The prober's AMQP door was a URL with a password user of its own. On the
gated broker that user would be a standing password login whose queue
and publish rights, if leaked, can drive the broker into a memory alarm
that blocks every fleet publisher. The prober now connects the way every
gwbase actor does: `GWALERTER_PROBE_AMQP__URL` plus an optional
`GWALERTER_PROBE_AMQP__TLS__*` block (a `RabbitBrokerClient`), and with
the block it presents the cert and the GRIDWORKS mechanism carrying
`fis.connect.claims` as `<alias>.probe`, its own Service principal so its
lease never contends with the alerter's; one instance id for the
process's life, so each probe is an idempotent reconnect. Without the
block (the dev broker) the URL's credentials stand. Tests: the claims
are the prober's own on the probe URL's run; a tls block with no claims
raises rather than falling back to a password.

## 2026-10-07 — gridworks-infra: update to alerts instance (`2905106`)

The alerts box instance-README and `platform-inventory.md` record that
`alert-manager.service` is stopped on purpose: it paged unreliably, so
pages go out through Opsgenie only (sent by gwalert), no Telegram
messages are sent, and `/health` and `/alerts-history` answer 502
through the Caddy façade, so the web Alerts page shows no history. Why
in the box record: the next person on the box must not "fix" a stopped
unit by starting it. The proposal for what replaces the manager is
OPS-547.

## 2026-10-07 — The broker alerter, squashed again: the prober, the store-only tap, the re-floor on resume (`7e8c646`)

`jm/gw-alert` squashed a second time to one commit, so the branch still
merges to `main` as one unit: the three entries below (`42a4802`, the
prober, and the store-only tap) are its content, each with its why.

## 2026-10-07 — The tap pages from the store alone; the actor re-floors NoData when it resumes hearing (folded into `7e8c646`)

The broker-down witness (`experiments/2026-10-07-alerter-broker-down/`)
failed on two counts around a prober that passed: the tap, a consumer
of the mic exchange, died at connect for the whole outage and paged
`BrokerUnreachable` four minutes late, and the detector thread skipped
every tick while the actor was not consuming, so NoData never re-floored
and fired a false page five seconds after the reconnect. The tap loses
its broker consumer, queue, binding and decode path and becomes a
poller of the store (`Tap.run` is reconcile then wait; `tap_reconcile_s`
default 300 → 10, the longest a page now waits). The actor floors the
NoData rule's last-heard at each `local_rabbit_startup`, which gwbase
calls on every (re)connect. Why these and not the design's first fixes
(connect-retry around the consumer, a `hearing` argument on the rule):
the store already held every record the consumer heard, so the consumer
was a fast path over the real path, and the skip while deaf is right on
its own; only the re-floor was missing. Tests first: a tap with no
broker reachable creates a store-held alert (`test_tap.py`), and an
actor that resumes consuming past the threshold raises nothing until a
full threshold later (`test_no_data.py`); `broker_up` moves to conftest.
Template, README and CLI prose follow. The broker-down witness re-run on
this commit is PASS on all four steps (`evidence/2026-10-07-pass/`).

## 2026-10-07 — The prober: BrokerUnreachable from outside the broker path, NoData holds while it is open (folded into `7e8c646`)

`gwalerter probe`, the third process (`alerter-probe.service`): every
minute it checks the broker's two doors as a client, an AMQPS round
trip and an MQTT connect on the scadas' listener, and a door that fails
three probes running raises a `gw.alert` (PlatformService,
BrokerUnreachable, Subject the door) into the store; the first success
resolves it. It has no Opsgenie client: the tap's reconcile pass pages
what the store holds, with no broker involved. The NoData rule raises
nothing while a BrokerUnreachable alert is open and re-floors last-heard
when it resolves. Settings `probe_*` (URL, MQTT host/port/TLS,
interval, failures to raise), the unit, the aliases, `template.env`.
README gains "What it alerts on" (the two live conditions and the kinds
the vocabulary already holds for the detectors still in gwalert) and
corrects tracked houses to Active and Pending. Why: the alerter is a
broker consumer, so a broker outage is silent to it and would otherwise
surface as one NoData page per house; the design's prober closes that
gap, and the store route gives it the same record shape and pager as
every other alert. Folded into the PR before the squash.

## 2026-10-07 — The broker alerter: gw.alert on a detector thread, the store, and the Opsgenie tap (OPS-545, folded into `7e8c646`)

One commit on `jm/gw-alert` squashing the seven that followed `5c8afb2`
(2026-09-28 to 2026-10-07), so the branch merges to `main` as one unit
and the box clones one SHA. The seven, oldest first, each with its why:

**The alerter speaks one gw.alert word** (was `d29d9a6`).
Sema `dev` reshaped the alert vocabulary (`3de1363`): the two house
type words are gone and one `gw.alert` carries both transitions with
`State` Firing/Resolved, a `Category` that selects the `Kind` enum, and
the full GNode alias as identity. The seed takes `gw.alert` in place of
the house words, and `scripts/regen_sema_snapshot.sh` passes its
arguments through to `sema snapshot prepare`, so a dev round builds with
`--allow-staged`. The snapshot is regenerated that way from sema
`3b4260d` (the gw.alert axiom template fix) and is marked dev-only until
the five words promote. The `alerts` table gains `category` and
`subject`, takes a nullable `about_g_node_alias`, renames the cleared
columns to `resolved_ms` / `resolved_payload`, and indexes the open
alert by all of them; the initial migration is edited in place, since no
box holds this store yet. The store's open, raise and clear take and
return `Alert`, and refuse a record in the wrong `State`. NoData raises a
`Firing` record and resolves it with a `Resolved` record carrying the
same `AlertId` and `RaisedMs`. The actor broadcasts each record on
`AboutGNodeAlias`, else on `Src`, so a record with no house keys on the
alerter's own alias. The tests move to the one word and add a
Firing/Resolved codec round trip that trips axioms 1 and 3.

**Move to gwbase 0.5.14** (was `f4d6893`).
Picks up the gwbase release that stops logging the broker password:
`ActorBase.connect_consumer` logged the full AMQP URL at every connect,
so this service wrote its broker credential into its file log and
journald. Floor raised and lock refreshed; nothing else moved.

**The tap: gw.alert into Alertmanager** (was `bee0564`).
`gwalerter tap`, a second subcommand and systemd unit
(`alerter-tap.service`): a plain consumer with its own durable queue on
`alertsmic_tx`, bound by the `gw-alert` type segment, that decodes each
record through the snapshot, maps it onto Alertmanager's v2 intake
(labels `alertname`=Kind, `category`, `subject`, `src`, `alert_id`;
annotations `summary`, `house`, `about`; `endsAt` from `ResolvedMs`) and
posts on loopback, retrying a refused connection three times then
dropping with a log line. Alertmanager forgets a firing alert not
re-posted within `resolve_timeout` and the alerter says each transition
once, so the tap re-posts its open set every `tap_resend_s` (300) and
seeds that set from the alerter's store at boot (`Store.open_alerts`),
which is what makes a tap restart neither re-page nor forget. Witnessed
PASS on the laptop, `experiments/archive/2026-09-30-alerter-to-alertmanager/`.

**Snapshot from the published alert words** (was `f0064a6`).
The vendored snapshot regenerated from sema `632b58e`, where `gw.alert`
000 and its four enums are published, without `--allow-staged`: the
first published-only build of the alerter, so `indexes/staging.yaml`
and the README's dev-only warning are gone and the box can run it. No
generated class changed; only the registry copy, the expanded seed and
the README moved.

**The tap pages through Opsgenie** (was `409637f`).
The tap posts to Opsgenie's Alert API instead of Alertmanager's intake:
a `Firing` record creates an alert aliased by its `AlertId` (Opsgenie's
dedup key), the `Resolved` record closes that alias with its summary as
the note, and a reconcile pass against the store replaces the re-post
cadence (Opsgenie has no `resolve_timeout`, but a post can fail and a
record can be missed). `Store.resolved_record` reads the stored
`Resolved` payload for that close. The Alertmanager mapping, client and
settings are gone with the Alertmanager proposal handed off; the tap
settings are the API key, the team and the host, key and team required.
Why: the design pages through Opsgenie, which the fleet is already on
call for, and a notifier the alerter does not own is one fewer process
on the alerts box.

**The tap speaks the gw.opsgenie words** (was `3dde59b`).
The tap's outbound shapes are sema words: a `Firing` record maps onto
`gw.opsgenie.alert.create` and a `Resolved` record onto
`gw.opsgenie.alert.close`, both constructed through the snapshot, and
the Opsgenie request body is written from the word at the post (the
named details into Opsgenie's flat string map under their lower-case
names). The two NamedTuples that stood in for the words are gone, and
the priority is the `gw.opsgenie.priority` enum. The snapshot carries
the three Opsgenie words with `gw.opsgenie.alert` (the alert as Opsgenie
lists it back, for the shadow-week comparison); they are staging, so
this snapshot is a dev-only build (`indexes/staging.yaml`) and the
words are promoted before the branch merges to `main`. Why: sema is
mandatory at every inter-app boundary, and the tap's boundary with
Opsgenie is one.

**Published-only snapshot with the gw.opsgenie words** (was `4b90170`).
The snapshot is regenerated from sema `8a91cc0`, where the five
Opsgenie words are published; the dev-only marker
(`indexes/staging.yaml`) is gone and the seed is back to its default.
Why: the box clones `main` and runs a published-only build, and this
is the snapshot it gets.

## 2026-10-06 — gridworks-alerts: Decode gw2.lc.top.state (OPS-392, `5a23fb7`)

A scada on `jm/spruce-unlimbo` reports its local control top state as
`gw2.lc.top.state` (Dormant, Normal, ScadaBlind, Standby, InBackup),
which the decoder did not know, so the top-state channel came through
as a bare integer. The `gw1.lc.top.state` list stays for scadas still
on `main`.

## 2026-09-28 — gridworks-alerts: Judge spruce's learned setpoints against the gw-temp sensor (`e252ea0`)

Spruce's zones have mechanical dials, so the scada learns each zone's
setpoint as the gw-temp reading at the end of a heat call. The cold-house
detector judged that setpoint against the floor sensor, which sits about
2 F under gw-temp there, and paged on a bedroom that was at setpoint the
first time the learned setpoint appeared in the journal (19:48 ET). The
detector now picks the temperature it judges by house:
`SETPOINT_TEMPERATURE_ROLES_BY_HOUSE` puts gw-temp first for spruce; every
other house keeps air then floor. Hard-coded per house because the layout
vocabulary does not yet carry a zone's setpoint source; the note in the
broker-alerter design records what retires it. Two tests replay the
spruce readings, one as spruce (no alert) and one as maple (alert).
Deployed to the alerts box the same evening.

## 2026-09-16 — gridworks-alerts: improve logging (`e3e9b47`)

The `[ALERT]` line printed the message without the house, and each
alert printed it twice (once in `send_alert`, once in
`send_opsgenie_alert`), which read as two firings when reconstructing
the 2026-09-15 spruce outage from the journal. One line now:
`[ALERT] spruce: No data coming in since 10.7 minutes`, and the
Opsgenie acceptance line names the alias it posted.

## 2026-09-15 — gridworks-alerter: Track Pending houses as well as Active (OPS-545, `5c8afb2`)

The store tracked only Active terminal assets, and every hw1 GNode in
the production registry is Pending: on the alerts box the alerter would
have tracked nothing. A house pages from the day it reports, before the
registry settles its position, so `TRACKED_STATUSES` is Pending and
Active; a Suspended house is out of service on purpose and stays quiet.
The forest test covers all three.

## 2026-09-15 — gridworks-alerter: Snapshot from the published alert words; the box surface (OPS-545, `6b0ef69`)

The three alert words are published (sema `74393a7`), so the regen
script drops `--allow-staged` and the seed states that the alerter takes
published words only: a prod service's snapshot must never carry a word
the hybrid broker cannot serve. The regenerated snapshot differs only in
the three status lines and the now-empty staging index, which goes.
With it, the deploy surface the gwbase box pattern asks for:
`service/bash_aliases` (spelling over systemctl and tail, matched by the
box's sudoers drop-in), `Type=simple` and `MemoryMax=512M` on the unit
as the alerts box runs its other units, and the console script
configuring the root logger to stdout so the boot lines (forest request,
tracked houses) reach journald; the actor's own log stays gwbase's
rotating file under the XDG state home.

## 2026-09-15 — gridworks-alerter: NoData rule on a detector thread, alert state in the store (OPS-545, `410d52e`)

The first detector. `no_data.py` holds the rule: a tracked house whose
last-heard (the store's query, floored at boot time) is older than
`GWALERTER_NO_DATA_SILENCE_S` and has no NoData alert open is raised
once; the first report or layout from its scada clears it with that
arrival as evidence. The store gains `open_alert`, `raise_alert`,
`clear_alert` and `alerts` over the existing `alerts` table, and every
transition is recorded before it is broadcast, so a restart neither
re-raises nor forgets. The actor runs the detectors on their own thread
every `GWALERTER_DETECTOR_TICK_S` once it is consuming and broadcasts
each word on its mic exchange with the house alias as the radio channel;
arrivals clear in dispatch. Tests drive the rule with a fixed clock
through a typed report builder in `conftest.py`; the real-broker witness
is `experiments/archive/2026-09-15-alerter-no-data/` (PASS, including the
restart with the alert open; experiments `58cf200`, which also puts the
alert words in that repo's snapshot).

## 2026-09-15 — gridworks-alerter: Orchestrator tier with the Alerter transport class (OPS-545, `d5b8387`)

`AlerterActor` moves from a bare ear tap to the Orchestrator tier with
`TransportClass.Alerter` (gridworks-base 0.5.13), so it can broadcast
its alert words on its own `alertsmic_tx` exchange, which fans into the
ear exchange for the manager and JournalKeeper; a bare tap can send only
wrapped messages, which need a destination class. It still taps the ear
exchange with `#` for readings, layouts and forests, now bound
explicitly beside the class binding the tier makes. The tier's control
plane needs `GWALERTER_SUPER_ALIAS` and `GWALERTER_TIME_COORDINATOR_ALIAS`,
no defaults. The gwbase pin rises to 0.5.13.

## 2026-09-15 — gridworks-alerter: Store on SQLAlchemy and alembic; registry projection and fleet roots (OPS-545, `2a1d706`)

The scaffold's bare `sqlite3` store becomes SQLAlchemy models with the
schema applied by an alembic chain when the store opens, so every schema
change is a tracked migration and the tests build the database through
the real chain, never `create_all`. One table per sema word the alerter
keeps: `g_nodes` (the registry's `g.node.forest` projected by immutable
id, an older forest never overwriting a newer one), `layouts`,
`readings` (with the arrival time, so last-heard is a query over
readings and layouts and a scada with a wrong clock cannot look alive),
and `alerts` for the detector step. The scaffold's `houses` table goes.
Which houses the alerter pages for is a registry subtree, not a roster:
`GWALERTER_FLEET_ROOTS` names the fleet and every Active TerminalAsset
under those roots is tracked; a bench house outside the roots never
pages, and a new install is added where the registry is edited, not on
the box. At boot a `g.node.forest.request` to `GWALERTER_GNR_URL` seeds
the projection; the broadcasts keep it current. A scada heard from that
reports for no tracked house is logged once per boot. The seed vendors
`g.node.forest/002` and `g.node.forest.request/000`.

## 2026-09-15 — gridworks-alerter: Vendor the house alert words (staging) (OPS-545, `40caf22`)

The seed request adds `gw.house.alert` and `gw.house.alert.cleared` at
000 and the snapshot is regenerated from the sema commit that adds them.
The words are staging, so the seed's published-only rule is widened for
the dev-broker phase and the regen script passes `--allow-staged` (the
snapshot carries `indexes/staging.yaml` naming the three words); both
narrow back to the published set when the words are promoted before the
shadow run against hw1. The `gw` prefix strips locally, so the classes
are `HouseAlert`, `HouseAlertCleared`, `HouseAlertKind`.

## 2026-09-15 — gridworks-alerter: scaffold the broker alerter (OPS-545, `f569fde`)

New repo `gridworks-alerter` (package `gwalerter`), the gwbase successor
to gwalert that will strangle it one detector at a time. This first
commit is the actor and its store, no detector: an `ActorBase` tap that
binds the audit exchange the way JournalKeeper does and keeps
`report.event` and `layout.lite` off the parsed envelope, a vendored
sema snapshot (every published `report.event`, `layout.lite` 011 and
012; the sema CLI refuses staging words by default and the alerter is
a prod service, so 013 waits for promotion), and a sqlite store holding
the latest layout per house, a rolling readings window, and last-heard
per house. No durable queue: the journal is the durable record, and a
queue that fills while the alerter is down is a second outage. The
store's `HouseRecord` is the interim until the OPS-317 liveness signals
are journaled. `ci.sh` runs ruff, pyright and pytest; the live-broker test
self-skips without `gw-dev-rabbit`.

## 2026-09-15 — gridworks-alerts: Zone detectors convert temperatures by the channel's unit (`1eda244`)

After every gwalert restart spruce paged "zoneN is below 40F" for three
zones in the mid-60s F. The freezing and setpoint detectors chose a
zone's temperature channel by substring ("temp" without "gw") and
divided by 1000 as if every such channel were a smart-thermostat
`AirTempFTimes1000` reading; spruce's floor-temp and set channels are
`FahrenheitX100`, so 6566 read as 6.6 F. The ingest now keeps each
channel's `unit` beside its readings, temperatures are converted to F
by unit through one table covering every unit the journal carries, and
zone channels are chosen by role suffix (`-set`, `-temp`, `-floor-temp`,
`-gw-temp`) rather than substring. Unit tests per unit and per role. The
freshness query's duration is logged beside the full fetch's. (OPS-544)

## 2026-09-15 — gridworks-alerts: Constructing AlertGenerator no longer starts the loop (`c257966`)

`AlertGenerator.__init__` called `main()`, so building the object ran
the polling loop against the database with the real send path: the
class could not be constructed in a test or a shell. The entrypoint now
calls `main()` explicitly; the no-data tests construct the object
normally (binding the session factory makes no connection). (OPS-543)

## 2026-09-15 — gridworks-alerts: reduce freshness check time from 10s to .77s with an aggregate query (`4a5dc67`)

The freshness check gets its own query, `fetch_latest_data`: one
aggregate row per house (newest alert-channel reading in the window,
0.77 s and five rows measured from the laptop, against the 40k-row full
fetch), run first in the loop and measured against its own window end.
The full fetch still feeds every other detector but can no longer delay
or distort the no-data verdict. A house with no reading in the window
stays absent from the check, as it was from the full fetch. Unit tests
cover the race, alert-once, and clearing. (OPS-543)

## 2026-09-15 — gridworks-alerts: Judge data freshness against the fetch window end, not the clock after the fetch (`9dac6ad`)

On 2026-09-15 13:55 UTC the no-data check paged on-call for oak, beech
and spruce while every 5-minute report was in the journal on schedule.
The fetch fixes its query window's end at fetch start and drops rows
stamped after it, but freshness was measured against the wall clock
after the fetch returned. Fetches had grown from ~10 s to 165–322 s
(heavy `gw_visualizer` reads on the same database), and data is
naturally up to 5 min old at fetch start, so a fetch over ~5 min always
crossed the 10-minute threshold. The fetch now records its window end
and the check measures against that. (OPS-543)

## 2026-08-31 — gridworks-alert-manager: Caddy read: TLS for the GET routes only (`d9176af`, merged `57318cf`)

`service/Caddyfile`: TLS at `https://alerts.electricity.works` for the
GET routes only (`/health`, `/alerts-history`); the write route stays
loopback and 404s at the edge. This is how the web dashboard's alerts
view reaches the manager — web-api2's backend proxies through the façade
with the bearer token, so the secret never reaches a browser. Installed
on the box (caddy via apt, firewall opened 80/443); web-api2's
`BACKEND_ALERT_MANAGER_URL` repointed and verified end-to-end.

## 2026-08-31 — Merge pull request #6 from thegridelectric/td/rehome-alerts (`44fad0c`)

The rehome lands on `main`: gwalert reads JournalKeeper's `gridworks.*`
tables and runs as a systemd unit on the `alerts` box. Includes the
jm/rehome-alerts-fixes commits (PR #5) and two of Thomas's on top:

- `d65e4e5` "Spruce now sends readings" — spruce joins the normal
  readings path; the `snapshot.spaceheat` special case is deleted. Also
  fixes restart-blindness: each cycle now fetches the latest
  `layout.lite` per house with no time window (layout.lite only arrives
  on scada boot, so the old 2-hour lookback left Standby and critical
  zones unknown after any gwalert restart).
- `eb0b95b` "Spruce is monobloc and has no smart thermostats" — a
  `houses_with_monobloc` list replaces hardcoded spruce checks (TODO:
  carry HpModel in layout.lite); zone temperature falls back to the
  `gw-temp` channel where there is no smart thermostat.

Cut-over completed 2026-08-31: synthetic alert → Telegram → 👍 (three
times), real cycles ~37k readings in ~6 s, reboot test passed after
`enable`-ing the unit (first reboot caught it merely `start`ed), legacy
gwalert on journaldb stopped and disabled. Opsgenie stays as the
parallel channel for now.

## 2026-08-30 — gridworks-alerts: dev and prod have gw_alerts db reader (`476b8be`)

The dev default named a `gw_reader` role that gridworks-data never
creates. gwalert's own role is `gw_alerts` (read-only, 2-minute statement
timeout; roles are named by consumer), created by gridworks-data in dev
and prod alike. Default,
`.env.example` and README corrected under the password-equals-role-name
convention.

## 2026-08-30 — gridworks-alert-manager: Bind loopback, always check the bearer token, add the systemd unit (`cc2a196`)

The manager ran in tmux bound to `0.0.0.0` with auth off when the token
was unset. Now: `host` defaults to `127.0.0.1` (only gwalert on the box
raises alerts; public reads go through a TLS proxy in front of the GET
routes, per the house API pattern), the bearer token is always checked
with a dev default that pairs with gwalert's, and
`service/alert-manager.service` (`User=alerts`, `MemoryMax=512M`,
`Restart=always`) replaces the tmux session. README deploy section
rewritten for the `alerts` box (https clone, root installs the unit).

## 2026-08-30 — gridworks-alerts: Run as alerts on the alerts box; dev-pair defaults; synthetic alert flag (`f86239f`)

On top of the tsdb port (`td/rehome-alerts`): the unit runs as `alerts`
in `/home/alerts`; config defaults become a working dev pair (the
gridworks-data dev container as `gw_reader`, alert-manager on loopback
with the shared dev token) instead of the production host with a
`PASSWORD` placeholder; `GWALERT_SYNTHETIC_ALERT=true` sends one
start-up alert to the manager only (never Opsgenie) to prove the
delivery path without the database — replacing the hand edit that
proved it on the box on 2026-08-29. README clones by https.
