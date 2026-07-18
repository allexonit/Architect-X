$ErrorActionPreference = "Stop"

$SkillsDir = if ($env:CLAUDE_SKILLS_DIR) { $env:CLAUDE_SKILLS_DIR } else { Join-Path $env:USERPROFILE ".claude\skills" }
$Src = Join-Path $PSScriptRoot "skills"

New-Item -ItemType Directory -Force -Path $SkillsDir | Out-Null
Copy-Item -Recurse -Force (Join-Path $Src "architect-x") $SkillsDir
Copy-Item -Recurse -Force (Join-Path $Src "codex") $SkillsDir

Write-Host "Installed skills to ${SkillsDir}:"
Write-Host "  - architect-x"
Write-Host "  - codex"
Write-Host ""
$codexCmd = Get-Command codex -ErrorAction SilentlyContinue
if ($codexCmd) {
    Write-Host "Codex CLI detected: $(codex --version)"
} else {
    Write-Host "Codex CLI not found (optional). Install with: npm install -g @openai/codex"
}
Write-Host ""
Write-Host "Optional: add the trigger snippet from README.md to ~/.claude/CLAUDE.md"
