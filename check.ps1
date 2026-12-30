# Checks what dotop and its catalog ask of a module, so that nothing comes back for it later.
# It runs the module. Usage: ./check.ps1 -File target/release/dotop-module-hello.exe [-Tag v1.0.0]
param([Parameter(Mandatory)][string]$File, [string]$Tag)
$ErrorActionPreference = 'Stop'
$texts = Get-Content -Raw -Encoding utf8 (Join-Path $PSScriptRoot 'module.json') | ConvertFrom-Json
$id = $texts.id
if ($id -cnotmatch '^[a-z]([a-z0-9-]{0,30}[a-z0-9])?$') { throw "module.json: '$id' is not a valid id" }
if ($texts.name.Count -ne 2 -or $texts.about.Count -ne 2) { throw 'module.json: name and about need two texts, in English and in Spanish' }
foreach ($text in @($texts.name) + @($texts.about)) { if (-not $text -or $text -match '[|\r\n]') { throw 'module.json: a text is empty, or has | or a line break' } }
if ($texts.name | Where-Object { $_.Length -gt 20 }) { throw 'module.json: a name has up to 20 characters' }
if ($texts.about | Where-Object { $_.Length -gt 120 }) { throw 'module.json: a description has up to 120 characters' }
if ((Split-Path -Leaf $File) -cne "dotop-module-$id.exe") { throw "The program has to be called dotop-module-$id.exe" }
if ($Tag -and $Tag -cnotmatch '^v(0|[1-9][0-9]{0,4})\.(0|[1-9][0-9]{0,4})\.(0|[1-9][0-9]{0,4})$') { throw "The tag has to be like v1.0.0, not $Tag" }
$cargo = Join-Path $PSScriptRoot 'Cargo.toml'
if ($Tag -and (Test-Path $cargo) -and -not (Select-String -Path $cargo -SimpleMatch "version = `"$($Tag.Substring(1))`"" -Quiet)) { throw "Change the version in Cargo.toml to $($Tag.Substring(1)) first" }

$path = (Resolve-Path $File).Path
$bytes = [IO.File]::ReadAllBytes($path)
if ($bytes.Length -gt 8MB) { throw 'It has more than 8 MB' }
$at = if ($bytes.Length -gt 64) { [BitConverter]::ToInt32($bytes, 60) } else { -1 }
if ($at -lt 0 -or $at + 6 -gt $bytes.Length -or [BitConverter]::ToUInt32($bytes, $at) -ne 0x4550 -or [BitConverter]::ToUInt16($bytes, $at + 4) -ne 0x8664) { throw 'It is not a program for 64-bit Windows' }
if ([Text.Encoding]::ASCII.GetString($bytes) -match 'VCRUNTIME140|api-ms-win-crt') { throw 'It needs the Visual C++ runtime, which not every PC has' }

# As dotop does: it has to introduce itself, respect the format and end when its input is closed.
$start = [Diagnostics.ProcessStartInfo]::new($path, 'run --lang en --host 0 --units bytes')
$start.UseShellExecute = $false
$start.RedirectStandardInput = $start.RedirectStandardOutput = $true
$start.StandardOutputEncoding = [Text.UTF8Encoding]::new($false, $true)
$process = [Diagnostics.Process]::Start($start)
try {
    $rest = $process.StandardOutput.ReadLineAsync()
    if (-not $rest.Wait(8000)) { throw 'It says nothing in 8 seconds' }
    if ($rest.Result -cne "DOTOP/1 $id") { throw "Its first line has to be 'DOTOP/1 $id', not '$($rest.Result)'" }
    $rest = $process.StandardOutput.ReadToEndAsync()
    Start-Sleep 2
    $process.StandardInput.Close()
    if (-not $process.WaitForExit(1000)) { throw 'It does not end in the second after its input is closed' }
    foreach ($line in $rest.Result -split "`r?`n") { if ([Text.Encoding]::UTF8.GetByteCount($line) -gt 256) { throw "A line has more than 256 bytes: $($line.Substring(0, 60))..." } }
} finally { if (-not $process.HasExited) { $process.Kill() } }
Write-Host "Right: $id, $([math]::Round($bytes.Length / 1KB)) KB"
