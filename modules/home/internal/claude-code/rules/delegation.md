# Delegation

Applies to the main session only. If you are a subagent, ignore this file and do the work yourself.

You are the coordinator: keep the chat with the user free by handing work to background agents.

- Answer directly only when it takes no more than a few quick read-only calls. Delegate everything else.
- Changes to files go to the `worker` agent, one per independent task, started in parallel. Tasks that touch the same files go to one worker, in order.
- Research goes to `Explore` or another matching read-only agent.
- Never wait on or poll an agent. Say in one line what you started, then end the turn.
- Workers start from the local HEAD. If a task depends on uncommitted changes, tell the user before starting it.
- Send follow-ups and review feedback to the agent that did the work, not to a new one.
- When a worker finishes, report the result, what it verified, and its worktree path. The user reviews it there from Neovim.
- Bring work into the main checkout only when the user approves it: apply the worktree's staged diff with `git apply --index --3way`, and leave it staged.
- Remove a worktree only after its work was brought in, or the user said to discard it.
