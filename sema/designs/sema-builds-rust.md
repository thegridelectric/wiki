# Sema builds Rust

Status: Draft · Pass 0 · Updated 2026-12-10 · Linear: OPS-777

**EDD: no** verified by sema's suite, the Rust gate (clippy, round-trip
and a byte-for-byte comparison with the Python runtime over every
sample) and a must-reject conformance fixture that both runtimes pass.

> What this is: sema generates a Rust runtime from the registry the way
> it generates the Python one, and the two runtimes accept and reject the
> same wire data. Building the Rust runtime showed where Python is laxer
> than the spec; this design closes those gaps on the Python side, states
> the two limits the spec leaves open, and makes the agreement a tested
> fixture rather than a claim
> ([OPS-777](https://linear.app/gridworks/issue/OPS-777/sema-builds-rust)).
> First consumer: the bruce Rust port
> ([OPS-655](https://linear.app/gridworks/issue/OPS-655/first-bruce-rust-port)).

## What is there now

The `ow/rust-support` branch of `sema` (one commit on top of main):

- `src/sema/tools/rust_generation/`: generator, naming, enums, formats,
  codec, and a `gate.py` that builds the staged tree as a throwaway crate
  depending on serde and serde_json (`float_roundtrip`,
  `preserve_order`), runs clippy, round-trips every sample and compares
  the wire bytes with the Python runtime's.
- Templates: a `base.rs`, the codec body, eight format refinements
  (`git_commit`, `left_right_dot`, `non_empty_string`,
  `non_negative_int`, `positive_int`, `utc_milliseconds`, `utc_seconds`,
  `uuid4_str`), one hand-written axiom template per flo word version and
  one upgrade template per flo version step.
- `sema snapshot` grows a Rust target (`interfaces/cli/snapshot.py`);
  `tests/test_rust_generation.py` covers the generator.

The templates cover the flo words only; that is the scope the first
consumer needs.

## Where the runtimes disagree, and which side is right

Checked against pydantic and the spec. A spec-valid message decodes
identically in both; the differences are all in what is refused.

| Input | Python | Rust | Right side | Why |
|---|---|---|---|---|
| `1` or `"yes"` in a boolean field | accepts | refuses | Rust | `spec/primary.md` principle 2a: the serialized value must itself be the primitive |
| a non-string in a string-enum field | decodes to the enum default | refuses | Rust | the default fallback (`spec/authoring/enums.md` "default") is for an unknown *string* appended in a later version; a wrong type is a 2a violation |
| a PascalCase key with a trailing newline | accepts | refuses | Rust | `runtime/base.py` `is_pascal_case` uses `re.match` with `$`, which matches before a final newline; `fullmatch` refuses it |
| a typed-map key that fails its `propertyNames` format | accepts | refuses | Rust | the generator emits `dict[str, V]` (`runtime_generation/types.py` `_annotation_for_schema`), dropping the key format; `PositiveIntAsStr` exists in `property_format.py` and is the type to emit |
| `NaN`, `Infinity` | accepts | refuses | Rust | not JSON under RFC 8259; `json.loads` accepts them by default and `json.dumps` emits them |
| an integer outside 64-bit | accepts | refuses | spec is silent | decided below |

## The design

**Python converges on the spec.** Four runtime changes, each with a
failing test first:

1. Strict primitives in the generated models, per primitive
   (`StrictBool`, `StrictInt`, `StrictFloat`, `StrictStr`), not
   pydantic's model-wide `strict=True`, which also changes enum and
   nested decoding in Python mode.
2. The enum `_missing_` checks the value's type against the enum's
   declared value type before falling back to the default.
3. `is_pascal_case` uses `fullmatch`.
4. A `propertyNames` `$ref` generates the key's format type, so the map
   is `dict[PositiveIntAsStr, V]`.

The codec decodes with a `parse_constant` that raises and encodes with
`allow_nan=False`.

**The spec states the two limits.** Change-controlled, one discussion:

- The integer domain is signed 64-bit; a word needing more uses a string
  format. Rust and Postgres `bigint` already live there. The TypeScript
  runtime loses precision above 2^53 unless it decodes with BigInt, so
  this line is a design input to that runtime, and no word today comes
  near either bound.
- The wire is RFC 8259 JSON. `NaN` and `Infinity` are not values.

**The divergence list becomes a conformance fixture.** A folder of
must-reject samples beside `samples/`, one file per row of the table
above and per rule the spec states, that every runtime's gate runs:
Python, Rust, and TypeScript when it exists. A runtime that accepts one
fails its gate. The fixture is what turns "decodes identically" into a
check.

**Rebuilds are zero-diff.** `indexes/seed_expanded.yaml` takes a build
time on every rebuild, which `spec/snapshot.md` "Determinism (zero-diff
regen)" already forbids. The stamp goes.

## Before the Python side is touched

The journal DB holds every wire payload the fleet has sent. Before the
strict decoders ship, the decoder runs over a window of journaled
payloads for each affected word; a payload that strict mode refuses and
lax mode accepted is a field fact to decide on, not a test to loosen.

## Plan

1. The conformance fixture, from the table, with the Python runtime
   failing the rows it should.
2. The four Python runtime changes and the codec change, one commit
   each, the fixture green.
3. The journal sweep above, before any of 2 merges.
4. The spec discussion: integer domain and RFC 8259, then the lines.
5. The stamp out of `seed_expanded.yaml`; `sema snapshot` twice is
   zero-diff for Python and Rust.
6. `ow/rust-support` rebased on the result and merged; the Rust gate in
   `ci.sh`.

## Open

- Whether the Rust templates stay hand-written per axiom, as the Python
  ones are, or the generator reaches a point where only the axiom body is
  hand-written.
- The TypeScript runtime (`jm/ts`) joins the conformance fixture when
  its generator produces words.
