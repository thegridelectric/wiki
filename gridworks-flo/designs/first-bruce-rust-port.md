# First bruce Rust port

Status: Draft · Pass 0 · Updated 2026-12-10 · Linear: OPS-655

**EDD: yes** the same `flo.params` through Python main and through the
Rust port, on the laptop with the cached matrix: the bid's price and
quantity pairs identical, wall time and peak memory recorded for both.

> What this is: bruce's graph optimizer ported to Rust, keeping the
> Python's module layout, names and node-and-edge structure, so a reader
> who knows `graph.py` finds the same step in the Rust by the same name.
> For Thomas, after the room-temperature optimization
> ([OPS-655](https://linear.app/gridworks/issue/OPS-655/first-bruce-rust-port)).

## Where the thinking is

The design that preceded this one prescribed the array-form graph in
Python. The spike that replaced it benchmarked nine trees, Python and
Rust, array sweep and node-and-edge alike, on elm's three-tank and
one-tank requests, and is the record:
[optimizer-performance-spike](https://github.com/thegridelectric/optimizer-performance-spike)
(`benchmarks.md` is the shared table, `benchmarks.html` the
presentation, each tree its own write-up). A local checkout is at
`optimizer-performance-spike/` beside the wiki.

The result that decides this design: the structure-preserving Rust port
of Python main (`optimal-flexibility-rust-main`) takes elm1's
recommendation from 34.5 s and 1.20 GiB to 1.7 s and 608 MiB with the
same bid, and the Rust is as readable as the Python it mirrors. The
array sweeps and the resolution-aware landing search go further (down
to 0.2 s and 65 MiB) and come after, once Rust is the language the team
is comfortable in.

`rust-port-from-main.md` in the spike is the porting brief: the source
commit, the module table, the three build phases and their timing, and
`rust-port-numerics.rs` as the one file to copy.

## Plan

1. The port, per the brief, on an `optimal-flexibility` branch: the
   crate beside the Python, `recommend` from a `flo.params` request and
   the cached matrix to the bid.
2. The fixture: elm1 and elm2 requests from the journal, the bid from
   Python main saved, the Rust bid compared pair for pair.
3. Main moves to the Rust; the Python graph optimizer is deleted in the
   same change. Then the design distills into the FLO executor and
   closes.

## Open

- The sema words the port decodes (`flo.params`, `flo.recommendation`
  and their enums) come from the generated Rust runtime
  ([OPS-777](https://linear.app/gridworks/issue/OPS-777/sema-builds-rust))
  or are hand-written in the crate until it exists.
- Which optimizations follow the port, and in what order, is decided
  from the spike's table when the port is on main.
