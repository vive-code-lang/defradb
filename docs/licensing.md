# License and third-party notices

Original Vive contributions use `Apache-2.0 WITH LLVM-exception`. Contributors retain copyright in their work. When adding a port, record the upstream revision and path and preserve its copyright, license text and notices alongside the adapted source. [LICENSE](../LICENSE) · [NOTICE](../NOTICE)

## Retained upstream research material

The Rust installer applies patches to `sourcenetwork/defradb.rs` at `76e33a06a85d4e5108a59f2aac92070df70e51de`. For example, the counter patch retains context from `crates/crdt/src/counter.rs`. That context carries its upstream terms. [Installer](../ports/defradb/port.py) · [Counter patch](../ports/defradb/counter_delta/upstream.patch) · [Upstream source](https://github.com/sourcenetwork/defradb.rs/blob/76e33a06a85d4e5108a59f2aac92070df70e51de/crates/crdt/src/counter.rs)

The workspace manifest and README declare `Apache-2.0 OR MIT`. The same revision includes three license documents, retained here with their upstream paths. The scope of these terms is unresolved in the retained records. Confirm which terms cover the files you plan to redistribute. [Provenance](third-party/defradb-rust-76e33a06/provenance.json)

- [Apache License 2.0 with D2 Foundation attribution](third-party/defradb-rust-76e33a06/APL.txt)
- [Business Source License 1.1 with its original parameters](third-party/defradb-rust-76e33a06/BSL.txt)
- [DefraDB Community License Agreement](third-party/defradb-rust-76e33a06/DCL.txt)
