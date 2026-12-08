param([string]$Exe = "src\SlimMD\bin\Release\net9.0-windows\SlimMD.exe")

# PDF export must not produce blank pages. A diagram taller than the printable
# page used to be pushed onto a fresh page and leave the previous page empty.
# The fixture contains such a diagram; the exported PDF is rendered page by
# page by tools\pdfcheck and every page must contain visible ink.
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root

$results = @()
function Report([string]$name, [bool]$ok, [string]$detail = "") {
    $script:results += [pscustomobject]@{ Check = $name; OK = $ok }
    Write-Output ("[{0}] {1} {2}" -f ($(if ($ok) { "PASS" } else { "FAIL" })), $name, $detail)
}

$source = Join-Path $root "testdata\pdf_fixture.md"
$pdf = Join-Path $root "testdata\pdf_fixture.pdf"
Remove-Item $pdf -ErrorAction SilentlyContinue

Stop-Process -Name SlimMD -Force -ErrorAction SilentlyContinue
$exported = $null
try {
    $exported = & (Join-Path $PSScriptRoot "export-pdf.ps1") -Source $source -Exe $Exe 2>&1 |
        Where-Object { $_ -match '\.pdf' } | Select-Object -Last 1
} catch {
    Write-Output "export error: $($_.Exception.Message)"
}

$ok = Test-Path $pdf
Report "PDF export completes" $ok "size=$(if ($ok) { (Get-Item $pdf).Length } else { 0 })"

if ($ok) {
    $out = & dotnet run --project (Join-Path $root "tools\pdfcheck") -v q -- $pdf 2>&1
    $code = $LASTEXITCODE
    $pages = ($out | Where-Object { $_ -match '^pages=(\d+)' } | ForEach-Object { [int]$Matches[1] } | Select-Object -First 1)
    $blank = @($out | Where-Object { $_ -match '<-- BLANK' }).Count
    Report "PDF has pages" ($pages -ge 2) "pages=$pages"
    Report "PDF has no blank pages" (($code -eq 0) -and ($blank -eq 0)) "blank=$blank"
    if ($code -ne 0) { $out | Select-Object -Last 12 | ForEach-Object { Write-Output "    $_" } }
}

Stop-Process -Name SlimMD -Force -ErrorAction SilentlyContinue

$failed = @($results | Where-Object { -not $_.OK })
Write-Output ""
Write-Output ("total={0} passed={1} failed={2}" -f $results.Count, ($results.Count - $failed.Count), $failed.Count)
if ($failed.Count) { exit 1 }
