# architect-x

**Token-saving hybrid pipeline for Claude Code: Claude thinks, Codex executes.**

architect-x is a pair of [Claude Code skills](https://docs.anthropic.com/en/docs/claude-code/skills) that enforce a simple division of labor:

```
User request
    │
    ▼
Claude (architect-x)          ← classify task, write spec, produce handoff packet
    │
    ▼
Codex CLI (codex exec)        ← write ALL the files (billed to ChatGPT subscription)
    │
    ▼
Claude                        ← review diff, validate (tsc/build/lint), report PASS/FAIL
```

**Why:** Claude tokens are expensive and rate-limited. Bulk file-writing (boilerplate, scaffolding, batch refactors) burns them fast. OpenAI's Codex CLI executes a precise spec well and bills to a ChatGPT subscription instead. Claude keeps the high-leverage work — context, architecture, specs, review, security — and delegates the typing.

## Requirements

- [Claude Code](https://claude.com/claude-code) (any plan)
- **Optional:** [OpenAI Codex CLI](https://github.com/openai/codex) — `npm install -g @openai/codex` + ChatGPT login.
  Without it, the pipeline still works: Claude implements directly and honestly labels it as fallback.

## Install

Clone and copy the two skills into your Claude Code skills directory:

**macOS / Linux:**
```bash
git clone https://github.com/YOUR_USER/architect-x.git
cd architect-x && ./install.sh
```

**Windows (PowerShell):**
```powershell
git clone https://github.com/YOUR_USER/architect-x.git
cd architect-x; .\install.ps1
```

Or manually: copy `skills/architect-x/` and `skills/codex/` into `~/.claude/skills/`.

**Recommended:** add this to your `~/.claude/CLAUDE.md` so the pipeline triggers automatically:

```markdown
# architect-x
When I start any feature, sprint, refactor, or implementation task — or type
`/architect-x` — invoke the Skill tool with `skill: "architect-x"` before
touching any code. Claude writes specs and reviews; Codex CLI writes files.
```

## Usage

```
/architect-x implement a REST endpoint for user notifications
```

Or just describe the task naturally ("build...", "implement...", "refactor...") — the skill description makes Claude route through the pipeline.

What you get per task:

1. **Routing decision** — task class, execution profile (FAST / BALANCED / DEEP / AUTONOMOUS), risk flags
2. **Codex Handoff Packet** — a self-contained spec (files to read/create/modify, constraints, validation commands, success criteria)
3. **Execution** — Codex writes the files; Claude never implements in parallel
4. **Review + validation** — diff review, typecheck/build/lint, security-focused pass on sensitive paths
5. **Honest report** — `PASS / PARTIAL / FAIL`, with the executor truthfully labeled (`cli-backed` vs `claude-fallback`)

## Design principles

- **File changes → Codex. No exceptions.** The moment Claude writes files "just this once", the diff-review gate is lost.
- **Specs must be self-contained.** Codex can't see your conversation — the handoff packet carries everything.
- **Graceful degradation.** No Codex CLI installed? Nothing breaks; Claude implements with honest labeling.
- **No permission theater.** If the task is non-destructive, the pipeline runs end-to-end without stopping to ask "shall I proceed?".

## Instalação rápida (PT-BR)

1. `npm install -g @openai/codex` e faça login com sua conta ChatGPT (opcional, mas é onde mora a economia de tokens).
2. Copie as pastas `skills/architect-x` e `skills/codex` para `~/.claude/skills/` (no Windows: `C:\Users\SEU_USUARIO\.claude\skills\`).
3. Adicione o gatilho sugerido acima ao seu `~/.claude/CLAUDE.md`.
4. Use `/architect-x <tarefa>` em qualquer projeto. O Claude escreve o spec e revisa; o Codex escreve os arquivos.

## License

MIT
