# Reproduce a difference in a GraphQL point plan

The native document service and the `point-probe` client use the same
planner. Compare the client with a reference build, save the first query
where their plans differ, then remove fields from the query while preserving
that difference. Run the commands from the repository root after setting up
the [pinned Vive compiler](../README.md).

## Capture a GraphQL request

Build the reference before editing. This checks six flat `Book` selections
against an independent model of field names, ownership, aliases and
conflicts. Keep the same shell open for the following steps.

```sh
./dev build nativeC
work=$(mktemp -d)
stock="$work/reference"
candidate="$work/candidate"
case_dir="$work/case"
./dev consumer defradb plan --build "$stock"
```

After your edit, rebuild the candidate and ask both clients to open and
validate the same plan.

```sh
./dev consumer defradb plan --stock "$stock" --build "$candidate" \
  --query '{Book{a:year m:_docID q:title z:_deleted}}' --capture "$case_dir"
```

On agreement, the report includes `"qualified": true`, `"cases": 1` and
`"reference": "stock"`. On a mismatch, the runner writes `case.json` to
`$case_dir` and reports `first_difference`. For example, a change from
`input` to `external` at `fields[2].source.ownership` means that the third
field's source name points outside the encoded buffer passed to
`point_plan_open`. The [C client](defradb/tests/integration/point_plan.c)
checks the address as well as the field text.

Omit `--query` to include document IDs, windows and invalid queries. Omit
both `--query` and `--stock` to use the independent model. Without
`--capture`, the runner creates a temporary directory for the first mismatch
and prints its path. [Service and planner](defradb/natural_rest_server/README.md#check-a-graphql-point-plan-while-editing)

## Replay and reduce

A capture holds the original query bytes, comparison settings and first
difference. Replay it with the same builds, or supply a new candidate to
check a fix. For a capture against the independent model, omit `--stock`
throughout.

```sh
./dev replay "$case_dir" --stock "$stock" --build "$candidate"
```

Exit 0 with `"first_difference": null` means agreement. Exit 1 gives the
difference between the supplied builds. Exit 2 reports an invocation or
probe error. If the original mismatch still reproduces, save a shorter
query in a separate directory.

```sh
small=$(mktemp -d)
./dev replay "$case_dir" --stock "$stock" --build "$candidate" --reduce "$small"
```

The reducer tries removing selections and aliases, tracking the field names
and both differing values as indices shift. Reduction exits 0 after saving
the shortest query it found that still exhibits the mismatch. After another
edit, rebuild and check the reduced query, then replay the original.

```sh
./dev consumer defradb plan --stock "$stock" --build "$candidate" --case "$small"
./dev replay "$case_dir" --stock "$stock" --build "$candidate"
```

Keep captures in scratch because they include the input query. For a
handoff, preserve both build revisions and settings with the case. [Planner comparison](defradb/tests/integration/point_plan.py) · [Replay entry point](replay.py)

## Register a comparison

Use `first_difference` from `core.tools.observations` in the pinned compiler
to compare the complete output and observable effects of refusal. Save the
input and settings with `save_case`, and use the same comparison in
`run_case` for replay. A reducer should propose valid smaller requests
and identify the symptom that each proposal must preserve. The current
dispatcher uses the `defradb-point-plan` adapter. The shared reducer test
runs from the compiler checkout.

```sh
(cd deps/vive && python3 -m unittest discover -s tests -p test_observations.py)
```
