@echo off
chcp 65001 >nul
title v2rayN大饼代理 构建打包工具
echo ============================================
echo   v2rayN大饼代理 - 构建并打包安装程序
echo ============================================
echo.

:: Check for .NET SDK
dotnet --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [错误] 未检测到 .NET SDK。请安装 .NET 10.0 SDK:
    echo    https://dotnet.microsoft.com/download/dotnet/10.0
    pause
    exit /b 1
)

:: Check for NSIS
makensis /VERSION >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [警告] 未检测到 NSIS (makensis.exe)
    echo 安装程序将不会被创建，仅生成可执行文件。
    echo 请安装 NSIS: https://nsis.sourceforge.io/Download
    echo.
    set SKIP_INSTALLER=1
)

set PROJECT_DIR=%~dp0v2rayN
set OUTPUT_DIR=%~dp0publish\win-x64
set INSTALLER_DIR=%~dp0installer

echo [1/3] 还原 NuGet 包...
cd /d "%PROJECT_DIR%"
dotnet restore v2rayN.Desktop\v2rayN.Desktop.csproj -r win-x64
if %ERRORLEVEL% NEQ 0 (
    echo [错误] NuGet 还原失败
    pause
    exit /b 1
)

echo.
echo [2/3] 构建发布版本 (win-x64, 自包含)...
dotnet publish v2rayN.Desktop\v2rayN.Desktop.csproj ^
    -c Release ^
    -r win-x64 ^
    --self-contained true ^
    -p:EnableWindowsTargeting=true ^
    -o "%OUTPUT_DIR%"
if %ERRORLEVEL% NEQ 0 (
    echo [错误] 构建失败
    pause
    exit /b 1
)

:: Also build AmazTool
dotnet publish AmazTool\AmazTool.csproj ^
    -c Release ^
    -r win-x64 ^
    --self-contained true ^
    -p:EnableWindowsTargeting=true ^
    -p:PublishTrimmed=true ^
    -o "%OUTPUT_DIR%"
if %ERRORLEVEL% NEQ 0 (
    echo [警告] AmazTool 构建失败，继续...
)

echo.
echo [3/3] 清理符号文件和调试文件...
del /q "%OUTPUT_DIR%\*.pdb" 2>nul
del /q "%OUTPUT_DIR%\*.xml" 2>nul

echo.
echo ============================================
echo   构建完成！
echo   输出目录: %OUTPUT_DIR%
echo ============================================
echo.

:: 如果存在安装脚本，创建安装包
if "%SKIP_INSTALLER%"=="" (
    if exist "%INSTALLER_DIR%\installer.nsi" (
        echo 创建 NSIS 安装程序...
        cd /d "%INSTALLER_DIR%"
        makensis installer.nsi
        if %ERRORLEVEL% EQU 0 (
            echo.
            echo ============================================
            echo   安装程序创建完成！
            echo   文件位置: %INSTALLER_DIR%\v2rayN大饼代理_Setup.exe
            echo ============================================
        ) else (
            echo [错误] 安装程序创建失败
        )
    )
)

echo.
pause
