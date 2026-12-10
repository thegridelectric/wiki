# Changelog

A reverse-chronological log of WHY we made each commit **in the
`sema` code repo**. The matching git commit (in `sema`) holds the
WHAT (the diff). Each entry's date and one-line title mirror the
corresponding code-repo commit.

This changelog does NOT track wiki edits — those live in the wiki
repo's git history.

## 2026-12-10 — gw.delivery.completeness 000, staging (`1324c93`, OPS-772)

The systems monitor's first record: of the messages a source heard
published in a window, how many a sink holds. The word is fleet-grained
and counts only: published and delivered, assets heard and assets with a
miss, the slowest delivery lag. No terminal asset and no id list, so the
message is the same size at six homes and at ten thousand, where a
broker fault would otherwise put 120,000 ids in one record; which
houses and which ids is forensics the detector logs. An offline house
is in no count, since the window is bounded by time heard at the
source. Four axioms, one mutation test per clause, the 12-07 hole as
the example.

## 2026-12-03 — gw.house.summary 004 accepts layout.lite 015 (`53cc1c3`, OPS-729)

`gw.house.summary` is the one word the dashboard reads a house's layout
through, and its `Layout` names the layout.lite versions it admits one
by one, so each layout version is a new summary version. 004 adds
`layout.lite` 015 to the `oneOf`; nothing else moves, the two axioms
included. It is published at once, since its whole closure is published.
The api and the browser take it before any house sends 015.

## 2026-12-03 — The tariff closure is published; layout.lite 015 (`ce2ec76`, OPS-729)

`electric.utility`, `tou.period`, `holiday.observance`,
`gregorian.holiday`, `tou.season`, `tou.period.schedule`,
`tou.delivery.price` and `residential.tou.tariff` 000, and `layout.lite`
015, go staging to published, bottom-up, with their hash pins and the
regenerated public index. The journalkeeper, the web gateway and the api
hold published words only, so this is what lets a house send 015 without
those three dropping its layout. `gw.operational.params` 000 stays
staging: its closure has `heating.curve`, `sieg.loop.strategy` and
`zero.ten.power.on` at staging, and its only reader allows staging.

## 2026-12-01 — residential.tou.tariff 000 and its vocabulary, staging; layout.lite 015 (`f127e90`, OPS-729)

One word states a residential time-of-use delivery tariff completely, so
the price service, the dashboard, the MarketMaker, the scada and the
alerter read the tariff from the house's layout and none keeps a copy.
`gw.tou.tariff` 000 had the on-peak windows alone; on Thanksgiving 2026
the dashboard subtracted an on-peak premium the price service had not
added and showed negative prices (OPS-726).

- Formats, published: `iso.date`, `https.url`, `month.day`,
  `month.number`, `month.weekday.ordinal` (1 to 4 from the first, 5 the
  last occurrence).
- Enums, staging 000: `electric.utility`, `tou.period` (the ladder
  `OffPeak`, `Shoulder`, `OnPeak`), `holiday.observance` (`NoShift`,
  since `None` cannot be a Python enum member).
- Types, staging 000: `gregorian.holiday` (a name as printed and one
  rule form, a fixed month-day or an ordinal weekday of a month; the name
  states the calendar, the vocabulary names no holiday list),
  `tou.season`, `tou.period.schedule`, `tou.delivery.price`, and
  `residential.tou.tariff` with seven axioms and the Versant A-1 instance
  as its example.
- `layout.lite` 015 and `gw.operational.params` 000 (in place) point
  `Tariff` at the new word; 014 to 015 refuses with
  `UpgradeRequiresContext`.
- Mutation tests for every axiom clause. Promotion waits on Versant's
  answer on weekend observance.

## 2026-11-25 — gw.boiler.backup 001 is published (`672c1aa`, OPS-716)

**Why.** The scada, tlayouts and the terminal asset plant all decode
gw.boiler.backup, and 001 changed in place between 2026-11-24 and
2026-11-25, so two repos that both said 001 could disagree and no pin
showed it. The sim pod's plant, still on 000, could not read the layout
the scada read. The `InterceptRelayName` shape is settled, so 001 is
promoted and its content hash pinned; a further change is 002 and shows
in every seed. Its only dependency is the format `spaceheat.name`, which
is published. The words that refer to it (gw.hydronic and the layouts)
stay staging.

## 2026-11-25 — A Katahdin fixture and the mutation tests of its boiler backup axioms (`593fb99`, jm/katahdin-fixture, OPS-711)

**Why.** gw.katahdin.layout had no instance in the registry's own suite,
so its axioms were tested only through tlayouts. The fixture is the
regenerated larch sim layout, a byte copy, and the first tests refuse a
backup whose intercept relay is not a Relay node (axiom 32 b) and an
intercept relay that holds the boiler off when de-energized (axiom 35).

## 2026-11-25 — The boiler's intercept relay: InterceptRelayName, and a Katahdin's passes at rest (`57bf614`, jm/intercept-relay, OPS-711)

**Why.** "Aquastat control" named a House0 arrangement: an aquastat on
the buffer tank that the heat pump could fall back to. A Katahdin has no
such aquastat. Its boiler fires on its own, and the relay on the boiler's
TT terminals exists so the scada can hold the boiler off. The field name
`AquastatCtrlRelayName` read as the House0 arrangement at a plant that
does not have it. `InterceptRelayName` says what the relay does in every
family and matches the Gw108 silk, `BoilerIntercept`. gw.boiler.backup
001 is staging, so the rename is in place and the 000 upgrade moves the
value across. The House0 and Nolan node name `aquastat-ctrl-relay` is a
deployed name and does not change. gw.katahdin.layout gains axiom 35,
InterceptPassesAtRest: the intercept relay's de-energized state is
`Boiler`, which is the property that keeps the relay out of the failsafe
posture, and nothing stated it before.

## 2026-11-25 — ta.deed 001 and the universe format: a d universe holds no real asset (`b073956`, jm/d-means-delete, OPS-717)

**Why.** A `d` universe is all simulated, its data kept by no one and
trusted by no one, and it may run on a shared box, so localhost no longer
says what `d` means. The deed is where a reader learns what an asset is,
and ta.deed 000 had only the converse rule (a simulated asset is never in
`w`): nothing forbade a real-asset deed on a `d1` alias. 000 is published,
so the rule is 001, staging, with axiom 2 NoRealAssetInDUniverse: a deed
whose TaAlias is in a `d` universe is UnValidated or
ValidatedSimulatedAsset. The runtime checks axioms at decode, so a `d`
scada refuses a real-asset deed at boot. No field changes; the 000 upgrade
only moves the version. The `universe` format, published, gives the
universe token its grammar with the kind constraint in the pattern
(`d…`, `h…`, exactly `w`) and the three kinds' meaning in its description,
so gwbase's hand-kept kind check has the word it named as missing.

## 2026-11-24 — The CT ADC can sit behind a board mux (`081c944`, jm/gw108-ct-mux, OPS-701)

**Why.** On the Gw108 Rev C the CT ADC moved behind the DAC mux, and
i2c.ct.interface.capability had no way to say so, so the Rev C record
had no CtAdc at all. The word gains optional `MuxName` and `MuxChannel`,
the pair i2c.dac.capability has, with the same axiom 1 MuxPairing (both
present or both absent). gw1.scada.device.type.gt axiom 4 MuxConsistency
reads "an entry in Dacs or CtAdc" in all three clauses, so a CT ADC behind
a mux is checked against Muxes as a DAC is. Both words are staging, so the
edits are in place. The axiom templates and the registry's mutation tests
follow: a CT test module for MuxPairing and three CtAdc clauses beside the
DAC ones.

## 2026-11-24 — ha1.params 007, staging, states the lift COP model (`749dbd7`, jm/flo-params-005, OPS-710)

**Why:** the scada builds `ha1.params` from its operational params, and
its derived generator computes the midday COP as
`CopIntercept + CopLwtCoeff * max(0, LwtF - OatF)`, the lift model under
006's outdoor-air field names. Once the operational params state
cop.curve 001, 006's three outdoor-air fields have no source. 006 is
published, so the change is 007: `CopIntercept` and `CopLwtMinusOatCoeff`,
worded as in flo.params 005, with axiom 1 NonPositiveCopLiftCoefficient as
in flo.params 005 and cop.curve 001. The 006 upgrade renames
`CopLwtCoeff` and drops the other three, the delta flo.params 004 to 005
makes. No current message embeds `ha1.params`: layout.lite 011 and 012 and
scada.params 005 did, and the journal's snapshot decodes those old
messages through `include_all_versions`.

## 2026-11-24 — flo params 005 (`447a22d`, jm/flo-params-005, OPS-710)

gw.operational.params 000 states the house COP as cop.curve 001.

**Why:** the houses' layouts hold the lift fit (intercept and lift
coefficient) in cop.curve 000's `Intercept` and `LwtCoeff`, a meaning
000 does not declare. Repointing the staging operational params at
cop.curve 001 lets tlayouts and the scada state the model they run. The
edit is in place because 000 is staging, and its `created` moves forward
to stay no earlier than cop.curve 001. The example and the runtime
fixture take beech's lift fit. The branch merges to `dev` only when
flo.params 005, flo.rerun.request 003 and cop.curve 001 are promoted:
scada and tlayouts `main` allow gw.operational.params as staging, and a
main regen against `dev` would otherwise pull cop.curve 001 onto boxes
running 000 code.

## 2026-11-24 — gw.boiler.backup 000 published with the failsafe relay required; 001, staging, makes it optional (`b433adc`, jm/boiler-backup-001, OPS-702)

**Why:** 5ccb2dc made `FailsafeRelayName` optional in staging 000 for
Katahdin, whose boiler fires on its own aquastat, while every shipped
layout and the scada's twin hold 000 with the relay required; the scada's
conformance gate reported the drift. As with `cop.curve`, the version
that is on the boxes is promoted as it shipped and the change is the next
version: 000 requires the relay and is published; 001, staging, makes it
optional with DistinctRelays applying where both relays are present.

## 2026-11-24 — check_staging gains --deploy-branch: on that branch any staging word fails (`d9891af`, jm/snapshot-main-rule, OPS-702)

**Why:** the seed's `staging.allow` makes a staging snapshot legitimate on
a branch, and nothing then stopped the same snapshot merging to the
branch a service deploys from. The shipped check now takes
`--deploy-branch <name>`: when the branch under test is that branch and
the snapshot holds any staging word, allowed or not, the check fails and
names the words. The branch under test is the pull request's target on
GitHub Actions, else the pushed ref, else the checkout's branch. Sema
names no branch; each cloud consumer's `ci.sh` passes `--deploy-branch
main`, and scada and tlayouts, which roll branches to boxes and a laptop,
pass nothing, which is the whole of their exception. A dev-only
experiment edits `allow` on its branch and its CI passes; the PR into
main fails until the line goes.

## 2026-11-24 — cop.curve 000 published; cop.curve 001, staging, is the lift-based model (`58452e1`, jm/cop-curve-001, OPS-710)

**Why.** Two sessions with different focuses shared `cop.curve` 000 while
it was staging: an in-place edit for the COP sweep became a broken regen
for the Katahdin layout. Versioning and immutability are what let the two
proceed independently. 000 is promoted as the five-field model every
operational-params instance on the boxes holds, and the lift-based model
is 001, staging: `Intercept`, `LwtMinusOatCoeff`, the non-positive lift
axiom. `gw.operational.params` 000 keeps referencing 000 until tlayouts
and scada take the new names, when it is repointed in place. A 000 does
not upgrade to 001: the lift coefficients are a different regression and
cannot be derived from the outdoor-air model, so the upgrade refuses with
`UpgradeRequiresContext`. The type-level description now defers to the
version.

## 2026-11-23 — cop.curve 000 back to its five fields; flo.rerun.request 003 admits flo.params 005; check_staging runs under -P (`7d36e67`, jm/cop-curve-revert, OPS-710, OPS-702)

**Why.** The in-place lift edit of `cop.curve` 000 reached tlayouts through
a regen for the Katahdin layout, where the generator still authors the
five-field curve, and the consumer sweep is not the moment to migrate
tlayouts and scada to the lift model. `cop.curve` 000 goes back to
`Intercept`, `OatCoeff`, `LwtCoeff`, `Min`, `MinOatF` in place, with the
`gw.operational.params` example and fixture, and its lift axiom goes with
it; both staging words take a fresh `created`. `flo.params` 005 keeps the
lift model: that is the word the COP sweep converges on, and the
operational-params curve follows it when tlayouts and scada take the new
names in one sitting.

`flo.rerun.request` 003, staging, adds `flo.params` 005 to `Params`: a
re-run of a journaled 005 had no word, and bruce's re-run tests against
005 failed for it. A 002 lifts to 003 by lifting a 004 params to 005.

`check_staging.py` sits beside the snapshot's `types/` package, so run as
`python check_staging.py` the script's own directory shadows the standard
library's `types` module and the import of `pathlib` fails. The docstring
and the snapshot README say `python -P`; sema's own test already ran it
under `-I`, which implies `-P`, which is why the suite never saw it.

## 2026-11-23 — A boiler backup's heat pump failsafe relay is optional; Katahdin has none and its V4/V5 configs follow the backup kind (`5ccb2dc`, jm/katahdin-layout, OPS-711)

**Why.** `gw.katahdin.layout` 000 required, through `gw.boiler.backup`, a
heat pump failsafe relay whose states are Scada / BufferTankAquastat. A
Katahdin has no buffer tank: the boiler fires on its own internal
aquastat, and with the scada dead the heat pump is off, so the plant has
no such relay. The terminalasset Katahdin adapter had to hardcode that
relay's meaning to get past the word (PR 6, `katahdin.py:136`). The
failsafe's valve posture (D1116: boiler failsafe V1 C, V2 O, V3 C, V4 C,
V5 O; element failsafe V4 O, V5 C) is set by which valve the Gw108 Rev C
backup toggle powers at rest, so the V4 and V5 relay configs are a
function of the backup kind and the word now says so.

**What.** `gw.boiler.backup` 000 (staging, in place): `FailsafeRelayName`
leaves `required`; DistinctRelays applies where it is present.
`gw.house0.layout`, `gw.house0.no.sieg`, `gw.nolan.layout`: BackupRelays
gains clause a, a boiler backup SHALL name its FailsafeRelayName.
`gw.katahdin.layout` 000: BackupRelays clause a, a boiler backup SHALL
have no FailsafeRelayName; new axiom 34 ValveDefaultsFollowBackup, the
v4-house-return-relay and v5-boiler-relay configs have StateType
valve.open.or.closed, energized ValveOpen / ValveClosed with a boiler
and v4 energized ValveClosed with elements; `valve.open.or.closed:000`
added to its axiom dependencies. Templates, runtime, indexes
regenerated; mutation tests for the boiler word and the two House0
fixtures (clause a); Katahdin's mutation tests wait on the first
Katahdin fixture from the tlayouts gen. `./ci.sh` green.

## 2026-11-23 — Non-positive lift coefficient axiom on cop.curve 000 and flo.params 005 (`6c9a097` "adding an axiom", jm/cop-axiom, OPS-710)

**Why:** the lift model's coefficient is negative for a real heat pump,
and the ops-word edit asked whether that invariant was stated. It is now
an axiom on both words (`LwtMinusOatCoeff` and `CopLwtMinusOatCoeff`
SHALL be at most zero), with a refusal test each. Both words are staging
and revise in place; their `created` and gw.operational.params 000's move
forward with them. gw.operational.params 000's registry summary, grown by
months of in-place revisions into a restatement of the schema, is cut to
the one line a first version takes.

## 2026-11-23 — flo.params 005 and cop.curve 000: the lift-based COP model, declared (`85c0e32`, jm/cop-fields, OPS-710)

**Why:** the COP model changed in code on 2026-11-20 (optimal-flexibility
#9, scada #634) to `CopIntercept + CopLwtCoeff * max(0, Lwt - Oat)` while
flo.params 003 and 004 kept the five undescribed fields of the old
model, so `CopLwtCoeff` meant two things depending on the sender's date
and three fields were sent dead. cop.curve 000, staging, said the old
model in full. Now cop.curve 000 states the lift model with `Intercept`
and `LwtMinusOatCoeff`; flo.params 005 has `CopIntercept` and
`CopLwtMinusOatCoeff`, described, and the dead fields gone; the 004 to
005 upgrade maps the coefficient and drops the rest. gw.operational.params
000 moves its `created` forward with its dependency. The five COP fields
on published 003 and 004 gain descriptions that state both meanings and
the date; that is prose only, structurally identical to the pinned files,
and the pins were rewritten under the human-sanctioned path.

## 2026-11-23 — Snapshot staging policy lives in the seed: staging.allow, regen, shipped check_staging.py (`ac40b4b`, jm/snapshot-staging-policy, OPS-702)

**Why:** six consumers copied `regen_sema_snapshot.sh` and drifted into
three conventions for one choice, whether a snapshot may hold staging
words, and the choice was made at every regen by whoever typed the
command. The flo-tuning hand-off merged staging words to every main
because of it. Now the committed seed decides: `staging.allow` names the
words whose staging versions the snapshot may hold, absent means refuse,
and prepare fails naming any other staging word in the closure. Prepare
prints each version it passes over, so a published-only build that omits
a staging version says so. `sema snapshot regen <seed>` reads
`package_name` and `vendor_dir` from the seed and does prepare, build and
the mirror, so the per-repo scripts go. Every snapshot ships
`check_staging.py`, standard library only, which a consumer's CI runs from
the vendored tree: it fails on a held staging word the seed does not allow
or a seed that changed since the build. `--allow-staged` is gone. Spec:
`spec/snapshot.md` "Published-only by default" and "Consumer-side
verification".

## 2026-11-23 — Publish flo.tuning.bruce 003, flo.path.penalties.bruce 002, flo.params 004, flo.rerun.request 002, flo.recommendation 003 (`a7b9667`, jm/publish-flo-tuning, OPS-702)

**Why:** the flo-tuning-experimental hand-off merged to every consumer's
main on 2026-11-23 with the five words still staging; the promotion
step in the hand-off note did not run. Journalkeeper's published-only
test held, so its main stayed on flo.params 003 while the fleet sent
004. Promotion is the fix: five status flips, five hash pins, the
public registry, bottom-up. The consumers then regen published-only.
The policy that stops a staging word reaching a main is OPS-702.

## 2026-11-23 — gw.service.channel.gt 000 and gw.channel.kind 001, staging (`7de3c80`, jm/service-channel, OPS-630)

**Why:** the journal's hourly columns, and the three channel lists the
journalkeeper keeps by hand, are channels with no record: no Id, no
unit a reader can look up, no era. `gw.service.channel.gt` is the
record a service that is not a GNode sends for a channel it writes
readings to; a GNode declares its channels through its own word, as
the weather GNode does with `gw.weather.channel.gt`. Fields: Name,
DisplayName, Quantity and Unit (with the unit-projection axiom
`derived.channel.gt` has, implemented in the generated template),
DeclaringServiceAlias (the alias the service claims on the broker,
`hw1.isone.journal` for the live journalkeeper), an optional
TerminalAssetAlias for a channel about one house, InputChannelNames
and Strategy, an optional WindowS for an aggregate, Start and Id as
`gw.weather.channel.gt` has them. `gw.channel.kind` 001 adds
ServiceChannel; 000 is published, so the value takes a new version.
Both are staging: usable by a dev-broker consumer that asks for
staging, mutable in place until the journalkeeper's hourly channels
run end to end, and passed over by a published-only snapshot, which
still resolves `gw.channel.kind` to 000. The enum-structure registry
test gains the draft rule the type test already had, as the spec
states it. The same change resolves the conflict markers the
`jm/gw108-revc` merge (`df58362`) left in the registry's
`last_updated` line, which made the registry unparseable on `dev`.

## 2026-11-20 — gw1.device.type: add Gw108RevC (`3b24e54`, jm/gw108-revc, OPS-701)

Spruce runs a Gw108 Rev C from 2026-11-20 and its board record needs a
device type of its own: Valve 4 is driven natively, there are eight
thermistor inputs over two ADCs, and the CT ADC sits behind the DAC mux.
The enum version is staging, so the value is appended in place.

## 2026-11-19 — experimental knob in bruce flo tuning (`c8cc461`, jm/flo-tuning-experimental, OPS-696)

**Why:** two unmet-load knobs took five word bumps and a change in eight
repos on 2026-11-18, and six of the eight only pass the tuning through.
`flo.tuning.bruce` 003 and `flo.path.penalties.bruce` 002 each gain
`Experimental`, an open container (`type: object`, no properties) for the
knobs and penalty series bruce is still tuning; the generator renders it
as a declared `dict[str, Any]` attribute every consumer has at every
version. The two unmet-load knobs and their series move into it, so the
first instance of the shape is non-empty. The referrers follow by the
version-pin rule: `flo.params` 004, `flo.rerun.request` 002 (004 joins
the union), `flo.recommendation` 003; `gw.operational.params` 000 is
staging and repoints in place. The five new versions are staging for
review. Upgrades move the keys; the penalties length axiom names the
three declared lists, since an axiom may not constrain an open
container's contents.

## 2026-11-18 — Replace SingleBus with BusUniqueness on gw1.scada.device.type.gt (dev cfa2b66, OPS-692)

**Why:** axiom 6 held every board record to one `BusList` entry with the
reason "a scada process drives one bus". That is a fact about the scada,
and it sat in the board vocabulary, where it would reject a board with
two buses before the scada saw it. The record's `BusList` now says what
the board has, and axiom 6 asks the one thing that matters once two are
allowed: bus names and bus numbers are each unique within the list, so
two bus actors can never own one adapter. The word is staging, so the
axiom is replaced in place; the runtime template, the generated runtime
and the mutation tests follow (two distinct buses accepted, a repeated
name refused on clause a, a repeated number on clause b). The scada
keeps its one-bus limit as its own check.

## 2026-11-16 — removing oil (`24a20d4`, jm/dispatch-terms, OPS-684)

**Why:** the LTN never dispatched oil: fuel substitution was off on every
LTN and its threshold a constant tuned to a delivery price the tariff no
longer has, so a contract's statement about the oil boiler was a field
every instance set false. `slow.dispatch.contract` 001 drops
`OilBoilerOn` and axiom 2 (oil draws no power) and states electrical
power only; `slow.contract.heartbeat` 003's examples follow. Both
versions were authored today on this unpushed branch and nothing but the
scada's own uncommitted snapshot had read them, so they are corrected in
place rather than retracted by a 002 and a 004; the published-hash pins
are rewritten under that sanction, and `created` moves to the revision
time. The 000 to 001 upgrade still refuses for want of `DispatchTerms`;
its docstring names the removal too. When fuel substitution returns it
is an operational parameter of the house with a COP-aware comparison,
and the contract gains the flag then.

## 2026-11-16 — The hour's contract names its dispatch terms; the LTN amends it once; market.terms states a market's terms (`0ac167e`, jm/dispatch-terms, OPS-686)

**Why:** every hourly slow dispatch contract is an instance of a standing
agreement, and nothing on the wire named it. `slow.dispatch.contract`
001 adds the required `DispatchTerms`, the name of the dispatch terms
constant; a 000 contract does not state it, so the upgrade refuses with
`UpgradeRequiresContext` rather than guess. The status enum 001 appends
`Amended`, and `slow.contract.heartbeat` 003 takes the new contract and
enum: `Amended` is an LTN status (axiom 2a) with a `Cause` (axiom 3), the
one amendment at the Final price. `market.terms` 000 is the maker's dated
statement that from `EffectiveS` its market in a product runs under the
terms named, with one axiom holding `EffectiveS` on the product's slot
boundary. All four published out of the gate, since every word they
reference is published and the constant is named as a string. The
constant stays staging and gains `ProvisionalAction` `ReduceOnly`, the
one more term a program reads; the rest of the agreement is the signed
text. Mutation tests for every axiom clause and both upgrade refusals.

## 2026-11-16 — Constant types, and the first: dispatch.terms.first.isone.hack (`0ec43da`, jm/dispatch-terms, OPS-686)

**Why:** several parties have to act on one fixed fact, the terms a
market runs under, and the registry had no way to make a value's name
unique. A constant type is a type whose every valid instance is the same
JSON: every property `const` and required, no additional properties,
`x-gridworks.constant: true` after `owner`, exactly one version `000`
with a changed value being a new name. The spec states it in
`authoring/types.md` "Constant Types", `type-semantics.md` and
`registry/types.md`; `tests/registry/test_constant_types.py` enforces
it and the const-identity test exempts constants. The generator emits
non-string constants as their own literals. The first constant is the
Keene slow dispatch terms, staging, with the market rules as its prose.

## 2026-11-15 — price.stage 000 and latest.price 002: the maker's price in two stages (`40d9750`, jm/price-stage, OPS-684)

**Why:** the house has to act at the top of an on-peak hour, and ISO-NE
posts the hour's first interval 21 to 34 s in. The maker now states a
slot's price twice: a `Provisional` at the slot's open, from what it
already has in hand, and a `Final` when it binds. `price.stage` 000 is
the enum of the maker's commitment, two values with `Provisional` as
the safe default, so a reader meeting an unknown stage treats the price
as not yet binding. `latest.price` 002 adds `PriceStage` as a required
field and drops the sentence that called every price the one a contract
settles at; a 001 price upgrades as `Final`, since every 001 price was
binding. Both staging. Runtime and indexes regenerated; mutation tests
for the default and the upgrade.

## 2026-11-15 — gw.weather.archive.cmd 000: fill a station's history over the bus (`3211ec2`, jm/weather-archive-cmd, OPS-603)

**Why:** the fleet's weather record is complete from go-live and empty
before it. This word, born published, is the one command that fills it: name a
station, its channels, a Method and SourceLocator, and a window, and
the weather service pulls the series and publishes it as ordinary
observations, so the history reaches the ear and the journal by the
same path as live readings. `CreatedMs` is required from birth, per the
clock rule for command words. Three axioms (window order, channel names
on the station, distinct channels) with mutation tests; runtime and
indexes regenerated, content-hash pin recorded.

## 2026-11-14 — publish the price panel's words (`bba18bc`, jm/promote-price-words, OPS-666)

**Why:** the price forecast reaches the journal and the browser only
once its words may run on `hw1`, and a published word's closure must be
published. Promoted bottom-up with `sema promote`: `price.component.name`
000, `price.component` 000, `gw.market.product.name` 001,
`gw.price.forecast` 000, `latest.price` 001, `flo.params` 002,
`layout.lite` 014 and `gw.house.summary` 003. The diff is the eight
status flips, their content-hash pins and the regenerated public
registry; `created` and the schema files are untouched. `heating.curve`
000 and `gw.operational.params` 000 stay staging: no word in this
cluster depends on them.

## 2026-11-14 — heating.curve 000: regression model named, two anchor axioms, RhoTimes100 positive (`3f98f67`, with `42e2a2b` merging dev; on td/houseparamslatest, merged to dev via PR #37)

**Why:** Thomas's branch gives `heating.curve` the LTN's regression
load-forecast model beside the baseline heat-load model, both in the one
staging word, edited in place at 000 (the split into two words is OPS-668,
later). The review fixes go on his branch: `dev` merged in with both
words' `created` moved to the merge's time, as the spec asks of a staging
revision; the top-level description names the regression model; one name
for the radiator model; the baseline is no longer called quadratic and
the gamma term states its fixed 65 F indoor temperature; `RhoTimes100`
is `positive.int`; axioms 1 and 2 state that the design-day RSWT and
power are at least the intermediate anchor's, with mutation tests. No
axiom relates `DdRswtF` to `MaxEwtF`: a required temperature above what
the emitters tolerate is a real house once resistive elements heat the
store.

## 2026-11-13 — layout.lite 014 states the house's tariff; gw.operational.params prose states the tariff's own meaning (`115aea2`, jm/flo-params-tariff, OPS-666)

**Why.** The visualizer shades the tariff's on-peak hours on the price
panel and the FLO plot, and the only source the backend had was a
hand-kept fleet constant. The ops word, which holds the tariff, is
staging and will change for a month, so nothing journals it. The scada
emits `layout.lite` at boot, the journalkeeper keeps the latest per
house, and the house summary sends it to the browser, so 014 adds the
`Tariff` the scada copies from its ops word; `gw.house.summary` 003
accepts 014 in `Layout`. Both staging. The 013 upgrade refuses for want
of context, and 013 gains the example a superseded version must have (a
permitted in-place addition on a published version; its pin is
rewritten). A `Tariff` in `flo.params` 002 was weighed and declined: a
plotting fact in the optimizer's request word, permanent once 002
publishes. The ops word's `Tariff` prose claimed the heat pump is held
off during on-peak hours, which is local control's behavior when it is
in charge and not the tariff's meaning; `Tariff` and
`UsesBackupWhenCold` now state their own meaning (staging, in place).

## 2026-11-13 — gw.market.product.name 001 adds rt60gate1 (`ebbc627`, jm/rt60gate1, OPS-666)

**Why.** The Keene market claimed `rt60gate5`, a gate closing five
minutes before the slot, while the LTNs bid about three minutes before
it and the maker drops every bid. The product the fleet runs is an
hourly market whose bids are in by one minute before the slot, so the
enum names it: `rt60gate1`. The enum is published, so the value is a
new staging version; `gw.price.forecast` 000 and `gw.operational.params`
000 are staging and take the 001 ref in place.

## 2026-11-13 — Price fields converge on PriceX1000 (`ebbc627`, jm/price-forecast-one-list, OPS-666)

**Why.** The vocabulary spelled the same quantity, a price in `PriceUnit`
times 1000 as an integer, two ways: `PriceX1000` in the bid line
(`price.quantity.unitless` 001 and every word that holds a pair) and
`PriceTimes1000` in the price-publication line. One spelling is the
convention. The bid line is published and cannot change, so the three
staging words move to it in place:

- `latest.price` 001: `PriceTimes1000` is `PriceX1000`; the 000 → 001
  upgrade renames the field.
- `price.component` 000: `PriceTimes1000` is `PriceX1000`.
- `gw.price.forecast` 000: `PriceTimes1000List` is `PriceX1000List`.

`latest.price` 000 is published and keeps `PriceTimes1000`; every live
consumer (marketmaker, ltn, scada, journalkeeper) vendors 000 and is
untouched.

## 2026-11-12 — One price list in gw.price.forecast and flo.params 002 (`ebbc627`, jm/price-forecast-one-list, OPS-666)

**Why.** The FLO optimizes against the sum of the price lists and makes
no decision on how the price divides, and the LTN adds them again to
state the next slot's expected price. A forecast in named parts made
every reader add the parts to get a price, which is knowledge the LTN
and the optimizer should not need. The forecast is of one product's
price, so it is one list.

Both words are `staging` and are edited in place:

- `gw.price.forecast` 000 has `PriceTimes1000List` in place of
  `SeriesList`, loses `TariffAlias` and the two axioms about series,
  and keeps the slot-grid axiom with one price per slot.
- `gw.price.forecast.series` is deleted. It had one staging version and
  one referrer.
- `flo.params` 002 has `PriceUsdMwhList` in place of `LmpUsdMwhList`
  and `DistUsdMwhList`.

`latest.price` 001 keeps its components: it is the actual price and the
MarketMaker owns its recipe. What went into a forecast (the source
posting, the repeated hours, the tariff revision) is left for a later
basis word keyed by `ForecastUid`.

## 2026-11-11 — Add the price component words (`eba7ece`, jm/price-components, OPS-666)

**Why.** `latest.price` is the price that settles the contract between
an LTN and its MarketMaker, so it is the full price the bidder faces at
the maker's node. The stopgap MarketMaker published that full price as
one number, the ISO-NE LMP plus the tariff's delivery charge, with no
way to recover the parts. Each part settles with a different
counterparty (the wholesale market, the distribution utility), and
reimbursing a homeowner for an on-peak hit needs the delivery part
alone. The visualizer's price panel needs the forecast a FLO ran on,
which no word could name.

Six definitions, all `staging`:

- `price.component.name` 000, the enum of the parts: `Unknown`,
  `WholesaleEnergy`, `WholesaleCongestion`, `WholesaleLoss`, `Delivery`,
  `CoincidentPeakTransmission`, `CoincidentPeakCapacity`. `Unknown` is
  the default, so a reader on an older version still sums a price whose
  newer parts it cannot name. The two coincident-peak members are in
  from the first version; no recipe prices them yet.
- `price.component` 000, one name and its amount.
- `latest.price` 001: `Components` summing exactly to `PriceTimes1000`,
  `TariffAlias` present exactly when a `Delivery` part is, optional
  `CreatedMs`. The upgrade from 000 assigns one `Unknown` component with
  the whole price, because a 000 instance does not say how it divides.
- `gw.price.forecast` 000 and `gw.price.forecast.series` 000: a forecast
  of one MarketMaker market's price in the same parts, identified by
  MarketMaker alias and product (one MarketMaker identity per priced
  node), with a `ForecastUid`, slot starts in UTC seconds and integer
  amounts. A series says how many leading slots are the source's posted
  values. It replaces `gw.stopgap.price.forecast` when promoted.
- `flo.params` 002: required `PriceForecastId` beside
  `WeatherForecastId`. The upgrade from 001 refuses for want of context.

`latest.price` 000 gains an `examples:` block, as a superseded version
must have one, and its content-hash pin is rewritten for that reason
alone; the pin rewrite also re-sorts ten unchanged entries.

## 2026-11-11 — Publish gw.tou.tariff, gw.tou.window and day.of.week (`ae2b2ac`, jm/publish-tou-tariff, OPS-666)

**Why.** The visualizer's price panel shades the tariff's on-peak hours,
and the web backend and browser both vendor published-only snapshots, so
while the two tariff words were at staging the backend served the
tariff as a hand-written instance of the word and the browser typed it
by a hand-written schema. The words have been in real use by the scada's
operational params since September and have not moved. Promoted
bottom-up with `sema promote`: the `day.of.week` enum, then
`gw.tou.window` 000, then `gw.tou.tariff` 000. The diff is the three
flipped status lines, the three recorded content-hash pins and the
regenerated public registry index; `created` and the schema files are
untouched.

## 2026-11-09 — Add the flo plot words (`58a55b4`)

**Why.** The dashboard's FLO view re-solves the optimization on the web
box to get the facts it draws that `flo.recommendation` 000 does not
state: the store's band temperatures and thermocline positions per step,
and bruce's penalty breakdown. The LTN keeps what it learns at clearing in
a hand-made JSON file. OPS-665 moves both into words so the view draws
from the journal and the web box needs no optimizer. `flo.optimal.path`
stays at 000: it names a heat pump and a store's energy and fits any
store, while the layered state is one store model's and hangs off the
recommendation beside the penalties. The store's energy when empty and
when full, the terminal cost of a store with no usable energy and the
total path cost are the optimizer's numbers too, so the words state them
and the browser runs none of bruce's formulas.

**What.** Four words, published: `sema promote` bottom-up,
`flo.tank.store.path` 000 and `flo.path.penalties.bruce` 000, then
`flo.recommendation` 001 (which references both) and `flo.previous.run`
000, each with its hash pin and the regenerated public index. A deployed
snapshot is published-only, and every consumer (the FLO service, bruce,
the LTN, the journalkeeper, the scada, the web backend) builds at these
words on its branch, so they publish before any of those branches merge.
`flo.tank.store.path` 000: `StoreLayers`, `TopFList`, `MiddleFList`,
`BottomFList`, `Thermocline1List`, `Thermocline2List`, and
`EmptyStoreWh` and `FullStoreWh` on the path's `StoreWhList` reference,
all required, axioms StepListLengths, ThermoclinesWithinTheStore and
EmptyBelowFull. `flo.path.penalties.bruce` 000: three per-step penalty
lists in USD, `TerminalCostUsd`, `TerminalCostEmptyStoreUsd` and
`PathCostUsd`, axioms PenaltyListLengths and TerminalCostBound
(`TerminalCostUsd` is at most the empty-store cost). `flo.recommendation` 001:
optional `StoreStateList` and `PathPenaltiesList`, each a oneOf over
model-named words parallel to `OptimalPathList`, axioms StoreStatePerPath
and PenaltiesPerPath; the upgrade from 000 is a version bump.
`flo.previous.run` 000: the path, `ClearedPairIndex`, `ClearedPair` with
`PriceUnit` and `QuantityUnit`, `NextSlotPriceX1000` (the request's
wholesale plus distribution forecast for the slot after the one bid),
`CreatedMs`, axiom PathStartsAtTheBid. Runtime tests mutate each axiom
clause and round-trip the upgrade.

## 2026-11-08 — Add staging katahdin layout (`862b7c1`)

**Why.** Olly's first simulated plant is the Katahdin install (schematic
D1116) rather than house0: a monobloc heat pump on a plate heat exchanger,
a secondary pump that charges a store of one to six tanks through the V2
hot-top / V3 cold-top valve pair, a distribution pump that serves the
emitters from the exchanger (V1 open) or from the store (V1 closed, V4
open), and no buffer tank, iso valve or store pump. It is the first of the
fall installs in sema, and the first layout the "every layout has a store
pump" assumption does not fit; the registry summary names the scada code
that rests on it.

**What.** `gw.katahdin.layout` 000, `staging`, a copy of `gw.nolan.layout`
000 with the Nolan-only surface removed and the axioms renumbered from 1:
RequiredActuators names `vdc-relay`, `secondary-pump-relay`,
`hp-scada-ops-relay` and the four FCM valve relays `v1-hx-house-relay`,
`v2-store-hot-relay`, `v3-store-cold-relay`, `v4-house-return-relay`, with
`v5-boiler-relay` where `Hydronic.Backup` is a boiler, and both 0-10 V
outputs `secondary-010v` and `dist-010v`; RequiredSensing is the four BTU
meters and the heat-pump and pump powers. `SingleStoreTank` and
`BufferTank` are gone: `Hydronic.WaterStore` stays required and
`gw.water.store` bounds the count, and the element relays come through
`BackupRelays`. The axiom template is the Nolan one with the same edits;
indexes and runtime regenerated; `./ci.sh` green. Fixture, mutation tests
and the tlayouts generator are the hand-over to Olly.

## 2026-11-06 — heating.curve and operational.params stay at 000 (`ccc9be7`, td/houseparamslatest, PR 37)

**Why.** Both words are `staging`, and a staging word is edited in
place, never versioned. The regression load-forecast coefficients,
`DdRoomTempF` and `MassFlowKgH` now sit on `heating.curve` 000 with the
quadratic coefficients under `Baseline*` names, and `gw.operational.params`
000 keeps its `heating.curve:000` reference. The 001 schemas, the
old-version classes, the upgrade templates and the v001 fixture go. The
`BaselineGammaEx6` description now states the unit the formula implies,
kW per mph per degree F, since the term multiplies wind speed by the
indoor-outdoor temperature difference. `created` moves to the revision
time on both words.

## 2026-11-06 — flo.refusal 000 and flo.refusal.reason 000: the FLO's answer to a request it cannot serve (`cb422c1`, jm/flo-refusal, OPS-514)

A FLO service that could not answer a `flo.params` sent nothing: a
refused request, a build that raised, a worker killed under it or a
reply past the deadline all left the LTN waiting and bidding on its
own without knowing why; oak's first request to `hw1.flo` (2026-11-06
11:25 ET) was one. `flo.refusal` is the refused twin of
`flo.recommendation` on the pattern of `gw.dispatch.nack`: discriminated
by TypeName, paired with its request by BidderAlias and StartUnixS as
the recommendation is, with a Reason from `flo.refusal.reason`
(`Unknown` default, `NoTuning`, `NoMatrix`, `BuildFailed`, `BuildLost`,
`PastDeadline`), an optional one-line Detail and CreatedMs. Published
at birth: the word is for the production broker, where staging
vocabulary may not run. No axioms. Runtime, indexes and published
pins regenerated.

## 2026-11-04 — gw.g.node.class 001: TimeCoordinator and Flo (`d18a645`)

**Why.** The live hw1 registry holds `hw1.time` with class
`TimeCoordinator`, a value the enum did not list, and the FLO is a GNode
with the same shape: a Logical row an LTN finds by walking the forest
from itself up to the universe root (the registry spec's clock rule).
`g.node.gt` keeps `GNodeClass` an open string for other registries; the
enum is GridWorks' own list, and gwbase vendors it so every GridWorks
GNode declares its class from it. gwbase ships published-only from
`main`, so the version is promoted in the same commit.

**What.** `definitions/enums/gw.g.node.class/001.yaml` appends
`TimeCoordinator` and `Flo` with value descriptions; the registry entry,
promoted with `sema promote` (status, hash pin, public index); the
runtime and indexes regenerated.

## 2026-11-04 — pyright joins ci.sh (`3e878dd`)

**Why.** The fleet's `ci.sh` files run pyright; sema's ran ruff and the
tests only, and mypy here is the snapshot lint's tool for the generated
runtime, not a gate on the hand-written code. On the generator, the
tools and the tests pyright found 34 real errors: a registry dict typed
as `object`, list and tuple returns that did not match their
annotations, `Path` passed where `str` was declared, two codec decodes
read without narrowing, a test building a `TypeContext` from a
`SimpleNamespace`, and an unchecked module spec.

**What.** `[tool.pyright]` checks `src` and `tests` and excludes
`src/sema/runtime`; `ci.sh` gains the step; pyright joins the dev
group. The exclusion stays until OPS-651 makes the generator emit
pyright-clean classes: today every generated class fails
`reportIncompatibleVariableOverride` twice, on `type_name` and
`version`, 662 errors that only a generator change clears.

## 2026-11-03 — slow.contract.rejection is published (`71df72a`)

**Why.** The scada has sent the word to its LTN since 2026-09-09 and the
deployed fleet runs that code, so the word is in production use while the
registry still calls it staging. The journal only vendors published words,
so it could not journal the refusals until the status caught up.

**What.** `sema promote slow.contract.rejection 000`: the status flip, the
hash pin and the regenerated public index. Its closure (three formats and
`gw.dispatch.refusal.reason` 000) was already published.

## 2026-11-03 — Fail a published-only snapshot that drops a staging-only seed word (`e2a2b7d`, PR 36; also deletes src/sema/interfaces/api)

**Why.** Five files from the 2025 reorg that nothing imports and that
read the registry from a path that has not existed since: a web form for
picking types, an HTML types table, a GET schema server with no validate
route, and a Dockerfile for an API and a UI never built. The snapshot
seed and `sema snapshot` replaced the first two; the schemas host is
static files, and the validate route is one function over
`sema.runtime.validate` when the host exists. The folder only showed up as
ruff findings for `./ci.sh` to work around.

**What.** The folder goes, `fastapi` and `uvicorn` leave the
dependencies (their only other mentions are docstrings on `GwStrEnum`),
the lock regenerates. On the same branch as the published-only refusal
and `./ci.sh`, which no longer needs the stubs.

## 2026-11-02 — publish the flo-001 versions (`1f6c096`, OPS-654)

**Why.** The LTN sends every `flo.params` to its scada, and a staging
word never crosses the production broker. The 001 pair is settled: the
layer count is the whole modeled store's (approach A, agreed with
Thomas), and bruce's service maps the sensor-position thermoclines onto
it. Publishing lets oak roll onto the branch that speaks 001.

**What.** `sema promote` bottom-up: `flo.tuning.bruce` 001, then
`flo.params` 001. Status flipped, content-hash pins recorded, public
registry index regenerated, nothing else. `gw.operational.params` stays
staging.

## 2026-11-02 — flo.tuning.bruce 001 NumLayers, flo.params 001 (staging) (`7a2982f`, OPS-654)

**Why.** bruce's store model has its own resolution: the layer count it
divides the store into is the optimizer's choice, and the thermoclines
in `flo.params` are stated in the house's sensor positions. Today the
service couples the two by setting the layer count to TanksModeled times
TempSensorsPerTank, and a hack in the bruce params rescales the
thermoclines instead. Putting the layer count in the tuning word lets the
service do the sensor-to-layer mapping once, at the boundary, and the
hack goes away. `TempSensorsPerTank` stays in `flo.params`: it is a house
fact and the unit of the thermoclines.

**What.** `flo.tuning.bruce` 001 (staging) adds required `NumLayers`
(`positive.int`). `flo.params` 001 (staging) only repoints the Tuning
oneOf at it, because 000 is published and names the tuning version. The
000 to 001 upgrade of a request assigns NumLayers as TanksModeled times
TempSensorsPerTank, what a 000 request modeled; a lone 000 tuning refuses
with `UpgradeRequiresContext`. `gw.operational.params` 000, staging and edited in place, repoints its
FloTuning oneOf at tuning 001, so a house's ops params state the layer
count the LTN copies into each request. Axiom templates copied
unchanged, runtime regenerated, indexes rebuilt, the hand tests moved to
001, two upgrade tests added.

## 2026-11-02 — new axiom about when the bruce optimizer can run (`fe60b58`, OPS-392)

**Why.** A FLO is a model of the plant as operated, so the ops word's
FloTuning has to be admissible for its FamilyParams. `flo.tuning.bruce`
models one heat pump charging one stratified store; a House0 Siegenthaler
loop under `LwtControl` targets its own leaving temperature, which is not
that plant, and nothing stated the pairing was wrong.

**What.** `gw.operational.params` 000 (staging, edited in place) gets
axiom 7 `FloTuningAdmitsFamily`, clause a: bruce on a House0 family
excludes `SiegLoopStrategy` LwtControl. Runtime regenerated from the
axiom template, mutation test added, indexes rebuilt. The Nolan row
(alice only until the Nolan scada has a leaf ally) waits: the simulated
spruce runs bruce in tests today.

## 2026-11-01 — ltn <-> flo <-> optimizer  words, gw.weather.forecast 002, water store tank facts (`03a949d`, OPS-392)

**What:** the FLO boundary, one request and one reply, all 000 and
published. `flo.params` names the bidder, the step grid, the wholesale
and distribution price forecasts as separate lists, the weather lists
with the `WeatherForecastId` they came from, the store being modeled
(`SeasonalStorageMode`, `TanksModeled`, `GallonsPerTank`,
`TempSensorsPerTank`) and its state at the slot start, the heat pump and
COP facts, the price bounds, the previous slot's `flo.optimal.path` for
the stability penalty, and `Tuning`, a oneOf over `flo.tuning.bruce` and
`flo.tuning.alice` whose TypeName names the optimizer the house runs.
Axioms: equal per-step list lengths, thermoclines within the store,
BufferOnly models one tank, floor below ceiling, previous-run fields
together; on the bruce tuning, one RWT line per load bucket and
ascending buckets. `flo.tuning.alice` is the stub FLO's tuning, identity
only. `flo.optimal.path` states a step grid (`StartUnixS`,
`StepDurationMinutes`), the heat pump's average watts per step and the
store's watt-hours at each step end. `flo.recommendation` has
`BidderAlias`, `PqPairs` with their units, `OptimalPathList` linked to
`PqPairs` by index, and the FLO's provenance (`FloName`, `FloRepo`,
`FloGitCommit`); axioms: at least one pair, a path per pair, each path's
first step equals its pair's quantity in watts, pairs strictly descend in
price and do not fall in quantity, paths start together. The reply has
no market slot name and no sign convention.
`gw.weather.forecast` 002, published, adds required `ForecastUid`; the
001 upgrade refuses without context. `gw.water.store` 000, staging, gains
required `GallonsPerTank` and `TempSensorsPerTank`, with the hydronic
example and the three layout fixtures updated and the dependent layout
words' `created` moved forward. `gw.operational.params` 000, staging,
gains required `FloTuning` (the same oneOf) with axiom 6
`AliceHoldsDispatch`, and required `MarketMakerAlias` and
`MarketProductName` (enum `gw.market.product.name`); its `created` moves
after the tuning words; example and fixture are alice with the hold on,
bidding `rt60gate5` at `hw1.isone.me.versant.keene` on the
`us.me.millinocket.moose` bundle. Axiom and upgrade templates, mutation
tests, indexes, pins, runtime regenerated.

**Why:** one request word for every FLO, because each per-run field is a
fact about the house, its forecasts or its store, not an optimizer's
invention; only the tuning is the FLO's, so it is the word that names
the FLO. The request states facts and lets bruce derive its geometry, so
the FLO's "three model layers per sensor" lives in the FLO and an auditor
reads the storage mode in plain words. The two price components stay
separate because they have different sources and futures. The previous
run is a path, not three loose numbers. The FLO never sees the real-time
price: the reply is complete over prices, so the LTN reads the cleared
price's pair and takes the path at the same index, and the third FLO
call and the `flo.next.hour.plans` twin retire. Pairs descend from the
price ceiling because `bid` axiom 1 puts PriceMax first; with that, N
pairs partition the price domain and no implied "buy nothing" segment
exists. Power per step rather than energy because the market bids
average power and prices energy, so one number reads the same in every
market duration. The optimizer's question is how much electricity at
each price for this plant and these forecasts; which market the bid goes
to, its slot name and its sign convention are the bidder's facts, so the
reply drops them and the market vocabulary stays out of the service and
its repo. Pairing a reply with its request needs only the bidder alias
and the paths' start. The market maker and product move onto the ops
word so the LTN forms the slot name from its config rather than from a
settings default and a constant. Alice gives the FLO selector two
branches from day one and names a house held out of dispatch; axiom 6
makes a bid on an alice house a decode failure at scada boot rather than
a runtime surprise. The weather id lets a FLO run name the forecast
behind it so the run is reproducible. Tank gallons and sensors per tank
are layout facts the LTN hard-coded; the layout states them.

## 2026-10-29 — Add gw.commit.standing (`0116c4f`, OPS-622)

**What:** `gw.commit.standing` 000, a versioned enum: Unknown (default),
OnMainHead, BehindMain, OffMain, Dirty. `gw.house.summary` 002 adds
optional `ScadaCommitStanding` on it, with axiom 2: absent when
`ScadaCommit` is absent. Axiom templates, the 001→002 upgrade, a v002
fixture and tests; 000's upgrade now returns the 001 class, so its test
chains two upgrades. Both words promoted to published in the same squash,
bottom-up, pins recorded, so the web backend's api snapshot stays
published-only on `main`.

**Why:** the dashboard shows a green check for a scada on main's head
and the short hash otherwise. The backend asks GitHub where each
announced commit stands and sends the answer as data, so the browser
renders a standing rather than comparing hashes itself. Unknown is the
default because an unrecognized standing asserts nothing.

## 2026-10-29 — gw.command.interface 001 and scada.control.capabilities 003: AdminMayTake (`37c124e`, OPS-613)

**What:** `gw.command.interface` 001 adds the required boolean
`AdminMayTake`; `scada.control.capabilities` 003 moves its
interfaces to 001 and its cover axiom admits an owned relay whose
interface has `AdminMayTake` true, with clause c tying the flag to a
relay node. Upgrade and axiom templates, regenerated runtime, mutation
tests for both new versions. Both are published in the same commit,
bottom-up, with their content-hash pins.

**Why:** the admin panel builds a row's buttons from the interface
entries, and the cover rule gave an owned relay none, so the secondary
circulator under hp-boss could not be asked for from the panel. The flag
is the declared exception: the scada lists the circulator's interface
while hp-boss still owns it, and the panel offers the relay pair without
knowing the plant. Both prior versions are published, so each change is
a new version.

## 2026-10-29 — gw.house.summary 001 names the scada's commit (`45b79da`, OPS-622)

`gw.house.summary` 001, published, adds the optional `ScadaCommit`
(`git.commit`): the commit the house's scada announced for its current
run with `gw.scada.commit`, absent for a scada that announced none, so
the dashboard's Houses table can show which code each house runs. The
000 to 001 upgrade adds nothing. The runtime test suite takes a 001
fixture, the dirty-suffix and short-hash cases and the upgrade. The
announcement's time is left out: the operating status already dates the
run.

## 2026-10-29 — Circulators in the layout words (OPS-628)

A layout declares its circulator pumps instead of a consumer inferring
them from node names. `gw.circulator.role` (versioned enum: `Unknown`,
`Dist`, `Primary`, `Store`, `Secondary`) and `gw.circulator` (the pump
node, its role, its running channel, and the optional flow, power and CT
channels and 0-10 V node; axiom `InputDeclared`: a power or a CT channel
is present; no relays) enter at staging. `gw.hydronic` gains the required
`Circulators` list and axiom `CirculatorDistinctness` (no two share a
pump node), edited in place as a staging word. Each layout word gets
`CirculatorRunningChannels`: every circulator's running channel is a
`circulator-running` derived channel reading the declared power or CT
input, which on `gw.house0.no.sieg` replaces the secondary-pump special
case (axiom 38). The `ThresholdW` clause leaves the axiom; the threshold
moves to the operational params in a later change. Fixtures for all three
layout words gain their circulator lists and running channels, with
mutation tests per clause.

## 2026-10-29 — adding typescript enum generation (OPS-622)

`src/sema/tools/ts_generation/formats.py` emits `formats.ts`, one zod
schema per format from the schema's own keywords with no per-format
template, plus `formats.test.ts` from each format's examples and
counterexamples; `FORMAT_REFINEMENTS` names the one rule keywords cannot
state (`market.slot.name`'s 300-second grid). `enums.py` emits one
file per enum version (newest plain, older `<Class><NNN>`) on the
generated `enums/semaEnum.ts` base, the counterpart of `gw_str_enum.py`:
an unknown value of the right primitive decodes to the version's
default, the wrong primitive is rejected, and an integer enum maps its
value-description names to its integers. A generated `enums.test.ts`
proves the rule for every enum;
`generate_runtime.py` runs the stages over a seed. `ts/` is the Node lane
(zod, Vitest, TypeScript, Prettier as the single source of style),
`ts/runtime/` the committed TypeScript runtime,
`scripts/regenerate_runtime_ts.sh` its regen, and
`tests/test_ts_generation.py` the whole-tree drift guard plus the
Vitest run. Nothing under `definitions/` changes. First stage of the emitter
that lets the browser vendor its snapshot as the Python consumers do.

## 2026-10-28 — The tank module's capture delta leaves the component word (`2c9625b`, dev, OPS-628)

`pico.tank.module.component.gt` 012 and `sim.pico.tank.module.component.gt`
001 (both staging, edited in place) drop `AsyncCaptureDeltaMicroVolts`:
how often a pico reports is an operational setting, so it is authored in
`gw.operational.params` on the depth's temperature channel in
CelsiusTimes100, and the scada translates it to the micro-volt threshold
the pico is told, matched at 130 °F. The ops word's `extended_description`
states the pair rule (one trigger per depth, the micro-volt channel states
no delta) and that the scada refuses a micro-volt delta at assembly; the
grouping of six channels into one pico is a layout fact, so the rule is an
assembly check, not an axiom. `tank.module.params` 210 is published and
keeps its micro-volt field. Registry `created` moves forward on the two
components and on the three staging layout words that depend on them;
runtime and public registry regenerated.

## 2026-10-27 — no.sieg requires secondary-pump-hack-relay under hp-boss (`6edd076`, jm/hack-relay, OPS-628)

**Why.** Elm's secondary pump feed still passes through the contacts of
the unwired primary-pump failsafe relay, so the scada must energize that
relay with the pump. The staging word states it in place: axiom 9a lists
`secondary-pump-hack-relay` with the plant relays and axiom 32 gives it
the handle `auto.hp-boss.secondary-pump-hack-relay`. The runtime axiom
template, the generated runtime and the vanilla fixture follow; two
tests reject a layout without it or with it outside hp-boss. No new
axiom.


## 2026-10-27 — no.sieg drops hp-idu (`10faa2b`, jm/arctic, OPS-628)

**What:** `gw.house0.no.sieg` 000 (staging, in place) stops naming
`hp-idu`: axiom 7 RequiredSensing without `hp-idu-pwr`; axiom 10
RequiredHeatpumpEquipment requires `hp-odu` alone; axiom 11 admits
`hp-odu` or `hp-ctrl-box` as the command node; axiom 31 joins on the
component `hp-odu` binds. `created` and the registry's `last_updated`
move to 2026-10-27T12:30Z. The axiom template, runtime, the axiom 7
mutation cases and the vanilla fixture (no `hp-idu` node, component or
power channel) follow. `gw1.device.type` 000:
the `ArcticMAHRW030ZA` description says two compressors in one outdoor
unit, no indoor unit and no indoor control box, the remote on/off dry
contact (CN33) on the unit.

**Why:** a home on this word has a heat exchanger between the heat pump
and the house (the secondary surface says so), so the heat pump is one
unit on the far side of it and the word has no indoor unit to name; a
required node and channel that can bind nothing would have forced a
disabled placeholder into every such layout. `primary-pump-pwr` stays required: elm keeps the
channel disabled until a CT goes on the unit's pump conductor.

## 2026-10-26 — gw.house0.no.sieg.family.params; the ops word admits it; the no.sieg word requires hp-watch (`049ed10`, OPS-628)

**What:** new word `gw.house0.no.sieg.family.params` 000 (staging):
KeepBufferFull and SeasonalStorageMode, all required, the House0 family
without a SiegLoopStrategy. `gw.operational.params` 000 (staging, in
place) takes it as a third FamilyParams branch, and axiom 4
PostureRelaysPerFamily gains clause d: on this family NoHeatingOrCooling
energizes exactly hp-failsafe-relay and aquastat-ctrl-relay.
`gw.house0.no.sieg` 000 (staging, in place) gains axiom 39 HpWatchNode,
worded as the Nolan word's. Templates, runtime, fixture (an hp-watch node
on the vanilla no.sieg home) and mutation tests for clause d and axiom
39 follow; `created` and `last_updated` move to 2026-10-26T23:30Z.

**Why:** the sieg-less House0 word shared House0FamilyParams, so a
sieg-less home named a SiegLoopStrategy nothing runs, and the scada's
hp-boss read it as a loop to wait for. The family now says only what the
plant has. hp-watch is required because hp-boss runs the secondary pump
from its sensed running state; a home on this word without the node
cannot run its pump.

## 2026-10-26 — add arctic device type (`79affff`, OPS-628)

**What:** `gw1.device.type` 000 (staging, edited in place) appends
`ArcticMAHRW030ZA`: the Arctic Heat Pumps R32 high-temperature monobloc,
model MAHRW 030ZA/(BEH2)-R32, compressor-bearing, category-level data on
its hp.device.type.gt record. `gw.house0.no.sieg` 000 (staging, edited in
place) axiom 38 requires `secondary-pump-running` with Strategy
`circulator-running` instead of `pump-running`; axiom template, runtime
and fixture follow. Runtime regenerated; suite green.

**Why:** elm's hp-odu component names this unit so hp-boss finds the
Arctic `HP_TRAITS` row at load and runs the secondary pump from
hp-watch sensing, as at spruce. The value is the make prefix plus the
base model number, the enum's convention for heat pumps; an Arctic
monobloc of another model gets its own value. The strategy is for the
circulator pumps: named `pump-running` it reads as the heat pump, which
gets its own strategy once the Arctic signature is measured.

## 2026-10-26 — gw.house0.no.sieg (`51c7893`, OPS-628)

**What:** `gw.house0.no.sieg` 000, staging, owner gridworks-energy: the
House0 word for a home with no Siegenthaler loop (elm, fir, oak), a copy
of `gw.house0.layout` 000 with the sieg surface neither required nor
mentioned: no `sieg-loop` command node, no SiegManifoldChannels axiom,
no `hp-loop-on-off-relay` or `hp-loop-keep-send-relay` in
RequiredActuators, ActuatorChannels or CommandNodeHandles, and
PrimaryFlowSource SHALL be Measured. RequiredActuators names
`secondary-pump-relay`, which hp-boss owns beside the call relay.
RequiredSensing adds `secondary-flow`, `secondary-lwt`, `secondary-ewt`
and `secondary-pump-pwr`, the Nolan names for the house side of a heat
exchanger. Axiom 38, SecondaryPumpRunningChannel, requires exactly one
DerivedChannel `secondary-pump-running` with Strategy `pump-running`,
input `["secondary-pump-pwr"]` (a PowerW DataChannel), Unitless output
and `Parameters.ThresholdW` a positive integer. 38 axioms numbered from
1; dependencies identical to the House0 word. `gw.nolan.layout` 000 and
the new word no longer name "SiegLoop" among the command-node
ActorClasses in ActuatorLeaves (both staging, edited in place, `created`
advanced). Axiom templates authored from the House0 one; runtime
regenerated (`GwHouse0NoSieg`; the regen also brings `gw_channel_kind.py`
level with its definition, drift the committed runtime had); indexes
rebuilt. Mutation tests under `tests/runtime/gw_house0_no_sieg/` mirror
the House0 ones on a fixture derived from the House0 vanilla fixture:
sieg nodes and channels out, the BTU pico kept as `secondary-btu`,
`primary-flow` measured, a `secondary-pump-relay` under hp-boss, the
pump node, its power channel and the derived channel.
`tests/test_snapshot_cli.py` chooses a staging type version from the
registry at test time instead of assuming the template seed names one;
the template-seed test asserts a published closure has no dev-only
markers, and a new test covers the markers on a staging closure.

**Why:** elm comes back this fall on an Arctic R32 monobloc through a
plate heat exchanger, so the house side has a secondary pump and no sieg
loop at all; fir and oak are authored today as House0 with a fake sieg
surface, and this word lets a sieg-less home say what it is. The word
does not forbid sieg names, because a layout word states what a plant
has, and the House0 word already means has-a-loop; for the same reason
neither sieg-less word mentions the loop's actor class, even in a shared
definition. A plant with a heat exchanger is observed on both sides, and
the names match Nolan so one BTU-meter pattern serves both families.
`secondary-pump-running` is the pump's heat-call: whether the pump
answered its relay becomes a layout fact the actors read, computed by the
derived generator from the power reading, with the BTU meter's CT to join
as an input once one reads correctly. The snapshot tests had assumed
`synced.readings.bundle:003` was staging; it published on 2026-10-22 and
the three tests failed from then on.

## 2026-10-25 — gw.channel.kind and gw.house.control.mode (`7b9fe15`, OPS-542)

**What:** two versioned string enums at `000`, published, owner
gridworks-energy, default `Unknown`. `gw.channel.kind` names what kind of
thing a reading channel records, by the declaring list: DataChannel and
DerivedChannel (the layout's lists; a derived channel is of
`derived.channel.gt` from layout.lite 007 and of `synth.channel.gt`
before it, one value for both), StateMachine (the layout's
`gw.state.machine`), and the journal service's own HeatCallSynth,
WeatherForecast (the first slice of the forecast a house's scada fetched,
one value per forecast), WeatherObserved (an observed series a weather
GNode declares as a `gw.weather.channel.gt`, one quantity at one station
in the record's unit) and FloParams. `gw.house.control.mode` is who
decides what a house's plant does: LocalControl, Ltn, Admin, a projection
across the scada's top-level machines. Runtime regenerated and indexes
rebuilt; the regen also adds `LayoutLite` (013) to
`GwHouseSummary.layout`, drift the committed runtime had against the
registry. `published_hashes.yaml` is pinned for the two, and the rewrite
also pins seven published enums that had no pin (`gw.dashboard.role`,
`gw.dispatch.refusal.reason`, `gw.standby.posture`, `gw.top.state`,
`gw1.nolan.lc.buffer.only.state`, `gw1.service.mode`,
`gw2.lc.top.state`). The words were staged first and published in the
same commit after the gate: the journalkeeper branch run as production
code against the renamed `tsdb_tap` on the tap broker (2026-10-25,
20:21–21:00 UTC), forty reports resolved through the renamed rows with no
duplicate row opened, the 21:00 kmlt observation written to the observed
rows. Five failures in `tests/runtime` and `tests/test_snapshot_cli.py`
fail on clean `dev` too and are unrelated.

**Why:** the journal's `reading_channels.channel_type` holds three sema
TypeNames and one marker, `gjk.pseudo`, that covers four different things
the journalkeeper invents, so a reader tells a state-machine row by
exclusion (a unit type outside the unit vocabularies) and a heat-call row
by substring; the kind is a fact the writer knows and the reader needs
declared. The observed weather rows had no kind at all: the forecast value
is for the legacy per-house series, and the observed series is the ground
truth forecasts are scored against. The browser's top state strip shows
LocalControl, LTN and Admin, a projection across two machines
(`gw.top.state`, `gw1.main.auto.state`) it rebuilds by name; the mode
becomes a word the backend derives and sends (OPS-542).

## 2026-10-22 — publish operating.state.sequence and synced.readings.bundle (`2272873`, OPS-473)

web-backend `main`'s synced-readings router reads both words, and its
snapshot is published-only, so the API on web-api2 could not import
them after the retire-installations deploy. Every other dependency of
the two was already published; they are promoted bottom-up.
`synced.readings.bundle` is Joe's word, promoted on his behalf to
restore production.

## 2026-10-22 — publish gw.dashboard.role and gw.house.summary (`36dd41c`, OPS-473)

The dashboard summaries move to web-backend's `main`, whose snapshot test
admits published words only, so the summary word and the role enum it
depends on are promoted first, bottom-up. The rest of the summary word's
closure (`gw.house.operating.status`, `layout.lite` 011 through 013, the
formats) was already published.

## 2026-10-22 — gw.house.summary accepts layout.lite 013 (`ad52942`, OPS-473)

`Layout` in `gw.house.summary/000` is a union of `layout.lite` 011, 012
and 013, so a house whose scada sends the published 013 keeps its layout
in the dashboard summaries. The word is staging, so the union widens in
place and `created` moves to the revision time: the registry requires a
version to be no older than any word it depends on, and 013 is newer
than the summary word was. registry/structure.md now states that rule
for draft and staging words (`created` is the latest revision time until
publication); it had said first-added time, which types.md's ordering
rule and practice both contradicted.

## 2026-10-22 — publish layout.lite 013 with its closure (`4ff5377`, OPS-392)

Twenty-four words go staging to published, bottom-up with `sema promote`:
the closure of `layout.lite:013` (`gw.state.machine:000`,
`spaceheat.node.gt:303`, `gw1.actor.class:014`, `data.channel.gt:004`,
`derived.channel.gt:003`, `gw1.unit.quantity.projection:001`,
`spaceheat.telemetry.quantity.projection:001`) and the six other words
a branch scada emits with their closures (`scada.control.capabilities:002`,
`new.command.tree:003`, `gw.house.operating.status:000`,
`slow.contract.heartbeat:002`, `ta.deed:000`, `gw.scada.commit:000`,
pulling in `gw.dispatch.refusal.reason`, `gw.standby.posture`,
`gw.top.state`, `gw1.service.mode` and `ta.validation.state`), plus the
five state enums a scada names in `StateMachines` that sit in no word's
closure (`gw2.lc.top.state`, `zone.call.source`, `valve.open.or.closed`,
`gw1.nolan.lc.buffer.only.state`, `spruce.hack.hp.state`): the
JournalKeeper decodes machine states against their values. A scada on
`jm/spruce-unlimbo` then speaks only published words to the JournalKeeper
on the production broker. `gw.operational.params/000`
stays staging: 013 has no `$ref` into it and it is about to change.
The diff is the promotion record: the status flips, the hash pins, the
public registry index. Three tests used the live registry as a fixture
with `layout.lite` 013 as its staging example; they move to
`pico.tank.module.component.gt` (012 staging), and the template seed
lists `synced.readings.bundle:003` outright so the published-only
refusal still has a staging word to name.

## 2026-10-22 — add some more state machine enums (`a6af0af`, OPS-392)

`aquastat.control.state`, `heat.pump.control`, `primary.pump.control`,
`store.flow.relay` and `hp.loop.keep.send` join the registry as literal
enums, born published: every unlimbo scada declares them in
`layout.lite/013` `StateMachines`, the fleet has sent their values in
`report.event` state lists since the relays went in, and a literal enum
never changes, so there is nothing for staging to hold open. Values and
spelling are gwsproto's; the default of each is the position the relay
rests in de-energized, the fail-safe state a consumer can act on when it
meets a value it does not know. With these, every enum the scada declares
in `StateMachines` resolves in the registry. The matching event enums
(`change.aquastat.control` and kin) are still absent; `relay.actor.config`
names them in `EventType`.

## 2026-10-22 — publishing layout.lite v013 (`67f575c`, OPS-392)

`layout.lite/013` gains `StateMachines`, one `gw.state.machine` per
machine a running scada hosts: the hosting node's `Name`, the state enum
and its version. Reports name a machine by `MachineHandle`, the boss
chain, which moves when the tree changes; the node `Name` is the handle's
last dotted segment and the stable key. No wire message sends an enum
version today, so consumers store list indices against an unversioned
vendored enum. No `.gt`: a declaration inside a projection, not a table
row. `sema.version` is the three-digit version format the declaration
needs; born published since formats never stage. 013 takes the list in
this commit, required, with axiom 5 (every `NodeName` an `ShNodes.Name`,
no two entries on one node); its `created` moves to this edit because a
version's stamp is no earlier than its dependencies'.

`TankModuleComponents`, `FlowModuleComponents` and `TMap` leave 013 in
the same edit, with their four structural dependencies. No consumer
reads them off the projection: the JournalKeeper finds pico-backed
nodes by actor class in `ShNodes`, the LTN reads channels and the
store-tank count, the dashboard reads neither, and the branch scada
already sends no `TMap`. The hardware layout is the source for pico
components and calibration. With them gone, 013's closure no longer
reaches the three pico component words or the calibration pair, so
they stay staging. The axiom 5 template also gains the
`@model_validator` decorator it was missing, so the runtime now runs
it. `I2cRelayComponent` leaves too: the relay component is read off the
hardware layout, the projection has no reader, and its two staging
words (`i2c.multichannel.dt.relay.component.gt:004`,
`relay.actor.config:003`) drop out of the closure. `KeepBufferFull`, `Ha1Params` and `TotalStoreTanks` leave with
them: operational parameters are not layout, the LTN is their only
reader and gets them from its own settings and its own hardware layout
until it holds the ops word, and a Nolan layout with no store tanks
cannot fill a positive tank count. 013 now refs `spaceheat.node.gt`,
`data.channel.gt`, `derived.channel.gt` and `gw.state.machine` only.
`MessageCreatedMs` becomes `CreatedMs`, the default sender-clock name
(sema-CLAUDE "Registry rules"), since 013 is the word's natural next
version.
The promotions are the next commit.

## 2026-10-21 — Secondary pump commanded by hp boss in nolan (`a5f9cdb`)

**What:** `gw.nolan.layout` 000 (staging, in place) axiom 30
CommandNodeHandles pins `secondary-pump-relay` to
`auto.hp-boss.secondary-pump-relay`; the axiom template, the runtime and
the vanilla fixture follow, with a counterexample test for the relay
declared flat.

**Why:** at spruce on 2026-10-18 the heat pump restarted under admin with
the secondary pump off and ran six minutes into a loop with no sink,
because the pump floated with the tree and only local control drove it.
The pump belongs to the heat pump whoever holds the tree, so hp-boss owns
its relay as it owns the call relay. Only layouts with a heat exchanger
have a secondary pump; House0 has none and its word is unchanged. The iso
and charge valves stay floating: the admin panel keeps the iso open.

## 2026-10-21 — Samsung hydrokit pair in gw1.device.type (`65f489b` on `jm/fir-samsung-device-type`)

**What:** `gw1.device.type` 000 (staging, in place) gains
`SamsungAM048TXMDCH` (outdoor unit) and `SamsungAM048CNBFCB` (indoor
Hydro Kit); runtime enum regenerated.

**Why:** fir runs a Samsung Hydrokit, and `fir_gen.py` declared the LG
pair that beech and oak have because the make and model were never
recorded. The scada's heat-pump signatures read the make off the device
type, so fir's data must not pool with the LG set. Names follow the
existing pattern: make prefix plus the nameplate designation verbatim.
The scada and tlayouts snapshot regens and the fir gen correction
follow in their own repos.

## 2026-10-21 — Add gw.house.summary for backend -> frontend (`f8a5e50` on `jm/house-summary`)

**What:** `gw.house.summary` 000, staging, owner gridworks-energy: one
house as a dashboard login sees it (`Role`, `TaGNodeId`, `GNodeAlias`,
`DisplayName`, `Layout` as a `oneOf` over `layout.lite` 011 and 012,
`OperatingStatus` as a nested `gw.house.operating.status`,
`LatestSnapshotTime`, the longest-running zone pair under axiom 1,
`SendTimeMs`); its axiom template and seven runtime tests.
`gw.dashboard.role` 000, versioned enum: `Admin`, `Owner`, `Viewer`,
default `Viewer`. `gw.house.operating.status` 000 (staging, edited in
place) renames `UnixMs` to `CreatedMs` in the schema, both examples and
the registry summary. Runtime regenerated.

**Why:** the dashboard is a separate app from the web backend, so the
summaries response is an inter-app boundary and takes a word rather
than a hand-built pydantic model (OPS-473). The summary nests the
operating status because the concept of a system mode is retired with
layout.lite 013; the status word is the one source of a house's
high-level state. The time fields follow the sender-time rule in
sema-CLAUDE: the status records a state change and may later be stored
and re-sent, so it says `CreatedMs`; the summary is reassembled per
request, so it says `SendTimeMs`. Both new words promote after the dev
run.

## 2026-10-20 — add layout.bundle 000 (staging) (`c997534` on `jm/layout-bundle`)

**What:** `layout.bundle` 000, staging: a set of terminal-asset layouts
sent together with the sender's clock, the layout twin of
`g.node.forest`. `Layouts` is a `oneOf` union of the `layout.lite`
versions the deployed fleet sends, 011 and 012; `SendTimeMs` is the
sender-time standard; `Proof` is the optional distributed-authority
seam. One axiom with its runtime template: each `FromGNodeAlias` appears
once in a bundle.

**Why:** gjk is getting a `layouts` projection table, one current row
per terminal asset, written the way `g_nodes` is written from the
forest. The bundle is the word the terminalasset registry sends when it
exists, and the scada sends as its confirmation once the full layout
words are published; its next version widens the union to those words.
Staging until `layout.lite` 013 is finalized and the union is settled.

## 2026-10-20 — add gw.stopgap.price.forecast (`bb9b7eb`)

**What:** `gw.stopgap.price.forecast` 000, published: the hourly price
forecast the stopgap price-forecast service serves to the LTN. Parallel
`HourStartS`, `LmpList` and `DistList` lists under the names the LTN
reads today, so the LTN code stands, plus `PNodeAlias` and `TariffAlias`
so a consumer can check it is on the forecast's node and tariff. Three
axioms with mutation tests: equal list lengths, hours strictly
increasing, forecast created before the first hour.

**Why:** the price service the FLOs read went with the PriceDb box; the
stopgap that replaces it this heating season speaks sema at its one
boundary from day one. Published rather than staging so the service
vendors an ordinary snapshot. Named stopgap because the real
price-forecast word (OPS-437) replaces it and nothing else may depend on
it. OPS-610.

## 2026-10-19 — adding LtnSilent and ScadaSilent to gw.house.alert.kind (`2ad3180`)

**What:** `gw.house.alert.kind` 001 adds `ScadaSilent` and `LtnSilent`;
`NoData` is the case where both the scada and its LTN are speaking and no
reports arrive. `gw.alert` 001 is 000 with its `Kind` on enum 001, so the
new kinds go on the wire. Both are promoted to published in the same
commit, bottom-up, since the alerter ships on `gw.alert` and a box runs a
published-only snapshot.

**Why:** the alerter's no-data rule tells the three causes apart and was
writing the cause into the alert's Summary as prose, then parsing it back
off the opening words to see whether it had moved. The cause is
enum-shaped. With three kinds the tap can show it as `[ShortAlias]
[Kind]` and the rule looks it up instead of scraping it.

## 2026-10-18 — promiting the new weather station words (OPS-597, `05a6f1c`)

**What:** `sema promote` bottom-up over the ten staging weather words:
`gw.weather.station.gt` 000, `channel.gt` 002, `location.gt` 001,
`observation.reading` 000, `observation` 001, `forecast.series` 000,
`forecast` 001, `forecast.binding` 000, `forecast.bundle.gt` 002,
`create.cmd` 002. The diff is the flipped status lines, the hash pins
and the regenerated public registry index.

**Why:** the weather service and the journalkeeper ship on these
words, and both are production services whose snapshots must be
publication-grade.

## 2026-10-18 — Examples for the alerter's words from the first live NoData (OPS-605, `d17a6af`)

**What:** `gw.alert` 000, `gw.hack.alert.silences` 000,
`gw.opsgenie.alert.create` 000 and `gw.opsgenie.alert.close` 000 get
`examples:` blocks. The `gw.alert` examples are the oak Firing and
Resolved records of 2026-10-15 as the journal has them, the Resolved
with its Evidence cut to one channel; the silences example is the
alerter's own broadcast; the two Opsgenie words are the oak Firing and
Resolved put through the alerter's mapping, with a placeholder team id.
The four published hash pins are rewritten; nothing else in the files
changes.

**Why:** the alerter executor's vectors of kind example point at these
words and none had one. Adding an example to a published version is
permitted (registry/types.md "Permitted Changes"); the pin rewrite is
the sanctioned path for it and this diff is its record.

## 2026-10-18 — Ruff clean: tests and tools formatted, generator imports typing names by use (`96c6a2b`)

**What:** `ruff format` and `ruff check --fix` over `tests/` and the
hand-written `src/sema/tools` and `src/sema/interfaces` modules; one
unused local removed by hand. The runtime generator now adds `Self` and
`Any` to a generated module's typing import only when the template uses
them as names (`Self` as a word, `Any` in annotation position), so an
axiom named NoSelfLoop no longer imports `Self` and an upgrade template
that annotates `dict[str, Any]` gets its import; two generated modules
change accordingly.

**Why:** the suite was green with ruff red, which the umbrella CI rule
treats as a failing gate; the generator's substring checks were the
source of the two generated-file findings, so the fix is at the source
and the regenerated runtime stays zero-diff.

## 2026-10-18 — Station words: gw.weather.station.gt 000, channel 002, location 001, observation 001 and the lowercase.token format (`edbaa4d`)

**What:** a new `gw.weather.station.gt` 000 (alias, display name,
coordinates, optional ICAO / GHCN / Weather Underground ids, Start, Id);
`gw.weather.channel.gt` 002 names its station instead of its location;
`gw.weather.location.gt` 001 is purely the place and types Timezone as
`iana.timezone.str`; `gw.weather.observation` 001 is a station's reading
list (`gw.weather.observation.reading` 000); `gw.weather.forecast.bundle.gt`
002 drops its station-location axiom; `gw.weather.create.cmd` 002 binds
the new versions. A new published format `lowercase.token` (one lowercase
alphanumeric segment) types the station alias. Upgrades from channel 001
and observation 000 refuse: the old records do not name a station.

**Why:** the instrument is the identity behind an observed series, and
the location word conflated place with instrument. A station alias with
no separator is the first segment of every channel name on it, so
station aliases and bundle names (location plus one segment) cannot
collide, and a station far from the place it serves (Old Town for
Millinocket irradiance) needs no location prefix that would misplace it.
The station-to-place pairing is the bundle's, checked by the service.

## 2026-10-17 — report.event 003 -> 004 upgrade propagates the report's id and created time (`23459d2`)

**What:** the hand-written upgrade template for `report.event` 003 → 004
sets `MessageId` from `Report.Id` and `TimeCreatedMs` from
`Report.MessageCreatedMs` before validating as 004; the runtime is
regenerated; a live spruce `report.event/003` (2026-10-17) joins the
report.event fixtures with a test that it upgrades.

**Why:** 004 reinstates the ReportIdentityPropagation and
ReportCreatedTimePropagation axioms that 003 had dropped, so a 003 whose
ids differ from its report's cannot pass 004 validation on a version
bump alone; the upgrade has to rewrite the two fields whose meaning
changed, as the spec's upgrade discipline requires. The 003 registry
example happens to satisfy both axioms, so the snapshot round-trip gate
never saw the case; spruce sends it on every report, and any consumer
decoding with the codec's default auto-upgrade rejected every spruce
report.event (found while materialising the alerter's first trace).

## 2026-10-17 — improving the weather forecast structures (`63f9382`)

`gw.weather.forecast` 001 and `gw.weather.forecast.bundle.gt` 002 as lists: the bundle declares its series.

What: `gw.weather.forecast` 001 replaces its fixed temperature, wind
and irradiance fields with `SeriesList`, an array of the new
`gw.weather.forecast.series` 000 (ChannelName, Quantity, Values,
Fidelity, SourceUpdatedTime); `gw.weather.forecast.bundle.gt` 002
replaces its three fixed channel pairs with `BindingList`, an array of
the new `gw.weather.forecast.binding` 000 (a forecast channel with the
observed channel it targets). Both staging words are edited in place
and restamped, with `gw.weather.create.cmd` 002 restamped behind the
bundle; the axioms restate over the lists (one series per quantity
replaces the fixed quantity targeting), each with a mutation test.
Why: a forecast is a bundle of streams, and which streams it holds is
a fact of the bundle a subscriber designates, not of the message
schema, so a temperature-and-wind bundle and a bundle with irradiance
speak the same word. The earlier publish of the fixed-field shape
(`48eda7e`, 2026-10-17) was reset before it reached `main`. No
temperature is mandatory: a consumer that needs one checks the
bundle it designates. The binding word is not `.gt`: it is the
bundle's membership in the weather DB, not a table of its own.

## 2026-10-16 — snapshot: published-only means published versions; a seed passes over staging versions instead of failing on them (`64f110e`, merged to `dev` as `2c982b7`)

What: in a published-only `sema snapshot prepare` (no `--allow-staged`),
a seed target with `include_all_versions` expands to the word's
published versions and a bare target to its latest published version;
staging versions are passed over. An explicitly listed staging version
still fails the build, as does any staging word a closure reaches. With
`--allow-staged` the expansion is unchanged. The spec sentence is in
`spec/snapshot.md` "Published-only by default"; the seed template says
the same.

Why: a consumer that ships to production keeps a published-only seed
and never edits it at promotion time. Before this, a seed that reached a
staging version failed outright, so the gridworks-web-backend snapshots
were built with `--allow-staged` and web-api2 ran a staging snapshot,
which the spec forbids outside dev brokers.

## 2026-10-15 — Stage gw.weather.forecast 001, gw.weather.forecast.bundle.gt 002 and gw.weather.create.cmd 002: a solar irradiance series with per-series fidelity (`26e1456`)

**What:** three staging versions. `gw.weather.forecast` 001 replaces
the single Fidelity with TempFidelity, WindSpeedFidelity and
IrradianceFidelity and adds IrradianceChannelName, IrradianceValues and
IrradianceSourceUpdatedTime; its four axioms extend to the third
series. `gw.weather.forecast.bundle.gt` 002 adds the required
IrradianceForecastChannel and IrradianceObservationChannel pair and
extends its five cross-channel axioms to it. `gw.weather.create.cmd`
002 binds bundle 002 in its Record oneOf. The forecast and bundle
upgrades refuse with the context-required error, since the old
instances have no irradiance to bring forward; the create command lifts
a bundle Record through the bundle's own upgrade. Indexes and runtime
regenerated.

**Why:** the LTN's house load model has a solar term and nothing in the
fleet supplies it. NWS gridpoint has no irradiance, so the series comes
from a second forecaster (Open-Meteo, model pinned) inside the one
Millinocket bundle. Two upstreams fail independently, so one Fidelity
per message cannot be true for both series; each series now declares
its own rung. A required third pair rather than an optional one or a
list: the 000 message and 001 bundle keep serving the old bundle
through the transition, and a list is the shape a fourth quantity asks
for. Published after a dev sample runs.

## 2026-10-15 — data.channel.gt 004 and spaceheat.telemetry.quantity.projection 001 on gw1.quantity 003; the scada's words no longer reach quantity 000 (`86e041c`)

**What:** `spaceheat.telemetry.quantity.projection` 001 and
`data.channel.gt` 004, both staging, each identical to its predecessor
except `Quantity` is `gw1.quantity` 003 and the channel's
TelemetryQuantityConsistency axiom names projection 001. The five
staging dependents of `data.channel.gt` 003 rebind in place to 004:
`gw.readings` 001, `scada.control.capabilities` 002, `layout.lite`
013, `gw.house0.layout` 000, `gw.nolan.layout` 000; their `created`
stamps move to the new versions' stamp so dependency order holds. The
upgrade bodies that build those versions lift nested data channels
through `.upgrade()` (`gw.readings` 000→001, `scada.control.capabilities`
001→002), and their summaries say so. Runtime fixtures with nested
channels follow, `data.channel.gt` gains a v003 fixture, and projection
000 gets the `examples` block a superseded version must carry, with its
published hash re-pinned for that one sanctioned reason.

**Why:** a scada speaks one version of each word, and its snapshot still
held `gw1.quantity` at 000 beside 003 because these two published words
bound 000. With them on 003 the scada's conformance test can require an
empty multi-version set instead of recording the exception.


## 2026-10-15 — Publish gw.hack.alert.silences 000: the houses an alerting service is not paging (`8d0f793`)

**What:** one type, `gw.hack.alert.silences` 000, published directly:
`Src` and `SilencedGNodeAliases`, a list of `left.right.dot` terminal
asset aliases, with one axiom (every alias ends in `.ta`) and its
runtime template, fixture and mutation test. Registry entry, indexes,
runtime and the published-hash pin regenerated.

**Why:** elm is weeks into a heat pump install and the broker-alerter
(OPS-545) would page it the moment its tap goes live; the registry's
Suspended status is the wrong tool for a house in service, and the
legacy gwalert's quiet is a hard-coded short-name list plus silence by
absence. The alerter needs a sema-typed, journaled, visible list of
houses it is not paging (OPS-598). The word is a whole-list snapshot
with no reason, span or id, and the `gw.hack` prefix and extended
description say it is a stop gap until an alert manager service owns
silencing. Published rather than staged because the alerts box runs a
published-only snapshot on hw1.

## 2026-10-15 — Publish gw1.unit 003, gw1.quantity 003 and the weather words on them; rebind the unit/quantity line through layout.lite (`1c7d905`)

**What:** `gw1.unit` 003 adds `WattsPerSquareMeter`, `MilesPerHourX10`
and `FahrenheitX10`, with an extended description stating the scale
convention (one decimal finer than the best source's accuracy), marking
`MilesPerHourX1000` legacy and `KilowattHoursX1000` / `DollarsX1000`
planned obsolete; `gw1.quantity` 003 adds `Irradiance` and `Currency`.
Both published. On them: `gw.weather.channel.gt` 001 (Quantity and Unit
at 003), `gw.weather.forecast.bundle.gt` 001 (observation channels at
channel.gt 001), `gw.weather.create.cmd` 001 rebound in place to both,
and `gw.weather.seasonal.template.gt` 000, all promoted to published with
their hash pins. New staging versions: `gw1.unit.quantity.projection` 001
(table gains the six units 002 and 003 added), `derived.channel.gt` 003,
`gw.readings` 001. Staging words rebound in place: `gw.house0.layout` 000
and `gw.nolan.layout` 000 to `derived.channel.gt` 003 and `gw1.quantity`
003; `layout.lite` 013 to `derived.channel.gt` 003 and
`gw1.tank.temp.calibration.map` 001; `synced.readings.bundle` 003 axiom 5
to `gw1.unit` 003. `gw.readings` 000 gains the example a superseded
version must carry. **Why:** the scada speaks one version of each word,
and its snapshot held `gw1.unit` and `gw1.quantity` at three versions
each because the 002 bump for the weather words never reached the
projection, the derived channel or the layouts. Solar irradiance needs a
unit, so the rebind rides the 003 line instead of 002, and the weather
words move to it so the scada's closure holds one version. The two new
units follow the scale convention from measured source accuracy (ASOS
wind ±2 kt in whole knots; ASOS temperature 0.9 F RMSE delivered in
whole degrees). `Currency` exists because the projection table must map
every unit and `DollarsX1000` had no quantity. The seasonal template was
already in use by the weather service, so it is published with the rest.

## 2026-10-14 — Publish the eight pico words (`88fac01`)

**What:** `pico.reset.cause` 000, `pico.heartbeat` 000,
`multichannel.snapshot` 000, `microvolts` 100, `new.code` 100, `new.pico`
100, `async.btu.params` 110 and `tank.module.params` 210 go staging →
published, bottom-up, with their content-hash pins recorded and the
public registry index regenerated. Nothing else changes.

**Why:** Every one of the eight was posted by real boards on the bench
on 2026-10-14 (Pico W, W5500 RP2040, Wiznet Pico2) and validated through
the codec, the four shipped posts after a year on the wire; and a pico
in the field talks to a production scada, which may only speak published
words. The scada side that decodes `pico.heartbeat` and the 110/210
params is still to be built (OPS-532); anything it needs from these
words is a new version. OPS-595.

## 2026-10-14 — gw.nolan.layout drops SystemModelEnergyChannels (`275bb41`)

What: the staging word `gw.nolan.layout` 000 loses axiom 22
(SystemModelEnergyChannels), which required the `usable-energy` and
`required-energy` system-model derived channels; the numbers above it
keep their place. The registry entry drops the two energy-model words
from the word's axiom dependencies; the stashed-axiom note loses the
same requirement; the runtime, its axiom template, the runtime tests
and the indexes are regenerated in place.

Why: the layered energy models (`gw0.usable.energy.layered`,
`gw0.required.energy.layered`) are House0's, built on House0's store
and on-peak assumptions. A Nolan layout that declares them promises a
value nothing will send; the word now stays silent on them, and only
`gw.house0.layout` requires the pair.

## 2026-10-14 — The pico vocabulary: four shipped posts, the heartbeat, ReadTemps and MacAddress (`5950c2b`)

**What:** Six staging words and two in-place edits. The four posts the
fleet already sends, at the versions it sends them: `multichannel.snapshot`
000 (the btu meter's readings, `UnitList` typed as
`spaceheat.telemetry.name` 007), `microvolts` 100 (the tank module's
thermistor voltages), `new.code` 100 (the boot-time code-update request)
and `new.pico` 100 (the provisioner's announcement); axiom 1 on the two
list-bearing words is list-length consistency. New: `pico.heartbeat` 000
(`HwUid`, `UptimeS`, `ResetCause`) and the `pico.reset.cause` enum
(`Unknown`, `PowerOn`, `Watchdog`, `SelfReset`). In place on the staging
params words: `async.btu.params` 110 gains required `ReadTemps` and
`MacAddress`, its four temperature fields go optional under axiom 2
(present iff `ReadTemps`); `tank.module.params` 210 gains required
`MacAddress`. Upgrade docstrings, registry summaries, fixtures, axiom
templates and mutation tests move with them; indexes and runtime
regenerated.

**Why:** The shipped posts have gone over the wire for a year decoded by
hand-written gwsproto twins with no sema contract, and the next firmware
round adds the heartbeat, the flow-only GW101 and the MAC. The pico test
API in gridworks-pico validates every post against a sema snapshot, so
the vocabulary comes first and the hand-typed interim models there go.
OPS-595.

## 2026-10-14 — Axiom refusal is proved by mutation; counterexample fixtures go (`064300f`)

**What:** `tests/runtime/refusal.py` is a test-side helper: `example`,
`mutated`, `axioms` (numbers and clause labels read off the generated
class) and `assert_refused` (the codec refuses at the payload's own version
naming the axiom number as a whole number, and the clause label when
given). Every `tests/runtime/<word>/fixtures/axiom_*.json` becomes a
mutation of the word's example in the word's test file through it, and the
fixture folders go. Axiom bodies with labeled clauses name the clause in
their refusal (`Axiom 4 (ForecastNaming, clause a) failed:`), so the clause
check is real. `pyproject.toml` adds `pythonpath = ["."]` so test files
import the helper. The spec drops what nothing built: snapshot.md
"Counterexamples" and "Counterexample gate", the fixture-path paragraph in
type-semantics.md (clause labels stay, and a refusal SHOULD name its
clause), and the counterexample bullet in registry/types.md.

**Why:** a stored counterexample is a second copy of the example that
drifts from it, and nothing ever built the registry folder or the snapshot
gate the morning's spec commit described. Snapshots ship data, not test
code, and a consumer whose runtime is generated gains nothing from
re-proving the axiom bodies sema's own suite proves. A hand-written
implementation protecting itself is that implementation's concern.

## 2026-10-14 — Counterexample fixtures live in the registry and ship in snapshots (`8d9acf9`)

**What:** spec only. `authoring/type-semantics.md` gives every axiom clause a
counterexample fixture at
`definitions/counterexamples/<type.name>/<version>/axiom_<n>[_<label>].json`,
which the version's runtime MUST refuse naming that axiom. `snapshot.md`
adds a generated `counterexamples/` folder beside `samples/`, a build-time
counterexample gate (accepted, or refused for another reason, fails the
build), coverage in the samples report, and names counterexamples as the
second kind of data a consumer-side harness may run over.
`registry/types.md` permits adding a fixture to a published version, since
it sits outside the schema file and its hash.

**Why:** 160 type versions declare axioms; 30 have counterexamples in sema's
tests while the scada's hand-written twin tests hold 267. A negative
fixture belongs to the word, not to one consumer. Shipping them lets any
implementation not generated from the snapshot (gwsproto before the
proactor port, pico firmware, another language) prove it refuses what the
vocabulary refuses. Keeping a vendored snapshot unedited stays the drift
check's job, not this.

## 2026-10-14 — ha1.params v006 changed to match the wire (`c2fef3a`)

**What:** `ha1.params/006` requires HpMaxKwEl and the five Cop fields,
drops HpMaxKwTh, and loses the schema `default` on HpTurnOnMinutes; its
registry summary, hash pin and a 006 example follow. The 005 → 006 upgrade
refuses with `UpgradeRequiresContext` (HpMaxKwEl and the Cop fields are the
house's operational params, not derivable from a 005 instance). The
layout.lite 011 and 012 examples drop the embedded HpMaxKwTh and are
re-pinned. Runtime and indexes regenerated.

**Why:** the gwsproto twin is what has been publishing ha1.params since
before sema launched, and it always sends those six and never HpMaxKwTh;
the word was laxer than the wire. Under the bootstrap allowance (version
published before June 2026, wire data decides) the correction is in place
rather than a 007, which would have cascaded through layout.lite 011 to
013 and scada.params 005. Sanctioned per case 2026-10-13.

**Also:** the staging component words `pico.btu.meter.component.gt/000`,
`pico.flow.module.component.gt/001` and `pico.tank.module.component.gt/012`
lose their optional `FirmwareCommit` property and the `firmware.commit`
structural dependency, in place. Runtime and indexes regenerated. The
params words are untouched: `tank.module.params/210`,
`flow.hall.params/210` and `async.btu.params/110` keep their required
`FirmwareCommit` in staging for the firmware that will post it.

The beech census of 2026-10-14 and the firmware source at the
commit the fleet runs (6a713e1) show no pico posts a commit. An optional
property on the component words only widened what a layout may say
without any producer saying it; when firmware stamps a commit, a new
version of each component word takes it as required, the way the params
words' staging versions already do. The scada seeds each params word at
the version its picos post (tank 200, hall flow 101, btu 100), not at
sema's latest.

## 2026-10-13 — gw.dispatch.hold; slow.contract.heartbeat 001 published from the wire, 002 with Reason; one refusal vocabulary across ops word, rejection, heartbeat (OPS-392, `550b57a`)

The scada decides in one place why it will not take or keep a dispatch
contract, and says it in one enum. `gw.dispatch.refusal.reason` now
holds `NoTaDeed`, `OperatorHold`, `ServiceContractBroken`, `ScadaBlind`,
`InAdmin`; `Standby` and `NoAggregator` leave, and the default is
`OperatorHold` because an unknown reason read as the house held out is
the no-harm fallback. The ops word stops stating `AcceptsDispatch` and
its reason, which were a copy of a derived answer, and states the two
facts a person or the cold latch actually own, bunched in one new word,
`gw.dispatch.hold` (`OperatorHold`, `ServiceContractBroken`), referenced
as `DispatchHold`. The word's name and description say it is one of
three authorities over dispatch, beside the deed and the running scada,
not the answer. Axiom 3 becomes "Standby implies
DispatchHold.OperatorHold"; the presence axiom leaves and the two below
it move up to 4 and 5. The ops word's `created` moves to today, as the
new dependency is younger than its old stamp. `slow.contract.rejection` names its `Reason` in the enum
instead of a validation state. `gw.house.operating.status` keeps
`AcceptsDispatch` and its reason as the derived answer and adds
`ScadaBlind`. All four were staging, so edited in place; the
rejection's `created` moves to today because its new dependency is
younger than its old stamp.

The heartbeat had no sema word. `slow.contract.heartbeat` 001 is the
wire form gridworks-scada has sent since `8898a88c` (2026-01-14),
published as-is with its closure: `slow.dispatch.contract` 000 (on the
wire since `f38e1e4a`, 2025-03-03), `gw1.slow.dispatch.contract.status`
000 (the ten statuses plus a leading `Unknown` default, since a decoder
must not act on a status it does not know), and the integer format
`decimal.digit` for the chained digits. Their `created` stamps are
back-dated to the scada commits that first sent them, by decision, so
the registry records when the vocabulary entered service rather than
when it was written down. 002 is staging and adds the typed `Reason`
beside the free `Cause`, present iff `TerminatedByScada` (axiom 6); its
upgrade refuses a terminated heartbeat with `UpgradeRequiresContext`
rather than invent one. Runtime regenerated; the ops-params fixtures
and the format table follow.

## 2026-10-10 — Add NoTaDeed as a dispatch refusal reason (OPS-392, `07d6fb3`)

A scada with no `ta.deed` refuses contracts today through a second path,
a `SlowContractRejection` carrying its validation state, which the LTN
only logs; the ops word's `AcceptsDispatch` pair, the one test every
gate reads, cannot say the deed is missing. `NoTaDeed` lets it: the
scada holds no deed for its terminal asset, so the asset has no standing
in any market. Staging, so added in place; registry description lists
the four values.

## 2026-10-10 — gw.operational.params 000: axiom 6, Standby holds a House0 loop at full send (OPS-392, `b1d5c70`)

A Standby House0 word that said `StratProtect` was a lie the scada
corrected silently: its strategy selection runs `HoldFullSend` under
Standby whatever the field says, and beech's window pair carried exactly
that pair (`experiments/2026-10-09-nolan-local-control-windows/` run 2).
Axiom 6 pins the field to what the loop does: Standby with a House0
family requires `SiegLoopStrategy` `HoldFullSend`. Staging, so in place;
`sieg.loop.strategy:000` joins the axiom dependencies (named by the
axiom, structural only one hop down); runtime template, regenerated
runtime, first runtime fixtures and tests for the word.

## 2026-10-08 — git.commit format and gw.scada.commit 000 (OPS-7, `e3e2a10`)

New published format `git.commit` (full 40-char lowercase hash, optional
`-dirty`) and new staging type `gw.scada.commit` 000 (ScadaAlias,
GitCommit, MessageCreatedMs), with the runtime template, indexes, hash
pin and regenerated runtime. **Why:** nothing in the persistent store
says which scada code was running; the scada announces its commit once
per run at boot and JournalKeeper journals it. A new word rather than a
`layout.lite` field because the commit is a fact about the running
code, not the house. `firmware.commit` is not reused: it names the
gridworks-pico commit and admits `unstamped`.

## 2026-10-08 — promoting fis.instance.authorization.event 001 to published (OPS-422, `263c401`)

`fis.instance.authorization.event` 001 goes staging → published; the
diff is the status line, its hash pin and the public index. **Why:**
FIS is a prod service and its vendored snapshot is a published-only
build, so the word has to be published before FIS can carry it.

## 2026-10-08 — fis.instance.authorization.event 001: InstanceId and Run optional, so malformed denials record (OPS-422, `a68df3a`)

The FIS gate denies a `/auth/user` request whose claims do not decode,
and the executor says every verdict is recorded, but `000` requires
`InstanceId` and `Run`, which such a request never carries, so the
malformed path was the one verdict with no record. `001` makes the two
optional and keeps `PrincipalId` and `Transport` required: the broker
always forwards the username, and the transport is known structurally
(a `claims` param is AMQP, otherwise MQTT). Decision, Reason, the
projection table and the axiom are unchanged; the upgrade is the
identity. Staged, not published: promotion is the owner's act, and
the prod FIS consumes the word only once published. The commit carries
the regenerated indexes and runtime with the hand-written files.

## 2026-10-07 — gw.weather.seasonal.template.gt 000 and gw.weather.create.cmd 001 (OPS-392, `6cb1aee`)

New staging word `gw.weather.seasonal.template.gt` 000: one record per
weather location with the design-cold temperature of each month
(`TempByMonth`, twelve integers January first, degrees Fahrenheit times
100), `LocationAlias`, `Start`, `Id`. Axiom 1 TwelveMonths. No wind field
and no unit fields: gw1.unit offers one temperature and one wind unit, so
a unit field could hold one value, and a design-cold template carries no
wind. `gw.weather.create.cmd` 001 (staging) adds the template to the
Record oneOf; 000 stays published. Runtime regenerated with the axiom
template and the 000→001 upgrade; counterexample fixture and test. The
word exists so the forecast fidelity ladder's SeasonalTemplate rung is
the weather service's own record rather than a list hand-kept in the
scada.

## 2026-10-07 — gw.operational.params names its weather bundle (OPS-392)

`gw.operational.params` 000 (staging, edited in place) gains the required
`WeatherBundleName` (`left.right.dot`): the `gw.weather.forecast.bundle.gt`
whose emissions are the home's weather forecast, read alike by the LTN
that relays it and the scada that pulls it. No new dependency, no new
axiom. Registry summary and indexes regenerated. The field exists because
the scada stops sourcing weather itself and the designation must live
where both actors read it, with no default.

## 2026-10-07 — Promote the gw.opsgenie words (OPS-545, `8a91cc0`)

`gw.opsgenie.priority`, `gw.opsgenie.alert.status`,
`gw.opsgenie.alert.close` 000, `gw.opsgenie.alert.create` 000 and
`gw.opsgenie.alert` 000 go staging → published, bottom-up; the diff is
the five status lines, their hash pins and the public index. **Why:**
the alerter's box snapshot is a published-only build and the tap now
speaks these words, so the shadow deployment needs them published.
`gw.experiment.verdict` and `gw.experiment.run` 001 stay staging; the
experiments snapshot is a dev build.

## 2026-10-07 — Opsgenie words, an experiment verdict, the namespace paragraph (OPS-545, `8e504e5`)

The broker alerter's tap pages through Opsgenie, and sema is mandatory
at every inter-app boundary, so the tap's two outbound requests and its
read-back of what Opsgenie holds become words GridWorks owns under
`gw.`, versioned by us as Opsgenie's API moves: `gw.opsgenie.alert.create`
(the alert's facts as named fields that the tap writes into Opsgenie's
details map; House and About together, axiom 1), `gw.opsgenie.alert.close`,
and `gw.opsgenie.alert` (alias, status, acknowledgement, count, times, who
acknowledged and closed; ClosedBy iff Closed, axiom 1), with the literal
enums `gw.opsgenie.alert.status` and `gw.opsgenie.priority`. All staging.

`gw.experiment.run` 001 adds a required `Verdict` (new versioned enum
`gw.experiment.verdict`: Unknown, Pass, Fail, Inconclusive) and an
optional `Claim` naming the executor claim the run verifies, so a run's
PASS lives in an instance and not only in README prose; the upgrade from
000 sets Unknown, and 000 gains its superseded-version example.

The spec hub's point 5 now says a name is unique because it is
registered, not because of its first segment, and that the first segment
is a recommended grouping (owning organization, or the system the words
describe, as `hubitat.*` and `i2c.*` are GridWorks-owned); the registry
checks nothing about it. Reservation machinery is a design, OPS-573.

## 2026-10-06 — Backup words and the cold override (OPS-392, `6da94a4` on jm/backup-words)

A House0 house's backup state did two things under one name: run a
second source of heat, or run the heat pump through the peak because the
house is cold. The words now separate them and let a layout say what
backup it has.

- `gw.boiler.backup` 000 and `gw.element.backup` 000 are new, staging. A
  boiler names its two relays by role (`FailsafeRelayName`,
  `AquastatCtrlRelayName`) because the local control commands each
  differently; elements list their relays. Each carries `InService`,
  false for a backup that is installed and unwired, out of service, or
  not to be used.
- `gw.hydronic` 000 gains an optional `Backup`, a `oneOf` of the two.
  No `Backup` means no backup.
- `gw2.lc.top.state` 000 appends `ColdOverride`: the house is cold and
  the heat pump runs with the tariff set aside.
- Both layout words: `cold-override` is a required command node at
  `auto.lc.cold-override`; the `backup` node exists if and only if
  `Hydronic.Backup` is present; `BackupRelays` requires every relay a
  backup names to be a `Relay` ShNode. The two backup words join the
  axiom dependencies.
- `gw.operational.params` 000: `UsesBackupWhenCold` replaces
  `OilBoilerBackup`. Whether a house has a boiler is a layout fact; the
  params say only whether the house goes to its backup when cold.

`created` on `gw.hydronic` and both layout words moves to the new words'
stamp so dependency ordering holds, as earlier in-place edits did.

## 2026-10-06 — gw2.lc.top.state: InBackup replaces UsingNonElectricBackup (`2be3031`)

`gw2.lc.top.state` 000 drops `UsingNonElectricBackup` and gains
`InBackup`. A top state says what the local control is doing, and which
kind of backup a house has is a layout fact: the old value named one
house's answer, an oil boiler, and an electric-element backup such as
spruce's buffer elements could not report under it. Both layout words'
`ActuatorLeaves` prose names the `backup` node for `InBackup`. The word
had been marked published in the local registry earlier the same day
and never pushed, so it returns to staging and is edited in place; its
hash pin goes with the status.

## 2026-10-06 — Both layout words require a standby command node under local control (OPS-392, `8c1feec` on jm/standby-node)

`gw.house0.layout` 000 and `gw.nolan.layout` 000, both staging and
edited in place, gain `standby` as a fourth `NoActor` command node under
local control, at `auto.lc.standby`. Three axioms on each word name it:
`CommandNodesExistenceAndActorClass`, `ActuatorLeaves` clause c and
`CommandNodeHandles`. Each state of local control that commands has its
own node, so the command tree alone says which state holds the plant; a
standby scada commanded from `n` and read the same as Normal.

`ActuatorLeaves` states the correspondence: the state nodes are named
for the `gw2.lc.top.state` values in which local control holds the tree
(`n` Normal, `backup` UsingNonElectricBackup, `scada-blind` ScadaBlind,
`standby` Standby; Dormant has none). No instance check changes, since
the three axioms above already pin the nodes; a runtime test fails when
the enum gains a commanding value without a node. `gw2.lc.top.state:000`
joins both words' axiom dependencies, and because a dependency may not
be newer than its dependent, both words' `created` moves from
2026-10-05T15:30Z to 2026-10-06T15:30Z.

## 2026-10-06 — gw1.local.control.standby.top.state is deleted (OPS-392)

The two-state standby enum (`EverythingOff`, `Dormant`) is removed with
its registry entry, its published hash and its generated runtime class.
`gw2.lc.top.state` carries `Standby` as a state of local control, so the
standby machine has no vocabulary of its own. The word was marked
`published` but never reached `main`, and nothing speaks it: gwsproto has
no twin and no consumer snapshot seeds it.

## 2026-10-06 — gw2.lc.top.state carries Standby and no Monitor; HpSensor becomes HpWatch (OPS-392)

`gw2.lc.top.state` 000, published, is the top state of the local
control node whichever machine the scada runs: `Dormant`,
`UsingNonElectricBackup`, `Normal`, `ScadaBlind`, `Standby`, default
`Dormant`. It is a new word because a versioned enum never loses a
value and `gw1.lc.top.state` 001 carries `Monitor`, a state no machine
reaches now that monitoring is a standby posture. `Standby` joins the
enum so that one node reports one state word; the standby machine's own
`gw1.local.control.standby.top.state` named its state `EverythingOff`,
which misdescribed a posture with an energized-relay list and a
pico-cycler subtree running on its own. Both old words carry
`replaced_by: [gw2.lc.top.state]`. The new word also drops the
`UsingNonEectricBackup` typo in 001's value descriptions.

`HpSensor` becomes `HpWatch` and its node `hp-watch`, in place in
`gw1.actor.class` 014 and `gw.nolan.layout` 000 axiom 32 (both
staging): the actor watches the heat pump's running state, it senses
nothing itself. Axiom 32 is `HpWatchNode`; the axiom template, the
Nolan fixture and its tests follow.

## 2026-10-05 — gw.water.store; the layout words drop a clause that cannot fire (OPS-392; `2a222f6`)

Staging words edited in place, one new word. `gw.water.store` 000
carries `TotalStoreTanks` (a positive int, at most 6 by its TankCount
axiom). `gw.hydronic` 000 loses `TotalStoreTanks` and gains the
optional `WaterStore`; its Cardinality axiom bounds only the zones.
`gw.nolan.layout` SingleStoreTank requires the store present with one
tank, `gw.house0.layout` gains axiom 37 WaterStore (present), and both
StoreTankTemps axioms read the count through `WaterStore`. Clause b of
RequiredActuators in both layout words no longer says
`ZoneCallCircuits` is non-empty. `created` on `gw.hydronic` and both
layout words moves to the new word's stamp, since each now depends on
it. **Why:** the word allowed zero store tanks and the scada refused
them, so a layout could pass sema and fail to load. Layouts whose
store is not water tanks are coming, and the count belongs to a chunk
such a layout omits, not to a number it sets to zero; the families
that have tanks say so by axiom. The non-empty clause was dead:
`gw.hydronic` requires a zone and every zone a primary circuit, and
the nested word is validated first.

## 2026-10-05 — relay nodes distinct, read-thermostat channels, learned-setpoint strategy (OPS-392, `ec35d40`)

Staging words edited in place. `gw.hydronic` 000 CircuitDistinctness
gains clauses e and f (no two circuits share a `FailsafeRelayNode` or
an `OpsRelayNode`), and CircuitResolution loses clause d. In both
layout words CircuitSetpointChannel now covers only learned setpoints
after its two resolution clauses: c the channel is derived, d its
inputs are the circuit's own temperature and heat-call channels, e its
`Strategy` is `simple-falling-edge-setpoint`. ReadThermostatChannels is
new (`gw.nolan.layout` 34, `gw.house0.layout` 36): a `FromThermostat`
circuit's setpoint and temperature channels are data channels captured
by the node of the circuit's thermostat component. **Why:** a setpoint
read from a thermostat is only comparable with the temperature that
same thermostat senses, so both channels are tied to its component;
at a Honeywell house that makes the judged temperature the
thermostat's own, not the GridWorks thermistor's. PrimaryCircuit
already gives every zone a circuit that serves it, so the "served by
at least one circuit" clause restated it.

## 2026-10-05 — circuits carry their name, temperature and setpoint; zones name a primary circuit (OPS-392, `c1bfd28`)

Every word touched is staging and edited in place. `gw1.hvac.zone` 000
gains a required `PrimaryCircuitPosition` and loses `TempChannelName`.
`gw1.zone.call.circuit` 000 gains a required `Name` and an optional
`TempChannelName`, its `CircuitPosition` becomes the circuit's 1-based
place in the layout's circuit list, and axiom 3 SetpointNeedsTemp is
new. `gw.hydronic` 000 CircuitResolution b now says the circuit at
place i has `CircuitPosition` i; PrimaryCircuit (3) and
CircuitDistinctness (4) are new. In both layout words
ZoneTempChannelResolution becomes CircuitTempChannelResolution and
CriticalZoneSetpointChannel becomes CircuitSetpointChannel, with
clauses tying `FromThermostat` to a data channel and `Learned` to a
derived channel fed by the circuit's own temperature and heat-call
channels; `zone.setpoint.source` 000 prose says the circuit's
temperature channel; both words take `zone.setpoint.source` 000 as an axiom
dependency. **Why:** a setpoint is a thermostat's, and a thermostat
belongs to a circuit, so the temperature it is judged against has to
be the one sensed at that thermostat. A zone with two circuits needs
one of them named as the zone's own, which the cold-house judgment
reads. The circuit number was the gw108 opto index; a layout's
functional numbering cannot depend on one board's wiring, so it is the
place in the list and the board index stays with the hardware config.

## 2026-10-05 — improved zone / circuit / setpoint logic and cold management (OPS-392, `acc96d2`)

Every word touched is staging and edited in place. `gw1.actor.class`
014 appends `ColdWatch`, and CoreShNodesExistenceAndActorClass
(`gw.nolan.layout` 3, `gw.house0.layout` 2, identical wording) gains
the row `"cold-watch"` → `ColdWatch`. `gw1.zone.call.circuit` 000 gains
an optional `SetpointChannelName`. `gw.hydronic` 000 CircuitResolution
gains clauses c (zone Names are distinct) and d (every zone is served
by at least one circuit), and its example gains the second circuit.
Both layout words gain CriticalZoneSetpointChannel (`gw.nolan.layout`
33, `gw.house0.layout` 35): every critical zone has a circuit that
carries a setpoint channel, and every setpoint channel resolves to a
temperature channel. `gw.recorded.setpoints` 000 is a new staging type:
a scada's alias and the last `single.reading` each setpoint channel
carried, unique by channel (axiom 1). **Why:** the cold-house judgment
runs while the local control is dormant under a contract or under
admin, so it is a node of its own and every layout carries it. A
setpoint belongs to a circuit, since each thermostat has its own dial
and a zone can have two; the judgment found a zone's setpoint by
building a channel name from the zone's position, which is wrong where
zones and circuits do not line up one to one. The zones are a disjoint
cover of the circuits, which the hydronic word now states. The recorded
setpoints are durable data the scada writes to disk, which had no word.

## 2026-10-04 — gw1.actor.class 014 HpSensor; gw.nolan.layout axiom 32 requires it (OPS-392, `18accc1` on jm/tiny)

Both words are staging and edited in place. `gw1.actor.class` 014
appends `HpSensor`, and axiom 32 (HpSensorNode) requires the `hp-sensor`
node to carry it. The Nolan vanilla fixture's `hp-sensor` becomes an
actor (`s.hp-sensor`), and the clause-12c counterexample moves to a
stray `NoActor` node under lc, matching House0's 14c. **Why:** the
threshold machine reports under `hp-sensor`, so the actor that runs it
should be that node. Sensing then stays out of hp-boss, the command
node, and a layout opts in through the loader's usual ActorClass path.

## 2026-10-04 — gw.nolan.layout axiom 32 HpSensorNode; ActuatorLeaves clause c (OPS-392, `1d7a06e` on dev)

Both layout words are staging and edited in place. `gw.nolan.layout`
axiom 32 (HpSensorNode) requires a `NoActor` ShNode named `hp-sensor`.
ActuatorLeaves (`gw.nolan.layout` 12, `gw.house0.layout` 14, identical
wording) gains clause c: the `NoActor` nodes directly under the
LocalControl node are named `n`, `backup` or `scada-blind`. Runtime
checks, the `hp-sensor` node in the Nolan vanilla fixture, and
counterexamples for 32, 12c and 14c. **Why:** the scada's heat-pump
threshold machine (`spruce.hack.hp.state`) reports under `hp-sensor`,
apart from `hp-odu`, which will get its own digital comms, and the
Nolan heating machine's pump posture depends on that machine. Clause b
read any `NoActor` under lc as a command node, so a stray node there
passed; the nodes under lc are the ones that hold local control's top
states. With clause c, the node's placement follows from the handle
axioms, so axiom 32 states only its existence and class.

## 2026-10-04 — minor (OPS-392, `752f40b` on jm/spruce-hack-hp-detected)

`spruce.hack.hp.state` 000, staging, edited in place: `HpOn` / `HpOff`
become `HpDetectedOn` / `HpDetectedOff`. **Why:** hp-boss also reports
`hp.boss.state`, whose `HpOn` / `HpOff` name the call it commanded;
the threshold machine's values name what power metering detected, and
the two read side by side in the journal.

## 2026-10-04 — spruce.hack.hp.state 000 (OPS-392, `6f7d5ea` on jm/spruce-hack-hp-state)

New staging enum `spruce.hack.hp.state` 000: `Unknown`, `HpOn`, `HpOff`,
default `Unknown`. **Why:** hp-boss on Nolan layouts runs a small
threshold machine on outdoor-unit power that drives the secondary pump
and iso valve, repeating spruce's starter-script loop until the
heat-pump state machine replaces it; every transition reports a
`SingleMachineState`, which needs the word. Three values, not four: boot
is `Unknown` (pump on) as in the starter script, because a separate
boot state holding the pump off had no exit if power never arrived.

## 2026-09-30 — Publish gw.alert 000 and its four enums (OPS-547, `632b58e` on jm/promote-alert-words)

`gw.alert` 000, `gw.alert.category` 000, `gw.alert.state`,
`gw.fleet.alert.kind` 000 and `gw.platform.alert.kind` 000 move from
staging to published, bottom-up, by `sema promote`: five status lines,
five hash pins, the regenerated public index, nothing else. **Why:** the
alerter's laptop experiment against Alertmanager passed
(`experiments/archive/2026-09-30-alerter-to-alertmanager/`), which the
alertmanager design set as the gate for promotion; a published closure
is what lets the alerter ship a published-only snapshot to the alerts
box on the hw1 broker.

## 2026-09-30 — patching a mypy runtime python error (OPS-547, `fde7deb` on jm/alert-template-typing)

The hand-written axiom template for `gw.alert` 000 gives its
category-to-kind-enum mapping an explicit type, so mypy keeps the union
of the three kind enums instead of widening the dict's values to
`type[SemaEnum]`; the committed runtime regenerates. The strict-lint
fixture seed gains `gw.alert`. **Why:** every snapshot build since the
word was written reported one mypy error on the generated class, in
report-only mode, and the one hard gate (the strict-lint test) never saw
the word because its fixture seed predates it. The runtime behaved
correctly throughout; the fix is the typing, and the fixture is what
makes a regression on the alert words fail the suite.

## 2026-10-01 — gw.nolan.family.params carries the buffer band thresholds (OPS-392, `ebde45d` on jm/nolan-params-thresholds)

`gw.nolan.family.params` 000 (staging, edited in place) gains
`BufferFullF` and `BufferChargeF`, `positive.int` each, both required,
with axiom 1 ChargeBelowFull; the example carries Spruce's 130 F and
90 F; the registry entry's summary and dependencies follow; the runtime
regenerates. **Why:** the Nolan heating machine gates the heat pump call
on the buffer band, and the band's two thresholds are a tunable of the
house, so they are authored on the ops word rather than held in the
actor. The heat pump's power thresholds are not here: those are a
property of the heat pump, selected in scada code by its device type.


## 2026-09-30 — layout.lite 013 drops the posture facts; gw.house.operating.status is the LTN's one source (OPS-392, `d89cf7e`)

`layout.lite` 013 (in place) loses `AcceptsDispatch`, `DispatchRefusalReason`,
`ServiceMode` and `SeasonalStorageMode` and its axiom 5; its dependencies
on `gw.dispatch.refusal.reason`, `gw1.service.mode` and
`gw1.seasonal.storage.mode` go with them. `tests/test_snapshot_cli.py`
checks the vendored `SeasonalStorageMode` import on the 012 old version,
which still carries the field. **Why:** the same four facts had just been
given a home on `gw.house.operating.status`, sent after the startup
announcements and on every change; carrying them on the boot projection
too gave the LTN two sources that could disagree after a live params
update. The LTN reads posture from the status word only.

## 2026-09-30 — enum default is Unknown or the safe value (spec, `d80fbb5`)

`authoring/enums.md` "Required Fields": the decode fallback is either a
first value `Unknown` or the safe value, the one a consumer that must act
on the enum can act on without harm when the true value is not known
(`gw1.lc.top.state` → `Dormant`). **Why:** the previous wording named
`Unknown` alone; the registry's posture and refusal enums want a safe
value instead, and a default that makes an unknown value look like a
normal working one is the defect the rule exists to prevent.

## 2026-09-30 — gw1.actuation.authority retires; Standby, posture and dispatch refusal on gw.operational.params; gw.house.operating.status 000 (OPS-392, `ec79b21`)

`gw.operational.params` 000 (in place) loses `ActuationAuthority` and
gains `Standby`, `StandbyPosture` (`gw.standby.posture`: `MonitorOnly`,
`NoHeatingOrCooling`), `EnergizedStandbyRelays`, `AcceptsDispatch` and
`DispatchRefusalReason` (`gw.dispatch.refusal.reason`: `Standby`,
`NoAggregator`, `ServiceContractBroken`; present iff refusing). Axioms
3–5: Standby refuses with reason Standby; the reason is present iff
`AcceptsDispatch` is false; the posture fixes the relay list per family
(MonitorOnly empty; House0 NoHeatingOrCooling = `hp-failsafe-relay` +
`aquastat-ctrl-relay`; Nolan NoHeatingOrCooling empty). `layout.lite`
013 (in place) carries `AcceptsDispatch` + `DispatchRefusalReason` in
the authority's place (axiom 5). `gw.house.operating.status` 000: one
record of how a house operates (`ScadaAlias`, `ValidationState`,
`Standby`, `StandbyPosture`, `SeasonalStorageMode`, `ServiceMode`,
`AcceptsDispatch`, `DispatchRefusalReason`, `TopState`, `LtnDispatching`,
`UnixMs`), sent once after the startup announcements and on change.
`gw.top.state` registers Auto / Admin, which gwsproto already claimed at
that URL. `gw1.nolan.lc.buffer.only.state`: Initializing / HpCallOn /
HpCallOff / Dormant for the Nolan buffer-only heating machine.
`gw1.actuation.authority` 000 is deleted (staging, no published referrer);
`gw1.system.mode`'s `replaced_by` points at `gw1.service.mode` and
`gw.operational.params`; `gw1.service.mode` prose drops "inert unless
Active". The three edited-in-place words are restamped to today so
their `created` follows their new dependencies.

**Why:** authority did two jobs, selecting the standby machine and
answering "may this house be dispatched", and the branch's first shape
(a strategy enum beside a trimmed authority) carried Standby twice. No
authored field now names a machine: the loader derives it from
`Standby`, the layout family, `SeasonalStorageMode` and `ServiceMode`,
and the `else: raise` is the consistency check. The refusal is the
scada's own fact with a reason, the seed of the actuation-authority
concept TaTradingRights fleshes out later; `ServiceContractBroken` is
there now so the word's shape is final before the cold latch is built.
Standby's relay list is per house (a house with an oil boiler holds two
relays; a Nolan house none) and the posture enum names what the list
achieves, so `MonitorOnly` survives as the posture that energizes
nothing.

## 2026-09-28 — gw.alert 000 axiom template names its classes by placeholder (OPS-547, `3b4260d`)

`templates/axioms/gw_alert_000.py.jinja2` refers to the category, state
and three kind enums, and to `gw.alert` 000 itself, through the
generator's `{{ <word>_<version>_class_name }}` placeholders, as every
other axiom template does. **Why:** the template spelled the sema
runtime's class names (`GwAlertCategory`, `GwHouseAlertKind`, …), which
only resolve in a snapshot that keeps the `gw` prefix. The alerter's
seed strips `gw1` and `gw`, so its snapshot build failed its own lint
with the enums named `AlertCategory` and the rest. The placeholders
carry each consumer's local names and drive the imports, so the sema
runtime regenerates unchanged.

## 2026-09-28 — move.sieg.valve 001 (staging): add StopValve (`4d5530f`)

The Siegenthaler loop takes two commands, a full run to send or to keep,
and the field windows at maple showed the flow settling 24 to 31 s before
the motor stops and the opening leg not moving for the first 30 s. Finding
the valve's real stops needs a command that stops the motor where it is
and holds that blend, and the next-phase strategies want position moves
built on those stops. Version 000 is published, so the value goes in as
001 at staging: `StopValve` appended third, default unchanged
(MoveToFullSend, which the spec forbids changing), the word's description
extended with "or stop where it is". No sema type references the enum, so
the regenerated runtime touched only its own class and kept 000 under
`old_versions/`. The gwsproto twin follows in gridworks-scada.

## 2026-09-25 — sieg.loop.strategy; gw.house0.family.params carries SiegLoopStrategy in place of UseSiegLoop (OPS-392, `5ca82f8`)

The sieg-loop always exists in a House0 plant and always runs a
strategy, so the on/off flag gives way to a three-value enum:
`HoldFullSend` (the launch posture and the enum default),
`StratProtect`, `LwtControl`. Both words are staging and edited in
place; the layout word's axiom 3 loses "dormant when unused" since
the loop is never dormant. The two referrers' `created` stamps move
to now so the dependency ordering the registry test checks holds.

## 2026-09-25 — gw1.scada.device.type.gt gains axiom 6 SingleBus (OPS-392, `d11ba68`)

A board record declares exactly one bus. The scada drives one bus per
process and the bus actor opens the adapter that entry names, so the
record states the limit where a layout is validated instead of the
actor finding it at boot. Staging word, edited in place; the axiom is
retired by the multi-bus work (spruce-settled), which replaces it with
per-bus binding.

## 2026-09-25 — drop sim.relay.component.gt and sim.dac.writer.component.gt; gw1.sim.device.type loses SimRelayBank and SimDac (OPS-392, `ab309a2`)

Both staging words named a scada-side sim actor that never existed:
a simulated relay or 0-10V output is the real component word
(`i2c.relay.component.gt`, `gpio.relay.component.gt`,
`i2c.dac.output.component.gt`) under a board whose record carries a
`gw1.sim.device.type` value, and `I2cBus` selects the sim register
backend from the board. The sim plant reads those registers on the same
path, so nothing will consume either word. Removed with their axiom
templates and generated runtime; the two enum values that existed only
for them go with them (staging enum, edited in place). No dependents in
`reverse_dependencies.yaml`; only the stale gwta snapshot still carried
them.

## 2026-09-24 — staging enum versions: in-place edits keep the published predecessor's values (OPS-392, `c6c23ab` on jm/handles-wave)

**What.** `spec/authoring/enums.md` "Evolution Rules" gains one clause:
a staging version is edited in place, may drop or reorder values it
appended itself, and keeps every value of its predecessor in place.
`gw1.actor.class/014` marks `I2cRelayMultiplexer` and
`I2cZeroTenMultiplexer` defunct in `value_descriptions`, as
`I2cRelayBoard` already is; no value moves.

**Why.** The two multiplexer classes have no actor and no layout, and the
question was whether the staging 014 could shed them. It cannot: they are
in published 013, and a consumer may hold enum states as positions, so a
published value is never removed. The clause states what in-place
staging edits may do to an enum so the question does not come back.

## 2026-09-24 — disabled lists reach the words; heat calls are one to one with circuits (OPS-392, `542acba` on jm/handles-wave)

**What.** On `gw.house0.layout/000` and `gw.nolan.layout/000`, in place:
`HeatCallChannelBelongsToCircuit` appended (House0 34, Nolan 31);
`DisabledNodesAreSensors` (28 / 26) restated to exclude actuators, node
and channel side; `TransactivePowerChannel` (6 / 1) gains the clause that
no metered input is in `DisabledChannelNames`. `Enabled` leaves the six
pico component words (`pico.btu.meter.component.gt/000`,
`pico.flow.module.component.gt/001`, `pico.tank.module.component.gt/012`
and their `sim.pico.*` twins). `web.server.component.gt/001` renames
`WebServer.Enabled` to `Serve`. `maker.api.attribute.gt/001` and
`hubitat.poller.gt/001` (staging) drop `Enabled`, with upgrade
templates; `hubitat.poller.component.gt/000` references the new poller
in place, and it and `gw.house0.layout/000` carry a fresh `created` so
the dependency stamps stay ordered. Templates, fixtures and reject
tests follow. `gw1.actor.class/014` is unchanged: the registry suite
holds every enum version append-only against its predecessor, so the
two multiplexer values stay until a later decision retires them.

**Why.** Heat calls are all for zone-call circuits, so the heat-call
channels and the circuits are one to one; the converse of
`CircuitHeatCallChannel` closes the gap where a heat call for no circuit
still decoded. Disabling is a sensing concept: an actuator is wired or
absent, and `ActuatorChannels` had let an actuator pass the sensor axiom
as written. The metered boundary is never disabled. The layout's disabled
lists are the one place a missing sensor is declared, so the per-component
`Enabled` flags that said the same thing go; the web server's flag is a
different idea (whether the scada serves HTTP) and takes its own name.

## 2026-09-24 — b3c6c54 CommandNodeHandles on both layout words; summaries drop the axiom list (OPS-392, on jm/handles-wave)

**What.** Axiom `CommandNodeHandles` appended to `gw.house0.layout/000`
(33) and `gw.nolan.layout/000` (30): the authored handles of every
command node and fixed relay, and `auto.<Name>` for every other Relay or
ZeroTenOutputer node. The `n` handle sentence leaves the command-node
axiom (House0 3, Nolan 4), which now states existence and actor class
only. Runtime templates, fixtures (hp-boss, sieg-loop and their relays
at the declared handles) and reject tests follow. Both words' registry
summaries drop their axiom enumeration.

**Why.** The authored tree is the plant with no one in charge: `auto` is
the root, command nodes and actuators hang directly under it, and a fixed
relay hangs under the interior node that owns it. Until now the gens
declared `hp-boss` and `sieg-loop` under `auto.lc.n` and their relays flat,
so the authored tree was half claimed by local control and two of the
three fixed sub-trees were missing from it. The published
`new.command.tree` stays the authority on where a node sits at run time.
The summaries listed every axiom, a copy of the word that went stale on
every edit; the word is the list.

## 2026-09-24 — b3d725c sieg-loop command and valve-state words, published (OPS-392, on jm/sieg-loop-words)

**What.** Two published enums: `move.sieg.valve` (`MoveToFullSend`,
`MoveToFullKeep`, default `MoveToFullSend`) and `sieg.valve.state`
(`FullySend`, `FullyKeep`, `KeepingMore`, `KeepingLess`, `SteadyBlend`,
default `FullySend`). Registry entries, hash pins, indexes and the
generated runtime.

**Why.** basic-sieg change 2: `sieg-loop` joins hp-boss and five-v-boss as
a command node so the admin panel can move the valve, and a command node
needs its event vocabulary and its state enum as words. The default of
each is the open valve, the loop's fail-safe posture. The state values are
the loop's valve machine as it ran in the 2025 season, when they reached
the broker, so both words are published as they stand; any reshaping in
the rebuild is a new version.

## 2026-09-24 — heat-pump facts on gw.hydronic: primary-pump owner and refrigerant cycle (OPS-392, `e54adcd` on jm/hp-facts-hydronic)

New enums `gw.primary.pump.owner/000` (HeatPump, Scada) and
`gw.refrigerant.cycle/000` (Single, Cascade), both staging.
`gw.hydronic/000` gains required `PrimaryPumpOwner` and
`RefrigerantCycle`. `gw.house0.layout/000`: `RequiredActuators` sheds
`primary-pump-failsafe-relay`, `primary-pump-scada-ops-relay` and
`primary-010v`; axiom 31 `PrimaryPumpActuators` requires all three nodes
and channels when control is Scada and forbids them when it is HeatPump;
axiom 32 `PrimaryPumpRecordAgreement` ties the fact to the
`hp.device.type.gt` records joined to `hp-odu` / `hp-idu` where one
exists. `gw.nolan.layout/000` gains the agreement axiom as 29.
`RequiredHeatpumpEquipment` prose drops the refrigerant-boundary claim.
Why: the scada branches on whether it drives the primary pump, and the
optimizer branches on the refrigerant cycle (two-compressor cascades show
a flatter COP curve); both are install facts of the house, stated once on
the layout. Maple's heat pump changed to a single-compressor Ecodan with
its own pump, so its primary-pump actuators leave the layout.

## 2026-09-24 — actuators have channels axiom (OPS-392, `02490b9` on jm/actuator-channels)

`gw.house0.layout/000` axiom 30 and `gw.nolan.layout/000` axiom 28,
`ActuatorChannels`: every ShNode `RequiredActuators` names (the listed
relays and 0-10V outputs, each circuit's FailsafeRelayNode and
OpsRelayNode) has a DataChannel of the same Name, about and captured by
that node (a.), with TelemetryName `RelayState` for a Relay and
`VoltsTimesTen` for a ZeroTenOutputer (b.). House0 `SiegManifoldChannels`
drops `hp-loop-on-off-relay` and `hp-loop-keep-send-relay`, now covered.
Runtime templates and reject tests for both clauses per word. Why: the
scada's relay and 0-10V actors report on the channel of their own name,
and every current layout carries that channel in that shape; a layout
that renames or drops one decoded until an actor failed at boot.

## 2026-09-24 — flow.hall.params/200 is what the flow picos post; FirmwareCommit moves to 210 (OPS-392, `0cf5f28` on jm/flow-hall-params-210)

`flow.hall.params/200` carries `PicoBoardVariant` and `MicropythonVersion`
only, and is promoted to published (`sema promote flow.hall.params 200`,
pin recorded). `flow.hall.params/210` (staging) adds required
`FirmwareCommit`, with its upgrade template raising
`upgrade_requires_context`, as the tank and BTU params 210/110 do. Indexes
and runtime regenerated (`flow_hall_params.py` is 210,
`old_versions/flow_hall_params_200.py` added). Why: `11c09b5` added
`FirmwareCommit` to 200 in place while the flow-module firmware already
posts 200 without it, so sema's 200 and the wire's 200 disagreed and the
scada conformance test read gwsproto's matching 200 as drift. A version in
the field is published, and the firmware-side field takes the next number.

## 2026-09-23 — circuit axiom compares the emitter type as a string (OPS-392, `9326dde` on jm/emitter-type-need-to-know)

`gw1.zone.call.circuit` axiom 1 compares `EmitterType` to the string
"FanCoil" instead of the runtime enum class. Why: a snapshot renders the
enum under its local name (`ZoneEmitterType` in tlayouts, where the `gw.`
prefix is stripped), so a template that names `GwZoneEmitterType` fails to
build the snapshot; the layout words' axioms already compare as strings
for the same reason.

## 2026-09-23 — emitter type is need-to-know; Nolan requires buffer-cold-pipe (OPS-392, `555e3ca` on jm/emitter-type-need-to-know)

`zone.emitter.type` becomes `gw.zone.emitter.type` with three values,
`Other` (default), `RadiantSlab`, `FanCoil`: GridWorks needs to know
whether a circuit can cool (FanCoil) and whether it needs a floor
temperature sensor (RadiantSlab); every other emitter is Other. The
layout words' `FloorLoopCircuitTemp` axiom binds RadiantSlab alone.
`gw.nolan.layout` `RequiredSensing` names `buffer-cold-pipe` in place
of `buffer-hot-pipe` (the Nolan manifold senses the buffer's cold side).
All four words are staging and edited in place; their `created` stamps
move to this sitting so the dependency order holds.

## 2026-09-23 — adding axioms to the layouts (OPS-392, `2aabe87` on jm/layout-word-axioms)

The two staging layout words carried a partial required-name surface, so a
layout could omit a channel or node the scada reads and still validate.
`gw.house0.layout/000` widens `RequiredSensing` to the heat-pump and pump
power channels and the plant pipe temperatures, adds `sieg-hot` and
`sieg-send-flow` to `SiegManifoldChannels`, drops the `buffer` node from
`BufferTank` (the three depth readings are what the code reads), and
gains `StoreTankTemps` and `WebServerNode`. `gw.nolan.layout/000`
requires the bare depth names in place of the `-device` form, gains the
pump power channels, `buffer-hot-pipe` and the four circuit supply and
return pairs, gains `backup` and `scada-blind` as command nodes, and
gains `BufferTank`, `StoreTankTemps`, `SystemModelEnergyChannels` and
`WebServerNode`. Both words are staging, so these are in-place edits.

A zone-call circuit names the emitter it drives. `gw1.zone.call.circuit/000`
carries `EmitterType` over the new `zone.emitter.type` enum (`Unknown`
as the default, then fin tube, cast iron baseboard and radiator, fan
coil, radiant slab, store under floor). `Role` is removed for now. The
optional `FloorTempChannelName` binds a slab circuit to the channel
sensing its floor, and the new axiom `FloorLoopCircuitTemp` in both
layout words requires it on every `RadiantSlab` or `StoreUnderFloor`
circuit and resolves it to a temperature channel. Circuit axiom 1 becomes
`OnlyFanCoilsCool`: only a fan coil may cool. `zone.actuator.kind` and
`zone.circuit.role` are deleted: staging ideas that did not make it out
of the gate, referenced only by this word.

Both layout words carry two required top-level lists, `DisabledNodeNames`
and `DisabledChannelNames`: names the word requires and the layout
declares whose readings are currently unavailable, pending a field visit.
Three axioms follow: every name resolves; a disabled node captures
DataChannels and every channel it captures is disabled; an enabled
derived channel has no disabled input. The layout carries the fact; the
why and the plan are a service-record word of their own (OPS-558).

Both layout words get their first sema runtime tests, one vanilla
fixture per family patched from the maple and spruce pairs and a
rejecting test per axiom touched. The circuit word gets its own.

The four staging words in the cluster (the circuit word, `gw.hydronic`
and the two layouts) take this sitting's `created` stamp with the new
enum: a dependency's `created` cannot postdate its dependent's, and
backdating the enum would be a false stamp.

## 2026-09-21 — pico words carry FirmwareCommit (OPS-402, `11c09b5` on jm/firmware-commit)

Nothing a pico posted said which `gridworks-pico` code it ran; on
2026-09-19 it took a field experiment to learn that spruce ran two
different unmerged builds. The provisioner generator stamps the commit
into the code it writes, and the pico posts it beside
`MicropythonVersion`. New format `firmware.commit`: the full 40-hex
commit, `-dirty` when the generator ran on a modified tree, or the
literal `unstamped` for a file that did not come through the generator.
The field is required on the params words (`tank.module.params` 210 and
`async.btu.params` 110 as new staging versions, since 200 and 100 are
published; `flow.hall.params` 200 in place) and optional on the three
staging pico component words, in place, so the Nolan and House0 layout
words take it through composition with no schema edit of their own. No
axioms. The registry's dependency-order check wants a dependent's
`created` no earlier than its dependency's, so the seven staging entries
that now reach the new format (`flow.hall.params` 200, the three pico
component words, `layout.lite` 013, `gw.nolan.layout` 000,
`gw.house0.layout` 000) take the format's `created` stamp, as the
`mac.address` introduction did.

## 2026-09-20 — Adding tests for nolan and house0 (OPS-392, `8e6e773` on jm/layout-axiom-tests)

Neither layout word had a sema-side test: the hand-written scada mirrors
were the only place their axioms were exercised, and the generated runtime
is the authority. `tests/runtime/gw_nolan_layout/` and
`tests/runtime/gw_house0_layout/` each hold one vanilla layout (the
tlayouts `spruce-sim` and `willow-sim` outputs) and tests that copy it,
break one thing, and expect the codec to refuse it. The match is anchored
on the axiom number and the clause label, so a mutation that trips a
different axiom fails the test. Covers the four channel axioms (Nolan
16-19, House0 20-23), one test per clause, plus an accepted
derived-input chain.

## 2026-09-20 — layout words: channel names resolve, do not cycle, and are unique (OPS-392, `2f7c0d1` on dev)

Channels are how people and applications read the field, and the layout
words said little about their integrity: the scada data classes checked
input existence and the data-channel node lookup after the word had
already decoded, and nothing checked the rest. Both staging words, edited
in place, gain four axioms (Nolan 16-19, House0 20-23):
`DerivedChannelCreatorResolution` (`CreatedByNodeName` names a ShNode,
and that node is not NoActor),
`DataChannelNodeResolution` (`AboutNodeName` and `CapturedByNodeName`
name ShNodes, and the capturing node is not NoActor),
`DerivedChannelInputsAcyclic` (every input name is a channel, and no
derived channel reaches itself through its inputs) and
`ChannelNameUniqueness` (names are distinct across DataChannels and
DerivedChannels together, which following an input name relies on). No
dependency change: the fields are structural and `gw1.actor.class:014`
was already an axiom dependency of both words. The two axiom templates
carry the implementations and the runtime is regenerated. Every generated
layout in tlayouts already satisfies all four.

## 2026-09-18 — layout words: every circuit's whitewire channel resolves and has one heat call (OPS-539, `73d6eb6` on dev)

A zone-call circuit is the chain with the thermostat and the whitewire,
and a zone may have two (spruce's living room: floor and fancoil). No
word required a circuit's call to become a heat-call channel:
`gw.nolan.layout` said nothing, and `gw.house0.layout` axiom 4
`ZoneHeatCallChannel` stated it per zone by name pattern, which is right
only where circuits are one to a zone. A generated spruce layout lost
the fancoil's heat call with every validator green. Both staging words,
edited in place, gain `CircuitWhitewireChannelResolution` (Nolan 14,
House0 19; the `ZoneTempChannelResolution` shape, DataChannels only
since a whitewire is a sensed wire) and `CircuitHeatCallChannel` (Nolan
15; House0 4, replacing the per-zone statement, which it implies). The
heat-call channel's name is not constrained: the circuit record carries
no label to derive it from, so the binding is the input channel.

## 2026-09-18 — gw1.sim.device.type gains SimDac (OPS-539, `1c9c523` on dev)

The `sim.dac.writer.component.gt` 000 example carried `DeviceType`
`GridworksSimDac`, a member of neither device-type enum, so a consumer that
holds `DeviceType` to the two closed lists would reject the word's own
example. `gw1.sim.device.type` 000 (staging, edited in place) gains `SimDac`,
named like its eight siblings, and the example takes it.

## 2026-09-18 — pico BTU component words take their CT axioms (OPS-539, `853fc5c` on dev)

The scada's hand-written twin held a rule the word did not: a BTU meter that
reads CT voltage carries the capture delta for it, and one that does not
carries none. The same pairing holds for `CtChannelName`, which
`async.btu.params` already states as its axiom 1. Both are invariants of the
component, so `pico.btu.meter.component.gt` 000 and
`sim.pico.btu.meter.component.gt` 000 (staging, edited in place) declare
them: axiom 1 `ReadCtVoltageIffCtVoltsDelta`, axiom 2
`ReadCtVoltageIffCtChannelName`. A sim BTU component is held to the same
rules as a real one. Axiom templates, regenerated runtime, and the first
runtime tests and fixtures for the two words.

## 2026-09-18 — Layout words: ZoneTempChannelResolution; gw.hydronic drops LearnedNeedsTempChannel (OPS-539, `8bc9fc4` on dev)

A zone's `TempChannelName` is required, but nothing held the name to a
channel the layout has, or to a channel that carries temperature; the
scada's cold-house judgment reads through it and would find nothing.

- `gw.house0.layout` 000 axiom 18 and `gw.nolan.layout` 000 axiom 13,
  identical wording: a. the name resolves to a DataChannel or
  DerivedChannel; b. that channel's `Quantity` / `OutputQuantity` is
  Temperature. The clause reads the channel's declared quantity, which
  `data.channel.gt` 003 axiom 1 already ties to the `TelemetryName`, so
  the projection is not restated here. `gw1.quantity:001` joins both
  words' axiom dependencies.
- `gw.hydronic` 000 axiom 3 `LearnedNeedsTempChannel` deleted: with
  `TempChannelName` required it restated a structural constraint.
- All three words are staging and take the change in place. Checked by
  decoding four generated layouts (spruce, spruce-sim, orange-sim, elm)
  through the regenerated runtime and confirming each clause rejects a
  mutated copy; the repo holds no counterexample fixtures for the layout
  words.
- The `gw.house0.layout` registry summary drops "never a partial layout",
  a flourish repeating "every collection and Hydronic required".

## 2026-09-18 — HVAC zones require temperature channels (OPS-539, `ed46a9b` on dev)

The scada's cold-house judgment reads each zone's temperature through
`TempChannelName`, and a zone without one cannot be judged. Every
generated layout already names one for every zone, so the optional field
described no house we have; `gw1.hvac.zone` 000 is staging and takes the
change in place. The `gw.hydronic` 000 example (staging) had a zone with
no `TempChannelName` and gains one.

## 2026-09-17 — sema adjustments for new scada code (OPS-539, `39ea506` on dev)

The squash onto `dev` of the three `jm/keep-buffer-full` commits below
(`4d82943`, `58c65b6`, `7928618`); its tree is identical to `7928618`, and
those entries carry the what and why.

## 2026-09-17 — a few more sema changes (OPS-539, `7928618`)

Pico identity in the layout: `PicoBoardVariant` + `MicropythonVersion` on
the three pico component words; `flow.hall.params` and `flow.reed.params`
registered; field prose trimmed on the two published params words.

- `pico.tank.module.component.gt` 012, `pico.btu.meter.component.gt` 000
  and `pico.flow.module.component.gt` 001 (all staging, edited in place)
  gain `PicoBoardVariant` (required, `$ref` `pico.board.variant` 000) and
  `MicropythonVersion` (optional string). Both are what the house was
  provisioned with, authored in the layout gen like `PicoHwUid`. The
  litmus for "layout fact" is a trip to the house: picos take no remote
  code download, so a reflash costs what a board swap costs. The scada
  holds the pico's params post against these and reports a mismatch; it
  never rewrites the layout (the layout is generated, a box runs
  committed content only, and the post is an unauthenticated LAN request).
  The two family layout words pick the fields up through the component
  union.
- `flow.hall.params` 101 (published, as the archived `flow_hall_main.py`
  and the scada's hand-built `FlowHallParams` ship it) and 200 (staging,
  adds the same pair, required; upgrade refuses without context, as
  `tank.module.params` 110→200 does). `flow.reed.params` 101 (published,
  as shipped). Neither word was in the registry; the scada carried both
  as bare pydantic classes.
- Registry `created` re-stamped to the sitting on the three component
  words and their staging referrers (`gw.house0.layout` 000,
  `gw.nolan.layout` 000, `layout.lite` 013): a version's stamp may not
  precede its dependencies', and `pico.board.variant` is newer than all
  three. Hash pins added for the two new published versions.
- Field prose trimmed to the field's own meaning on `tank.module.params`
  200 and `async.btu.params` 100 (published; clarifying prose only, pins
  rewritten) and on the new component and `flow.hall.params` fields:
  `PicoBoardVariant` and `MicropythonVersion` no longer say what the
  scada or the layout does with them. A description states the field;
  cross-word narrative belongs in `extended_description` or the wiki.

## 2026-09-17 — One operational-params word with a family block; Nolan BoardResolution keys off BoardComponentId; sim pico triple; gw.primary.flow.source; iana.timezone.str (OPS-539, `58c65b6`)

- `gw.operational.params` 000 (new, staging) replaces
  `gw.house0.operational.params` and `gw.nolan.operational.params` (both
  staging, deleted). The two words carried identical field sets but one
  (`UseSiegLoop`) and bound to their layout family only by name, and the
  fall layouts (no buffer, no water tanks) would have meant two more full
  copies. The shared word carries the fields every family tunes; a required
  `FamilyParams` field is a `oneOf` over `gw.house0.family.params` 000
  (`UseSiegLoop`, `KeepBufferFull`, `SeasonalStorageMode`) and
  `gw.nolan.family.params` 000 (`KeepBufferFull`, `SeasonalStorageMode`),
  discriminated by `TypeName` — the knobs that presume a layout feature
  live in the block whose `TypeName` is the family, so a mismatched
  ops/layout pair still fails at decode, one level down. Sema words are
  flat, so this is composition, not a subtype.
- `gw.primary.flow.source` 000 (new enum, staging) replaces
  `gw.house0.primary.flow.source` (staging, deleted): the field it types,
  `gw.hydronic.PrimaryFlowSource`, is family-neutral, and the enum was the
  one family-named thing in the shared hydronic word. Same two values.
- `gw.hydronic` 000 (staging, in place): `ZoneCallCircuits` is required.
  Both layout words already require it non-empty (House0 axiom 10b, Nolan
  axiom 5b); the shared word was looser than every consumer.
- `iana.timezone.str` (new format, published): shape-only regex for an IANA
  tz-database identifier (`^[A-Za-z_]+(/[A-Za-z0-9_+-]+){0,2}$`), no tzdata
  dependency so it's trivial across languages. Retires the bare-string
  `TimezoneStr` on `gw.tou.tariff`.
- `gw.tou.tariff` 000 (staging, in place): `TimezoneStr` now `$ref`s
  `iana.timezone.str` instead of a bare string.
- `gw.nolan.layout` 000 (staging, in place): axiom 2 `BoardResolution`
  now keys off the `BoardComponentId` field ("board-resident by that fact
  alone, whatever its TypeName") instead of naming kinds, and its name-field
  table gains `i2c.relay.component.gt` and `i2c.dac.output.component.gt` —
  Nolan layouts carry board-resident i2c relays and DAC outputs that were
  never board-resolved. The runtime check raises on a kind that carries
  the field but has no table entry, so a future kind cannot be skipped
  silently.
- Registry `created` stamps: `gw.hydronic` (new enum dependency), and
  `gw.house0.layout` / `gw.nolan.layout` (hydronic moved) carry a fresh
  stamp, since a version's stamp may not precede its dependencies'. `Components` union:
  `i2c.multichannel.dt.relay.component.gt` and `sim.relay.component.gt`
  leave (unused by `nolan_sema_gen.py`, which already emits per-relay
  components); `sim.pico.flow.module.component.gt` and
  `sim.pico.btu.meter.component.gt` join, completing the sim pico triple
  alongside `sim.pico.tank.module.component.gt`.
- Follow-up opened as a design rather than done here: `gw.weather.location.gt`
  is `published`, so retiring its own hand-validated-string note for
  `Timezone` needs a new version — OPS-548,
  `wiki/gridworks-weather-forecast/designs/iana-timezone-format.md`.

## 2026-09-17 — House0 rung 6: KeepBufferFull, gw.tou.tariff, sim pico flow and BTU words, House0 board and buffer axioms (OPS-539, `4d82943`)

Rung 6 of correct-house0, the sema side in one commit. Every edit is in
place on a staging word except the three new words.

- `gw.house0.operational.params` 000 and `gw.nolan.operational.params`
  000: `ShortCycleBuffer` becomes `KeepBufferFull`, named for what the
  flag does; the old description claimed a short-cycle guard the code
  never had. `UseSiegLoop` (house0) no longer lists the actor classes it
  switches on. `OnPeakWindows` becomes `Tariff`, a `gw.tou.tariff`, and
  the per-day non-overlap axiom goes with the windows.
- `gw.tou.tariff` 000 (new, staging): `Alias` (left.right.dot),
  `DisplayName`, `TimezoneStr` (a tz-database zone name, a bare string as
  on `flo.params.house0`), `OnPeakWindows`. On-peak and off-peak only; no prices,
  holidays or shoulder. The tariff carries its own clock so the scada's
  timezone setting can retire.
- `layout.lite` 013: `BufferShortCycling` becomes `KeepBufferFull`, the
  copy the scada sends the LTN; the 012 to 013 upgrade docstring and the
  registry summary carry the rename.
- `gw.hydronic` 000: `TotalStoreTanks` may be zero (a store that is not
  water tanks); axiom 1a keeps only the upper bound of 6. The word is
  staging, so in place.
- `gw.house0.layout` 000: the multichannel relay component and the
  generic sim relay leave the `Components` union (the scada builds House0
  relays on per-relay components against the Krida board record); axiom
  16 `BoardResolution` resolves every i2c relay and DAC output through
  its board component to a name in the board's device-type record; axiom
  17 `BufferTank` states the family invariant (the `buffer` node and
  its three depth channels) in the word so scada code can ask the layout
  and assume nothing. `sim.pico.flow.module.component.gt` and
  `sim.pico.btu.meter.component.gt` join the union.
- `sim.pico.flow.module.component.gt` 000 and
  `sim.pico.btu.meter.component.gt` 000 (new, staging), on the sim tank
  pattern: the real word's field set plus `SimLifeS` / `SimRebootS`, with
  `SimulatesTypeName` / `SimulatesVersion` pinning the mirrored word, so a
  simulated layout can drive `ApiFlowModule` and `ApiBtuMeter`.
- Registry: `gw.house0.layout` 000 and both ops words carry a fresh
  `created` (a version's stamp may not precede its dependencies'); the
  three words are staging.

Runtime regenerated; suite green; `sema validate` passes the House0 sim
pair, beech and maple against the edited layout word. The ops fixtures
in tlayouts fail until the gens regenerate them (the two renamed fields),
which is the downstream wave with scada and the vendored snapshots.

## 2026-09-15 — publish the alerter words; enum default is the decode fallback; a oneOf over enums is discriminated (OPS-547, `3de1363` on dev)

One squashed commit (the earlier publish commit and three follow-ups
were rewritten before sema's launch). What it holds:

- `gw.house.alert.kind` goes staging to published, and is the House
  branch of the new word.
- `gw.alert` (staging) carries every subject and both transitions, so a
  notifier decodes one type and a journal keeps one table: a `Category`
  (`gw.alert.category`: House, Fleet, PlatformService) that selects
  which kind enum `Kind` belongs to (a `oneOf` over
  `gw.house.alert.kind`, the new `gw.fleet.alert.kind` and
  `gw.platform.alert.kind`; axiom 1), a `State` (`gw.alert.state`,
  literal: Firing, Resolved) in place of a raised/cleared pair (axiom 3
  ties `ResolvedMs` to Resolved), and an optional `AboutGNodeAlias` that
  House requires and that must name a terminal asset (axiom 2). The
  category and kind enums open `Unknown`-first.
- `gw.house.alert` and `gw.house.alert.cleared`, never served or used
  beyond the alerter's own snapshot, are removed outright (definitions,
  registry, hash pins, runtime, templates, indexes). A pre-launch
  exception to published immutability, not a precedent.
- The axiom template decodes `Kind` with the enum `Category` selects:
  the runtime's string enums fall back to their default on an unknown
  value, so a plain union let the first branch swallow every value
  (`AllHousesSilent` decoded as house `Unknown`). The dispatch rejects a
  value that belongs to another category's enum and keeps the
  newer-version fallback for the selected one.
- The spec states both facts it was missing: `authoring/enums.md`
  "Required Fields" says at `default` that an unknown value decodes to
  it; `authoring/types.md` "Composition Rule" requires a `oneOf` over
  enums to be discriminated by a sibling enum property, stated by axiom
  and decoded by that discriminator.

## 2026-09-15 — minor (`4d7d2ea` on jm/nolan-stash-elt-names)

Stashed Nolan axioms: store elements spelled per tank.

The stashed `x-gridworks.axioms` for `gw.nolan.layout/000` still named
the store-tank elements `store-top-elt` / `store-bottom-elt` and their
power channels, spellings the word, the gens and the fixtures retired
for `tank1-top-elt` / `tank1-bottom-elt` (`e625ff6`). Brought to the
per-tank spelling so dropping the block back into `000.yaml` pins no
retired name. Doc-only: the stash is markdown the sema tooling skips.
Made without the `sema/spec` read, on the human's instruction.

## 2026-09-15 — Add gw.house.alert, gw.house.alert.cleared, gw.house.alert.kind (staging) (`411d947`)

The vocabulary the broker alerter (OPS-545) emits: a service reporting on
a house, with the readings that fired it as `channel.readings` evidence.
`glitch` was not grown because its subject differs (a node reporting on
itself). `gw.house.alert.kind` is a versioned enum, one value per
detector, named for the condition a human acts on rather than the
detector's mechanism; thresholds live in the value descriptions so a
tuned threshold does not rename a kind. Its first value and default is
`Unknown`, so a decoder on an older enum version that meets a later kind
falls back to something a manager drops rather than to a no-data page.
Axiom 1 on both types, TerminalAssetAliasConstraint as
`synced.readings.bundle` states it: `AboutGNodeAlias` names the house's
terminal asset (suffix `.ta`), never its scada, so a house whose scada
is replaced keeps its alert history. Staging for the dev-broker phase; the three words are
promoted before the alerter's shadow run against hw1.

## 2026-09-15 — House0 layout word: axiom 8 no longer requires `sieg-flow-hz` (`8e56c4e` on jm/house0-sieg-flow-hz)

`SiegManifoldChannels` required `sieg-flow-hz`, which only a standalone Hall
pico produces; maple's sieg-flow comes from its sieg-btu, which reports gpm
with no raw hz channel, so the real layout failed the word. The `-hz`
channel is never a requirement — a BTU-sourced or derived flow has none —
so the axiom keeps `sieg-cold`, `sieg-flow` and the two hp-loop relay
channels. Staging, edited in place; the axiom template and rendered runtime
follow. Rung 4 of correct-house0 (OPS-392).

## 2026-09-13 — House0 layout word: axiom 10 binds each 0-10V output to a DAC output component; axiom 15 ComponentBinding (`8c21017`, titled "improvements to house0 layout")

`gw.house0.layout/000` (staging, edited in place) catches up to the Nolan
word now that the House0 fixtures carry per-node components. Axiom 10
`RequiredActuators` gains clause c: each of `dist-010v`, `primary-010v`
and `store-010v` has a ComponentId that is an `i2c.dac.output.component.gt`
in Components (Nolan axiom 5c's wording, for three nodes). New axiom 15
`ComponentBinding`, Nolan axiom 7 verbatim: every component referenced by
exactly one ShNode, the node's Name being the part's identity in the house
and the ComponentId the replaceable instance. House0 could not carry it
while the krida multichannel relay component was shared by fourteen relay
nodes. Runtime axiom template extended to match; indexes rebuilt.
---

## 2026-09-12 — The 0-10V power-on level moves to operational-params; dac.output.config is wiring only; Gp8403 (`9cdeec5`)

**What:** new type `zero.ten.power.on/000` (staging: NodeName,
PowerOnVoltsTimesTen; Axiom 1 TenVoltCeiling, template, fixture and
test). Both operational-params words gain the required
`ZeroTenPowerOnList` (Axiom 2 ZeroTenPowerOnNodeUniqueness; the window
axiom renumbers to 3; `created` re-stamped to the sitting, dependency
ordering). `dac.output.config/000` drops PowerOnRawValue, PowerOnVref,
PowerOnGain and its EepromRanges axiom (template and tests retired;
the `i2c.dac.output.component.gt` example and fixture follow).
`i2c.dac.type/000` appends `Gp8403`. `dfr.component.gt` and
`dfr.config` get `replaced_by` (i2c.dac.output.component.gt,
dac.output.config) and leave `gw.house0.layout`'s Components union.
Indexes rebuilt, runtime regenerated. All edits in place: every word is
staging.

**Why:** the power-on level is what a pump does with the scada down, a
per-house choice, so it is operational rather than wiring, in the unit
the AnalogDispatch command and the VoltsTimesTen channel already use.
Chip and board facts (code span, reference and gain bits, full-scale
terminal volts, whether the chip stores a power-on value) are fixed by
the choice of device and stay in scada driver tables, so nothing else
is added to the DAC words. The GP8403 value lets the House0 board
record carry its DFRobot modules as DAC entries, which puts House0's
0-10V outputs on the same per-output component and actor arm as the
gw108's. Design: OPS-392.

## 2026-09-12 — House0 relays on per-relay components against the Krida board record; one I2C actuation path (`cf310df`)

**What:** `gw1.scada.device.type.gt/000` (staging, in place) gains the
required `RelayEnergizedLevel` field (`non.negative.int`) with Axiom 5
`RelayEnergizedLevelRange` (0 or 1), the axiom template, fixtures for the
new axiom and the existing ones, and the registry summary updated. Indexes
rebuilt, runtime regenerated. Authored 2026-09-10 on local dev as 7d58bd1;
rebased onto origin/dev after the async.btu.params merge, with the registry
`last_updated` stamp resolved to the later value.

**Why:** which expander pin level energizes a relay coil is a fact of the
board's driver circuit, not of its expander chip, so it sits on the board
record beside the expanders rather than on `i2c.expander.type`. The Krida
board is active-low; without the field the scada would have to hard-code
polarity per board. The relay actuation work on gridworks-scada
(`1a7a41d1`) reads it.

## 2026-09-12 — promote to staging; add baseurl.failure.alert (`bdaf9b3`)

**What:** new type `baseurl.failure.alert/100` (HwUid, ActorNodeName as
`spaceheat.name`, BaseUrl, Message), registered from the wire shape the
picos have posted since the pico overhaul, with a runtime fixture and
test. Four promotions bottom-up via `sema promote`: `pico.board.variant/000`,
`tank.module.params/200`, `async.btu.params/100`,
`baseurl.failure.alert/100`, each pinned in `published_hashes.yaml`.
Indexes rebuilt, runtime regenerated.

**Why:** the picos posting these words run in real houses, and staging
vocabulary is dev-broker only, so the whole cluster has to be published
before the scada side (gridworks-scada PR 575) merges. `baseurl.failure.alert`
had no Sema word at any version; gwsproto carried a `000` label that never
matched anything on the wire, so only `100` is registered. Publishing
`async.btu.params/100` required its `pico.board.variant` pin to go first,
and `tank.module.params/200` rides along for the same reason.

## 2026-09-11 — Add async.btu.params version 000 and 100 (`35c6efb`)

**What:** new type `async.btu.params`: `000` published from the shipped
gwsproto AsyncBtuParams wire shape, `100` (staging at this commit) adding
required `PicoBoardVariant` (`pico.board.variant/000`) and
`MicropythonVersion`. Axiom 1 (ReadCtVoltage iff CtChannelName) on both
versions; the 000→100 upgrade refuses without context since only the
posting pico knows its board. Fixtures and runtime tests for both versions.
Indexes rebuilt, runtime regenerated.

**Why:** the async BTU meter pico now reports its board and MicroPython
release at the params handshake, mirroring `tank.module.params/200`, so
the scada can hold the reported board against the layout. First
teammate-authored Sema word.

## 2026-09-10 — i2c.expander.type enum, ExpanderType on i2c.expander, SimKridaDoubleRelayBoard16 (`f1e551c`)

**What:** new versioned enum `i2c.expander.type/000` (`Tca9555`,
`Pcf8575`, default Tca9555) in the `i2c.dac.type` / `i2c.mux.type`
pattern. `i2c.expander/000` (staging, in place) gains the required
`ExpanderType` field referencing it; the registry summary and structural
dependencies follow, and the board-record example and the two
`gw1.scada.device.type.gt` runtime fixtures carry the field.
`gw1.sim.device.type/000` (staging, in place) appends
`SimKridaDoubleRelayBoard16`. The created-timestamp cascade forward-bumps
`i2c.expander`, `gw1.scada.device.type.gt`, `gw.nolan.layout` and
`gw.house0.layout` (all staging) to the enum's stamp. Indexes rebuilt,
runtime regenerated.

**Why:** the relay decommission on House0 (krida-retirement rung 3) puts
the Krida panel's relays on the same board-resident I2C path as gw108's,
and the two boards' expanders speak different bus protocols: TCA9555 has
addressed output, input and configuration registers, PCF8575 is one
quasi-bidirectional port written and read as a word. The relay and bus
actors need the chip declared on the board record rather than inferred
from the DeviceType name. The simulated Krida value lets the House0 sim
layouts run the same path against fake silicon, which is what
`gw1.sim.device.type` exists for.

---

## 2026-09-10 — promote turn.5v.on.off/000 and five.v.boss.state/000 to published (`e96229d`)

**What:** the two five-v-boss enums flip staging → published (`sema promote`,
pins recorded, public registry regenerated). Enums, no dependencies.

**Why:** the five-v-boss hold was witnessed on spruce 2026-09-09 (TurnOff →
FiveVOff, five picos flatlined through the hold, cycler cycled nothing,
TurnOn), which was the stated condition. The rest of that wave
(`new.command.tree/003`, `spaceheat.node.gt/303`,
`scada.control.capabilities/002`, `sim.pico.tank.module.component.gt/001`,
`gw1.actor.class/014`) stays staging by decision.

---

## 2026-09-10 — patch old layout.lite's to match the wire in Dec 2025 (`f3349f4`)

On `dev`. `layout.lite` 005 and 006 take `TankModuleComponents.items`
back to the `oneOf` of `pico.tank.module.component.gt` 010 and 011, with
the deploy-lag note (011 arrived 2025-12-05; some houses emitted v010
tanks under these layouts through 2025-12-12), and the 010 dependency in
the registry. Hashes re-pinned, indexes rebuilt, runtime regenerated so
the two old versions import the 010 class.

**Why:** an in-place correction to two published words under the
bootstrap allowance: the December wire data is the authority, and the
journal's back-fill must decode it. The union had lived only in
journalkeeper's vendored snapshot, where a regen erased it; canonical
here, every consumer keeps it.

## 2026-09-09 — promote single.pico.state/000 to published (`a96abb4`)

On `jm/promote-single-pico-state`. The pico-cycler's per-pico
`machine.states` rows carry this enum, and the roster is going onto the
deployed spruce line, where words that cross the wire to the production
broker must be published. Promotion record only: the `status` flip, the
sha256 pin in `published_hashes.yaml`, the regenerated public index.

## 2026-09-09 — TaDeed words: ta.validation.state, ta.deed, slow.contract.rejection (`12a608f`)

On `dev`, all three staging. `ta.validation.state` is
the enum a TaValidator's finding is recorded in (`UnValidated` default,
`ValidatedRealAssetAndGps`, `ValidatedRealAssetIncorrectGps`,
`ValidatedSimulatedAsset`). `ta.deed` v000 is the first-pass deed: TaId,
TaAlias, ValidationState, ValidatorAlias, IssuedS, with axiom 1 refusing a
simulated-asset deed on a world-universe alias. `slow.contract.rejection`
v000 is the scada-to-LTN answer to a contract offer it will not take:
FromGNodeAlias, the offered ContractId, the scada's ValidationState as
cause, MessageCreatedMs.

**Why:** the scada's `is_simulated` bit conflated three questions (sim
time, which silicon, may it trade); the board record took the silicon
question and these words take the trading one, so a scada reads a real
deed and refuses LTN offers while `UnValidated` instead of a placeholder
file's existence deciding. The rejection is its own word because a
heartbeat presumes a contract the scada has started, and the published
`slow.dispatch.contract.status` enum cannot grow a value in place. The
signature over the deed and the owner principal are not in v000: the
signing convention and the principal word are still open in the deeds
exploration.

## 2026-09-08 — five-v-boss words: turn.5v.on.off, five.v.boss.state, gw1.actor.class/014 and the spaceheat.node.gt/303 cascade (`a241693`)

Branch `jm/five-v-boss-words`. The scada gains a command node above the
pico-cycler that can hold the picos' 5 V supply off (a pico swap on site
had to pull the supply by hand). Two new enums, staging: `turn.5v.on.off`
(`TurnOn`, `TurnOff`) is the hold vocabulary a boss names on an
`fsm.event`; `five.v.boss.state` (`PicoCycler`, `TurningOff`, `FiveVOff`,
`TurningOn`) says who owns the vdc relay. A new actor means
`gw1.actor.class/014` (`FiveVBoss`), and that pulls the same chain the
`HpTwin` bump did on 2026-08-12: `spaceheat.node.gt/303` pins 014; the
staging words that carry nodes (`gw.nolan.layout`, `gw.house0.layout`,
`layout.lite/013`) move to 303 in place, with the two layout words'
command-node axiom now requiring `five-v-boss` and their ActuatorLeaves
axiom admitting the class; the published referrers get staging versions
pinned to 303, `new.command.tree/003` and `scada.control.capabilities/002`.
The capabilities word's axiom 4b relaxes from one interface per node to
one per (node, vocabulary), since five-v-boss carries both
`turn.5v.on.off` and `reboot.picos`. Every new version stays staging
until the spruce witness. The three staging referrers' `created` stamps
move forward to the wave's stamp (dependency ordering), the scaffolded
axiom validators for 303 / 003 / 002 are ported from their predecessors,
the three upgrade functions are written (302→303 is a version lift), and
`new.command.tree/002`, superseded without an example, gets the one the
snapshot round-trip needs; its published-hash pin is rewritten for that
example only (`published_hashes --rewrite`), the README records that
this is the sanctioned re-pin case, and a sema design proposes teaching
the pin to hash the schema without its examples. `pico.cycler.state`, `pico.cycler.event`,
`reboot.picos` and `single.pico.state` are unchanged: the cycler itself
is untouched by the design.

## 2026-09-08 — report.event v004 published; gw.dispatch.nack answers the sender, not the boss; new admin-scada words published (`a6148da`)

Branch `jm/admin-scada-published`. `gw.dispatch.nack/000` (staging, edited
in place) drops axiom 1 (`ToHandleIsBoss`) and rewords `ToHandle` as the
refused command's `FromHandle`: a NotMyBoss refusal goes back to whoever
sent the command, who by definition is not the boss of the node's live
handle (admin sending to `admin.relay` while the relay lives at
`auto.relay`), so the axiom could never hold on the one reply it exists
for. The ack keeps its axiom. Then the admin-scada command vocabulary is
promoted staging to published, bottom-up, because those words start
crossing between production instances this afternoon and published is
the status that may travel outside dev brokers. The orphaned axiom
template for the dropped axiom goes with it. Fourteen words in all: the
ack/nack pair, `analog.dispatch`, the command-interface pair and their
enums, and `scada.control.capabilities/001` with its closure
`spaceheat.node.gt/302` and `gw1.actor.class/013`. The capabilities word
is the admin panel's contract with a production scada, and every idea
still open for the command surface fits it as an entry or a vocabulary,
not a field; if rung 2 moves the interface onto the ShNode word that
becomes 303 and a 002 by the normal path. `spaceheat.node.gt/302` is
carried by `layout.lite` and `new.command.tree` over the wire anyway.

The scada on `jm/spruce-unlimbo` has
sent every report under `report.event/004` while the registry held it
as a draft with the `/draft/` URL and no example: a draft on the
production wire the moment spruce connects. The version is `003` plus
three axioms tying the envelope to its report (MessageId to Report.Id,
TimeCreatedMs to Report.MessageCreatedMs, Src to Report.FromGNodeAlias),
which the scada meets by construction and gwsproto already enforces. It
gets the canonical `$id`, the `003` example carried forward, an upgrade
template from `003`, staging, and promotion in one sitting.
`new.command.tree/002` is promoted with it: authority-only, closure
published since `spaceheat.node.gt/302` went; its axiom 2 names actor
classes by name, so a new actuator or command-node class will mean a
003, accepted as the price of a wire-checkable invariant. With these
every word the scada emits on the LTN and admin links is published
except `layout.lite/013`, which the scada no longer sends.

## 2026-09-08 — Merge jm/command-interface into jm/pico-params (`21a9b06`)

Merge commit so dev carries both branches. Resolution: `metadata.
last_updated` keeps the later stamp, indexes and runtime regenerated.
Also folds one edit: the `tank.module.params/200` example drops its
`"PicoAB": null`, since sema's canonical dump omits absent optionals and
the gwsproto conformance re-dump was flagged as drift.

## 2026-09-08 — add tank.module.params v200 (`d103725`)

Branch `jm/pico-params`. The tank-module pico's params post has been a
hand-built dict on the wire for a year with no registry entry (its
gwsproto twin pins version 110 and sits on the twinless allowlist). It
now has one. Version 110 is registered published, mirroring the wire
byte for byte, including axiom 1 (PicoAB in a or b). Version 200,
staging, adds two required fields so the scada can see what board a pico
is: `PicoBoardVariant` (new staging enum `pico.board.variant`, default
`Unknown` so an unrecognised board shows up as such rather than being
coerced to a real one) and `MicropythonVersion` (live telemetry from
`os.uname()`, never persisted). Link type had been unobservable on the
LAN, and the layout does not carry it; the params post is the one
handshake every pico already does, so it carries the self-report. The
110 to 200 upgrade refuses with `UpgradeRequiresContext`: a 110 message
cannot know its board. Version 200 rather than 120 tracks the number the
firmware branch already sends.

## 2026-09-07 — capabilities axiom 4 reads the cover off handle prefixes (`59530ac`)

Branch `jm/command-interface`. The cover rule as first written required
an interface for nodes whose Handle has exactly two tokens, which only
holds while admin is the tree root; the scada builds the message from
the layout's live handles, and under local control a relay's Handle is
`auto.lc.n.<relay>`. The rule is now prefix-based: a node gets an
interface unless its Handle extends a `CommandNodes` entry's Handle. Same
meaning (an interior node keeps its subtree), true under every authority.
Runtime template and the sema tests follow.

## 2026-09-07 — command interfaces: scada.control.capabilities becomes the cover of the tree (`343fc9e`)

Branch `jm/command-interface`. `scada.control.capabilities/001` (staging,
edited in place) drops the required Krida `I2cRelayComponent`, which no
Nolan house could emit and which tied the admin projection to one board,
the opposite of the word's purpose (decouple admin from layout churn).
In its place: `CommandNodes` (interior nodes that take event commands,
hp-boss and the pico-cycler) and `CommandInterfaces`, one
`gw.command.interface` per node the tree root commands directly. Axiom 4
is rewritten as the cover rule the scada executor already states
(capabilities is the cover of the command tree, not the tree): the
interface set equals the relay and command nodes whose Handle is
`<root>.<Name>`. A relay under an interior node (the cycler's vdc relay,
hp-boss's ops relay) is listed for its state and commanded through its
owner, which is what retires the admin client's hp-boss rewrite pair.
DacNodes take an analog value and carry no interface. `created` bumped
forward to satisfy dependency ordering (unpushed staging referrer).

New staging words: `gw.command.interface/000` (ActorName, EventType,
StateType, Commands; axioms: non-empty, events and states are values of
the named enums for the six vocabularies the scada speaks today),
`gw.command.transition/000` (the `{Event, ToState}` pair, a named type
because axioms may not reach into inline objects), and the three enum
words the interfaces name that gwsproto held without a word:
`turn.hp.on.off` (literal), `hp.boss.state` (versioned; the `gw1` prefix
gwsproto carries is dropped), `pico.cycler.state` (versioned). Runtime
counterexample tests added for both types' axioms.

## 2026-09-07 — add the scada dispatch ack/nack pair and the pico-cycler words


Branch `jm/pico-cycler-words`, six new staging words. `gw.dispatch.ack` /
`gw.dispatch.nack` are the scada's acceptance layer for a command from a
boss: the target node answers its boss directly, correlated by the
command's `TriggerId`, success or refusal read off the TypeName; the nack
carries a reason from `gw.scada.cmd.refusal.reason` (Busy, NotMyBoss,
UnknownEvent, OutOfRange, NotAControlNode; default Unknown). The pair is
scada-shaped on purpose (handles as addresses); other boundaries coin
their own twins, the pattern the registry twins already follow. Outcome
stays `fsm.full.report`. `analog.dispatch` is registered to match gwsproto
(it already carried `TriggerId`, so one correlation key covers every
dispatch). `reboot.picos` and `pico.cycler.event` are the cycler's command
and event vocabularies that gwsproto held without a word. Also picks up
the `sim.pico.tank.module.component.gt` 000 upgrade docstring that the
previous commit's regen missed.

---

## 2026-09-07 — bump sim pico for better testing

Branch `jm/pico-cycler-words`. `sim.pico.tank.module.component.gt/001`
(staging, edited in place) gains two optional `positive.int` fields,
`SimLifeS` and `SimRebootS`: seconds a simulated pico posts after each boot
before going silent, and seconds after the vdc relay closes following an
open before it boots again. Absence means absence (never dies / stays
dead). The scada's tank-module actor runs a simulated pico from them so the
pico-cycler loop can be exercised on a sim layout; until now every sim
layout declared a sim pico that nothing fed. Runtime regenerated; the
000→001 upgrade docstring mirrors the new summary.

## 2026-09-07 — single.pico.state: staging enum for a pico's health as the cycler sees it

Branch `jm/pico-cycler-words`. New versioned enum `single.pico.state/000`
(staging): Alive, Flatlined, Zombie, the per-pico state the scada's
pico-cycler has kept in-process. Registered so the cycler can report each
pico through `machine.states` and the journal holds the roster over time;
"which pico provoked this power cycle" is then read off state instead of
a free-text cause string on `fsm.atomic.report` (a branch that added such
a string to a published word in place was not merged). Default is
`Flatlined`, so an out-of-vocabulary value coerces to a sick pico, never a
healthy one. `versioned` because a health roster may grow a value.


## 2026-09-07 — gw.adc.waveform: staging word for one burst of ADS1115 conversions

Branch `jm/adc-waveform-word`. New type `gw.adc.waveform/000` (staging):
one burst of raw conversions from one input of an i2c ADC, with the
chip (`i2c.adc.type`), its bus address, the PGA full scale, the
configured data rate, the message creation time (`MessageCreatedMs`, the
name JournalKeeper already keys `created_at` on for scada messages), the
wall clock of the first conversion, and a host-timed microsecond offset
per code. The word is
the capture record for the CT measurement chain (OPS-518): the bench
harness on honeysuckle writes instances of it directly, and the fold
reads them. Offsets ride along because the pi cannot see the chip's
conversion-ready signal, so a polled burst cannot promise one clean
conversion per slot; the bench decides whether they can be dropped, and
staging lets that happen in place. CT meaning (ratio, loops, burden)
stays out of the capture word and goes to the component vocabulary.

---

## 2026-09-06 — promote the FIS words

Branch `jm/publish-fis-words`. Five promotions, bottom-up, nothing else:
`fis.authorization.decision/000`, `fis.authorization.reason/000`,
`fis.connect.claims/000`, `fis.instance.authorization.event/000`,
`g.node.instance.gt/001`. The FIS staging box (`hw1__2`) is a hybrid
broker and staging vocabulary is dev-brokers-only, and the claims word
crosses the wire on every connect, so the whole FIS snapshot closure goes
published before the box serves anything. The auth event and the lease
row only live in FIS's own Postgres, but publishing them with the claims
word gives the FIS snapshot one status and lets its regen drop
`--allow-staged`. The dev battery (27/27) is the evidence the shapes are
right; hash pins recorded, public registry regenerated.

## 2026-09-04 — layout words: secondary-010v required on Nolan, writer trio dropped (`d6f59e7`)

Branch `jm/dac-word-gate`. Both layout words are `staging`, edited in
place. `gw.nolan.layout` axiom 5 `RequiredActuators` gains clause c:
a `secondary-010v` node with ActorClass `ZeroTenOutputer` whose
ComponentId is an `i2c.dac.output.component.gt` in Components. The
0-10V output is an actuator on the relay pattern now (scada `341c99de`),
so the layout word pins it the way it pins the plant relays; the Nolan
fixture already carries the shape. Both `gw.nolan.layout` and
`gw.house0.layout` drop the orphaned writer trio
(`i2c.dac.writer.component.gt`, `sim.dac.writer.component.gt`, and
through them `i2c.dac.channel.config`) from their Components unions and
structural dependencies: the writer actor and its gwsproto mirrors are
gone, so the words reached the tlayouts snapshot closure with no
consumer, which is what the scada reverse-conformance allowlist named.
The orphaned words stay registered with `replaced_by`. The House0
`*-010v` nodes keep Name and ActorClass only: their per-output word and
ComponentId clause wait for the krida shift, where the DFR multiplexer
code is rewritten. Runtime: axiom 5 template gains clause c and the runtime
regenerates; the rejecting test for clause c is the gwsproto mirror's,
in scada.

---

## 2026-09-04 — fis auth words from dev to staging (`3a51a28`)

Branch `jm/fis-auth-event` (stand-up-fis step 6). The three words the FIS
auth event needs were `draft` since March, drafted before the gate existed,
and drafts are excluded from runtime generation, so FIS could not emit the
event. Reshaped in place (draft is mutable) to match the built gate, then
flipped to `staging` together, bottom-up: `fis.authorization.reason` now
carries one value per `/auth/user` verdict path (`MalformedRequest`,
`PrincipalNotFound`, `PrincipalSuspended`, `RunOutsideUniverse`,
`NotInRegistry`, `AliasMismatch`, `ClassMismatch`, `InstanceRevoked`,
`KillUnconfirmed`, `LeaseRace`, `IdempotentReconnect`, `Superseded`;
default the deny `MalformedRequest`, since unknown values coerce to the
default); `fis.authorization.decision` is unchanged in values;
`fis.instance.authorization.event` keys on `PrincipalId` (the cert CN, a
service or a GNode, not `GNodeId`) and `InstanceId`, adds required `Run`
(`universe.run`), makes `Alias` and `GNodeClass` optional AMQP-only claims,
drops the two broker-side fields the gate never sees, and declares a
Reason → Decision projection with the axiom that references it, so a
record cannot pair an authorized decision with a deny reason. `created`
on all three reset to the reshape time: adding `universe.run` (created
2026-08-14) as a dependency would otherwise break dependency ordering,
and the versions were being rewritten anyway. Enum files' owner corrected
to match the registry (`jessica-millar`). `$id`s move off `/draft/`.
Indexes rebuilt; axiom template scaffolded and filled; runtime
regenerated for the three words.

---

## 2026-09-03 — add command tree axioms (`818fa11`)

The layout's authored handles are the initial command tree, but only
`new.command.tree` checked their shape; a layout could ship an orphan
prefix or a relay with a child and fail only when the scada built its
first tree. Both layout words now carry the tree word's two axioms with
identical wording (House0 13 and 14, Nolan 11 and 12), the axiom name
being the cross-word mirror key. The tree word keeps its own copies:
every published tree must hold on its own after the scada rewrites
handles. In place, both words staging; both sim fixtures validate.

---

## 2026-09-03 — Adjustments to GwHydronic (`1d36354`)

The control family is the layout word's own TypeName, so a per-word
strategy label is invariant across every instance and not a data field,
the rule that retired SiegLoopPlumbed. In place (staging); the scada
LocalControl loader now dispatches on the loaded word's class.

---

## 2026-09-03 — CommandableHeatPump: Hydronic.HpCommandNodeName, layout-word axiom, ActuatorLeaves on new.command.tree (`998b9c7`)

A heat pump becomes commandable by declaration, not by vocabulary:
`gw.hydronic` gains optional `HpCommandNodeName`, the ShNode (hp-odu,
hp-idu or hp-ctrl-box) that takes commands under hp-boss; absent means
nothing commands the heat pump and hp-boss stays dormant. Both layout
words gain the biconditional `CommandableHeatPump` axiom (House0 12,
Nolan 10: declared ⇒ that node exists with a ComponentId, ActorClass
HpTwin and hp-boss as handle parent; every HpTwin node is the declared
one), and `RequiredHeatpumpEquipment`'s NoActor clause defers to it.
`new.command.tree/002` gains axiom 2 `ActuatorLeaves`: every actuator
is a leaf and every leaf is an actuator or a command node, the
wire-checkable half of the command-forest invariant; dormancy of leaf
command nodes is code territory and goes in the extended description.
All staging, in place; the fixtures hold as they are (undeclared).

---

## 2026-09-03 — layout.lite/013: Strategy becomes HardwareLayoutTypeName (`7c3e0bd`)

`Strategy` was a free string filled from the scada's flow-manifold
variant, a three-value enum with no sema word whose Nolan value was
never assigned; nothing downstream read it. The projection now carries
the TypeName of the layout word the scada loaded, typed as the
`left.right.dot` format rather than an enum of layout words: the
family discriminator is the word's own identity, and a format keeps
`layout.lite` free to publish while the layout words stay staging and
new families arrive. In place: 013 is staging.

---

## 2026-09-03 — gw.hydronic: drop SiegLoopPlumbed and UseSiegLoop; UseSiegLoop joins gw.house0.operational.params (`8451769`)

The two Siegenthaler-loop flags leave the shared hydronic block, in
place (both words staging). `SiegLoopPlumbed` is invariant for a layout
word that means has-sieg, and a value fixed across every instance is
not a data field; the scada derives has-sieg from a SiegLoop-classed
node instead. `UseSiegLoop` is an operational fact (the scada runs the
loop or leaves sieg-loop and hp-boss dormant), so it moves to the House0
operational-params word as a required boolean. Axiom 1
`SiegLoopControlImpliesPlumbed` retires with the fields and the rest
renumber from 1; the "using implies present" obligation becomes a scada
assembly check across the layout ⊕ ops pair. Nolan's ops word does not
gain the flag: Nolan has no loop, and an always-false field is the same
invariant.

---

## 2026-09-02 — gw1.sim.device.type: SimHpIdu (`0496374`)

The simulated House0 pair needs an indoor-unit part beside `SimHpOdu`:
`SimHpIdu` joins the sim vocabulary on the same non-descript rule
(inventory only, nothing talks to it). Staging, so appended in place.

## 2026-09-02 — gw.house0.layout: RequiredActuators + RequiredHeatpumpEquipment; hp parts on device.component.gt (`dfe93be`)

The House0 word gains the two equipment axioms Nolan landed in
`e625ff6`, appended as 10 `RequiredActuators` and 11
`RequiredHeatpumpEquipment` (the cross-layout mirror key is the axiom
name, so House0 keeps its existing numbering). Clause a names the
unconditional beech/maple actuators: the eleven plant relays with
ActorClass Relay and the three `*-010v` outputs with ActorClass
ZeroTenOutputer, Name + ActorClass only — a ComponentId obligation on
the outputs waits for the DAC output actuator. Clause b is Nolan's
zone-circuit clause verbatim. RequiredHeatpumpEquipment names `hp-odu`
and `hp-idu`: a House0 home is a split system whose indoor unit does
the refrigerant-to-water exchange, and both carry a component. The
Components union admits `device.component.gt` for those parts and the
DeviceTypes union `hp.device.type.gt`; `gw1.actor.class:013` joins the
axiom dependencies.

## 2026-09-02 — next pass nolan.layout updates (`e625ff6`)

The Nolan word's axioms 3-5 reshape into the tiers the scada names
classes already follow, so the two layout words read the same way:
3 `CoreShNodesExistenceAndActorClass` (identical wording to House0's,
exact-match on the core names), 4 `CommandNodesExistenceAndActorClass`
(n, pico-cycler, hp-boss; pico-cycler leaves the actor list for the
command skeleton), 5 `RequiredActuators` (RequiredRelays generalized;
the same plant relays plus the circuit relay binding), 6
`RequiredHeatpumpEquipment` (hp-odu and hp-ctrl-box leave the command
nodes for the inventory they are: each with a component, NoActor; the
gw108 board is deliberately NOT required, since a layout does not
determine its board), 7 `ComponentBinding` (every component referenced
by exactly one node: the node's Name is the part's identity in the
house, the ComponentId the replaceable instance), then RequiredSensing
and SingleStoreTank renumbered 8 and 9. The `secondary-010v` output
joins RequiredActuators with the DAC actuator commit, not here, because
the fixture cannot carry the new component until the actor takes it.

Store-tank element names go per-tank in the same edit: the relays are
`tank1-top-elt-relay` / `tank1-bottom-elt-relay` and the power channels
`tank1-top-elt-pwr` / `tank1-bottom-elt-pwr`, with the buffer power
channels `buffer-top-elt-pwr` / `buffer-bottom-elt-pwr` (element first,
then the measurement, matching the relay names). Runtime template ported
to the new numbering; `gw1.actor.class:013` declared as the axiom
dependency the ActorClass literals make it.

## 2026-09-02 — DAC output words + disjoint sim device types; heat-pump nameplates for maple and beech (`912660c`)

The 0-10V output becomes an actuator on the relay pattern, so the
chip-level DAC writer gives way to a per-output component:
`i2c.dac.output.component.gt` (board-resident, `DacName` against the
board record, exactly one config) and `dac.output.config` (the relay
control-config analog: `ChannelName`, `ActorName`, `DacChannel`, the
EEPROM power-on trio with the range axiom carried over). The writer
trio (`i2c.dac.writer.component.gt`, `i2c.dac.channel.config`,
`sim.dac.writer.component.gt`) is orphaned in place with `replaced_by`;
the layout words' Components unions gain the output word and keep the
writer until the Nolan regen drops it. No `sim.dac.output` word: the
simulated Nolan DAC rides the simulated board through the board-resident
word, and nothing consumes a standalone sim DAC.

Simulated devices get their own enum, `gw1.sim.device.type`, disjoint
from `gw1.device.type`: membership is a type, so scada tells simulated
from real by `isinstance` over the union instead of a `GridworksSim`
prefix match. The four `GridworksSim*` values move across as `SimGw108`,
`SimSensor`, `SimRelayBank`, `SimPowerMeter`; `SimSamsungAE055FEYMCG`
(the control box the sim Nolan pair practises modbus against) and
`SimHpOdu` (nothing talks to the outdoor unit) join them. A sim value
exists only when a sim actor speaks the real device's protocol, which
is what keeps the enum small.

`gw1.device.type` gains the maple Ecodan pair (`MitsubishiWUZSA48NMZ`
outdoor, `MitsubishiERSFNM6E` hydrobox) and the beech/oak LG pair
(`LGARUM048GSS5` Multi V outdoor, `LGARNH423K3A4` Hydro Kit High Temp).
Both indoor units do the refrigerant-to-water exchange, unlike the
Samsung control box; the node name `hp-idu` is reserved for that kind
in the layout words. Runtime regenerated; rejecting tests per axiom
clause.

## 2026-09-02 — gw108 now has revB (`99ffd4f`)

The next board rev has significant changes, so the current board earns
its rev in the name; we know it well enough to drop the Gridworks
prefix: `GridworksScadaGw108` → `Gw108RevB`, and `GridworksGw101` →
`Gw101` in the same spirit. Staging in-place renames in
`gw1.device.type/000` (values, descriptions, and the type-file
examples/prose that named them — scada.board / gw108.vdc.relay /
gw108.gpio.sensor / gw1.scada.device.type / pico.btu.meter); runtime
regenerated. `GridworksSimGw108` deliberately keeps its name for now —
the `GridworksSim` prefix is load-bearing for the derived
`is_simulated`. Deployed spruce's artifact renames at the coordinated
dev-wave regen.

## 2026-09-01 — layout-word axiom reshape + HpTwin: core/command tiers, sieg unconditional, board actors out (`2649929`)

In-place staging edits to both layout words (branch
`jm/layout-word-axioms`). gw.house0.layout now MEANS has-a-siegenthaler
loop (beech, maple); the sieg-less homes (oak, fir, elm) get the coming
gw.house0.no.sieg. Axioms renumbered 1-9: EssentialNodesExistence splits
into CoreShNodesExistenceAndActorClass (Name/ActorClass pairs +
admin/auto handles, exact-match) and CommandNodesExistenceAndActorClass
(the command skeleton — n/backup/scada-blind, pico-cycler, and hp-boss +
sieg-loop UNCONDITIONAL: having the loop is topology, using it is
operational, dormant when unused); RequiredSensing added (dist-flow,
store-flow — grows with the fixture surface); SiegManifoldChannels
unconditional and grown to the beech-observed surface (sieg-cold,
sieg-flow, sieg-flow-hz + the two valve-observation relay channels);
SiegActorConsistency dropped (its clause b was the HAS/USING
conflation). gw.nolan.layout drops RequiredBoardActors — layouts do not
determine sensing/actuation hardware; the component-conditional
bus-actor axiom lands with the board actor wiring — and RequiredSensing
gains the four resistive-element power channels (renaming with the
tank1-elt wave); RequiredActors loses pico-cycler and
RequiredCommandNodes becomes a Name/ActorClass pair mapping gaining
pico-cycler and hp-boss — **hp-boss is a required command node in EVERY
layout** (the interior-subtree reporting rule requires it). Statement
name lists are one-per-line mapping style throughout (the stash's `→`
form). gw1.actor.class/013 (staging) gains `HpTwin` in place — the
digital twin of a commandable heat pump's comms-receiving device (sema
commands in, device wire protocol out; at most one per layout, the node
HpCommandNodeName declares, reporting to hp-boss; wire selected by the
component's DeviceType). Axiom runtime templates follow; runtime
regenerated (enums + both layout types); indexes rebuilt.

## 2026-08-31 — gw.nolan.layout: required Nolan surface (axioms 3-8); device.component.gt (`44937ad`)

Every ShNode that must exist must be in every Nolan layout, batched in one
pass. Axiom 3 renamed `RequiredRelays` (it was never about local control)
and grows to nine forced relays — iso-valve, charge-valve (the store-branch
valve, field-verified 2026-08-20; node name states the function, the board
silkscreen "DischargeValve" stays on the component RelayName), store-pump,
secondary-pump, hp-scada-ops, and the four element relays (the `-elt-`
form settled) — keeping clause b (per-circuit failsafe/ops binding: those
are required relays too, parameterized by the circuit list). New: axiom 4
`RequiredActors` (s, s2, lc, la, pico-cycler, derived-generator,
power-meter with their classes), 5 `RequiredCommandNodes` (admin, auto, n,
ltn as NoActor with their effective handles; backup and scada-blind
deliberately absent until the Nolan state-machine rework), 6
`RequiredBoardActors` (exactly one I2cBus / I2cThermistorReader /
I2cDacWriter — a Nolan home IS a gw108 home), 7 `RequiredSensing` (the
plant thermometry, flows, and buffer/tank1 depth channels; oat not
required), 8 `SingleStoreTank` (TotalStoreTanks == 1). Staging word —
in-place edits, no version bump. Canonical validator template implements
all six; registry summary amended; indexes rebuilt; sema suite green.
The heat pump joins the required surface in the same wave: a Nolan home is
a monobloc, so axiom 5 also forces `hp-odu` and `hp-ctrl-box` (NoActor),
and axiom 7 (RequiredSensing) is rewritten kind-agnostic — each required
name SHALL exist in DataChannels OR DerivedChannels, so a name can migrate
raw→same-name-derived (as tank temps did, as vortex meters may do to
flows) without touching sema; the list gains `hp-odu-pwr` and
`hp-ctrl-box-pwr`. New word `device.component.gt/000` (staging): the
generic tracked-device component — identity (DeviceType, HwUid serial,
Description), no channel config — for plant equipment the scada tracks
but does not drive (the monobloc and control box); a device graduates to
its own vocabulary when a driving actor appears. The MIM-B19N modbus
module deliberately gets NO enum value and no component: it rides the
ctrl-box component's Description, and the coming hp-boss modbus driver
selects on the ctrl-box DeviceType (SamsungAE055FEYMCG ⇒ assume a
MIM-B19N) — acceptable because Samsung is likely a one-off; Chiltrix and
Arctic units speak modbus directly. `gw1.device.type/000` unchanged
(the AE055 values already present); `gw.nolan.layout` Components union
gains the new word and
DeviceTypes gains `hp.device.type.gt` + `hp.control.box.device.type.gt`.
Canonical runtime regenerated; created-timestamp cascade applied
(gw.nolan.layout:000 → 2026-08-31). Nameplate wattages stay per-home
config, never sema.

Consumers (tlayouts gens, the scada fixture pair) regenerate against this
in the same wave.

## 2026-08-30 — drop un-used dependency on old gridworks package

`12e2eaf`: the session-start dependency
staleness check flagged `gridworks>=1.4.2` (latest 1.5.7). Investigation
showed sema never imports the package — every "gridworks" occurrence in
the repo is the `x-gridworks` schema extension key or a repo name, and
`GwStrEnum` is defined locally in `src/sema/runtime/enums/gw_str_enum.py`.
Leftover scaffolding, so the dependency is removed rather than upgraded.

## 2026-08-28 — proactor event vocabulary from the wire

`caf596d`, branch `jm/proactor-event-vocab`: seven words for the gwproactor
comm-lifecycle events the S3 eventstore carries and JournalKeeper's
walk-back had deferred — `gridworks.event.startup` (versionless: no
`Version` on the wire), `gridworks.event.shutdown:001`, and
`gridworks.event.comm.mqtt.connect` / `.mqtt.disconnect` /
`.mqtt.fully.subscribed` / `.peer.active` / `.response.timeout` at `001`.
Each is flat (the framework's `EventBase` fields `MessageId`,
`TimeCreatedMs`, `Src` spelled out, no base `$ref`), `published` because
the archive already holds them, `Src` typed `left.right.dot` because every
value on the wire is a GNode alias (`PeerName` is not — `local_mqtt`,
`gridworks_mqtt`, `admin` — so it stays `string`). Only what the wire shows
is authored: `comm.mqtt.connect.failed`, `proactor.dbg`, `relay.report*`
and `admin.command.set.relay` exist in code or test dummies but never in
the archive, and are left out. `gridworks.ping` / `gridworks.ack` already
existed and match the wire. `created` ledger: `shutdown:001` grounded at
the `Version="001"` code intro (gwproto `97e0f25`, 2025-04-15); the six
2022/2023-born words sit at their dependency floor `2024-09-02T15:00:00Z`
(`utc.milliseconds` / `uuid4.str`), which is later than their code births
(`647fc51` 2022-10-14, `7bef8ca` 2022-10-27, `f500117` 2023-03-26). EDD:
real wrapped objects for every word from the 2026-08 eventstore decode.

## 2026-08-26 — Another MISM

`61fe3ef`, branch `jm/ops-498-load-mism-2`: pico.tank 010/011 union on
layout.lite 005 and 006. Third load-time mismatch, same shape as the first two: after
`pico.tank.module.component.gt:011` arrived (2025-12-05), beech, elm and
maple kept emitting v010 tank components under `layout.lite` 005 and 006
through 2025-12-12 (14 messages). Both versions now take
`TankModuleComponents.items` as `oneOf[010, 011]` — the deploy-lag union
already used on 004 — with `:010` added to their dependencies. In place,
back-fill era, sanctioned per case.

## 2026-08-25 — some more patches

`371514d`, branch `jm/ops-498-load-mism`. Two wire mismatches found by the
OPS-498 bulk load. The prod back-fill decodes every archived `layout.lite`, not one sample
per `(type, version)` as the walk-back scan did, and surfaced two shapes
the samples missed. Both are in-place corrections of back-fill-era
published versions, sanctioned per case (the schema misdescribed shipped
wire data):

- **`ha1.params:000` — `MaxEwtF` optional.** From 2024-12-03 the SCADA
  emitted `MaxEwtF` under the `000` label (9 `layout.lite:001` messages,
  beech/fir/oak) before bumping to `001`, where it is required.
- **`relay.actor.config:002` — `StateType` optional.** On 2024-12-31 and
  2025-01-01 the wire labelled itself `002` and carried `DeEnergizedState`
  / `EnergizedState` without `StateType` (10 `layout.lite:003` messages).
  The state axioms already condition on the field's value and pass when it
  is absent. Upgrade docstring and registry summary mirrored.

Not changed: 142 `layout.lite:004` messages (2025-01-25 → 02-04) fail
axiom 4 on `relay.actor.config` — a NormallyOpen relay declared with
NormallyClosed event/state semantics. The payload is self-contradictory;
the axiom is right and stays. Those layouts are skipped by the load.

## 2026-08-25 — Back-fill all types emitted by Millinocket heaters to Oct 13 2024

One squashed commit (on `fda1d2b`) for the whole OPS-498 walk-back below
`layout.lite v005`: every accepted `(type, version)` the S3 eventstore carries
from 2024-10-13 (the start of JournalKeeper's database population) to the
2026-01-09 floor now decodes. All authored from real wire evidence, each
verified by re-scanning its window; code diffs (gwproto `git log -S
'Literal["NNN"]'`) were the starting point but the wire was authority
throughout — deploy lag made them diverge repeatedly.

- **layout.lite 001–004** with their historical sub-types: `ha1.params`
  000–003, `pico.tank.module.component.gt` 000/010, `relay.actor.config` 001,
  `i2c.multichannel.dt.relay.component.gt` 001. Notable wire facts: v002 early
  wire (Dec 3–9 2024) lacks `SynthChannels` (made optional in place);
  `relay.actor.config:001` has no `StateType` on the wire (a code diff missed
  it); v001's `Ha1Params` is the nine-field `ha1.params:000` (before `MaxEwtF`).
- **scada.params 000–002**: v000 a free-form param-setter envelope, v001 adds
  `NewParams`/`OldParams` (`ha1.params:000`), v002 carries `ha1.params:001`.
- **flo.params.house0 000–002** (v000 = the Dec-2024 birth shape; v002 the
  Feb–Mar 2025 shape).
- **snapshot.spaceheat 001–002**: 002 = 003 with `machine.states` entries; 001
  = 002 minus `LatestStateList`. 001 also carried a pre-channel nested
  `Snapshot` shape from 2024-01 to 2024-03 under the same label; that predates
  the population start and is not authored.
- **report 001** (`FsmActionList[fsm.atomic.report:000]` in place of
  `StateList`) and **report.event 000** (`Report → report:001`, same three
  propagation axioms). `report.event` is wire-born 2024-10-12 18:10 UTC, which
  fixes the population start.
- **pico.flow.module.component.gt:000** repointed to `spaceheat.make.model:007`
  (the `SAIER__SENHZG1WA` value on the wire since Feb 2025 was silently
  coercing to Unknown).
- Every `->` upgrade across a boundary that adds a required field is
  `requires_context` (nothing fabricated; JK retains old versions at their
  own version). `created` timestamps back-dated inside dependency order under
  the bootstrap allowance. Superseded 002 summaries rewritten as their
  a→b delta so the upgrade-docstring mirror test holds.

## 2026-08-23 — Add layout.lite v005 and atn.bid v001

**Why:** JournalKeeper's archive walk-back (OPS-498) needs the sema registry to
decode the pre-floor S3 versions it will back-fill. Three published versions,
each authored from real archived wire evidence and verified by decoding actual
payloads (decode + axioms + own-version round-trip):

- `layout.lite:005` — v006 minus `CriticalZoneList`, plus `FromGNodeInstanceId`
  (dropped at v006); axioms 1–2 (not 3); upgrade→006 is `UpgradeRequiresContext`
  (CriticalZoneList not carried by a 005 message). v006's summary corrected to
  the 005→006 delta (permitted descriptive clarification on a published entry).
- `atn.bid:001` — legacy pre-ltn bid. Top-level shape stable across its year of
  life, but its `PqPairs` sub-type migrated mid-life, so `PqPairs` is a
  `oneOf[price.quantity.unitless:000, :001]` union; upgrade→002 normalizes any
  000 pairs to 001 (nested-upgrade). v002 summary corrected to the delta.
  Back-filled below `frozen_at` (created Dec-era ≤ freeze, permitted).
- `price.quantity.unitless:000` — the pre-rename pair
  (`PriceTimes1000`/`QuantityTimes1000`) hidden inside atn.bid:001 payloads and
  missing from the registry; renamed to `PriceX1000`/`QuantityX1000` at :001
  (~Oct 2025). :001 summary corrected to the 000→001 rename delta.

`created` stamps back-dated per the ordering rule (recorded in the design's
timestamp ledger). Runtime regenerated, published hashes re-pinned, indexes
rebuilt; suite green.

## 2026-08-22 — regen discoverability + validate at-own-version + snapshot README (`c8eba1d`)

Three related moves making sema legible to sessions and consumers that meet
it cold:

**template_regen_snapshot.sh names the two regens.** A session hunting for
"how do I regenerate sema's runtime" found this template first (the only
regen-named file at the repo root) and anchored on the consumer-snapshot
flow, never finding `scripts/regenerate_runtime.py`. The header now states
its scope — consumer vendored snapshots via `sema snapshot prepare|build` —
and points at `scripts/regenerate_runtime.py` for sema's own runtime, noting
the two are parallel mechanisms that never invoke each other.

**`sema validate` reports OK-at-own-version on `UpgradeRequiresContext`.**
It decoded with auto-upgrade, so a payload of a version whose forward
upgrade is context-dependent (layout.lite:006) reported INVALID even though
the payload conforms to its own version's contract. Per the spec, a
context-refusal is an expected outcome: validate now retries at own version
and reports OK with a note saying the upgrade needs context.

**Every snapshot build writes a README.** Was only a staging warning
(absent from publication-grade snapshots), so a vendored tree carried no
statement that it is generated, no regen pointer, and no account of what
Sema is. The always-written README states generated-never-hand-edit, the
seed and regen-script locations, what Sema is (with the repo and
`schemas.electricity.works` namespace pointers), and the working rules that
fight default LLM/Python idiom — deliberately repeated into every consumer
repo from this single template so the discipline is present at the point of
use. The staging warning becomes a conditional section at the top. The
"What Sema is" section speaks the sema README's own canonical words —
vocabulary registry, boundary contracts, mechanically verifiable — plus the
scoping sentence: Sema applies only at system boundaries, not to runtime
architecture, database design, or internal object models (squashed in;
the same language lands in the consumer repos' top READMEs).

## 2026-08-22 — back-fill layout.lite v006 (historical) (`73659f2`)

The JournalKeeper S3 backfill needs to decode archived `layout.lite v006`
(Dec 2025 – mid-Jan 2026 wire), a pre-sema version below the seeded floor
(007). Adds `types/layout.lite/006.yaml` — 007 with `SynthChannels`
(`synth.channel.gt:000`) restored and `DerivedChannels`/`TMap` dropped, three
axioms kept — plus its `published` registry entry. Because a version's
`created` must precede the floor's yet follow its dependencies, three stamps
are corrected downward to consistent pre-007 values (`spaceheat.node.gt:200`,
`synth.channel.gt:000`, `spaceheat.telemetry.name:007`); provenance and the
grounded-vs-consistent distinction are tracked in the scada
layout-lite-version-reconstruction design's timestamp ledger.

Runtime: `LayoutLite006` regenerated with the three axiom validators ported
verbatim from 007 (same axioms), and a context-dependent 006→007 upgrade
raising `UpgradeRequiresContext` — the transition redesigned the derived
layer (12 of beech's 14 DerivedChannels are new Ids), so DerivedChannels are
not derivable from a 006 message. Verified against a real archived beech
payload: decodes, passes axioms, round-trips at own version. Two
consequences the suite forced: 006 gets a published-hash pin, and 007's
summary ("no prior version tracked", now false) is corrected to describe
the 006→007 change — a permitted descriptive clarification, mirrored in the
upgrade-template docstring.

## 2026-08-16 — harmonize layout components; add simulated dac writer (`2f8922f`)

Both layout words (`gw.house0.layout`, `gw.nolan.layout`, staging → edited
in place, no version bump) widen their `Components` `oneOf`:

- Both admit `sim.sensor.component.gt/000`, `sim.relay.component.gt/000`, and
  the NEW `sim.dac.writer.component.gt/000` (a layer-1 standalone simulated DAC,
  the sim.* counterpart of `i2c.dac.writer.component.gt` minus board residency;
  ConfigList of `i2c.dac.channel.config`, axiom DacChannelUniqueness). So a
  simulated layout is *simulated by construction* — the sim marker rides the
  plant description, not a runtime flag (enables the scada "remove is_simulated,
  derive it" direction; simulated sensors/relays/DACs run standalone, later over
  MQTT — the esp32-era mechanism).
- `gw.house0.layout` additionally admits Nolan's six gw108 board components
  (`gpio.relay`, `gpio.sensor`, `i2c.dac.writer`, `i2c.relay`,
  `i2c.thermistor.reader`, `scada.board`), because House0 controls are being
  replaced with Gw108 boards. DeviceTypes are unchanged (identical across
  families already).

`sim.dac.writer.component.gt/000` is a new staging word; both layout words'
`created` were forward-bumped to 2026-08-16 (they now depend on a word created
that day) and `metadata.last_updated` follows.
`direct_dependencies.structural` updated for both words (sorted); the four
generated indexes (`public_registry`, `dependency_closure`,
`reverse_dependencies`, `lookup`, `versions`) regenerated; the two generated
runtime layout files hand-patched (imports + union) preserving their
hand-ported axiom logic. Full suite green (463 passed).

The scada-side gwsproto mirrors (`House0Component` / `NolanComponent`) move in
lockstep in the gridworks-scada repo. Real-broker verified: a sim-sensor-swapped
layout decodes through the widened union and self-generates
(`experiments/archive/2026-08-15-sim-boot-from-word/`).

## 2026-08-14 — Example type check reports the rule it broke (`66d6463`)

Writing a type example as a YAML mapping instead of a JSON string used to
fail as `TypeError: the JSON object must be str, bytes or bytearray, not
dict` — `json.loads` refusing a dict, several steps removed from the rule
actually broken. The check now runs before the decode and names the rule,
quoting it verbatim from `spec/authoring/types.md` "Examples" so it can be
searched for, and shows the block-scalar shape to write instead. Genuine
decode failures still surface their exception unchanged; only the
wrong-container mistake is intercepted.

## 2026-08-14 — House0 layout axioms: Sieg manifold, Sieg actors, system-model energy channels (`5aba5be`)

Three invariants the scada's layout loader had been enforcing in Python
become axioms on `gw.house0.layout/000`, where every consumer gets them
at decode instead of only the one application that happens to run that
loader. `000` is `staging`, so they went in place — the spec exempts
draft and staging from immutability, and adding an axiom would otherwise
require a new version.

- **6 `SiegManifoldChannels`** — `SiegLoopPlumbed` true obliges the two
  hp-loop relay-state channels. A scada that drives the Siegenthaler
  valve without being able to observe it is flying blind.
- **7 `SiegActorConsistency`** — `UseSiegLoop` true obliges a `sieg-loop`
  node of ActorClass SiegLoop and an `hp-boss` of ActorClass HpBoss;
  false forbids the `sieg-loop` node. Two clauses, labelled `a.`/`b.`
  because each carries its own counterexample obligation.
- **8 `SystemModelEnergyChannels`** — the two system-model derived
  channels exist, are made by `derived-generator`, and name one energy
  model each.

Axiom 8 needed vocabulary that did not exist. It turns on
`Parameters.EnergyModel.TypeName` being one of two words that lived only
as hand-written scada types, and a type version may not lean on
undeclared vocabulary to be mechanically implementable. So
**`gw0.usable.energy.layered/000` and `gw0.required.energy.layered/000`
are registered, published.** Both are parameterless markers — TypeName
and Version, nothing else — because what they carry is identity, not
data: a consumer states which computation produced a figure instead of
agreeing on one out of band. A marker with no fields is also the safest
possible immutable publish, there being nothing to get wrong.

They are declared as **axiom** dependencies of the layout, not
structural. `derived.channel.gt.Parameters` is a freeform object, so
neither word is reachable through the layout's `$ref` closure — which is
exactly the case the `axiom` block exists for. The contrast worth
keeping: `gw1.actor.class`, which axiom 7 leans on for ActorClass
values, is *not* declared, because it arrives transitively through
`spaceheat.node.gt:302` and declaring a transitive is forbidden.

`gw.house0.layout:000`'s `created` moved forward to match its new
dependencies — the ordering rule requires a type to be no older than
what it depends on. Nothing depends on the layout word, so the cascade
stopped there.

## 2026-08-14 — Add g.node.instance.gt/001 with Run (`79b03c9`)

The FIS lease row gains `Run` (the new `universe.run` format). Single-writer
authority is scoped to (GNodeId, run), not to GNodeId alone: one GNode
identity legitimately holds simultaneous leases in `hw1__1` and `hw1__2`,
so the run belongs in the row that records the lease. `000` could not
express that — it keys on GNodeId only, and its `extended_description`
asserted the uniqueness scope was GNodeId — so `001` adds the field and
corrects the prose.

Staging, not published: the row shape is being designed ahead of FIS v1
and wants to stay mutable while the build proves it. The dev-broker
restriction on staging vocabulary does not reach this word — `.gt` means
bijective with a row in FIS's own Postgres, so it never crosses a broker.
Promote when the staging-box battery passes.

The `000 -> 001` upgrade refuses. A run cannot be recovered from a
standalone `000` instance: the run is a property of the fabric a
connection was on, and no message body carries it. There are also no live
`000` instances to upgrade, so the refusal costs nothing — and fabricating
a default run is exactly the failure `UpgradeRequiresContext` exists to
prevent.

## 2026-08-14 — Add fis.connect.claims (`014879a`)

Two new draft words for the mTLS+FIS connect gate (OPS-420, design
Accepted today). `fis.connect.claims` is the payload a principal presents
in the broker handshake — carried in the SASL response on AMQP (the
GridWorks mechanism plugin forwards it verbatim to FIS) — with `Alias`,
`InstanceId`, `Run`, and `GNodeClass` iff the principal is a GNode.
`universe.run` is the new format for the `<universe>__<run>` broker-vhost
form the `Run` field claims: FIS scopes its single-writer lease to
(identity, run), so the run had to become vocabulary. `InstanceId` is
deliberately the general name (services are not GNodes); FIS maps it onto
`g.node.instance.gt`'s `GNodeInstanceId` for GNode leases. The type is
born `staging` so FIS v1 (OPS-422) can vendor it into its snapshot via
the staging opt-in, mutable in place while it hardens. `universe.run` is
born `published` — formats never stage, and its pattern mirrors the
settled vhost canon (`<universe>__<run>`), so freezing it is safe;
hash-pinned in `published_hashes.yaml`. Full runtime regen (new
`fis_connect_claims.py` module, `UniverseRun` format template +
`property_format.py`, format-map test) and indexes rebuilt.

---

## 2026-08-14 — harmonize scada operational params (`d2b163f`)

`gw.house0.operational.params` and `gw.nolan.operational.params` now
carry identical field sets. Both are `staging`, so this landed in
place: no version bump, no new `created`.

The two words had diverged along family lines — House0 held the
store/optimization knobs (`SeasonalStorageMode`, `HpTurnOnMinutes`,
`ShortCycleBuffer`, `LoadOverestimationPercent`, `OilBoilerBackup`,
`HorizonHours`) and Nolan held the cooling-season schedule
(`OnPeakWindows`, `HeldCircuitPositions`). That looked right, and it
made a Nolan home unbootable: surfaces that still run for *every*
family read the House0 knobs — the LeafAlly strategy selection, and
`layout.lite`, which requires `SeasonalStorageMode`, `Ha1Params` and
`BufferShortCycling` outright. A Nolan scada could not emit a
`layout.lite` at all.

So the store knobs join the Nolan word as deliberate, temporary
scaffolding. Nolan has no thermal store to season; they are there
because the functional code has not yet been moved off them, and they
come back out as it is. The Nolan word's `extended_description` says
so, so the next reader does not mistake convergence for intent.

`OnPeakWindows` moves the other way, onto the House0 word (with the
matching `PerDayWindowNonOverlap` axiom), and `HeldCircuitPositions`
is dropped — a hardcoded `HELD_CIRCUIT_POSITIONS` in Nolan local
control is the live authority, so the field was vocabulary that
nothing read.

`HpMaxKwEl` is new on both, as `positive.float`. It was a scada
deployment-config setting (`ScadaSettings.hp_max_kw_el`, defaulted to
9.66 and carrying a `# TODO: move to layout`), which put a
per-home hardware fact in the one artifact that is neither authored
nor per-home. `ha1.params` types it as bare `number`; the named
format is used here instead, per the authoring rule that primitive
constraints ride formats rather than inline keywords.

## 2026-08-13 — squash staging types (`c80eba8`)

A mid-process defect had spread across the vocabulary: a field change
against an already-`staging` (unpublished, still-mutable) version
kept minting a *new* version instead of editing the existing one in
place, so several types carried two or more staging versions where
one would do — `i2c.multichannel.dt.relay.component.gt` had 004 and
005 both staging, `spaceheat.node.gt` had 302 and 303, and so on.
Since staging is exempt from immutability, none of that duplication
was protecting real wire data; it was just drift. The fix is the same
recipe everywhere: take the later version's additional change, fold
it into the earliest staging version, delete the later version's
registry entry / schema file / axiom+upgrade templates, and repoint
every dependent (registry `direct_dependencies` *and* the schema's
actual `$ref` — the two drift independently, and only the `$ref`
breaks codegen) down to the surviving version number.

Squashed this way: `gw1.device.type` (enum, 000+001→000),
`ads.channel.config` (000+001→000), `dfr.config` (000+001→000),
`electric.meter.channel.config` (000+001→000),
`electric.meter.component.gt` (001+002→001),
`gw108.gpio.sensor.component.gt` (001+002→001),
`gw108.vdc.relay.component.gt` (001+002→001, folding forward the
already-squashed `relay.actor.config:003` dependency below),
`i2c.multichannel.dt.relay.component.gt` (004+005→004, leaving
published 002/003 untouched), `linear.one.dimensional.calibration`
(000+001→000), `pico.btu.meter.component.gt` (000+001→000),
`spaceheat.node.gt` (302+303→302), `web.server.component.gt`
(001+002→001). Same move already landed in this commit for
`relay.actor.config` (004→003) and `scada.control.capabilities`
(002→001) — both drop Unit/Exponent/capture-tuning fields, same as
the `*.channel.config` family above.

`i2c.thermistor.channel.config` (000/001/002→000) and
`i2c.thermistor.reader.component.gt` (000/001/002/003→000) got the
same squash despite `000` having been reinstated 2026-08-06 on a
"deployed layouts emit Version 000" wire-evidence claim: since only
`layout.lite` currently reaches rabbit, and `layout.lite` never
referenced either thermistor type, that evidence couldn't have come
from a live broker capture and the premise doesn't hold up — treated
as an ordinary duplicate instead, per Jessica's call.

`layout.lite` had accumulated three staging versions (013, 014, 015)
that never crossed a real wire — verified against `actual-spruce`
(still on the published `/012`, confirmed by a fresh fetch this
session) and the repo's own 2026-08-12 status-partition entry, which
found the same for the sibling unlimbo-line types. They collapse into
a single staging `013` carrying `/015`'s content verbatim (cac-free
`DeviceType` component versions — pico.tank.module 012,
sim.pico.tank.module 001, pico.flow.module 001,
i2c.multichannel.dt.relay 004 (post-squash) — plus spaceheat.node.gt
302 (post-squash), data.channel.gt 003; the 012→013 upgrade template
merged to context-dependent, combining the cac migration reason with
the field split below). `gw.nolan.layout` and the ops words already
ride this dependency set on `jm/layout-axioms` — `layout.lite` was the
one type still behind, exactly the drift the 2026-07-04 conformance
sweep flagged and nobody closed.

Same move: `SystemMode` drops from `layout.lite` (its sole reverse
dependency across every version 008–015 — confirmed via
`indexes/reverse_dependencies.yaml`) in favor of the `ActuationAuthority`
× `ServiceMode` pair minted earlier this session, closing the
conflation `gw1.system.mode` never resolved (Heating doubling as "full
authority"). `gw1.system.mode` stays published at `000`, untouched,
`replaced_by` already pointing at the two successors.

Same cluster: `gw.nolan.operational.params/000` gains `CopCurve` +
`HeatingCurve` (Jessica's call — Nolan's heat pump needs them same as
House0's; store knobs stay off since Nolan has no thermal store to
season). The two ops words now share six fields (`ScadaAlias`,
`CaptureTuningList`, `ActuationAuthority`, `ServiceMode`, `CopCurve`,
`HeatingCurve`) — no sema-side change for that (sema words don't
inherit), but gwsproto factors them into a shared
`OperationalParamsCoreBase` Python base class purely for code reuse,
matching the existing `ComponentBase` precedent; each word's own
schema stays flat.

Two pre-existing defects surfaced and got fixed along the way, not
just re-squashed: `electric.meter.component.gt/001`'s embedded
`ConfigList` example still carried `electric.meter.channel.config`'s
old (pre-squash) fields, caught by the round-trip validation test; and
`pico.btu.meter.component.gt/001` had a stray top-level
`extended_description` key outside `x-gridworks`, which the spec only
permits nested — folded into the correctly-placed one instead of
carried forward.

A separate, older wrinkle flagged before the squash pass started: unlike
the duplicates above, `scada.control.capabilities/001`'s
`I2cRelayComponent` field was pinned to
`i2c.multichannel.dt.relay.component.gt/002` — a `published`, cac-UUID-based
version carrying per-channel capture fields (`AsyncCapture`,
`CapturePeriodS`, `Exponent`, `PollPeriodMs`, `Unit`) directly on
`relay.actor.config`. It was never a squash target because `002` was never
a duplicate `staging` version; it just predated the type's move to
`DeviceType`/`I2cBus` at `004` and was left stale. Repointed the `$ref`
(and the embedded example) to `004`, editing `scada.control.capabilities/001`
in place since it is itself `staging`.

## 2026-08-12 — promote the gw.weather command round (`8d6ea57`)

`gw.weather.create.cmd/000`, `gw.weather.cmd.ack/000`, and
`gw.weather.cmd.nack/000` flip staging → published (hash-pinned in
`published_hashes.yaml`), clearing the weather service's step-7 prod
deploy: the create round was witnessed on the dev broker against the
released fabric (gwbase 0.5.9 self-edge) — empty boot, referential
refusals, six acks, record broadcasts in the delivery shape, and
emissions resuming on the minted records' schedule.

Squashed in: `snapshot prepare` now refuses before touching
`output/`. A prepare refused by the staging gate had already cleared
`output/`, leaving an empty snapshot dir where the previous build
stood — and a consumer's mirror step (`rsync --delete`) then guts
its vendored snapshot with no error of its own. The seed now expands
to a temp location and the staging closure validates there;
`output/` is cleared only after every refusal path has passed. (The
clean-checkout gate already ran first with a nonzero exit — the
hazard was the staging gate specifically.) A guardrail test pins
refusal-leaves-output-intact.

## 2026-08-13 — nolan ops word round: gw.nolan.operational.params + hh.mm / day.of.week / gw.tou.window + ScadaAlias; gw1.system.mode splits into actuation.authority x service.mode; gw.house0.operational.params slims in place (`c9fa26f`)

The operational-params cleanup round (spruce-unlimbo
`operational-params-cleanup.md`): the Nolan family gets its own ops
word instead of tuning itself through a house0-named artifact.
New vocabulary — `hh.mm` format (24-hour wall-clock minute,
published: formats never stage), `day.of.week` literal enum
(staging), `gw.tou.window/000` (staging: Start/End hh.mm + explicit
Days, so "weekends have no on-peak" is mechanical absence, not
prose), `gw.nolan.operational.params/000` (staging:
CaptureTuningList, OnPeakWindows, HeldCircuitPositions — so the TOU
constants can leave nolan.py in the scada follow-through; no store
knobs, curves join when Nolan heating control needs them). `gw1.system.mode` splits along its two
conflated axes instead of gaining Cooling as a fourth sibling (its
Heating value doubled as "full authority"; the spruce artifact said
Heating all summer while the hack cooled): new staging enums
`gw1.actuation.authority/000` (Active/Standby/MonitorOnly — default
MonitorOnly, so an unrecognized value degrades to non-actuation,
not full authority) and `gw1.service.mode/000` (Heating/Cooling,
inert outside Active — authority dominates). Both ops words carry
the pair as ActuationAuthority + ServiceMode; system.mode 000 stays
published with `replaced_by` pointing at the two. `gw.house0.operational.params/000` slims in
place (staging): GNodes out (identity is the layout's; nothing read
it), Latitude/Longitude out (site facts, back to scada settings
until TaValidator). Both ops words then gain required `ScadaAlias`
(left.right.dot) — a stored or emitted instance self-identifies
without its filename or envelope; one identity pointer, not the
dead three-GNode mirror, and the consumer can check it names the
paired layout's Scada ("right family, wrong house"). Ops↔layout family pairing is enforced by the
consumer decoding ops through the layout family's word — a
two-artifact invariant, so it lives in the scada load path, not an
axiom.

## 2026-08-12 — gw.nolan.layout axiom 3 LocalControlPlant: the plant surface is forced at decode (in `c15cb2d` "WIP")

Crash prevention moves from runtime cleverness into the layout
contract: a Nolan layout that cannot run Nolan local control is now
INVALID at decode. Axiom 3 (in place on staging 000) requires ShNodes
named iso-valve-relay / secondary-pump-relay / hp-scada-ops-relay and
non-empty Hydronic.ZoneCallCircuits with every circuit's
failsafe/ops relay node present. The NODE NAMES are the contract —
deliberately not the board-record RelayNames (hardware realization,
the axis-3 leak); gwsproto/names mirrors these constants, with the
sema word as the authority. First move of the names-into-sema thread
(chunk B): the vocabulary now owns required names; the full
names/venv-decoupling design is queued.

## 2026-08-12 — update spaceheat.node.gt to use the updated actor class (`91385fe`)

Correcting the 2026-07-07 initial status partition (`059f6ad`) where
its blanket "everything non-layout → published" default diverged from
its own first principle (published is owed to the broker archive —
wire-reached words): `spaceheat.node.gt/302+303`,
`new.command.tree/002`, and `scada.control.capabilities/002` were all
created on the unlimbo line (dev brokers only, bounded windows) and
have never crossed a real wire — the deployed lines emit
node.gt 300/301, command.tree 001, capabilities 000 (verified against
`main`/`dev`/`actual-spruce` mirrors). All four flip published →
staging (a human-sanctioned one-off against the one-way status
ratchet, sanctioned by Jessica 2026-08-12; nothing published
references any of them, so the published-closure rule holds) and
their sha256 pins drop. With 303 staging-mutable, its ActorClass
`$ref` moves to `gw1.actor.class/013` in place — layouts can now
declare `I2cDacWriter` nodes with no new node.gt version. Expected
ahead (not in this commit): NEW `new.command.tree` and
`scada.control.capabilities` versions as functional-scada surfaces
(the OPS-394 capability work) before the epic-end promote freezes
the closure.

## 2026-08-12 — gw.weather create command round: create.cmd + cmd.ack/nack (`b64e3dd`)

The weather service's write pattern (OPS-436 step 7): every record is
created by a human act whose request crosses the wire as a sema word,
on the gnr write pattern (`g.node.create.cmd` + twins). One common
command word — `gw.weather.create.cmd/000`, whose `Record` slot is a
closed oneOf over the four published record words (one create act
over four kinds; a fifth kind is a version bump, not a fifth word) —
plus `gw.weather.cmd.ack/000` / `gw.weather.cmd.nack/000`,
discriminated by TypeName and correlated by the command's content
hash. gnr's twins are not reused: their contracts bind the hash to
the registry's append-only command log. `Proof` stays the optional
authority-substrate placeholder. All three staging (dev-broker use;
`sema promote` gates prod, sequenced with the JK MVP in the design).
No axioms at 000.

## 2026-08-12 — i2c DAC ops vocabulary: write.byte + read.bytes, result/001, actor.class/013 (`1883372`)

The vocabulary the DAC-writer leg of spruce-unlimbo needs to ride the
I2cBus single owner. The published reg-op quartet cannot express the
TCA9548A mux select (a register-less byte write) or the MCP4728
EEPROM verify (a bare multi-byte receive, no register pointer) — the
3-byte DAC value write itself already fits `i2c.write.reg/000`. New
words `i2c.write.byte/000` and `i2c.read.bytes/000`;
`i2c.operation/001` appends WriteByte + ReadBytes;
`i2c.result/001` moves its Operation $ref to 001 and adds the
optional `Bytes` list for multi-byte reads (the $ref change forces
the version by rule; one result channel stays one word — settled
over a forked result vocabulary). `gw1.actor.class/013` appends
I2cDacWriter — the actor is registered in scada code but no layout
node could declare it. All new versions staging (in-process actor
payloads; promote rides the epic end). Runtime + indexes
regenerated; i2c.result/000 gains its upgrade path per the
superseded-version discipline.

## 2026-08-12 — Add GridworksSimGw108 to gw1.device.type; Mark I2cRelayBoard defunct in gw1.actor.class (`3524b73`)

Two small vocabulary touches from the spruce-unlimbo lane, landed as
one commit.

**GridworksSimGw108 on `gw1.device.type/001`** — in-place staging
addition (001 is staging — mutable, dev brokers only; settled over
cutting an 002). The simulated GW108 board gets its own device-type
value so sim boots declare it honestly instead of impersonating the
real board: the register-level sim backend rides the same board
record shape, and address resolution runs unchanged. Registry
`added_values` for 001 grows in place; the public-registry/versions
indexes and the canonical runtime enum regenerate mechanically
(`build_indexes.sh`, `regenerate_runtime.sh`).

**I2cRelayBoard defunct note on `gw1.actor.class/012`** — a
`value_descriptions` note on the published schema: the value was
never realized by an actor (the relay path landed as relay actors +
the I2cBus single owner instead), and additive-only evolution means
it can never leave the enum — a steering note is the only
instrument. Prose-only clarification on a published version per the
house allowance; the sha256 pin is re-recorded via
`python -m sema.tools.published_hashes --rewrite` in the same commit
(the reviewable-diff path for human-sanctioned corrections). The
block deliberately carries only this one entry — descriptions for
the other 25 values are a separate authoring task if ever wanted.

## 2026-08-12 — promote the gw.weather vocabulary to published (`c7be5ab`)

The eight-word closure behind the gwwf prod deploy flips staging →
published, dependency-leaves first: `gw1.quantity/002` (001 +
WindSpeed), `gw.weather.forecast.fidelity/000`, and the six
`gw.weather.*` type words at 000. Publication is the spec's prod
gate — staging vocabulary runs on dev brokers only, and gwwf's next
stop is the hw1 broker from its new box. Immutability begins here:
any further change to these words is a new version. sha256 pins land
in `published_hashes.yaml` and the public registry index regenerates
(`sema promote`; `created` untouched).

## 2026-08-12 — emission schedule moves to the bundle (`91b43f6`)

`EmitPeriodS`/`EmitOffsetS` leave `gw.weather.forecast.channel.gt`
and land once on `gw.weather.forecast.bundle.gt` (both staging,
edited in place): the bundle is the emission unit, so the schedule is
its fact — the SharedEmissionSchedule axiom dissolves into structure
and EmitOffsetBound moves to the bundle. The forecast-channel word
slims to series identity (name/target/forecaster/method/locator) +
slice structure, which is what skill-scoring needs from it;
observation channels keep their own schedule (observations remain
location-stream emissions).

## 2026-08-12 — weather messages hard-code quantities; bundle word (`f9c32d3`)

The gw.weather forecast vocabulary reshaped for its actual consumer
(all staging — edited in place / added / retired without version
ceremony). `gw.weather.forecast` becomes the FLO-curated contract:
hard-coded `TempChannelName`/`TempValues` +
`WindSpeedChannelName`/`WindSpeedValues` (a new quantity is a version
bump — the right ceremony for "the FLO's inputs changed"), one
message-level `FirstSliceStart`, `BundleName` in the payload (the
routing key's radio channel does not survive archival — the eventstore
key grammar drops it, so the stream identity must ride the payload),
and the two-clock split replacing the ambiguous `ForecastCreated`:
`SourceUpdatedTime` (the external service's underlying-data revision;
NWS's updateTime today) vs `MessageCreatedMs` (gwwf's emission stamp,
the report/glitch convention). The word speaks in the GridWorks
service's voice — gwwf IS the fleet's forecaster; upstream providers
are ingested sources named on channel records for skill-scoring.
`gw.weather.forecast.entry` retires (staging, removed outright).
`gw.weather.observation` gets the same treatment for symmetry of
ceremony: hard-coded `TempChannelName`/`TempValue` +
`WindSpeedChannelName`/`WindSpeedValue` (wind value optional — KMLT
sometimes reports none; absence is absence), `LocationAlias` in the
payload (same archival-honesty argument as BundleName), a
LocationNaming axiom (channel names begin with the location — the
swap-protection analog), and `gw.weather.reading` retires with it.
NEW `gw.weather.forecast.bundle.gt`: the sign-up record — embeds all
four channels as full subtypes (Temp/WindSpeed × Forecast/Observation)
plus a top-level LocationAlias, making every cross-fact an in-type
axiom (shared grid, shared schedule, target binding, quantity
targeting, location consistency, and Name = LocationAlias +
".forecast." + slug — the explicit observation↔forecast stream link:
the bundle slug extends the location alias that names the observation
broadcasts). `Name` is verbatim the broadcast radio channel; gwwf
still checks embedded copies against its canonical records at
seed/boot. One message per bundle per emission is the wire unit.

## 2026-08-11 — valve words (`9632077`)

The state/event vocabulary pair for two-position valves:
`valve.open.or.closed` (ValveOpen | ValveClosed) +
`change.valve.state` (OpenValve | CloseValve), literal, staging.
`change.valve.state` matches the legacy gwproto word of the same name
exactly (values and default), so the proactor port meets no collision.
States and events speak valve position, never actuator energization —
which position de-energized yields is deployment wiring data in the
relay's `relay.control.config` (`DeEnergizedState`, `WiringConfig`),
so an NC→NO valve rewire is a layout data edit, not a vocabulary or
actor change. First consumer: a hydronic isolation valve driven by a
board-resident i2c relay in the layout gen.

## 2026-08-11 — Snapshot-safe axiom templates: string comparisons over runtime imports (`47290f5`)

The gw.hydronic axiom-4 and gw1.zone.call.circuit axiom-2 validators
imported `sema.runtime.enums` method-locally for enums outside their
field set. Inside a restricted snapshot the package is the consumer's
(`tlayouts.sema`), the absolute import does not rewrite, and decoding
any instance raises ModuleNotFoundError — found by the first tlayouts
snapshot carrying the words. String comparisons replace the imports
(the enums are str-valued); axiom behavior unchanged.

## 2026-08-11 — Zone-call circuits in gw.hydronic; layout admits i2c relays and DAC writer (`b957c0d`)

The layout side of the zone/circuit model. `gw.hydronic/000` gains
optional `ZoneCallCircuits` (list of `gw1.zone.call.circuit`) plus two
axioms: CircuitResolution (every circuit's ServesZone names a zone in
Zones; positions distinct) and LearnedNeedsTempChannel — the
cross-record "Learned ⇒ the served zone has a temperature channel"
lands here because both lists live in this type, making the axiom
self-contained. Optional rather than required so House0 layouts stay
valid until their 1:1 circuits are generated (required at the epic-end
promote, under the both-cases bar). `gw.nolan.layout/000`'s Components
union admits `i2c.relay.component.gt` and `i2c.dac.writer.component.gt`
(the board-resident relay/DAC model the seed request pre-vendored). New
literal enum `change.zone.call.source` (SwitchToWallThermostat |
SwitchToScada) — the failsafe relay's event enum; published
`change.heatcall.source` is immutable, so the season-neutral pair
completes with a new word.

## 2026-08-11 — zone words (`1744a71`)

The zone/circuit/thermostat model from the spruce-unlimbo
zone-relays-and-thermostat-model spoke lands as vocabulary, all
staging (the promote holds to the epic's end). New enums: the circuit
FSM pair (`zone.call.circuit.event/.state`), the governance pair
(`zone.circuit.governance.event/.state`), `zone.call.source`
(season-neutral successor to published `heatcall.source`, which is
immutable and cannot be renamed), `setpoint.phase` (elevated from the
`derived_generator.py` embryo), and the circuit-record support enums
(`zone.actuator.kind`, `zone.circuit.role`, `zone.setpoint.source`,
`thermostat.kind`). New types: `gw1.zone.call.circuit` (the
stat→whitewire→relay-pair→actuator chain record),
`gw1.zone.thermostat` (promoted to a named type rather than inline
because the FromThermostat axiom must reference its Kind — axioms
cannot reach into inline objects), `zone.circuit.governance.cmd`
(SetGovernance, fsm.event-shaped + SetpointF), and `setpoint.belief`
(Phase ⇔ value presence). In-place staging edits: `gw1.hvac.zone/000`
gains optional `TempChannelName`; `gw1.scada.device.type.gt/000`
gains required `SupportsPinReadback`. Runtime regenerated with the
axiom validators implemented in the Jinja templates; the
gw1.scada.device.type.gt axiom fixtures gain the new required field;
indexes rebuilt.

## 2026-08-11 — Promote experiment words; add i2c hardware and gw.weather words (`1fccb23`)

One commit, three workstreams squashed at land time (the
hardware-merge repair plumbing folded in, invisible in the linear
history).

**Promotion —** `gw.experiment.run`, `gw.channel.gap.stats`,
`gw.channel.jump.stats`, `gw.channel.noise.stats`, and `gw.readings`
promoted staging → published (`sema promote <word> 000` ×5): status
flipped, schema sha256 pinned in `definitions/published_hashes.yaml`,
public registry regenerated — the schemas are now immutable; any
future change is a new version. The semafy-experiments design's
promotion gate is met: the folder set is done and multiple experiment
kinds exercise the words (ads-noise, the postmortem, the gap-analysis
re-run). The i2c family and `layout.lite/013` stay staging with the
scada thread, so consumer snapshots keep `--allow-staged`.

**Weather words —** `gw1.quantity` 002 (adds WindSpeed); new enum
`gw.weather.forecast.fidelity` (Unknown default as coercion target;
Live | Stored | SeasonalTemplate); new staging types
`gw.weather.channel.gt`, `gw.weather.forecast.channel.gt`,
`gw.weather.location.gt`, `gw.weather.observation` (+
`gw.weather.reading`), `gw.weather.forecast` (+
`gw.weather.forecast.entry`). Runtime and indexes regenerated; the
thirteen axiom validators implemented with counterexample fixtures.
This is the stand-up-weather-forecast design's vocabulary
(`wiki/gridworks-weather-forecast/designs/stand-up-weather-forecast/vocabulary.md`,
Accepted Pass 1) — the fresh `gw.weather.*` namespace replacing the
retired legacy `weather` / `weather.forecast` words.

**Hardware words —** six new staging words: `i2c.mux` (a
bus multiplexer as a first-class board-record entry) + `i2c.mux.type`
enum; `i2c.dac.writer.component.gt` + `i2c.dac.channel.config` (a DAC
writer component carrying per-channel EEPROM power-on defaults:
value/vref/gain) + `i2c.dac.channel` and `i2c.dac.vref` enums.
In-place staging additions: `i2c.dac.capability` gains
`MuxName`/`MuxChannel` (+ MuxPairing axiom);
`i2c.thermistor.interface.capability` gains required
`SupportedDataRatesSps` (the chip's conversion-rate menu);
`i2c.thermistor.reader.component.gt/003` gains required `DataRateSps`;
`gw1.scada.device.type.gt` gains `Muxes` + the MuxConsistency axiom
(membership, channel bounds, bus equality) and folds muxes into
BusMembership + BoardIdentifierUniqueness. Two coupling axioms
(ThermistorReaderMenuMembership, ThermistorSweepFitsPoll — the
SPS↔poll arithmetic with measured overhead and slack bound) join the
`gw.nolan.layout` axiom stash. Runtime/indexes regenerated; axiom
validators implemented with counterexample fixtures; created-stamp
cascade forward-bumped through both layouts.

The spruce-unlimbo takeover needs the layout to say
everything the summer hack knows. The gw108's three MCP4728s share
address 0x60 behind a TCA9548A, so without the mux the board record
cannot distinguish them — "the secondary pump is on dac2" was
unsayable. DAC EEPROM defaults are persistent, readable chip state
the scada verifies at startup, so they belong on a component record;
the ADS data rate is the opposite (a per-conversion config word), so
it rides the reader component with the capability menu and axioms
keeping choice, menu, and poll rate mechanically consistent
(decision + arithmetic: `wiki/hardware/gw108-provisioning.md`).

## 2026-08-10 — add gw.channel.gap.stats (`208cf81`)

**What:** on `jm/gap-stats-word`. New staging word
`gw.channel.gap.stats/000` — reporting-gap statistics for one fleet
channel over one archive window (silence counts/durations against a
cadence-aware threshold max(AbsGapS, MedianMult × MedianCadenceS),
whole-house-silence exclusion counted separately) — the
`gw.channel.jump.stats` sibling for the dropout canary. Schema +
registry entry + regenerated runtime/indexes + the three axiom
validators (WindowOrder, NonNegativeDurations, GapAccounting a/b).

**Why:** the pico-gap-analysis re-run's per-channel gap rows were
kind-specific JSON with no contract; gap statistics are channel
statistics the same way jump statistics are, with multiple consumers
ahead (gap-analysis folder, dropout canary view, rejoin/link-census
verifications), so they earn vocabulary.

---

## 2026-08-10 — codec expect= narrowing (SemaCodec.from_dict/from_file) (`03e068b`)

**What:** on `jm/channel-noise-stats`. The codec template's `from_dict`
gains an `expect: type[T]` keyword (typed via overloads: passing it
returns `T`, narrowing at the call site; omitting it keeps the
`SemaType | DegradedSemaType` union) and raises with both type names on
mismatch; a `from_file(path, expect=...)` convenience joins it. The
existing decode logic is untouched, renamed `_decode` behind the
wrapper.

**Why:** make the safe idiom the shortest idiom. Consumers currently
write decode + `assert isinstance(x, Word)` in two steps or skip the
narrowing (the exact failure the experiments repo's pyright gate keeps
catching); `codec.from_file(path, expect=GwReadings)` is one line that
cannot skip it. Companion to the GridWorks_CLAUDE sema-aligned coding
maxim.

## 2026-08-07 — add gw.readings (`12ff3ee`)

**What:** on `jm/channel-noise-stats`. New staging type `gw.readings/000`:
a self-contained archive pull — the terminal asset, the window, the
channel words themselves (oneOf data.channel.gt/derived.channel.gt), and
their channel.readings — so pulled data travels WITH its semantics and
no consumer ever reads meaning off database columns. Axioms: window
order; every readings entry's channel appears in Channels.

**Why:** the database is storage, not truth. pull_readings reconstitutes
rows into sema objects at ingress and emits one gw.readings instance;
units and display conversion derive only from the carried words.

## 2026-08-07 — gw.channel.noise.stats/000 (staging) (`7f27e04`)

**What:** on `jm/semafy-experiments`. One new staging type:
`gw.channel.noise.stats/000` — noise statistics (sample count, mean,
sd, peak-to-peak) for one fleet channel over one measurement window,
paired with the channel's own sema object via
ChannelTypeName/ChannelVersion and speaking its serialized units, with
an optional ConditionLabel tying the stats to a kind-specific condition
(e.g. an ads read mode) whose meaning lives in the experiment README.
The bench-stats sibling of gw.channel.jump.stats, same pairing pattern.

**Why:** retires the last dict-shaped result data in the experiments
repo — the ads-noise bench summaries become validated instances (µV
stats paired with the -gw-microvolts channel, temperature stats with
the -gw-temp channel, so both speak an existing channel's units and no
unit vocabulary is invented). Deliberately NOT emitted for the
postmortem window: reported-value variation there is real thermal
signal, and labeling it noise would misdescribe it.

## 2026-08-07 — reinstate field-emitted 000s: i2c.thermistor.reader.component.gt/000 + i2c.thermistor.channel.config/000 (`318e743`)

**What:** on `jm/semafy-experiments`. Two historical staging versions added
BELOW their lineages, `created` backdated to just before the 001s: the
fleet's deployed layouts (spruce, since the July deploy) emit
`Version: "000"` records for both words, disproving the 001 summaries'
"never-emitted sema 000 was dropped" belief — the archive is the truth
the word must describe. Both 000s are field-for-field identical to their
001s (pure version restamps), so the 000→001 upgrades are Version-only;
the 001 summaries' stale clause is corrected. Examples derived from the
archived spruce layout record.

**Why:** the experiments snapshot (gwexp) can now decode today's deployed
layouts typed — the ads-noise harness's legacy dict-walk fallback dies,
and every consumer of pre-registry layout records gets schema+format
validation instead of raw dict access.

## 2026-08-06 — experiments vocabulary: gw.experiment.run + gw.channel.jump.stats (staging) (`56f9883`)

**What:** on `jm/semafy-experiments`. Two new staging type words for the
semafy-experiments design (OPS-490): `gw.experiment.run/000`
(experiment result metadata: kind slug as spaceheat.name, host GNode
alias, wall-clock window, optional code ref) and
`gw.channel.jump.stats/000` (jump/spike statistics for one fleet channel
over one archive window — the canary element). The stats word declares
no units of its own: it pairs with the channel's own sema object via
ChannelTypeName/ChannelVersion (data.channel.gt's TelemetryName implies
the wire unit; derived.channel.gt's OutputUnit declares it) and speaks
that channel's serialized units.

**Why:** experiment results become validated sema instances instead of
ad-hoc JSON (pilot: ads-noise at spruce; the archive canary flagged the
board three days before its late-July chip failures). Vocabulary policy
settled in the design: only words serving multiple experiment kinds,
gw-prefaced, staging until a second experiment kind exercises them;
units are never restated where a channel word already declares them. A
gw.display.unit enum was drafted and withdrawn pre-commit (no consumer
under the pairing design; parked on OPS-489 as display()'s codomain).

## 2026-08-06 — position-point lifecycle: g.node.gt/006 + referrer sweep (`9e3c684`)

**What:** on `jm/position-point-lifecycle` (authoring + promotion squashed
to one commit). Four new versions, authored staging then `sema promote`d
dependency-first to **published** (sha256 pins in
`definitions/published_hashes.yaml`; the three staging layout referrers
stay staging). Promoted ahead of the gw_data-side review by explicit
decision: publishing unblocks the consumer-refresh cascade, and review
disagreement, if any, arrives as new versions. The versions:
`g.node.gt/006` — axiom 2 (*PhysicalGNodeLocations*) becomes
activation-conditioned ("If Status is Active and BaseClass != Logical,
PositionPointId SHALL NOT be null"), PositionPointId description reworded
to the lifecycle (null until a location is registered), new
Pending-physical example. `g.node.forest/002` — Nodes rebind to :006,
`SendTimeMs` joins `required`, prose trimmed to the field's own meaning.
`g.node.create.cmd/001` — rebind + new axiom 1 *LocationlessAtCreation*
(`NewNode.PositionPointId SHALL be null`); composed with g.node.gt/006
axiom 2, physical GNodes enter Pending. `g.node.reparent.cmd/002` —
rebind only. Staging referrers rebound in place (`gw.house0.layout/000`,
`gw.house0.operational.params/000`, `gw.nolan.layout/000` + embedded
example versions), their `created` stamps forward-bumped to the 006
sitting (dependency-timestamp ordering). Indexes + runtime regenerated;
new-version upgrade/axiom implementations ported (forest 001→002 upgrade
refuses without SendTimeMs; create.cmd 000→001 refuses when a
PositionPointId is carried — an upgrade never fabricates or drops); new
v006 fixtures (Pending-locationless default; Active-locationless axiom-2
counterexample). g.node.gt/006's extended description records the
composition with create.cmd/001: activation requires holding a position
point, and a Pending node may hold one — registration and activation are
separate acts on separate planes.

**Why:** the position-point-lifecycle design (OPS-488): position-point
presence becomes an activation invariant instead of a creation invariant,
clearing the way for gnr's encrypted location store with a real FK, and
the forest bump doubles as the sender-time required-flip (OPS-472's first
adopter finishing the adoption).

**Why:** The api-types review exposed two enforcement gaps. First, the
runtime generator silently degraded a metaschema-illegal construct
(`type: [{$ref: …}, "null"]`) to `list[Any | None]`, so a format
mismatch stayed invisible. Second, gjk and gridworks-web-backend store
enum states as positional indexes — a scheme resting on the spec's
append-only enum-order rule (`spec/authoring/enums.md` "Evolution
Rules"), which was declared but not mechanically enforced. Four
guardrails: (1) every schema file under `definitions/` must validate
against the JSON Schema 2020-12 metaschema — a registry test plus a
build gate at the top of runtime regeneration, so an illegal schema
fails the build instead of generating garbage (new `jsonschema`
dependency); (2) the generator's bare-`Any` fallbacks (unresolvable
$ref, un-narrowable type list, unknown construct) now raise naming the
schema and property — the deliberate open-object `dict[str, Any]`
mapping stays, it is a faithful rendering; (3) each versioned enum
version's `enum` list must start with the previous version's list
verbatim (append-only, enforced across versions; published-hash
pinning only froze each version's own file); (4) generated runtime
enum classes must carry values in exactly the definition file's order
(artifact-level check that catches generator reordering bugs the
prefix test cannot); (5) every property key in a type schema —
recursively through inline objects — must be PascalCase (spec Principle
2, previously unenforced: the existing name tests police lowercase
dotted word names, not the wire field names). A coverage audit found
the other suspected gaps already closed (enum default membership,
examples decoding through the generated runtime). Negative tests
(`tests/test_guardrails_fire.py`)
prove each guard actually fires on the original illegal construct —
they also documented that non-canonical $ref URLs were already rejected
by `normalize_ref` before the generator's new check (kept as
defense-in-depth).

## 2026-08-05 — PR changes to synced.readings.bundle and operating.state.sequence (`e071165`)

**Why:** Review of the jds/api-types PR against field data (beech report
`f32945f7`, 2026-02-10) showed `operating.state.sequence/000` could not
carry real machine states: values are PascalCase enum values, which
`spaceheat.name` rejects (masked because the invalid
`items: {type: [$ref, "null"]}` union generated `list[Any | None]` —
nothing was enforced), and real transitions arrive milliseconds apart
(12 ms in the beech report), so `utc.iso8601.seconds` timestamps
collide. Revised in place (staging): ValueList → `pascal.case`,
TimestampList → `utc.iso8601.millis`, new strictly-increasing axiom,
extended_description reframing the type as a projection of
`machine.states` into an analytics channel — with a verbatim beech
example on a curated analytics channel
(local-control-all-tanks-state) and a note that debugging a failed state change
means going back to the reports' `machine.states` (the projection drops
StateEnum and the chain-of-command MachineHandle). The
extended_description also pins the gap decision: unknown-state spans are
expressed by absence, and `None` is deliberately not a defined value
(field reports re-assert every machine's state each slot, so gaps only
mean the SCADA wasn't reporting — window-shaped information, not a
sentinel's job).
`synced.readings.bundle/003`: described LatePersistenceTimePeriodList
(windows whose readings were persisted late/backfilled) and added axiom
6 well-formedness (exactly-two elements, ordered, within the bundle
span); fixed stale `ChannelDefinitions` references left from an older
shape, scoped the "rectangular, time-aligned" language to
ChannelReadingsList (state sequences are event-form, not grid-aligned),
and gave the bundle example a non-empty
OperatingStateSequenceList (the beech local-control sequence rebased
into the example's window, real millisecond digits kept). Runtime tests
added for both.

## 2026-08-04 — Remove CLAUDE.md; move contributor mechanics into README (`a8d75af`)

**Why:** The repo shipped a tracked `CLAUDE.md` that presumed a specific
AI-assisted setup — a `/make-sema-word` slash command and umbrella-wiki
machinery that don't exist in this repo — and its Universal MUSTs restated
what the spec already governs. A public repo should not presume
contributors' tooling; the spec stays canonical for all vocabulary rules.
The durable contributor mechanics moved to `README.md`: the
topic-branch-off-`dev` convention (Contributing) and the new-type-version
delta discipline (the three coupled places + the nested-upgrade lift
rule). Also dropped a private-wiki pointer from `snapshot_lint.py`'s
docstring — repo files stand alone; the follow-up reference now points at
the in-repo snapshot spec.

## 2026-07-29 — g.node.forest/001: optional SendTimeMs, published (`6f910aa`)

**What:** New version 001 of `g.node.forest`:
optional `SendTimeMs` ($ref `utc.milliseconds`) — the sender's clock at
forest assembly, per the sender-time standard (wiki sema design, OPS-472).
The word's description records the invariant: the registry stamps
wall-clock; it is a notary and is never simulated. Registry entry
(latest 001, utc.milliseconds joins structural deps), upgrade template
000→001 (dump → version bump → validate; docstring mirrors summary),
indexes + runtime regenerated, promoted to published (hash pin).

**Why:** first adopter of one uniform name for
time-as-the-sender-understands-it — the created-at field zoo
(CreatedMs/TimeCreatedMs/UnixMs/…) converges on SendTimeMs as words
naturally version. Immediate consumer value: gjk's registry projection
gains an order-aware guard input; hybrid-universe sim-time analytics get
a uniform slot.
**Verified:** registry validation + full sema suite green.

## 2026-07-28 — snapshot CLI: clean-checkout guard; no repo-tree writes (`e161c90`)

**What:** two pieces, squashed to one commit. (1) New executable
`template_regen_snapshot.sh` at the repo root, beside
`template_seed_request.yaml`: the generic form of a consumer repo's
`scripts/regen_sema_snapshot.sh` (prepare + build + rsync-mirror), with
three CHANGEME facts (package name, seed path, vendor dir) and a loud
refusal while unedited — the seed template covered what a snapshot
contains, but each new consumer repo reinvented the wiring script; the
pair now travels together. (2) `cli/snapshot.py`. `sema snapshot
prepare`/`build` refuse to run from a dirty sema checkout (SystemExit
listing the dirt; skipped gracefully outside a git checkout). `prepare`
computes the public registry in memory instead of rewriting
`indexes/public_registry.yaml` in place — the snapshot path now writes
nothing into the repo tree (`output/` only) — and refuses when the
committed index is stale against `definitions/registry.yaml` (fix:
`scripts/build_indexes.sh`). `build_indexes.sh` and `sema promote` keep
writing the index; that is their job. The three snapshot test files drop
their monkeypatches around the old in-place write.

**Why:** a consumer regen (gjk, 2026-07-28) showed the in-place write
riding a branch switch and getting swept into an accidental commit
alongside concurrent WIP. A snapshot must be reproducible from a commit
hash and leave the repo exactly as it found it; consumer regen scripts no
longer need their own guard/restore choreography.
**Verified:** suite 393 passed + 1 xpassed; ruff check + format clean on
the four touched files.

## 2026-07-28 — gw.hydronic: the hydronic block is strategy-shared (`6d496b1`)

**What:** `gw.house0.hydronic` renames to `gw.hydronic` (staging, in place —
single referrer, no independent artifacts): nothing in it was
house0-specific (Zones, TotalStoreTanks, UseSiegLoop, SiegLoopPlumbed,
PrimaryFlowSource, and Strategy — whose job is distinguishing House0 from
Nolan). `gw.house0.layout` re-points its Hydronic `$ref`; `gw.nolan.layout`'s
Hydronic goes from open object to the typed `$ref` — Nolan is a hydronic
heating system and now says so in the contract.

**Why:** the names hierarchy already shares the hydronic layer across
strategies; the layout words now match it.

---

## 2026-07-27 — Board-resident model + description-placement sweep: BoardComponentId anchoring, scada.board.component.gt, CT capability (`f6f5462`)

**What (this cluster, 7/23 + 7/27):** the board-resident component model lands
whole. New words: `scada.board.component.gt/000` (the physical board instance
that device components anchor to), `i2c.ct.interface.capability/000` (CT
sibling of the thermistor interface; circuit facts land as extracted from the
schematic), `gpio.sensor.component.gt/000`. In-place staging reshapes:
`gpio.sensor` and `gpio.relay` and `i2c.thermistor.reader/003` gain required
`BoardComponentId` and lose `DeviceType` (TypeName is the kind; the board
component carries board identity); `SendToDerived` dropped from
`gpio.sensor.component.gt` and `i2c.thermistor.channel.config/002` (derived
routing is computable from DerivedChannel InputChannelNames);
`gw1.scada.device.type.gt` gains axiom 3 (BoardIdentifierUniqueness — one
silk-screen namespace per record) and its CtAdc re-types to the CT capability;
`gw.nolan.layout` union gains the board component and axiom 2
(BoardResolution: BoardComponentId resolves, board record matches, named
pin/ADC exists). Deleted outright: `i2c.adc.capability` (staging-only, single
referrer, no independent artifacts — the gw108.gpio.relay-placeholder
precedent); `replaced_by` on the two gw108-prefixed words.

Also in this cluster: `i2c.relay.component.gt` reshaped the same way
(required BoardComponentId, no DeviceType), and the description-placement
sweep — property descriptions and top-level word descriptions no longer
reference other sema words informally; those pointers moved to
`extended_description` (33 words touched; formal `$ref`s untouched).

**Why:** function belongs to the board's pin registry and node/channel names,
never the vocabulary word; silk-screen names are only unique per board, so
resolution must run through an explicit board instance; overlapping layout
information is legible when axioms enforce its consistency; prose references
in descriptions drift, so informal cross-word pointers live only in
`extended_description`. Decided with Jessica 7/26-27.

**What:** new staging word `gpio.sensor.component.gt/000` (the native-GPIO
input sibling of `gpio.relay.component.gt`: GpioName against the board's
NativeGpioInputs, SenseMode, SendToDerived, no ConfigList); `replaced_by`
markers on `gw108.vdc.relay.component.gt` (→ gpio.relay.component.gt) and
`gw108.gpio.sensor.component.gt` (→ gpio.sensor.component.gt); the
`gw.nolan.layout/000` components union swaps to the two board-generic words;
indexes + runtime regenerated.

**Why:** parallel structure — function (Vdc) belongs to the board's pin
registry and the node/channel names, never the vocabulary word; the modern
mechanism-named pair already existed with board-record pin resolution, and
the gw108-prefixed words were the odd ones out on both axes. Decided with
Jessica ahead of the dev-spruce layout gen so the first artifact emits the
modern shapes.

---

## 2026-07-23 — bump data channel and g node in gw.nolan.layout (`ea08ebb`)

**What:** in-place staging update of `gw.nolan.layout/000`: the `sh_nodes`
and `data_channels` `$ref`s move from `spaceheat.node.gt/302` and
`data.channel.gt/002` to `/303` and `/003`; registry deps + summary updated;
indexes and runtime regenerated.

**Why:** the word pinned the pre-InPowerMetering-fold versions while its own
axiom 1 declares that flag replaced by the transactive-power channel — and
the consumer already runs post-fold (scada's `nolan-layout.json` fixture is
303/003; gwsproto NolanLayout uses latest). Staging words are mutable in
place; this aligns the contract with demonstrated reality ahead of the
dev-spruce layout gen (OPS-392).

---

## 2026-07-21 — g.node.cmd.ack + g.node.cmd.nack v000, published (`a663914`)

**What:** the registry's write-command reply words. `g.node.cmd.ack/000`
(`CommandHash`) and `g.node.cmd.nack/000` (`CommandHash`, `Reason`) — success
vs refusal discriminated by TypeName, never a field; correlation by the
command's content hash (an opaque string — the hashing scheme stays
registry-internal per the content-address exploration). Both promoted to
published in the same change.

**Why:** the write path was fire-and-forget, so a refusal was silence — the
operator learned of it by a 20-second poll timeout, and the reason lived only
in the registry's journal. With typed replies riding the bus, the sender gets
an instant verdict and the ear's capture makes every refusal a first-class
audit record with its reason attached.
**Verified:** sema suite 393 green (incl. both words' generated round-trip
tests); promote closure checks.

## 2026-07-21 — g.node.reparent.cmd/001: optional Proof, published (`c4b3536`)

**What:** new version 001 adds optional `Proof` (opaque authorization
artifact, mirroring `g.node.create.cmd`'s field); 000 untouched. Upgrade
template is a pass-through version lift; promoted `staging → published` in
the same change (pin recorded). Runtime regen rebinds the versionless class
to 001 and adds the explicit `GNodeReparentCmd000`.

**Why:** the registry's stop-gap write authorization hash-verifies a Proof on
every write command; create already carried the field, re-parent did not. A
new version rather than an in-place edit — 000 was published (2026-07-20) and
published means immutable, even at one day old with zero wire traffic.
**Verified:** sema suite 391 green (incl. the generated 001 round-trip +
upgrade tests); promote's closure check.

## 2026-07-20 — Publish g.node.create.cmd v000 (`f1155e4`)

**What:** `sema promote g.node.create.cmd 000` — `staging → published`,
schema sha256 pinned in `definitions/published_hashes.yaml`, public registry
regenerated. No schema content change.

**Why:** the grid-node-registry deploys to the `hw1` broker, and staging
words are dev-broker-only; with this flip every word the gnr snapshot vendors
is published, clearing the word-status gate for the deploy.
**Verified:** promote's own closure check + full sema suite 389 green.

---

## 2026-07-19 — Gw108Adc + i2c.thermistor.reader.component.gt/003: board-resident ADC (`e9b050f`)

**What:** on `jm/single-bus-owner` (off dev post-merge). `Gw108Adc` appended in place to
staging `gw1.device.type/001` (board-resident ADC category, the `Gw108I2cRelay` pattern).
New `i2c.thermistor.reader.component.gt/003` (staging): drops `Bus`, `AdcAddress`,
`AdcReferenceVolts`, `SeriesResistanceKOhms` — all facts on the board record's
thermistor-interface capability entries — and adds required `AdcName` naming that entry
in the board's `ThermistorAdcs`; `DeviceType` value becomes the ADC's own (`Gw108Adc`,
was the board's). The `002→003` upgrade is context-dependent
(`upgrade_requires_context`, same as this type's `001→002`): `AdcName` derives from
matching `AdcAddress` against the board record, which a standalone payload doesn't
carry. Delta recorded in the three coupled places; axiom 1 (ChannelNameUniqueness)
ported to the 003 axiom template. `gw.nolan.layout/000` (staging, in place, the reader's
only referrer) moves its Components oneOf to `:003`, with the created-stamp
forward-bump the dependency-ordering rule requires; no embedded example to re-emit.
Suite 390 passed.

**Why:** the single-bus-owner prerequisite (spruce-relay-control spoke) and step 2 of
the pulled-forward i2c-board-components plan: the board record is the single source of
physical truth, so the reader component stops carrying physical facts and the scada's
ADC reads can move onto the serialized `I2cBus` actor. Companion scada work follows
(twin alignment, reader actor off blinka/adafruit onto bus-ops).

## 2026-07-19 — adding examples to the new hp-related device types (`2925363`)

**What:** on `jm/i2c-relay-capability`. `examples:` added in place (staging) to
`hp.device.type.gt/000` and `hp.control.box.device.type.gt/000`, with real Samsung AE055
nameplate data from the Drive transcription doc ("Nameplate data — AE055FCYDCG +
AE055FEYMCG (transcribed)"): ODU 54,600 Btu/h heat & cool, compressor 18.9 A, R32,
MCA/MOP 32/40; box water pump 0.9 A, BackupHeaterKwList [2, 4]. `MaxKwEl: 4.35` is
derived (18.9 A × 230 V), not a nameplate line — JM to confirm or correct. Box example
omits Mca/Mop (nameplate lists them per backup-heater config — wrinkle captured in the
hp-device-types spoke). Suite 388 (each example now decodes through the generated
runtime).

**Why:** the examples are the conformance fixtures: the scada `gwsproto_sema_conformance`
sweep decodes each word's canonical example through the gwsproto twins — with them, both
hp words moved to fully conformant (36 → 38). Companion gwsproto commit adds the twins.

## 2026-07-19 — hp device-type families; SamsungAE055 values; .gt seed-coupling notes (`69bcac8`)

**What:** on `jm/i2c-relay-capability`. Two new staging record families, flat,
`DeviceType`-keyed (the `ads111x.based.device.type.gt` pattern): `hp.device.type.gt/000`
(compressor-bearing units — required DeviceType, MaxKwEl, HeatingCapacityBtuHr,
CoolingCapacityBtuHr + the three primary-pump facts; optional Refrigerant,
CompressorRatedAmps, Mca, Mop, ProductInfoUrl, DisplayName) and
`hp.control.box.device.type.gt/000` (control boxes — the monobloc's indoor unit:
hydraulics, control electronics, local touch-screen, ODU comms; required DeviceType + the
three pump facts; optional WaterPumpRatedAmps, BackupHeaterKwList, Mca, Mop,
ProductInfoUrl, DisplayName). `ProductInfoUrl` (plain string, both families) links the
publicly accessible product-info folder — the GridWorks pattern of a public Drive folder
per device category with manuals, nameplates, wiring diagrams, controls notes. The `.gt`-convention
`extended_description` note (`.gt` = coupled bijectively with a canonical-seed table;
position doc: `wiki/vision/where-meaning-lives-in-gridworks.md`) swept across all 30
seed-coupled `.gt` words (latest non-draft versions), each naming its seed database —
terminalasset registry for layout words, grid node registry for `g.node.gt` +
`connectivity.edge.gt`, FIS for `g.node.instance.gt`. Excluded as not seed-coupled
(embedded value objects, `.gt` by naming inertia): `position.point.gt`, `hubitat.gt`,
`hubitat.poller.gt`, `maker.api.attribute.gt`; also excluded: the two `replaced_by` CAC
words and the draft `gw108.gpio.relay.component.gt`. The 7 published words in the sweep
were re-pinned via `published_hashes --rewrite` (JM-sanctioned; prose-only, no validation
change). The three primary-pump facts
(PrimaryPumpFactoryInstalled / PrimaryPumpOverridable / PrimaryPumpAlwaysOn) are REQUIRED
on both — no assumed defaults. Staging `gw1.device.type/001` appended in place:
`SamsungAE055FCYDCG` (spruce ODU) + `SamsungAE055FEYMCG` (spruce control box). Indexes +
runtime regenerated; suite 386 passed; new-type round-trip smoke-checked.

**Why:** hardware-layout-pass-one (OPS-407), the hp-device-types spoke: retire
`gwsproto.enums.HpModel` + `ScadaSettings.hp_model`'s silent default into the device-type
model — heat pumps need exact-designation identity because control code branches on model,
and the maple pump-doctor defect (OPS-450) is the running cost of the pump facts having no
structured home. Enum values appended in place per JM decision (a); nameplate-grounded
mints for the legacy four HpModel values follow as nameplates are confirmed. Scada-side
follow-on (gwsproto twins, consumer call sites, thin `hp-ctrl-box` components) is its own
gating.

## 2026-07-13 — cop.curve + heating.curve; operational-params control block (`7657167`)

**What:** on `jm/i2c-relay-capability`. Two new staging words: `cop.curve/000` (Intercept,
OatCoeff, LwtCoeff, Min, MinOatF — COP = Intercept + OatCoeff·OatF + LwtCoeff·LwtF, floored at
Min below MinOatF) and `heating.curve/000` (AlphaTimes10, BetaTimes100, GammaEx6 heat-loss
coefficients + the intermediate and design-day anchor points + MaxEwtF).
`gw.house0.operational.params/000` (staging, in place) gains the control/optimization block —
SystemMode (`gw1.system.mode`), SeasonalStorageMode (`gw1.seasonal.storage.mode`), CopCurve,
HeatingCurve, HpTurnOnMinutes, ShortCycleBuffer, LoadOverestimationPercent, OilBoilerBackup,
HorizonHours, Latitude, Longitude — all REQUIRED (no assumed defaults); description, example,
and extended_description rewritten to present tense. Created-stamp cascade bumps ops-params to
the new words' stamp. Indexes + runtime regenerated; suite 386 passed.

**Why:** hardware-layout-pass-one (OPS-407), the operational-params spoke's post-boot step: the
tunable state that changes without rewiring hardware moves out of scada deployment config into
the authored third artifact. The two curves get their own words because they are reusable
concepts (`flo_params` assembly is the eventual DRY consumer). The hydronic-sourced trio
(UseSiegLoop, CriticalZoneList, ZoneKwhPerDegFList) is deliberately NOT added yet — it moves
when `gw.house0.hydronic` strips, so every value has exactly one authored home at every commit
point. Companion gwsproto + tlayouts commits.

## 2026-07-09 — capability words: i2c.relay.capability + i2c.expander; board record reshaped (`3c7e3fb`)

**What:** on `jm/i2c-relay-capability`. Five new staging words + one staging reshape.
`i2c.relay.capability/000` replaces `i2c.relay.config` — RelayName (the device's physical
marking), ExpanderIdx, RegisterIndex, BitIndex, SupportedWiringConfigs; no I²C address.
New `i2c.expander/000`: one GPIO expander on a board — ExpanderIdx, I2cBus, and exactly one of
`I2cAddress` (soldered) / `AllowedI2cAddressList` (DIP-selectable), axiom-enforced. The three
staging siblings rename for the same reason: `i2c.adc.config` → `i2c.adc.capability`,
`i2c.dac.config` → `i2c.dac.capability`, `i2c.thermistor.interface.config` →
`i2c.thermistor.interface.capability` (old staging words deleted). `gw1.scada.device.type.gt/000`
(staging, in place) gains `Expanders`, re-points its refs to the capability words, extends Axiom 1
BusMembership to Expanders and adds Axiom 2 ExpanderMembership, and swaps its giant gw108 example
for a minimal krida-flavored one. Published `i2c.relay.config/000` stays frozen with word-level
`replaced_by: [i2c.relay.capability]`; `i2c.bit.address` stays published (the bus-op words use it).
Created-timestamp cascade forward-bumps `gw1.scada.device.type.gt:000` and the two layouts
(`gw.house0.layout:000`, `gw.nolan.layout:000`) to the new words' stamp. Axiom validators
implemented in the templates (the expander stub + the reshaped board axioms); the
gw1.scada.device.type.gt counterexample fixture rewritten to the new shape + an Axiom 2
counterexample added. Indexes + runtime regenerated; suite 384 passed.

**Why:** hardware-layout-pass-one (OPS-407), prompted by the gw108-at-beech board swap. Two words
both named "config" meant opposite things — `relay.control.config` is the *chosen* configuration,
`i2c.relay.config` the *offer*; "capability" says what is possible. The DIP-switch reality forced
the address out of the per-relay entry: allowed addresses are a board-type fact (the expander
entry), the chosen address a deployment fact (the component's `I2cAddressList`, index-aligned with
Expanders). Supersede-not-demote keeps published history immutable — nothing ever moves published →
staging in a commit. The record's RelayNames carry physical markings (`Relay1`–`Relay32` on the
krida panel) so field support can identify relays from the record; the panel's first-bank inversion
becomes declared pin data instead of `gw_to_pin` driver arithmetic (scada-side instance in the
companion `gridworks-scada` commit).

## 2026-07-08 — g.node.create.cmd v000: registrar-facing create (staging) + branching note (`24fdd1f`; re-landed on dev-lineage 2026-07-20 as `29af7e8` — the authoring branch had strayed from the no-long-lived-vocabulary-branch rule its own branching note states)

**What:** new type `g.node.create.cmd/000` (`status: staging`) — `NewNode` =
`g.node.gt/005` + optional opaque `Proof` string; registry entry + indexes +
runtime regen. `CLAUDE.md` gains a Branching section (topic branches off `dev`,
PR back; no long-lived vocabulary branch — new with the staging tier).

**Why:** the grid-node-registry populate step requires every row born as a
command (`command_log` from birth), and creation had no word. One generic
registrar word, one node per command, parents-first — the multi-party
certification ceremony (TaValidator plane) arrives upstream later and *feeds*
this word rather than replacing it (legacy review in the gnr
create-words-and-validation-stubs exploration). `Proof` mirrors
`g.node.forest`'s seam: opaque until the authority substrate fixes a format.
Staging while the write surface converges; promotion to published gates the
EC2 deploy. **Verified:** sema suite 382 passed; vendored into gnr
(`--allow-staged` dev-only snapshot), gnr suite 41 passed.

## 2026-07-08 — governance: promotion is owner-on-a-branch via PR (`4c6545e`)

**What:** `spec/governance.md` gains a "Promotion (staging → published)" section: the word's
owner promotes on a branch (`sema promote`) and opens a PR; the diff — flipped status line, hash
pin, regenerated public registry — IS the promotion record; validation gates the merge; clusters
promote bottom-up on one branch.

**Why:** OPS-445 built the mechanism but left the workflow implicit; this pins who promotes and
how it is reviewed, decided 2026-07-08. Spec edit sanctioned in conversation.

## 2026-07-07 — staging word status: required statuses, hash pins, published-only snapshots, sema promote (`059f6ad`)

**What:** the OPS-445 staging tier, whole stack. Every registry entry now carries an explicit
`status` (250 lines written; absence is a validation error): types + versioned enums per version
`draft|staging|published`; versionless types + literal enums word-level three-tier; formats
word-level `draft|published` (never stage). Initial partition per the reviewed derivation —
published is owed to the broker archive (wire-reached broker-crossing words + their `$ref`
closure + everything non-layout); the layout-work cluster and anything using it is staging (110
published / 62 staging type versions, 7 staging enum versions + `i2c.adc.channel`).
`build_public_registry` builds the ACTIVE surface (staging + published), requires statuses,
enforces formats-never-stage and the published-closure rule (published may not `$ref`
staging/draft). New `definitions/published_hashes.yaml`: sha256 pin per published schema file,
suite-enforced (`test_published_hashes.py`) — editing a published file fails CI. `sema snapshot
prepare` defaults to published-only (fails listing staging offenders); `--allow-staged` builds a
dev-only snapshot marked machine-readably (`indexes/staging.yaml`) and with a "PLEASE ONLY USE IN
DEV" README banner. New `sema promote <name> [version]`: verifies the closure is published, flips
the one status line (never touches `created`), records the pin, regenerates the public registry.
Spec updated to match (structure.md Status Field rewrite incl. promotion-never-rewrites-`created`;
primary.md publication paragraph + glossary; snapshot.md published-only section; consequential
status lines in registry/types.md, enums.md, formats.md). `build_gwta_snapshot.sh` passes
`--allow-staged`.

**Why:** the vocabulary is in real cross-repo use (tlayouts, gwta, scada) while the layout words
are still being reshaped — draft-vs-published had no honest place for that. Staging names it:
mutable, snapshot-consumable, dev brokers only. The strength of sema is that published means
trustably immutable, so the tier comes with teeth rather than an honor system — hash pins, the
published-only snapshot default, and closure coherence. Suite green (381 passed); runtime regen
zero-diff; promote exercised live (error paths + a real flip, restored).

## 2026-07-06 — retroactively register new.command.tree/001 (the spruce wire version) (`4529883`)

**What:** `new.command.tree/001` registered mid-chain between the existing 000 and 002:
`ShNodes` as a single `$ref spaceheat.node.gt/301` (no oneOf), same FromGNodeAlias/UnixMs/axiom 1
(PrefixClosedHandles, validator ported from 000's template). Its `created` is **backdated** to
`2026-06-26T03:35:00Z` (same sitting as 002, ordered before it, after every dependency) so the
spec's version-order/created-order SHALL holds untouched — a deliberate one-off against the
real-wall-clock timestamp maxim, sanctioned for this bootstrap catch-up; the 001 schema description
records the retroactive story and the backdate. Upgrade chain re-split: `000_to_002` template
deleted, `000_to_001` (lift nodes to 301) + `001_to_002` (lift 301→303) added; 002's registry
summary re-mirrored to the new 001→002 delta. Indexes + runtime regenerated (new
`NewCommandTree001` old-version class). No spec or test changes.

**Why:** the gwsproto↔sema conformance sweep surfaced gwsproto pinning `new.command.tree/001` —
a version sema never had. Archaeology: the scada protocol bumped 000→001 on 2026-01-28
(`46739eaa`, spaceheat.node.gt 300→301 gaining BoardComponentId), and the spruce scada
(`actual-spruce`) has emitted `"Version": "001"` with 301 nodes ever since — real wire data with
no describing word (the archive is the truth the word must describe). Mainline dev emits 000/300
(covered by 000's oneOf); jm/spruce-unlimbo's "001" had silently drifted to 303 nodes and is
relabeled 002 scada-side (`25d8249e`). **Verified:** suite green (379 passed, 1 xpassed — includes
the all-examples runtime decode of 001's example at own version); witnessed chain: 000 example
auto-upgrades → 002; 001 example decodes at own version and `upgrade()` reaches 002 with nodes
at 303.

## 2026-07-04 — LayoutLite010: Allow Ha1Params v004 LayoutLite011: Allow Ha1Params v004,v005 (`1b8a6ca`)

**What:** (Joe, PR `jds/import-fixes`) `layout.lite/010` `Ha1Params` widened in
place from `$ref ha1.params/005` to `oneOf[004|005]`, and `011` from `/006` to
`oneOf[004|005|006]`, with the matching registry `direct_dependencies`/summary
updates, index rebuild, runtime regen (the `Ha1Params004|005(|006)` unions in
`old_versions/layout_lite_*.py`), and upgrade-template adjustments (the
009→010/010→011 per-step ha1 lifts drop; 011→012 walks ha1 to 006).

**Why:** a **sanctioned in-place mutation of published versions** — the ruling:
the already-published wire data is the source of truth, and the fleet genuinely
shipped `layout.lite:010/011` messages carrying `ha1.params:004/005` payloads
(the S3 archive holds them), so the published schemas misdescribed reality and
correcting the word beats minting a new version that the historical data could
never carry. Unblocks the journalkeeper ingesting those archives (gjk PR #169
vendors this — its snapshot now regens identically from this branch).
**Verified:** full sema suite 177 passed incl. the round-trip gate and the
upgrade-summary↔template mirror; gjk regen + suite green downstream.

## 2026-07-04 — all examples decode through the runtime; stash stale gw.house0.layout example (`0ac441f`)

**What:** on `jm/example-runtime-validation` (off `jm/sim-vocab`).
`tests/runtime/test_example_runtime_validation.py` drops its grown-as-touched allowlist and now
decodes **every** non-draft type example through the generated runtime at the example's **own
version** (`auto_upgrade=False`, the snapshot round-trip gate's semantics) — 133 example-bearing
versions covered. Draft versions are skipped (no generated runtime class); a non-draft version whose
example can't find a runtime class fails. The one stale example this surfaces —
`gw.house0.layout/000`, broken by the in-place channel-config reshape (3399 runtime errors) — is
**stashed**: moved out of `000.yaml` into the type's `stash_axioms.md` as the structural reference
until the tlayouts generator authors the reshaped layout (the generated instance becomes the fresh
example). The `x-gridworks` axioms block stays in `000.yaml` untouched.

**Why:** an example that doesn't decode through the current runtime is a broken contract advertised
as a worked example; it should fail the main suite the moment a reshape lands, not later at a
consumer's snapshot build. Design: OPS-442. **Verified:** full suite green (377 passed, 1 xpassed);
ruff check + format clean; index + runtime regen are no-ops.

## 2026-07-04 — layouts reference g.node.gt v005 (`b901ee1`)

**What:** the three unpushed layout-family types that carry GNode identity —
`gw.house0.layout/000`, `gw.nolan.layout/000`, `gw.house0.operational.params/000` — bumped their
`g.node.gt` `$ref` `004` → `005` **in place** (no version bump; all three are unpushed → mutable).
Registry: the three `direct_dependencies` entries → `g.node.gt:005`, their `created` forward-bumped
to `2026-07-04T14:50:00Z` (dependency ordering — `005` was created 2026-07-03; the cascade stops at
these three, nothing references them), `metadata.last_updated` same stamp. The six embedded example
GNode instances (3 in house0.layout, 3 in operational.params; nolan has none) bumped to
`"Version": "005"` — their aliases already satisfy the new axiom 6 (≥2 dotted words). Indexes +
runtime regenerated.

**Why:** `g.node.gt/005` (`e5f4141`) canonized "the universe segment is a namespace, not a
GNodeAlias" (axiom 6, ≥2-word alias); the layouts we are actively authoring should bind to that
contract rather than pre-axiom `004`. `fis.authority.manifest/000` deliberately stays on `004` —
FIS-domain, not this pass's to move. gwsproto `GNodeGt` catch-up (add `check_axiom_6`, docstring →
`/005`) is the scada-side follow-on. **Verified:** suite green after regen (267 passed, 1 xpassed).

## 2026-07-03 — Board-resident relay vocabulary: relay.control.config + i2c/gpio relay components (`fae8d27`)

**What:** three new type words for the board-resident, one-relay-per-component model, plus a
migration marker. `relay.control.config/000` = `relay.actor.config/004` **minus the positional
`RelayIdx`** (same three relay event/state axioms, ported), for relays identified by name against
their board rather than by index. `i2c.relay.component.gt/000` and `gpio.relay.component.gt/000` —
board-**generic** thin per-relay components: `{ComponentId, DeviceType, RelayName|GpioName,
ConfigList:[relay.control.config] (axiom ExactlyOneConfig), DisplayName?, HwUid?}`, referencing the
board's `I2cRelays` / `NativeGpioOutputs` map (`gw1.scada.device.type.gt`) by `pascal.case` name; the
board stays the single source of the physical address. `relay.actor.config` gains
`replaced_by: [relay.control.config]` (advisory migration marker; not frozen — still in service for
the legacy `i2c.multichannel.dt.relay.component.gt` multiplexer until krida becomes a board device
type). Registry entries + runtime axiom templates ported + regen. Suite green (267).

**Why:** hardware-layout-pass-one board-resident relay model (OPS-407). The relay decommission
(i2c-board-components spoke, previously pass-two): retire the positional multiplexer for one relay per
component, identified by name against the board. Authored ahead of the layout/actor migration so
future work needs no further sema round — `RelayIdx` is obsolete once krida is also a
`scada.device.type` with named `I2cRelays`, at which point `relay.actor.config` fully retires. Pairs
with `gw1.device.type/001` (`Gw108I2cRelay`/`Gw108GpioRelay`, `11be3be`).

## 2026-07-03 — gw1.device.type/001: add Gw108I2cRelay + Gw108GpioRelay (`11be3be`)

**What:** additive version bump of the `gw1.device.type` versioned enum (v000 → v001),
appending two board-resident relay device categories — `Gw108I2cRelay` and
`Gw108GpioRelay` — to the end of the value list (the existing 20 values unchanged and in
order; default `EgaugePowerMeter` unchanged). Registry `latest_version` → `001` with the
`added_values` entry; `last_updated` → 2026-07-03T19:45:00Z; regenerated `indexes/` +
runtime (`gw1_device_type.py` gains the two `auto()` members; `old_versions/gw1_device_type_000.py`
frozen). Suite green (267).

**Why:** hardware-layout-pass-one / the board-resident relay model (OPS-407). The
board-resident per-relay components being authored next (`i2c.relay.component.gt`,
`gpio.relay.component.gt`) each carry their own coarse `gw1.device.type` value — a relay
on a gw108 board is its own device category, distinct from the board itself
(`GridworksScadaGw108`), which the node reaches via `BoardComponentId`. Minting the enum
values first (nothing `$ref`s the enum — components carry `DeviceType` as an open
`pascal.case` string, so the bump does not cascade) lets those component types land without
a second sema round. Next: `relay.control.config` (= `relay.actor.config` − `RelayIdx`) +
the two component types.

## 2026-07-03 — Forest topology vocabulary + g.node.gt v005 (≥2-word alias) (`e5f4141`)

**What:** the Grid Node Registry's topology vocabulary reworked to the
**forest** model (OPS-419). `g.node.gt` **v004 → v005** adds axiom 6
`GNodeAliasHasBody` (`Alias` — and `PrevAlias` when present — SHALL have ≥2 dotted
words; the universe segment is a namespace, not a GNodeAlias) with its identity
upgrade template. **Retired** the flat `g.node.topology.broadcast` (unpushed) in
favour of one reused **`g.node.forest`** payload (`Roots` as `left.right.dot` +
`Nodes` as `g.node.gt/005` + `Edges` as `connectivity.edge.gt` + an optional `Proof`
seam), plus a **`g.node.forest.request`** read query (`Roots` + `RequestId`).
`g.node.reparent.cmd`'s `NewNode` `$ref` bumped to `g.node.gt/005` in place; `created`
stamps forward-bumped where dependencies shifted.

**Why:** the forest is the registry's scaling unit — one payload for the change
broadcast, the chunked snapshot, and the API read-response — so a million assets
never move as one message (see the grid-node-registry standup design + executor). The
≥2-word axiom canonizes "the universe token is a namespace, not a GNode." **Verified:**
(pending) regen + snapshot round-trip gate green.

## 2026-06-30 — Add gw.house0.operational.params/000 (the operational-params artifact) (`41e0a12`)

**What:** new versioned type `gw.house0.operational.params/000` (`literal`, owner gridworks-energy):
`GNodes` (a `List[g.node.gt/004]` — the home identity, **mirroring the hardware layout**) +
`CaptureTuningList` (a `List[capture.tuning/000]`); one axiom `CaptureTuningChannelUniqueness` (ChannelName
unique across the list). Registry entry + `check_axiom_1` template + regen; `metadata.last_updated` →
2026-06-30T22:55:00Z. Added to the runtime-validation allowlist. Suite green (264).

**Why:** hardware-layout-pass-one (OPS-407). The per-channel capture params left the static layout (the
channel-config family strip, `543ff2c`); this type is their **authored home** — the third SCADA artifact
alongside deployment config and the static layout. Pass-one scope is `CaptureTuningList` only (the control
/ optimization sub-types — `cop.curve`, `heating.curve`, mode, criticality — land in a later version when
those fields leave config). It carries the layout's `GNodes` so the two pair unambiguously, and its
`extended_description` spells out the **TerminalAsset-vs-Scada** distinction (the asset itself vs. the GNode
that controls it — a known point of confusion). Next: the `ops_and_sema_to_dc` assembly + the oak boot.

## 2026-06-30 — Drop ConfigList from bare-base components; orphan channel.config (`0507d3a`)

**What:** removed the `ConfigList` field — and its `required` entry, example entry, `channel.config:001`
dependency, and the now-obsolete `ChannelNameUniqueness` / `EmptyConfigList` axiom — from the 9 components
that carried only a bare `channel.config` ConfigList: `gw108.gpio.sensor/002`, `hubitat/000`,
`hubitat.poller/000`, `pico.btu.meter/001`, `pico.flow.module/001`, `pico.tank.module/012`,
`sim.pico.tank.module/001`, `sim.sensor/000`, `web.server/002`. Remaining axioms renumbered
(`pico.tank` / `sim.pico.tank` / `pico.flow`); `extended_description`s preserved (`hubitat`, `web.server`).
All 9 added to the runtime-validation allowlist. Suite green (263). In place — all unpushed/mutable.

**Why:** hardware-layout-pass-one (OPS-407). A bare `{ChannelName}` ConfigList is information-free: the
channel→component binding is carried by `DataChannel.CapturedByNodeName`, and channel-name uniqueness is a
layout-level invariant (`ChannelBindingIntegrity`), subsuming the per-component `ChannelNameUniqueness`
axiom. So components with no per-channel hardware binding carry no ConfigList; only the specialty
`*.channel.config` types do. `channel.config` is now referenced by no live type — **orphaned, not deleted**:
`channel.config/000` is published, so immutability forbids removing it; it stays in the registry,
referenced only by its own frozen historical component versions.

## 2026-06-30 — Strip capture params from the channel-config family (→ capture.tuning) (`543ff2c`)

**What:** removed `CapturePeriodS` / `AsyncCapture` / `AsyncCaptureDelta` / `PollPeriodMs` from the 5
specialty channel-config types **in place** (unpushed → mutable): `ads.channel.config/001`,
`dfr.config/001`, `electric.meter.channel.config/001`, `i2c.thermistor.channel.config/002`,
`relay.actor.config/004` — leaving `ChannelName` + hardware-binding only. `dfr`'s
`CaptureAndPollingConsistency` axiom dropped (now on `capture.tuning`); `relay`'s two capture axioms
dropped and its remaining relay axioms renumbered 1–3. The prev→latest upgrade templates drop the capture
fields; registry summaries + the `electric.meter` dep (`positive.int`) reconciled. 7 component examples
shed the stripped fields from their `ConfigList` items. New
`tests/runtime/test_example_runtime_validation.py` runtime-decodes a growing allowlist of examples (closes
the JSON-only gap). Suite green (254).

**Why:** hardware-layout-pass-one operational-params reshape (OPS-407). Per-channel capture params are
operational, not topology, so they leave the static channel-config family for operational-params
(`capture.tuning`, `c57df6e`); the specialty types keep only per-channel hardware binding. Next: drop
`ConfigList` from the 9 bare-base components and **orphan** `channel.config` (`000` is published → cannot
be deleted, so it stays in the registry, unreferenced).

## 2026-06-29 — Add capture.tuning/000 (per-channel operational capture tuning) (`c57df6e`)

**What:** new versioned type word `capture.tuning/000` (`literal`, owner
gridworks-energy): `ChannelName` + `CapturePeriodS` + `AsyncCapture` +
optional `AsyncCaptureDelta` + optional `PollPeriodMs`; one axiom
`CaptureAndPollingConsistency` (a: if `PollPeriodMs`, `CapturePeriodS`×1000 >
`PollPeriodMs`; b: when sub-10×, must be an integer multiple) — moved here from
`dfr.config`'s axiom 1, reshaped conditional on the now-optional `PollPeriodMs`.
Registry entry + `check_axiom_1` runtime template + regen; `metadata.last_updated`
bumped to 2026-06-29T19:40:00Z. Suite green (241).

**Why:** first word of the hardware-layout-pass-one operational-params reshape
(OPS-407). The per-channel capture params are *operational*, not topology — a
channel's poll/report cadence changes without rewiring — so they leave the static
`channel.config` family and live in operational-params as this per-channel
sub-type. The hardware floor stays on the device type (`MinPollPeriodMs`); the
`PollPeriodMs ≥ MinPollPeriodMs` check is an assembly-time concern
(`ops_and_sema_to_dc`), not an axiom here. Next: strip the capture params from the
specialty `*.channel.config` types and remove the bare `channel.config` base.

## 2026-06-29 — Release g.node.reparent.cmd + g.node.topology.broadcast (draft → released) (`7743882`)

**What:** flipped both words from draft to released — `$id` and registry
`schema_url` `/draft/types/…` → `/types/…`, removed `status: "draft"` — and
regenerated `indexes/` + runtime (released types now get their per-type runtime
classes). No change to the schema contract (fields/axioms/deps unchanged).

**Why:** the gnr snapshot build excludes draft words, so the registry could not
vendor or use them. Releasing (status only; the schema is identical) lets the
snapshot include them. They remain locally mutable until pushed to origin
(immutability tracks the push), so this is reversible until release.

## 2026-06-29 — Add gnr command words: g.node.reparent.cmd + g.node.topology.broadcast (`8a6202b`)

**What:** two new **draft** versioned type words (v000) on `jm/gnr-commands` for
the Grid Node Registry's mutation contract — `g.node.reparent.cmd` (`NewNode:
g.node.gt/004` + `MovedChildGNodeIds: [uuid4.str]`) and
`g.node.topology.broadcast` (`UpdatedNodes: [g.node.gt/004]`). Kept minimal for
now (edge retire/create set deferred). Plus registry entries (draft status,
`gridworks-energy` owner, `created` 2026-06-29T04:50Z, `direct_dependencies.structural`
= `{g.node.gt:004, uuid4.str}` / `{g.node.gt:004}`), `last_updated` bump, and
regenerated `indexes/` + runtime (`validate.py`; drafts get no per-type runtime
class in the main repo — they generate into the consumer snapshot).

**Why:** build step 5 of the grid-node-registry standup (OPS-419) — the two
Sema messages a re-parent mutation rides on (command in, topology broadcast out),
authored extremely-simple first, to be fleshed out with the handler core. The
example round-trip is exercised when these are vendored into the gnr snapshot.
**Verified:** `pytest` green (177 passed) incl. registry validation.

## 2026-06-29 — Ignore per-consumer snapshot build tooling (`6759f9f`)

**What:** `.gitignore` — generalized the existing `seed_request.yaml` ignore to
`*_seed_request.yaml` + `build_*_snapshot.sh`.

**Why:** per-consumer snapshot build tooling (e.g. `build_gnr_snapshot.sh` +
`gnr_seed_request.yaml`, tracked in the consumer repo) leaves stray artifacts in
a sema checkout when run from here; ignoring them keeps the sema tree clean.

## 2026-06-28 — connectivity.edge.gt ids-only; position.point.gt footprint + immutable semantics (`565d9d0`)

**What:** `connectivity.edge.gt` — dropped `FromGNodeAlias` / `ToGNodeAlias`
(and the now-unused `left.right.dot` dependency); edges carry only the immutable
`From/ToGNodeId`. `position.point.gt` — `extended_description` now prescribes
accuracy by intent (a point falls within the footprint of the GNode's building),
declares the point **immutable** (a location change is a TaValidator
re-certification, not an in-place edit), and notes a per-fix R95 accuracy field is
deferred to the TaValidator/deed machinery. Indexes + runtime regenerated;
`pytest` green (241). Both types are draft/unpushed, so edited in place (no bump).

**Why:** the grid-node-registry standup grill ([OPS-419](https://linear.app/gridworks/issue/OPS-419))
converged the registry's data model: edges key on the **immutable** id and derive
alias on read (a pure rename then touches zero edges and the edge-alias-consistency
invariant disappears); and a GNode's location anchors its TaDeed/TaTradingRights, so
it must be immutable with corrections handled as a certified re-visit.

## 2026-06-26 — Add transactive-power axioms to layout words (`0946021`)

**What:** Added the `TransactivePowerChannel` axiom to both layout words — `gw.house0.layout`
(axiom 5) and `gw.nolan.layout` (axiom 1, its first): exactly one DerivedChannel with Strategy
`transactive-power`, whose `InputChannelNames` resolve to existing `PowerW` DataChannels each of
whose about-node carries `NameplatePowerW`. Executable validators ported into the axiom templates
(no `NotImplementedError` stub left), and the house0 embedded example gained a transactive-power
DerivedChannel so it satisfies the axiom. Regen green (241).

**Why:** Once `InPowerMetering` was dropped from `spaceheat.node.gt`, its `⟹ NameplatePowerW`
obligation had nowhere to live — it folds into this layout-level axiom, which also makes the metered
transactive set singular and auditor-legible. Mirrors the gwsproto
`check_transactive_metering_consistency`. ([OPS-427](https://linear.app/gridworks/issue/OPS-427).)

## 2026-06-26 — Channel-config overhaul: drop Unit/Exponent + InPowerMetering (`1920240`)

**What:** Sema half of the channel-config-overhaul ([OPS-427](https://linear.app/gridworks/issue/OPS-427)),
items 2 + 3. New versions dropping the redundant `Unit` + `Exponent` from every
ChannelConfigBase-family config: `channel.config/001`, `ads.channel.config/001`,
`i2c.thermistor.channel.config/002`, `electric.meter.channel.config/001`, `dfr.config/001`, and
`relay.actor.config/004` (the sixth config-family type — a flat sibling that the channel.config
reverse-dep closure missed). New versions dropping `InPowerMetering` + its axiom:
`spaceheat.node.gt/303` (drops `InPowerMeteringRequiresNameplate`, keeps `NameplatePowerW`) and
`data.channel.gt/003` (drops `PowerMeteringConstraint`). Most referrers repointed in place (unpushed,
no version bump): the 15 component `ConfigList` `$ref`s, the 4 relay components, `layout.lite/015`,
`new.command.tree/002`, and `gw.house0.layout/000` (embedded-example rewrite of 83 nodes / 76 channels /
6 configs / 16 relay configs). `gw.nolan.layout/000` left as-is. **`scada.control.capabilities`** is the
exception: it is published-immutable per its owning design (admin-for-nolan / OPS-394), so instead of an
in-place repoint it gets a clean new **`scada.control.capabilities/002`** (RelayNodes/DacNodes →
`spaceheat.node.gt/303`, ControlChannels → `data.channel.gt/003`); `/001` is restored to `/300`+`/001`
and backfilled with the now-required superseded example.
22 referrer `created` stamps moved forward to satisfy the dependency-timestamp ordering rule. Axiom
validators ported to the new versions; upgrade templates added (`*_to_*`, each dropping the retired
keys); runtime regen deterministic; 240 sema tests green. `egauge.register.config` (modbus register
descriptor) and `maker.api.attribute.gt` (the functional Hubitat scaling exponent) deliberately left
out of scope.

**Why:** a channel's unit and scaling are carried by its identity — `TelemetryName` (data channel) or
`OutputUnit` gw1.unit (derived channel) — so the per-config `Unit` (the old `spaceheat.unit` enum) and
`Exponent` are redundant, and a survey confirmed no driver reads them to scale a reading. `InPowerMetering`
was a source-side copy of routing the consuming transactive declaration owns; it goes from
`spaceheat.node.gt` and `data.channel.gt`. Done now while the carrying component versions are still
unpushed, so the configs are clean version bumps and the components are cheap in-place repoints. Item 4
(the first-class transactive audit-declaration word that replaces `InPowerMetering`'s role) is deferred to
a later pass. The gwsproto/scada side (ChannelConfigBase + RelayActorConfig + SpaceheatNodeGt +
DataChannelGt + ScadaControlCapabilities bumps, removing the two `config.Unit` validation readers, and
computing metering routing from `InputChannelNames`) follows in the scada repo. ([OPS-427](https://linear.app/gridworks/issue/OPS-427).)

## 2026-06-23 — house0 layout axiom 3 → ZoneHeatCallChannel (`b716f75`)

**What:** Replaced `gw.house0.layout/000` axiom 3 `ZoneWhitewirePwrChannel` with `ZoneHeatCallChannel`:
each zone SHALL have a `zone{i}-{name}-heat-call` DerivedChannel (Strategy `heat-call`) plus a per-zone
source DataChannel — `whitewire-pwr` (power-sourced) or `opto-input` (opto-sourced). Schema statement
updated; runtime jinja2 `check_axiom_3` template + regen to follow in this cluster.

**Why:** require the semantic signal (heat-call) the control logic needs, not a specific sensor —
parallel to heat-pump-power and the PrimaryFlowSource agreement. The source is a per-zone hardware
choice (power ⇒ eGauge whitewire, opto ⇒ gw108), so whitewire-pwr drops from always-required to
required-only-when-power-sourced. `gw.house0.layout/000` is unpushed → mutable in place. ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-22 — gw108 board example + BusMembership counterexample (`1a1e031`)

**What:** Added the validated gw108 board as the `examples` of `gw1.scada.device.type.gt/000` — the exact
payload the hand-written gwsproto `ScadaDeviceTypeGt` emits, confirmed by `sema validate`. Added a
`BusMembership` (Axiom 1) counterexample fixture + test: a minimal board whose relay references an
`I2cBus` name absent from `BusList`, asserted to be rejected by the runtime codec.

**Why:** closes the Batch 3 (board) leg of the gwsproto→sema conformance sweep — the example pins what a
conformant board looks like, the counterexample pins that the runtime enforces bus membership (accept +
reject, both sides). Indexes regenerated. `pytest` green (232 passed, 1 xpassed). ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-22 — add axiom tests and more examples (`bf41287`)

**What:** Added axiom counterexample fixtures + tests for the i2c bus-op types — one
fixture per axiom, each an otherwise-valid payload with a single field mutated to violate
exactly one axiom, asserted to be rejected by the runtime codec:
`i2c.write.bit` (Axiom 1 `BitValueRange`, Value=2), `i2c.read.reg` (Axiom 1 `NumBytesRange`,
NumBytes=3), `i2c.write.reg` (Axiom 1 `NumBytesRange` NumBytes=3, Axiom 2 `ValueFitsNumBytes`
NumBytes=1/Value=300), `i2c.result` (Axiom 1 `ErrorIffFailure`, Success=false with no Error).
Also added gwsproto-validated `examples` to the four config schemas
(`i2c.relay.config`, `i2c.adc.config`, `i2c.dac.config`, `i2c.thermistor.interface.config`).

**Why:** the counterexamples are the other half of the EDD bar — the example proves the runtime
*accepts* a conformant payload, the fixture proves it *rejects* one that breaks the axiom, so each
schema axiom is pinned from both sides. Mirrors the `check_axiom_n` methods on the hand-written
gwsproto producers (a gwsproto axiom dropped → sema still catches it). `pytest` green (231 passed,
1 xpassed). ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-22 — add i2c examples, registry alphabetized (`15d94e7`)

**What:** Added gwsproto-validated `examples` to the i2c.* type schemas (Batches 1–2 of the
gwsproto→sema conformance sweep: `i2c.bit.address`, `i2c.reg.address`, `i2c.read.bit`/`write.bit`,
`i2c.read.reg`/`write.reg`, `i2c.result`, `i2c.relay.config`, `i2c.adc.config`, `i2c.dac.config`,
`i2c.thermistor.interface.config`) — each example is the exact payload its hand-written gwsproto type
produced, confirmed by decoding it through the sema runtime (`sema validate`). Also alphabetized the
entries within each section (`formats`/`enums`/`types`) of `definitions/registry.yaml` by key — the
i2c.* words now cluster correctly (they had been inserted in the "g" area); a pure byte-for-byte
reorder, indexes regenerated.

**Why:** the examples document the wire form and are exercised by the snapshot round-trip; the registry
alphabetization is hygiene (entries findable by name). `pytest` green (226). ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-22 — sema validate: CLI + API (`40f7643`)

**What:** Added a first-class validation surface. API: `sema.runtime.validate.validate(data)`
→ `ValidationResult{ok, type_name, version, error}` — wraps `default_codec.from_dict` and
returns a structured result instead of raising, so callers can branch; `expected_type=` asserts
the decoded `TypeName`. CLI: a `sema validate [file]` subcommand (file or stdin; exit 0 valid /
2 invalid; `--type` to assert), registered alongside reverse/runtime/snapshot. 6 tests.

**Why:** validating a payload against the Sema vocabulary should be a first-class, shell-usable,
cross-venv operation — decode-through-the-runtime *is* the validation, and Sema is the source of
truth (not a downstream codegen'd copy). This is the per-type tool for the gwsproto→sema
conformance sweep (gwsproto emits JSON → `sema validate`), replacing the indirect gwta-snapshot
proxy. Built on `jm/cli` off `dev` so it merges independently of the in-flight vocab work.

## 2026-06-22 — pin strict-lint test to a committed seed fixture (`1da1c7b`)

**What:** `tests/test_snapshot_strict_lint.py` pointed `prepare_snapshot` at the
repo-root `seed_request.yaml`, which is gitignored (a locally-generated artifact),
so the test raised `FileNotFoundError` on any fresh checkout that lacks it. Copied
the production seed targets into a committed fixture
`tests/fixtures/strict_lint_seed.yaml` and repointed the test at it.

**Why:** The strict-lint guard needs to run for everyone, not just on a machine
that happens to have generated `seed_request.yaml`. The fixture pins the same
targets (notably `scada.params` all-versions, the enums hitting the legacy
GwStrEnum index API, and the typed-map types) so the regression paths the guard
protects stay exercised. Reported by Joe.

## 2026-06-22 — adjust axioms for all the components (`2823a2b`)

**What:** Added the `ChannelNameUniqueness` axiom (axiom 1: "Channel names SHALL be
unique across the ConfigList") to every `*.component.gt` schema + its runtime axiom
template, matching the gwsproto runtime. The 11 axiom-free components got it as their
sole axiom; the 5 with existing axioms had those renumbered up by one
(`ads111x` OpenVoltageByAdsRange→2; `i2c.multichannel` ActorAndRelayIndexUniqueness→2;
`pico.flow` HwUidPattern→2; `pico.tank`/`sim.pico.tank` the three Pico axioms→2,3,4).
`web.server.component.gt` is the exception — it's a software service, not telemetry
hardware, so instead of ChannelNameUniqueness it got an `EmptyConfigList` axiom
(`ConfigList` enforced empty at decode, since the runtime ignores `maxItems`) plus a
"dangler" note in `extended_description`. `electric.meter` already had the axiom. 47
files; runtime regenerated; `pytest` 220 passed.

**Why:** sema is the source of truth for the component axioms, so the schemas must
declare what the gwsproto runtime enforces — Channel-Name uniqueness on every
component's ConfigList. Surfaced that `web.server` is a misuse of the component
concept (no channels) and constrained it honestly. ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-22 — gw108 board descriptor + generic i2c bus vocabulary (`dc6800e`)

**What:** Built out the gw108 board descriptor (`gw1.scada.device.type.gt/000`) and a generic `i2c.*`
hardware vocabulary. New types: `i2c.bit.address`, `i2c.reg.address`, `i2c.bus`, `i2c.relay.config`,
`i2c.adc.config`, `i2c.thermistor.interface.config`, `i2c.dac.config`, `i2c.read.bit`, `i2c.write.bit`,
`i2c.read.reg`, `i2c.write.reg`, `i2c.result`, and `gw.native.gpio.pin`; new enums `i2c.adc.type`,
`i2c.dac.type`, `i2c.operation`. The board descriptor gained `BusList`, `NativeGpioInputs`/`Outputs`,
`I2cRelays`, `CtAdc`, `ThermistorAdcs`, `Dacs`, `TelemetryNameList`, and a `BusMembership` axiom (every
device `I2cBus` ∈ `BusList`). String→int maps became typed arrays; silk-screen names are `pascal.case`,
addresses are bus-relative `non.negative.int`. Bus ops compose the address words and carry the `I2cBus`
actor name; `i2c.result` widens `Value`, correlates by `TriggerId`, and enforces `ErrorIffFailure`;
`i2c.read.reg`/`write.reg` enforce `NumBytes ∈ {1,2}` and value-fits-in-NumBytes. Also added the
`ChannelNameUniqueness` axiom to `electric.meter.component.gt` and folded in in-flight `ads111x`/`dfr`
edits. 52 files; runtime + indexes regenerated; `pytest` 220 passed.

**Why:** Make the board the single source of physical truth (resolved via `BoardComponentId`) and give
the I²C layer a generic, composable vocabulary, so board-resident components stay thin references and
all bus traffic can route through one serializing `I2cBus` actor. `i2c.*` is generic; only the board
descriptor and the Broadcom-pin word are `gw*`. Full design + rationale live in the
hardware-layout-pass-one design ("The Sema I²C vocabulary" section). Words authored/edited in place
(unpushed, mutable). ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-16 — gw.house0.layout: require all collections + Hydronic (`dc7877f`)

**What:** Promote every collection field (`GNodes`, `ShNodes`, `DataChannels`, `DerivedChannels`,
`Components`, `DeviceTypes`) plus the `Hydronic` block from optional to `required` in
`gw.house0.layout/000` (unpushed → mutable in place, no version bump). Drops the v000 "optional-first
bootstrap" allowance, mirroring the sibling `gw.nolan.layout/000` which already requires all nine
fields. Updated the schema description + registry version summary to match, regenerated runtime
(`g_nodes: list[GNodeGt]` … `hydronic: GwHouse0Hydronic`, no more `| None = None`) and rebuilt indexes.

**Why:** A layout is a complete, deployable artifact, never a partial one — the optional-first shape
was scaffolding to keep the round-trip green while the collections were populated, and they now are.
The codegen was faithfully emitting `Optional[List[...]] = None` because the schema's `required` block
still listed only `TypeName` + `Version`; making the fields required is the real fix, not a codegen
patch.

## 2026-06-16 — start adding house0 layout axioms (`899f79b`)

**What:** Added axiom 2 `Cardinality` to `gw.house0.hydronic/000` (unpushed → mutable in place, no
version bump): (a) `1 ≤ TotalStoreTanks ≤ 6`, (b) `1 ≤ |Zones| ≤ 6`. Implemented `check_axiom_2` in
the runtime axiom template (`templates/axioms/gw_house0_hydronic_000.py.jinja2`) and regenerated
runtime + indexes; aligned the `TotalStoreTanks` field description (was "0..6") to the enforced
1..6.

**Why:** first slice of hardware-layout pass-one Task a — porting the scada dc loader's structural
validations (`house_0_layout.py:100–103`, the 1–6 tank/zone guards) into sema axioms so sema is the
source of truth. Bare `minimum`/`maxItems` are forbidden by sema's primitive-constraint rule, so an
axiom is the carrier. Verified: sema suite green (220 passed), and all five House0 fleet layouts
(maple/beech/elm/oak/fir) still round-trip scada→gwta→scada unchanged with the axiom enforced. A
generated counterexample test (proving the axiom *catches* a violation) is owed once the sema-native
layout gen (Task b) lands. ([OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-15 — fixing local names and patching derived channel (`14fdfbc`)

**What:** (1) **Local names** — replaced the snapshot CLI's clobbering local-names writer with a
declarative mechanism. The seed request now carries a `local_names` block (`strip_prefixes` +
per-type `overrides`); `prepare` materializes `local_names.yaml` from it via
`render_local_names_yaml` (with collision detection), instead of a private `_write_local_names_yaml`
that unconditionally overwrote the file. `prepare` also now records the original `seed_request.yaml`
in the snapshot for provenance. README updated to the new flow. (2) **Derived channel** — reconciled
the in-place `/002` edit (see `4adb357`): registry `direct_dependencies` `gw1.quantity:000 → :001`,
fixed the `gw1.qauntity` summary typo, and made the `001 → 002` upgrade-template docstring mirror the
summary; regenerated indexes + runtime.

**Why:** the old `prepare` reimplemented the local-names emitter and dropped the idempotent helper's
preserve-if-exists guard, so every rebuild clobbered hand-edited local names — the gwta de-prefixing
never survived. Declarative rules in the seed request express the intent (drop `gw1.`/`gw.` prefixes;
keep `gw108.*`) without hand-editing and survive regeneration. The derived-channel reconciliation makes
the kept in-place `/002` internally consistent — the full sema suite is green (220 passed).

## 2026-06-15 — patch derived channel (`4adb357`)

**What:** Repointed `derived.channel.gt/002`'s `OutputUnit` `$ref` to `gw1.unit/001` and
`OutputQuantity` to `gw1.quantity/001` (was `/000` for both) — an **in-place edit of `/002`**.
(The registry/index/upgrade-template reconciliation this required landed in `14fdfbc`.)

**Why:** the scada↔gwta layout round-trip (`maple.json → dc → sema → gwta → scada`) was
silently degrading the sieg `hp-keep-seconds-x-10` channel: scada emits `OutputUnit=SecondsX10`
→ `OutputQuantity=Time`, but `gw1.unit/000`/`gw1.quantity/000` (the versions `/002` originally
pinned) lack `SecondsX10`/`Time`, so gwta decoded them to `Unknown`. Pointing the fields at the
v001 enums (which carry the time values) makes the round-trip lossless.

**Why in-place rather than a new `/003`:** `/002` had been pushed to `origin/dev`, which our
push-based immutability rule treats as frozen — but that freeze is considered premature, and the
schema is **not published** anywhere (nothing resolves on `schemas.electricity.works` yet), so
there is no live contract to protect. A clean `/003` would have cascaded version bumps across the
layout types that embed the channel, for no pre-publication benefit. The edit is also temporally
clean: `gw1.unit/001` and `gw1.quantity/001` share `/002`'s exact `created` stamp
(`2026-03-04T19:00:00Z`), so dependency ordering already holds. Decision: **keep `/002`.** One
carry-forward: this branch's `/002` now differs from `origin/dev`'s; reconcile that at merge.

## 2026-06-15 — freeze and replace spaceheat.make.model (`9430e8c`)

**What:** Marked `spaceheat.make.model` frozen in the registry — added `replaced_by:
[gw1.device.type]` and `frozen_at: "2026-06-15T20:05:00Z"`, and noted the supersession in its
description. Advisory metadata only (no validation/lifecycle/closure change); the enum's published
versions are untouched. `metadata.last_updated` bumped; indexes rebuilt.

**Why:** `MakeModel` is being retired across summer 2026 (the `jm/delete-cac-id` work); device
identity moved to the open `DeviceType` (`gw1.device.type`). The `replaced_by`/`frozen_at` markers
make that migration legible to humans + tooling while keeping `spaceheat.make.model` as frozen base
vocabulary. Part of the wiki MakeModel→DeviceType sweep. `pytest` green (220).

## 2026-06-15 — minor adjustment gw.house0.layout (`70c3dab`)

**What:** Brought the `gw.house0.layout/000` example up to the versions/shape its schema
`$ref`s so the gwta snapshot round-trip gate (`mode="strict"`) passes: (1) the Hubitat `Poller`
sub-objects' keys snake_case → PascalCase (they `$ref` `hubitat.poller.gt` / `maker.api.attribute.gt`,
which require PascalCase — the example was simply wrong); (2) `DeviceTypes` rebuilt from 11 legacy
`cac.gt` / `component.attribute.class.gt/002` stand-ins down to the 2 real specialized records the
schema's `oneOf` allows (`ads111x.based.device.type.gt/000` for the TSnap board with real
`AdsI2cAddressList`/`TotalTerminalBlocks`/`TelemetryNameList`, `electric.meter.device.type.gt/000`
for the eGauge); per the model the other 9 device categories carry no specialized record (their
`DeviceType` lives on the component); (3) the 14 `derived.channel.gt` instances upgraded `001 → 002`,
adding the required `OutputQuantity` (`Temperature` for the FahrenheitX100 depth channels, `Energy`
for the WattHours energy channels, per the unit→quantity projection). Also guarded axiom 2
`EssentialNodesExistence` to skip when `ShNodes` is empty — so the optional-first minimal layout
(`TypeName`+`Version` only) the round-trip script sends validates, while real layouts still enforce.

**Why:** the snapshot round-trip gate (and the scada↔gwta `layout_roundtrip.py`) demand a fully
conformant example; the example had been lagging the schema's referenced versions (a known scaffold).
With this, the gwta snapshot builds and the house0 + simple.sim round-trips are green. `pytest` green
(220). (hardware-layout pass-one, [OPS-407](https://linear.app/gridworks/issue/OPS-407).)

## 2026-06-15 — add gw1.hvac.zone and gw.house0.hydronic (`32540ef`)

**What:** Promoted `gw.house0.layout`'s freeform `Hydronic` block (`additionalProperties: true`)
into typed sema vocabulary, and made the measured-vs-derived `primary-flow` topology explicit:
- **`gw1.hvac.zone/000`** (new shared type) — one heating zone (`Name`, `Critical` bool,
  `KwhPerDegF`); replaces the former parallel `ZoneList` / `CriticalZoneList` /
  `ZoneKwhPerDegFList`, so their subset / equal-length invariants are now structural.
- **`gw.house0.primary.flow.source/000`** (new versioned enum) — `Measured` | `DerivedSiegSum`.
- **`gw.house0.hydronic/000`** (new type) — typed hydronic: `Zones` (list of `gw1.hvac.zone`),
  `TotalStoreTanks` (`non.negative.int`), `UseSiegLoop`, `SiegLoopPlumbed` (replacing the bare
  `FlowManifoldVariant`), `PrimaryFlowSource` (`$ref` the enum), `Strategy`; axiom 1
  `SiegLoopControlImpliesPlumbed` (`UseSiegLoop ⟹ SiegLoopPlumbed`).
- **`gw.house0.layout/000`** — `Hydronic` now `$ref`s `gw.house0.hydronic`; the unconditional
  hand-axioms (old 2 `HydronicStructure`, 5 `FlowTopologyDeclaration` shape) became structural;
  axioms renumbered to 1 `GlobalIdUniqueness`, 2 `EssentialNodesExistence`, 3
  `ZoneWhitewirePwrChannel` (now over `Zones`), 4 `PrimaryFlowSourceChannelAgreement`
  (`Measured ⟺ a primary-flow DataChannel`; `DerivedSiegSum ⟺ a primary-flow `sum`
  DerivedChannel`). `TankTempCalibrationMap` dropped from the layout (derived channels are the
  calibration source of truth). Runtime + indexes regenerated. v000 edited in place (unpushed).

**Why:** the measured-vs-derived `primary-flow` choice is a real physical-topology fact (a flow
meter at the primary pump or not) that was implicit in which gen builders ran. Making it explicit —
and typing the hydronic block — follows the sema rule that a known, axiom-constrained shape belongs
in the schema, not in a freeform object + hand-axioms (`spec/authoring/types.md` Inline Objects /
Open Containers). `gw1.hvac.zone` is shared so Nolan can adopt it when its hydronic is promoted
(hardware-layout pass-one, [OPS-407](https://linear.app/gridworks/issue/OPS-407)). `pytest` green (220).

## 2026-06-15 — gw1.tank.temp.calibration + .map → v001 (integer B in FahrenheitX100) (`efeafc0`)

**What:** Bumped `gw1.tank.temp.calibration` and `gw1.tank.temp.calibration.map` to v001, mirroring
`linear.one.dimensional.calibration/001`: `Depth{1,2,3}B` changes `number → integer`, where `B` is
now an offset in the consuming derived channel's OutputUnit (FahrenheitX100) scaling rather than a
°F float. Added the 000→001 upgrade templates (the upgrade is the `round(B × 100)` reinterpretation,
°F → FahrenheitX100; the map lifts its nested Buffer/Tank via their own `.upgrade()`), examples on
the now-superseded v000 schemas, and bumped `metadata.last_updated`.

**Why:** the in-field tank calibration `y = M·x + B` is applied in the FahrenheitX100 output domain
(see `wiki/gridworks-scada/executor/hardware-layout.md` "In-field tank-temp calibration"); making
`B` an integer in that domain removes the float/°F ambiguity that had `B` mis-scaled across the
dev → jm/spruce transition. `pytest` green (220).

## 2026-06-15 — WIP: enforce gw.house0.layout axioms (4 + validator template + beech example) (`3422ca9`)

**What:** WIP toward axiom enforcement on `gw.house0.layout/000`: lifted 4 of the stashed axioms
(GlobalIdUniqueness, HydronicStructure, EssentialNodesExistence, ZoneWhitewirePwrChannel) into
`x-gridworks.axioms`, authored the validator template
(`templates/axioms/gw_house0_layout_000.py.jinja2`), and embedded a real bijection-generated **beech
example** (~3.6k lines) so the snapshot round-trip can validate the axioms.

**Why:** subset-first proof of the sema→gwta→scada axiom-enforcement loop. **Caveat — incomplete:**
this is the active axiom-loop WIP; the snapshot build is currently **blocked** by this embedded
example until the bijection adapter serializes the poller with `by_alias` (the on-disk fixtures are
already PascalCase). Resume here for the axiom loop.

## 2026-06-15 — Stash gw.house0.layout axioms; gitignore gwta snapshot tooling (`273815e`)

**What:** Added `definitions/types/gw.house0.layout/stash_axioms.md` — the gw.house0.layout axiom
catalog (22 axioms), ported from the live `gwsproto/data_classes/house_0_layout.py` +
`hardware_layout.py` validations (GNode set, id uniqueness, device-type membership, hydronic
structure, essential + required topology nodes, tank-temp-calibration, system-model energy channels,
sieg manifold, base-layer integrity) plus zone axioms (MVP per-zone whitewire-pwr channel; a
connect-everything zone structure adapted from the nolan stash, using gwsproto/names house0 naming).
Kept as a stash (markdown, deferred enforcement) like gw.nolan.layout. Also gitignored the local-only
`gwta_seed_request.yaml` + `build_gwta_snapshot.sh`.

**Why:** the goal for gw.house0.layout is to carry the data-class validations as sema axioms; this
records the full catalog ahead of wiring enforcement (which needs a real bijection-generated example).

## 2026-06-15 — Add gw.house0.layout + gw1.simple.sim.layout; lay out House0 shape (`470d6db`)

**What:** Created two new layout vocabulary types — `gw.house0.layout` and `gw1.simple.sim.layout`
(`gw.nolan.layout` already existed), with registry entries + `direct_dependencies`. Both began as
minimal `TypeName`+`Version` stubs; then `gw.house0.layout/000` was laid out with the full property
set mirroring `gw.nolan.layout` (new DeviceType model): GNodes, ShNodes, DataChannels,
DerivedChannels, a `Components` oneOf for the House0 set (eGauge `electric.meter`, `ads111x.based`
TSnap, Krida `i2c.multichannel.dt.relay`, `dfr`, `pico.flow.module`, `pico.tank.module` +
`sim.pico.tank.module`, `hubitat.component` + `hubitat.poller.component`, `web.server`), a
`DeviceTypes` oneOf, and a freeform `Hydronic` block — optional-first (only TypeName+Version
required). Indexes + runtime regenerated; `metadata.last_updated` bumped. (The snapshot tooling
`gwta_seed_request.yaml` + `build_gwta_snapshot.sh` — prepare → remap the three layout local names
to `House0Layout`/`SimpleSimLayout`/`NolanLayout` → build → copy to gwta — is kept as local,
untracked tooling in the sema repo, deliberately out of this commit.)

**Why:** Sema is the source of truth for the three mutating layout types; this lays the House0 shape
down so it can be built up bit by bit and round-tripped against scada. `pytest` green (218).

## 2026-06-15 — Add mac.address format; ads OpenVoltageByAdsRange axiom (`abbc250`)

**What:** Added a `mac.address` format (six lowercase hex octet pairs, colon-separated;
`^([0-9a-f]{2}:){5}[0-9a-f]{2}$`) + its runtime validator template, and pointed
`hubitat.gt`'s `MacAddress` at it (`type: string` → `$ref formats/mac.address`, edited in place
— pushed to git but not web-published, so still mutable this session). Added an
`OpenVoltageByAdsRange` axiom to `ads111x.based.component.gt` (each element in [4.5, 5.5]) and
implemented its template. Bumped the `created` of `hubitat.gt` + `hubitat.component.gt` (dep
ordering) and `metadata.last_updated`; added `mac.address` to the property-format test map.
Regenerated; `218 passed`.

**Why:** closes the two "sema looser than gwsproto" divergences from hardware-layout-pass-one —
MacAddress now carries the lowercase-hex constraint (was a plain string), and the OpenVoltageByAds
"near 5V" range is a sema **axiom** (rather than a gwsproto-only Near5 validator or a speculative
format). gwsproto mirrors both (it already used a strict MacAddress type; the Near5 field-validator
became `check_axiom_1`). Snapshot not rebuilt — gwta will be re-snapshotted as a batch.

## 2026-06-15 — Un-draft device-type records + gw.nolan.layout; stash nolan axioms (`7d4f634`)

**What:** Un-drafted the three specialized device-type records (`ads111x.based.device.type.gt`,
`electric.meter.device.type.gt`, `gw1.scada.device.type.gt` — they were never meant to be
drafts) and `gw.nolan.layout/000`. Moved the layout's ~40 axioms into
`gw.nolan.layout/stash_axioms.md` (a markdown file the yaml-globbing tooling/tests skip) and
stripped them from `000.yaml`, so the type generates a runtime **without** axiom validators.
Dropped the `gw108.gpio.relay.component.gt` placeholder from the layout's Components oneOf (the
real relay is `gw108.vdc.relay`, already present), rewrote `direct_dependencies` to the actual
schema $refs (no axiom-only / transitive deps), and bumped `created`. Regenerated; `216 passed`.
`gw.nolan.layout` now has a sema runtime class.

**Why:** the hardware-layout-pass-one branch is building the full layout types now (axioms
implemented later — `gw1.simple.sim.layout` + `gw.house0.layout` to follow the same pattern).
Immutability is push-to-origin this session, so these unpushed un-drafts are still mutable.
`gw1.scada.device.type.gt` stays a partial stub by design (built out as we go). Next: add the
layouts to the gwta snapshot + gwsproto.

## 2026-06-14 — Guard test: every superseded upgrade is defined (no stubs) (`b38e628`)

**What:** Added `tests/runtime/test_superseded_upgrades_defined.py` — for every superseded
published type version that carries an example, decoding it with `auto_upgrade` must reach the
latest version or deliberately raise `UpgradeRequiresContext`; a `NotImplementedError` fails
the test. 44 cases (21 real upgrades, 23 context-dependent refusals). Full suite `216 passed`.

**Why:** an audit prompted by the hardware-layout version bumps found **no** dangling/stub
upgrades — every transition has a defined `upgrade()` (real, or an explicit
`upgrade_requires_context` for cac→DeviceType / FlowMeterType / layout aggregates that need the
source layout). But the scaffold tool seeds new upgrade templates as `raise NotImplementedError`
stubs and nothing caught a left-behind one. This guard closes that gap — the same way examples
and axioms are now enforced. Companion to the gwsproto version-alignment work ([OPS-407](https://linear.app/gridworks/issue/OPS-407)).

## 2026-06-14 — Fix 2 example values to round-trip through gwsproto (`698b1b3`)

**What:** `hubitat.gt` + `hubitat.component.gt` example `MacAddress` `"example"` →
`"34:e1:d1:82:22:22"`; `ads111x.based.component.gt` example `OpenVoltageByAds` `[0.0]` →
`[4.95]`. Non-normative (example-only); no version bump. Regenerated runtime; `172 passed`.

**Why:** sema is looser than gwsproto on these two fields (plain string vs gwsproto
`MacAddress`; bare number vs gwsproto `Near5`), so the auto-generated minimal examples were
sema-valid but gwsproto-invalid. Realistic values let the snapshot's own samples round-trip
through gwsproto unchanged (27/27, no patching). Open question recorded in the
hardware-layout-pass-one design: whether sema should add `mac.address` / `near5` constraints to
close the looseness (that would be a version bump, and gwsproto would follow).

## 2026-06-14 — Implement 6 stubbed axiom validators + add examples to 25 schemas (`a8a7f25`)

**What:** Implemented six axiom-validator templates that were `NotImplementedError`
stubs: `dfr.config`/`ads.channel.config` `CaptureAndPollingConsistency`;
`pico.flow.module.component.gt` `HwUidPattern`; `pico.tank.module.component.gt` +
`sim.pico.tank.module.component.gt` `PicoHardwareIdentityXor` /
`PicoKOhmsConsistency` / `SensorOrderPermutation`;
`i2c.multichannel.dt.relay.component.gt` `ActorAndRelayIndexUniqueness`. Added a
minimal, axiom-satisfying `examples:` entry to 25 schemas (the terminal-asset
snapshot closure) that lacked one. Regenerated runtime + indexes; `172 passed`.

**Why:** the gwta terminal-asset snapshot's round-trip gate could only exercise 2
of 27 types — the rest lacked examples, and 6 also decoded through stub axiom
validators that raise. With the validators implemented (the axiom *statements*
were already published; this only fills in the generator, not a contract change —
permitted as a runtime-consistency fix) and examples added (non-normative,
permitted on published versions), a rebuilt snapshot now reports
"Round-trip OK: 27 sample(s)". `layout.lite/015`'s axiom remains a stub (not in
the terminal-asset closure; its layout-wide invariant is a larger, separate
implementation). The axiom logic is new — flag for JM review against the stated
semantics.

## 2026-06-14 — Add the Hubitat component pair (sema gap-fill complete) (`b7d2cae`)

**What:** Authored the last five beech/house0 component words sema lacked, bottom-up and flat:
`maker.api.attribute.gt/000` (one MakerAPI device attribute → SCADA channel; all `snake_case`
fields re-cased to CamelCase, refs `spaceheat.telemetry.name:007` + `spaceheat.unit:001`);
`hubitat.gt/000` (hub connection settings) and `hubitat.poller.gt/000` (poller settings, a
`ConfigList`-style array of `maker.api.attribute.gt`); and the two flat component shells
`hubitat.component.gt/000` (`Hubitat` → `hubitat.gt`) and `hubitat.poller.component.gt/000`
(`Poller` → `hubitat.poller.gt`), both carrying `DeviceType` (open `pascal.case`) and a
`channel.config` `ConfigList`, mirroring the dfr/ads shells. `MacAddress` modeled as a plain
string (already normalized lowercase-colon at the SCADA boundary; a `mac.address` format was
deliberately NOT added — speculative vocabulary on legacy-only words). Registry + indexes +
runtime regenerated; `172 passed`; the three top-level types decode + re-encode against real
new-shape instances (sema decoder cross-check).

**Why:** closes the component gap-fill — every `*.component.gt` a beech/house0 layout names now
exists in sema. The MakerAPI URL/REST helpers are computed in app code, not serialized, so they
are excluded from the contract and called out in each word's `extended_description` (this
vocabulary serves the five legacy House0 homes with no forward expansion). Shape follows the
migrated sema patterns; the old scada types were a field reference only.

## 2026-06-14 — Begin adding remaining components needed for house0 (`64bce72`)

**What:** Filled four `*.component.gt` types (+ sub-types) that a beech/house0 layout uses but
sema lacked: new `dfr.config/000` → `dfr.component.gt/000`; `ads.channel.config/000` (with
`ThermistorDeviceType` — an open `pascal.case` `gw1.device.type` value, replacing the old
`ThermistorMakeModel` enum field) → `ads111x.based.component.gt/000`; and a new versioned enum
`thermistor.data.method/000` (`SimpleBeta` / `BetaWithExponentialAveraging`). All born flat and
migrated (carry `DeviceType`, no cac). Registry + indexes + runtime regenerated; `172 passed`.

**Why:** Phase 1 added some device-type *records* to sema but missed these *components* and their
channel configs — so a real production (beech) layout could not be fully expressed in the sema
vocabulary. Shape follows the migrated sema patterns; the old scada types are a field reference
only (possibly stale). `near5` deliberately not added as a format (`OpenVoltageByAds` is a bare
number array). Remaining: the Hubitat component pair (needs `snake_case → CamelCase` re-casing).

## 2026-06-14 — Adjusting pico btu and flow meters v 001 (`abc369f`)

**What:** `pico.flow.module.component.gt/001` and `pico.btu.meter.component.gt/001` (both
draft/unpushed — revised in place, no new version): `FlowMeterType` moved from
`$ref spaceheat.make.model` to `$ref formats/pascal.case` (an open `gw1.device.type`
string). Dropped the `spaceheat.make.model` dependency from both `001`
`direct_dependencies`; added an `extended_description` to each; recorded the FlowMeterType
delta in the `000→001` upgrade docstring + the registry summary (kept mirrored);
regenerated indexes + runtime.

**Why:** retiring `make_model` across the hardware-layout vocabulary — device identity is
the readable `gw1.device.type` `DeviceType`. Keeping `FlowMeterType` an open `pascal.case`
string (not an enum `$ref`) keeps the component type version-stable as device types grow;
the enum membership is articulated by the hardware layout that composes the type. Mutated
in place (version `001` preserved) so the aggregate layout words (`gw.nolan.layout`,
`layout.lite`) that compose these types do not rebind.

## 2026-06-14 — Aggregate rebind: gw.nolan.layout DeviceTypeMembership axiom + new layout.lite/015 (cac-free) (`0cd2175`)

**What:** Two aggregate hardware-layout types reconciled to the cac-free `DeviceType`
vocabulary. (1) `gw.nolan.layout/000` (draft): `Components` oneOf rebound to the new
`DeviceType` component versions; `DeviceTypes` swapped from CAC refs
(`component.attribute.class.gt`, `electric.meter.cac.gt`) to the specialized records
(`electric.meter` / `ads111x.based` / `gw1.scada` `.device.type.gt`); the old
`DeviceTypeReferenceIntegrity` axiom reworked into **`DeviceTypeMembership`** (every
Component's `DeviceType` ∈ `gw1.device.type`, and any category needing a specialized record
has a matching `<family>.device.type.gt` in `DeviceTypes`); stale
`DeviceType.ComponentAttributeClassId` dropped from `GlobalIdUniqueness`; `gw1.device.type:000`
added as an axiom dep. (2) **New `layout.lite/015`** — `/014` rebound to the cac-free embedded
component versions (`pico.tank.module` 011→012, `sim.pico.tank.module` 000→001,
`pico.flow.module` 000→001, `i2c.multichannel.dt.relay` 004→005). The `014→015` upgrade is
`UpgradeRequiresContext` (the embedded components migrate cac_id→DeviceType, which needs the
source layout); `/014` gained a compact example (now superseded); the real beech/spruce
upgrade-to-latest tests now assert the context-dependent refusal.

**Why:** [OPS-407](https://linear.app/gridworks/issue/OPS-407), hardware-layout pass one (1.5 tail). The authoritative hardware layout now
expresses the device-type model (components key into specialized records by `DeviceType`,
membership a layout invariant). `layout.lite` needed a NEW version rather than an in-place
rebind: it has a live upgrade chain over real field projections, and the scada emits a
`layout.lite` on boot — `/015` keeps that emission coherent with the migrated components while
old projections (with cac components) refuse to auto-upgrade without context.

## 2026-06-13 — Drop cac_id from all emitted component types → gw1.device.type DeviceType; add draft `<family>.device.type.gt` records (`2d55705`)

**What:** Every emitted component type drops `ComponentAttributeClassId` (the cac UUID)
and gains `DeviceType` (an open `pascal.case` string, a `gw1.device.type` value) as a new
version — `electric.meter` (→002), `gw108.gpio.sensor/relay/vdc.relay` (→002),
`i2c.multichannel.dt.relay` (→005), `i2c.thermistor.reader` (→002), `pico.btu.meter`
(→001), `pico.flow.module` (→001), `pico.tank.module` (→012), `web.server` (→002),
`sim.pico.tank.module` (→001, `SimulatesVersion` 011→012). The two never-emitted sim
types (`sim.sensor`, `sim.relay`) are mutated in place at `/000`. Each new version's
upgrade is `UpgradeRequiresContext` (DeviceType lives on the referenced cac, not the
component); each now-superseded version carries a field-sourced `examples:` block.
Added three **draft** specialized records — `electric.meter.device.type.gt`,
`ads111x.based.device.type.gt`, `gw1.scada.device.type.gt` (minimal stub) — keyed by
`DeviceType`. Froze `component.attribute.class.gt` (`replaced_by: gw1.device.type`) and
`electric.meter.cac.gt` (`replaced_by: electric.meter.device.type.gt`). Also fixed the
generated `new_command_tree` upgrade's mypy typing at its template source.

**Why:** [OPS-407](https://linear.app/gridworks/issue/OPS-407), hardware-layout pass one. Replaces UUID `cac_id` device identity with a
readable `DeviceType`; a plain device is now fully described by its `DeviceType` value +
its own component fields. A CAC that carries real category-level data does not vanish — it
becomes a per-family `<family>.device.type.gt` joined by the shared `DeviceType`.
Immutability is gated on real-world emission in gridworks-scada (spruce/field layouts), so
every emitted type earns a new version; only the never-emitted sim types mutate in place.

## 2026-06-13 — gw1.device.type: drop UnknownDeviceType + GridworksSimMultiTemp, add AbstractWebServer (`d4a3e26`)

**What:** `gw1.device.type/000` now 20 values. Dropped `UnknownDeviceType` (no
"unknown" device type — the scada loudly refuses unknown hardware instead) and
`GridworksSimMultiTemp` (superseded by `GridworksSimSensor`, which is fully configured
from its Component `ConfigList`). Added `AbstractWebServer` — a generic web-server
*service* component (not hardware), replacing the old `UNKNOWNMAKE` web-server hack.
`default` is now `EgaugePowerMeter` — **vestigial**: `DeviceType` is required on every
component, so the enum default is never exercised.

**Why:** [OPS-407](https://linear.app/gridworks/issue/OPS-407). Removing the "unknown" sentinel forces every component to name a real
device type; `AbstractWebServer` keeps the model uniform (every component carries a
`DeviceType`) while honestly marking the web server as a generic service, not a make/model.

## 2026-06-13 — Trim gw1.device.type to referenced device types (47 → 21) (`3c88996`)

**What:** Pruned `gw1.device.type/000` from 47 to 21 values, dropping device types whose
old `MakeModel` had no live reference in `gridworks-scada` (only the CACS tables / enum
def / comments). Kept the device types actually used in `layout_gen` / drivers / real
layouts / tests (incl. both thermistors and `UnknownDeviceType` at that point).

**Why:** [OPS-407](https://linear.app/gridworks/issue/OPS-407) — the enum should carry the device types we actually use, not the full
legacy `spaceheat.make.model` set. Removals verified by searching scada+tlayouts per
make.

## 2026-06-13 — Add gw1.device.type enum (device category replacing make/model-as-CAC) (`a8e0401`)

**What:** New `gw1.device.type/000` enum — 47 PascalCase device-category values (46
device types + an `UnknownDeviceType` sentinel/default), migrated from
`spaceheat.make.model` (each value's description notes its old MakeModel). Registry
`metadata.last_updated` bumped to cover the new `created` date.

**Why:** [OPS-407](https://linear.app/gridworks/issue/OPS-407) (hardware-layout-pass-one) replaces UUID `cac_id` device identity with a
`gw1.device.type` key: a device *category* (PascalCase, the `pascal.case` format), NOT a
make+model — several eGauge models map to one `EgaugePowerMeter`. Components will carry
`DeviceType` as an open `pascal.case` string (version-stable); the hardware layout
enforces membership in this enum. `spaceheat.make.model` is frozen at `/008`. (The
UUID-valued enum + projection was abandoned — sema string-enum values must be Python
identifiers.)

## 2026-06-13 — adjust sema spec rules for enums (`0283544`)

**What:** Added a "String Enum Value Constraints — values are Python identifiers"
section to `spec/authoring/enums.md`.

**Why:** Document the hard constraint the runtime generator already enforces —
`GwStrEnum` sets a string enum's wire value *equal to* its Python member name (via
`auto()` + `_generate_next_value_`), so every value must be a valid Python identifier;
`regenerate_runtime.py` rejects anything else. Surfaced the hard way when a UUID-valued
`gw1.device.type.id` enum + projection (for the device-type bijection) failed to
generate. The note also records the projection corollary (source and target enums must
both have identifier values) and the PascalCase value convention. Lineage: [OPS-407](https://linear.app/gridworks/issue/OPS-407)
(hardware-layout-pass-one), which dropped UUID device ids for a `gw1.device.type` enum.

## 2026-06-13 — Add strict-lint regression test for the generated runtime (`189ec23`)

**What:** New `tests/test_snapshot_strict_lint.py` — prepares the full
`seed_request.yaml` and runs `build_snapshot_runtime("gjk", strict_lint=True)`,
which raises `LintGateError` on any ruff/mypy violation in the generated tree.

**Why:** the existing snapshot-build tests run with the default `strict_lint=False`,
which only *prints* lint violations, so the generator could emit ruff/mypy-dirty
runtime and the suite stayed green — exactly how the gjk-snapshot failures reached a
human (Joe) instead of CI. Verified the guard bites: reverting the three generator
fixes (enum index API, scada.params upgrade typing, typed-map `Any`) makes this test
fail with 7 errors; with them in place it passes. Pairs the three preceding commits
with the test that would have caught them.

## 2026-06-13 — Stop emitting unused `Any` import for typed-map types (`d4b4892`)

**What:** Removed a spurious `ctx.needs_any = True` from the type generator
(`runtime_generation/types.py`) on the typed-`additionalProperties` branch, which
renders `dict[str, <resolved-type>]` (e.g. `dict[str, Gw1TankTempCalibration]`) and
never uses `Any`. Regenerated `runtime/types/gw1_tank_temp_calibration_map.py`.

**Why:** the generator imported `typing.Any` but left it unused for map types, a
ruff `F401`. When the value annotation genuinely needs `Any`, the recursive
`_annotation_for_schema` call sets the flag itself, so the explicit flag was
redundant. Clears the last generator lint violation under the snapshot gate.

## 2026-06-13 — Drop unused `GwStrEnum` index API (`to_index`/`from_index`) (`bf4914c`)

**What:** Removed `to_index`, `from_index`, `_init_index_maps`, and the
`_index_to_value`/`_value_to_index` maps from the generated `GwStrEnum` base
(`runtime_generation/enums.py` literal); regenerated `runtime/enums/gw_str_enum.py`.
Also widened `_missing_(value)` to `object` to match `Enum`.

**Why:** legacy carry-over from gwproto's positional index / symbol wire-encoding —
not part of the Sema enum contract (enums are closed value sets; `spec/authoring/enums.md`
has no index concept) and with zero callers across sema, scada, base, journalkeeper.
Cleared five mypy errors (dynamically-set attrs mypy can't see + the `_missing_` LSP
override). Removes the notion of assigning indices to enum values.

## 2026-06-13 — Type `scada.params` nested-upgrade loop vars as `SemaType` (`863f171`)

**What:** Annotated the `new_params`/`old_params` loop variables in the
`scada.params` 004→005 upgrade template (`upgrades/scada_params_004_to_005.py.jinja2`)
as `SemaType`; regenerated `runtime/types/old_versions/scada_params_004.py`.

**Why:** `scada.params:004` carries `NewParams`/`OldParams` as a `oneOf` of
`ha1.params` 004|005, lifted to 006 via a multi-step `while … .upgrade()` loop (the
only upgrade body that loops). mypy narrowed the loop var to the field union on first
assignment, then rejected the broader `.upgrade()` result. Annotating to the base
`SemaType` (which carries `.version` and `.upgrade()`) lets the polymorphic loop
typecheck. Loop preserved; runtime behavior unchanged — round-trip was always green.
Surfaced only by the snapshot mypy gate.

---

## 2026-06-13 — Draft `MakeModelCacIdConsistency` axiom on `gw.nolan.layout` (`ee9d267`)

**What:** Added a draft (documentation-only) axiom `MakeModelCacIdConsistency` to the
draft `gw.nolan.layout/000`: a DeviceType with a known MakeModel must use that
MakeModel's canonical `ComponentAttributeClassId`; `UnknownMake__UnknownModel` may use
any UUID. No deps added (prose statement); the layout is draft so it generates no
runtime.

**Why:** the in-canon home for the MakeModel↔CAC-id bijection — resolved design:
enforce on the **layout** (self-validating; device-type + components stay
version-stable), not the device-type. Enforcement stays scada-side
(`CACS_BY_MAKE_MODEL`) until the `gw1.cac.id` enum + `gw1.make.model.cac.id`
projection land and the layout publishes. Resolution in
`executor/hardware-layout.md`.

## 2026-06-13 — Reconcile `gw.nolan.layout` draft to the new vocabulary (`38e5129`)

**What:** Updated the (still-draft) `gw.nolan.layout/000` refs to the shared layout
words: `data.channel.gt` 001→002; `i2c.multichannel.dt.relay.component.gt` 003→004;
`pico.tank.module.component.gt` 000→011; the Components `oneOf` now carries the real
nolan set (`gw108.vdc.relay`, `i2c.thermistor.reader`, `sim.pico.tank.module`, plus
the `gw108.gpio.relay` draft); dropped `gw1.scada.device.type.gt` from DeviceTypes;
relay axiom pins `relay.actor.config` 002→003; `heatcall.interpretation` →
`gw1.heat.call.interpretation`. Bumped `created` so it is ≥ its new deps.

**Why:** close the loop on the layout-vocabulary sweep — the draft now references
words that exist. **Kept draft** (publishing/de-drafting deferred; nothing emits a
`gw.nolan.layout` yet).

## 2026-06-13 — Phase-A sim enablers: `make.model/008` + `sim.relay.component.gt/000` (`af2bf49`)

**What:** New enum version `spaceheat.make.model/008` adds `GRIDWORKS__SIM_SENSOR`
+ `GRIDWORKS__SIM_RELAY_BANK` (additive). New non-draft `sim.relay.component.gt/000`
— the flat sim-marker relay component the scada-side `SimRelayActor`'s relay node
uses (`ConfigList` of `relay.actor.config/003`), parallel to
`sim.sensor.component.gt`.

**Why:** Phase-A sema enablers (build-plant "Sema changes needed for Phase A").
Two makemodels because sensor vs relay are distinct device classes (`layout_gen`
dispatch + the `CACS_BY_MAKE_MODEL` bijection key on MakeModel). **Still needed for
sim CACs:** `component.attribute.class.gt/002` (refs `make.model/008`) so a CAC
carrying the sim makemodels decodes — deferred (task #6), along with the complex
`gw1.scada.device.type.gt` (name kept; nested config needs ~5 promoted sub-types).
`pytest` green; no sim-layout fixture yet.

## 2026-06-12 — Add nolan-layout shared vocabulary to sema (flat, non-draft) (`6f73174`)

**What:** Swept most of the shared layout-manipulation vocabulary into sema as
**flat** types — every field spelled out, no base-class inheritance (the gwsproto
`ComponentGt` / `ComponentAttributeClassGt` / `ChannelConfigBase` inheritance is a
flaw, not mirrored; `ConfigList`s compose real config types by `$ref`). New
non-draft words: CACs `component.attribute.class.gt/001` + `electric.meter.cac.gt/001`;
configs `egauge.register.config/000` + `electric.meter.channel.config/000`;
components `electric.meter.component.gt/001`, `gw108.gpio.sensor.component.gt/001`,
`gw108.vdc.relay.component.gt/001`, `web.server.component.gt/001` (inline
`WebServer`), `pico.btu.meter.component.gt/000`, `sim.sensor.component.gt/000` (the
`sim.*`-named simulated-sensor component a SimSensorActor uses); enum
`gpio.sense.mode/000`. `i2c.thermistor.channel.config` and
`i2c.thermistor.reader.component.gt` were **restarted at `001`** — the never-emitted
sema `000`s were dropped (the field only ever emits `001`). `gw108.gpio.relay.component.gt/001`
added as a **draft** placeholder (no gwsproto class). All new types are
**structural-only** (gwsproto axioms deferred).

**Why:** so the plant (`gridworks-terminalasset`) can read and process the *same*
`hardware-layout.json` the scada runs from — the layout's composing types must live
in sema. En route to spruce-unlimbo; reused for sim components.

**Verified (EDD, cross-carrier):** real scada-format instances decode clean through
the sema runtime — `component.attribute.class.gt`,
`electric.meter.{cac,channel.config,component}`, `egauge.register.config`,
`web.server.component.gt` (house0/oak); `gw108.{gpio.sensor,vdc.relay}` +
`i2c.thermistor.{channel.config,reader}` (nolan); `pico.btu.meter.component.gt`
(tlayouts/beech). `component.attribute.class.gt` also confirmed via a **live gwsproto
emit → sema decode**. `sim.sensor.component.gt` has no fixture yet (sema
generated-sample round-trip only). Harness:
`sim-time-experiment/layout_roundtrip_check.py`.

**REVIEW (Jessica):** (1) CACs are structural-only — the `MakeModel↔CAC-id` mapping
is GridWorks deployment policy, not a sema cross-system contract, so the axiom was
dropped. (2) gwsproto emits `null` for absent optionals (sema tolerates it; a design
to stop emitting None is queued). (3) `gw.nolan.layout` draft ref-reconciliation is
still pending. (4) `gw1.scada.device.type.gt` intentionally dropped (CAC→device-type
transition not happening yet).

## 2026-06-12 — Finish the ActorClass cascade + fix an immutability slip (`cc3fac8`)

**What:** New versions `layout.lite/014` and `new.command.tree/002` re-point ShNodes
to `spaceheat.node.gt/302` — `new.command.tree/002` **drops the multi-version
`oneOf`** for a single clean `/302` (upgrade lifts old nodes). **Reverted** the
in-place edit to non-draft `scada.control.capabilities/001` (immutability
violation); its `/302` bump is deferred to the planned admin-for-nolan v002. Added
an `extended_description` "back-dated-traffic anti-pattern" note to 6 old `oneOf`
schemas (`new.command.tree/000`, `layout.lite/009/010/011`, `scada.params/004`,
`report/002`).

**Why:** complete the actor-class ripple through the published embedders while
respecting immutability (non-draft schema = no functional change → new version).
The old `oneOf` unions are flagged as a sema-bring-up lenience, not propagated.

## 2026-06-12 — `spaceheat.node.gt/302` + ActorClass cascade (`2b9e099`)

**What:** New `spaceheat.node.gt/302` re-points `ActorClass` to `gw1.actor.class/012`
(picks up `SimSensorActor`/`SimRelayActor`); trivial 301→302 upgrade, axiom
implementations ported, hand-written tests bumped + a v302 fixture. The two
embedders re-pointed **in place** (unpublished/draft): `scada.control.capabilities/001`
and `gw.nolan.layout/000` → `/302` (their `created` bumped to 2026-06-12 to satisfy
causal-timestamp ordering).

**Why:** the ActorClass cascade — adding the two sim actor classes forces a
`spaceheat.node.gt` bump and everything embedding it. `data.channel.gt` /
`derived.channel.gt` reference nodes by *name*, so they don't ripple. Remaining
embedders `layout.lite` + `new.command.tree` (both published) are separate version
bumps, still pending.

## 2026-06-12 — Add `gw1.actor.class/012` — `SimSensorActor` + `SimRelayActor` (`a7aa496`)

**What:** New enum version `gw1.actor.class/012` appends `SimSensorActor` and
`SimRelayActor` (`011` preserved under `old_versions/`); registry + indexes +
runtime regenerated. (The commit title reads "v011"; the diff adds `012`.)

**Why:** The two scada-side actors of the simulated test environment need
actor-class identities — `SimSensorActor` reads `sim.plant.flux` →
`synced.readings`, `SimRelayActor` sends `sim.plant.actuation`. First step of the
`ActorClass` cascade; the `spaceheat.node.gt/302` bump that picks up `012` follows.

## 2026-06-12 — Mint `sim.plant.actuation/000` + `change.relay.pin/000` enum (`81005bc`)

**What:** New type `sim.plant.actuation/000` — the actuation *event* a SimRelayActor
sends to the plant: `RelayName` + `Action` (Energize/DeEnergize via the new
`change.relay.pin` enum) + `ActuationTimeUnixMs` (sim time) + `ActualTimeUtc`
(human-readable). New string enum `change.relay.pin` (DeEnergize/Energize),
mirroring gwsproto's `ChangeRelayPin`. Regenerated indexes + runtime.

**Why:** The inverse boundary of `sim.plant.flux`: a simulated relay sends its
energize/de-energize event — the i2c multiplexer's atomic pin action, *not* the
closed/open interpretation (which depends on wiring) — into the plant, which
resolves the physical effect from the layout. Modeled as an event, not a state,
because actuation is an event. `change.relay.pin` was minted because sema had only
`change.relay.state` (CloseRelay/OpenRelay = the wiring-dependent closed/open
framing) and `relay.energization.state` (a state).

## 2026-06-12 — Mint `sim.plant.flux/000`, the simulated plant's source emission (`386ea55`)

**What:** New versioned type `sim.plant.flux/000` (+ registry entry, regenerated
indexes/runtime, filled `ListLengthConsistency` axiom template). Fields:
`ChannelNameList` + `ValueList` (index-aligned), `ScadaReadTimeUnixMs` (sim time,
`utc.milliseconds`), `ActualTimeUtc` (wall-clock, human-readable
`utc.iso8601.millis`). No `Simulates*` identity fields. Bumped
`metadata.last_updated` to 2026-06-12.

**Why:** The simulated terminal asset (gwta) emits its physical state as
`sim.plant.flux`; the scada-side sim sensor reads and *interprets* it into
`synced.readings` (and electrical/other derived signals later). It is the
plant-emits/sensor-reads boundary word of the SCADA simulated test environment
([OPS-40](https://linear.app/gridworks/issue/OPS-40)). Two timestamps because under sped-up coordinator time the sim clock
outruns the wall clock — `ActualTimeUtc` is human-readable provenance for CSVs,
not consumed downstream. `Simulates*` was dropped deliberately: the plant's raw
emission must not presume its destination.

## 2026-06-10 — Runtime ruff-clean at source: generator formats, drift guards compare formatted (`cdeba05`)

**What:** `generate_runtime_from_dag` now runs `ruff format` (`format_in_place`)
as its final pass, so the committed `src/sema/runtime` is ruff-clean. The four
`test_runtime_generation_*` drift guards format the generated output before
comparing (so canonical = formatted on both sides). Regenerated the runtime —
45 files reformatted once — and updated `regenerate_runtime.sh`'s header to
state the new canonical (ruff-formatted) and that its `ruff format --check` now
passes clean ("157 files already formatted").

**Why:** Permanently closes the *format* half of the `regenerate_runtime` trap.
Previously canonical was the *raw* generator output, so `ruff format` diverged
from it — the reason an in-place format in the `.sh` broke the drift guards.
Making ruff the single source of style (templates need not match it) means
`--check` is green and the format trap cannot recur; it also unifies the in-repo
runtime with the snapshot path, which already treated ruff-formatted as
canonical. This is the deferred follow-up to `a4a8b83`. The remaining `ruff
check` + `mypy` findings (over-/under-tracked typing imports; pydantic/enum
dynamics) are a *separate* report-only generator-cleanup follow-up, untouched
here.

## 2026-06-10 — new.command.tree/000 axiom: PrefixClosedHandles via effective handle (`668f00f`)

**What:** Rewrite `new.command.tree/000` axiom 1 from `PrefixClosedHierarchy`
(two-part: ShNode `Handle` *and* `ActorHierarchyName` each prefix-closed) to
**`PrefixClosedHandles`** — a single prefix-closure rule over each node's
*effective handle* (its `Handle` if present, else its `Name`). Rewrites the
axiom template + regenerated runtime enforcement, enriches the
`extended_description` (command-authority chain, runtime bossable-actor
`FromHandle`/`ToHandle` checks → `bad_boss` Glitch, dynamic handle reassignment,
dormant/root nodes), and adds a real-world `real_maple.json` fixture + test. The
`ShNodes` `oneOf [200, 300, 301]` widening was already on dev, so this commit is
axiom-only (no registry/index change).

**Why:** Captures what the SCADA↔LTN command tree actually does in the field.
The effective-handle convention lets a root node omit `Handle` on the wire (its
`Name` anchors children) while still participating in prefix-closure, and the
single-rule axiom matches the runtime enforcement bossable actors already
perform. **Modified `000` in place rather than bumping to `001`** — a deliberate
source-precedence call (rule 1, explicit instruction): field reality before sema
was well-structured is the higher truth, overriding the additive/version-bump
MUST, since `000` is pre-production. Faithful replay of `jm/fix-new-command-tree`
onto current dev: that branch forked from an ancient dev (~150-file divergence),
so the substantive delta was replayed on a clean branch + regenerated, not
merged.

## 2026-06-10 — gw1.unit/002 + regenerate_runtime.sh hygiene-report (`a4a8b83`)

Landed as one commit ("Various — gw1.unit/002 from Joe and various cleanups").
Two distinct changes:

**(1) Add `gw1.unit` version 002** (`DollarsX1000`, `MilesPerHourX1000`,
`KilowattHoursX1000`). `registry.yaml` (`latest_version: 002` + the `002` entry)
and the new `definitions/enums/gw1.unit/002.yaml`, then regenerated indexes +
runtime. Additive only; `000`/`001` preserved verbatim (frozen
`runtime/enums/old_versions/gw1_unit_001.py`). The runtime regen wired the new
member into the three types that reference `gw1.unit` (`derived_channel_gt`,
`gw1_unit_quantity_projection`, `synced_readings_bundle`).

*Why:* makes those 3 members canonical, so the gridworks-journalkeeper snapshot
regen ([OPS-386](https://linear.app/gridworks/issue/OPS-386)) no longer drops units its persistors use — they had been
hand-patched into JK's old snapshot. This *replays* Joe's reviewed schema delta
(`jds/dollarsX1000`) onto current `dev` rather than merging his stale branch;
merging the 29-commits-behind branch produced generator/formatting drift (4
`test_runtime_generation_*` failures), whereas replaying the delta and
regenerating with `dev`'s own generator is clean.

**(2) `regenerate_runtime.sh` reports hygiene, never mutates the runtime.**
Change `ruff format` from an in-place rewrite to `ruff format --check` (report
only), alongside the already report-only `ruff check` / `mypy`; `--strict` still
makes any finding fatal.

*Why:* the canonical runtime is the *raw* `regenerate_runtime.py` output — what
the committed tree is and what the `test_runtime_generation_*` drift guards pin.
The in-place `ruff format` rewrote the runtime into a *different* form (it wraps
the over-long `e.compile(...)` line in `property_format.py`), so a regen via the
`.sh` silently diverged from canonical and turned the drift guards red — a trap
that cost real time. Report-only converges the `.sh` with the `.py` (the
generator is deterministic, so no formatting step is needed for zero-diff), so
**either entrypoint is now safe.** Making the generated runtime ruff-clean *at
the source* (so `--check` passes clean and the trap cannot recur) is the next
step.

## 2026-06-09 — Merge pull request #21 — jm/ops-380-snapshot-improvement (`8293b4e`)

**What:** Merge landing the [OPS-380](https://linear.app/gridworks/issue/OPS-380) snapshot-improvement branch on `dev`. The
constituent commits each have their own entries below (`bea9846`, `ee5bd53`,
`0169b47`, `653a152`, `701495c`, `be72b40`, `6f68508`).

**Why:** Collectively: snapshot builds became deterministic (zero-diff regen
via canonical formatting + stable ordering), atomic (failed gate = no-op), and
gated (round-trip over generated samples, with the context-dependent-upgrade
exemption), with the contract canonized in `spec/snapshot.md`. Consumers
regenerating a snapshot no longer fight cosmetic formatter drift — this
resolves the 2026-05-25 finding where ~75% of a gjk snapshot-refresh diff was
ruff-format noise.

## 2026-06-08 — feat: UpgradeRequiresContext for context-dependent upgrades (`701495c`)

**What:** New `UpgradeRequiresContext(SemaError, ValueError)` in the
runtime base (`templates/base.py.jinja2`) + a `SemaType.upgrade_requires_context()`
factory so an upgrade body raises it via the already-imported `SemaType` (no new
per-file import). The three upgrades that legitimately cannot run on a standalone
instance — `scada.control.capabilities/000→001`, `send.layout/000→001`,
`linear.one.dimensional.calibration/000→001` — now raise it instead of a bare
`ValueError`. The shipped round-trip gate (`templates/roundtrip.py.jinja2`) and
the build-time check catch `UpgradeRequiresContext` in the decode-old→upgrade
step and treat it as an **expected pass** (the sample still must round-trip at its
own version). Runtime regenerated; spec `authoring/type-semantics.md` Upgrade
Discipline documents the contract.

**Why:** [OPS-380](https://linear.app/gridworks/issue/OPS-380) thread 4 mandates an example on every superseded version and the
gate upgrades each sample to latest — but some `old→new` transforms need
out-of-band context (layout handles/ids, source message) an isolated message
can't carry, so their `upgrade()` correctly refuses. A bare `ValueError` made
"refuses by design" indistinguishable from "broke." The typed exception lets the
gate exempt exactly those versions from the upgrade round-trip while keeping the
example mandate + decode-own-version coverage (the `atn.bid`-class check) intact.
`scada.control.capabilities/000` (in the thread-4 backfill set) is the version
that forced this.

## 2026-06-09 — drop rolled-back structured-enum residue (`6f68508`)

**What:** `CLAUDE.md` Universal MUSTs — removed the `(for structured enums this
extends to attribute rows/columns…)` parenthetical from the enums-are-additive
bullet. Structured enums were rolled back (`0bf8f0f`), so the clause referenced a
capability that no longer exists.

**Why:** Stale residue left by the structured-enums rollback; surfaced while
closing out the `untangle-market-type-name` design ([OPS-378](https://linear.app/gridworks/issue/OPS-378)). Keeps the operative
instructions honest.

## 2026-06-08 — backfill: examples on 20 superseded versions, flip gate, fold snapshot spoke (`be72b40`)

**What:** (1) A minimal, schema-valid, axiom-consistent `examples:` block on each
of the 20 superseded type versions that lacked one (enumerated by
`tests/registry/test_superseded_examples.py`): `channel.readings/001`,
`flo.params.house0/003-006`, `fsm.full.report/000`,
`i2c.multichannel.dt.relay.component.gt/002-003`, `layout.lite/007-012`,
`report.event/002-003`, `scada.control.capabilities/000`, `scada.params/004`,
`spaceheat.node.gt/200,300`. Each round-trips at its own version and, where the
upgrade is runnable, along `decode-old → upgrade() → decode-current`
(`scada.control.capabilities/000` is upgrade-exempt via `UpgradeRequiresContext`,
`701495c`). Several were mined from existing field/test fixtures (the `layout.lite`,
`report.event`, `i2c`, `spaceheat.node.gt/300` instances); the rest authored
minimal. (2) The `xfail` marker is removed from `test_superseded_examples.py`,
promoting it to a hard gate. (3) Folds the design's durable architecture into a
new language-neutral `spec/snapshot.md` spoke (determinism/zero-diff, atomic
build, `samples/`, the round-trip gate + context-dependent-upgrade exemption),
linked from `spec/primary.md`; Python tool specifics stay in the
`src/sema/tools/` docstrings per the in-repo-spec / wiki-pointer split.

**Why:** [OPS-380](https://linear.app/gridworks/issue/OPS-380) thread 4 — completes the mandate landed in `ee5bd53` so the
snapshot round-trip exercises every old version along the upgrade path where
restricted-snapshot bugs concentrate (the `atn.bid` class; this same pass already
surfaced the `layout.lite/007→008` ShNodes-lift bug fixed in `0169b47`). Folding
the durable architecture into `spec/` is the prerequisite to deleting
`wiki/sema/designs/snapshot-improvement.md` (per designs-process); the design
file is removed once this lands.

## 2026-06-08 — test: enforce upgrade docstring ↔ registry summary mirror (`653a152`)

**What:** New `tests/registry/test_upgrade_summary_matches_template.py` asserts
that for every `templates/upgrades/<type>_<a>_to_<b>.py.jinja2`, the upgrade
docstring equals `registry.yaml` → `types.<type>.versions.<b>.summary` (modulo
whitespace) — true for all 30 upgrade templates today. Plus a `CLAUDE.md`
"Upgrade deltas live in three coupled places" note naming the
template-body+docstring / registry-summary / `direct_dependencies` triple and
pointing at the spec's "Nested Upgrades" rule.

**Why:** The `007→008` ShNodes omission drifted silently because the prose
summary and the upgrade docstring (mirror copies) were maintained by hand with
no gate, while the machine `direct_dependencies` stayed correct. The test turns
that mirror into an enforced invariant — editing one side without the other now
fails CI — and the `CLAUDE.md` note makes the coupling discoverable so a future
session checks the registry when it touches an upgrade.

## 2026-06-08 — fix: layout.lite 007→008 upgrade lifts ShNodes 200→300 (`0169b47`)

**What:** `templates/upgrades/layout_lite_007_to_008.py.jinja2` (and its
regenerated output `runtime/types/old_versions/layout_lite_007.py`) now lifts the
embedded `ShNodes` list through `spaceheat.node.gt` `200 → 300` during the
`007 → 008` upgrade: `data["sh_nodes"] = [node.upgrade() for node in self.sh_nodes]`,
plus the matching docstring line. The same change-line was missing from the
registry's prose record, so `registry.yaml` → `layout.lite.versions.008.summary`
gains `- ShNodes[]: spaceheat.node.gt:200 -> 300` (the version's
`direct_dependencies` already carried `spaceheat.node.gt:300` — only the summary
had drifted); `indexes/public_registry.yaml` + `indexes/versions.yaml` rebuilt to
match. (No version bump — completing a non-normative summary is a permitted
descriptive correction.)

**Why:** `layout.lite/007` declares `ShNodes: spaceheat.node.gt/200`, but
`LayoutLite008` accepts only `300` — the `007 → 008` upgrade bumped the version
and added the new top-level fields yet never lifted the embedded nodes, so any
`007` instance carrying nodes raised a `literal_error` on upgrade. The gap had
gone unnoticed because no old-version `layout.lite` fixture exercised the chain
(fixtures start at v011, whose nodes are already `301`). Surfaced by the [OPS-380](https://linear.app/gridworks/issue/OPS-380)
thread-4 backfill: a realistic `layout.lite/007` example must round-trip
`decode-old → upgrade() → decode-current`, which is exactly the path this gate
exists to protect (the `atn.bid` class). The sibling steps in the chain
(`009→010` ha1 guard, `011→012` sub-type lifts, `012→013` i2c None-guard) were
audited against the per-version field types and are correct.

## 2026-06-08 — spec: superseded type versions MUST carry examples (`ee5bd53`)

**What:** Two spec edits + a new (xfail) enforcement test, no schema/data
changes. `spec/registry/types.md` "Permitted Changes (All Types)": added a
bullet explicitly permitting *addition or improvement of non-normative
`examples`* on a published version (same family as "clarification of descriptive
text" — alters no validation behavior). `spec/authoring/types.md`: retitled
"Examples (Optional)" → "Examples" and added a "Superseded versions" rule — a
type version that has a successor MUST carry at least one `examples:` entry;
latest versions and versionless types stay optional. New
`tests/registry/test_superseded_examples.py` enforces the mandate by walking
`definitions/types/`; marked `xfail` (non-strict) until the one-time backfill of
existing old versions lands ([OPS-380](https://linear.app/gridworks/issue/OPS-380) thread 4), at which point it xpasses and
the marker is removed.

**Why:** Superseded versions exist to be **upgraded**, and the
`decode-old → upgrade() → decode-current` path is where restricted-snapshot bugs
concentrate (the `atn.bid` class). The snapshot round-trip can only exercise a
version it has a fixture for, and the fixture is the authored `examples:` entry
(→ a generated sample). So every superseded version needs an example for
old-version round-trip coverage to be total. Permitting examples on published
versions removes the immutability grey area that would otherwise block the
backfill — examples are non-normative guidance, not validation behavior. Part of
[OPS-380](https://linear.app/gridworks/issue/OPS-380) (thread 4, spec half; the example backfill itself follows separately).

## 2026-06-08 — snapshot: round-trip gate + generated samples + lint-gated atomic build (`bea9846`)

**What:** Reworked `sema snapshot build` (`src/sema/interfaces/cli/snapshot.py`)
to generate into a **staged** tree, gate it, and swap into place only on green —
a failed gate is a no-op (the previous snapshot is left untouched), replacing the
old clear-then-write that could half-write on failure. New gates:

- **`samples/`** ([OPS-380](https://linear.app/gridworks/issue/OPS-380) thread 3) — `src/sema/tools/snapshot_check.py` runs in a
  subprocess against the staged package and, for every type version under
  `definitions/` with an `examples:` block, feeds the first example through the
  snapshot codec (`from_dict → to_dict`) and writes the canonical serialized form
  to `samples/<type.name>[.<version>].json` (old versions included). Writes a
  coverage `samples/README.md`. Samples are the exact wire bytes the runtime
  emits, so they double as the round-trip's expected output and don't churn.
- **Round-trip gate** ([OPS-380](https://linear.app/gridworks/issue/OPS-380) thread 2) — a new shipped, pydantic-only
  `roundtrip.py` harness (`templates/roundtrip.py.jinja2`, emitted by
  `generate_runtime.py`) walks `samples/`, decodes each at its own version,
  re-encodes (deep-equal), and upgrades superseded versions to latest. Run
  build-time over the staged tree (raises → no-op) and re-runnable consumer-side.
  This is the check that catches a word missing only from the *restricted*
  snapshot (the `atn.bid` class). `tests/test_snapshot_roundtrip.py` proves it
  flags a non-decoding sample.
- **Lint gate** ([OPS-380](https://linear.app/gridworks/issue/OPS-380) thread 1) — `src/sema/tools/snapshot_lint.py` runs
  `ruff format` in place (the generator already sorts output, so format makes a
  re-build a zero diff) and reports `ruff check` / `mypy` (fatal only under
  `--strict-lint`, because the generator emits known pre-existing violations
  that are a tracked cleanup). New `scripts/regenerate_runtime.sh` applies the
  same gates to the in-repo runtime.

Stopped vendoring `tests/` into snapshots: removed the `write_tests` path
(`generate_runtime.py`, `formats.py` — deleted `generate_property_format_test`)
and its emission at the build call site; snapshots now ship `samples/` +
`roundtrip.py` instead of generated test code. Updated `test_snapshot_cli.py`
(asserts no `tests/`, presence of `samples/` + `roundtrip.py`) and dropped the
obsolete `write_tests` unit test.

**Why:** Standing up the gridworks-journalkeeper snapshot surfaced four
frictions: formatting-only regen churn that buries real diffs; generated test
*code* leaking into the consumer package; no per-type decode test (the gap that
let the `atn.bid` closure bug ship); and no ready JSON fixtures per type. The
round-trip gate makes "does the emitted runtime decode its own types" a
build-time invariant against the *restricted* vocabulary — exactly where a
sema-runtime test can't see the bug. Atomic staging means a failing gate can
never corrupt a consumer's snapshot. `ruff format` + the generator's existing
sorting make a second regen a zero diff. Part of [OPS-380](https://linear.app/gridworks/issue/OPS-380) (threads 1–3).

---

## 2026-06-08 — drop snapshot.built_at from the restricted registry (`c1d9dad`)

**What:** Removed the wall-clock `built_at` field (and the now-empty `snapshot:`
section) that `build_restricted_registry` injected into the snapshot's
`registry.yaml` (`src/sema/tools/build_seed_definitions.py`); dropped the
now-unused `datetime`/`timezone` import; updated `_is_top_level_sections_mapping`
to expect `[metadata, formats, enums, types]`.

**Why:** `built_at` was non-deterministic — it made every snapshot regen diff on
`registry.yaml` regardless of generated-code formatting, blocking the zero-diff
goal ([OPS-380](https://linear.app/gridworks/issue/OPS-380), thread #1). Nothing reads it; snapshot provenance is already
carried by the copied `metadata.registry_version` + `last_updated`. Dropping the
`snapshot:` key also makes the restricted registry conform to the spec's
top-level structure — `metadata/formats/enums/types`, which has no `snapshot`
section (`spec/registry/structure.md`). Part of [OPS-380](https://linear.app/gridworks/issue/OPS-380).

---

## 2026-06-08 — remove structured enums. market slots must be divisible by 300 (`0bf8f0f`)

**What:** Removed the unpublished structured-enum capability from the prior
commit. Reverted `spec/authoring/enums.md`, `spec/registry/enums.md`, and the
`spec/primary.md` enum-glossary line (drops the "Structured Enums" section +
`value_attribute_schema`/`value_attributes` rules); restored the codegen path
(`src/sema/tools/runtime_generation/enums.py`) and runtime base
(`src/sema/runtime/enums/gw_str_enum.py`) to pre-capability; demoted
`gw.market.product.name` to a plain versioned enum (`value_descriptions` only).
Kept the rest of the untangle — the `market.type.name → gw.market.product.name`
rename, the `market.product` type, the pure-pattern `market.slot.name` format,
and `frozen_at`. Added a one-line clarification to `spec/authoring/formats.md`
that the no-reference rule binds a format's validation behaviour / generated
validator, not just its schema `$ref`. Same cluster, two additions: (1) enrich
`market.product` with the name-encoded fields it now carries as validated data —
`SlotDurationMinutes`, `GateClosingSeconds`, and `QuantityUnit` (`$ref`
`market.quantity.unit`, a power unit so quantities compare across slot
durations); `Timeframe` deferred. (2) Bake the 5-minute grid invariant into the
`market.slot.name` validator (slot start MUST be divisible by 300) — a
vocabulary-free arithmetic check, so it does not reintroduce the format→enum
edge the gjk fix removed.

**Why:** `market.slot.name` became a pure structural pattern (the real gjk fix),
removing the slot-start/period alignment check — the only in-vocabulary consumer
of the structured enum's per-product `slot_minutes`. With no consumer left, the
capability was complexity for nothing: a fragile hand-rolled codegen path (its
integer case stubbed with a `raise`) and a third home for semantics with weaker
guarantees (primitive-only, unvalidated free-text units). Name-decodable
semantics belong on the `market.product` **type** (real `$ref`'d fields) and in
axioms — mirroring the legacy `MarketTypeGt` and the market-product taxonomy's
"name + rich type" verdict. Unpublished, so the rollback is clean. See [OPS-378](https://linear.app/gridworks/issue/OPS-378) +
`wiki/sema/designs/untangle-market-type-name/rollback-structured-enums.md`.

## 2026-06-08 — Untangle market.type.name into structured gw.market.product.name + market.product type (`8190fdb`)

**What:** The complete `untangle-market-type-name` work ([OPS-378](https://linear.app/gridworks/issue/OPS-378)), squashed.
Two reusable Sema capabilities applied to the market vocabulary, while keeping
the universal market messages uniform across makers:

- **Structured enums** (`spec/authoring/enums.md` "Structured Enums") — enum
  values may carry a fixed, typed row of primitive attributes
  (`value_attribute_schema` + `value_attributes`), codegen'd as a frozen
  `…Attrs` dataclass + a `.attrs` accessor (deferred module-level table so the
  Enum metaclass doesn't absorb it). Zero closure edges (attributes are
  primitives, never `$ref`). Authored `enums/gw.market.product.name/000.yaml` —
  GridWorks's product vocabulary; each token decodes to
  `timeframe / slot_minutes / gate_minutes / quantity_unit`; `unknown` is the
  row-less default sentinel.
- **`market.product` type** — an open, maker-agnostic product object
  (`MarketProductId` uuid · `ProductNameEnum` left.right.dot · `Name` bare
  token). It names *which* maker's product vocabulary a token belongs to without
  pinning one, so one shared type scales across thousands of makers; the decode
  is opt-in, consumer-side.
- **`frozen_at` word-status** (`spec/registry/structure.md`) — a word-level
  RFC-3339 marker closing a version lineage (no new versions), orthogonal to
  `replaced_by`. Used to retire-in-place: `market.type.name` →
  `replaced_by gw.market.product.name`; `atn.bid` → `replaced_by bid`. Legacy
  words stay valid and decodable forever; they are not deleted.
- **`market.slot.name` kept maker-agnostic & shape-only** — de-tangled to a
  self-contained, versionless leaf whose single regex enforces commodity
  `[erd]` · a `spaceheat.name`-shaped product token · a `left.right.dot` maker
  alias · 10-digit slot start. It no longer reaches any enum. So `bid` and
  `latest.price` stay **uniform across all market makers** (no per-maker bid
  types); product-token validity and slot-start alignment are decoded opt-in,
  receiver-side, against that maker's structured product enum.

**Why:** `market.type.name` conflated a market *product* (a named, decodable
thing) with the *type of market*, and the legacy `market.slot.name` validator
reached the `MarketTypeName` enum through an edge the dependency closure couldn't
see — the gridworks-journalkeeper `ModuleNotFoundError`. The fix puts product
semantics in a structured enum (decodable in the vocabulary, not a side table),
keeps the shared slot-name format shape-only so it carries no hidden vocabulary
edge (that class of bug is gone **by removal**), and retires the old words in
place via `frozen_at`/`replaced_by` rather than deleting them. Keeping the slot
format maker-agnostic is what lets `bid`/`latest.price` stay a single shared
contract; each market owner instead publishes its own
`<ns>.market.product.name` structured enum (see
`wiki/gridworks-marketmaker/explorations/market-product-and-uniform-bids.md`).

Note: an interim "versioned property formats" approach (a slot-name format
declaring a registry axiom dependency on the product enum) was prototyped and
then reverted in favor of this simpler maker-agnostic shape-only format — it
nets to zero in this squash. `gw.market.product.name`'s `rt60gate30b` row uses
the design's decode (60-min slot / gate 30 / AvgkW); MarketMaker remains the
source of truth — confirm before relying on that token's decode.

---

## 2026-05-29 — Adjust GNodeClass concepts (`b843710`)

**What:** Two enum edits:

- `definitions/enums/gw.g.node.class/000.yaml` — remove
  `TimeCoordinator` from the enum AND its value-description block.
  The enum is unpublished, so removal is permissible (per Sema's
  "enums are additive only" MUST, which binds only after publication).
- `definitions/enums/base.g.node.class/000.yaml` — port the
  `ced7cec` tightening of the `Logical` value-description from the
  `jm/effortless` branch onto `dev`. Replace
  *"purely logical or service-level nodes such as SCADA, forecasting
  services, market-maker actors, simulation nodes, or organizational
  microservices..."* with *"Used by GridWorks for SCADA and forecasting
  services."*

**Why:** Both edits land the same architectural distinction that's
emerging in `gridworks-base`: GNodes are grid entities (physical +
logical) participating in the production control plane; system
services (Supervisor, TimeCoordinator, journalkeeper, ear actor-side)
are NOT GNodes even if they ride the same rabbit+sema toolkit.

TimeCoordinator specifically: its role is "maintaining simulation
time or orchestrated test time across actors." That's a system
service, not a grid entity. The tightened `base.g.node.class/Logical`
explicitly excludes "simulation nodes" and "organizational
microservices." TimeCoordinator fits both excluded categories.
Symmetry with Supervisor (also non-GNode but a control-plane
orchestrator) becomes clean after this change.

The base.g.node.class fix-forward closes a branch-discipline issue:
the tightening was made on `jm/effortless` (which hasn't merged to
dev) but the lexicon-level distinction is dev-applicable.

Supports the in-flight
`wiki/gridworks-base/designs/support-non-gnode-actors/` design —
specifically the `orchestrator.md` (formerly `control-plane-tier.md`)
sub-spec, which lifts the heartbeat + sim.timestep machinery into a
middle `Orchestrator` tier that both Supervisor and TimeCoordinator
can extend without GNode identity.

## 2026-05-29 — ignore top level seed_request.yaml (`ce5e770`)

**What:** Add `seed_request.yaml` to the repo-root `.gitignore`.

**Why:** The repo-root `seed_request.yaml` is a scratch seed for exercising
`sema snapshot prepare` locally (e.g. validating that the
gridworks-journalkeeper closure pulls `market.slot.name` → `market.type.name`).
It is distinct from the canonical per-consumer seed
(`gridworks-journalkeeper/src/gjk/sema_seed_request.yaml`) and the committed
`template_seed_request.yaml`; ignoring it keeps ad-hoc snapshot experiments out
of version control.

## 2026-05-27 — tweak base g node class (`ced7cec`)

**What:** Narrow the `Logical` value description in
`definitions/enums/base.g.node.class/000.yaml`. Replace
*"purely logical or service-level nodes such as SCADA, forecasting
services, market-maker actors, simulation nodes, or organizational
microservices..."* with *"Used by GridWorks for SCADA and forecasting
services."* Removes "market-maker actors", "simulation nodes", and
"organizational microservices" from the named examples.

**Why:** Aligns Sema's lexicon with the architectural distinction
emerging in `gridworks-base`: GNodes (Physical + Logical) are
production control-plane participants; services that use the gwbase
rabbit+sema toolkit without joining the production GNode system
(journalkeeper, ear's actor-side, future analytics consumers) are
explicitly NOT Logical GNodes. The prior description's
"organizational microservices" phrasing invited the journalkeeper-
as-Logical-GNode reading the design is moving away from. Narrowing
to *only* SCADA + forecasting services removes the ambiguity.
Supports the in-flight `wiki/gridworks-base/designs/support-non-gnode-actors/`
design (ServiceSettings vs GNodeSettings split).

Side-effect to track separately: Supervisor and TimeCoordinator —
both in `TransportClass`, both control-plane participants, neither
in `base.g.node.class` — are now also outside Logical's scope. They
were never strictly GNodes, but the design implications surface
during the gwbase refactor (see `wiki/gridworks-base/designs/support-non-gnode-actors/`).

## 2026-05-26 — merge dev (`0d07927`)

**What:** Merge commit `0d07927` bringing `origin/dev` into the local
`ej-dev` line. Brings in a large batch of dev-landed changes:
`active`→`published` lifecycle rename, new format definitions
(`non.empty.string`, `positive.int.as.str`), several type-version
adjustments, the new top-level `spec/` folder, deletion of the old
`docs/` tree (content relocated to wiki), regenerated indexes, and
the dev-branch sema-vocabulary CLAUDE.md.

**Why:** Sync point so the `jm/effortless` work (port move, swap
claudes, eventual web-app refactor) sits on top of current dev rather
than the older ej-dev branch base. Brings the dev-lens authoring
conventions into reach on this branch — required for the two-lens
CLAUDE.md pattern (effortless_CLAUDE.md committed + gitignored
personal CLAUDE.md) to be meaningful.

## 2026-05-26 — swap claudes

**What:** Pure rename (R100, 0 line changes) of the committed
`sema/CLAUDE.md` to `sema/effortless_CLAUDE.md`. The file content — EJ's
ERB-lens framing of sema (rulebook-as-SSoT, `effortless build` discipline,
effortless skill suite) — is unchanged. Done on the `jm/effortless`
branch.

**Why:** sema's `.gitignore` already ignores `CLAUDE.md`, so renaming the
committed copy out of that slot lets each developer keep their preferred
*local* `CLAUDE.md` (a personal working-frame override) without touching
the team-shared recipe. The team-shared recipe for the ERB-pipeline side
now lives at the explicit name `effortless_CLAUDE.md`, and individual
devs (jess, ej, …) can layer their own gitignored `CLAUDE.md` on top —
e.g. jess's local copy uses the dev-branch sema-vocabulary lens (axiom /
registry / `/make-sema-word` discipline). See
the "Integrate the two sema
CLAUDE.mds" for the integration plan.

## 2026-05-26 — move sema-pg from host port 5433 to 5434

**What:** Eight files in sema/ updated to point local Postgres at host port
5434 instead of 5433 (and unify the lingering 5432 defaults that drifted
from the script): `start-db.sh` (PORT + header rationale),
`postgres/init-db.sh` (DEFAULT_CONN), `app/api/db.py` (default fallback),
`app/api/.env.example`, `app/README.md` (rationale paragraph + Docker
snippet + DB-connection blurb), `DEPLOY.md` (two URL references),
`postgres/migrations/README.md`, and `CLAUDE.md` (DB connection line +
note on what occupies 5432/5433).

**Why:** First step of harmonizing ej-dev sema with the rest of the
GridWorks dev fleet. `gw-data-pg` (the analytics TimescaleDB container,
see `gridworks-data/README.md`) holds host port 5433 unconditionally; a
dev who runs both gets a port collision today. The two systems are
sufficiently separate (different code paths, different teams, sema doesn't
need TimescaleDB) that consolidating into one container is the wrong
move — see Brian's earlier pushback. Moving sema to 5434 lets a native
Homebrew Postgres (5432), gw-data-pg (5433), and sema-pg (5434) all
coexist on one dev box. While in there, swept the stale 5432 defaults
that the original f34a4e4 script-add missed.

## 2026-05-22 — add a script for starting postgres in docker

**What:** New top-level `start-db.sh` (+69 lines, no other files touched).
Idempotent orchestration of a local `sema-pg` container (`postgres:16`)
mapped to host port **5433** → container 5432, with `POSTGRES_DB=sema` and
`POSTGRES_HOST_AUTH_METHOD=trust`. Waits on `pg_isready`, then dispatches
to `postgres/init-db.sh` based on flag (default: init if schema absent;
`--no-init` skips; `--reinit` rebuilds). Fails fast if Docker isn't running.

**Why:** Local dev needed a one-command DB bring-up that plays nicely with a
native Homebrew Postgres on 5432 (hence 5433) and is safe to re-run — the
prior workflow was hand-rolled `docker run` invocations, which drifted
between developers and silently re-created containers under varying flags.
Centralising the container shape here also gives the ej-dev/dev
harmonization a single chokepoint to edit when the port or image moves.

## 2026-05-26 — Wrap-up: highlight bijective MD↔ERB thesis (sema-specific) + queue ERB practice finding

**What:** Two wiki/sema/research/ doc updates closing this investigation
as work-in-progress.

`erb-md-mirror.md` — new §"Core thesis (sema-specific)" lifted to the
top of the doc. Makes three properties of the proposed refactor
explicit and load-bearing: *bijective* (round-trip exact, CI-gated),
*code-gen only* (mechanical, no curated translation), and
*sema-specific* (a general ERB-refactor pipeline would be infeasible;
sema's per-word + axioms + upgrades shape admits a clean hub-and-spoke
decomposition that a generic rulebook does not). Adds the motivation:
the load-bearing requirement is **unbounded ability to add new
axioms** (and probably upgrades) over sema's lifetime — axioms-as-
prose-in-28K-JSON does not scale, and a bijective MD mirror keeps
axiom authoring inside the git-native hub-and-spoke workflow without
giving up ERB's queryable DAG. Bumped Updated stamp to 2026-05-26.

`findings.md` — new dated entry: "Practice ERB pair-programming with
Claude before resuming the audit." Action: load full effortless
toolchain (CLI + MCP + Postgres mirror + Postgres GUI) and pair on
small rulebook touches so jess internalizes the ej + Claude rapid-
rulebook loop firsthand before continuing the audit threads (F5, F6,
p, r). Rationale: jess doesn't yet have a firsthand feel for the
workflow that produced ej's 28K-line rulebook so quickly; until she
does, she can't properly calibrate the strong CMCC thesis or judge
whether to drive vs consume ej's pipeline. Entry references the
queued-next-session-effortless-setup memory.

**Why:** The investigation hit a natural pause point with the
`active` → `published` rename landed and the audit's first-pass
findings recorded. Jess's stated next move is to set up tooling and
practice the workflow before pushing further on synergy analysis; the
remaining open audit threads (F5 TypeHelpers alignment, F6 Templates
table, p axiom-DSL feasibility, r round-trip empirical run) are best
re-engaged after that calibration. These two doc updates capture the
sharpest distillation of the thesis we have today (bijective refactor
+ unbounded axioms) and the explicit next-step action (practice
before more theory), so the work picks up cleanly in the next
session.

---

## 2026-05-26 — sema lifecycle: rename `active` → `published` (`fa42333`)

**What:** Replace the lifecycle status word `"active"` with `"published"`
across `spec/` and the Python tooling that reads/writes the `status:`
field. Touches:

- `spec/primary.md` glossary entry (draft vs published, with cleaner
  "mutable vs immutable" framing).
- `spec/registry/structure.md` §Status Field — full section rewritten:
  allowed values, defaults, lifecycle prose, `created`-after-promotion
  rule. Drops "under active development" phrasing (mutability is the
  property that matters, not "active development").
- `spec/registry/types.md` — status field schema and 5 references.
- `src/sema/tools/build_public_registry.py` — `is_active()` →
  `is_published()` (renamed; all 5 call sites updated), `active_versions`
  variable → `published_versions`, docstring updates.
- `src/sema/interfaces/cli/snapshot.py` — comment update.
- `tests/registry/test_registry_status_consistency.py` — `ALLOWED` set,
  `DEFAULT_STATUS` constant, `_schema_status()` default, docstrings.
- `tests/registry/test_registry_schema_file_layout.py` — `_registry_*_status()`
  defaults, `expected_*_id_line()` default-arg values.
- `tests/registry/test_registry_yaml_correctness.py` — literal `"active"`
  occurrences, variable names (`active_version_keys` →
  `published_version_keys`, `active_versions` → `published_versions`,
  `latest_active` → `latest_published`), test function name
  (`..._matches_latest_active_schema` → `..._matches_latest_published_schema`),
  error message strings.
- `tests/registry/test_public_registry_consistency.py` — literals + 2
  comments.
- `tests/registry/test_structural_dependency_consistency.py` — 2 literals.
- `tests/registry/test_identity_consistency.py` — 1 default value.
- `tests/registry/conftest.py` — 2 docstring lines.

`definitions/registry.yaml` and `definitions/*` schema files needed no
edits: pre-rename, no entry carried the literal word `"active"` —
status was always default-via-absence. Post-rename, the default value
is now `"published"` but the registry data is unchanged.

Three sema source files contain `active` in **non-lifecycle**
contexts and are deliberately left alone: `spec/primary.md:11`
("in active context" = LLM working context), `spec/authoring/types.md:384`
("under active schema evolution" = ongoing), and the runtime axiom
templates for `layout.lite/*` and `fis.authority.manifest/000`
("active ActorClass", "active count" = SCADA runtime semantics).

Full `pytest` run: 159 passed, 1 xpassed (pre-existing, unrelated).

**Why:** "Published" is unambiguous (committed to
`https://schemas.electricity.works/...` and immutable). "Active" was
overloaded — read as "currently used," "not deprecated," or "latest"
depending on context, and the spec text already said "active is
published and immutable," which itself signals the better word. The
rename aligns sema's vocabulary with ej's ERB out of the box (his
`TypeVersions.Status` already uses `'published' | 'draft'`), with
industry norms (npm, crates, PyPI, semver tooling), and with the
mutable-vs-immutable dichotomy that is what the lifecycle is actually
*about*. Migration cost was zero in registry data because the old
`"active"` value was default-via-absence — no entry needed touching.
The reason for the full clean (renaming the internal `is_active()`
function, the test variable names, etc.) rather than a literal-only
replacement: leaving `is_active()` as a function name when the value
it tests is `"published"` would be a permanent semantic landmine.

This commit lands per the queued
`queued-sema-active-to-published-rename` memory from the prior
(tame-raven) session.

---

## 2026-05-25 — `new.command.tree/000`: allow union over multiple `spaceheat.node.gt` versions (`3286294`)

**What:** `definitions/types/new.command.tree/000.yaml` —
`ShNodes.items` changed from a single
`$ref → spaceheat.node.gt/200` to a `oneOf` over `/200`, `/300`, and
`/301`. `registry.yaml` structural deps for `new.command.tree:000`
extended to include `spaceheat.node.gt:300` and `:301`. Indexes regen
(`dependency_closure`, `public_registry`, `reverse_dependencies` —
also picks up `gw1.actor.class:009` and `:011` as transitive enum deps
via the new node-gt versions). Runtime regen
(`src/sema/runtime/types/new_command_tree.py`, `reverse_query.py`,
`type_helpers/__init__.py`).

**Why:** `new.command.tree:000` was pinned to a single
`spaceheat.node.gt` version (`/200`) but real-world command-tree
payloads now need to carry nodes spanning multiple node-gt versions
during the SCADA rolling-version window. Widening via `oneOf` rather
than version-bumping `new.command.tree` itself is the right move
because the envelope semantics are unchanged — only the per-item union
shape needs to admit the additional versions. Pre-publication
in-place edit (no version bump) per `feedback_schema_fix_protocol`.

---

## 2026-05-25 — Add weather type v000 (`656c3c0`)

**What:** New `definitions/types/weather/000.yaml` (literal versioning).
`registry.yaml` entry added with `latest_version: 000`, deps closure
(`spaceheat.name`, `utc.seconds`, `non.empty.string`, `unitless.float`,
etc.). Indexes regenerated (`dependency_closure`, `lookup`,
`public_registry`, `reverse_dependencies`, `versions`). Runtime
generated (`src/sema/runtime/types/weather.py`) and an empty axiom
template stub created (`templates/axioms/weather_000.py.jinja2`).
`registry.yaml.metadata.last_updated` bumped to `2026-05-24T17:00:00Z`.

**Why:** Registers the legacy weather observation type (single-instant
outside-air-temperature + wind-speed from a third-party source,
identified by a weather channel name like `weather.gov.kmlt`) so that
journalkeeper can persist messages emitted by the new
gridworks-weather-forecast service. Closes the `queued-sema-add-weather-v000`
memory item. Stub axiom template lands ahead of axiom logic; the type
ships usable without it (the axiom slot is reserved for a future
"WeatherChannelNameInRegistry" or similar constraint, currently empty).

---

## 2026-05-26 — Three new research docs: MD↔ERB mirror + no-degradation audit + findings log

**What:** Three new docs under `wiki/sema/research/`, all Pass 0 Draft.

`erb-md-mirror.md` — proposes a small bidirectional tool that emits the
rulebook schema as a wiki-style hub-and-spoke MD tree under
`wiki/sema/erb-mirror/` and accepts schema-level edits back as JSON
patches against the rulebook. Data rows stay in JSON; only the schema
round-trips. Two-emitter design + CI gate + day-one pilot scope + open
questions. Names the downstream extension: same tooling enables
Karan-style ERB-as-functional-spec convergence on production repos like
gridworks-scada (with the structural-~50% / behavioral-~50% fit caveat).

`erb-no-degradation-audit.md` — catalogs every operation sema supports
today (authoring, indexes, runtime gen, tests, publishing) and
classifies each under the working thesis (ii): YAML-leading, granular
bidirectional, no degradation. Surfaces 6 specific findings for ej
(granular emit not yet implemented; upgrades are a second source-of-truth
in Python modules not in YAML; coverage gap from unfinished migration;
TypeHelpers rule alignment to verify; Templates table empty;
axioms/combinators round-trip as opaque blobs). F3 (lifecycle/publication
Status) was initially scoped as a degradation risk; corrected during
review (jess caught the error — sema does carry explicit `status:`) and
dissolved. Closes with a 9-item acceptance checklist plus 5 open
questions for ej.

`findings.md` — new running log of actions WE (jess + Claude) will take
on sema or sema-adjacent tooling. First entry: drop ERB's `PromotedAt`
column (redundant with sema's `created` per
`spec/registry/structure.md:100-103`). Distinct from the audit, which
lists items for ej to satisfy.

**Why:** The trio forms the load-bearing artifact set for evaluating
ej's ERB integration. The mirror tool addresses how the team and Claude
reason about the rulebook itself (the meta-work case ej's
LLM-friendliness story does not optimize for, per the working
`erb-is-an-llm-interpretation` C-reading: rulebook-as-generative-prior).
The audit converts the abstract "no degradation" goal into a concrete
checklist for ej. The findings log separates *our* action items from
ej-facing recommendations so the audit stays scoped to its actual
audience. Together they surface that several pieces ej presents as
working — notably granular bidirectional emit — are aspirational
rather than current code. Output of `/grill-me` thread item q (audit)
and the MD-mirror brainstorm; sets up p (axiom DSL feasibility) and r
(round-trip empirical run) as smaller follow-on investigations.

---

## 2026-05-24 — Typed Maps construct & applications (`f2472ba`)

**What:** Add `spec/authoring/types.md` §Open Containers and §Typed
Maps; add Composition Rule paragraph permitting multi-version `oneOf`;
add Referencing Other Vocabulary header requiring canonical
`https://schemas.electricity.works/...` URLs for every `$ref`. New
format word `positive.int.as.str` (int-keyed-map blessed key format)
+ registry entry. `gw1.tank.temp.calibration.map/000` Tank restored
to typed-map shape using the new construct; the redundant
`ContiguousTankIndexConstraint` axiom is dropped (subsumed by
structural enforcement; orphan runtime axiom template removed).
`gw.nolan.layout/000` GNodes refactored from
typed-dict-without-propertyNames to a typed array; axiom 1 restated
for arrays. New `test_typed_maps_have_blessed_propertynames` enforces
the binary key-format rule.

This commit also carries the cross-cutting state that earlier commits
in the series deferred: `registry.yaml` reconciliation (adds
`non.empty.string` and `positive.int.as.str` format entries, deletes
the `analytics.channel.gt` type entry, adds typed-map structural deps
for calibration.map), all `indexes/*` regen, runtime regen for
`property_format.py`, `relay_actor_config.py`,
`old_versions/relay_actor_config_002.py`, and
`gw1_tank_temp_calibration_map.py`, plus the new
`positive.int.as.str` runtime template.

**Why:** "Keyed dicts of typed values" is a standard pattern (per
user) and the orig spec was silent on it. Formalizing as the Typed
Map construct gives the pattern a single, mechanically-checkable
shape with a tight binary key-format choice (string XOR int) — wider
than "forbid all typed dicts" but narrower than "any propertyNames
goes." GNodes was the smell case (keys redundant with `GNodeClass`
field on the value); Tank was the legitimate case (keys are tank
indices, genuine semantic content). The new test mechanically
distinguishes them via the propertyNames signal. Open Containers
section codifies the "no unconditional axioms on `type: object`
contents" rule — the conditional-discriminator pattern in
`derived.channel.gt`'s `Parameters` axioms 3+4 remains permitted as
the spec-can't-express exception. Cross-cutting state lands here
because earlier commits intentionally deferred registry/indexes/regen
to keep their own diffs minimal and reviewable; the cost is that the
suite was partially red between commits 3 and 7 inclusive, fully
green again at this commit.

---

## 2026-05-24 — Identity-field consistency tests and title typo fix (`150b01a`)

**What:** New `tests/registry/test_identity_consistency.py` with three
functions: `title` matches the name segment of `$id`; `TypeName.const`
matches the same; Version field shape matches the current
`versioning_strategy` (`const` for the latest of a literal-strategy
type; `type: string` for all versions of a string-strategy type).
`gw1.telemetry.name.quantity.projection/000`: title was
`telemetry.name.quantity.projection` (missing the `gw1.` prefix);
fixed.

**Why:** The existing `test_registry_schema_file_layout.py` checked
the `$id` line against the canonical URL but never compared it to the
schema's inner `title` field. Drift between them was silently OK. The
title typo on `gw1.telemetry.name.quantity.projection` had been
shipped that way; pure metadata typo (runtime gen derives the class
name from `$id`, so zero runtime impact). The strategy-aware Version
check matters because a type whose `versioning_strategy` evolved from
`string` to `literal` keeps the original `type: string` shape on
older versions — a naive "Version must always be const" test would
false-positive on legitimate legacy versions.

---

## 2026-05-24 — Type-schema examples MUST be JSON document strings (and valid JSON) (`ab218db`)

**What:** New `tests/registry/test_example_format.py` with two
functions: entries under `examples:` MUST be strings (not YAML maps),
and if strings MUST parse as valid JSON. Four example blocks fixed:
`channel.readings/002` and `channel.readings.list.item/000` (YAML
maps rewritten as JSON strings); `relay.actor.config/002` example
(missing comma after `WiringConfig`, trailing comma after `Version`);
`derived.channel.gt/002` (missing comma after `OutputUnit`). This
commit also folds in the `relay.actor.config/002` minLength → `$ref →
non.empty.string` swap (parallel to commit 4091454's swap on `/003`),
since the file was already being touched here for the example fix.

**Why:** `sema/spec/authoring/types.md` §Examples already says
"Examples SHALL be serialized JSON documents, not YAML object
representations," but no test enforced it. YAML-map examples
masquerade as valid (they're parseable YAML) while telling consumers
the wrong format. Examples don't affect runtime validation, but they
ARE used by integrators to seed code and as IDE/CI fixtures — wrong
or malformed examples mislead. Folding the `/002` minLength swap into
the same commit avoided touching `relay.actor.config/002` twice.

---

## 2026-05-24 — Extend Primitive Constraint Rule to all string-constraint keywords; add non.empty.string (`4091454`)

**What:** New format schema `non.empty.string` (type: string,
minLength: 1). `tests/registry/test_primitive_constraints.py`
extended to cover all forbidden constraint keywords (`pattern`,
`minLength`, `maxLength`, `multipleOf`), not just numeric ones.
Recursion stops at `propertyNames:` (blessed by Typed Maps). Six
fields swapped from `type: string + minLength: 1` to `$ref →
non.empty.string`: four on `relay.actor.config/003` (event / state
names), two on `fis.instance.authorization.event/000` (peer address,
connection handle). The parallel four-field swap on
`relay.actor.config/002` is folded into commit `ab218db` (the example
fix touched the same file). Runtime tightens `str` → `NonEmptyString`
once commit `f2472ba` regenerates.

This commit ships the format schema YAML only; the corresponding
`registry.yaml` entry (and runtime regen + indexes) land in commit
`f2472ba`.

**Why:** The Primitive Constraint Rule already said primitive
constraints must be wrapped in named formats; the test only enforced
the numeric subset. The minLength fields had been shipped with
inline `minLength: 1` — a workaround for not having a "non-empty
string" format word. Adding the format and enforcing the rule for
ALL constraint keywords closes the gap. Runtime tightening means
empty strings, which the old `str` type accepted, now hard-fail at
deserialization. `non.empty.string`'s `created` is back-dated to
2024-12-31 so dep timestamps order correctly against the older
consumer types it now serves (see
`wiki/sema/research/format-created-must-be-real.md` for the follow-up
rule-tightening proposal).

---

## 2026-05-24 — $ref values must be canonical Sema URLs (`372f73f`)

(Commit subject as recorded by git is ` values must be canonical Sema URLs` —
leading space, missing `$ref` prefix — because the shell ate the `$ref`
substring at commit time. Intended subject was "$ref values must be canonical
Sema URLs"; flagged here for accuracy.)

**What:** New `tests/registry/test_ref_values.py`: every `$ref` value
in a type or enum schema SHALL be a canonical Sema schema URL
(`https://schemas.electricity.works/{formats,enums,types}/...`).
`definitions/types/analytics.channel.gt/000.yaml` deleted (had
`$ref: string` — not a valid URL); references to it removed from
`synced.readings.bundle/{001,002}` prose. `src/sema/tools/build_seed_dag.py`
tightened: `normalize_ref` no longer silently passes through non-canonical
refs (`/types/...`, `types/...`, `enums/...` shorthand branches deleted —
no schema used them); the main DAG loop's `if dep is None: continue`
defensive skip replaced with `raise`.

This commit ships the schema file deletion + prose updates + the
tightening + the new test. The matching `registry.yaml` deletion of
`analytics.channel.gt`'s entry, and the indexes regen that follows,
land in commit `f2472ba`.

**Why:** `analytics.channel.gt` was a draft Joe didn't end up using
(user direction: delete rather than fix). The two defensive
fallbacks in `build_seed_dag.py` existed only to tolerate exactly the
kind of malformed `$ref` that analytics.channel.gt had — with the
test now catching them and analytics.channel.gt gone, both
workarounds are dead code. Hard-raise replaces silent-skip so future
schema authors can't reintroduce the pattern by accident.

---

## 2026-05-24 — Fixture broadens coverage (`0802853`)

**What:** `tests/registry/conftest.py` `all_schemas` fixture now
walks `definitions/{formats,enums,types}/` on disk and loads every
schema file directly. Previously loaded only via
`indexes/lookup.yaml`, which filters drafts and keeps only
`latest_version` per type. Fixture keys switched from `title` to
short canonical id derived from `$id` (`bid:000`, `uuid4.str`);
duplicate keys hard-error.

**Why:** Older immutable versions and draft schemas were silently
out of scope under the lookup-based fixture — a regression edit on
either was invisible to the suite. Walking the filesystem brings
every schema file in scope. The keying change ensures failure
messages include the version (e.g., `relay.actor.config:002`
rather than just `relay.actor.config`) so it's obvious which file
broke. This commit lands ahead of the rule-enforcement commits
below it in the changelog because those rules need the broadened
fixture to see all the schemas they're meant to catch.

---

## 2026-05-24 — Retire orig-spec.md (`6decb38`)

**What:** Delete `spec/orig-spec.md` (the pre-hub-and-spoke
monolithic spec, 2006 lines).

**Why:** Bakeoff complete; the hub-and-spoke spec
(`spec/primary.md` + `spec/registry/` + `spec/authoring/`) is the
canonical source. The orig was preserved per `sema/CLAUDE.md` for
transitional reference; that transition is now done. The orig
content lives forever in git history if needed for archaeology;
keeping it in-tree creates dual-source-of-truth drift risk and
~2000 lines of read-burden for anyone scanning `spec/`.


## 2026-05-23 — Dissolve sema/docs: relocate GridWorks context to wiki, merge motivation into README (`f377e76`)

**Why:** With the spec promoted to `sema/spec/`, `sema/docs/` had no
load-bearing job left — orig-spec.md moved to `sema/spec/`, and the
remaining files were either GridWorks-flavored context (wrong repo) or
overlapped with the README. A single-file `docs/` folder is overhead;
the README is THE standalone landing page per wiki convention and the
right home for motivation.

GridWorks-flavored context moved out (wrong repo):

- `scada-layout-concerns.md` (SCADA-side critique of the
  `gw.nolan.layout` word framed in LLM-comprehension terms — concerns
  *about* a Sema word, not the spec) → moved to
  `wiki/gridworks-scada/research/concerns/layout-axiom-complexity.md`
  with light rephrasing (header, attribution, typo fixes).
- `sema-and-domain-protocols.md` (framing on how Sema relates to OpenADR
  and similar) → moved to `wiki/sema/research/sema-and-domain-protocols.md`
  with a status stamp and a one-line "what this is" opener.
- `where-meaning-lives-in-gridworks.md` (GridWorks-architecture position
  paper naming Sema as the semantic authority, written in the first
  person) → moved to `wiki/sema/research/where-meaning-lives-in-gridworks.md`
  with a status stamp; cross-refs in `wiki/gridworks-scada/research/`
  updated to the new path.

Repo-level reshuffles:

- `motivation.md` merged into `README.md` as a new "Why this matters"
  section (the README already covered most of the framing; the unique
  bits — the four-point benefits list and the vision line — fit cleanly
  there). Also fixed a misplaced-bold typo from the original
  (`i**ndependent teams and organizations**` →
  `**independent teams and organizations**`) en route.
- `index.md` deleted: with everything either in `README.md` or in
  `spec/`, the navigation file was pure overhead.
- `docs/` folder deleted entirely.
- `README.md` also fixed a pre-existing broken link to
  `docs/rules_and_guidelines.md#vocabulary-registration-process` →
  `spec/governance.md#vocabulary-registration-process`.
- `sema/CLAUDE.md`: `docs/orig-spec.md` → `spec/orig-spec.md` (you
  moved orig-spec to spec/ between turns).

## 2026-05-23 — Promote sema/spec/ to the top level alongside definitions/ and indexes/ (`bfc7c21`)

**Why:** Primary motivation is to make the spec **digestible for LLMs** —
a 2006-line monolith forces every AI session to skim or partial-load,
making "Read the spec" a wishful directive rather than a real verification
step. Bundles two moves: (1) split `docs/sema-specification.md` into a
hub-and-spoke layout (`spec/primary.md` + `spec/registry/` +
`spec/authoring/` + `spec/governance.md`) so an agent under
`/make-sema-word` can pull the ~200-line spoke for the kind it's touching
and actually load it in full; (2) elevate `spec/` out of `docs/` to sit
beside `definitions/` and `indexes/` because the spec is the canonical
rebuild artifact, not background reading. The split also let us fold
language-neutral runtime upgrade discipline into the spec
(`authoring/type-semantics.md#upgrade-discipline`, replacing lore that had
been hiding in `sema/CLAUDE.md`) and fix two latent issues in the source:
a duplicated Change Process section and the `report v002`
`Version: const "003"` mismatch with its `$id`/title.

## 2026-05-23 — Update regular sema CLAUDE.md (`87cae7c`)

**Why:** Slimmed `sema/CLAUDE.md` to invariants only — dropped stale
`Coding/...` paths, dropped pydantic-emitter lore that doesn't belong on
every sema session, added the regen commands by path
(`scripts/build_indexes.sh`, `scripts/regenerate_runtime.py`), pointed at
`/make-sema-word` for the per-word ritual. Loaded on every sema work session,
so keeping it dense saves tokens and concentrates attention on the MUSTs
that actually bind.

## 2026-05-21 — Add gw / gridworks.header envelope Sema types; fix Dst; regenerate

**Why:** Register the GridWorks application-layer **envelope** as Sema
vocabulary. `gridworks.header/001` (literal) captures the delivery metadata
(`Src`, `Dst`, `MessageType`, `MessageId`, `AckRequired`) exactly as emitted by
the field-deployed gwproto Header wire format; `gw` (versionless) is the
envelope = header + an opaque `Payload` (any registered Sema type, matched by
`TypeName`). These are the types the gridworks-base **codec layer** wraps for
multi-hop traversal (see
`wiki/gridworks-base/executor/codec.md`). Fixed a schema bug — `gridworks.header/001`'s
`Dst` had no `type` (added `type: string`). Also removed an orphaned
`heartbeat_a_000_to_001` upgrade template left behind by the heartbeat change
below (it referenced the deleted v001 and failed two tests). Full suite green.
The header doc records a deliberate v002 evolution path (drop empty-string
sentinels, drop redundant `MessageType`, constrain `Dst`, add instance
provenance / signing).

## 2026-05-21 — heartbeat.a: delete unpublished v001, revert latest_version to 000, document supervisor use (`359f5b5`)

**Why:** An unpublished `heartbeat.a/001` had *deleted* the `MyHex`/`YourLastHex`
pair. That pair is the supervisor-tier liveness/continuity primitive — the names
are **sender-relative** (`MyHex` = sender's fresh token, `YourLastHex` echoes the
peer's last), so one type serves both the supervisor and the supervised actor;
it must not be dropped, and must not be renamed to a role-specific "SuHex."
Pre-publication revise-in-place is sema-legal, so v001 was deleted,
`latest_version` reverted to `000`, and v000's docs improved to state the
supervisor health-monitoring purpose. This is supervisor liveness, distinct from
the cross-party SCADA↔LTN contract heartbeat — see
`wiki/gridworks-scada/research/concerns/liveness-and-sla.md`.
