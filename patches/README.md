# Patches for DeepSeek-V4.1-Flash-1214 (EXL3-YAQA 2.86 bpw + L10-35 overlay)

Thirteen engine patches plus two recipe patches on top of
[MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks)
tag **v1.6.1** (`1035d447`), which pins [ashhart/TensorFold](https://github.com/ashhart/TensorFold) at `83b5b7f1`.
v1.6.1 carries upstream patches `0001` to `0135`. v1.1.0 adds ten patches carried from seven open PRs plus the
repository's own three, renumbered `0160` to `0162` (were `0136` to `0138`).

| File | Where it goes | What it does | Where it comes from |
|---|---|---|---|
| `0138-dsv41-0138-resume-edited-prompt.patch` | `zig/patches-upstream/` | Opt-in `SESSION_REWIND=1`: a chat that changed in the middle (edit, shorten, fork) resumes where it parts from a saved state; 137K chat at 90%: 56 to 7.7 s to first token | [hackenschere](https://github.com/hackenschere), [PR #316](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/316) |
| `0139-dsv41-0139-engram-fp8-keeps-release-values.patch` | `zig/patches-upstream/` | `ENGRAM_WKV_FP8=1` packs the release's FP8 values with power-of-two scales (was 83-85% of values rounded); Tensor Core kernel from 9 rows | [hackenschere](https://github.com/hackenschere), [PR #320](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/320) |
| `0146-tokenizer-0146-keep-a-chat-s-messages-between-normalized-role-tokens.patch`, `0147-server-0147-look-for-a-chat-s-reply-openers-once-not-from-every-turn.patch` | `zig/patches-upstream/` | Chat tokenizer memo and opener scan; short follow-ups in long chats start sooner (-29% TTFT at 100-200K) | [volfco](https://github.com/volfco), [PR #331](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/331) |
| `0150-dsv41-0150-json-copy-shadow-lookup-proposer.patch` | `zig/patches-upstream/` | Drafts across JSON-escaped code copies (+22 to +39% tok/s author-measured) | [volfco](https://github.com/volfco), [PR #338](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/338) |
| `0151-dsv41-0151-mid-m-lin2-multi-tile.patch` | `zig/patches-upstream/` | `lin2` lanes2 kernel covers 17-64 rows (-10.5% ms/round, +16.6% at 4-stream copy) | [volfco](https://github.com/volfco), [PR #339](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/339) |
| `0152-sessions-0152-a-full-disk-costs-the-cache-not-the-request.patch`, `0153-dsv41-0153-ptx-mcm-acqrel-fence-router-and-x3ld-epi.patch`, `0154-server-0154-enable-prompt-memo-for-text-requests-with-vision.patch`, `0155-core-0155-prefill-owe-alone-and-runfinals-billing.patch` | `zig/patches-upstream/` | Full-disk sessions drop cache entries instead of failing requests; PTX memory-model fences; `prompt_memo` works with `VISION=1`; `PREFILL_OWE_ALONE=0` removes phantom fairness debt | [volfco](https://github.com/volfco), [PR #341](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/341) |
| `0160-dsv41-0160-bounded-prepared-image-cache-for-the-vision-sidecar.patch` | `zig/patches-upstream/` | Bounded cache of prepared image payloads keyed to the vision sidecar (`VISION_CACHE_MIB=128`; 696 ms to 0.27 ms) | [volfco](https://github.com/volfco), [PR #228](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/228); renumbered from 0136 |
| `0161-sessions-0161-ram-resume-delta-origin.patch` | `zig/patches-upstream/` | A turn resumed from a chat in memory writes only the pages added since the turn it resumed (`SESSION_DELTA=1`); a full copy every 8th save | this repo; renumbered from 0137 |
| `0162-dsv41-0162-prefill-checkpoints-and-keep-on-cancel.patch` | `zig/patches-upstream/` | Keeps the rows a prompt reached when its client disconnects mid-prefill; optional snapshots (`PREFILL_SAVE_ROWS`, off here) | [volfco](https://github.com/volfco), [PR #267](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/267); renumbered from 0138, context refreshed for the carry |
| `launcher-v1.6.1.patch` | the checkout (`git apply`) | Validates and forwards `SESSION_DELTA`, `PREFILL_SAVE_ROWS`, `VISION_CACHE_MIB`, `SESSION_REWIND`, `SESSION_DISK_KEEP`, `SESSION_DISK_FLOOR_GIB`, `PREFILL_OWE_ALONE`; PR #342's session-folder trim (`scripts/nodes.sh`, `start.sh`); tests | this repo; includes [PR #342](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/342) (volfco) |
| `stream-search.patch` | the checkout (`git apply`) | `tools/stream_search/` CUDA context-search kernel, `STREAM_SEARCH` switch (default 1), prepare-time compile/compare/swap | [hackenschere](https://github.com/hackenschere), [PR #318](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/318) |

Apply order on a fresh v1.6.1 checkout:

```bash
cp ../lane/patches/01*.patch zig/patches-upstream/
git apply ../lane/patches/stream-search.patch
git apply ../lane/patches/launcher-v1.6.1.patch
bash -c 'source scripts/config.sh; echo "$IMAGE"'
```

The last line prints `tensorfold-dsv41:dsv41-mul1-tp2-7cee35c229ce`. The image tag is a hash of the engine pin, the
Dockerfile and every file in `zig/patches-upstream/`, so a matching tag means the patch set and engine pin are what
produced the measurements. Checked on a clean v1.6.1 clone (2026-12-27): 147 patches, both `git apply` pass,
`scripts/test_scripts.py` runs 240 tests OK and `scripts/test_stream_search.py` passes. The engine stack
(`0001`-`0162` in order, 147 files) also applies cleanly to vanilla TensorFold `83b5b7f1` and passes the Zig host
suite (`test-dsv41-env-host` 33/33, `test-sessions-writes-host` 3/3, `test-dsv41-kv` 68/68,
`test-prefill-service-host` 60/60, `test-lane-api-host` 1180/1180, `test-server-cpu`).

Notes on the v1.1.0 carry:

- `0161` and `0162` were regenerated for the new patch order (the PR stack moved the end of `store_test.zig`, the env
  count to `134, 76, 46, 55`, and `sched.zig`/`store.zig` contexts); the engine changes are unchanged.
- `0162` is the prefill keep-on-cancel/checkpoint patch; `0138` is the session rewind patch. Both keep the numbers the
  open PRs assigned (`0138` collides on purpose: `0138-dsv41-0138-prefill-...` sorts before `0138-dsv41-0138-resume-...`).
- `ENGRAM_WKV_FP8`: v1.1.0 ships `ENGRAM_WKV_FP8=0` in `config/local.sh.example` (exact 16-bit engram values; measured
  about 1% faster than `=1` with 0139 on this lane, at 157 MB/Spark). `=1` keeps the release values with 0139.
- `SESSION_REWIND=0` (opt-in), `PREFILL_OWE_ALONE=0`, `SESSION_DISK_KEEP=2`, `SESSION_DISK_FLOOR_GIB` unset (engine 8)
  match the shipped `scripts/local.sh`.
- Not carried from the open queue: #315 (DSML alias), #317 (`topk_wide`), #321/#324/#328 (opt-in prefill prefetch),
  #325 (`ENGRAM_X8`), #343 (router exact; skipped with `PF_ROUTER_TC=1`), #334 (`top_k` only; no client `top_k`),
  #347 (FP16 `x3gm3`; lane runs `PF_MOE_FP8=1`), #340/#345/#348.

Every file here is Apache-2.0, as the recipe and TensorFold are.
