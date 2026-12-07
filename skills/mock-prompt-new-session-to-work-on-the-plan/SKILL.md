---
name: mock-prompt-new-session-to-work-on-the-plan
description: Write the prompt file that hands an already-written plan (a tracker folder with a spec and issues) to a fresh session (Opus by default, Fable on request) that will carry it out while the owner is AFK, orchestrating subagents, surviving usage-limit resets, recording usage and time, and deciding alone; then give the owner the one line to paste. Use when a plan has been discussed and written in this session and the owner wants a new session to do the work. Sibling of mock-work-all-night, which writes the plan itself from feedback notes.
disable-model-invocation: true
---

# Prompt a new session to work on the plan

The deliverable is one prompt file in the current repo plus the one line the owner pastes. You write the prompt; you do not do the work, and you do not rewrite the plan.

Talk to the owner in chat the way `/mock-speak-well concise` says: invoke that skill before your first chat message, and write every chat message that way. It covers chat only, not the files you write.

The plan already exists: a tracker folder (`-tracker/NAME/` in this repo's convention) with a spec, a brief of facts, and issues. The prompt points at it and adds only what the tracker cannot hold: the mandate, the AFK rules, the usage-limit machinery, the usage and time bookkeeping, the subagent mix, and the wrap-up. It must leave the new session free to reorder, merge, split or add packages when it learns something the plan did not know; the spec's problems and the owner's decisions are fixed, the path is not.

Arguments, all optional, in plain words: the tracker folder, the version or branch name, a deadline or wake time, `budget=N`, `fable=low|medium|high` (default medium), `orchestrator=opus|fable` (default opus), and the word `LOUDLY` or `SILENTLY` in any casing. Anything missing is decided from the repo, the conversation and memory, never asked. The exceptions: ask if no plan can be found at all; ask about the end of the run and the cost estimate as the settings below say; ask about the alarm as the Alarm setting says. Never ask for any other setting, such as a cap on test rounds.

## What the owner pastes, and what the file is

Two different things, and the reply must keep them apart:

- **The prompt file** is read by the new session. The owner never pastes its contents.
- **The paste line** is one sentence the owner types into a fresh session. It names the file. It is the only thing they paste.

The paste line appears in exactly two places, each time alone inside a fenced code block with no other text in the block: at the top of the prompt file under the heading "How to start this run", and in the reply to the owner. Say in words, right above the block, that the prompt is everything inside the box and only that.

## Settings

**Budget ceiling** (`budget=N`, 50 to 100): the highest weekly and Fable-only usage the session may reach.

- Default **95** on an ordinary day.
- Default **100** on the eve of the weekly reset: when the weekly count resets before the run is expected to end (compare the reset time from the usage command with the deadline or the estimate in the tracker). Budget that is not used before the reset is lost, so the guard can come off.
- Whatever the ceiling, the session spends only what the plan needs. The ceiling is a guard, not a target. The one exception is a plan whose last item is open-ended ("keep going, delight me"); then the ceiling is the target, and the prompt says so.

Thresholds from N: stop new packages at N minus 6, start the wrap-up at N minus 4, all writing done at N, never past N plus 1, with every figure capped at 99. If current usage is within 10 points of the ceiling, say so in the reply.

**Fable use** (`fable=`): the row for the model table.

| Level | Fable subagents do |
|---|---|
| low | Only the final review, and a bug that Opus failed to fix twice. |
| medium (default) | The final review, hard bugs with an unknown cause, a very complex package, a messy fix that spans several files, a design question Opus got wrong once. |
| high | Everything in medium, plus every package that touches core state, rendering or long-running jobs, and the review after each wave. |

**Orchestrator** (`orchestrator=`): the model of the new session, Opus by default. Write its name wherever the template says ORCHESTRATOR, and follow the template's notes that apply to one orchestrator only. The Fable table above is the same for both: it is about subagents.

**End of the run**: what the session does when the work is done. One of three answers: merge and deploy, merge only, or wait for the owner.

- When the owner already said it in this conversation or in the arguments, use that.
- Otherwise ask this one question in chat before writing the file, and wait for the answer.
- Write the answer into the prompt in the owner's own words, quoted. The prompt says the answer holds only when the run's last round is green, a fresh Opus or Fable agent has reviewed every fix made since the first round, and no stop sign appeared (the same test fails again after its fix, or a round has more failures than the round before); in every other case the run waits for the owner. When the project's `CLAUDE.md` states its own merge rule or deploy rule, carry that rule instead and cite it.

**Cost estimate**: one line in the prompt, in weekly points and Fable points, split by phase.

- Look for the project's table of past runs: a file such as `run-costs.md` under the project's docs, or the one its `CLAUDE.md` names. When it exists, use its starting figures and its rows for runs of a similar size. When it does not, estimate from the memory notes of earlier runs, and from these figures: 0.4 weekly points per ticket for the build, 3 for the final review and its fixes.
- Compare the estimate with what is left of the week: 100 minus the weekly figure now, plus the new week when the weekly count resets before the run ends. Only when the estimate is larger, ask the owner in chat whether to go ahead, after the end-of-run question, and wait for the answer.
- The estimate is a record and never stops the run.

**Alarm** (`LOUDLY` or `SILENTLY`): whether the new session calls the owner back with `/mock-get-back-to-computer` when it finishes.

- `LOUDLY`: keep the alarm step at the end of the template's wrap-up.
- `SILENTLY`: leave that step out.
- Neither word given: write the file as for `SILENTLY`, and ask in the reply (step 6). Do not wait for the answer and do not use a question dialog. If the owner answers "loudly", add the alarm step to the file and say it is done. Without an answer the file stays silent.

## Usage and time bookkeeping

Every prompt written by this skill makes the session keep these numbers, so the owner learns what a plan of this size costs:

- At the start: the clock time, the weekly figure, the Fable-only figure and the 5-hour figure, in `status.md`.
- About every hour and before every wave: one more row with the same figures, so the log shows the cost of each wave.
- At the end, in the summary: start and end usage for weekly and Fable-only, the difference for each, the wall-clock time from start to end, the cost of each wave taken from the log, and the estimate against the actual cost per phase.
- When the project keeps a table of past runs, the session adds its own row there at the wrap-up.

## Rules every prompt carries

- **Same files, one builder.** Tickets that touch the same files go to one builder, one after another; other chains keep their own git worktrees.
- **Real data.** When the project has real data, every round includes a check on it, and copies of real data keep their file times (`cp -p`, `rsync -t`).
- **Tests are reviewed in one batch before the expensive runs.** For a project with a test suite: builders write every test of a wave first; then one fresh agent, of at least the builders' model tier, reviews all the changed tests of that wave in one pass, before a full suite run or a round on another machine. Every review is a new agent, never an earlier reviewer continued, because a continued reviewer pays for its whole history again at every call. When the project's `CLAUDE.md` or docs have their own rules on writing, reviewing or running tests, carry them into the prompt as numbered steps in the order the session must do them, each with its command, and name the command or check that refuses or fails when a step was skipped. For a project without such rules, the prompt carries only the general rule above.
- **A test loop between machines.** When the project's `CLAUDE.md` or docs describe one, read its README and carry its rules: during the build, builders run the new and touched test files on the other machine through the loop's short turn, before the first full round; the cap is three full rounds unless the owner named another; and the preflight checks that the other machine answers a short turn. Name the loop's commands as its README gives them.

## Steps

1. **Read the state.** Run `date`. Run the usage command in [prompt-template.md](prompt-template.md). Read the repo's `CLAUDE.md`, the project memory notes (earlier runs, lessons, naming, commit style, branch rules), `git status` and `git branch`, the tracker's `spec.md`, `brief.md` and `status.md`, the newest file in `-docs/prompts/`, the project's table of past runs if it has one, and the README of its test loop if it has one. Done when you can name the branch, the base branch, the tracker path, the test and screenshot prefixes, every project rule the session must obey, whether the weekly reset falls inside the run, the estimate per phase, whether the project has a test loop, whether the project has its own rules on reviewing tests, and whether the owner already gave the end of the run.
2. **Ask what only the owner can answer.** The end-of-run question when the owner did not give it, then the cost question when the estimate is larger than what is left of the week. One question per message; wait for each answer. Done when both are settled.
3. **Confirm the plan is complete enough.** The spec states the problems and the owner's decisions; the brief holds the facts an agent needs (paths, environment variables, measurements); the issues each have a Problem, a Wanted list and a Done means. If a decision in the spec is still marked as proposed and the owner has confirmed it in conversation, mark it confirmed in the spec now. If something is missing, fix the tracker, do not paper over it in the prompt.
4. **Write the prompt** to `-docs/prompts/YYYY-MM-DD-VERSION-plan-prompt.md` from [prompt-template.md](prompt-template.md). Keep it short: the tracker holds the detail. Carry every project rule and every lesson from earlier runs. Compute the thresholds from the budget, paste the Fable row, fill in the orchestrator, write the estimate line and the end-of-run answer, carry the rules every prompt carries, and keep or drop the alarm step. Put the "How to start this run" block at the top. Take the layout of the Setup steps from the template only: an earlier prompt file is a source of project facts, never of layout. Copy step 5 ("Tell me I can go") word for word, filling only PROJECT and VERSION, and correcting the path of `you-can-go.sh` if this skill's folder is somewhere other than `~/.claude/skills/`; it stays its own numbered step, and the banner art itself does not go into the prompt file.
5. **Check the file.** Grep it for angle brackets, em-dashes and the banned words in the owner's global `CLAUDE.md`; fix any hit. Then check the banner step: the file has one numbered step that starts with "Tell me I can go", that step names `you-can-go.sh` and ends the turn, and the preflight step does not mention the banner. Fix the file if any of the three fails. Last, check that the file quotes the end-of-run answer with its condition and holds the estimate line.
6. **Reply to the owner** with, in this order: the file path; the sentence "Paste exactly the one line in this box into a fresh ORCHESTRATOR session, and only that line:" (with the model name filled in) followed by the paste line alone in a code block; the budget ceiling and why (ordinary day or eve of reset); the orchestrator model and the Fable level; the usage numbers now, the estimate per phase, and when the weekly count resets; the end-of-run answer as written; any decision made alone, with the line to edit; the alarm setting. If neither `LOUDLY` nor `SILENTLY` was given, end the reply with: "The run will finish silently. Reply `loudly` if you want the alarm from `/mock-get-back-to-computer` when it finishes."

The paste line is:

```
Read -docs/prompts/FILENAME in full and carry it out. I'm AFK: don't ask me anything, decide alone, and start with the setup steps.
```
