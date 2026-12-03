# How software states a time-of-use tariff: a survey

Status: Draft · Pass 0 · Updated 2026-11-29

What this is: a web survey of how rate databases, demand-response
protocols, commercial rate engines and home-energy tools represent a
retail time-of-use tariff, made before shaping a tariff word that the
controller, the price service, the alerter and the dashboard all read.
This is research and is not normative. Each claim cites the page read;
two rest on search snippets and say so. The Versant A-1 facts are in
`regulatory/versant/tariffs.md`.

## The question

A heat pump house on a transactive price needs to know, from one source,
when each tariff period binds, what each period's delivery price is, which
days are holidays and how a holiday is read, and which revision of which
sheet all of that came from. The survey asks who else states those facts
in data, and what breaks when they do not.

## Rate databases and the tools on them

**OpenEI Utility Rate Database (URDB).** Time-of-use is two 12x24 arrays,
`energyweekdayschedule` and `energyweekendschedule`, one period index per
hour and one row per month, plus `energyratestructure` giving a price per
period and tier. Seasons exist only as the monthly rows. The API
documentation never mentions holidays, and the schedule names no timezone
or daylight-saving rule. Revisions are separate records with `startdate`,
`enddate`, `supercedes` ("The label of the rate this rate supercedes"),
`approved` and `source` ("A link directly to the rate sheet").
https://openei.org/services/doc/rest/util_rates/?version=7

A third-party guide to the URDB JSON also says nothing about holidays.
https://switchbox-data.github.io/tariff_fetch/providers/nrel/urdb-json-structure

**NREL SAM.** A staff reply from 2012 on holiday pricing: "it would need
to know specifically when the holidays occur". Nothing was built.
https://sam.nlr.gov/forum/forum-general/120-tod-pricing-holidays.html

**EPRI DER-VET.** "Holidays are currently not considered in the tariff
format."
https://storagewiki.epri.com/index.php/DER_VET_User_Guide/Inputs/Tariff_File_Inputs

No evidence was found that REopt or PVWatts do better.

## OpenADR 3

"A tariff is a type of program." The program has tariff metadata ("name
of retailer, name of tariff, effective date") and "periodic events that
contain pricing intervals." The server works out the calendar and sends
concrete price intervals, so holidays never cross the wire.
https://calflexhub.lbl.gov/wp-content/uploads/sites/41/2024/08/Transforming-demand-response-using-OpenADR-3.0.pdf

A program's `program_descriptions` field is a list of URLs, the
protocol's only provenance hook. https://oadr3.hexdocs.pm/oadr3/schema.html

No rule resolves overlapping events; the Alliance advises event
priorities, for example an emergency event "during an ongoing time-of-use
event".
https://www.openadr.org/assets/OpenADR%203%20and%20DER%20Management_v1.0.pdf

OpenADR 2.0b was not checked.

## Commercial rate engines and home-energy tools

**Arcadia (formerly Genability)**, the richest model found. Each
time-of-use definition has a `calendarId`, and an `isDynamic` flag marks
calendars whose dates change each year. Period labels include `ON_PEAK`,
`PARTIAL_PEAK`, `OFF_PEAK` and `CRITICAL_PEAK`.
https://docs.arcadia.com/v2022-12-21-Switch/reference/time-of-uses-api

Holiday calendars belong to a utility. Each event is `FIXED_DATE`,
`FLOATING_DATE` (nth weekday), `EASTER_DATE` or `MANUAL`
("non-deterministic"). An `adjustment` field is undocumented, so how
weekend observance is handled is unclear.
https://docs.arcadia.com/v2022-12-21-Switch/reference/calendars-api

From search snippets only: `masterTariffId` stays the same across
revisions, `tariffId` changes with each one, and each revision has
`effectiveDate` and `endDate`.

**Octopus Energy.** A tariff version is a date in the product code
(`GO-VAR-22-10-14`) plus `available_from`. Go's cheap window appears only
in a free-text description ("00:30 - 05:30 every night"). No holiday
field, no terms URL.
https://api.octopus.energy/v1/products/GO-VAR-22-10-14/

**Tesla Fleet API.** Seasons and periods must cover the year and the week
with no overlaps and no gaps, with a price per period. No holiday field,
no version field.
https://developer.tesla.com/docs/fleet-api/endpoints/energy

**Home Assistant.** A read-only national holiday calendar from the
`holidays` library. https://www.home-assistant.io/integrations/holiday
In a community setup for Ontario time-of-use rates, one user accepts
being wrong because the calendar lacks Civic Holiday; another removed
Easter Monday and Truth and Reconciliation Day.
https://community.home-assistant.io/t/sharing-how-to-adding-ontario-hydro-electricity-time-of-use-rates-to-home-assistant/807084

Not reached: UtilityAPI, WattBuy, Enphase, SolarEdge, Nordpool, Tibber.

## Transactive and demand-response precedents

In the Olympic Peninsula project, customers chose among "a transactive
real-time price, a time-of-use rate with critical peak pricing, and a
traditional flat rate". The project page does not describe how the
time-of-use rate was encoded.
https://www.pnnl.gov/projects/transactive-energy-program/gridwise-olympic-peninsula-demonstration

No account was found of how AEP gridSMART, the Pacific Northwest Smart
Grid Demonstration, the ARENA trials or Octopus flexibility programs
handled holidays or mid-program tariff changes. Evidence here is thin.

## Failure modes seen

- **Different holiday lists for the same country.** PG&E's time-of-use
  holidays leave out MLK Day, Juneteenth and Columbus Day
  (https://www.pge.com/tariffs/toudates.shtml). SMUD includes all eleven
  federal holidays
  (https://smud.org/Rate-Information/Residential-rates/Time-of-Day-5-8pm-Rate/Rate-details).
  Contract definitions of NERC holidays list six days, one variant adding
  "such additional off-peak days as published by NERC"
  (https://www.lawinsider.com/dictionary/nerc-holiday). Versant's A-1
  names ten, with "as the same are actually observed in any year".
- **Different weekend observance for the same holiday.** PG&E moves a
  Sunday holiday to Monday and gives a Saturday holiday no weekday. NERC
  does the same. Federal rules move Saturday to Friday and Sunday to
  Monday (https://www.opm.gov/policy-data-oversight/pay-leave/federal-holidays/).
  SMUD does not move fixed-date holidays at all. Software that hard-codes
  the federal rule is wrong for two of the three.
- **No timezone on the schedule.** URDB names none, and both of its date
  fields are UTC timestamps.
- **The utility web page is a weak source link.** Versant's rate pages
  came back as placeholder text to the fetcher. The filed tariff at the
  Maine PUC, or the utility's tariff PDF, is the durable reference.
- **Two copies of one tariff.** Not from the survey: GridWorks's own
  price service and dashboard each hand-coded Versant A-1, the dashboard
  without the holidays, and on Thanksgiving 2026 the dashboard subtracted
  an on-peak premium the price service had not added, showing negative
  prices (OPS-726). None of the surveyed systems is also the consumer of
  its tariff data, so none addresses this.

## Periods with prices versus on-peak-only windows

Periods that cover the whole week, each with a price per season, is the
norm: URDB, Arcadia, Tesla and the SMUD and PG&E sheets all do it.
On-peak-only windows appear only in hand-built Home Assistant setups.
Period labels vary (shoulder, partial-peak, mid-peak for the middle tier;
super off-peak below off-peak; critical peak above on-peak) but every
tariff seen is an ordered ladder.

The cost of prices in the tariff record: prices change more often than
windows. URDB makes a whole new revision record. OpenADR separates the
two: the program has the metadata, events have the prices. Versant
revises prices and windows together on one sheet with one effective date.

## What works and what fails

Works: periods covering the whole week, checked for no gaps and no
overlaps (Tesla); holiday calendars owned by the utility with explicit
date rules (Arcadia); a stable tariff identity plus per-revision effective
and end dates (Arcadia, URDB `supercedes`); concrete price intervals sent
to devices (OpenADR 3).

Fails: no holiday support (URDB, SAM, DER-VET, Tesla, Octopus); a national
holiday library standing in for the utility's list (Home Assistant);
unstated weekend-observance rules (Arcadia's `adjustment`); windows in free
text (Octopus); no timezone on schedules (URDB).

## Takeaways for the GridWorks word

- Holidays as date rules listed on the tariff, each a name plus a fixed
  month and day or an ordinal weekday of a month, with the
  weekend-observance rule stated on the tariff as its own enum. A named
  enum per utility hides the observance rule, and a dated list goes stale
  every year.
- Named periods as an ordered ladder, additive, with the utility's own
  printed label beside the rung. Off-peak is every hour no window covers.
- Seasons as month ranges and one delivery price per season and period, on
  the same word as the windows under one effective date, since Versant
  revises both together. Split into a dated price word only when a utility
  forces it.
- Provenance: a stable alias, the sheet's effective date, a URL to the
  filed sheet. An end date or superseded-by link is cheap to add later.
- Wall-clock windows with the IANA timezone, so daylight saving resolves
  locally.
- The gain no surveyed system has: one word read by the controller, the
  price service, the alerter and the dashboard, so the two-copies failure
  cannot recur.
