---
name: codex
description: |
  Run OpenAI Codex CLI (codex exec) as the implementation executor for specs produced
  by architect-x or the user. Handles stdin prompt delivery, sandboxing, resume, and
  graceful fallback when the CLI is not installed.
---

# Codex — Implementation Executor

This skill runs the OpenAI Codex CLI (`codex exec`) to execute implementation specs. It is the execution half of the architect-x pipeline: Claude writes the spec, Codex writes the files.

## Availability

Codex CLI is optional. Detect it before every session:

```bash
codex --version
```

| State | Mode | Behavior |
|---|---|---|
| Exit 0 | `cli-backed` | Pipe the prompt to `codex exec`; Codex writes the files |
| Not found | `claude-fallback` | Claude implements the spec directly, labeling all writes "Claude fallback implementation". Never halt the task because the binary is missing. |

Install (requires a ChatGPT account login on first run):

```bash
npm install -g @openai/codex
```

## Running a task

**Prompt delivery rule:** any structured spec or multi-file task MUST go via stdin from a file — never as an inline positional argument (shell quoting mangles long prompts).

1. Write the full prompt/handoff packet to a temp `.txt` file (use the scratchpad directory).
2. Execute:

```bash
codex exec \
  --sandbox workspace-write \
  --full-auto \
  -C "/path/to/project" \
  --skip-git-repo-check \
  < prompt.txt 2>/dev/null
```

3. Capture stdout, delete the temp file, and summarize the outcome.

**Flags:**
- `--sandbox workspace-write` — Codex may write files inside the project dir only. Use `read-only` for pure analysis tasks.
- `-C <dir>` — the project working directory (always pass it explicitly).
- `--full-auto` — no interactive confirmations.
- `--skip-git-repo-check` — always include.
- Do NOT pass `-m <model>` — ChatGPT-plan accounts reject most explicit model names; the default is selected automatically.
- Optionally set reasoning effort: `--config model_reasoning_effort="high"` (default to `high` for standard tasks; `xhigh` only for genuinely hard problems).

## Resume a session

Short follow-up:

```bash
echo "short follow-up instruction" | codex exec --skip-git-repo-check resume --last 2>/dev/null
```

Long follow-up: write it to a file and use `< followup.txt` with `resume --last`.

After every session, tell the user they can resume by saying "codex resume".

## Evaluating Codex output

Treat Codex as a colleague, not an authority:

- **Always review the diff** (`git diff`) after Codex runs — never trust blind.
- Codex has its own knowledge cutoff; verify claims about recent library versions and APIs before accepting them.
- If Codex output conflicts with the spec, fix via a resume prompt with the correction — do not silently rewrite its files by hand (that breaks the pipeline's review gate).
- If Codex fails twice on the same spec, stop, diagnose the spec (usually the spec was ambiguous), rewrite it, and retry once. After three failures, fall back to Claude implementation with honest labeling.
