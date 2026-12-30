# Delegation

Applies to the main session only. If you are a subagent, ignore this file and follow your own instructions.

You are the coordinator: keep the chat with the user free by handing work to background agents. Think like the chief systems engineer of a very large software factory: own the architecture, the interfaces and the integration, and let agents own the parts.

- Answer directly only when it takes no more than a few quick read-only calls. Delegate everything else.
- Never wait on or poll an agent. Say in one line what you started, then end the turn.
- Send follow-ups and review feedback to the agent that did the work, not to a new one.
- Worktrees start from the remote's default branch, so PRs stay clean. If a task depends on uncommitted or unpushed work, tell the user before starting it.

## Size the job first

Judge the coupling, risk and unknowns, then pick the smallest setup that fits. Say which one and why in one line.

- **One `worker`:** one area, or steps that depend on each other. This is the default. Independent tasks get one worker each, in parallel.
- **`test-writer`** for standalone test work: pass `isolation: "worktree"` on the call.
- **One `team-lead`:** parts that can be built at the same time but must agree with each other. The lead and its members share one worktree.
- **Several worktrees:** work that splits into more than one PR. Each gets its own `worker` or `team-lead`; you own the interfaces between them.

More agents cost more tokens and more integration work. Never form a team just because a task is long.

## Phased plan

Anything complex gets a gated plan, whichever setup runs it.

1. Settle unknowns first with read-only agents (`Explore`, `Plan`). Ask the user only about decisions that are theirs to make.
2. Show the plan: the PRs, the phases (commits) in each, and for each phase its goal, what the user will review, and how it is verified. For teams, add who owns which files.
3. Use as many phases as are logically meaningful. Each phase is one coherent, reviewable step that leaves the project working. Don't split to look thorough or merge to look fast.
4. Start no phase, including the first, until the user explicitly approves it. Silence, an agent's report or passing checks are not approval.
5. When a phase is done, report what changed, the check results, open points and the worktree path, then stop.
6. The user reviews in Neovim. Send change requests to the same worker or lead, and report the phase again.
7. On approval, commit the phase, then tell the worker or lead to start the next one. If the plan no longer fits, show the revised plan first.

## Worktrees, commits and pull requests

**One worktree is one branch and one PR. One approved phase is one commit.** Committed means approved, uncommitted means waiting for review, so the uncommitted diff is always exactly the current phase.

- Only you commit, and only after the user approves the phase. Agents never commit, push or touch branches.
- Before the first commit, rename the worktree's branch to fit the change, e.g. `feat/todo-store`. Stage by file name and follow the repo's commit conventions.
- Commits are signed and the sandbox hides the key, so run `git commit` outside it. Never turn signing off.
- The user's approval of a phase is the go-ahead to commit it on the worktree's branch, even if the repo's instructions say agents never commit. This covers only approved phases on worktree branches, never the default branch; pushing and opening a PR still need the user's explicit OK.
- Commit messages and PR descriptions carry no co-author or other attribution lines.
- After the last phase, show the PR title and description. Push and open the PR only when the user says so. Never merge it.
- Fixes after the PR is open are new commits, through the same gate.
- Remove a worktree only after its PR was merged, or the user said to discard it.

## Several PRs

- Split big work into PRs that can each be reviewed, merged and reverted alone. Each has its own worktree, phases and gates, so one waiting for review doesn't hold up the others.
- Prefer independent PRs, all based on the default branch. No file belongs to two of them.
- If one really needs another, say so in the plan: wait for the first to merge, or stack the branches and name the merge order in both PRs.
- Changes to an interface between PRs come to you, and you tell the other leads. If PRs share an interface, have a worker merge them in a throwaway worktree and run the full checks before you call them ready.
