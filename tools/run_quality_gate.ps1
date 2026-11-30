param(
    [string]$GodotPath = "D:\Desktop\Godot_v4.6.2-stable_win64.exe",
    [string]$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $GodotPath)) {
    throw "Godot executable was not found: $GodotPath"
}

if (-not (Test-Path -LiteralPath (Join-Path $ProjectRoot "project.godot"))) {
    throw "Project root does not contain project.godot: $ProjectRoot"
}

$blockers = @(
    "Parse Error",
    "Compilation failed",
    "Failed to load script"
)

function Invoke-QualityCheck {
    param(
        [string]$Name,
        [string[]]$Arguments
    )

    Write-Host ""
    Write-Host "== $Name =="
    $output = & $GodotPath @Arguments 2>&1
    $exitCode = $LASTEXITCODE
    $text = ($output | Out-String)
    if (-not [string]::IsNullOrWhiteSpace($text)) {
        Write-Host $text.TrimEnd()
    }

    foreach ($blocker in $blockers) {
        if ($text -like "*$blocker*") {
            throw "$Name failed because blocker text was found: $blocker"
        }
    }

    if ($null -ne $exitCode -and $exitCode -ne 0) {
        throw "$Name failed with exit code $exitCode"
    }
}

Invoke-QualityCheck `
    -Name "Data validation" `
    -Arguments @("--headless", "--path", $ProjectRoot, "--script", "res://tools/validate_data.gd")

Invoke-QualityCheck `
    -Name "Smoke test" `
    -Arguments @("--headless", "--path", $ProjectRoot, "res://tools/smoke_test.tscn")

Invoke-QualityCheck `
    -Name "Raid map headless load" `
    -Arguments @("--headless", "--path", $ProjectRoot, "res://scenes/raid_map.tscn", "--quit")

Invoke-QualityCheck `
    -Name "Main hub headless load" `
    -Arguments @("--headless", "--path", $ProjectRoot, "res://scenes/main_hub.tscn", "--quit")

Write-Host ""
Write-Host "Quality gate passed."
