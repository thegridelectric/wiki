# The consumers

Status: Accepted · Pass 1 · Updated 2026-12-01

> What this is: the spoke for the ripple now that `residential.tou.tariff`
> 000 is in the registry: who writes it, who reads it, and which hand copy
> each reader retires.

## Do this next

Promote the closure in sema, bottom-up: `electric.utility`,
`tou.period`, `holiday.observance`; `gregorian.holiday`, `tou.season`,
`tou.period.schedule`, `tou.delivery.price`; `residential.tou.tariff`;
then `gw.operational.params` 000 and `layout.lite` 015. Promotion does
not wait on Versant: the observance answer sets a value in the Versant
instance, and the enum is additive. Then regenerate the scada and
tlayouts snapshots on `jm/layout-lite-015` (scada `dc684ac9`, tlayouts
`b668535`), the promoted words leaving `staging.allow`, one follow-up
commit each; push and open the two PRs, the scada's with its sculpt
list: a weekday holiday is billed OffPeak or Shoulder, never OnPeak
(`tests/test_tou_schedule.py`); the House0 buffer-only readiness check
runs when an OnPeak window opens within two hours on the tariff, where
the hardcoded 5, 6, 14 and 15 o'clock hours ran it; a stored 014 layout
does not decode as the current word. Then every other reader in the
table below, in the order of "Order".

## Who writes it

tlayouts states the tariff in every house's operational params, from one
Versant A-1 instance shared by the houses on that rate, and the scada
sends it in `layout.lite` 015.

## Who reads it, and what retires

| reader | snapshot today | reads | retires |
|---|---|---|---|
| tlayouts | `residential.tou.tariff` 000 (`b668535`); staging allowed | writes `VERSANT_A1_HOME_ECO_BONUS` (`tlayouts/tariffs.py`), one instance shared by the houses on that rate | done: the windows-only `TariffSpec` |
| scada | `layout.lite` 015 (`dc684ac9`); staging allowed | `tou_schedule.py`: the period a moment is billed in, the next window of a period | done: the days-of-week-only test and the House0 machine's hardcoded hours |
| LTN (in scada) | the scada's snapshot | `Tariff.TimezoneStr` from the operational params | done, `8d2a39c7` |
| gridworks-ltn (gwbase port) | `layout.lite` 013, `gw.operational.params` 000; staging allowed | 015 and the new `Tariff` | nothing; it reads the scada's |
| journalkeeper | `layout.lite` 001 to 014; published only | 015, to journal the row every other reader is served from | nothing |
| price service | none of these words; `gwpf/tariff.py` is the hand copy | periods, seasons, delivery prices, holidays, from a `residential.tou.tariff` instance | `gwpf/tariff.py` |
| MarketMaker | none | the tariff its market declares, by `TariffAlias` | its own copy of the prices |
| web gateway and api | `layout.lite` 013 and 014 (gateway), 011 to 014 (api); published only | `layout.lite` 015, through `gw.house.summary` 004 | the gateway's 013 and the api's 011 to 013, as the fleet moves |
| dashboard | `layout.lite` 014 zod twin | periods for the pink bands; delivery prices for the per-hour premium | `ON_PEAK_DELIVERY_PREMIUM_USD_MWH` and the weekday-only `onPeakSpans` |
| alerter | `layout.lite` bare, the latest published | `OnPeak` windows and holidays from the stored layout | the legacy detector's `check_hp_on_during_onpeak` (OPS-602) |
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
3. **One reader of the word.** `tou-tariff.ts` gains a period lookup
   that implements "Reading the word" in `tariff-word.md`: resolve the
   year's holidays from the rules, shift by `HolidayObservance`, read a
   holiday as `HolidayReadAs`, pick the season by month-day and the period
   by window, default `OffPeak`. The premium an hour subtracts is that
   season's delivery price for its period minus the same season's
   `OffPeak` price, so a holiday hour subtracts nothing. The constant and
   the weekday-only `onPeakSpans` and `onPeakStepMask` retire; the bands
   and the FLO bars switch on the `OnPeak` rung alone. The x-axis zone
   follows `Tariff.TimezoneStr`.
4. **Tests.** `tou-tariff.test.ts` gains the hour starting 08:00 on
   Thanksgiving 2026 (no premium, no band) and a weekday hour that spans
   an on-peak start; a `layout.lite` 015 fixture joins
   `src/sema/__tests__/fixtures/`. There are no component tests for the
   price plot today; the hour-level tests on the reader are the pin.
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
