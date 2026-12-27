# ============================================================
#  build.ps1 — сборка Windows-билда проекта Godot
#  Запуск: двойной клик по build.bat в этой же папке,
#  или в PowerShell:  .\build.ps1
# ============================================================

# ---------- Настройки ----------
$GodotExe = "c:\prog\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe"
$Preset   = "Windows Desktop"
# --------------------------------

$ErrorActionPreference = "Continue"

# Идём в папку, где лежит сам скрипт (она же корень проекта)
Set-Location -Path $PSScriptRoot

$projectFile = Join-Path $PSScriptRoot "project.godot"
if (-not (Test-Path $projectFile)) {
    Write-Host ""
    Write-Host "ОШИБКА: рядом со скриптом не найден project.godot." -ForegroundColor Red
    Write-Host "Положите build.ps1 в корень проекта и запустите снова." -ForegroundColor Red
    Read-Host "Нажмите Enter, чтобы закрыть окно"
    exit 1
}

# Читаем имя проекта и версию из project.godot
$content = Get-Content $projectFile -Raw -Encoding UTF8
$name    = [regex]::Match($content, 'config/name="([^"]*)"').Groups[1].Value
$version = [regex]::Match($content, 'config/version="([^"]*)"').Groups[1].Value
if ([string]::IsNullOrEmpty($name))    { $name = "game" }
if ([string]::IsNullOrEmpty($version)) { $version = "1.0.0" }

$exeName = "{0}_{1}.exe" -f $name, $version
$outDir  = Join-Path $PSScriptRoot "build\windows"
$outPath = Join-Path $outDir $exeName

if (-not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}

if (-not (Test-Path $GodotExe)) {
    Write-Host ""
    Write-Host "ОШИБКА: не найден Godot по пути:" -ForegroundColor Red
    Write-Host "  $GodotExe" -ForegroundColor Red
    Write-Host "Проверьте переменную `$GodotExe в начале скрипта." -ForegroundColor Red
    Read-Host "Нажмите Enter, чтобы закрыть окно"
    exit 1
}

Write-Host ""
Write-Host "Проект : $name"  -ForegroundColor Cyan
Write-Host "Версия : $version" -ForegroundColor Cyan
Write-Host "Куда   : $outPath" -ForegroundColor Cyan
Write-Host ""

# ---------- 1. Импорт ресурсов ----------
& $GodotExe --path $PSScriptRoot --headless --import
if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "Импорт завершился с ошибкой (код $LASTEXITCODE)." -ForegroundColor Red
    Read-Host "Нажмите Enter, чтобы закрыть окно"
    exit 1
}

# ---------- 2. Сборка билда ----------
& $GodotExe --path $PSScriptRoot --headless --export-release $Preset $outPath
if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "Экспорт завершился с ошибкой (код $LASTEXITCODE)." -ForegroundColor Red
    Read-Host "Нажмите Enter, чтобы закрыть окно"
    exit 1
}

# ---------- 3. Итог ----------
Write-Host ""
if (Test-Path $outPath) {
    Write-Host "ГОТОВО! Билд собран:" -ForegroundColor Green
    Write-Host "  $outPath" -ForegroundColor Green
} else {
    Write-Host "Файл билда не создан — смотрите ошибки выше." -ForegroundColor Red
    Write-Host "Частая причина: не установлены export templates (Editor -> Manage Export Templates)." -ForegroundColor Red
}
Write-Host ""
Read-Host "Нажмите Enter, чтобы закрыть окно"
