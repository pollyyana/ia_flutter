$j = [Console]::In.ReadToEnd() | ConvertFrom-Json
$f = $j.tool_input.file_path
if (-not $f -or -not $f.EndsWith(".go") -or -not (Test-Path $f)) { exit 0 }

& go fmt $f 2>&1 | Out-Null
$d = Split-Path -Parent $f
$a = (& go vet $d 2>&1 | Out-String).Trim()
if ($LASTEXITCODE -ne 0) {
    @{decision="block";reason="CORRIGIR TODOS antes de salvar:`n$a"} | ConvertTo-Json -Compress
    exit 2
}
exit 0
