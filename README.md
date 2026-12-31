# DeepSeek-V4.1-Flash-1214 · EXL3-YAQA 2.86 bpw + L10-35 overlay · TensorFold TP2 (2x GB10)

A serving recipe for **DeepSeek-V4.1-Flash-1214** at 1,048,576 tokens of context, 16 streams, images, prefix caching in
every slot, chats that survive a restart, and a CUDA context-search kernel that makes long prompts read faster. It is
[MiaAI-Lab's v1.6.1 two-Spark recipe](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/tree/v1.6.1)
plus PLI Labs' 63-patch reading/decode set (`0201`-`0263`), upstream `0136` (unoffered DSML tool calls), hackenschere's `0137` and `0138`, eleven rebased lab patches (`0301`-`0311`), five 2026-12-30 patches (`0312`-`0316`), two 2026-12-31 patches (`0317`, `0318`: async Engram workers and `response_format` with auto tools), a launcher patch, a long-prompt kernel patch and the settings below.

Everything here was measured on a 2x GB10 pair (128 GB unified memory each, two RoCE rails) in December 2026. The server
listens on `:8888` and names the model `DeepSeek-V4.1-Flash-1214`. **The weights are not hosted here.**

## Credits and attributions

- **The model and its Engram tables**: [DeepSeek-AI](https://huggingface.co/deepseek-ai),
  [DeepSeek-V4.1-Flash-1214](https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214) (MIT).
- **The 2.86 bpw pack and the overlay**: [74k1](https://huggingface.co/74k1),
  [EXL3-YAQA](https://huggingface.co/74k1/DeepSeek-V4.1-Flash-1214-EXL3-YAQA) and
  [EXL3-YAQA-ablit](https://huggingface.co/74k1/DeepSeek-V4.1-Flash-1214-EXL3-YAQA-ablit) (MIT).
- **The recipe**: [MiaAI-Lab](https://github.com/MiaAI-Lab), v1.6.1 (Apache-2.0): launcher, image build, vision sidecar,
  test tools and patches `0001` to `0135`. Its
  [CREDITS.md](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/blob/v1.6.1/CREDITS.md) names
  everyone behind those.
- **The engine**: [TensorFold](https://github.com/ashhart/TensorFold) by [ashhart](https://github.com/ashhart) and
  contributors, pinned at
  [`83b5b7f1`](https://github.com/ashhart/TensorFold/tree/83b5b7f186570f74066f31454b43f499d54a8628) (Apache-2.0).
- **Engine patches `0201`-`0263` (the reading and writing set) and patch `0137`:** [PLI Labs](https://github.com/ProprietaryLegal) / [DGX-MegaSpeed-Honeypot-DeepSeek-V4.1-Flash-1214-EXL3-2xDGX-Spark-TP2](https://github.com/ProprietaryLegal/DGX-MegaSpeed-Honeypot-DeepSeek-V4.1-Flash-1214-EXL3-2xDGX-Spark-TP2) (Apache-2.0); `0137` from its recipe patches, authored by [hackenschere](https://github.com/hackenschere).
- **Patches `0138` (`SESSION_REWIND`), `0139` (engram.wkv FP8 keeps the release values):** [hackenschere](https://github.com/hackenschere), [PR #316](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/316)
  and [PR #320](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/320).
- **Patches `0146`-`0147` (chat tokenizer memo), `0150` (JSON-escape lookup), `0151` (lin2 17-64 rows), `0152`-`0155` (full-disk sessions, PTX fence, vision prompt memo, prefill owe-alone):** [volfco](https://github.com/volfco), [PR #331](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/331), [PR #338](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/338), [PR #339](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/339) and [PR #341](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/341).
- **Scripts (`SESSION_DISK_KEEP` session-folder trim at start):** [volfco](https://github.com/volfco), [PR #342](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/342).
- **Patches `0160`-`0161`** (bounded prepared-image vision cache, [volfco](https://github.com/volfco), [PR #228](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/228); small chat saves for a chat in memory, this repo) and **`0162`** (prefill keep-on-cancel and optional checkpoints, [volfco](https://github.com/volfco), [PR #267](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/267)): renumbered from `0136`-`0138` in v1.1.0.
- **`stream-search.patch`** (CUDA context-search kernel for long prompts): [hackenschere](https://github.com/hackenschere),
  [PR #318](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/318).
- **Patch `0136` (unoffered DSML tool calls):** [plotarmordev](https://github.com/plotarmordev), [PR #372](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/372).
- **Patches `0312`-`0315` (from `0177`, `0185`, `0182`, `0175`) and the L2PF defaults (PR #381/#364):** [volfco](https://github.com/volfco), [PR #368](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/368), [PR #375](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/375), [PR #371](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/371), [PR #370](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/370), [PR #381](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/381), [PR #364](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/364).
- **Patch `0317` (upstream `0190`, parked async Engram io_uring workers):** aliasocracy, NVIDIA/hyperflare-inference #1351, local-inference-lab/hyperflare-recipes #839; merged into MiaAI-Lab v1.7.0.
- **Patch `0318` (upstream `0192`, tools with `response_format`):** [lxman](https://github.com/lxman), [PR #386](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/386).
- **The house bench**: `kit_bench.py` from [bertholomus](https://github.com/bertholomus)'s
  [two-Spark recipe](https://github.com/bertholomus/deepseek-v4.1-tensorfold-tp2-2xgb10) (Apache-2.0).
- **The EXL3 format**: [exllamav3](https://github.com/turboderp-org/exllamav3) by
  [turboderp](https://github.com/turboderp-org) (MIT).

## Results at a glance

Measured 2026-12-31 on the v2.2.0 build unless a row says otherwise. Previous v2.1.0 / v2.0.0 / v1.1.0 rows are kept in `results/`.

| Metric | Result |
|---|---|
| House bench, 1 stream, 384 tokens, median of 3 | **coding 127.9 · prose 66.3 · structured 163.3 tok/s** (v2.2.0, 2026-12-31; idle arm1 pass 129.1 · 66.5 · 164.2; v2.1.0 129.1 · 67.0 · 164.2, decode level within its 1-2 % spread) |
| Several streams at once, 256 tokens each, total | 1 stream 61.8 · 2 streams 97.8 · 4 streams 138.5 · 8 streams 187.3 · **16 streams 215.7 tok/s** (v2.1.0, not re-run on v2.2.0) |
| Reading a new prompt, 8K / 32K / 64K | **4,194 / 4,712 / 4,786 tok/s** (v2.2.0; 32K +8 % over v2.1.0 4,382; 64K new; 2K level near 3,000) |
| Reading a long prompt | 43K **9.5 s (4,334 tok/s)**; 98K **21.4 s (4,395 tok/s)** (v2.1.0, not re-run); 136K 37.71 s and 483K 159.37 s on the 2026-12-23 kernel (not re-run) |
| 432K needle | 413,850 tokens exact, 134.0 s (2026-12-20, not re-run) |
| Prompt cache in an agent chat | `prompt_reuse 40000` OK: 33,027-token chat cold then 100 % cached, 0.3-0.4 s per turn (2026-12-31) |
| Memory left after loading | active ~111.7 GB unified per node; **9.2 GiB** available after checks; prepared key `73fee4da...` unchanged (44 read / 0 built); warm boot **49 s** (loaded 43.4 s) (2026-12-31) |
| Images | 22 of 22 image-order checks (2026-12-31) |
| Refusals | 3 of 40 on a HarmBench subset, all 4 harmless controls answered (2026-12-20, overlay r8_a2, not re-run) |
| Smoothness, mixed read + replies | c2 agg 47.2 tok/s, p95 185 ms, p99 565 ms, max 828 ms (12 gaps >500 ms); c3 agg 64.9 tok/s, p95 178 ms, p99 584 ms, max 880 ms (v2.1.0, not re-run on v2.2.0) |

**General quality (2026-12-25 panel, this pack and overlay):** MMLU-50 0.900, AIME-2025-10 1.000, HumanEval-50 0.980,
BFCL-50 0.900; seeded MMLU-200 91.5%, GSM8K-100 97.0%. Same panel, cloud `deepseek-flash`: 0.92 / 0.800 / 0.992 / 0.880.
Local equals the cloud within sample noise (small N: MMLU-50 about ±4%, AIME-10 about ±13%). GPQA, LiveCodeBench, IFEval
and MBPP+ remain unmeasured. The quality rows in the
[1017 repository](https://github.com/Yushell/DeepSeek-V4.1-Flash-1017-2.7bpw-Keys-TensorFold-PT2) belong to that model
and do not carry over. See [What is not measured here](#what-is-not-measured-here).

## What this adds to stock v1.6.1

| Change | What you get | Setting |
|---|---|---|
| `0201`-`0263` (PLI Labs) | Prompt reading: 2K/8K/32K 2,512/3,045/3,444 to **3,032/4,160/4,382 tok/s**; 43K 9.5 s, 98K 21.4 s; more streams (c1..c16 **61.8/97.8/138.5/187.3/215.7**) | the `EXTRA_ENV` block in `config/local.sh.example`; `TF_DSV41_ROUTER_WIDE=1` needs `PF_ROUTER_TC=0`; `ENDING_FIRST=1` needs `PREFILL_OLDEST_PCT=0` |
| `0136` (upstream #372, plotarmordev) | Well-formed DSML calls to tools not in `tools[]` (or tools omitted) parse as `tool_calls` instead of being dumped into content | always on |
| `0137` (hackenschere) | One key selection for every context length while writing (`topk_wide`) | on |
| `0138` (`SESSION_REWIND`, upstream #316) | Opt-in: an edited or shortened chat resumes where it changed | `SESSION_REWIND=0` default |
| `0301` (`0139`, upstream #320) | `ENGRAM_WKV_FP8=1` keeps the release's FP8 values | `ENGRAM_WKV_FP8=0` here |
| `0302`-`0308` (`0147`, `0150`, `0151`, `0153`, `0154`, `0161`, `0165`) | Opener scan, JSON-copy drafts, `lin2` 17-64 rows, PTX memory-model fences, `prompt_memo` with `VISION=1`, delta saves for a chat in memory, DSML auto grammar (`0308` re-adapted to `0136`) | always on |
| `0309` (`0160`, upstream #228) | Bounded prepared-image cache for the vision sidecar | `VISION_CACHE_MIB=128` |
| `0310` (`0166`) | Engram IO reap timeout (60 s wait default) | always on |
| `0311` (`0169`, upstream #361) | Certified 4-bit LM-head screen | `HEAD_SCREEN=4` |
| `0312` (`0177`, upstream #368, volfco) | Engram reader and NVMe keepalive leave the plan thread's CPU (~0.6 ms less a round on upstream main) | always on |
| `0313` (`0185`, upstream #375, volfco) | `TF_DSV41_BUS_PIECES=4` / `BUS_LEAD_US=18`: decode prefetches share the memory bus (upstream +1.8 % one writer; here ~+2 % coding on top of the L2PF defaults) | `EXTRA_ENV` |
| `0314` (`0182`, upstream #371, volfco) | `TF_DSV41_DRAFT_TOPK=1`: sampled drafts from the best top_k scores (top-k probe here +6 % prose / +6.6 % code; greedy unchanged) | `EXTRA_ENV` |
| `0315` (`0175`, upstream #370, volfco) | `TF_DSV41_PF_MHC_STORES`: 16-byte mHC stores (ported, **left off** — no isolated A/B here) | off |
| L2PF defaults (upstream #381/#364, volfco) | `L2PF_O_MB=6`, `L2PF_F_MB=10.75`, `L2PF_PACE_GBPS=200`, `L2PF_X_MB=9`: here +2 % coding / +6 % prose / +3 % structured | `config/local.sh.example` |
| `0316` (lab) | adaptations of the 0136+0308 pair and the new patches to this stack | always on |
| `0317` (upstream `0190`, aliasocracy / Hyperflare-inspired) | Parked async Engram `io_uring` worker pool (`ENGRAM_ASYNC=1`, 2 lanes, depth 1024): cold prefill 32K **4,712-4,753** and 64K **4,747-4,864** tok/s vs 4,304-4,421 with it off (+8-10 %); decode level | `EXTRA_ENV` |
| `0318` (upstream `0192`, PR #386, lxman) | `tool_choice: auto` grammar combines with JSON Schema structured output; `response_format` no longer suppresses auto tool calls | always on |
| Launcher patch | `EXTRA_ENV` forwarding, session-folder trim, launcher checks and tests | always on |
| `stream-search.patch` (upstream #318) | Long prompts read faster on the 2026-12-23 kernel (136K -11.8 %, 505K -27.2 %) | `STREAM_SEARCH=1` default |

Not in v2.2.0: `0141` and `0142` are superseded by PLI `0217` and `0208`; `0146` by PLI `0223` TOKEN_CACHE. Deferred:
`0152` full-disk cache cost, `0155` prefill owe-alone/finals billing, `0162` prefill checkpoints, `0163` engram/router
launch contracts, `0168` session identity evict/disk-fault survival. Ported but off: `0315` (`0175` PF_MHC_STORES,
A/B level here). Not carried from upstream v1.7.1/v1.7.2: `PREFILL_FAST` (#380; our prefill is already above its band),
`#376` (overlaps PLI `0225`), `#374`/`#365`/`#369` (small decode/prefill wins; conflict with this PLI stack and need a
real rebase), `0196` (DSML parser rewrite conflicts; `0308` already covers the auto-grammar opener), `0191` (fixes a
regression from upstream `0162` which our v1.6.1 base never carried), `0193` (opt-in alias, not needed), and
`0174`/`0178`/`0179`/`0184`. `ENGRAM_X8=1` fails `EngramX8NoMatrix` and `SEARCH_FIRST=1` fails
`SearchFirstNeedsFloatCompressor` on the YAQA pack; `NON_BOS_GUARD=1` (reply change) is left off; `PREFILL_SHARE=0.8`
and `PREFILL_DECODE_ROWS=2048/4096` measured level and are not set.

Details, sources and the exact differences from each PR: [patches/README.md](patches/README.md).

## Long-prompt reading: the STREAM_SEARCH kernel

From about 8,000 prompt tokens on, reading a prompt searches the whole context for each row's 512 best keys. On v1.6.1 that runs a compiled Triton kernel (`_stream_rb2`), which unpacks each block of 64 keys again for every two rows.
PR #318's kernel (`tools/stream_search/stream_search.cu`) is the same selection in CUDA, sharing one unpacked block
between eight rows.

| Prompt tokens | v1.6.1, Triton | with STREAM_SEARCH | Change |
|---:|---:|---:|---:|
| 130,272 | 42.74 s | **37.71 s** | -11.8% (3,048 to 3,454 tok/s) |
| 483,815 | 218.84 s | **159.37 s** | -27.2% (2,211 to 3,036 tok/s) |

- **Why it is safe to swap.** `prepare.sh` compiles the kernel with the image, then compares its output against the
  Triton kernel on the GPU, list by list, and swaps only if no list differs in keys or scores. Here: 0 of 20,516
  single-split and 0 of 90,516 many-split lists differed; kernel alone 72.3 to 22.0 ms (3.29x) and 554.6 to 159.9 ms
  (3.47x); 6 of 6 kernels swapped. If a later engine changes `_stream_rb2`, the swap script skips it and the Triton
  kernel stays.
- **Unchanged rows.** House bench, 2K/8K/32K prefill, decode and concurrency, and greedy replies at short context.
- **Switch.** `STREAM_SEARCH=1` is the default; `STREAM_SEARCH=0` puts the Triton kernels back. Changing it reruns
  `prepare.sh` at the next start. The kernel source hash is part of the prepared-state marker.

## Small chat saves

The engine keeps a chat's newest turns in memory, about 22 of them here. After that, every new turn pushes an older
one out to NVMe on both nodes, and the next turn waits for that write. Stock, each of those writes is the whole
conversation: about 1.2 GB at 700K tokens.

The engine has a switch for writing only the new part (`TF_DSV41_SESSION_DELTA=1`), but it did nothing for a chat in use,
because it only applied to chats reopened from disk. Patch `0137` makes it work for a chat that stays in memory.

| | Whole saves | `SESSION_DELTA=1` with `0137` |
|---|---|---|
| Size of a save at 414K to 443K tokens | 774 to 807 MB | 14 to 18 MB (the first one 47 MB), a full copy every 8th save |
| Time to write it | 155 to 163 ms | 12 to 13 ms |
| 24 turns in all | about 19 GB (calculated) | 2.72 GB |
| First token with 700 new tokens | 1.79 s, chat at 396K to 413K | 1.57 s at 415K to 469K, 1.73 s at 476K to 502K |
| Decode, prompt reading, memory | | unchanged |

- **What it is worth.** On a healthy drive, about 0.1 to 0.2 s a turn and far less writing. On a drive that stalls it
  matters much more: with one node's NVMe at 97% full, 6 of 45 test writes of 1.17 GiB took over 1 s and the worst took
  13.6 s, and about 1 follow-up in 10 waited 4.5 to 12 s. With space freed (75% full), the worst of 45 writes was 0.26 s.
- **What it costs.** A small save needs the full copy before it. If that file is damaged, up to seven later saves go
  with it and the chat falls back to an older one.
- **It fails silently.** An upgrade that drops `0137` goes back to whole saves and nothing says so. Check with
  `scripts/session_saves.py` (see [Verify it](#verify-it)).

## Serve it

Hardware, link and disk needs are the recipe's own: see its
[Requirements](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/tree/v1.6.1#requirements). On top of
its numbers allow about 98 GiB a node for prepared weights and 64 GiB for saved chats.

1. **Get the recipe and add the patches:**

   ```bash
   git clone --branch v1.6.1 https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks dsv41-1214
   git clone https://github.com/Yushell/DeepSeek-V4.1-Flash-1214-EXL3-YAQA-2.86bpw-Ablit-TensorFold-TP2 lane
   cd dsv41-1214
   cp ../lane/patches/01*.patch zig/patches-upstream/
   git apply ../lane/patches/stream-search.patch
   git apply ../lane/patches/launcher-v1.6.1.patch
   bash -c 'source scripts/config.sh; echo "$IMAGE"'
   ```

   The last line must print `tensorfold-dsv41:dsv41-mul1-tp2-7cee35c229ce`. (Apply `stream-search.patch` before the
   launcher patch; the launcher patch was built on top of it.) That tag is a hash of the patches, the
   Dockerfile and the engine pin, so a match means the build is the one measured here.

2. **Get the weights** on the first node, about 194 GiB:

   ```bash
   hf download 74k1/DeepSeek-V4.1-Flash-1214-EXL3-YAQA --local-dir ~/models/hf/DeepSeek-V4.1-Flash-1214-EXL3-YAQA
   ```

   To serve the pack as published, point `MODEL_DIR` at that folder and skip the next step.

3. **Optional: the overlay.** It replaces 104 tensors in layers 10 to 35 and removes most refusals. Accept the terms on
   its page first, then graft it into a second folder with the publisher's script:

   ```bash
   cd ~/models/hf
   hf download 74k1/DeepSeek-V4.1-Flash-1214-EXL3-YAQA-ablit --include "r8_a1.5/*" --local-dir yaqa-overlay
   docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -v "$PWD:/m" -w /m nvcr.io/nvidia/pytorch:26.07-py3 \
     python3 yaqa-overlay/r8_a1.5/apply_wo_b_graft.py --src DeepSeek-V4.1-Flash-1214-EXL3-YAQA \
       --wo-b yaqa-overlay/r8_a1.5/exl3_wo_b_l10_35.safetensors --dst DeepSeek-V4.1-Flash-1214-EXL3-YAQA-ablit
   ```

   `ABLIT_META.json` in the new folder must say 104 tensors were edited, and `native-extra.safetensors` must be there
   too. The script version we used left that file out; hard-link it from the first folder.

   **The overlay variant measured here is `r8_a2`, which the publisher has since removed from the download page.**
   `r8_a1.5` is the closest one still listed: it refused 16 of 40 in a 40-prompt screen against 5 of 40 for `r8_a2`.
   The publisher's current default, `r1_a2`, was not tested here.

4. **Write the config:** copy [`config/local.sh.example`](config/local.sh.example) to `scripts/local.sh` and fill in the
   first block.

5. **Prepare and start:**

   ```bash
   ./scripts/prepare.sh    # builds the image, syncs the weights, downloads and packs Engram, builds the GPU kernels
   ./start.sh              # second node first, then this one, then a smoke test
   ```

   With the weights in place, `prepare.sh` takes about 35 to 45 minutes here (the kernel comparison adds about 18 minutes
   when `STREAM_SEARCH=1`). The first start after an image change takes about 10 minutes because it writes the prepared
   forms; later starts take 2 to 6 minutes.

## Verify it

From the recipe checkout, against the running server. With `API_KEY=1` the tools find the key by themselves; only
`vision_order.py` needs `--api-key-file ~/.local/state/dsv41-tensorfold/api-key`.

```bash
bash ../lane/scripts/verify.sh              # fast gates, about 4 minutes
bash ../lane/scripts/verify.sh --deep       # adds the 136K/505K prefill pair and a 432K needle
```

Or one gate at a time:

```bash
python3 tools/smoke.py
python3 tools/toolcheck.py
python3 tools/anthropiccheck.py
python3 tools/prompt_reuse.py 40000 --require-counter    # later turns must be about 99% cached
python3 tools/validate.py http://127.0.0.1:8888
python3 tools/vision_order.py                            # 22 of 22
python3 -I tools/exact.py record --out exact.json        # 39 cases, see the note below
python3 -I tools/bench.py --suite prefill --prefill-sizes 136k,505k --reps 1 --salt 20261223 --out prefill-deep.json
```

**Are the small saves working?** Run a chat past 25 turns, then on either node:

```bash
sudo python3 ../lane/scripts/session_saves.py \
  ~/.cache/dsv41-tensorfold/sessions-DeepSeek-V4.1-Flash-1214-EXL3-YAQA-ablit
```

The chat's line must show deltas. `--verify` also checks every save against its checksum, which is worth doing after a
power cut.

**Does a chat survive a crash?** `scripts/deep_chat.py` builds a long synthetic chat with codes hidden in it, grows it
turn by turn, and asks for the codes back. The long-chat rows above were measured with it:

```bash
chat() { python3 ../lane/scripts/deep_chat.py --url http://127.0.0.1:8888 --state chat.json \
           --api-key-file ~/.local/state/dsv41-tensorfold/api-key "$@"; }    # no key file with API_KEY=0
chat --init-tokens 420000 --turns 45 --label before --out before.json
chat --recall --label before --out recall-before.json
# kill both ranks, start again, then:
chat --recall --label after --out recall-after.json
```

## Notes and gotchas

- **v1.6.1 changes the saved-chat identity.** The new `session_identity.zig` hashes more of the layout, so chats saved by
  older builds are not reconciled; their old session directory stays on disk and can be removed.
- **A crash costs the newest turns' cache, not the chat.** Those turns are kept only in memory. After a hard kill our
  475,439-token chat resumed at 451,456 tokens and read the rest again: 16.8 s to the first token, once.
- **Keep space free on both drives.** Every save is written on both nodes and the slower one sets the pace.
- **The server does not come back by itself after a power cut.** The containers have no restart policy: run
  `./start.sh`.
- **Faster prompt reading changes the wording.** With the FP8 prefill switches on, greedy replies differed from the same
  engine without them in 33 of 39 test cases (2026-12-18). Every pass/fail check passed, but do not expect word-for-word
  equality with a stock build. The STREAM_SEARCH kernel selects the same keys and scores as Triton and matched the
  recorded short-context replies.
- **At 16 streams a greedy reply can differ from the same prompt run alone.** The engine's drafting can settle a near-tie
  either way ([issue #160](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/issues/160)).
  `validate.py` compares 8 at once and matched 8 of 8.
- **`exact.py` can fail `resume_2` and `resume_3` with `cached=0` on a healthy build.** Saves sit on a 16-token grid, and
  with some random salts the save point lands one token past the text the prompts share. On 2026-12-23 the divergence
  was at token 7949 against a save point at 7952; rerunning the same binary with `--like` a record whose salt passes
  resumed both with 7952 cached tokens. Run with `--like <a passing record>` before calling it a fault.
- **`PREFILL_OLDEST_PCT=25` protects long prompts.** With three clients sending 6.6K-token prompts nonstop, a
  98,225-token prompt was still unanswered after 248 s at 0, and finished in 183.9 s at 25. The price: the slowest short
  request went from 12.5 to 57.4 s (2026-12-17, 8 slots).
- **`VISION_IDLE_UNLOAD_S=0` keeps the image model loaded.** The recipe's 60 s default frees memory but adds about 5 s to
  the first image after a pause.
- **Both rails need MTU 4500 that survives a reboot.** Set it in netplan; the launcher prints what it finds.

## What is not measured here

- No general quality benchmark on this pack and overlay (see above); only the gates listed in [Verify it](#verify-it),
  the refusal screen (one 40-prompt subset, 2026-12-20) and the needle rows were run.
- The 942,597-token needle row is from the first build (2026-12-15) and was not repeated on v1.6.1.
- The overlay measurements were made with `r8_a2`, no longer listed by the publisher; `r8_a1.5` and `r1_a2` differ in the
  refusal screen and were not re-run through the timing rows.
- Greedy replies can differ from stock wording (FP8 prefill) and between concurrent and solo runs at 16 streams
  (issue #160).
- Open MiaAI-Lab PRs #315, #316, #317, #319 and #320 were not adopted in this version.

## Credits

- Model and Engram tables: [DeepSeek-AI](https://huggingface.co/deepseek-ai),
  [DeepSeek-V4.1-Flash-1214](https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214).
- Pack and overlay: [74k1](https://huggingface.co/74k1),
  [EXL3-YAQA](https://huggingface.co/74k1/DeepSeek-V4.1-Flash-1214-EXL3-YAQA),
  [EXL3-YAQA-ablit](https://huggingface.co/74k1/DeepSeek-V4.1-Flash-1214-EXL3-YAQA-ablit).
- Recipe: [MiaAI-Lab](https://github.com/MiaAI-Lab),
  [DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks v1.6.1](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/tree/v1.6.1)
  and its [CREDITS.md](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/blob/v1.6.1/CREDITS.md).
- Engine: [TensorFold](https://github.com/ashhart/TensorFold) by [ashhart](https://github.com/ashhart) and contributors,
  pinned at [`83b5b7f1`](https://github.com/ashhart/TensorFold/tree/83b5b7f186570f74066f31454b43f499d54a8628).
- Patches `0160`, `0162`, `0138`, `0139`: [volfco](https://github.com/volfco) and [hackenschere](https://github.com/hackenschere),
  [PR #228](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/228),
  [PR #267](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/267),
  [PR #316](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/316),
  [PR #320](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/320).
- Patches `0146`-`0147`, `0150`-`0155` and the session-folder trim: [volfco](https://github.com/volfco),
  [PR #331](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/331),
  [PR #338](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/338),
  [PR #339](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/339),
  [PR #341](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/341),
  [PR #342](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/342).
- Patch `0161` and the launcher patch: this repository.
- `stream-search.patch`: [hackenschere](https://github.com/hackenschere),
  [PR #318](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/pull/318).
- House bench: `kit_bench.py` from [bertholomus](https://github.com/bertholomus),
  [deepseek-v4.1-tensorfold-tp2-2xgb10](https://github.com/bertholomus/deepseek-v4.1-tensorfold-tp2-2xgb10).
- EXL3 format: [exllamav3](https://github.com/turboderp-org/exllamav3) by
  [turboderp](https://github.com/turboderp-org).

**Licenses:** this repository's scripts, config and notes are Apache-2.0. The patches are Apache-2.0, as the recipe and
TensorFold are. The model, the pack and the overlay are MIT at their sources. Not affiliated with any of the authors
above.
