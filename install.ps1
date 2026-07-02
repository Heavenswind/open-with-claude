<#
.SYNOPSIS
    Adds "Open with Claude" entries to the Windows Explorer context menu.

.DESCRIPTION
    Installs two right-click context menu entries for folders and folder
    backgrounds:

      - Open with Claude
      - Open with Claude (dangerously skip permissions)

    Both open Windows Terminal (or a plain console as fallback) in the
    clicked directory and launch Claude Code. Entries are written to HKCU,
    so no administrator rights are required and they only affect the
    current user.

.PARAMETER Uninstall
    Removes the context menu entries instead of installing them.

.PARAMETER NoSkipPermissions
    Skip installing the "dangerously skip permissions" variant.

.EXAMPLE
    .\install.ps1
    .\install.ps1 -Uninstall
    .\install.ps1 -NoSkipPermissions
#>
param(
    [switch]$Uninstall,
    [switch]$NoSkipPermissions
)

$ErrorActionPreference = 'Stop'

$registryBases = @(
    'HKCU:\Software\Classes\Directory\shell',            # right-click on a folder
    'HKCU:\Software\Classes\Directory\Background\shell'  # right-click inside a folder
)

$entries = @(
    @{ Key = 'OpenWithClaude';          Label = 'Open with Claude';                                Args = '' }
)
if (-not $NoSkipPermissions) {
    $entries += @{ Key = 'OpenWithClaudeSkipPerms'; Label = 'Open with Claude (dangerously skip permissions)'; Args = ' --dangerously-skip-permissions' }
}

if ($Uninstall) {
    foreach ($base in $registryBases) {
        foreach ($name in 'OpenWithClaude', 'OpenWithClaudeSkipPerms') {
            $key = Join-Path $base $name
            if (Test-Path $key) {
                Remove-Item -Path $key -Recurse -Force
                Write-Host "Removed $key"
            }
        }
    }
    Write-Host 'Uninstalled. The context menu entries are gone.' -ForegroundColor Green
    return
}

# --- Locate claude.exe ---------------------------------------------------
$claude = $null
$cmd = Get-Command claude.exe -ErrorAction SilentlyContinue
if ($cmd) { $claude = $cmd.Source }
if (-not $claude) {
    $candidates = @(
        "$env:USERPROFILE\.local\bin\claude.exe",
        "$env:LOCALAPPDATA\Programs\claude\claude.exe"
    )
    $claude = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $claude) {
    Write-Error "Could not find claude.exe. Install Claude Code first (https://claude.com/claude-code) or add it to your PATH."
    return
}
Write-Host "Found Claude Code: $claude"

# --- Build the launch command --------------------------------------------
# Prefer Windows Terminal; fall back to a plain console if wt.exe is absent.
$hasWt = [bool](Get-Command wt.exe -ErrorAction SilentlyContinue)

foreach ($base in $registryBases) {
    foreach ($entry in $entries) {
        $key = Join-Path $base $entry.Key

        if ($hasWt) {
            $command = "wt.exe -d `"%V`" `"$claude`"$($entry.Args)"
        } else {
            $command = "cmd.exe /s /k pushd `"%V`" && `"$claude`"$($entry.Args)"
        }

        New-Item -Path "$key\command" -Force | Out-Null
        Set-ItemProperty -Path $key -Name '(default)' -Value $entry.Label
        Set-ItemProperty -Path $key -Name 'Icon' -Value "$claude,0"
        Set-ItemProperty -Path "$key\command" -Name '(default)' -Value $command
        Write-Host "Installed: $($entry.Label)  ->  $key"
    }
}

Write-Host ''
Write-Host 'Done! Right-click a folder (or the empty space inside one) to see the new entries.' -ForegroundColor Green
Write-Host 'On Windows 11 they appear under "Show more options" (Shift+F10).'
if (-not $hasWt) {
    Write-Host 'Note: Windows Terminal (wt.exe) was not found, so a plain console fallback was used.' -ForegroundColor Yellow
}
