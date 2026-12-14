# ACOM (working name)

A local-first Rails app that extracts dated events, themes and open threads from journal-style entries, and measures how well it does it.

**Now:** one synthetic entry → model → JSON events → compared with a hand-written fixture → precision, recall and F1.

`bundle exec rake eval:events` scores `entry_001`. The local model needs to be running.

Baseline in `evals/runs.csv`: qwen2.5:14b, temperature 0.2, seed 1, two identical runs, tp 2 / fp 3 / fn 3 / f1 0.4.

This repo is public. Synthetic and public data only — no private writing.
