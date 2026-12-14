# ACOM (working name)

A local-first Rails app that extracts dated events, themes and open threads from journal-style entries, and measures how well it does it.

## Current stage
Vertical slice: one synthetic entry → model → JSON events → compared with a hand-written fixture → precision, recall and F1.

## Data
This repo is public. It holds synthetic and public data only. Never commit real personal writing.

## Who writes what
Core is the code that decides what the system gets right: prompts, labelled fixtures, the eval (parsing the model's output, matching events, scoring) and, later, extraction logic and the ask agent's loop.
- The author writes the prompts, the labelled fixtures and the acceptance scenarios for core. Scenarios are YAML data, one per decision. Coding agents don't write or edit any of these.
- Coding agents implement core only when asked, only to make the author's scenarios pass, and add no behaviour a scenario doesn't cover. That includes the internal classes and their unit specs. The author reviews every line before merge.
- Every unit spec case traces back to an acceptance scenario. If a coding agent thinks a scenario is missing, it says so and stops.
- Coding agents don't change or remove existing unit spec cases without asking.
- Coding agents do the glue: setup, config, model-call plumbing, rake tasks, CI, docs, and specs for glue code.
- Not sure whether something is core? Ask before editing.

### Currently
- Author only: `config/prompts/`, `spec/fixtures/evals/` (labelled entries, plus acceptance scenarios in `spec/fixtures/evals/scenarios/`)
- Glue, by a coding agent: the specs in `spec/acceptance/` that load the scenario YAML and run each scenario. They contain no decisions: no expected values, no extra cases, nothing a scenario doesn't say.
- Core, implemented by a coding agent against the scenarios, only when asked: `app/services/eval/`, with its unit specs in `spec/services/eval/`
- Glue: `app/services/extraction/events.rb` (template fill plus one provider call; it returns the raw string) and `app/services/llm/`

## Commands
- Tests: `bundle exec rspec`
- Lint: `bin/rubocop`
- Security scan: `bin/brakeman`

## Working rules
- Small diffs. Explain anything non-obvious in one sentence.
- Run the tests before saying anything is done.
- Ask before adding a gem.
