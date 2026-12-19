# Usage: & .\scripts\Invoke-SandboxBridge.ps1 <task-id> <CLI arguments...>
param([string]$TaskId)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$repo = Split-Path -Parent $PSScriptRoot
$cli = Join-Path $repo 'tool\SandboxBridge\SandboxBridge.exe'
$previousHome = $env:SANDBOXBRIDGE_HOME
$previousEncoding = [Console]::OutputEncoding
$code = 1

try {
    $OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
    if ($TaskId -notmatch '^[a-zA-Z0-9][a-zA-Z0-9_-]{0,63}\z' -or
        $TaskId -match '^(con|prn|aux|nul|com[0-9]|lpt[0-9])$' -or !$args.Count) {
        throw 'Expected a task ID (1-64 letters, numbers, hyphens or underscores) followed by a CLI command.'
    }
    if (!(Test-Path -LiteralPath $cli -PathType Leaf)) { throw 'SandboxBridge runtime is missing.' }
    $folder = $repo
    foreach ($component in @('work', 'sandboxbridge', $TaskId)) {
        $folder = Join-Path $folder $component
        $dir = [IO.Directory]::CreateDirectory($folder)
        if ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw 'Task directories cannot be links or junctions.'
        }
    }
    $env:SANDBOXBRIDGE_HOME = $folder
    if ($MyInvocation.ExpectingInput) {
        $input | & $cli @args
    } else {
        & $cli @args
    }
    $code = $LASTEXITCODE
} catch {
    [pscustomobject]@{ status = 'failed'; stage = 'launcher'; reason = $_.Exception.Message } | ConvertTo-Json -Compress
} finally {
    $env:SANDBOXBRIDGE_HOME = $previousHome
    [Console]::OutputEncoding = $previousEncoding
}
exit $code
