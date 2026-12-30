# Patches for DeepSeek-V4.1-Flash-1214 (EXL3-YAQA 2.86 bpw + L10-35 overlay)

Engine patches on top of [MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks)
tag **v1.6.1** (`1035d447`), which pins [ashhart/TensorFold](https://github.com/ashhart/TensorFold) at `83b5b7f1` and
carries `0001`-`0135`. v2.1.0 (2026-12-30) adds 6 engine patch files and re-adapts `0308`, for 216 in
`zig/patches-upstream/` in filename order:

| File(s) | Where | What | Source |
|---|---|---|---|
| `0136-...patch` | `zig/patches-upstream/` | well-formed DSML tool calls to unoffered/omitted tools parse as `tool_calls` | upstream PR #372 (plotarmordev, merged 2026-12-29) |
| `0137-...patch` | `zig/patches-upstream/` | one key selection for every context length while writing (`topk_wide`) | hackenschere, from the PLI recipe patches |
| `0138-...patch` | `zig/patches-upstream/` | `SESSION_REWIND=1`: an edited/shortened chat resumes where it changed | hackenschere, PR #316 |
| `0201`-`0263` (63 files) | `zig/patches-upstream/` | the reading/writing set: reading grouping, 8-bit expert prefill, CUDA attention, wider router, token cache, short-prompt join, layer turns, session parks, writing kernels; see the [PLI repository](https://github.com/ProprietaryLegal/DGX-MegaSpeed-Honeypot-DeepSeek-V4.1-Flash-1214-EXL3-2xDGX-Spark-TP2) for the per-patch table | PLI Labs (Apache-2.0) |
| `0301`-`0311` (11 files) | `zig/patches-upstream/` | rebased carry extras: 0301=`0139`, 0302=`0147`, 0303=`0150`, 0304=`0151`, 0305=`0153`, 0306=`0154`, 0307=`0161`, 0308=`0165` (re-adapted to `0136` in v2.1.0), 0309=`0160`, 0310=`0166`, 0311=`0169` | PRs #320, #331, #338, #339, #341, #353, #354, #228, this repo, #361 |
| `0312-...patch` | `zig/patches-upstream/` | `0177`: Engram reader / NVMe keepalive leave the plan thread's CPU | volfco, PR #368 |
| `0313-...patch` | `zig/patches-upstream/` | `0185`: `TF_DSV41_BUS_PIECES` / `BUS_LEAD_US` decode prefetch sharing | volfco, PR #375 |
| `0314-...patch` | `zig/patches-upstream/` | `0182`: `TF_DSV41_DRAFT_TOPK` sampled top-k drafts | volfco, PR #371 |
| `0315-...patch` | `zig/patches-upstream/` | `0175`: `TF_DSV41_PF_MHC_STORES` 16-byte mHC stores (left off) | volfco, PR #370 |
| `0316-...patch` | `zig/patches-upstream/` | lab adaptations: env/bounds counts, session-protocol and bus test args, planlink capacity | this repo |
| `launcher-v1.6.1.patch` | the checkout (`git apply`) | launcher: `EXTRA_ENV` forwarding and recipe checks (session trim, vision cache, delta, rewind) with tests | this repo; includes PR #342 (volfco), PLI recipe patch 0005 |
| `stream-search.patch` | the checkout (`git apply`) | `tools/stream_search/` CUDA context-search kernel and the prepare-time swap (`STREAM_SEARCH`, default 1) | hackenschere, PR #318 |

Apply order on a fresh v1.6.1 checkout:

```bash
cp patches/013*.patch patches/02*.patch patches/03*.patch zig/patches-upstream/
git apply patches/stream-search.patch
git apply patches/launcher-v1.6.1.patch
bash -c 'source scripts/config.sh; echo "$IMAGE"'
```

The last line prints `tensorfold-dsv41:dsv41-mul1-tp2-0a0b988bbd8c` (hash of the engine pin, Dockerfile and every
patch file). The full 216-file engine stack applies clean to vanilla TensorFold `83b5b7f1`, and `exact.py` 39 cases pass
on the pair.

Superseded and not shipped: `0141` (PLI `0217`), `0142` (PLI `0208`), `0146` (PLI `0223` TOKEN_CACHE).
Deferred: `0152`, `0155`, `0162`, `0163`, `0168`. `0315` (`0175`) is ported but off (no isolated A/B). Not carried:
#380, #376, `0174`, `0178`, `0179`, `0184`. `ENGRAM_X8=1` fails `EngramX8NoMatrix` on the YAQA pack (needs
`.engram.wkv.plain`), `SEARCH_FIRST=1` fails `SearchFirstNeedsFloatCompressor`; `ROUTER_WIDE=1` requires
`PF_ROUTER_TC=0`; `ENDING_FIRST=1` requires `PREFILL_OLDEST_PCT=0`.
