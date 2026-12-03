# The tariff word

Status: Accepted · Pass 1 · Updated 2026-12-01

> What this is: the spoke that defines `residential.tou.tariff` 000 and
> its supporting enums and formats, with the Versant A-1 instance, and
> plans the sema change. Field and axiom names are proposals until this
> spoke is Accepted; the registry is the authority once the words exist.

## Do this next

The sema change is committed (f127e90) and the active spoke is
`consumers.md`, which holds the promotion. Versant's answer on weekend
observance sets `HolidayObservance` in the instance when it comes.

## Supporting vocabulary

No word takes a `gw.` prefix: the registry's first segment confers
nothing, and `latest.price` and `layout.lite` already go without.

| word | kind | content |
|---|---|---|
| `iso.date` | format | a calendar date, `YYYY-MM-DD` |
| `https.url` | format | an `https://` URL, scheme and no whitespace checked, nothing about reachability |
| `month.day` | format | a day of the year, `MM-DD`, for season bounds and fixed-date holidays |
| `month.number` | format | a month of the year, integer 1 to 12 |
| `month.weekday.ordinal` | format | which occurrence of a weekday in a month, integer 1 to 5; 5 names the last occurrence, whether it is the fourth or the fifth. The format's description states this with the Memorial Day example |
| `electric.utility` 000 | enum | `Unknown`, `Versant`; additive |
| `tou.period` 000 | enum | the ladder: `Unknown`, `OffPeak`, `Shoulder`, `OnPeak`; additive (`SuperOffPeak`, `CriticalPeak` when a tariff needs them). A utility's printed label maps to the rung it occupies: partial-peak and mid-peak are `Shoulder` |
| `holiday.observance` 000 | enum | `Unknown`, `NoShift`, `SundayToMonday`, `SaturdayToFridaySundayToMonday`; each value names the mechanism, and the set is additive (`None` is a Python keyword, so the runtime cannot spell it as a member) |
| `gregorian.holiday` 000 | type | a holiday rule on the Gregorian calendar, which the name states. `Name` (string, as the utility prints it), and one of two forms: `MonthDay` (month.day) for a fixed date, or `Month` (month.number), `Weekday` (day.of.week) and `Ordinal` (month.weekday.ordinal) for an ordinal weekday. Axiom: exactly one form is present, and the ordinal form is all three fields or none. The description gives one example of each form |
| `tou.season` 000 | type | `Name` (string), `Start` and `End` (month.day, inclusive, may wrap the year) |
| `tou.period.schedule` 000 | type | `Period` (tou.period), `UtilityLabel` (string, the sheet's own name for it), `Windows` (gw.tou.window 000 list; empty for `OffPeak`) |
| `tou.delivery.price` 000 | type | `Season` (string, a season `Name`), `Period` (tou.period), `UsdPerMwh` (positive.float, total delivery) |

`gw.tou.window` 000 is reused as is: a same-day wall-clock interval on a
set of weekdays.

A holiday is a date the utility bills as `HolidayReadAs`, and its name is
whatever the sheet prints; the vocabulary has no list of holidays and
favours no country or religion. The word's name states the calendar its
two rule forms are read on. A tariff with a lunar-calendar holiday gets a
sibling word (`lunar.holiday`) and `Holidays` widens to a discriminated
union, when one appears.

## `residential.tou.tariff` 000

| field | type | meaning |
|---|---|---|
| `Alias` | left.right.dot | the tariff's stable identifier, utility first (`versant.a1.home.eco.bonus`) |
| `DisplayName` | string | the rate's name as the utility publishes it |
| `Utility` | electric.utility | the utility whose sheet this is |
| `EffectiveDate` | iso.date | the date the sheet took effect; fixes the revision |
| `SourceUrl` | https.url | a URL that serves the filed sheet |
| `TimezoneStr` | iana.timezone.str | the zone whose wall clock the windows are read in |
| `Seasons` | tou.season list | the seasons the prices vary by; one season named for the whole year when they do not |
| `Periods` | tou.period.schedule list | one entry per rung the tariff uses, each with its windows |
| `DeliveryPrices` | tou.delivery.price list | one entry per season and period |
| `Holidays` | gregorian.holiday list | the days the sheet names |
| `HolidayObservance` | holiday.observance | how a holiday that falls on a weekend moves |
| `HolidayReadAs` | day.of.week | the day of the week a holiday takes the schedule of (`Sunday` for Versant) |

Axioms:

1. **PerDayWindowNonOverlap.** For each day of the week, the windows of
   all periods whose `Days` include that day do not overlap.
2. **OffPeakHasNoWindows.** The `OffPeak` entry, if present, has no
   windows; it is every hour no other window covers.
3. **OnePeriodPerRung.** No rung appears twice in `Periods`.
4. **SeasonsCoverTheYear.** The seasons tile the year with no gap and no
   overlap.
5. **PricesComplete.** `DeliveryPrices` has exactly one entry for every
   season in `Seasons` and every period in `Periods`, and no entry names
   a season or period outside them.
6. **NoDuplicateHolidays.** No two holidays resolve to the same day in any
   year.
7. **AliasNamesTheUtility.** The first segment of `Alias` is `Utility`
   lowercased.

Settled: the shoulder is a rung of its own, because the sheet has three
periods and the price service prices all three; the controller switches
on `OnPeak` alone. A holiday is read as a day of the week, because
Versant and every sheet in the survey read a holiday as a weekend day; a
period list for holidays is the fallback. Seasons stay on the word: one
instance per sheet revision mirrors the sheet, the price service holds
both seasons' prices across a boundary anyway, and a season switch by
rolling instances would put houses and services on different instances
twice a year. Stale sheets are caught by a check on `EffectiveDate` and
`SourceUrl`, not by the word's shape.

## Reading the word

The hour starting at local wall-clock `t` is in the period whose window
covers `t` on the day `t` falls on, where a holiday takes the windows of
`HolidayReadAs`, and in `OffPeak` when none does. A holiday is a rule
resolved in `t`'s year, shifted by `HolidayObservance`. The season is the
one whose bounds contain `t`'s month-day. The delivery price is the
`DeliveryPrices` entry for that season and period. The on-peak premium
the dashboard subtracts is that price minus the off-peak price for the
same season, so a holiday hour subtracts nothing.

## The Versant A-1 instance

From page 6.1.1 Seventeenth Revision and page 6.1.2 Third Revision,
effective 2026-07-01 (`regulatory/versant/tariffs.md`):

- Seasons, named as the sheet names them: `Winter` 11-01 to 02-29,
  `Non-Winter` 03-01 to 10-31. An `End` of 02-29 is the last day of
  February in every year, so the pair tiles both a leap year and a common
  year.
- Periods: `OnPeak` 07:00-12:00 and 16:00-20:00 Monday to Friday;
  `Shoulder` 12:00-16:00 Monday to Friday and 07:00-20:00 Saturday and
  Sunday; `OffPeak` no windows.
- Delivery prices, USD/MWh: on-peak 588.532 winter, 574.178 summer;
  shoulder 64.429; off-peak 58.556, both seasons.
- Holidays: New Year's Day 01-01; Washington's Birthday February, Monday,
  3; Patriot's Day April, Monday, 3; Memorial Day May, Monday, 5;
  Independence Day 07-04; Labor Day September, Monday, 1; Columbus Day
  October, Monday, 2; Veterans Day 11-11; Thanksgiving Day November,
  Thursday, 4; Christmas Day 12-25.
- `HolidayObservance`: `Unknown` until Versant answers, see the hub.
  `HolidayReadAs`: `Sunday`.

## The sema change

One cluster on `jm/tariff-holidays`, after this spoke is Accepted:

1. The five formats, the three enums and the four supporting types, all
   staging, in dependency order.
2. `residential.tou.tariff` 000, staging, with the axiom template and the
   Versant example.
3. `layout.lite` 015 and `gw.operational.params` 000 (staging, in place)
   point `Tariff` at the new word. The 014 to 015 upgrade refuses with
   `UpgradeRequiresContext`, since a 000 tariff has no prices, dates or
   holidays to upgrade from; the fleet sends 015 from tlayouts.
4. Regenerate, build indexes, the runtime tests for every axiom clause,
   `ci.sh`.
5. Promote the closure once Versant answers the observance question.
