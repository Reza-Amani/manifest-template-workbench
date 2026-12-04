<#
.SYNOPSIS
Rebuilds the gitignored .agents/skills discovery shim on Windows.

.DESCRIPTION
Creates one junction per skill folder in .agents/skills so tools find each
skill as .agents/skills/<name>/SKILL.md. The only source is .manifest/skills.
Flows stay in .manifest/flows and are not linked. Safe to re-run; run it again
after adding, renaming, or removing a skill, and after every clone.
#>
$ErrorActionPreference = 'Stop'

$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$shim = Join-Path $root '.agents\skills'
$skillsRoot = Join-Path $root '.manifest\skills'

function Test-IsLink($item) {
  [bool]($item.Attributes -band [IO.FileAttributes]::ReparsePoint)
}

# Collect first so a later failure does not leave a half-updated shim.
$skills = @()
if (Test-Path -LiteralPath $skillsRoot) {
  foreach ($dir in Get-ChildItem -LiteralPath $skillsRoot -Directory) {
    $skillFile = Join-Path $dir.FullName 'SKILL.md'
    if (-not (Test-Path -LiteralPath $skillFile)) {
      Write-Warning "Skipping $($dir.FullName): no SKILL.md"
      continue
    }
    $declared = Get-Content -LiteralPath $skillFile -TotalCount 20 |
      Select-String -Pattern '^name:\s*["'']?([^"''\s]+)' | Select-Object -First 1
    if ($declared -and $declared.Matches[0].Groups[1].Value -ne $dir.Name) {
      Write-Warning "${skillFile}: name '$($declared.Matches[0].Groups[1].Value)' does not match folder '$($dir.Name)'; tools may not load it"
    }
    $skills += [pscustomobject]@{ Name = $dir.Name; Path = $dir.FullName }
  }
}

New-Item -ItemType Directory -Force -Path $shim | Out-Null

# Remove only links this script owns: targets under .manifest/skills, or dangling.
foreach ($item in Get-ChildItem -LiteralPath $shim -Force) {
  if (-not (Test-IsLink $item)) { continue }
  $target = [string]($item.Target | Select-Object -First 1)
  $owned = $target -match '[\\/]\.manifest[\\/]skills' -or
    -not (Test-Path -LiteralPath $item.FullName)
  if ($owned) { [IO.Directory]::Delete($item.FullName, $false) }
}

foreach ($skill in $skills) {
  $link = Join-Path $shim $skill.Name
  if (Test-Path -LiteralPath $link) {
    Write-Warning "Skipping $($skill.Name): $link already exists and is not a manifest link"
    continue
  }
  New-Item -ItemType Junction -Path $link -Target $skill.Path | Out-Null
  Write-Host "linked $($skill.Name) -> $($skill.Path)"
}

# Claude Code discovers project skills in .claude/skills: point it at the shim.
$claudeSkills = Join-Path $root '.claude\skills'
New-Item -ItemType Directory -Force -Path (Join-Path $root '.claude') | Out-Null
$existing = Get-Item -LiteralPath $claudeSkills -Force -ErrorAction SilentlyContinue
if (-not $existing) {
  New-Item -ItemType Junction -Path $claudeSkills -Target $shim | Out-Null
  Write-Host "linked .claude\skills -> $shim"
} elseif (-not (Test-IsLink $existing)) {
  Write-Warning "Skipping .claude\skills: it already exists and is not a link"
}

Write-Host "Done: $($skills.Count) skill(s) found."
