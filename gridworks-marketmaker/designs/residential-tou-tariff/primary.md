# Residential time-of-use tariff

Status: Accepted · Pass 1 · Updated 2026-12-03 · Linear: OPS-729

**EDD: yes** on the dev stack, for one tariff holiday (the hour starting
08:00 on Thanksgiving 2026 at Keene Road, the hour OPS-726 reported) and
one weekday that spans an on-peak start: the price service's delivery price for each
hour, the dashboard's on-peak premium and pink bands, and the alerter's
on-peak verdict all come from the tariff the house's layout states, agree
with one another, and match the Versant A-1 sheet line by line; no hour
shows a negative price.

> What this is: the hub of the design for one vocabulary word that states
> a residential time-of-use delivery tariff completely enough that every
> service reads the tariff from it and no service keeps a copy. The
> MarketMaker owns the word, because the tariff is a property of the
> market: a market declares one tariff and its price is the full price for
> every bidder on it. Prior art and the failure modes the word avoids:
> [`../../research/tou-tariff-models.md`](../../research/tou-tariff-models.md).

**▶ Active spoke: [`consumers.md`](consumers.md)**, because the word is
published (sema `ce2ec76`) and the readers are what remains.

Spokes, in order:

1. ✅ DONE [`tariff-word.md`](tariff-word.md), the word: fields, axioms, the
   Versant A-1 instance, and the sema change. Promotion waits on
   Versant's observance answer.
2. **[`consumers.md`](consumers.md)**, the ripple: tlayouts states the tariff
   per house; the scada, the price service, the MarketMaker, the web
   gateway and dashboard, and the alerter read it; the hand copies retire.

## Why

Versant A-1 is hand-coded in two places today, the price service and the
dashboard, and they disagree: the dashboard knows no holidays. At 08:00 on
Thanksgiving 2026 the Keene Road page showed a price of negative $415/MWh,
which no ISO-NE posting for that hour supports (OPS-726). The price
service, which knows the holiday, had priced the hour off-peak with no
on-peak premium; the dashboard, which does not, subtracted the weekday
on-peak premium anyway, and the page went negative. The legacy detector
paged a heat pump for running on-peak on the same holiday for the same
reason. OPS-726 closes when this design's holiday experiment reproduces
that hour with every reader agreeing. The `gw.tou.tariff` 000 word the
layout states today has the on-peak windows and nothing else: no
holidays, no shoulder period, no prices, no revision.

## Decisions

- **One word, one authority.** Windows, periods, seasons, delivery prices,
  holidays and provenance are on the same word under one effective date,
  because Versant revises them together on one sheet. A separate dated
  price word is the fallback if a utility revises prices on their own
  schedule.
- **A new word, `residential.tou.tariff` 000.** The scope is residential
  time-of-use delivery; commercial rates add demand charges and tiers this
  word will never state. `gw.tou.tariff` 000 stays published until its
  readers move, then retires.
- **Periods are an ordered ladder**, an additive enum (`OffPeak`,
  `Shoulder`, `OnPeak` now), each with the utility's printed label.
  Off-peak is every hour no window covers. `OnPeak` is the one rung the
  alerter and the pink bands switch on.
- **Holidays are date rules on the tariff** (`gregorian.holiday`, the
  name stating the calendar), each a name as the utility prints it and a
  fixed month-day or an ordinal weekday of a month, with
  the weekend-observance rule and the day of week a holiday is read as
  stated on the tariff. The vocabulary has no holiday list and names no
  calendar, so it favours no country or religion.
- **No `gw.` prefix** on the new words.
- **The tariff's zone is the house's zone.** No layout word states a
  zone of its own; every reader, the LTN included, takes
  `Tariff.TimezoneStr`. An axiom equating the tariff's zone to a layout
  zone was considered and dropped, since there is no second field to
  equate.
- **Provenance** is the utility, the sheet's effective date and a URL to
  the filed sheet.

## Open

- Whether Versant shifts a weekend holiday, and which way. The sheet says
  "as the same are actually observed in any year"; a call to Versant
  settles it. The answer is a value in the Versant instance, so the word
  publishes without it.
- Whether Versant applies the A-4 daylight-saving window shift to A-1.
- The estimate, agreed with the owner before the work starts.
- A gwbase actor that broadcasts at boot loses the message when its
  peers have not bound their queues yet; rabbit drops it and `send`
  reports nothing. The price actor did this on every fresh start and
  now waits for its channel and a startup delay, as does the weather
  actor (gwpf, gwwf, OPS-729; both verified in the dev-sim pod on
  2026-12-09). The stack-level gap stays: the pod has no readiness
  ordering, so any one-shot boot broadcast from any actor is at risk.
