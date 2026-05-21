# fetch-trending.ps1
# Scrapes github.com/trending?since=<period>, parses top N repos into JSON.
# Output schema (array): rank, repo, url, language, stars_this, stars_total, description.
# Tolerant by design: if the page layout changes and parsing yields <5 rows,
# logs a warning but still writes whatever was extracted. Never throws — the
# caller can skip ingestion if the file is missing/empty.

param(
    [ValidateSet('daily','weekly','monthly')]
    [string]$Since = 'weekly',
    [int]$Top      = 10,
    [string]$OutPath = $null
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$url = "https://github.com/trending?since=$Since"

try {
    $resp = Invoke-WebRequest `
        -Uri $url `
        -UseBasicParsing `
        -UserAgent 'Mozilla/5.0 obsidian-claude-wiki-trending' `
        -TimeoutSec 30
    $html = $resp.Content
} catch {
    Write-Warning "fetch failed: $($_.Exception.Message)"
    if (-not $OutPath) { $OutPath = Join-Path $PWD ".tmp_trending-$(Get-Date -Format 'yyyy-MM-dd').json" }
    '[]' | Out-File -FilePath $OutPath -Encoding utf8
    return $OutPath
}

# Each repo block is <article class="Box-row">...</article>
$blockRegex = [regex]::new('(?s)<article class="Box-row"[^>]*>(.*?)</article>')
$blocks     = $blockRegex.Matches($html)

$results = @()
$rank    = 0

foreach ($m in $blocks) {
    if ($rank -ge $Top) { break }
    $block = $m.Groups[1].Value

    # Repo path: anchor inside <h2 class="h3 lh-condensed"> — bind to h2 so we skip sponsor cards
    $repoM = [regex]::Match($block, '(?s)<h2 class="h3 lh-condensed">[^<]*<a[^>]+href="/([^"/]+/[^"]+?)"')
    if (-not $repoM.Success) { continue }
    $repo = $repoM.Groups[1].Value.TrimEnd('/')

    # Skip GitHub Sponsors promo cards — they share the .Box-row class
    if ($repo -like 'sponsors/*') { continue }

    # Description: <p class="col-9 ...">desc</p>
    $descM = [regex]::Match($block, '(?s)<p class="col-9[^"]*"[^>]*>\s*(.*?)\s*</p>')
    $desc  = ''
    if ($descM.Success) {
        $d = $descM.Groups[1].Value
        $d = [regex]::Replace($d, '<[^>]+>', '')
        $d = [System.Net.WebUtility]::HtmlDecode($d)
        $desc = ($d.Trim() -replace '\s+', ' ')
    }

    # Language: <span itemprop="programmingLanguage">JavaScript</span>
    $langM = [regex]::Match($block, '<span itemprop="programmingLanguage">([^<]+)</span>')
    $lang  = if ($langM.Success) { $langM.Groups[1].Value.Trim() } else { '' }

    # Stars this period: span has data-view-component first, then class="d-inline-block float-sm-right"
    # Text "1,234 stars this week" sits AFTER an inner <svg>...</svg>.
    $starsThisM = [regex]::Match($block, '(?s)class="d-inline-block float-sm-right"[^>]*>.*?([\d,]+)\s+stars\s+this\s+\w+')
    $starsThis  = if ($starsThisM.Success) { [int]($starsThisM.Groups[1].Value -replace ',','') } else { 0 }

    # Total stargazers: <a href="/owner/repo/stargazers" ...><svg>...</svg> 12,345 </a>
    $totalPattern = '(?s)href="/' + [regex]::Escape($repo) + '/stargazers".*?</svg>\s*([\d,]+)\s*</a>'
    $totalM       = [regex]::Match($block, $totalPattern)
    $total        = if ($totalM.Success) { [int]($totalM.Groups[1].Value -replace ',','') } else { 0 }

    $rank++
    $results += [pscustomobject]@{
        rank        = $rank
        repo        = $repo
        url         = "https://github.com/$repo"
        language    = $lang
        stars_this  = $starsThis
        stars_total = $total
        description = $desc
    }
}

if ($results.Count -lt 5) {
    Write-Warning "parsed only $($results.Count) repos — github.com/trending HTML may have changed"
}

if (-not $OutPath) {
    $OutPath = Join-Path $PWD ".tmp_trending-$(Get-Date -Format 'yyyy-MM-dd').json"
}

# ConvertTo-Json on PS 5.1 quirks: piping wraps into {value, Count}; -InputObject of
# single-element array unwraps. Handle 0/1/N explicitly.
if ($results.Count -eq 0) {
    $jsonOut = '[]'
} elseif ($results.Count -eq 1) {
    $jsonOut = '[' + (ConvertTo-Json -InputObject $results[0] -Depth 4) + ']'
} else {
    $jsonOut = ConvertTo-Json -InputObject $results -Depth 4
}
$jsonOut | Out-File -FilePath $OutPath -Encoding utf8

Write-Host "[OK] $($results.Count) trending repos → $OutPath"
return $OutPath
