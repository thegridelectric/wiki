# The consumers

Status: Accepted · Pass 1 · Updated 2026-12-08

> What this is: the spoke for the ripple now that `residential.tou.tariff`
> 000 is in the registry: who writes it, who reads it, and which hand copy
> each reader retires.

## Do this next

**The price service's reader is next** (the "Order" table below). The
dashboard's dev run is done: on 2026-12-07 the page drew elm's
Thanksgiving window from the tariff the layout states, with no band
and no negative hour on the holiday and bands at 07-12 and 16-20 on the
weekdays around it (`experiments/2026-12-07-tou-tariff-dashboard/`).
The dev-sim pod serves all four sim houses as `layout.lite` 015 with
the Versant instance, and elm1's price panel drew Tuesday's two bands
from it with no negative hour, once the price actor's boot broadcast
reached the journal (the fix and the finding are in the same
experiment folder). Two things the run left:

- The bar's "axis title in the tariff's zone" is not met: no plot has a
  time axis title, and the branch sets one only on the FLO horizon
  panels when asked (`src/visualizer/plot-configs.ts:552`). Decide
  whether the price plot gets the title or the bar names the tick zone.
- `src/_util/newYorkTime.ts` still exports a New York constant with
  eleven readers outside the visualizer (the morning report, the
  exports). Out of this design's scope unless the bar says every page.

The full bar (price service and alerter agreeing with the page) waits
on the price service's reader.

The closure, `layout.lite` 015 and `gw.house.summary` 004 are published
(sema `53cc1c3`, on `dev`). `gw.operational.params` 000 stays staging:
its closure has staging words of its own, and its only reader allows
staging. The observance answer from Versant sets a value in the Versant
instance, and the enum is additive, so nothing waits on it. The readers
go first, in this order, each on its `jm/layout-lite-015` branch:
journalkeeper, alerter, web backend, web frontend, then experiments.
The alerter's commit waits for `HpRunningOnpeak`, the port of gwalert's
on-peak detector with the tariff's holidays, on the same branch (the
detector-port design under OPS-602 has the spoke);
the LTN port's regen is on `jm/hello-world`. Last, push
`jm/layout-lite-015` in scada (`41f678c9`) and tlayouts (`b04997e`) and
open the two PRs, the scada's with its sculpt list: a weekday holiday
is billed OffPeak or Shoulder, never OnPeak
(`tests/test_tou_schedule.py`); the House0 buffer-only machine asks
`tou_schedule.next_window` for the next OnPeak window; a stored 014
layout does not decode as the current word. **TODO before the scada PR
merges:** the derived generator still states tariff hours by hand: the
morning, midday and afternoon energy buckets at 7 to 11, 12 to 15 and
16 to 19 o'clock and the weekday-and-hour test that starts the
onpeak preparation
(`gw_spaceheat/actors/derived_generator.py:1155-1184`). Each reads the
tariff's OnPeak windows through `tou_schedule`; the scada states no
tariff hour in any form. Then every other reader in the table below,
in the order of "Order".

## Who writes it

tlayouts states the tariff in every house's operational params, from one
Versant A-1 instance shared by the houses on that rate, and the scada
sends it in `layout.lite` 015.

## Who reads it, and what retires

| reader | snapshot today | reads | retires |
|---|---|---|---|
| tlayouts | `residential.tou.tariff` 000 (`b04997e`), published | writes `VERSANT_A1_HOME_ECO_BONUS` (`tlayouts/tariffs.py`), one instance shared by the houses on that rate | done: the windows-only `TariffSpec` |
| scada | `layout.lite` 015 (`41f678c9`), published | `tou_schedule.py`: the period a moment is billed in, the next window of a period | done: the days-of-week-only test and the House0 machine's hardcoded hours |
| LTN (in scada) | the scada's snapshot | `Tariff.TimezoneStr` from the operational params | done, `8d2a39c7` |
| gridworks-ltn (gwbase port) | `layout.lite` 015 (`jm/hello-world`), `gw.operational.params` 000; staging allowed | `Tariff.TimezoneStr` from the operational params, as the scada LTN does | the `timezone_str` setting; its FLO request also lags the in-place edits of `heating.curve` and `cop.curve` |
| journalkeeper | `layout.lite` 001 to 015 (`jm/layout-lite-015`); published only | the row every other reader is served from | nothing |
| price service | none of these words; `gwpf/tariff.py` is the hand copy | periods, seasons, delivery prices, holidays, from a `residential.tou.tariff` instance | `gwpf/tariff.py` |
| MarketMaker | none | the tariff its market declares, by `TariffAlias` | its own copy of the prices |
| web gateway and api | `layout.lite` 014 and 015 (gateway), 001 to 015 (api), `gw.house.summary` 004 (`jm/layout-lite-015`); published only | the gateway's pair is the version the fleet sends and the one coming | the api's 011 to 013, as the fleet moves |
| dashboard | hand-written zod twins of `layout.lite` 015 and 014, `residential.tou.tariff` and its closure, `gw.house.summary` 004 and 003 (`jm/layout-lite-015`) | `tou-tariff.ts`: the period, season and delivery premium of an hour, with holidays; `OnPeak` spans for the pink bands and the FLO bars; `Tariff.TimezoneStr` as every plot's time axis zone | done: the $530 constant and the weekday-only spans; the fleet fallback route (now `residential.tou.tariff`) when every house sends 015 |
| alerter | `layout.lite` 014 and 015 (`jm/layout-lite-015`), the two latest published, so a fleet in transition reads whole | `OnPeak` windows and holidays from the stored layout | the legacy detector's `check_hp_on_during_onpeak` (OPS-602) |
| experiments | `layout.lite` 004 to 013, already behind the fleet | 014 and 015 | nothing |
| terminalasset | the hardware-layout words only, no `layout.lite`, no operational params | unaffected | nothing |

## The dashboard, and the negative price (OPS-726)

What the page does today. The house summary brings the layout as
`layout.lite` 014, whose `Tariff` is `gw.tou.tariff` 000: a zone and the
on-peak windows, no prices and no holidays
(`gridworks-web-frontend/src/sema/types/LayoutLite.ts:24`). When the
layout is older the page falls back to a fleet tariff the backend
hand-codes (`gridworks-web-backend/api/v2/routers/tou_tariff.py:19-35`).
The forecast and the cleared prices both arrive from the price service
with delivery included. To draw the flat series the page subtracts one
constant, `ON_PEAK_DELIVERY_PREMIUM_USD_MWH = 530`
(`src/visualizer/tou-tariff.ts:90`), on every hour whose weekday and
wall clock fall in an on-peak window. On Thanksgiving the price service
priced 08:00 at off-peak delivery, the page subtracted 530 anyway, and
the result went below zero. The pink bands, the FLO plot and the FLO
horizon bars use the same weekday-only test. The x-axis zone is a second
hand copy, `America/New_York` in `src/visualizer/plot-configs.ts:521`.

The plan, in order:

1. **Backend accepts 015, after promotion.** `gw.house.summary` 003 is
   published and its `Layout` is a `oneOf` over `layout.lite` 011 to 014,
   so 015 takes `gw.house.summary` 004. The api and the gateway vendor
   published words only (`api/sema_seed_request.yaml`,
   `gateway/sema_seed_request.yaml`), so neither can read 015 until the
   closure promotes, which waits on Versant's observance answer. At that
   point the gateway's `layout.lite` versions move to 014 and 015, the
   api adds 015 and `gw.house.summary` 004, and the summary route decodes
   015 (`api/v2/routers/installation_summaries.py:163-175` nulls it
   today). The fleet fallback route serves a `residential.tou.tariff`
   instance in the interim, so the page reads one word whether a house
   sends 014 or 015, and retires when every house sends 015.
2. **Frontend twins.** Hand-written zod schemas for
   `residential.tou.tariff` 000, its enums and supporting types, and
   `layout.lite` 015 in `src/sema/types/`, to the style the generator
   will produce; `AnyLayoutLite` admits 015 and 014 moves to
   `old_versions/`.
3. **One reader of the word** (done, `jm/layout-lite-015`).
   `tou-tariff.ts` implements "Reading the word" in `tariff-word.md`:
   resolve the year's holidays from the rules (ordinal 5 is the month's
   last such weekday), shift by `HolidayObservance`, read a holiday as
   `HolidayReadAs`, pick the season by month-day and the period by
   window, default `OffPeak`. The premium an hour subtracts is that
   season's delivery price for its period minus the same season's
   `OffPeak` price. Under the Versant instance a holiday reads as Sunday,
   so its daytime hours subtract the shoulder premium ($5.87/MWh) and
   its night hours nothing; no holiday hour is on-peak. The constant and
   the weekday-only spans are gone; the bands and the FLO bars switch on
   the `OnPeak` rung alone. Every plot's time axis zone is
   `Tariff.TimezoneStr`, New York until the tariff arrives.
4. **Tests** (done). `tou-tariff.test.ts` runs on the registry's Versant
   instance: 08:00 on Thanksgiving 2026 (shoulder premium, no band),
   Veterans Day, Memorial Day in a four- and a five-Monday May, the
   season wrap at the year end, a weekend day, a weekday hour that spans
   an on-peak start. There are no component tests for the price plot;
   the hour-level tests on the reader are the pin.
5. **The experiment** in the hub runs on the dev stack with the price
   service and the page on the same tariff and closes OPS-726.

## One zone for the house

The tariff's zone is the house's zone. The scada and every node actor
already read `self.ops.Tariff.TimezoneStr` and nothing else
(`gridworks-scada/gw_spaceheat/actors/scada.py:214`,
`actors/sh_node_actor.py:63`); no layout word states a zone of its own,
and none will. The LTN is the one reader with a second source: its
settings default `America/New_York` (`actors/ltn/config.py:46`), read
in `actors/ltn/ltn.py:195` and `actors/ltn/contract_handler.py:58`, plus
two literals (`actors/ltn/ltn.py:531`, the saved-event filename, and
`actors/ltn/dashboard/display/displays.py:54`, the dashboard title).
The LTN already has the operational params as `self.ops`, so it reads
the zone from `self.ops.Tariff.TimezoneStr` like the scada, and the
setting, the env line and the literals retire. Hourly contract timing,
the FLO request and the saved-event names then follow the house's
tariff. A test pins the LTN's zone to the tariff's on a fixture whose
tariff names a zone other than New York.

## Order

The journalkeeper, the gateway and the api hold published words only,
so the closure promotes before any house sends 015, or all three drop
the layout and the dashboard loses the house.

1. The closure promotes. The scada and tlayouts snapshots regenerate on
   their branches and the PRs open.
2. `gridworks-ltn`, the journalkeeper, the gateway, the api with
   `gw.house.summary` 004, the alerter and the experiments snapshots
   regenerate and deploy.
3. The houses roll to 015, by `roll.sh`, house by house; the price
   service and the MarketMaker take the Versant instance in the same
   sitting, since the market's price and the forecast must agree.
4. The dashboard reader; the alerter's detector last, under OPS-602.
5. Versant's observance answer sets `HolidayObservance` in
   `tlayouts/tariffs.py`, and the houses roll again.
