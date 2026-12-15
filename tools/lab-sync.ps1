# Fork only (flickzman/rustyfiles). Branches:
#   main  an exact copy of gelenmedya/rustyfiles main (never commit to it here).
#   lab   upstream main plus this fork's own fixes; where the work happens.
# Fixes are also sent upstream as one pull request each (branch off upstream/main), so lab carries
# as little of its own as possible.
#
# Run from a normal shell with your own gh/git login: upstream changes .github/workflows almost
# daily, and a GitHub Actions token is not allowed to push those, so this sync runs locally.
#
#   .\tools\lab-sync.ps1           mirror main, merge it into lab, push both
#   .\tools\lab-sync.ps1 -Check    also run `cargo check` on lab before pushing
#   .\tools\lab-sync.ps1 -Mine     list lab commits upstream doesn't have
param([switch]$Check, [switch]$Mine)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot)

function Invoke-Git { git @args; if ($LASTEXITCODE -ne 0) { throw "git $args failed" } }

Invoke-Git fetch upstream main --quiet
Invoke-Git fetch origin --quiet

if ($Mine) { git log --oneline --no-merges upstream/main..origin/lab; return }

if (git status --porcelain --untracked-files=no) { throw 'Working tree has changes: commit them first.' }

# Fast-forward only: if upstream ever rewrites main this fails instead of losing anything.
Invoke-Git push origin upstream/main:refs/heads/main
Invoke-Git checkout lab --quiet
Invoke-Git merge --ff-only origin/lab --quiet

$new = git log --oneline --no-merges HEAD..upstream/main
if (-not $new) { 'lab already has everything in upstream main.'; return }
"$(@($new).Count) new upstream commits"

git merge --no-edit -m 'Merge upstream main into lab' upstream/main
if ($LASTEXITCODE -ne 0) {
    'Conflicts (resolve, commit, then run this again):'
    git diff --name-only --diff-filter=U
    exit 1
}

if ($Check) {
    cargo check --locked -p rf-app
    if ($LASTEXITCODE -ne 0) { 'cargo check failed: lab merged locally but not pushed.'; exit 1 }
}

Invoke-Git push origin lab
'lab merged and pushed.'
