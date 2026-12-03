# DefraDB in Vive

The local document service uses checked Vive procedures to create, update and query documents over HTTP. It supports collections with one or two nullable scalar fields and persists them across restarts. The Rust integration installs selected Vive operations in a pinned DefraDB checkout, including query planning, conflict resolution and storage key encoding. [Local service](ports/defradb/natural_rest_server/README.md) · [Rust integration](ports/defradb/integration.md)

## Create and reopen a document

On Linux, install Git, Python 3.11 or newer, Clang, `ar` and elan. The submodule pins the Vive compiler, and elan selects its Lean toolchain. [Compiler setup](docs/compiler.md)

```sh
git clone --recurse-submodules --shallow-submodules https://github.com/vive-code-lang/defradb.git
cd defradb
./dev build nativeC
```

The example builds the server in a temporary directory and starts it on loopback. It creates a document, sets its `age` to `-25`, and prints the document before and after restarting the server with the same store.

<!-- vive:run -->
```sh
src=ports/defradb/natural_rest_server
work=$(mktemp -d)
"$src/build.sh" "$PWD/core" "$work/build"
python3 "$src/example.py" "$work/build"
```

```text
{"_docID":"bae-03f1335f-0558-5c3d-8f5f-c688330cccc9","age":-25,"name":"John"}
{"_docID":"bae-03f1335f-0558-5c3d-8f5f-c688330cccc9","age":-25,"name":"John"}
```

## Develop the port

- [Start a server](ports/defradb/natural_rest_server/README.md#build-and-start) and send REST and GraphQL requests with the Go client.
- [Build the Rust CLI](ports/defradb/integration.md#build-the-port) and compare its indexed and unindexed cursor pages with the upstream build.
- [Follow a document through the code](ports/defradb/README.md#follow-a-document-through-the-code) from a typed field to its on-disk block and content identifier.
- Run `make test-defradb-unit test-defradb-bindings` to test the query policies and their native bindings. [Test the GraphQL planner](ports/defradb/README.md#run)

Edit database procedures, host adapters and their tests here. Compiler and standard library changes belong in the language repository. [Vive](https://github.com/vive-code-lang/vive) · [License](LICENSE) · [Upstream notices](docs/licensing.md)
