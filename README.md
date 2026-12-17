# ACOM (working name)

A local-first Rails app that extracts dated events, themes and open threads from journal-style entries, and measures how well it does it.

**Now:** one synthetic entry → model → JSON events → compared with a hand-written fixture → precision, recall and F1.

`bundle exec rake eval:events` scores `entry_001`. The local model needs to be running.

Latest scores are in [`evals/runs.csv`](evals/runs.csv). Misses are in [`evals/failures.csv`](evals/failures.csv). Each run also has a snapshot under [`evals/runs/`](evals/runs/).

This repo is public. Synthetic and public data only — no private writing.
