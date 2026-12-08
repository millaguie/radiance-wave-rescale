# radiance-wave-rescale

[radiance](https://codeberg.org/StillDeadcode/radiance) with commit
[`b264e9b`](https://codeberg.org/StillDeadcode/radiance/commit/b264e9bd0c96e0c4aadabd60dd7b619cd2993240)
reverted. Only `libr4d.so` changes. Everything else is the official image.

## Why

`b264e9b` ("Scale the prefill softmax by row, not by wave", in 1.16.0) makes each row of the h256
prefill attention update its own softmax scale, so a row's rounding no longer depends on the other
rows in its wave. It is a correctness fix and upstream keeps it on purpose
([#382](https://codeberg.org/StillDeadcode/radiance/issues/382)).

On our setup it costs tool-calling quality. Qwen3.8-Flash-Next (FP8-IQ4R), 2x R9700, TP2, `i8` KV,
BFCL v4 `non_live`, temperature 0.001, one request at a time:

| radiance | BFCL non_live | `simple` |
|---|---|---|
| 1.12.0 | 84.40 % | |
| 2.1.0 official | 82.96 % | 72.33 % |
| 2.1.0 without `b264e9b` | 84.17 % | 75.67 % |
| 2.4.1 official | 83.15 % | 72.58 % |
| 2.4.1 without `b264e9b` | 83.77 % | 75.08 % |
| 2.6.0 official | 82.98 % | 72.42 % |
| 2.6.0 without `b264e9b` | 82.35 % | 71.92 % |

Generation and prefill speed are the same with and without the patch (within 1-2 %).

**On 2.6.0 we measured no gain** (one BFCL run of each). On 2.1.0 and 2.4.1 the revert won 0.6-1.2
points overall and 2.5-3.3 in `simple`. On 2.6.0 it loses 0.6 overall and 0.5 in `simple`. The
nightly build goes on, since keeping it costs us nothing, but on 2.6.0 we use the official image.

The trade-off: with the revert, a row's rounding depends again on which rows share its wave, so
the output can change slightly with the batch and the prefill chunk size. If you need that to be
stable, use the official image. If you use Flash-Next for tool calls on RDNA4, measure both.

## Use it

Image, the official one with this `libr4d.so`:

```bash
docker pull ghcr.io/millaguie/radiance-wave-rescale:2.4.1
```

Or only the library, from the [releases](https://github.com/millaguie/radiance-wave-rescale/releases),
mounted over the official image of the **same version**:

```bash
-v ./libr4d.so:/opt/radiance/share/radiance/kernels/libr4d.so:ro
```

A `libr4d.so` from one version does not work with another.

`latest` is always the newest upstream version, also when the table above shows no gain for it.
Pin a version.

libr4d is RDNA4 only (`gfx1201`), as upstream.

## How it is kept up to date

`.github/workflows/build.yml` runs daily. When upstream has a new tag and its image is on Docker
Hub, it:

1. applies `patches/0001-revert-b264e9b.patch` to the tag,
2. builds `libr4d.so` with upstream's own Dockerfile (`build` stage, `GPU_TARGETS=gfx1201`) and
   strips it as upstream does,
3. publishes the release and `ghcr.io/millaguie/radiance-wave-rescale:<version>`.

If the patch stops applying, it opens an issue here and builds nothing.

CI has no GPU: a release is compiled, not tested. Versions tested on hardware (2x R9700):

| Version | Tested |
|---|---|
| 2.1.0 | yes: BFCL above, speed bench, in daily use until 2026-12-03 |
| 2.4.1 | yes: BFCL above, speed bench, in daily use since 2026-12-03 |
| 2.6.0 | yes: BFCL above (no gain), speed bench (same as official) |

## License

Apache-2.0, like radiance. See [LICENSE](LICENSE) and [NOTICE](NOTICE). Not affiliated with the
radiance project; report problems with this build here, not upstream.
