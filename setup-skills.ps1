#Requires -Version 5.1
$ErrorActionPreference = 'Stop'

foreach ($line in Get-Content -LiteralPath (Join-Path $PSScriptRoot 'skills.lock')) {
    $name, $url, $commit = $line.Trim() -split '\s+'
    $repo = Join-Path $PSScriptRoot $name
    if (Get-Item -LiteralPath $repo -Force -ErrorAction SilentlyContinue) {
        if (!(Test-Path -LiteralPath (Join-Path $repo '.git'))) {
            throw "Expected a Git checkout at $repo"
        }
        git -C $repo rev-parse --verify --quiet 'HEAD^{commit}' | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Invalid Git checkout at $repo" }
        continue
    }

    # Publish the checkout only after the pinned commit is ready.
    $staging = Join-Path $PSScriptRoot ('.setup-' + [guid]::NewGuid())
    git clone --config core.symlinks=true --no-checkout -- $url $staging
    if ($LASTEXITCODE -ne 0) { throw "Clone failed for $name ($staging)" }
    git -C $staging switch -C main $commit
    if ($LASTEXITCODE -ne 0) { throw "Checkout failed for $name ($staging)" }
    [IO.Directory]::Move($staging, $repo)
}

$superpowers = Join-Path $PSScriptRoot 'superpowers/skills'
$sources = @(Get-ChildItem -LiteralPath $superpowers -Directory | Where-Object {
    Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') -PathType Leaf
} | ForEach-Object { $_.FullName })
if (!$sources.Count) { throw "No skills found in $superpowers" }

$fixedSources = @(
    'archify/archify'
    'archify/archify-pr'
    'addyosmani-agent-skills/skills/documentation-and-adrs'
    'obsidian-skills/plugins/obsidian/skills/obsidian-markdown'
    'pm-skills/pm-execution/skills/create-prd'
    'pm-skills/pm-execution/skills/user-stories'
    'pm-skills/pm-execution/skills/test-scenarios'
    'ui-ux-pro-max-skill/.claude/skills/ui-ux-pro-max'
    'ui-ux-pro-max-skill/.claude/skills/design-system'
    'ui-ux-pro-max-skill/.claude/skills/ui-styling'
    'vercel-agent-skills/skills/react-best-practices'
)
foreach ($relative in $fixedSources) {
    $source = Join-Path $PSScriptRoot $relative
    if (!(Test-Path -LiteralPath (Join-Path $source 'SKILL.md') -PathType Leaf)) {
        throw "Missing SKILL.md in $source"
    }
    $sources += [IO.Path]::GetFullPath($source)
}

foreach ($agent in '.agents', '.claude') {
    $dest = Join-Path $HOME "$agent/skills"
    [IO.Directory]::CreateDirectory($dest) | Out-Null
    foreach ($source in $sources) {
        $name = Split-Path $source -Leaf
        if ($source -eq (Join-Path $PSScriptRoot 'vercel-agent-skills/skills/react-best-practices')) {
            $name = 'vercel-react-best-practices'
        }
        $link = Join-Path $dest $name
        $existing = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue
        if ($existing) {
            if ($existing.LinkType -eq 'SymbolicLink') {
                $target = [IO.Path]::Combine($dest, [string]$existing.Target)
                if ([IO.Path]::GetFullPath($target) -eq $source) { continue }
            }
            throw "Skill path already in use: $link"
        }
        New-Item -ItemType SymbolicLink -Path $link -Target $source | Out-Null
    }

    # Only unlink legacy entries pointing into this workspace.
    foreach ($entry in Get-ChildItem -LiteralPath $dest -Force) {
        if ($entry.LinkType -ne 'SymbolicLink') { continue }
        if ($sources -contains [string]$entry.Target) { continue }
        if ($entry.Name -eq 'web-design-guidelines' -and
            [string]$entry.Target -eq (Join-Path $PSScriptRoot 'vercel-agent-skills/skills/web-design-guidelines')) {
            $entry.Delete()
            continue
        }
        foreach ($group in 'pm-execution', 'pm-product-discovery') {
            $legacy = Join-Path $PSScriptRoot "pm-skills/$group/skills/$($entry.Name)"
            if ([string]$entry.Target -eq $legacy) {
                $entry.Delete()
                break
            }
        }
    }
}
Write-Output "Linked $($sources.Count) skills in each of the two agent directories."
