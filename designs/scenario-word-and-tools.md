# Scenario word and tools: one record of prices and weather, recorded or authored

Status: Draft · Pass 0 · Updated 2026-12-08 · Linear: OPS-762

**EDD: yes** verified when the recorder produces Thanksgiving week 2026 at
Keene Road from the production journal and the weather archive as one
scenario instance that validates against the word, the throwaway is
produced from two live calls, and both read back through the generated
snapshot classes.

> What this is: step 1 of the simulated-world exploration
> `coordinated-signals-and-simulated-time.md`. The sema word for a scenario (one
> record on one hourly grid over one window: the day-ahead and real-time
> wholesale price series, the weather series, and the publication time
> of each day-ahead posting) and the two `experiments/` tools that make
> one: the recorder (store to scenario, for a window) and the author
> (knobs to scenario). Decisions 1, 2 and 6 of the exploration are the shape;
> this design settles the word's fields and builds the tools.

## Why

Every experiment on a past or invented week today pays three costs: a
second stack on the laptop, production price rows copied by hand, and a
house layout built by hand. A scenario the services read removes the
first two, and the correlation between price and weather comes with the
record instead of being told to the FLO.

## Decisions

1. **One word, three series, one grid.** Hourly over the window. The
   five-minute LMP question (the exploration Open) is settled here before the
   word is drafted: hourly with the slot's first interval stated as one
   value is the default unless the MarketMaker's Final price needs more.
2. **Publication time per day-ahead posting**, so a Timestep run cannot
   serve a forecast before it was known.
3. **A scenario is journaled at run start** (the exploration decision 6), and
   when timeline jumping exists its record gains a lineage: parent run
   and fork time.
4. **Recorded first, authored second.** The author perturbs a recorded
   week; a scenario from nothing is a later knob.
5. **A file is where a scenario lives at run time** (the exploration Open); a
   registry-served record is later.

## Plan

1. The word, drafted in sema with the registry rules (`sema-CLAUDE.md`),
   named and keyed per the brainstorm in the exploration (short name, longer
   description).
2. The recorder in `experiments/`: production journal `gw.price.forecast`
   and `latest.price` for the window, the weather service's archive
   command for the station, reduced to the word.
3. The throwaway: one weather forecast over its horizon and one 48-hour
   day-ahead price rolled to that horizon, real-time equal to day-ahead.
4. The author: base week, cold-snap night and depth, price-spike hour and
   height, seed.

## Do this next

Search `sema/definitions/` for any word that already states a price or
weather series over a window, then draft the word's fields with the
read-receipt `sema-CLAUDE.md` asks for.

## Open

- The word's key: the name, or a name plus description record.
- Whether the weather series is the station's observations, its stored
  forecasts, or both.
