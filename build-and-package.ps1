<#
.SYNOPSIS
    v2rayN大饼代理 - 构建并打包 Windows 安装程序
.DESCRIPTION
    此脚本在 Windows 上构建 v2rayN大饼代理 并创建 NSIS 安装程序。
    要求：
    - .NET 10.0 SDK
    - NSIS (可选，用于创建安装程序)
#>

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectDir = Join-Path $ScriptDir "v2rayN"
$OutputDir = Join-Path $ScriptDir "publish" "win-x64"
$InstallerDir = Join-Path $ScriptDir "installer"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  v2rayN大饼代理 - 构建并打包安装程序" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: 检查 .NET SDK
$dotnetVersion = dotnet --version 2>$null
if (-not $dotnetVersion) {
    Write-Host "[错误] 未检测到 .NET SDK。请安装 .NET 10.0 SDK:" -ForegroundColor Red
    Write-Host "   https://dotnet.microsoft.com/download/dotnet/10.0" -ForegroundColor Red
    exit 1
}
Write-Host "[信息] .NET SDK 版本: $dotnetVersion" -ForegroundColor Green

# Step 2: 检查 NSIS
$nsisAvailable = $null
try {
    $nsisAvailable = Get-Command "makensis" -ErrorAction SilentlyContinue
}
catch {}
if (-not $nsisAvailable) {
    Write-Host "[警告] 未检测到 NSIS (makensis.exe)，跳过安装程序创建" -ForegroundColor Yellow
    Write-Host "       请安装 NSIS: https://nsis.sourceforge.io/Download" -ForegroundColor Yellow
}

# Step 3: 还原 NuGet 包
Write-Host ""
Write-Host "[1/3] 还原 NuGet 包..." -ForegroundColor Yellow
Set-Location $ProjectDir
dotnet restore "v2rayN.Desktop\v2rayN.Desktop.csproj" -r win-x64
if ($LASTEXITCODE -ne 0) {
    Write-Host "[错误] NuGet 还原失败" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] NuGet 还原完成" -ForegroundColor Green

# Step 4: 构建发布版本
Write-Host ""
Write-Host "[2/3] 构建发布版本 (win-x64, 自包含)..." -ForegroundColor Yellow

# 清理输出目录
if (Test-Path $OutputDir) {
    Remove-Item -Path $OutputDir -Recurse -Force
}

dotnet publish "v2rayN.Desktop\v2rayN.Desktop.csproj" `
    -c Release `
    -r win-x64 `
    --self-contained true `
    -p:EnableWindowsTargeting=true `
    -o $OutputDir

if ($LASTEXITCODE -ne 0) {
    Write-Host "[错误] 构建失败" -ForegroundColor Red
    exit 1
}

# 构建 AmazTool
Write-Host "[信息] 构建 AmazTool..." -ForegroundColor Yellow
dotnet publish "AmazTool\AmazTool.csproj" `
    -c Release `
    -r win-x64 `
    --self-contained true `
    -p:EnableWindowsTargeting=true `
    -p:PublishTrimmed=true `
    -o $OutputDir

# 清理调试文件
Write-Host "[3/3] 清理符号文件..." -ForegroundColor Yellow
Get-ChildItem $OutputDir -Filter "*.pdb" | Remove-Item -Force
Get-ChildItem $OutputDir -Filter "*.xml" | Where-Object { $_.Name -ne "v2rayN.xml" } | Remove-Item -Force

Write-Host ""
Write-Host "============================================" -ForegroundColor Green
Write-Host "   构建完成！" -ForegroundColor Green
Write-Host "   输出目录: $OutputDir" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Green
Write-Host ""

# Step 5: 创建安装程序
$installerScript = Join-Path $InstallerDir "installer.nsi"
if ($nsisAvailable -and (Test-Path $installerScript)) {
    Write-Host "[信息] 创建 NSIS 安装程序..." -ForegroundColor Yellow
    Set-Location $InstallerDir
    & makensis "installer.nsi"
    if ($LASTEXITCODE -eq 0) {
        $installerFile = Join-Path $InstallerDir "v2rayN大饼代理_Setup.exe"
        Write-Host ""
        Write-Host "============================================" -ForegroundColor Green
        Write-Host "   安装程序创建完成！" -ForegroundColor Green
        Write-Host "   文件位置: $installerFile" -ForegroundColor Green
        Write-Host "============================================" -ForegroundColor Green
    } else {
        Write-Host "[错误] 安装程序创建失败" -ForegroundColor Red
    }
} else {
    Write-Host "[提示] 运行以下命令手动创建安装程序:" -ForegroundColor Cyan
    Write-Host "   cd $InstallerDir && makensis installer.nsi" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "按任意键退出..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
