<#
.SYNOPSIS
    Installs the ptpython REPL calculator config on Windows.

.DESCRIPTION
    - Copies config\config.py and config\startup.py into the ptpython config
      folder (%LOCALAPPDATA%\prompt_toolkit\ptpython). Any existing file that
      differs is backed up first as <name>.bak-<timestamp>.
    - Creates a "ptpython.lnk" shortcut in the Startup folder that runs
      windows\ptpython.ahk from this repo, so the Ctrl+Alt+Shift+F6 hotkey is
      available after login.
    - Optionally sets the PTPYTHON_ENV user environment variable, which
      windows\launch_ptpython.bat uses instead of its default conda env.

    Supports -WhatIf to preview every change.

.PARAMETER EnvPath
    Conda environment folder that has ptpython installed. Only needed when it
    is not %LOCALAPPDATA%\miniconda3\envs\jupyter.

.PARAMETER ConfigDir
    Destination for config.py and startup.py.

.PARAMETER NoStartupShortcut
    Skip creating the Startup-folder shortcut.

.PARAMETER StartNow
    Launch the AutoHotkey script once setup finishes.

.EXAMPLE
    .\setup.ps1 -WhatIf

.EXAMPLE
    .\setup.ps1 -EnvPath "$env:USERPROFILE\miniconda3\envs\calc" -StartNow
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$EnvPath,
    [string]$ConfigDir = (Join-Path $env:LOCALAPPDATA 'prompt_toolkit\ptpython'),
    [switch]$NoStartupShortcut,
    [switch]$StartNow
)

$ErrorActionPreference = 'Stop'
$repo = $PSScriptRoot
$ahkScript = Join-Path $repo 'windows\ptpython.ahk'
$defaultEnv = Join-Path $env:LOCALAPPDATA 'miniconda3\envs\jupyter'

# --- Conda environment ---------------------------------------------------------

$envToCheck = if ($EnvPath) { $EnvPath } else { $defaultEnv }
if (-not (Test-Path (Join-Path $envToCheck 'python.exe'))) {
    Write-Warning "No python.exe in '$envToCheck'. Pass -EnvPath with the conda env that has ptpython installed."
}

if ($EnvPath) {
    $resolved = Resolve-Path $EnvPath -ErrorAction SilentlyContinue
    if ($resolved) { $EnvPath = $resolved.Path }
    if ($PSCmdlet.ShouldProcess('User environment', "Set PTPYTHON_ENV=$EnvPath")) {
        [Environment]::SetEnvironmentVariable('PTPYTHON_ENV', $EnvPath, 'User')
        $env:PTPYTHON_ENV = $EnvPath
        Write-Host "Set PTPYTHON_ENV=$EnvPath"
    }
}

# --- ptpython config files -----------------------------------------------------

if (-not (Test-Path $ConfigDir)) {
    if ($PSCmdlet.ShouldProcess($ConfigDir, 'Create directory')) {
        New-Item -ItemType Directory -Path $ConfigDir -Force | Out-Null
    }
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
foreach ($name in 'config.py', 'startup.py') {
    $src = Join-Path $repo "config\$name"
    $dst = Join-Path $ConfigDir $name

    if (Test-Path $dst) {
        if ((Get-FileHash $src).Hash -eq (Get-FileHash $dst).Hash) {
            Write-Host "$name is already up to date."
            continue
        }
        $backup = "$dst.bak-$stamp"
        if ($PSCmdlet.ShouldProcess($dst, "Back up to $backup")) {
            Copy-Item $dst $backup
            Write-Host "Backed up existing $name to $backup"
        }
    }

    if ($PSCmdlet.ShouldProcess($dst, "Copy $src")) {
        Copy-Item $src $dst -Force
        Write-Host "Installed $name to $ConfigDir"
    }
}

# --- AutoHotkey and Startup shortcut -------------------------------------------

$ahkInstalled = (Get-Command AutoHotkey64.exe, AutoHotkey.exe -ErrorAction SilentlyContinue) -or
    (Test-Path (Join-Path $env:ProgramFiles 'AutoHotkey\v2')) -or
    (Test-Path (Join-Path $env:LOCALAPPDATA 'Programs\AutoHotkey\v2'))
if (-not $ahkInstalled) {
    Write-Warning 'AutoHotkey v2 was not found. Install it (winget install AutoHotkey.AutoHotkey) for the hotkey to work.'
}

if (-not $NoStartupShortcut) {
    $startupDir = [Environment]::GetFolderPath('Startup')
    $lnkPath = Join-Path $startupDir 'ptpython.lnk'

    if ($PSCmdlet.ShouldProcess($lnkPath, "Create shortcut to $ahkScript")) {
        $shell = New-Object -ComObject WScript.Shell
        $lnk = $shell.CreateShortcut($lnkPath)
        $lnk.TargetPath = $ahkScript
        $lnk.WorkingDirectory = Split-Path $ahkScript
        $lnk.Description = 'ptpython REPL calculator hotkey (Ctrl+Alt+Shift+F6)'
        $lnk.Save()
        Write-Host "Created startup shortcut $lnkPath"
    }

    # Flag other shortcuts that also start a ptpython .ahk (for example from an old copy of this repo).
    $shell = New-Object -ComObject WScript.Shell
    Get-ChildItem $startupDir -Filter *.lnk | Where-Object { $_.FullName -ne $lnkPath } | ForEach-Object {
        $target = $shell.CreateShortcut($_.FullName).TargetPath
        if ($target -like '*ptpython*.ahk' -and $target -ne $ahkScript) {
            Write-Warning "Startup shortcut '$($_.Name)' still runs '$target'. Delete it to avoid two hotkey scripts."
        }
    }
}

if ($StartNow -and $PSCmdlet.ShouldProcess($ahkScript, 'Start')) {
    Start-Process $ahkScript
}

Write-Host 'Done. Press Ctrl+Alt+Shift+F6 to open or hide the calculator.'
