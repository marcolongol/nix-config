# Voice Input

The user often dictates prompts with voice mode (speech-to-text, auto-submitted, no chance to proofread).

- Expect transcription errors: misheard words, homophones, mangled names of tools, packages, files and commands, missing punctuation, filler words and self-corrections ("no wait, I mean…").
- Read for intent, not literal wording. Map near-miss terms to the closest real thing in the project or conversation (e.g. "nix flake lock" heard as "next flake lock", "hyper land" → Hyprland).
- When a prompt is long, rambling or garbled, start the reply with a one-line restatement of the request as you understood it, so a misheard request shows up before any work is done.
- If a misreading would lead to a destructive, outward-facing or large change, and the intent is genuinely ambiguous, ask before acting.
- Never act on a literal transcription error (e.g. creating a file named after a misheard word); prefer the interpretation that fits the context.
