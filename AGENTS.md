# Contributing to the Vive DefraDB port

Start with the [quick start](README.md) for build and test commands. The
[DefraDB component guide](ports/defradb/README.md) covers the local document
service and the installer for the pinned Rust server.

This repository owns the application code and its tests. The compiler and
standard library come from the [Vive language
repository](https://github.com/vive-code-lang/vive), pinned at `deps/vive`. For
a compiler change, reduce the failure to a small example in Vive, land the fix
in the language repository and advance the pin here with a test of the affected
caller.

## Verify the public operation

For a Rust integration, apply the installer to a separate checkout of the
upstream revision in the integration guide. Exercise the affected operation
through the server or CLI and compare it with an independent build of that
revision. For a change to the local document service, exercise the corresponding
request and inspect the response and stored state.

Keep the owning guide and its runnable example with a behavior change. State
which inputs the operation accepts, what it returns on success or refusal and
where it calls host code. For measurements, record the source revisions, build
configuration, workload and hardware. Keep dated evidence tied to the revision
that produced it.

## Publish a change

Check [earlier DefraDB issues in Vive](https://github.com/vive-code-lang/vive/issues?q=is%3Aissue%20label%3A%22area%3A%20defradb%22)
for existing reports. Open new application issues in the
[DefraDB port tracker](https://github.com/vive-code-lang/defradb/issues). Compiler and
standard library issues belong in the [Vive tracker](https://github.com/vive-code-lang/vive/issues).

Coordinate overlapping paths before editing. Keep temporary builds and separate
upstream checkouts in scratch directories or `.research-cache/`. Keep
credentials and private coordination outside the checkout.

Use a Conventional Commit for one logical change, including the relevant test
and guide. Review the staged files and their sizes. Preserve contributor
attribution and applicable notices under the [project license](LICENSE).
