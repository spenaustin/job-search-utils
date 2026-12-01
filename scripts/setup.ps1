<#
.SYNOPSIS
  Creates your job-search workspace and renders the task prompts for it.

.EXAMPLE
  .\scripts\setup.ps1 -Workspace "$HOME\Job Search"
#>
param(
  [string]$Workspace = (Join-Path $HOME "Job Search")
)

$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot
$Workspace = [System.IO.Path]::GetFullPath($Workspace)

New-Item -ItemType Directory -Force (Join-Path $Workspace "jobs") | Out-Null

foreach ($f in "profile.md", "seen-jobs.csv") {
  $dest = Join-Path $Workspace $f
  if (Test-Path $dest) { Write-Host "Keeping existing $dest" }
  else { Copy-Item (Join-Path $repo "templates\$f") $dest; Write-Host "Created $dest" }
}

$dist = Join-Path $repo "dist"
New-Item -ItemType Directory -Force $dist | Out-Null
foreach ($t in Get-ChildItem (Join-Path $repo "tasks") -Filter *.md) {
  $text = (Get-Content $t.FullName -Raw).Replace("{{WORKSPACE}}", $Workspace)
  $out = Join-Path $dist $t.Name
  Set-Content -Path $out -Value $text -Encoding utf8
  Write-Host "Rendered $out"
}

if (-not (Test-Path (Join-Path $Workspace "base-resume.docx"))) {
  Write-Warning "Copy your resume to $Workspace\base-resume.docx (Word format) before the first run."
}
Write-Host "`nNext: edit $Workspace\profile.md, then follow README step 5 to create the scheduled tasks."
