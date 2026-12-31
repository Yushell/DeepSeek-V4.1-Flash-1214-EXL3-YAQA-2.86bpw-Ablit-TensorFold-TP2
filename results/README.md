# Results: what each file backs

Raw JSON from the 2026-12-23 and 2026-12-27 windows, sanitized (host label `spark-a`, output paths relative). Harness: the
MiaAI-Lab v1.6.1 recipe's `tools/` and `bertholomus`'s `kit_bench.py`. The v1.1.0 (2026-12-27) run is the `carry-*.json`
files and `checks-carry.txt`; the 2026-12-23 files remain for the STREAM_SEARCH comparison.

| File | Backs | Command |
|---|---|---|
| `v161-kit2.json` | House bench before STREAM_SEARCH (156.3 / 62.4 / 123.6) | `python3 kit_bench.py --base http://127.0.0.1:8888 --model DeepSeek-V4.1-Flash-1214 decode --set b --tokens 384 --reps 3 --out ...` |
| `stream-kit2.json` | House bench with STREAM_SEARCH (155.2 / 61.6 / 121.8); same as `kit2.json` from the window run | same as above |
| `kit1.json`, `kit2.json` | Cold and warm passes of the house bench in the window run | same as above |
| `v161-prefill2k-8k-32k.json` | Prefill 2K / 8K / 32K before the kernel (2,542 / 3,041 / 3,378 tok/s) | `python3 tools/bench.py --suite prefill --prefill-sizes 2048,8192,32768 --reps 2 --out ...` |
| `stream-prefill2k-8k-32k.json` | Prefill 2K / 8K / 32K with the kernel (2,540 / 3,046 / 3,431 tok/s) | same as above |
| `prefill-before-136k.json`, `prefill-after-136k.json` | 136K prompt (130,272 tokens): 42.74 to 37.71 s | `python3 -I tools/bench.py --suite prefill --prefill-sizes 136k --reps 1 --salt 20261223 --out ...` |
| `prefill-before-505k.json`, `prefill-after-505k.json` | 505K prompt (483,815 tokens): 218.84 to 159.37 s | `python3 -I tools/bench.py --suite prefill --prefill-sizes 505k --reps 1 --salt 20261223 --out ...` |
| `needle-after-432k.json` | 432K needle (413,850 tokens), exact, 134.0 s | `python3 -I tools/bench.py --suite needle --needle-sizes 432k --depths 0.5 --salt 20261223 --out ...` |
| `v161-multi.json`, `stream-multi.json` | Multi-stream aggregate c1/2/4/8/16 before and with the kernel | `python3 tools/bench.py --suite multi --streams 1,2,4,8,16 --decode-tokens 256 --reps 2 --out ...` |
| `stream-validate.json` | `validate.py` outputs (generic prompts) | `python3 tools/validate.py http://127.0.0.1:8888 --model DeepSeek-V4.1-Flash-1214 --save ...` |
| `stream-exact.json` | `exact.py` record: 39 cases, 0 errors, 10/12 checks | `python3 -I tools/exact.py record --out ... --label stream` |
| `checks-stream.txt` | Gate summary from the window run | `checks-stream.sh stream` (sanitized log) |
| `carry-kit1.json`, `carry-kit2.json` | House bench on v1.1.0 (153.6 / 60.5 / 120.8 and 153.8 / 61.0 / 121.3) | same `kit_bench.py` command |
| `carry-prefill2k-8k-32k.json` | Prefill 2K / 8K / 32K on v1.1.0 (2,512 / 3,045 / 3,444 tok/s) | `python3 tools/bench.py --suite prefill --prefill-sizes 2048,8192,32768 --reps 2 --out ...` |
| `carry-multi.json` | Multi-stream aggregate c1/2/4/8/16 on v1.1.0 (58.4 / 85.4 / 125.7 / 158.8 / 191.2) | `python3 tools/bench.py --suite multi --streams 1,2,4,8,16 --decode-tokens 256 --reps 2 --out ...` |
| `carry-exact.json` | `exact.py` record on v1.1.0: 39 cases, 0 errors, 0 failed checks | `python3 -I tools/exact.py record --out ... --label final` |
| `carry-validate.json` | `validate.py` outputs on v1.1.0 (all passed) | same as `stream-validate.json` |
| `carry-smooth-c2.json`, `carry-smooth-c3.json` | `smoothness.py` interrupted c2/c3 on v1.1.0 | `python3 -I tools/smoothness.py --suite interrupted_c2 --json ...` |
| `checks-carry.txt` | Gate summary from the v1.1.0 window run | `checks-carry.sh final` (sanitized log) |
| `v210-kit2.json` | House bench on v2.1.0 (coding 129.1 / prose 67.0 / structured 164.2) | `python3 kit_bench.py --base http://127.0.0.1:8888 --model DeepSeek-V4.1-Flash-1214 decode --set b --tokens 384 --reps 3 --out ...` |
| `v210-prefill2.json`, `v210-bigprefill.json` | Prefill 2K/8K/32K 3,032 / 4,160 / 4,382 tok/s; 43K 4,334 (9.5 s), 98K 4,395 (21.4 s) | `python3 tools/bench.py --suite prefill --prefill-sizes 2048,8192,32768 --reps 2 --out ...` and `--prefill-sizes 43008,98304 --reps 1` |
| `v210-multi.json` | Multi-stream aggregate c1/2/4/8/16 on v2.1.0 (61.8 / 97.8 / 138.5 / 187.3 / 215.7) | `python3 tools/bench.py --suite multi --streams 1,2,4,8,16 --decode-tokens 256 --reps 2 --out ...` |
| `v210-smooth-c2.json`, `v210-smooth-c3.json` | `smoothness.py` interrupted c2/c3 on v2.1.0 (c2 agg 47.2, p95 185 ms, p99 565 ms, gt500 12) | `python3 -I tools/smoothness.py --suite interrupted_c2 --json ...` |
| `v210-validate.json` | `validate.py` outputs on v2.1.0 (all passed) | same as `stream-validate.json` |
| `v210-exact.json`, `v210-exact-like.json` | `exact.py` record on v2.1.0: 39 cases, 0 errors; fresh salt failed the two known resume cache-hit checks, `--like` the v2.0.0 record passed all 12 (cached 7952) | `python3 -I tools/exact.py record --out ... --label final`; `... record --like pli-exact.json --out ...` |
| `v210-toolchoice.json` | tool_choice auto/none probe | `python3 toolchoice_probe.py --base ... --out ...` |
| `checks-v210.txt` | Gate summary from the v2.1.0 window run | `checks-upg.sh final` (sanitized log) |
| `v220-arm0_decode.json`, `v220-arm0_prefill.json` | New image, ENGRAM_ASYNC off: 128.4 / 66.4 / 163.9; prefill 8K/32K/64K 4,312 / 4,362 / 4,367 | `kit_bench.py decode --set b --tokens 384 --reps 3`; `kit_bench.py prefill --lengths 8192,32768,65536 --reps 2` |
| `v220-arm1_decode.json`, `v220-arm1_prefill.json` | ENGRAM_ASYNC=1, 2 lanes: 129.1 / 66.5 / 164.2; prefill 4,298 / 4,740 / 4,805 | same |
| `v220-arm2_prefill.json` | ENGRAM_ASYNC=1, 4 lanes: 4,219 / 4,760 / 4,849 (level, reverted to 2) | same |
| `v220-arm3_prefill.json` | arm1 + PF_MHC_STORES=1: 32K 4,654, 64K 4,816 (no gain, left off) | `kit_bench.py prefill --lengths 32768,65536 --reps 2` |
| `v220-final_decode.json`, `v220-final_prefill.json` | Final arm after gates: 127.9 / 66.3 / 163.3; prefill 8K/32K/64K 4,194 / 4,715 / 4,786 | same |
| `verify-smoke.json`, `verify-vision-order.log` | v2.2.0 smoke probe JSON and 22/22 vision-order log | `smoke.py --json`; `vision_order.py` |

The v2.1.0 (2026-12-30) run is the `v210-*` files and `checks-v210.txt`; `window-2026-12-30.md` is the window record.
The v2.2.0 (2026-12-31) run is the `v220-*` files, `verify-smoke.json`, `verify-vision-order.log`; `window-2026-12-31.md` is the window record.

Notes:

- The `k=20261223` salt makes the 136K and 505K before/after prompt texts byte-identical.
- `stream-exact.json` shows the two fresh-salt resume cache misses (`resume_2`, `resume_3`): with this salt the shared
  prefix ends at token 7949, three tokens before the 16-token-grid save point at 7952. `exact.py --like` a record whose
  salt passes resumes both with 7952 cached tokens; that is a prompt-boundary flake, not a regression.
- Boot, memory and gate logs are summarized in the README; `checks-stream.txt` carries the per-gate exit codes and
  timings.
