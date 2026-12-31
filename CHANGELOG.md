# Changelog

## v2.2.0 · 2026-12-31

Improvement window on top of v2.1.0: upstream Mia v1.7.2 patch `0190` (parked async Engram `io_uring` workers) and
`0192` (`tool_choice: auto` with `response_format`), ported as `0317` and `0318`. Branch `lab/20261231-v22` `bf5fa3c`;
**218 engine patches**; image `tensorfold-dsv41:dsv41-mul1-tp2-4cb2289ba84f` (same TensorFold `83b5b7f1` pin);
prepared key `73fee4da...` unchanged (44 read / 0 built, loaded 43.4 s, warm start 49 s); 9.2 GiB available after
checks. All gates pass: start smoke, `smoke`, `toolcheck`, `anthropiccheck`, `prompt_reuse` (100% cached), `validate`
(including concurrent == solo 8/8), `vision_order` 22/22; the 0192 live probe with `response_format` + `tool_choice:auto`
returned a `get_weather` tool call.

- **`0317` (upstream `0190`, aliasocracy / Hyperflare-inspired):** parked multi-lane async Engram `io_uring` worker
  pool, enabled with `TF_DSV41_ENGRAM_ASYNC=1 TF_DSV41_ENGRAM_IO_LANES=2 TF_DSV41_ENGRAM_IO_DEPTH=1024`. Three-way
  port against the v1.6.1 + PLI stack: keeps `remote.wait`, `engram_link`, remote-Engram open, and starts the async
  lanes under `engram_cpu.Guard.enter(.fast)`. Upstream test additions not carried.
- **`0318` (upstream `0192`, PR #386, lxman):** combines the auto tool grammar with JSON Schema / structured output;
  clean merge of `server.zig`, `tool_grammar.zig` and the two xgrammar tests.
- **Settings adopted:** `EXTRA_ENV += TF_DSV41_ENGRAM_ASYNC=1 TF_DSV41_ENGRAM_IO_LANES=2 TF_DSV41_ENGRAM_IO_DEPTH=1024`.
  A/B on the new image: prefill 32K **4,712-4,753** and 64K **4,747-4,864** tok/s vs 4,304-4,421 with it off (+8-10%);
  decode level (arm1 129.1 / 66.5 / 164.2; final 127.9 / 66.3 / 163.3; v2.1.0 129.1 / 67.0 / 164.2). IO_LANES=4 was
  level and reverted to 2. `PF_MHC_STORES=1` A/B was level/worse, left off.
- **Not carried:** upstream v1.7.1/v1.7.2 small perf patches `#374` (L2PF_O_LATE/REINDEX_FIRST), `#365` (GAP),
  `#369` (PF_W2_COMBINE) conflict against this PLI/upstream-v1.7.0 base and need a real rebase; `0196` conflicts in
  rewritten tool_parse code; `0191` targets a regression from upstream `0162` absent from our base; `0193` opt-in not
  needed; `PREFILL_FAST` (#380) still declined because our prefill is already above its band.
- **Record:** `results/window-2026-12-31.md`, raw JSON `results/v220-*.json`.
## v2.1.0 · 2026-12-30

Improvement window on top of v2.0.0: upstream `0136` (unoffered DSML tool calls) and five 2026-12-30 patches
(`0312`-`0316`), `0308` re-adapted to `0136`, and the L2PF defaults from upstream PRs #381/#364. Branch
`lab/20261230-upg` `5cc53b4`; **216 engine patches**; image `tensorfold-dsv41:dsv41-mul1-tp2-0a0b988bbd8c` (same
TensorFold `83b5b7f1` pin); prepared key `73fee4da...` unchanged (44 read / 0 built, warm boot 44.6 s). All gates pass:
smoke, toolcheck, anthropiccheck, prompt_reuse (99% cached, 0.5 s), validate, vision_order 22/22, `exact.py` 39 cases
0 errors (the two fresh-salt resume cache-hit checks are the known 16-token-grid flake; `--like` the passing v2.0.0
record gives 0 failed checks, cached 7952), toolchoice.

- **Patches:** `0136` upstream PR #372 (plotarmordev, merged 2026-12-29); `0312`=0177 (Engram reader leaves the plan
  CPU, volfco #368); `0313`=0185 (`TF_DSV41_BUS_PIECES`/`BUS_LEAD_US`, volfco #375); `0314`=0182 (`TF_DSV41_DRAFT_TOPK`,
  volfco #371); `0315`=0175 (`TF_DSV41_PF_MHC_STORES`, volfco #370, ported, left off); `0316` lab adaptations.
  `0308` (0165) re-adapted to `0136` (DSML openers list, `effective` loop, merged unoffered semantics in tests).
- **Settings adopted:** `L2PF_O_MB=6`, `L2PF_F_MB=10.75`, `L2PF_PACE_GBPS=200`, `L2PF_X_MB=9`, and
  `EXTRA_ENV += TF_DSV41_BUS_PIECES=4 TF_DSV41_BUS_LEAD_US=18 TF_DSV41_DRAFT_TOPK=1`. Not adopted: `PREFILL_SHARE=0.8`
  and `PREFILL_DECODE_ROWS=2048/4096` (A/B level, arms `arm3`/`arm4`); `NON_BOS_GUARD` off; `PF_MHC_STORES` off.
- **Measured on the pair (2026-12-30):** house bench **129.1 / 67.0 / 164.2 tok/s** (coding / prose / structured)
  vs 124.0 / 62.8 / 156.8 (v2.0.0, +4.1 / +6.7 / +4.7 %); multi c1/2/4/8/16 **61.8 / 97.8 / 138.5 / 187.3 / 215.7**
  vs 59.8 / 95.4 / 136.3 / 181.0 / 212.8; prefill 2K/8K/32K **3,032 / 4,160 / 4,382** vs 3,031 / 4,240 / 4,453
  (level / -1.9 % / -1.6 %); 43K 4,334 t/s, 98K 4,395 t/s; smooth c2 agg 47.2 p95 185 p99 565 max 828 (gt500 12).
  The L2PF defaults alone measured +2 % coding / +6 % prose / +3 % structured over two base runs and three L2PF
  boots; `BUS_PIECES` + `DRAFT_TOPK` added ~+2 % coding on top (top-k sampled probe: +6 % prose, +6.6 % code).
- **Session identity:** the L2PF values change the session semantics hash (new namespace; the 169 saved chats
  reconcile only under the v2.0.0 settings; old namespace kept for rollback). A deep chat re-prefills once on its next
  turn under the new settings.
- **Not carried / ported:** #380 PREFILL_FAST (5 patches, 8.4k lines; our prefill is already in its band), #376 row
  split (overlaps PLI 0225 `INDEX_TP_SHARD`), #374/#369/#378/#365/#366/#379 (0174/0178/0179/0184; conflict cost vs
  gain, left for a later window).


## v2.0.0 · 2026-12-28

PLI window: the PLI Labs reading/decode set (`0201`-`0263`, 63 engine patches) on Mia v1.6.1, plus the eleven rebased
carry extras `0301`-`0311`. Branch `lab/20261228-pli` `d16312c`; 210 engine patches total; image
`tensorfold-dsv41:dsv41-mul1-tp2-4de58386807c` (same TensorFold `83b5b7f1` pin); prepared key `73fee4da...` (98 GiB,
warm boot 40.1 s). All gates pass: smoke, toolcheck, anthropiccheck, prompt_reuse, validate, vision_order 22/22,
`exact.py` 39 cases 0 errors 0 failed checks, toolchoice.

- **Sources:** `0201`-`0263` from [PLI Labs' DGX-MegaSpeed-Honeypot recipe](https://github.com/ProprietaryLegal/DGX-MegaSpeed-Honeypot-DeepSeek-V4.1-Flash-1214-EXL3-2xDGX-Spark-TP2) (Apache-2.0), `0137` from the same set's recipe patches (hackenschere), `0138` unchanged, `0301`-`0311` rebased from the v1.1.0 set.
- **Measured vs v1.1.0 / carry2 (2026-12-28):** house bench **157.2 / 62.8 / 124.0** structured / prose / coding (+2.4 / +2.0 / +1.7 %); prefill 2K/8K/32K **3,031 / 4,240 / 4,453 tok/s** (+19 / +39 / +29 %), 43K in 9.4 s (4,384 tok/s), 98K in 21.2 s (4,444 tok/s); multi c1/2/4/8/16 **59.8 / 95.4 / 136.3 / 181.0 / 212.8 tok/s** (+5 / +12 / +11 / +13 / +12 %). Smooth c2: p95 284 -> 187 ms, avg TTFT 456 -> 255 ms, but p99/max 329/374 -> 546/835 ms (12 gaps >500 ms vs 0).
- **Settings:** `PREFILL_DECODE_ROWS=1024` (was 512), `PREFILL_OLDEST_PCT=0` (was 25; ENDING_FIRST needs 0), `PF_ROUTER_TC=0` (ROUTER_WIDE=1 conflicts), `COEF_LATE=1`, `LIN2_CLUSTER=1`, `MHC_PROJ_MIN_ROWS=2`, `L2PF_O_NO_IX=1`, `DENSE_PDL=1`, and the PLI `EXTRA_ENV` block. `ENGRAM_X8=0` (YAQA fails `EngramX8NoMatrix`), `SEARCH_FIRST` off (fails `SearchFirstNeedsFloatCompressor`), `NON_BOS_GUARD` off, `PREFILL_SHARE` kept 0.5.
- **Patch set:** v1.6.1 `0001`-`0135` + `0137` + `0138` + PLI `0201`-`0263` + `0301`-`0311` (210). Superseded and dropped: `0141` (PLI `0217`), `0142` (PLI `0208`), `0146` (PLI `0223` TOKEN_CACHE). Deferred: `0152`, `0155`, `0162`, `0163`, `0168`. Port fixes: `0211` duplicate helper removed, `0310` `reapReady` call dropped (Zig error-set loop).
- **Known incident and limit:** building the image beside the serving lane killed it (exit 137, 22:28-23:03 CST); `PREFILL_DECODE_ROWS=512` A/B gave -3.3 % prefill 32K and -6 % multi c2 with p99 unchanged, so 1024 is kept.


## v1.1.0 · 2026-12-27

Carry window: ten engine patches from seven open MiaAI-Lab PRs, the repository's own three patches renumbered
`0160`-`0162`, the session-folder trim, and `ENGRAM_WKV_FP8=0` in the example settings. Image
`tensorfold-dsv41:dsv41-mul1-tp2-7cee35c229ce` (same TensorFold `83b5b7f1` pin, 147 patches). All gates pass,
`exact.py` 39 cases 0 errors 0 failed checks, 445 saved conversations reconciled at boot.

- **Carried PRs (engine):** #316 `SESSION_REWIND` (`0138`, opt-in), #320 `ENGRAM_WKV_FP8` keeps the release values and
  the Tensor Core kernel from 9 rows (`0139`), #331 tokenizer chat memo and opener scan (`0146`-`0147`), #338 JSON-escape
  lookup drafts (`0150`), #339 `lin2` lanes2 kernel for 17-64 rows (`0151`), #341 full-disk sessions, PTX memory-model
  fences, `prompt_memo` with `VISION=1` and `PREFILL_OWE_ALONE` (`0152`-`0155`).
- **Carried PR (scripts):** #342 `SESSION_DISK_KEEP` trims older session identity folders at start (`scripts/nodes.sh`,
  `start.sh`).
- **Repository patches renumbered:** `0136` -> `0160`, `0137` -> `0161`, `0138` (prefill) -> `0162`; `0161` and `0162`
  regenerated for the new patch context, engine changes unchanged. `launcher-v1.6.1.patch` rebuilt on v1.6.1 +
  `stream-search.patch`.
- **Settings:** `ENGRAM_WKV_FP8=0` (exact 16-bit engram; measured ~1% faster than the fixed FP8 path on this lane, at
  157 MB/Spark). `SESSION_REWIND=0`, `PREFILL_OWE_ALONE=0`, `SESSION_DISK_KEEP=2`, `SESSION_DISK_FLOOR_GIB` unset are
  the defaults shipped.
- **Measured 2026-12-27 (this build):** house bench **153.8 / 61.0 / 121.3 tok/s** (structured / prose / coding; 3 passes
  153.3-153.8 / 60.8-61.0 / 120.8-121.3; v1.6.1 + STREAM_SEARCH before the carry 155.2 / 61.6 / 121.8, same-day A/B
  within run-to-run spread); prefill 2K/8K/32K **2,512 / 3,045 / 3,444 tok/s**; multi c1/2/4/8/16 **58.4 / 85.4 / 125.7 /
  158.8 / 191.2 tok/s**; `validate` pass, `vision_order` 22/22, `toolchoice` pass, smoothness c2 46.8 agg p95 282 ms;
  memory after load **10.0 GiB / 8.5 GiB**; warm start **129 s** (prepared forms reused, hash `88ae3496`).
- **Not locally measured from the carried PRs:** #338 JSON-copy (+22-39%), #331 tokenizer TTFT (-29%), #339 4-stream
  copy (+16.6%) shape probes; those rows are the PR authors' numbers.
- **Not carried:** #315, #317, #321, #324, #325, #328, #334, #343, #347, #340, #345, #348.

## v1.0.0 · 2026-12-23

First release as a standalone repository. It replaces the `1214/` folder that shipped inside
[DeepSeek-V4.1-Flash-1017-2.7bpw-Keys-TensorFold-TP2](https://github.com/Yushell/DeepSeek-V4.1-Flash-1017-2.7bpw-Keys-TensorFold-TP2) v2.0.0.

- **Base moved to MiaAI-Lab v1.6.1** (`1035d447`, patches `0001` to `0135`, TensorFold `83b5b7f1`). The earlier work
  this recipe carried on v1.5.2 (PRs #257, #262, #263, #267, #292 and friends) is now part of that upstream tag. The
  image tag with our three engine patches is `tensorfold-dsv41:dsv41-mul1-tp2-31d8c996e15b`.
- **Engine patches kept:** `0136` (bounded prepared-image vision cache, volfco), `0137` (small chat saves for a chat in
  memory, this repo), `0138` (prefill keep-on-cancel and optional checkpoints, volfco), renumbered above the upstream
  max. Launcher patch `launcher-v1.6.1.patch` checks and forwards `VISION_CACHE_MIB`, `SESSION_DELTA` and
  `PREFILL_SAVE_ROWS`.
- **New `stream-search.patch` (MiaAI-Lab PR #318, hackenschere):** a CUDA context-search kernel for long prompts,
  installed by `prepare.sh` only after a GPU equality check against the Triton kernel (0 of 20,516 single-split and 0 of
  90,516 many-split lists differed). Long prompts read faster: 136K prompt 42.74 to 37.71 s (-11.8%), 505K prompt
  218.84 to 159.37 s (-27.2%); 432K needle exact in 134.0 s. `STREAM_SEARCH=0` keeps the Triton kernels.
- **Measured on this build (2026-12-23):** house bench **155.2 / 61.6 / 121.8 tok/s** (structured / prose / coding;
  v1.6.1 before the kernel 156.3 / 62.4 / 123.6, level); multi-stream total c1/2/4/8/16 **60.4 / 89.4 / 128.0 / 160.2 /
  196.7 tok/s**; prefill 2K/8K/32K **2,540 / 3,046 / 3,431 tok/s**; 432K needle **413,850 tokens exact, 134.0 s**;
  memory after load **10.15 GiB / 8.5 GiB**; warm start **121.7 s**. Images 22 of 22; refusals 3 of 40 (2026-12-20);
  saved chats 14 to 18 MB a turn (2026-12-22).
- **Not adopted:** open Mia PRs #315, #316, #317, #319, #320; `PREFILL_SAVE_ROWS` stays off; `STREAM_SEARCH=1` is the
  default.
- **Known test flake documented:** a fresh random salt in `exact.py` can fail `resume_2` and `resume_3` cache checks
  when the shared prefix ends before the 16-token save grid; `--like` a passing record resumes both with 7952 cached
  tokens.

Superseded material from the old folder: the v1.5.2 patch set (`0119` to `0126`) is in that repository's history; the
1017 recipe remains in the old repository.
