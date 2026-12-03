# Expand an overlapping LZ4 match

An LZ4 match can copy more bytes than the distance back to its starting point. Start with `AB` and copy six bytes from offset 0 to offset 2. The first two writes produce `ABAB`, and subsequent reads observe those new bytes. The result is `ABABABAB` with the destination cursor at 8.

[`expand_match(output, start, stop, dest)`](expand.vive) copies bytes forward from `[start, stop)` into the same slice at `dest`. It returns the next destination cursor. A short slice can contain a partially copied prefix after refusal. The decoder validates the offset and output extent before calling the worker. Distance-one matches use a separate fill operation.

## Check the copy

Follow the [repository setup](../../../README.md) to get the pinned Vive compiler. From the DefraDB port's root, run the same `AB` copy through the Core interpreter and the compiled worker.

```sh
(cd core && lake build vive)
core/.lake/build/bin/vive opt probe ports/defradb/regolith_lz4/expand.vive expand_match \
  -- hex:4142000000000000 0 6 2
```

Look for `"match": true`. Both calls return cursor 8 and the bytes `[65, 66, 65, 66, 65, 66, 65, 66]`. Try `hex:4142000000` to shorten the destination to five bytes. Both calls take the error exit with `ABABA` in the buffer.

## Integrate with the safe decoder

Rust DefraDB at `76e33a06` uses Regolith 0.2.1 at `3c360708`. Regolith calls `lz4_flex` 0.11.6 to decode compressed SSTable blocks. The [adapter patch](upstream.patch) replaces the scalar loop in `SliceSink::extend_from_within_overlapping` with a synchronous call through a [Rust bridge](bridge/lib.rs). The bridge lends the initialized output slice to Vive.

For size-prefixed decoding with `safe-encode` and `safe-decode` enabled, the sink reserves the declared capacity and advances the vector length as bytes become initialized. It appends literals and disjoint matches directly. For an overlapping match, it initializes the destination range before handing the slice to the bridge.

Set `lz4` to the directory containing a clean unpacked `lz4_flex-0.11.6` crate. From the DefraDB port's root, prepare a patched copy and compile the native object.

```sh
src="$PWD/ports/defradb/regolith_lz4"
out=$(mktemp -d)
(cd core && lake build nativeC)
cp -R "$lz4" "$out/lz4_flex"
cp -R "$src/bridge" "$out/lz4_flex/vive-regolith-lz4"
(cd "$out/lz4_flex" && git apply "$src/upstream.patch")
core/.lake/build/bin/nativeC export "$src/expand.vive" expand_match vive_regolith_expand > "$out/expand.c"
cc -std=c11 -O3 -fPIC -Icore/runtime -c "$out/expand.c" -o "$out/expand.o"
```

Point the consumer’s Cargo dependency at the patched crate and pass `-C link-arg=/absolute/path/to/expand.o` to rustc when linking the executable. The object must target the same architecture as the consumer.

## Captured SSTable study

At Vive `f13ca28b`, the study counted guest instructions inside the decoder loop for 30 captured SSTable blocks totaling 240,085 decoded bytes. The loop included output initialization. Input loading and output verification took place outside the measured interval.

| Decoder | Guest instructions |
| --- | ---: |
| Stock Rust | 432,818 |
| Initialized prefix, scalar Rust match | 260,792 |
| Initialized prefix, checked Vive match compiled by Clang | 258,605 |
| Tuned safe Rust with `extend_from_within` | 249,546 |

Keeping the scalar Rust match and changing the initialization policy saved 172,026 instructions on those blocks. Substituting the checked match saved another 2,187. The [Vive benchmark at `5902f13e7b`](https://github.com/vive-code-lang/vive/blob/5902f13e7b043a01e5a9a43a69eb13d57b6902ec/benchmarks/cases/ports/defradb/db_regolith_match/README.md) measures time per copied byte at four constructed match distances.
