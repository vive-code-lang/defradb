# Build the pinned Vive compiler

Each revision of this port selects a commit of the Vive compiler through the
`deps/vive` Git submodule. Install Python 3.11+, Clang and
[elan](https://github.com/leanprover/elan#installation). With `lake` on your
path, run these commands from the port checkout after cloning or pulling.

```sh
git submodule update --init --depth 1 deps/vive
./dev build
```

Elan uses the Lean version recorded in `deps/vive/core/lean-toolchain`.
`./dev build` builds the compiler in that checkout. The `core` and `surface`
links at the project root let the port use its standard library, runtime
headers and executables together. For a check that only needs the native
exporter, `./dev build nativeC` builds that target.
[Platform setup](https://github.com/vive-code-lang/vive/blob/main/core/README.md#try-it)

## Update the compiler pin

`git submodule status deps/vive` shows the compiler revision in your working
tree. To try a published Vive commit, fetch and check it out inside
`deps/vive`, then rerun `./dev build` and the relevant
[port tests](../README.md). To adopt the change, stage `deps/vive` in the
port checkout and commit the updated pin.
