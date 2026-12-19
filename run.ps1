<#
.SYNOPSIS
    Build and run Icarus Verilog simulations in this workspace.
.EXAMPLE
    .\run.ps1 hello
    .\run.ps1 counter -Wave
    .\run.ps1 gay_goy -Wave
    .\run.ps1 alu -Wave -Viewer gtkwave
    .\run.ps1 all
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateSet("hello", "counter", "alu", "gay_goy", "all")]
    [string]$Target = "all",

    [switch]$Wave,

    [ValidateSet("auto", "surfer", "gtkwave")]
    [string]$Viewer = "auto"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Find-Tool {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name,

        [string[]]$FallbackDirs = @()
    )

    $cmd = Get-Command $Name -ErrorAction SilentlyContinue
    if ($null -ne $cmd) {
        return $cmd.Source
    }

    foreach ($dir in $FallbackDirs) {
        $candidate = Join-Path $dir ("{0}.exe" -f $Name)
        if (Test-Path -LiteralPath $candidate) {
            return $candidate
        }
    }

    return $null
}

$fallbackDirs = @(
    (Join-Path $env:LOCALAPPDATA "Programs\iverilog\bin"),
    (Join-Path $env:LOCALAPPDATA "Programs\iverilog\gtkwave\bin"),
    "C:\iverilog\bin",
    "C:\iverilog\gtkwave\bin"
)

$surferFallbackDirs = @(
    (Join-Path $env:LOCALAPPDATA "Programs\surfer"),
    (Join-Path $env:LOCALAPPDATA "Programs\surfer\bin")
)

$iverilog = Find-Tool -Name "iverilog" -FallbackDirs $fallbackDirs
$vvp      = Find-Tool -Name "vvp"      -FallbackDirs $fallbackDirs
$surfer   = Find-Tool -Name "surfer"   -FallbackDirs $surferFallbackDirs
$gtkwave  = Find-Tool -Name "gtkwave"  -FallbackDirs $fallbackDirs

if (-not $iverilog -or -not $vvp) {
    Write-Host "[ERROR] Could not find iverilog and/or vvp." -ForegroundColor Red
    Write-Host "Checked PATH and fallback directories: $($fallbackDirs -join ', ')" -ForegroundColor Yellow
    Write-Host "Please run install.bat or install Icarus Verilog (e.g. to C:\iverilog) and try again." -ForegroundColor Yellow
    exit 1
}

# Ensure tool directories are on PATH for this session (keep iverilog\bin ahead of gtkwave\bin to avoid MinGW DLL conflicts)
foreach ($toolPath in @($iverilog, $vvp)) {
    if ($toolPath) {
        $toolDir = Split-Path -Parent $toolPath
        if ($env:PATH -notlike "*$toolDir*") {
            $env:PATH = "$toolDir;$env:PATH"
        }
    }
}
foreach ($viewerPath in @($surfer, $gtkwave)) {
    if ($viewerPath) {
        $viewerDir = Split-Path -Parent $viewerPath
        if ($env:PATH -notlike "*$viewerDir*") {
            $env:PATH = "$env:PATH;$viewerDir"
        }
    }
}

$targets = @{
    "hello" = @{
        Sources = @("src/hello.v")
        Vvp     = "build/hello.vvp"
        Vcd     = $null
    }
    "counter" = @{
        Sources = @("src/counter.v", "tb/counter_tb.v")
        Vvp     = "build/counter.vvp"
        Vcd     = "build/counter.vcd"
    }
    "alu" = @{
        Sources = @("src/alu.v", "tb/alu_tb.v")
        Vvp     = "build/alu.vvp"
        Vcd     = "build/alu.vcd"
    }
    "gay_goy" = @{
        Sources = @("src/gay_goy.v", "tb/gay_goy_tb.v")
        Vvp     = "build/gay_goy.vvp"
        Vcd     = "build/gay_goy.vcd"
    }
}

function Invoke-SimTarget {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name
    )

    $cfg = $targets[$Name]
    Write-Host ""
    Write-Host "=== Target: $Name ===" -ForegroundColor Cyan

    $compileArgs = @("-g2005", "-Wall", "-o", $cfg.Vvp) + $cfg.Sources
    Write-Host "[BUILD] iverilog $($compileArgs -join ' ')" -ForegroundColor DarkGray
    & $iverilog @compileArgs
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Compilation failed for target '$Name'." -ForegroundColor Red
        exit $LASTEXITCODE
    }

    Write-Host "[RUN]   vvp $($cfg.Vvp)" -ForegroundColor DarkGray
    & $vvp $cfg.Vvp
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Simulation failed for target '$Name'." -ForegroundColor Red
        exit $LASTEXITCODE
    }

    if ($cfg.Vcd -and (Test-Path -LiteralPath $cfg.Vcd)) {
        Write-Host "[VCD]   Generated $($cfg.Vcd)" -ForegroundColor Green
    }

    if ($Wave) {
        if (-not $cfg.Vcd) {
            Write-Host "[INFO]  Target '$Name' does not generate a VCD waveform." -ForegroundColor Yellow
        } elseif (-not (Test-Path -LiteralPath $cfg.Vcd)) {
            Write-Host "[WARN]  Expected waveform file '$($cfg.Vcd)' was not found." -ForegroundColor Yellow
        } else {
            $selectedViewerName = $null
            $selectedViewerPath = $null

            switch ($Viewer) {
                "surfer" {
                    if ($surfer) {
                        $selectedViewerName = "surfer"
                        $selectedViewerPath = $surfer
                    } else {
                        Write-Host "[WARN]  surfer not found in PATH or $($surferFallbackDirs -join ', '). Run install.bat or open '$($cfg.Vcd)' in VS Code (Surfer/VaporView/WaveTrace)." -ForegroundColor Yellow
                    }
                }
                "gtkwave" {
                    if ($gtkwave) {
                        $selectedViewerName = "gtkwave"
                        $selectedViewerPath = $gtkwave
                    } else {
                        Write-Host "[WARN]  gtkwave not found in PATH or fallback directories. Open '$($cfg.Vcd)' in VS Code (Surfer/VaporView/WaveTrace) instead." -ForegroundColor Yellow
                    }
                }
                default {
                    if ($surfer) {
                        $selectedViewerName = "surfer"
                        $selectedViewerPath = $surfer
                    } elseif ($gtkwave) {
                        $selectedViewerName = "gtkwave"
                        $selectedViewerPath = $gtkwave
                    } else {
                        Write-Host "[WARN]  Neither surfer nor gtkwave was found. Run install.bat or open '$($cfg.Vcd)' in VS Code (Surfer/VaporView/WaveTrace)." -ForegroundColor Yellow
                    }
                }
            }

            if ($selectedViewerPath) {
                Write-Host "[WAVE]  Launching $selectedViewerName $($cfg.Vcd)" -ForegroundColor Magenta
                Start-Process -FilePath $selectedViewerPath -ArgumentList $cfg.Vcd
            }
        }
    }
}

Push-Location $PSScriptRoot
try {
    if (-not (Test-Path -LiteralPath "build")) {
        New-Item -ItemType Directory -Path "build" | Out-Null
    }

    if ($Target -eq "all") {
        foreach ($name in @("hello", "counter", "alu", "gay_goy")) {
            Invoke-SimTarget -Name $name
        }
    } else {
        Invoke-SimTarget -Name $Target
    }

    Write-Host ""
    Write-Host "Done." -ForegroundColor Green
} finally {
    Pop-Location
}
