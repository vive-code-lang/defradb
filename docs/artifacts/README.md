# DefraDB execution evidence

The [indexed reopen study](../../ports/defradb/tests/upstream/INDEXED-REOPEN.md) compares persisted index entries and query results across server restarts. Its [November 24 archive](https://github.com/vive-code-lang/vive/releases/download/evidence-2026-11-05/defradb-indexed-reopen-development-20261124.tar.gz) contains the Go and Rust development runs, including failed probes. The [catalog](catalog.json) records the restore directory and the [inventory](inventories/defradb-indexed-reopen-development-20261124.json) lists its files.

## Restore evidence

From the repository root, initialize the [pinned tooling](../compiler.md). The restore command uses Python 3.11 or later and the GitHub CLI (`gh`).

```sh
git submodule update --init deps/vive
python3 scripts/artifacts.py list
python3 scripts/artifacts.py restore defradb-indexed-reopen-development --from release
```

On a fresh checkout, the helper restores 57 files under `.research-cache/evidence/pattern-in-scope/defradb-indexed-reopen-development-20261124/`. Inventory paths are relative to that directory. A retry verifies existing files and fills missing ones. To repeat the experiment, follow the study's commands for the pinned Go and Rust binaries.

## Build and scratch cleanup

Keep source, independent fixture expectations and the replay commands in Git. Use a task-specific temporary directory for server data, logs and build products. Save the command, tool revisions and result for each run. Review receipts for private data and check the [distribution terms](../licensing.md) before sharing them. Remove the temporary directory after saving the records you need.
