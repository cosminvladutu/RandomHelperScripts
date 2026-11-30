<#
.SYNOPSIS
Installs a skill globally (Copilot CLI, VS Code, Visual Studio) by copying it to several user skill folders.

.PARAMETER Path
Path to the skill file, or to a folder containing it. Prompted if omitted.

.PARAMETER FileName
Skill file name to look for when Path is a folder. Default: SKILL.md.
The file is always installed as SKILL.md.

.PARAMETER Name
Skill name (destination folder). Default: 'name' from the file's frontmatter.

.PARAMETER Targets
Skill root folders, relative to the user profile (or absolute).
Default: .copilot\skills, .claude\skills, .agents\skills.
#>
param(
    [string]$Path,
    [string]$FileName = 'SKILL.md',
    [string]$Name,
    [string[]]$Targets = @('.copilot\skills', '.claude\skills', '.agents\skills')
)

if (-not $Path) { $Path = Read-Host "Path to skill file or folder" }
$Path = $Path.Trim().Trim('"')
if (-not (Test-Path $Path)) { Write-Error "Path not found: $Path"; exit 1 }

$item = Get-Item $Path
if ($item.PSIsContainer) {
    $srcDir = $item.FullName
    $skillFile = Join-Path $srcDir $FileName
} else {
    $srcDir = $item.DirectoryName
    $skillFile = $item.FullName
}
if (-not (Test-Path $skillFile)) { Write-Error "Skill file not found: $skillFile"; exit 1 }

if (-not $Name -and (Get-Content $skillFile -Raw) -match '(?ms)\A---\s*\r?\n.*?^name:\s*["'']?([^\r\n"'']+)') {
    $Name = $Matches[1].Trim()
}
if (-not $Name) { $Name = Read-Host "Could not read 'name' from frontmatter. Skill name" }

$userHome = [Environment]::GetFolderPath('UserProfile')
foreach ($target in $Targets) {
    $root = if ([IO.Path]::IsPathRooted($target)) { $target } else { Join-Path $userHome $target }
    $dest = Join-Path $root $Name
    New-Item -ItemType Directory $dest -Force | Out-Null

    if ($item.PSIsContainer) {
        Copy-Item (Join-Path $srcDir '*') $dest -Recurse -Force
        if ($FileName -ne 'SKILL.md') { Copy-Item $skillFile (Join-Path $dest 'SKILL.md') -Force }
    } else {
        Copy-Item $skillFile (Join-Path $dest 'SKILL.md') -Force
    }
    Write-Host "Installed '$Name' to $dest"
}
Write-Host "Restart Copilot CLI / VS Code / Visual Studio to load it."
