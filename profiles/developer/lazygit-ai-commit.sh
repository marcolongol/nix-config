# shellcheck shell=bash
prompt="You are a git commit message generator.
You receive a staged diff on stdin and output ONLY the raw commit message (Conventional Commits: subject line plus optional body).
No markdown, no code blocks, no backticks, no preamble, no explanation, no trailing commentary.
Plain text commit message only."

git diff --staged |
  claude -p --setting-sources "" --system-prompt "$prompt" |
  wl-copy && echo "Commit message copied to clipboard."
