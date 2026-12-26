# CVEScannerV3DB

Pre-built NVD dumps consumed by CVEScannerV3 to assemble the local CVE database.

**History here is disposable.** `.github/workflows/update.yaml` rebuilds the dumps, then
commits them as an orphan (`git checkout --orphan latest` + `git add -A`) and force-pushes
master, to keep the repo small despite ~369 MB of binaries. Files in the working tree
survive that (`add -A` restages them); commit *history* does not. The code's history is
preserved separately on the `code-history` branch by the step above it. So: never expect
`git log` here to show anything, and never keep unmerged work on a local branch.

**A code change lands on master and code-history together.** Every run starts with
"Guard the code against silent drift": master's non-dump files must equal the tip of
`code-history`, or the run fails and prints the diff. That is what catches a silent
regression like the 2026-08-03 revert of `update.yaml`. So a deliberate change goes in
like this, and never as a plain `git push` to master:

```bash
git fetch origin && git reset --hard origin/master   # never rebase here
# edit, then:
git commit -am "fix: ..."
.github/scripts/code-history.sh record   # atomic push: master + a code-history commit with the same code
```

`code-history.sh check` runs the same comparison locally (after `git fetch origin`). If a
run fails the guard, either record the change with `record` (it was intended) or restore
the files from `origin/code-history` (it was not).

Part of the CheckFix tool group under `/checkfix/tools`. Build and test commands live in
this repo's `README.md` / `Makefile`; document them here as they stabilise.

**Schedule.** `update.yaml` runs every Saturday at 03:00 UTC. The run on the first Saturday
of the month (day 01-07) is full, the others are incremental; a manual `mode` input wins.
`.github/scripts/decide-mode.sh` picks the mode, and `.github/scripts/test-decide-mode.sh`
tests it and the cron line (offline, run it by hand). Each scanning host fetches the result on
Sunday from its crontab (checkfix_tools_monorepo `scripts/cve-db-cron.sh`).

## Session Completion (Landing the Plane)

When ending a work session, you MUST complete ALL steps below. Work is NOT complete until `git push` succeeds.

**MANDATORY WORKFLOW:**

1. **File issues for remaining work** — `bd create` for anything that needs follow-up
2. **Run quality gates** (if code changed) — Tests, linters, builds
3. **PUSH TO REMOTE** — This is MANDATORY:
   ```bash
   git pull --rebase
   git push
   git status  # MUST show "up to date with origin"
   ```
   If beads issues changed, `bd dolt push` as well.
4. **Clean up** — Clear stashes, prune remote branches
5. **Verify** — All changes committed AND pushed
6. **Hand off** — Provide context for next session

**CRITICAL RULES:**
- Work is NOT complete until `git push` succeeds
- NEVER stop before pushing — that leaves work stranded locally
- NEVER say "ready to push when you are" — YOU must push
- If push fails, resolve and retry until it succeeds

## Issue Tracking (Beads)

This project uses **bd (beads)** for issue tracking. Run `bd prime` for the full command reference.

```bash
bd ready                # Find available work
bd show <id>            # View issue details
bd update <id> --claim  # Claim work
bd close <id>           # Complete work
bd create --title="..." --type=bug|task|feature --priority=0..4
```

- Use `bd` for ALL task tracking — not TodoWrite, not markdown TODO lists.
- Use `bd remember` for persistent project knowledge — not ad hoc memory files.
- Issues live in a local Dolt DB; sync uses `refs/dolt/data` on the git remote, and `.beads/issues.jsonl` is a passive export.

**On session-close precedence:** *Session Completion (Landing the Plane)* above is the
only session protocol for this repo. `bd prime` injects a more conservative one at
session start ("do not commit or push unless explicitly asked"); it previously also
wrote that protocol into this file, which left two contradictory rules ~75 lines apart.
Where they differ, this file wins — push is mandatory here.

## Commit Message Conventions

Every commit message must start with a recognized prefix followed by `: `:

- `feat:` / `feature:` — New user-visible capability or behaviour. Appears in release notes under **Features**.
- `fix:` — Corrects defective or incorrect behaviour. Appears in release notes under **Bug Fixes**.
- `bug:` — Same category as `fix:`; use specifically when addressing a known or previously tracked defect. Appears in release notes under **Bug Fixes**.
- `docs:` — Documentation-only change, no code logic affected. Appears in release notes under **Documentation**.
- `chore:` — Maintenance tasks: version bumps, dependency updates, CI tweaks. Not included in release notes.
- `refactor:` — Code restructuring with no behaviour change. Not included in release notes.
- `test:` — Adding or fixing tests only. Not included in release notes.

## Code Quality

The repo-group rule in `/checkfix/tools/CLAUDE.md` applies: improve the lines you already
have reason to edit for the current task, and surface anything out of scope as a
follow-up (`bd create`) rather than fixing it inline. Keeps diffs reviewable while
still compounding quality on code that is actively being worked on.
