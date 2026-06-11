# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is **v2rayN大饼代理** — a GUI client for Windows/Linux/macOS that supports Xray, sing-box, and other proxy cores. It's built on .NET 10.0 with Avalonia UI (cross-platform desktop framework).

## Build Commands

Build for Windows (requires .NET 10.0 SDK on a Windows machine or Linux with cross-compilation):

```bash
cd v2rayN

# Release build for Windows x64 (self-contained)
dotnet publish v2rayN.Desktop/v2rayN.Desktop.csproj -c Release -r win-x64 --self-contained true -p:EnableWindowsTargeting=true -o ./publish/win-x64

# Also build the upgrade tool
dotnet publish AmazTool/AmazTool.csproj -c Release -r win-x64 --self-contained true -p:PublishTrimmed=true -p:EnableWindowsTargeting=true -o ./publish/win-x64
```

Quick build scripts (Windows-only):
- `build-and-package.bat` — Batch script to build + create NSIS installer
- `build-and-package.ps1` — PowerShell script to build + create NSIS installer

## Create Installer

After building, create a Windows installer using NSIS:

```bash
cd installer
makensis installer.nsi
```

Output: `installer/v2rayN大饼代理_Setup.exe`

## Key Source Code Changes (Branding)

This version is branded as "v2rayN大饼代理". Key customization points:

| File | What changed |
|------|-------------|
| `ServiceLib/Global.cs` | `AppName = "v2rayN大饼代理"` |
| `v2rayN.Desktop/Views/MainWindow.axaml` | `Title="v2rayN大饼代理"` |
| `v2rayN.Desktop/Program.cs` | Mutex name |
| `v2rayN.Desktop/App.axaml` | Application name |
| `ServiceLib/Handler/ConfigHandler.cs` | Defaults to zh-Hans language |

## Solution Architecture

```
v2rayN/
├── ServiceLib/           # Core library (models, services, view models)
│   ├── Common/           # Utilities (Utils, HttpClient, etc.)
│   ├── Handler/          # Config handling, system proxy
│   ├── Manager/          # AppManager, CoreManager, etc.
│   ├── Models/           # Config, DTOs, enums
│   ├── Resx/             # UI resource strings (ResUI.*.resx)
│   ├── Services/         # Core config generation, update, download
│   └── ViewModels/       # MVVM view models
├── v2rayN.Desktop/       # Avalonia UI desktop app (entry point)
│   ├── Views/            # AXAML windows and controls
│   └── Common/           # Desktop-specific utilities
├── v2rayN/               # Legacy WPF project (shared code)
├── GlobalHotKeys/        # Global hotkey library (submodule)
├── AmazTool/             # Auto-upgrade helper tool
└── Directory.Build.props # Shared build config (version: 7.22.6)
```

## Localization

- UI strings are stored in `ServiceLib/Resx/ResUI.*.resx`
- Default language is **zh-Hans (Simplified Chinese)**
- Other supported: zh-Hant, en, fa, fr, ru, hu
- Language is set via `config.UiItem.CurrentLanguage` in the GUI config file

## Core Dependencies

The proxy cores (Xray, sing-box, etc.) are **not** included in the build. Users must download them separately or they can be downloaded through the app's built-in update mechanism. For a fully self-contained installer, bundle core binaries from [v2rayN-core-bin](https://github.com/2dust/v2rayN-core-bin).
