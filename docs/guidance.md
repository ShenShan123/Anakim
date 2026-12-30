# Which instructions help?

**The final guide uses 74% fewer tokens and matched the original on 96 coding checks.** It lost four of 54 closed-book decisions. The original gave the names of held circuits and processes and the full pilot grid. Those details now live in the [dataset guide](dataset.md#splits-and-holdouts), [selector](../src/anakim/dataset/focus.py) and [pilot configuration](../configs/pilot.json).

## What changed

[AGENTS.md](../AGENTS.md) fell from 957 to 252 tokens and the [plan](plan.md) from 4,431 to 1,343, measured with `o200k_base`. Only the guide loads automatically. In the actual decision prompts, the guide and its wrapper added 279 input tokens over the control, down from 987.

- [The project check](../scripts/check_project.py) checks circuit placement, local paths, links and example syntax.
- [Study tests](../tests/test_study_contract.py) reconstruct the documented sensor inputs, ordered support and query IDs, final slots, shared architecture and published scores.
- [Panel validation](../src/anakim/evaluation/focus.py) checks which comparisons were scored. On [18 single-field changes](performance/guidance/validation.csv) to the same 40-row technology validation table, commit `46273db` rejected two and the current implementation rejected all 18. Substituting another topology, mixing models or changing a unit used to pass.
- Replaying both original fits on CPU reproduced all 960 pass decisions and 96 hidden-query checks. CPU and GPU scores differ numerically. The median absolute R² difference was 0.000000134 and the maximum was 0.034.

## What the agents did

Each fresh Codex session saw one guide or no guide in an isolated directory. Agents received no answer key, other variants or feedback. Three initial workers reported seeing the parent guide and were excluded before answering. Prompt previews checked isolation. All scored sessions returned only an answer and made no tool calls.

| Guide | Guide tokens | Decisions out of 54 | Coding checks out of 96 | Coding with source excerpts |
|---|---:|---:|---:|---:|
| No guide | 0 | 45 | 79 | 96 |
| Original | 957 | 54 | 96 | 96 |
| Compact draft | 143 | 47 | 81 | 96 |
| Revised draft | 238 | 50 | 96 | 96 |
| Revised without goals and readout | 189 | 47 | 82 | — |
| Revised without split paragraph | 192 | 50 | 95 | — |
| Final with dataset documentation rule | 252 | 50 | 96 | 96 |

The [18 decisions](performance/guidance/cases.csv) used three question orders per guide. The [answers](performance/guidance/responses.csv) show that every final run missed which studies can train on `folded_cascode` on ICsprout55. One also missed the grid size. All variants tied on the eight workflow questions. Neither the workflow tie nor the dataset rule's unchanged score measures compliance during a real handoff. The user requires those conventions.

The [coding exercise](performance/guidance/coding.csv) checked 48 combinations of study, split and holdout flags, 45 budget and accuracy combinations and three readout shapes. Removing the goal and readout paragraph lost 14 coding checks and three decisions. Removing the split paragraph alone lost one coding check. That failure would admit a target cell to deployment pretraining. Giving agents the relevant source cost 1,288 extra input tokens and removed the coding gap in every tested condition.

These results describe these tasks. The revision followed the first decision round. All 96 coding checks per condition exercise three functions from one session. They share code, and the shuffled orders share questions. They cannot establish an average effect across future work.

## Reproduce the audit

The [inventory](performance/guidance/inventory.csv) covers all 32 original Markdown files. The only automatic instruction was the root guide. No repository skill or Cursor rule was present. Each row records what stayed, token counts and a related check where applicable. Measurements, explanations, license terms and historical decisions still need human interpretation.

Run `python3 scripts/replay_guidance.py` to score the saved answers and probe outputs offline. [The script](../scripts/replay_guidance.py) also reconstructs prompts. Use `--decisions 58`, `59` or `60` for the order seeds and `--coding alone` or `--coding excerpts` for the implementation exercise. The CSV records the two Boolean functions’ outputs and three shape matches in the order returned by `observe`. Review any new agent code before running it.

Use one fresh directory per session with only the assigned guide. The original was lines 1–27 and 30–40 of `git show 46273db:AGENTS.md`, reflecting edits already in the workspace. The revised draft omits the last paragraph of the final guide. The compact draft also omits the paragraphs starting “Aim for” and “Use [split_roster]”. For the two intermediate variants omit one of those paragraphs at a time.

The 33 scored sessions used Codex CLI 0.180.0 with the configured model `gpt-6.3-astra`. Each order used a fresh session per guide. The coding trials used seven sessions without excerpts and five with excerpts. This command reads a prompt from standard input in the isolated directory.

```sh
codex exec --ephemeral --no-read-memories --no-subagents --disable apps --disable plugins \
  --disable remote_plugin --web-search disabled --sandbox read-only --skip-git-repo-check --json -
```
