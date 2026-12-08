# hp-running-onpeak — heat pump power in an on-peak hour

Status: Accepted · Pass 1 · Updated 2026-12-03

> What this is: the port of gwalert's `check_hp_on_during_onpeak`
> (`gridworks-alerts/src/gwalert/alert_generator.py:792`) as
> `HpRunningOnpeak`, reading the tariff the house's layout states.

## gwalert today

Reads `hp-odu-pwr` and `hp-idu-pwr` by name (monobloc list for the
indoor unit), on-peak hours 7 to 11 and 16 to 19 ET on weekdays from a
fixed list (`on_peak_hours`, line 102), a 2-minute grace at the top of
each peak, 1 kW from `v/1000`. Scans the whole 2-hour window and lets
only the first offending hour alert per house. Alias `hp_onpeak_<hour>`.
It paged on Thanksgiving 2026, a tariff holiday with no on-peak, and is
disabled since (line 925): the call is commented out with that reason.

## The port

- **Reads:** the heat pump's power channels and model from the layout,
  the live readings, and the tariff in the layout (`layout.lite` 015,
  `Tariff` a `residential.tou.tariff`): the `OnPeak` rung's windows, the
  holidays, `HolidayObservance` and `HolidayReadAs`. The scada's reader
  is the one to mirror: `gridworks-scada/gw_spaceheat/tou_schedule.py`
  (`holidays_in`, `observed`, `schedule_day`, `period_at`), with its
  tests in `tests/test_tou_schedule.py`.
- **Fires** when power exceeds `hp_on_kw` (1) inside an `OnPeak` window
  past its `onpeak_grace_s` (120); **resolves** when power drops below
  or the window ends. A holiday, observed per the tariff's rule, takes
  the windows of `HolidayReadAs`, so a weekday holiday has none and
  never fires. A house whose stored layout is older than 015 has no
  tariff and the rule leaves it alone.
- **Layout:** a house with no heat pump is absent.
- **Tests:** power in peak fires once per window; power off resolves;
  the grace holds; a weekend never fires; the hour starting 08:00 on
  Thanksgiving 2026 at Keene Road never fires (the hour OPS-726
  reported); a weekday holiday that falls on a weekend fires or not per
  the observance rule; a monobloc reads the outdoor unit only; a 014
  layout is left alone.

## Build status

- 2026-12-03: `HpRunningOnpeakRule` and `tou_schedule.py` written with
  their tests on the alerter's `jm/layout-lite-015` branch; `hp_on_kw` and
  `onpeak_grace_s` in settings; gwalert's detector removed on
  `jm/disable-hp-onpeak`. Awaiting the dev-broker witness.

## Do this next

Witness on the dev broker: a mocked scada under the fleet roots sends a
015 layout with heat pump power channels and a report above `hp_on_kw`
inside an on-peak window on a sped-up clock; the alerter raises one
`HpRunningOnpeak`, the tap pages it once, and the window's end resolves
it. Then add the kind's concern to the executor (Axioms, Clauses,
Bindings, Settings) and deploy with the alerter's 015 change.
