# The bridge meter

Status: Draft · Pass 0 · Updated 2026-12-09

> What this is: the first step of boundary-meter. A bought class 0.2
> meter beside the voltage beacon settles with the ISO for the houses
> that come before our own meter is listed. This spoke picks it, verifies
> its class, and gets our box reading it.

## Do this next

Verify the Acuvim II's class: its datasheet says ANSI C12.20 class 0.1
and its product page says 0.2 in places, with no lab named. Ask
Accuenergy for the test report and the lab. At the same time price the
set: the meter, the AXM-WEB2 module (MQTT, HTTPS push, 1 s logging), and
two C57.13 class 0.3 solid-core CTs from a third party (Eaton S060-201
or EIG LV-CT-120), since Accuenergy's own solid-core CTs are rated to
IEC 61869-2 and not C57.13.

## Then

- Confirm the 2-element 3-wire single-phase wiring covers both 120 V
  legs and the 240 V heat pump feeder in one register set.
- Ask ISO New England participant support or the Assigned Meter Reader
  what evidence they want for a class 0.2 claim on a non-utility meter,
  before buying.
- A reader on our box: MQTT from the WEB2 into the scada's power meter
  actor pattern (`gridworks-scada/gw_spaceheat/actors/power_meter.py`),
  readings as sema `power.watts` and the cumulative registers for
  energy.
- Fallbacks if the Acuvim fails verification: the Elkor WattsOn-Mark II
  (class 0.2 certified, UL E250395, 100 ms HTTP POST), then the EIG
  Shark 250 (class 0.1, UL E250818, Modbus polled at 5 s)
  (`../../hardware/existing-meters.md` "When the utility lets us choose").

## Email to Accuenergy

Draft for the class question. Send from the GridWorks address; the reply
and the test report go in this folder.

Subject: Acuvim II accuracy class evidence for ANSI C12.20

Hello,

I am specifying a revenue meter for single-phase residential heat pump
installations in Maine that will settle energy with ISO New England
through a demand response aggregator. ISO New England's OP-18 Appendix C
asks for a class 0.2 meter under ANSI C12.20 with class 0.3 instrument
transformers for energy billing.

I am considering the Acuvim II with the AXM-WEB2 module. Your datasheet
states ANSI C12.20 class 0.1 and the product page states class 0.2 in
places. Before I order, could you send:

1. The ANSI C12.20 test report for the Acuvim II, with the accuracy class
   it certifies and the laboratory that ran the test.
2. Whether the certification covers the 333 mV CT input, the 5 A input,
   or both, and the CTs it was tested with.
3. Whether you have a C57.13 class 0.3 solid-core CT in the 100 A to
   200 A range, or a recommended third-party CT for a C12.20 install.
4. Confirmation that the 1LL 2CT wiring mode covers a 120/240 V
   split-phase service with both legs and a 240 V feeder in one set of
   registers.
5. Current pricing and lead time for the Acuvim II, the AXM-WEB2, and
   the CTs, for an initial order of one set and then roughly one set a
   month.

Thank you,

Jessica Millar
GridWorks

## Shopping list

One set per house, priced from the vendor pages read on 2026-11-22;
confirm on quote.

| Item | Qty | Note | Price seen |
|---|---|---|---|
| Accuenergy Acuvim II, 333 mV CT input, 120/240 V | 1 | the meter | $660 to $930 |
| Accuenergy AXM-WEB2 | 1 | MQTT, HTTPS push, 1 s datalogging | $225 to $295 |
| Eaton S060-201 or EIG LV-CT-120, 200:5, C57.13 class 0.3 solid-core | 2 | one per leg, fitted before the feeder is terminated | about $335 each |
| Two-pole 15 A breaker and 14 AWG leads | 1 | voltage taps for L1, L2 and neutral | hardware store |
| Shorting block for the CT secondaries | 1 | a 5 A CT secondary must never be open under load | about $20 |
| DIN rail or enclosure for the meter | 1 | the Acuvim II is panel-mount; a small NEMA 1 box beside the panel | about $40 |

If the 333 mV input is what the certification covers, swap the two
solid-core CTs for the 333 mV CTs the test report names.

## Open

- Whether the bridge meter stays in the panel after ours is listed, as
  the audit reference, or is reused in the next house.
