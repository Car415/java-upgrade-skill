param(
    [Parameter(Mandatory = $true)]
    [string]$Owner,

    [Parameter(Mandatory = $true)]
    [string]$Repo,

    [Parameter(Mandatory = $true)]
    [int]$PullRequestNumber,

    [string]$ApiBaseUrl = "https://api.github.com",

    [string]$Token = $env:GITHUB_TOKEN,

    [string]$OutputDirectory = ".codex-upgrade\sample-prs"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($Token)) {
    throw "GitHub token is required. Set `$env:GITHUB_TOKEN or pass -Token."
}

$safeApiBaseUrl = $ApiBaseUrl.TrimEnd("/")
$headers = @{
    Authorization = "Bearer $Token"
    Accept = "application/vnd.github+json"
    "X-GitHub-Api-Version" = "2022-11-28"
    "User-Agent" = "rrcp-java21-springboot-upgrade-skill"
}

function Invoke-GitHubJson {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Uri
    )

    Invoke-RestMethod -Method Get -Uri $Uri -Headers $headers
}

function Save-Json {
    param(
        [Parameter(Mandatory = $true)]
        [object]$Value,

        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    $Value | ConvertTo-Json -Depth 100 | Set-Content -LiteralPath $Path -Encoding UTF8
}

function Get-GitHubPaged {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Uri
    )

    $items = New-Object System.Collections.Generic.List[object]
    $page = 1

    while ($true) {
        $separator = if ($Uri.Contains("?")) { "&" } else { "?" }
        $pageUri = "$Uri${separator}per_page=100&page=$page"
        $pageItems = @(Invoke-GitHubJson -Uri $pageUri)
        foreach ($item in $pageItems) {
            $items.Add($item)
        }

        if ($pageItems.Count -lt 100) {
            break
        }

        $page++
    }

    return $items
}

$prDirectoryName = "$Owner-$Repo-pr-$PullRequestNumber" -replace '[\\/:*?"<>|]', '_'
$targetDirectory = Join-Path -Path $OutputDirectory -ChildPath $prDirectoryName
New-Item -ItemType Directory -Path $targetDirectory -Force | Out-Null

$repoApi = "$safeApiBaseUrl/repos/$Owner/$Repo"
$prUri = "$repoApi/pulls/$PullRequestNumber"

Write-Host "Fetching PR metadata from $prUri"
$pr = Invoke-GitHubJson -Uri $prUri
Save-Json -Value $pr -Path (Join-Path $targetDirectory "pr.json")

Write-Host "Fetching changed files"
$files = Get-GitHubPaged -Uri "$prUri/files"
Save-Json -Value $files -Path (Join-Path $targetDirectory "files.json")

Write-Host "Fetching commits"
$commits = Get-GitHubPaged -Uri "$prUri/commits"
Save-Json -Value $commits -Path (Join-Path $targetDirectory "commits.json")

Write-Host "Fetching review comments"
$comments = Get-GitHubPaged -Uri "$prUri/comments"
Save-Json -Value $comments -Path (Join-Path $targetDirectory "comments.json")

Write-Host "Fetching unified diff"
$diffHeaders = $headers.Clone()
$diffHeaders["Accept"] = "application/vnd.github.v3.diff"
$patch = Invoke-RestMethod -Method Get -Uri $prUri -Headers $diffHeaders
Set-Content -LiteralPath (Join-Path $targetDirectory "patch.diff") -Value $patch -Encoding UTF8

$summaryPath = Join-Path $targetDirectory "summary.md"
$summaryLines = New-Object System.Collections.Generic.List[string]
$summaryLines.Add("# PR $Owner/$Repo#$PullRequestNumber")
$summaryLines.Add("")
$summaryLines.Add("Title: $($pr.title)")
$summaryLines.Add("State: $($pr.state)")
$summaryLines.Add("Base: $($pr.base.ref)")
$summaryLines.Add("Head: $($pr.head.ref)")
$summaryLines.Add("")
$summaryLines.Add("## Changed files")

foreach ($file in $files) {
    $summaryLines.Add("- [$($file.status)] $($file.filename) (+$($file.additions) -$($file.deletions))")
}

Set-Content -LiteralPath $summaryPath -Value $summaryLines -Encoding UTF8

Write-Host "Saved PR artifacts to $targetDirectory"
