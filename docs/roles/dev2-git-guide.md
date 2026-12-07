# Dev 2: how to commit, push and open a pull request

**For Dev 2's AI agent.** Follow this exactly, every time. It matches how Dev 1 and Dev 3 work (PRs #1–#33), so the history stays uniform and nothing breaks for anyone else. If something here conflicts with what you would normally do, this file wins. If something goes wrong, stop and tell Dev 2. Never "fix" it with a force push or by deleting things.

## The rules

1. **Never commit or push to `main`.** All work goes through a branch and a pull request.
2. **Never force-push** (`--force`, `-f`), **never rewrite shared history**, and **never delete a branch you didn't create.**
3. **Only change your own folders:** `lib/domain/`, `test/domain/`, `specs/002-*`, `specs/003-*`, `specs/006-*`, `docs/roles/dev2-*`, plus the ticks in `ROADMAP.md`.
   - Everything else belongs to someone else: `android/`, `lib/platform/`, `lib/main.dart`, `lib/app_data.dart`, `lib/background/`, `lib/overlay/`, `lib/data/`, `lib/ui/`, `assets/`, `pubspec.yaml`, `.github/`.
   - If you need a change there, ask Dev 1.
4. **Don't merge your own pull request.** Dev 1 reviews and merges it.
5. **Don't commit:**
   - `build/`, `.dart_tool/`, IDE folders, `.env` files
   - `android/key.properties` or any `*.jks` or `*.keystore`
   - screenshots of a personal phone
   - real names (use role names only)
   - **`docs/PROGRESS.md`**: Dev 1 regenerates it after merging. If a tool changed it, run `git restore docs/PROGRESS.md` before committing.
6. **No new packages** in `pubspec.yaml`. Your code is plain Dart and needs none. If you think you need one, ask Dev 1.

## 1. Start every task from an up-to-date `main`

```
git checkout main
git pull
git checkout -b feat/003-ojo-fsm
```

### Branch names

| Kind of work | Branch name | Example |
|---|---|---|
| a spec's code (with its tests) | `feat/NNN-short-name` | `feat/003-ojo-fsm`, `feat/002-reminder-scheduler`, `feat/006-deferred-queue` |
| checkpoint 1 (ideas and diagram, docs only) | `docs/dev2-ideas-state-diagram` | |
| docs only | `docs/dev2-<what>` | `docs/dev2-notes-update` |
| small fixes or cleanup | `chore/dev2-<what>` | `chore/dev2-lint-fixes` |

Use lowercase with dashes, and one branch per checkpoint or spec. Use the spec numbers from `ROADMAP.md`: **003, 002, 006**.

## 2. Commit messages (same format as the rest of the team)

```
type(scope): what changed, in plain words
```

- **type** is one of these:

  | type | use for |
  |---|---|
  | `feat` | new code |
  | `test` | tests only |
  | `docs` | documentation, specs or ticks |
  | `chore` | lint or cleanup |
  | `fix` | a bug fix |

- **scope** is the spec number (`003`, `002`, `006`) or `domain`.
- **The message** is lowercase after the colon, says what changed, and has no full stop at the end.

**Real examples from this repo, and what yours should look like:**
```
docs(003): add spec, plan, research and tasks
test(003): add failing tests for peek, snooze, act and retract
feat(003): add OJO state machine driven by the injected Clock
feat(003): add suppression policy for game, video, call, DND and quiet apps
docs(003): tick checkpoint 3 and tasks T001-T012
docs: record Dev 2 decisions for null facts and queue expiry
```

- **Small commits:** one task or one checkpoint step per commit. Don't make one giant "everything" commit.
- **Tests come in the same commit as the code they test, or before it.** Never after.
- **Tick checkpoints in a separate `docs(NNN): tick …` commit**, like Dev 3 did.
- **No AI signatures or long footers** in commit messages.

## 3. Before every push: run the checks

From the repository root:

```
tool\check.ps1          (Windows PowerShell)
tool/check.sh           (Git Bash / macOS / Linux)
```

- It must end with **`ALL CHECKS PASSED`**.
- If anything fails, fix it first. **Never skip, delete or weaken a test to get green.**
- Also run `dart format lib/domain test/domain`, then commit any changes it makes as `chore(domain): format`.

Then look at exactly what you're about to push:

```
git status
git diff --stat main...HEAD
```

**Every changed file must be in your folders from rule 3.** If another file shows up, undo it with `git restore <file>`, or `git checkout main -- <file>` if it was already committed, and tell Dev 2.

## 4. Push and open the pull request

```
git fetch
git rebase origin/main          (only if main moved since you branched; if there are conflicts, STOP and tell Dev 2)
git push -u origin feat/003-ojo-fsm
```

Use the same format for the pull request title as for the commits: `feat(003): OJO state machine and suppression policy`.

**Pull request description** (copy this, keep it short and true):
```
What: <one or two sentences>
Checkpoint: <number from docs/roles/dev2-brain-scheduler.md>
Decisions recorded: docs/roles/dev2-notes.md (<which ones>)
Tests: <how many new tests, what they prove>
Checks: tool\check.ps1 -> ALL CHECKS PASSED
Not done / open questions: <anything honest, or "none">
```

Open it with GitHub's website, or with `gh pr create --base main` if the GitHub CLI is installed. **The base must be `main`.**

## 5. After you push

- **CI** runs automatically: "Analyze and Flutter tests" and "Kotlin unit tests", which take about 7 minutes. Both must be green.
- **If CI fails:** open the failed job, fix it on the **same branch**, commit and push again. Don't open a new pull request.
- **Dev 1 reviews** using `docs/REVIEW_CHECKLIST.md` and merges with a merge commit, the same as every PR so far. Don't squash it or merge it yourself.
- **If Dev 1 asks for changes,** commit them to the same branch and push. The pull request updates by itself.
- **After it's merged:**
  ```
  git checkout main
  git pull
  ```
  Then start the next task with a new branch. Don't reuse the old one.

## 6. If something goes wrong

| Problem | Do this |
|---|---|
| "rejected: non-fast-forward" when pushing | `git pull --rebase` on your branch, then push again. Never use `--force`. |
| Merge or rebase conflict | Stop. Run `git rebase --abort` (or `git merge --abort`) and tell Dev 2 which files conflict. |
| Committed to `main` by accident (not pushed yet) | `git branch feat/NNN-name`, then `git reset --keep origin/main`, then `git checkout feat/NNN-name`. |
| Already pushed to `main` | Stop and tell Dev 1. Don't try to undo it. |
| Committed a secret or a personal screenshot | Stop and tell Dev 1 right away. Don't push. If already pushed, Dev 1 handles it. |
| A file outside your folders changed | `git restore <file>` before committing. |

## Prompt to paste into your AI (together with the one in `dev2-next-steps.md`)

```
Follow docs/roles/dev2-git-guide.md exactly for every commit, push and pull request:
branch from an up-to-date main, use the branch and commit-message formats in it, only
touch my folders, never commit docs/PROGRESS.md, run tool\check.ps1 until it says
ALL CHECKS PASSED before pushing, never push to main or force-push, open a pull request
to main with the description template, and do not merge it. If there is a conflict or
anything unexpected, stop and tell me.
```
