# egauge-energy-channels

Status: Draft · Pass 0 · Updated 2026-12-03 · Linear: OPS-642

**EDD: yes** the verification is a night at elm and a night at spruce
where the journal's `-wh-accum` channels agree with the eGauge's own
cumulative counters read at the start and end of the window, the
contract heartbeats' energy equals the difference of the two counter
readings they name, and the time-weighted integral of the power
channels over the same window is reported beside them so the gap
between the two methods is a number.

> What this is: watt-hour channels read from the eGauge's cumulative
> energy registers, for the heat pump, the circulators and the resistive
> elements, and a transactive energy counter built from them, so a
> contract's, an hour's or a slot's electricity is a difference of two
> meter facts. Scoped first to elm (the heat pump, split out of OPS-628)
> and spruce (the four resistive elements); the change is one scada
> feature and applies to every house with an eGauge.

## Why

Every eGauge in the fleet is configured as a power meter: each channel
is an `egauge.register.config` with Type `f32` and Unit `W`, read by
`egauge_4030__power_meter_driver.read_power_w`, which the driver's
`validate_config` enforces. Energy is then an integral over captured
power, in three places:

- The contract handler (`gw_spaceheat/actors/contract_handler.py`
  `update_energy_usage`) integrates the transactive aggregate with a
  rectangle rule, latest power times elapsed seconds, into a number held
  in process memory, and sends it to the LTN as
  `slow.contract.heartbeat.WattHoursUsed`. This is the energy the
  market will settle against. A contract's first value is an estimate
  (`get_initial_watt_hours`: power times the seconds since `StartS`).
- The hourly table's `hp_kwh_el` is the time-weighted hourly average of
  `hp-idu-pwr` plus `hp-odu-pwr`
  (`gridworks-data/src/gw_data/db/scripts/misc/create_udf_calc_hourly_data.sql`);
  no hourly column exists for the resistive elements.
- `last-hour-dist-energy` integrates thermal power in the derived
  generator (a different quantity, out of scope here).

A power channel is captured on change (spruce's elements post on a
100 W delta against a 4500 W nameplate; the scada polls the meter at
the device type's MinPollPeriodMs) and at each wall-clock multiple of
its CapturePeriodS, so a time-weighted integral of the journal's
readings is a good estimate while readings are flowing: each on/off
edge of an element is placed to within one poll period. Where the
integral is wrong is where the journal has nothing: a scada restart, a
lost link, a journalkeeper outage, a reading dropped between the meter
and the table. Over those gaps the integral assumes the last value
held, and the error is unbounded and invisible. Changes under the async
delta also go unreported until the next CapturePeriodS, a small bias on
a variable-power load such as the heat pump.

The eGauge keeps a cumulative energy register for every physical
register it has, counting through every gap the journal has. The number
exists on the meter and is not read. Reading it makes an hour's energy
a difference of two meter facts, and the integral becomes the check on
the counter rather than the measurement.

Spruce is the concrete case that opened the question (2026-12-03):
hourly resistive electricity for the four elements, `buffer-top-elt-pwr`,
`buffer-bottom-elt-pwr`, `tank1-top-elt-pwr` and `tank1-bottom-elt-pwr`,
which the journal has only as PowerW readings since 2026-01-24 (under
the names `elt-buffer-top-pwr` and so on before the 2026-10-25 layout,
one lineage each by `channel_id`).

## Decisions

Settled 2026-12-03 in a grilling pass.

1. **The reading is the meter's counter.** A `-wh-accum` DataChannel
   reports the eGauge's cumulative register, scaled to watt-hours, with
   no artificial rollover. `SingleReading.Value` is an unbounded
   integer and `readings.value` is bigint; a 4.5 kW element run flat
   out for a year is 39 million Wh. A rollover would add a wrap the
   consumer must detect and make a gap longer than one wrap ambiguous,
   the one case the counter exists to survive.
2. **Reset rule.** A negative difference between two counter readings
   is a meter reset (the eGauge "zero-out data" tool, a replaced meter,
   a reconfigured register). The energy for that interval is the new
   counter value, energy since the reset, a lower bound.
3. **Capture at the wall-clock boundary.** The counter channel has
   CapturePeriodS 300 and no AsyncCaptureDelta. The power meter actor
   already fires the periodic report when the wall clock crosses the
   next multiple of CapturePeriodS (`power_meter.py`
   `should_report_telemetry_reading`), so each counter reading sits
   within one poll of a five-minute boundary; the actor needs no change
   for this.
4. **Two channels per metered node.** `<node>-wh-accum` is the
   DataChannel (the counter, TelemetryName `WattHours`, same AboutNode
   as `<node>-pwr`). `<node>-wh` is the DerivedChannel: the energy in
   the five-minute slot, Strategy `slot-energy`, InputChannelNames
   `[<node>-wh-accum]`, Periodic with EmitPeriodS 300, OutputUnit
   `WattHours`.
5. **A slot reading is stamped at the slot's start.** `<node>-wh` for
   10:00 to 10:05 is emitted just after 10:05 with
   `ScadaReadTimeUnixMs` at 10:00:00, matching the market slot and
   TimescaleDB's `time_bucket`, which labels a bucket by its start. A
   slot missing either boundary reading (boot, gap) emits nothing; an
   absent reading is the signal, and a zero would be a lie. This is a
   new convention: a windowed derived channel is stamped at its
   window's start. Every derived channel today stamps at its input's
   read time or at emission.
6. **The transactive boundary gets its own counter.**
   `transactive-wh-accum` is a DerivedChannel, Strategy `sum`, over the
   `-wh-accum` channels of the nodes the `transactive-power` channel
   meters. A sum of counters is a counter. `transactive-wh` is its slot
   energy, as in 4.
7. **The contract handler reads the counter.** `WattHoursUsed` becomes
   the transactive counter now minus the counter at the contract's
   `StartS`. Contracts start at the top of the hour, a multiple of 300,
   so the start value is a captured boundary reading;
   `get_initial_watt_hours` retires. A scada that boots after `StartS`
   takes the first counter read after it as the start, and the
   heartbeat's energy is a lower bound for that contract; the LTN sees
   this from the start reading's time (8).
8. **The heartbeat names its two meter facts.**
   `slow.contract.heartbeat` 004 adds the transactive counter at the
   contract's start with the time of that reading, and the counter at
   this heartbeat; `WattHoursUsed` equals their difference. The
   persisted heartbeat then holds everything a restart needs, and the
   LTN, and any accounting system after it, has the meter facts behind
   every energy number. What the boundary is made of stays the layout's
   fact: the `transactive-power` channel's inputs, by channel Id.
9. **No hourly SQL change.** `cached_hourly_data` is a hand-kept pivot
   that OPS-630 is moving off column-as-channel, and a new `elt_kwh`
   column would add to that debt. `hp_kwh_el` stays the power integral
   until the hourly functions take the service-channel shape. Hourly
   resistive energy is a journal query on the counter channels: the
   `-wh-accum` difference at the hour boundaries (3600 is a multiple of
   300), with the reset rule from 2. The sum of twelve `-wh` readings
   drops a skipped slot silently, so the counter difference is the
   accounting form and the slot sum the display form.
10. **Order against price-stages.** Heartbeat 003 is committed on sema
    `dev` and vendored on the scada's `jm/price-stages` branch
    (OPS-684), whose own verification is in flight. 004 and the counter
    work follow that merge; nothing in price-stages changes for this.
11. **The journal stays out of production.** The settlement path is
    scada to LTN by heartbeat, and later LTN to MarketMaker by a word
    this design does not write. The journal's `-wh-accum` readings are
    the copy an auditor checks that path against.

## Layout axioms

The layout words (`gw.house0.layout` and its siblings) state the
transactive boundary once, in axiom 6 `TransactivePowerChannel`: exactly
one DerivedChannel with Strategy `transactive-power`, each input a PowerW
DataChannel whose AboutNode has a NameplatePowerW, none disabled. The
energy side gets the same treatment, with AboutNode as the join rather
than a name convention:

- **TransactiveEnergyChannel.** DerivedChannels SHALL contain exactly
  one channel named `transactive-wh-accum`, Strategy `sum`, OutputUnit
  `WattHours`. For each input DataChannel P of the `transactive-power`
  channel there SHALL exist exactly one DataChannel with P's
  AboutNodeName and TelemetryName `WattHours`, and
  `transactive-wh-accum`'s InputChannelNames SHALL be exactly those
  channels. No input SHALL be in DisabledChannelNames.
- **EnergyCounterCapture.** A DataChannel with TelemetryName
  `WattHours` captured by the power meter SHALL have CapturePeriodS 300
  and no AsyncCaptureDelta.
- **SlotEnergyChannel.** For each DataChannel or DerivedChannel C whose
  Name ends in `-wh-accum` there SHALL exist exactly one DerivedChannel
  with Strategy `slot-energy`, InputChannelNames `[C]`, EmissionMethod
  Periodic, EmitPeriodS 300, OutputUnit `WattHours`, named C's name with
  `-accum` removed.

Exact wording, numbering and whether the third axiom reads a name suffix
or a Parameters field are settled in the sema session (`sema-CLAUDE.md`,
spec first with a read receipt).

## The change

Scada:
- Driver: `read_watt_hours` beside `read_power_w`, reading the s64
  cumulative register (four words) and dividing by the config's
  Denominator; `validate_config` accepts the energy shape (Type `s64`,
  the meter's unit, Denominator making watt-hours).
- Power meter actor: dispatch by TelemetryName in the read loop
  (`power_meter.py:194` raises for anything but PowerW today); counter
  channels out of the transactive power aggregate.
- Derived generator: Strategy `slot-energy` (difference of the input
  counter at consecutive clock-aligned boundaries, the period from
  EmitPeriodS, the reading stamped at the slot start; it uses the
  generator's existing period-boundary helper); `transactive-wh-accum`
  through the existing `sum` strategy.
- Contract handler: `WattHoursUsed` from the counter (decisions 7, 8).

Layouts: `-wh-accum` and `-wh` channels beside every eGauge power
channel in `elm_gen.py` and `spruce_gen.py`, the transactive pair, the
axioms above; roll with `roll.sh`.

Words: `egauge.register.config` (Type `s64`, Denominator), the layout
axioms, `slow.contract.heartbeat` 004, and the stamping convention of
decision 5 in `derived.channel.gt` prose beside EmitPeriodS.

Hourly: nothing (decision 9).

## eGauge register facts

Source: eGauge knowledge base, "Modbus output communication"
(`https://kb.egauge.net/en_US/networking-connectivity/modbus-output-communication`,
read 2026-12-03; quote: "34000+(ID*2)", "38000+(ID*4)", "39000+(ID*2)").

- All values are Modbus input registers; the leading 3 in the
  documented addresses is the function-code prefix and is not sent in
  the frame. The driver's `Address` is the address without the prefix.
- Physical register ID n: cumulative value as s64 at 38000 + 4n (driver
  offset 8000 + 4n, four words), cumulative as reduced-precision float at
  34000 + 2n, and "change of physical register value (float)" at 39000 +
  2n, the amount by which the cumulative changed over the previous
  one-second interval.
- The fleet's power channels sit at offsets 9000 + 2n. Spruce's eGauge
  (`BP04165`, `eGauge8499.local`) has IDs 0 to 7 at 9000 to 9014: ID 0 is
  `tank1-top-elt-pwr`, 1 `buffer-top-elt-pwr`, 2 `buffer-bottom-elt-pwr`,
  3 `tank1-bottom-elt-pwr`, 4 `secondary-pump-pwr`, 5 `hp-ctrl-box-pwr`,
  6 `primary-pump-pwr`, 7 `hp-odu-pwr` (`tlayouts/spruce_gen.py`
  `power_meter_channels`). So the power we read today is the one-second
  change of the energy counter, and the counter itself is at 8000 + 4n.
- The per-meter map is on the meter: Settings → Modbus Server, viewable
  or downloadable as CSV. Register IDs are on Settings → Installation.
- Virtual registers are addressed by their position on the Installation
  page and move when that page is edited; the design uses physical
  registers only.
- Byte order: the doc shows a big-endian (ABCD) float; it does not state
  the s64 word order or the cumulative unit. Both are confirmed on the
  meter before the word is written (see Open).

## Verification

1. On the bench (honeysuckle or a meter in hand): read the cumulative
   s64 and the change float for one register over a minute and show that
   the summed changes equal the counter difference, which pins the unit
   and the word order.
2. A night at elm: `hp-odu-wh-accum` differences from the journal
   against the meter's own counter read by hand at the start and end,
   against the time-weighted integral of `hp-odu-pwr`, and against the
   night's contract heartbeats, whose `WattHoursUsed` equals the
   difference of the two counter readings they name.
3. A night at spruce: the same for the four elements, including a night
   with element cycles shorter than the capture period.
4. The slot channels: every `<node>-wh` reading equals the difference
   of the two `-wh-accum` readings at its slot's boundaries, and a
   forced scada restart mid-slot yields one absent slot and no zero.
5. The hour query on `tsdb_tap` (the `-wh-accum` difference at hour
   boundaries) for one spruce element, against the sum of its twelve
   `-wh` slots for the same hours.

## Plan

1. Bench read of the cumulative registers (verification step 1): unit,
   word order, and whether the meter's Modbus map CSV matches the rule.
2. Sema session: `egauge.register.config`, the layout axioms, heartbeat
   004 (after price-stages merges), the stamping convention.
3. Driver and actor: `read_watt_hours`, TelemetryName dispatch,
   `validate_config`.
4. Derived generator: `slot-energy`; contract handler on the counter.
5. Layouts: elm and spruce; roll.
6. Verification steps 2 to 5; the numbers go in the experiments logbook.

Do this next: step 1, the bench read.

## Open

- The cumulative register's unit and the s64 word order (expected
  watt-seconds, ABCD big-endian; confirmed on the meter, not assumed).
- How a consumer tells a reset to a value above the previous read from
  real consumption. A negative difference is the only tell the counter
  gives; a meter swap is recorded in the layout roll.
- `channel.config` prose says CapturePeriodS is "how often SCADA
  reports or emits the channel value"; the power meter aligns it to the
  wall clock. Whether the pico, thermistor and gpio actors do the same,
  and whether the word should say "at each wall-clock multiple", is a
  fleet question for the sema session.
- `last-hour-dist-energy` cleanup, as its own small issue when that code
  is next touched: window from `Parameters` instead of a class constant,
  inputs from `InputChannelNames` instead of a welded tuple, no
  leading-underscore helper names.
- Backfill: the meter's own history can be exported (eGauge CSV) for
  the months before the channels exist; whether that belongs in the
  journal or in an analysis folder is a separate decision.
