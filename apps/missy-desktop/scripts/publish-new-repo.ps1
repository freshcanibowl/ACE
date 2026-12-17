# Publishes the AI Missy (missy-desktop) ship candidate to a NEW public GitHub repository.
# Read-only on project files; performs git init/commit/push only. Never embeds secrets.
# Run: powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\publish-new-repo.ps1 -GithubUrl <ssh-or-https-url> [-RemoteName origin]
param(
  [Parameter(Mandatory = $true)][string]$GithubUrl,
  [string]$RemoteName = "origin",
  [string]$Branch = "main"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot

# Preflight: run the submission preflight checks before anything leaves the machine.
python (Join-Path $root "scripts\submission_preflight.py")
if ($LASTEXITCODE -ne 0) { throw "submission_preflight.py failed; aborting publish." }

# Confirm the files a judge needs are present before publishing.
foreach ($entry in @("START_HERE_WINDOWS.ps1", "SHIP_README.md", "scripts\submission_preflight.py")) {
  if (-not (Test-Path (Join-Path $root $entry))) { throw "Missing required ship file: $entry" }
}

git -C $root rev-parse --is-inside-work-tree *> $null
if ($LASTEXITCODE -ne 0) { git -C $root init }

git -C $root add -A
git -C $root commit -m "AI Missy missy-desktop ship candidate" --allow-empty
git -C $root branch -M $Branch

$existing = git -C $root remote
if ($existing -contains $RemoteName) { git -C $root remote set-url $RemoteName $GithubUrl }
else { git -C $root remote add $RemoteName $GithubUrl }

Write-Host "Review the staged history, then push manually:"
Write-Host "  git -C $root push -u $RemoteName $Branch"
Write-Host "Publishing is intentionally a separate manual step so you can audit what leaves the machine."
