# ptpl-render

Small prompt template renderer for eval runs. It reads a template, replaces
`$NAME` and `${NAME}` placeholders with values from the environment plus an
optional flat YAML defaults file, and writes the rendered prompt to stdout.

## Behavior

- Placeholders use envsubst-compatible `$NAME` / `${NAME}` syntax.
- `config/defaults.yml` supplies fallback values.
- Environment variables win over `--set` values, which win over YAML defaults.
- `--allow-missing` replaces unknown placeholders with an empty string.
- Without that flag, an unknown placeholder exits nonzero.
- Values are inserted literally; no command execution or recursive expansion.
- `--list-vars` prints configured variable names for debugging eval batches.
- YAML comments start with `#`; blank lines and flat `key: value` pairs are read.
- Nested YAML, lists, anchors, and multiline scalars are out of scope.
- Template files are read as-is, including their final newline.

## Usage

```sh
export QUESTION='summarize the run'
bin/ptpl --template examples/eval_prompt.tmpl \
  --config config/defaults.yml \
  --set RUN_ID=42
```

Sample output:

```text
Render eval prompt for run 42
Model: eval-model
Dataset: smoke

Instructions: Answer with a short justification.
Question: summarize the run
```

## Caveats

The YAML reader handles flat `key: value` files only. Placeholder names match
`[A-Za-z_][A-Za-z0-9_]*`; other `$` forms pass through untouched. Values with
backslashes or newlines are preserved but awkward in single-line config files.

## Tests

```sh
tests/run_tests.sh
```

Test cases build temporary config and template files, then check precedence,
missing-variable handling, and sorted variable listing.
