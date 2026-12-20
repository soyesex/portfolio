function Get-CheckedOutBranches {
    git worktree list --porcelain |
        Where-Object { $_ -like 'branch refs/heads/*' } |
        ForEach-Object { $_ -replace '^branch refs/heads/', '' }
}

function Get-MergedPullRequestHeads($branch) {
    gh pr list --head $branch --state merged --json headRefOid --jq '.[].headRefOid'
}

function Test-BranchFullyMerged($branch) {
    $localTip = git rev-parse $branch
    $mergedHeads = @(Get-MergedPullRequestHeads $branch)
    return $mergedHeads -contains $localTip
}

$checkedOutBranches = @(Get-CheckedOutBranches)
$localBranches = git for-each-ref --format='%(refname:short)' 'refs/heads/feat/*' 'refs/heads/fix/*'

foreach ($branch in $localBranches) {
    if ($checkedOutBranches -contains $branch) {
        Write-Output "kept, checked out in a worktree: $branch"
    }
    elseif (Test-BranchFullyMerged $branch) {
        git branch -D $branch | Out-Null
        Write-Output "deleted, its pull request was merged: $branch"
    }
    else {
        Write-Output "kept, no merged pull request at this commit: $branch"
    }
}
