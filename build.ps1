# Build the lecture notes first: the solutions import their labels with xr.
[CmdletBinding()]
param([string]$OutDir = '.')
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    $output = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutDir)
    New-Item -ItemType Directory -Force -Path (Join-Path $output 'chapters') | Out-Null
    foreach ($doc in 'main', 'solutions') {
        & latexmk -xelatex -synctex=1 -interaction=nonstopmode -halt-on-error -file-line-error "-outdir=$output" "$doc.tex"
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
} finally {
    Pop-Location
}
