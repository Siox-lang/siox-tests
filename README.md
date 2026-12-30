# siox-tests

The `.siox` example and conformance corpus for the
[**siox**](https://github.com/Siox-lang/sioxc) hardware description language —
counters, FSMs, a FIFO, SPI, RISC-V ALU/decoder fragments, tristate buses,
directional views, generate loops, struct/view ports, and more.

These programs are the language-level integration suite for the `sioxc`
compiler. They are engine-agnostic: each is a self-contained `.siox` module,
usually with a `#[test]` entity that drives a design and asserts on it.

## Running them

You need the [`sioxc`](https://github.com/Siox-lang/sioxc) compiler and its
standard library (`sioxc`'s `std/` directory). From a checkout of `sioxc`, with
this repo checked out alongside:

```bash
# Type-check every program:
for f in ../siox-tests/*.siox; do
    sioxc "$f" --std std --emit metadata
done

# Run a testbench:
sioxc ../siox-tests/counter_test.siox --std std --test -o /tmp/counter-test
/tmp/counter-test -o /tmp/counter-test.vcd
```

The `sioxc` repository's CI checks out this corpus and runs it on every change,
so a regression in the compiler shows up as a failing `sioxc` build.

## Specified Phase 1 examples

The language spec names twelve required artifacts, checked separately from
the corpus glob by `scripts/check-phase1-examples.py` in the compiler repo:

- `basic_mux.siox`, `register.siox`, `counter.siox`, and `fsm.siox`: small hardware designs.
- `enum_event_monitor.siox` and `packet_struct_event.siox`: enum/recursive struct events
  and historical values, including directed array snapshots and multiword X/Z data.
- `stream_bus.siox` and `producer_consumer.siox`: source/sink views and clocked handshakes.
- `attribute_usage.siox`: declaration defaults, entity/instance overrides and metadata.
- `counter_test.siox` and `fsm_test.siox`: simulation testbenches.
- `external_entity_stub.siox`: an elaborated foreign black box with library/name
  metadata and connections; deliberately no executable test or HDL behavior.
  Foreign HDL simulation remains Phase 3 work.

## VHDL twins

`vhdl/NAME.vhd` is `NAME.siox` written in VHDL: the same entities, instances and
signals, and a test entity of the same name with the same stimulus.
`vhdl/NAME.txt` is the waveform NVC gives for it. `scripts/compare-vhdl.py` in the
compiler repo compares every signal of the design at every time; the corpus run
includes it. After a change to a design that has a twin, change the twin and
write the record with NVC:

```bash
python3 scripts/compare-vhdl.py --bless target/debug/sioxc std ../siox-tests NAME
```

## Layout

- `vhdl/` — the VHDL twins (see above).
- `*.siox` — one program per file (the file name says what it exercises).
- `*.bin` / `*.txt` — data files a few programs read (`read<T>`).
- `consteval_calls_test.siox` — shared constant-function evaluation: module
  constants versus same-named parameters, nested call frames and recursive
  widths agree in hardware and processes.
- `declaration_context_test.siox` — resolved constants and free functions drive
  entity parameters and recursive widths before IR lowering; caller parameters
  cannot capture module constants.
- `metadata_constants_test.siox` — arithmetic, integer functions, negative values
  and imported metadata defaults retain their binding/declaration-site identities
  in hardware and native tests, even when reader names collide.
- `metadata_identity_test.siox` — equal attribute/entity names from separate
  modules retain their own bindings and types through import aliases; ordinary
  metadata named `keep` or `test` does not gain compiler semantics.
- `entity_identity_test.siox` — equal entity names with distinct integer/real
  port types retain their own parameter bindings and native behavior through
  import renames and the shared resolved declaration index.
- `entity_aliases_test.siox` — transparent aliases retain applied parameters,
  array shape, metadata and declaration-site constant identities.
- `entity_alias_connections_test.siox` — runtime connections on aliased
  instances and array elements follow what they read, wherever they are written.
- `generic_entity_aliases_test.siox` — resolved type/value parameters, renamed
  arguments, generic alias arrays, forwarding and private definition-site values.
- `generic_data_aliases_test.siox` — the same alias pipeline for records, tuple
  projections, operator contracts, constructor chains and parameterized hardware
  port widths.
- `bool_hook_identity_test.siox` — compiler-created Boolean results retain the
  registered core type while an unrelated user enum is also named `Bool`.
- `bool_literal_identity_test.siox` — bare Boolean expressions and match patterns
  retain the registered type through macros, hardware and processes; explicit
  user `Bool::true` paths stay distinct.
- `range_hook_identity_test.siox` — range syntax and explicit user `Range`
  values select distinct `Index`/`IndexAssign` contracts in hardware and named
  processes, including timed input/output changes.

## License

Dual-licensed under either MIT or Apache 2.0, matching `sioxc`.
