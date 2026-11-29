# Diagnostic UI tests

These are compiler inputs, not simulations to run in the top-level corpus.
Run them from a sioxc checkout:

```sh
bash scripts/test-ui.sh /path/to/siox-tests
SIOXC_FEATURES=bitpack bash scripts/test-ui.sh /path/to/siox-tests
```

The runner builds sioxc first and uses the exact executable Cargo reports,
including when a custom target directory is configured. Cargo is not rerun
from the fixture directory. On the shared development host, wrap either
command in `bash scripts/guarded-run.sh` to bound compiler memory and serialize
verification. `--compiler /path/to/sioxc` uses an explicitly selected prebuilt
compiler instead; use it only after rebuilding that exact checkout.

Each top-level `.siox` file has a `.stderr` snapshot, including its exit status.
Add `//~ ERROR E-P003` or `//~ WARNING W-P003` on the primary diagnostic line.
`//~^` targets the previous line; more carets target earlier lines. Use another
annotation line for a second diagnostic on the same source line. Omit the code
only for a parser diagnostic without one. An error-level lint still carries its
warning code: `//~ ERROR W-P004`.

The exact line `// test` selects native test compilation instead of `--emit ir`.
The generated executable goes to a temporary directory and is not run: runnable
simulation behavior belongs in the ordinary corpus. Helper source modules live
in `auxiliary/`; they are loaded by imports, not run as independent cases.

After an intentional diagnostic change:

```sh
bash scripts/test-ui.sh /path/to/siox-tests --bless
```

Review the `.stderr` diffs. Blessing will not accept missing/extra diagnostics,
wrong primary lines or unexpected exit status, including compiler crashes.
Stage-progress chatter and machine-specific paths are normalized; diagnostic
messages, columns, source snippets, related locations, notes and help are not.
Every active code in the compiler catalogue must occur in a passing case.

The compiler's `scripts/test-json.sh` checks the same cases as JSON records,
including source byte ranges and Unicode scalar columns. Files marked
`// json-fix` additionally apply complete machine-applicable edit groups to a
temporary copy and recompile it. This checks label and metadata migrations
without modifying the original fixtures. Existing source offsets refer to the
unchanged input; a multipart suggestion is applied as one atomic fix.
