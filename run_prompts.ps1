# Sends each prompt in prompts.csv to a local Ollama model and saves the first answer to results.csv.
# Each prompt is a separate request, so no prompt can see another.
# Rows that already have an answer are skipped, so nothing is ever regenerated.
# No thinking setting is sent, so this is for models without a thinking mode, such as llama3.2.
# It never fills in scores, notes or rules.
param(
    [string]$Model = 'llama3.2:3b',
    [int]$Limit = 0          # 0 means all remaining prompts
)
$ErrorActionPreference = 'Stop'
$api  = 'http://localhost:11434/api'
$csv  = Join-Path $PSScriptRoot 'results.csv'
$info = Join-Path $PSScriptRoot 'run_info.txt'

# On a first run, start results.csv from the prompts with an empty answer column.
if (-not (Test-Path -LiteralPath $csv)) {
    Import-Csv -LiteralPath (Join-Path $PSScriptRoot 'prompts.csv') -Encoding UTF8 |
        Select-Object *, model_output |
        Export-Csv -LiteralPath $csv -NoTypeInformation -Encoding UTF8
}
$rows = @(Import-Csv -LiteralPath $csv -Encoding UTF8)
$tag  = (Invoke-RestMethod "$api/tags").models | Where-Object { $_.name -eq $Model }
if (-not $tag) { throw "Model $Model is not installed. Run: ollama list" }
$version = (Invoke-RestMethod "$api/version").version
$setup = "model=$Model; digest=$($tag.digest); ollama=$version; thinking=none; sampling=model defaults"

# Stop if an earlier run used a different setup, so results are never mixed.
$answered = @($rows | Where-Object { $_.model_output })
if ($answered.Count -gt 0 -and (Test-Path -LiteralPath $info)) {
    $first = Get-Content -LiteralPath $info -TotalCount 1
    if ($first -ne $setup) { throw "Setup differs from the earlier run.`nEarlier: $first`nNow:     $setup" }
} else {
    Set-Content -LiteralPath $info -Value $setup -Encoding UTF8
}

$done = 0
foreach ($row in $rows) {
    if ($row.model_output) { continue }
    if ($Limit -gt 0 -and $done -ge $Limit) { break }

    Write-Host "[$($row.id)/$($rows.Count)] $($row.prompt)"
    $body = @{ model = $Model; prompt = $row.prompt; stream = $false } | ConvertTo-Json
    $timer = [Diagnostics.Stopwatch]::StartNew()
    $web = Invoke-WebRequest "$api/generate" -Method Post -UseBasicParsing -TimeoutSec 1800 `
        -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($body))
    # Decode as UTF-8 ourselves; Windows PowerShell would otherwise garble accents and symbols.
    $reply = [Text.Encoding]::UTF8.GetString($web.RawContentStream.ToArray()) | ConvertFrom-Json

    $answer = "$($reply.response)".Trim()
    if (-not $answer) { $answer = '[empty response]' }
    $row.model_output = $answer
    $rows | Export-Csv -LiteralPath $csv -NoTypeInformation -Encoding UTF8
    Add-Content -LiteralPath $info -Encoding UTF8 -Value "id=$($row.id); run=$(Get-Date -Format 'yyyy-MM-dd HH:mm'); seconds=$([int]$timer.Elapsed.TotalSeconds); stopped=$($reply.done_reason)"
    Write-Host "$answer`n"
    $done++
}
Write-Host "Saved $done new answer(s) to results.csv."
