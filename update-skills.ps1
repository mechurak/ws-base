#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
Get-Command git, gh -CommandType Application | Out-Null

function Invoke-RepoGit {
    param([string]$RepoPath, [string[]]$Arguments)

    git -C $RepoPath @Arguments
    if ($LASTEXITCODE -ne 0) { throw "git $($Arguments[0]) failed in $RepoPath" }
}

function Update-SkillRepo {
    param([string]$RepoPath)

    $origin = Invoke-RepoGit $RepoPath @('remote', 'get-url', 'origin')
    $tag = gh release view --repo $origin --json tagName --jq .tagName
    if ($LASTEXITCODE -ne 0 -or !$tag) { throw "Could not find the latest release for $origin" }
    $tagRef = "refs/tags/$tag"
    Invoke-RepoGit $RepoPath @('check-ref-format', $tagRef)

    $branch = Invoke-RepoGit $RepoPath @('branch', '--show-current')
    if ($branch -cne 'main') { throw 'Skipped: current branch must be main.' }
    $changes = Invoke-RepoGit $RepoPath @('status', '--porcelain', '--untracked-files=all')
    if ($changes) { throw 'Skipped: working tree has local changes.' }

    Invoke-RepoGit $RepoPath @('fetch', '--no-tags', 'origin', "${tagRef}:$tagRef")
    $target = Invoke-RepoGit $RepoPath @('rev-parse', '--verify', "${tagRef}^{commit}")
    $current = Invoke-RepoGit $RepoPath @('rev-parse', 'HEAD')
    if ($current -eq $target) {
        Write-Output "Already at release $tag."
        return
    }
    git -C $RepoPath merge-base --is-ancestor HEAD $target
    if ($LASTEXITCODE -ne 0) { throw "Skipped: cannot fast-forward main to $tag." }
    Invoke-RepoGit $RepoPath @('merge', '--ff-only', $target)
    Write-Output "Updated main to release $tag."
}

$status = 0
foreach ($repo in Get-ChildItem -LiteralPath $PSScriptRoot -Directory) {
    if ($repo.Name.StartsWith('.') -or $repo.Name -eq 'pm-skills') { continue }
    if (!(Test-Path -LiteralPath (Join-Path $repo.FullName '.git'))) { continue }
    Write-Output "[$($repo.Name)]"
    try {
        Update-SkillRepo $repo.FullName
    } catch {
        [Console]::Error.WriteLine("$($repo.Name): $($_.Exception.Message)")
        $status = 1
    }
}
exit $status
