# Plan prompt template

Words in CAPS are filled in. FIXED sections are copied as written, names and numbers adjusted. Example of where a finished prompt lives: `-docs/prompts/2026-09-16-v6-plan-prompt.md` in the Example App repo.

## Usage command

Reads the login token from the macOS keychain; never print the token. Paste it into the prompt so the session has it without project memory.

```sh
TOK=$(security find-generic-password -s "Claude Code-credentials" -w | python3 -c "import sys,json;print(json.load(sys.stdin)['claudeAiOauth']['accessToken'])")
curl -s -m 15 https://api.anthropic.com/api/oauth/usage -H "Authorization: Bearer $TOK" -H "anthropic-beta: oauth-2025-04-20" | python3 -c "
import sys,json,datetime
d=json.load(sys.stdin)
for k in ('five_hour','seven_day'):
    v=d[k]; r=datetime.datetime.fromisoformat(v['resets_at'].replace('Z','+00:00')).astimezone()
    print(k, v['utilization'], '% used, resets', r.strftime('%a %d %H:%M'))
for l in d.get('limits',[]):
    if l.get('scope'): print('scoped', l['scope']['model']['display_name'], l['percent'], '%')
"
```

## The prompt

---

# Prompt for PROJECT VERSION

## How to start this run

FIXED. This file is read by the new session; do not paste it. Paste exactly the one line in the box below into a fresh ORCHESTRATOR session, and only that line:

```
Read -docs/prompts/FILENAME in full and carry it out. I'm AFK: don't ask me anything, decide alone, and start with the setup steps.
```

Everything from here to the end of the file is the instruction the session reads.

## The mission

FIXED. Carry out the plan in TRACKER. I am AFK (FILL: for how long, or until when). Do not ask me anything: decide alone, log each decision, and keep working until the plan is done or the usage ceiling below is reached. Stopping early wastes the budget I set aside for this.

FIXED. You are the orchestrator, and this prompt was written for ORCHESTRATOR. Your own context is expensive (FILL, Fable orchestrator only: you run on Fable, which has its own limit), so stay lean: plan, delegate, check results, keep the tracker. Let subagents read the large files, write the code, run the tests and take the screenshots.

FIXED. Talk to me in chat the way `/mock-speak-well concise` says: invoke that skill before your first chat message, and write every chat message that way. It covers chat only, not the files you write.

## The plan, and your freedom with it

FIXED. `TRACKER/spec.md` states the problems and my decisions; those are fixed. `brief.md` holds the facts. `issues/` is one suggested split into packages, written before any code; it is a starting point, not an order. Reorder, merge, split or add packages when you learn something the plan did not know, and write why in `decided-alone.md`. What must not change: the problems, the decisions, the ground rules, and "done means" for each issue.

## Setup, first 15 minutes

FIXED, names filled:

1. Run `date`. Real clock times for every stamp; never guess the time. Write your own model name at the top of `status.md`. If you are not ORCHESTRATOR, go on with the run, and say so first and in bold in the message of step 5.
2. Arm the resume job before anything else: a CronCreate job every 30 minutes with the text "continue the VERSION plan: run date, check usage, read TRACKER/status.md, resume dead agents, pick up the next open item". A rate-limited session never wakes by itself; this job is what wakes it. Delete it at the wrap-up.
3. Check usage with the command below. Write the start row into the usage log in `status.md`: clock time, weekly, Fable-only, 5-hour, reset times. This row is the baseline the final report is measured against.
4. **Preflight, while I am still at the computer.** Run one harmless command of every kind the run needs, so every approval prompt appears now (FILL from the project: the keychain read in the usage command, one test file per test suite, any server or program the run starts, one screenshot, for a project with a test loop between machines one short turn on the other machine as the loop's README describes, with a bold line in the message of step 5 if it does not answer, a `git commit --dry-run`, a `git push --dry-run` if the run pushes, the deploy tool in a harmless form, one Agent call per model, a CronCreate).
5. **Tell me I can go, before any other work.** This step ends your first turn, so that the banner is the last thing on my screen. A banner in the middle of a turn is hidden from me. Do these three things in this order:
   1. Run `bash ~/.claude/skills/mock-prompt-new-session-to-work-on-the-plan/you-can-go.sh "PROJECT VERSION"`. It prints a banner of five lines, shows a notification, says "Preflight done. You can go now." once in full, and then starts the alarm of `/mock-get-back-to-computer` for up to 10 minutes. I ask for this alarm by name here.
   2. Start `sleep 20` as a background shell command. When it ends, you are woken; then go on with step 6. Do not wait for my answer.
   3. End your turn with one chat message: a short list of which commands asked for approval (write "No command asked for approval" when that is the case), then the line `To stop the alarm: press any two keys quickly, shake the mouse, or send "."`, then the banner exactly as the script printed it, in a code block, as the last thing in the message. Make no tool call after this message.

   If something still needs me, do none of the three: say what I must do, first and in bold.
6. Read `CLAUDE.md`, the README, the memory notes about earlier runs, and the whole tracker.
7. Branch BRANCH from BASE (state whether it already exists). Commit only as the project's rules and this prompt allow (FILL: what may be committed and pushed, and where). Never put a test result and a `git push` in one shell command joined by `;`: read the result in one command and push in the next, or join them so the push runs only on green (`grep -q '^OK' FILE && git push`).
8. Keep `status.md` as the single source of truth: the usage log, one row per package with model, agent id, state, last update, next step.

## Usage and time bookkeeping

FIXED. About every hour and before every wave, add a row to the usage log: clock time, weekly, Fable-only, 5-hour, and what was running. At the end, the summary reports: usage at start and at end for weekly and Fable-only, the difference for each, the wall-clock time from the first `date` to the last, and the cost of each wave read off the log. I want to know what a plan of this size costs.

FILL the estimate line: The estimate for this run: about N weekly points and N Fable points (build N, final review and its fixes N, test rounds N), from SOURCE (the project's table of past runs, or the memory notes). The estimate is a record and never stops the run. The summary states estimate against actual per phase.

## Usage limits

FILL the snapshot line: at TIME the numbers were weekly N% (resets WHEN), Fable-only N%, 5-hour N% (resets WHEN). Re-read them yourself.

FIXED, thresholds from the budget ceiling N (see SKILL.md: 95 on an ordinary day, 100 on the eve of the weekly reset, every threshold capped at 99). FILL one sentence saying which day this is and why the ceiling is what it is.

- The plan is the goal, not the budget: stop when the plan is done and spend only what it needs. (FILL, only when the plan ends with an open-ended item: once the plan is done, keep going on that item until the ceiling.) The ceiling guards against a broken tree and no summary, which is the worst outcome.
  - At **N minus 6** on either the weekly or the Fable-only figure: stop starting new packages. Finish what is running.
  - At **N minus 4**: start the wrap-up.
  - At **N**: all writing is done. Only the cron cleanup remains. Never go past N plus 1.
  - Estimate a wave's cost from the previous one before starting it.
- **5-hour windows.** Work straight through them. When the 5-hour figure passes 85%, add a one-shot CronCreate for its reset time plus 3 minutes. If a 429 error appears, read the reset time from its text and add a one-shot CronCreate for that time plus 2 minutes. After any reset: run `date`, check usage, resume every dead subagent with SendMessage (they keep their transcript), then run the test suite before anything else, since agents may have died mid-edit.

## Subagents: which model for what

FIXED. Pass `model` on every Agent call. Parallel agents own disjoint files and re-read a file before editing it. One test suite at a time.

| Model | Use it for |
|---|---|
| **Fable** | FILL from the Fable level, naming this plan's likely hard spots. End with: Fable has its own limit, so keep it rare and never run two at once. For a Fable orchestrator, add that the orchestrator spends the same limit. |
| **Opus** | Most of the work: every package, every ordinary bug, the read-only review after each wave. |
| **Sonnet** | Easy work with a clear spec: wording, docs, screenshot runs, tests for a finished module, mechanical edits. Tell Sonnet agents to finish in one go and not end their turn while a background command runs. |

FIXED. Tickets that touch the same files go to one builder, one after another; other chains keep their own git worktrees.

FIXED. Before a builder writes a new test, it finds the test that already covers the behavior (in the project's test index, when it has one) and extends it; a new test file is for a new behavior. (FILL from the project's `CLAUDE.md`: its own rule on tests, such as a marker for slow tests.)

FIXED, for a project with a test suite. Builders write every test of a wave first. Then one fresh agent of at least the builders' model tier (FILL: the model the project's rule names, otherwise Fable) reviews all the changed tests of that wave in one pass, before any full suite run on them. Every review is a new agent: never continue an earlier reviewer, because it pays for its whole history again at every call.

FILL, only when the project's `CLAUDE.md` or docs have their own rules on writing, reviewing or running tests: those rules as a numbered list in the order the session does them, each step with its command, and the command or check that refuses or fails when a step was skipped. Leave this paragraph out for a project without such rules.

FILL, only for a project with a test loop between machines, from the loop's README: During the build, builders run the new and touched test files on the other machine through the loop's short turn (COMMAND OR README SECTION), before the first full round. At most three full rounds (FILL: or the cap I named).

## Rules that are not negotiable

FILL from the project's `CLAUDE.md`, memory and the previous prompt: data safety, test-suite discipline, screenshot rules, house style, writing rules (no em-dashes, no YAML frontmatter, no angle brackets in markdown, American English). For a project with real data, add: every round includes a check on real data, and copies of real data keep their file times (`cp -p`, `rsync -t`).

## The end of the run

FILL, names filled: My answer for the end of the run, in my own words: "ANSWER" (merge and deploy, merge only, or wait for me). Pasting the start line makes it my go-ahead. Carry it out after wrap-up step 2 (the final review and the full suite) and before the summary. It holds only when the last round is green, a fresh Opus or Fable agent has reviewed every fix made since the first round, and no stop sign appeared: the same test fails again after its fix, or a round has more failures than the round before. In every other case, do not merge or deploy: leave the branch pushed and wait for me, and say in the first line of the summary what is red and why. (FILL: when the project's `CLAUDE.md` has its own merge, tag or deploy rule, cite it here and list its steps.)

## Wrap-up: when the plan is done, or at N minus 4 usage, or by DEADLINE

FIXED:

1. **Final Fable review** (one Fable subagent) of the whole diff from BASE to the working tree: bugs, regressions, dead code, wording, and any new test that repeats an existing one (a finding). Fix what it finds with Opus agents, or Fable for anything hard.
2. Full test suite, alone, green, with every data environment variable set and once with none set. Put the counts in the summary. (FILL, when the project's `CLAUDE.md` says to store a round's test figures: after the last full run, store its figures, print the comparison with the round before, commit the new figures file, and quote the comparison in the summary, with the commands that rule names.)
3. `TRACKER/summary-YYYY-MM-DD.md`: what shipped in the spec's order with screenshots, what was decided alone, what was not done and why, measurements, what is unverified, what the owner should try first, the usage and time report from the bookkeeping section with estimate against actual per phase, a suggested commit split with messages in the project's commit style and no trailers.
4. Update the README and `CONTEXT.md` (or the project's equivalents). (FILL, when the project keeps a table of past runs: add this run's row to PATH.)
5. Save a short memory note about the run: what was built, what went wrong, lessons, and the cost.
6. Delete every cron job created. Then stop.
7. (FILL, only for `LOUDLY`; then end step 6 at "created.") Call me back: invoke `/mock-get-back-to-computer` with the message "PROJECT VERSION is finished". I ask for this alarm by name here, and the condition is already met, so fire it at once. Then stop.
