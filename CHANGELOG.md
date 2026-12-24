# Changelog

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
