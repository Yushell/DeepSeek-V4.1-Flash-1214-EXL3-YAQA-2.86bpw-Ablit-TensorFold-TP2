# Patches for DeepSeek-V4.1-Flash-1214 (EXL3-YAQA 2.86 bpw + L10-35 overlay)

Engine patches on top of [MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks)
tag **v1.6.1** (`1035d447`), which pins [ashhart/TensorFold](https://github.com/ashhart/TensorFold) at `83b5b7f1` and
carries `0001`-`0135`. v2.0.0 (2026-12-28) adds 76 engine patch files, for 210 in `zig/patches-upstream/` in filename order:

| File(s) | Where | What | Source |
|---|---|---|---|
| `0137-...patch` | `zig/patches-upstream/` | one key selection for every context length while writing (`topk_wide`) | hackenschere, from the PLI recipe patches |
| `0138-...patch` | `zig/patches-upstream/` | `SESSION_REWIND=1`: an edited/shortened chat resumes where it changed | hackenschere, upstream #316 |
| `0201`-`0263` (63 files) | `zig/patches-upstream/` | the reading and writing set: reading grouping, 8-bit prefill, CUDA attention, wider router, token cache, short-prompt join, layer turns, session parks, writing kernels; see the [PLI repository](https://github.com/ProprietaryLegal/DGX-MegaSpeed-Honeypot-DeepSeek-V4.1-Flash-1214-EXL3-2xDGX-Spark-TP2) for the per-patch table | PLI Labs (Apache-2.0) |
| `0301`-`0311` (11 files) | `zig/patches-upstream/` | rebased carry extras: 0301=`0139`, 0302=`0147`, 0303=`0150`, 0304=`0151`, 0305=`0153`, 0306=`0154`, 0307=`0161`, 0308=`0165`, 0309=`0160`, 0310=`0166`, 0311=`0169` | upstream #320, #331, #338, #339, #341, #353, #354, #228, this repo, #361 |
| `launcher-v1.6.1.patch` | the checkout (`git apply`) | launcher: `EXTRA_ENV` forwarding and recipe checks (session trim, vision cache, delta, rewind) with tests | this repo; includes upstream #342 (volfco), PLI recipe patch 0005 |
| `stream-search.patch` | the checkout (`git apply`) | `tools/stream_search/` CUDA context-search kernel and the prepare-time swap (`STREAM_SEARCH`, default 1) | hackenschere, upstream #318 |

Apply order on a fresh v1.6.1 checkout:

```bash
cp patches/0137-*.patch patches/0138-*.patch patches/02*.patch patches/03*.patch zig/patches-upstream/
git apply patches/stream-search.patch
git apply patches/launcher-v1.6.1.patch
bash -c 'source scripts/config.sh; echo "$IMAGE"'
```

The last line prints `tensorfold-dsv41:dsv41-mul1-tp2-4de58386807c` (hash of the engine pin, Dockerfile and every
patch file). The full 210-file engine stack applies clean to vanilla TensorFold `83b5b7f1`, and `exact.py` 39 cases pass
on the pair.

Superseded and not shipped in v2.0.0: `0141` (PLI `0217`), `0142` (PLI `0208`), `0146` (PLI `0223` TOKEN_CACHE).
Deferred: `0152`, `0155`, `0162`, `0163`, `0168`. `ENGRAM_X8=1` fails `EngramX8NoMatrix` on the YAQA pack (needs
`.engram.wkv.plain`), `SEARCH_FIRST=1` fails `SearchFirstNeedsFloatCompressor`; `ROUTER_WIDE=1` requires
`PF_ROUTER_TC=0`; `ENDING_FIRST=1` requires `PREFILL_OLDEST_PCT=0`.

Every file here is Apache-2.0, as the recipe and TensorFold are.
