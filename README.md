# Open with Claude — Windows context menu

Adds **"Open with Claude"** and **"Open with Claude (dangerously skip permissions)"** to the Windows Explorer right-click menu, for folders and folder backgrounds. Clicking an entry opens Windows Terminal in that directory and launches [Claude Code](https://claude.com/claude-code).

![Context menu screenshot](screenshot.png)

## Install

Clone or download this repo, then run in PowerShell:

```powershell
.\install.ps1
```

Or install straight from GitHub without cloning:

```powershell
irm https://raw.githubusercontent.com/Heavenswind/open-with-claude/main/install.ps1 | iex
```

No admin rights needed — entries are written to `HKCU`, so they only affect your user account. On Windows 11 the entries appear under **"Show more options"** (or press `Shift+F10`).

### Options

```powershell
.\install.ps1 -NoSkipPermissions   # only install the normal "Open with Claude" entry
.\install.ps1 -Uninstall           # remove all entries
```

## What it does

- Finds `claude.exe` (via PATH, then common install locations).
- Creates registry keys under:
  - `HKCU:\Software\Classes\Directory\shell` — right-click **on** a folder
  - `HKCU:\Software\Classes\Directory\Background\shell` — right-click **inside** a folder
- Uses Windows Terminal (`wt.exe`) to launch Claude in the clicked directory, falling back to a plain console if Windows Terminal isn't installed.

## ⚠️ About "dangerously skip permissions"

The second entry launches Claude Code with `--dangerously-skip-permissions`, which lets it run commands and edit files **without asking for confirmation**. Only use it in directories/projects you trust. If you don't want it, install with `-NoSkipPermissions`.

## Requirements

- Windows 10/11
- [Claude Code](https://claude.com/claude-code) installed
- Windows Terminal (recommended, falls back to classic console)
