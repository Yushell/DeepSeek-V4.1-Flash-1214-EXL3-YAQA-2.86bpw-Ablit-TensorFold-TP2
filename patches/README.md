# Patches for DeepSeek-V4.1-Flash-1214 (EXL3-YAQA 2.86 bpw + L10-35 overlay)

Five files on top of [MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks)
tag **v1.6.1** (`1035d447`), which pins [ashhart/TensorFold](https://github.com/ashhart/TensorFold) at `83b5b7f1`.
v1.6.1 already carries upstream patches `0001` to `0135`, including the earlier work this recipe used to ship on
v1.5.2 (PRs #257, #262, #263, #267, #292 and their renumbered twins).

| File | Where it goes | What it does | Where it comes from |
|---|---|---|---|
| `0136-dsv41-0136-bounded-prepared-image-cache-for-the-vision-sidecar.patch` | `zig/patches-upstream/` | Bounded cache of prepared image payloads keyed to the vision sidecar (`VISION_CACHE_MIB=128`). A repeated image skips preparation: 696 ms lowered to a 0.27 ms lookup, 1 entry of 1,884,160 bytes | [volfco](https://github.com/volfco), [PR #228](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/228); rebased and renumbered on v1.6.1 |
| `0137-sessions-0137-ram-resume-delta-origin.patch` | `zig/patches-upstream/` | A turn resumed from a chat in memory writes only the pages added since the turn it resumed (`SESSION_DELTA=1`); a full copy every 8th save | this repo |
| `0138-dsv41-0138-prefill-checkpoints-and-keep-on-cancel.patch` | `zig/patches-upstream/` | Keeps the rows a prompt reached when its client disconnects mid-prefill, so a retry resumes there; optional snapshots while reading (`PREFILL_SAVE_ROWS`, off here) | [volfco](https://github.com/volfco), [PR #267](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/267); rebased and renumbered on v1.6.1 |
| `launcher-v1.6.1.patch` | the checkout (`git apply`) | Validates `SESSION_DELTA`, `PREFILL_SAVE_ROWS` and `VISION_CACHE_MIB` and passes them to both nodes, with tests in `scripts/test_scripts.py` | this repo |
| `stream-search.patch` | the checkout (`git apply`) | Adds `tools/stream_search/` (a CUDA context-search kernel, its swap script and tests), the `STREAM_SEARCH` switch (default 1) and the `prepare.sh` compile, compare and swap step; also its README and `local.sh.example` hunks | [hackenschere](https://github.com/hackenschere), [PR #318](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/318) |

Apply order on a fresh v1.6.1 checkout:

```bash
cp 0136-*.patch 0137-*.patch 0138-*.patch zig/patches-upstream/
git apply launcher-v1.6.1.patch
git apply stream-search.patch
bash -c 'source scripts/config.sh; echo "$IMAGE"'
```

The last line prints `tensorfold-dsv41:dsv41-mul1-tp2-31d8c996e15b`. The image tag is a hash of the engine pin, the
Dockerfile and every file in `zig/patches-upstream/`, so a matching tag means the patch set and engine pin are what
produced the measurements. Checked on a clean v1.6.1 clone (2026-12-23): both `git apply --check` pass,
`scripts/test_scripts.py` runs 213 tests OK and `scripts/test_stream_search.py` passes.

Every file here is Apache-2.0, as the recipe and TensorFold are.

## 0136: bounded prepared-image cache

The vision sidecar prepays an image into model rows every time it sees it. Patch `0136` keeps a small, bounded cache of
those prepared payloads on the first node, keyed by the image content and the sidecar identity. It is off at 0 and on
at `VISION_CACHE_MIB=128`; `VISION_EMBED_CACHE_MIB=256` (upstream v1.6.1) is the matching sidecar embedding LRU.

## 0137: small saves for a chat that stays in memory

- **Problem.** The newest turns of a chat stay in memory, about 22 of them here. After that, every new turn pushes an
  older one out to NVMe on both nodes, and the next turn waits for that write. Stock, each write is the whole
  conversation: about 1.2 GB at 700K tokens.
- **Why the engine switch did not help.** `TF_DSV41_SESSION_DELTA=1` writes only the pages added since the save the
  chat was opened from, but only a restore from NVMe recorded such a save. A chat in use resumes from memory, so every
  turn was still written whole.
- **The change.** A few lines in `zig/src/sessions/store_ram.zig`: a turn resumed from memory builds on the turn it
  resumed. The file format, session identity and every default stay unchanged; old saves stay readable.
- **Measured (2026-12-22).** A save at 414K to 443K tokens is 14 to 18 MB instead of 774 to 807 MB, 12 to 13 ms instead
  of 155 to 163 ms, and 24 turns write 2.72 GB instead of about 19 GB. First token came 0.06 to 0.22 s sooner.
- **Tests.** The patch adds a host test: a 24-turn chat gives 20 deltas out of 23 saves, under a quarter of the bytes,
  and a new process resumes the newest saved turn through its chain.
- **Caveat.** A small save needs the full copy before it; if that file is damaged, up to seven later saves go with it.
  An upgrade that drops the patch goes silently back to whole saves. `scripts/session_saves.py` shows which saves are
  deltas.

## 0138: keep what a cancelled prompt already read

A client that disconnects mid-prefill leaves the rows it already read on both nodes. A retry of the same prompt
continues from there: aborting a 50,295-token prompt after 2 s kept 8,192 rows and the retry took 13.48 s; after 6 s it
kept 22,528 rows and the retry took 9.28 s against about 15 s cold. The optional periodic snapshots
(`PREFILL_SAVE_ROWS`, multiples of 16 from 64) are off in the settings here.

## STREAM_SEARCH: faster context search for long prompts

PR #318 replaces the Triton `_stream_rb2` context search, which from about 8,000 prompt tokens on searches the whole
context for each row's 512 best keys, with a CUDA kernel that shares one unpacked key block between eight rows instead
of two.

- **Equality gate.** `prepare.sh` compiles the kernel with the image, compares its output list by list against the
  Triton kernel on the GPU, and swaps only if no list differs (`stream search: 6 of 6 kernels swapped`). On this pair:
  0 of 20,516 single-split and 0 of 90,516 many-split lists differed; kernel time 72.3 to 22.0 ms (3.29x) and 554.6 to
  159.9 ms (3.47x).
- **Measured prefill (same salt, one prompt at a time, v1.6.1 settings).** 136K prompt (130,272 tokens): 42.74 to
  37.71 s (3,048 to 3,454 tok/s). 505K prompt (483,815 tokens): 218.84 to 159.37 s (2,211 to 3,036 tok/s). A 432K
  needle (413,850 tokens) was exact in 134.0 s at 3,088 tok/s.
- **Unchanged.** House bench (155.2 / 61.6 / 121.8 against 156.3 / 62.4 / 123.6 without the kernel, level), 2K/8K/32K
  prefill, decode concurrency, replies at short context.
- **Switch.** `STREAM_SEARCH=1` is the default; `STREAM_SEARCH=0` puts the Triton kernels back. Changing it reruns
  `prepare.sh` at the next start. The kernel source hash is part of the prepared-state marker, so a changed kernel is
  compared and swapped in again automatically.

## Not included

Open PRs #315 (DSML unoffered tool-name alias), #316 (SESSION_REWIND), #317 (wide top-k kernel for writing),
#319 (its LIN2_CLUSTER guard) and #320 (ENGRAM_WKV_FP8 packing fix) were reviewed on 2026-12-23 and not adopted in this
version. The 74k1 kit patches 15 to 17 and the upstream TensorFold 1.4.x Metal line are separate work.
