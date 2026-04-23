chcp 65001
@echo off
setlocal enabledelayedexpansion

:: 检查是否是第一次运行
if not defined FIRST_RUN (
    set FIRST_RUN=true
    start cmd /k "%~f0"
    exit /b
)

set STAGE_FILE=stage.txt
if not exist %STAGE_FILE% echo 初始化 > %STAGE_FILE%

for /f "usebackq delims=" %%i in ("%STAGE_FILE%") do set STAGE=%%i
set STAGE=%STAGE: =%

:: 寻找环境目录
set PYTHON_DIR=
for /d %%i in (OCR-portable-python-*) do (
    if not "%%i"=="%%i:-venv=" (
        set VENV_DIR=%%i
    ) else (
        set PYTHON_DIR=%%i
    )
)

if "%STAGE%"=="初始化" goto :INSTALL_ENV
if "%STAGE%"=="安装环境" goto :INSTALL_FFMPEG
if "%STAGE%"=="安装FFMPEG" goto :INSTALL_DEPENDENCIES
if "%STAGE%"=="安装依赖" goto :RUN
if "%STAGE%"=="运行" goto :RUN

:INSTALL_ENV
echo [1/4] 正在安装便携式 Python 环境...
echo 安装环境 > %STAGE_FILE%
if "%PYTHON_DIR%"=="" (
    powershell -command "$env:ONE_CLICK_RUN_PORTABLE_PYTHON_SELECTEDMATCH = 'python-3.10.11-amd64.zip'; irm 'https://raw.githubusercontent.com/one-click-run/portable-python/main/init.ps1' | iex"
    if %ERRORLEVEL% neq 0 (echo 致命错误：Python 安装失败 && pause && exit)
    :: 重新获取目录
    for /d %%i in (OCR-portable-python-*) do (
        if not "%%i"=="%%i:-venv=" (
            set VENV_DIR=%%i
        ) else (
            set PYTHON_DIR=%%i
        )
    )
) else (
    echo 环境文件夹 %PYTHON_DIR% 已经存在，跳过下载
)

:INSTALL_FFMPEG
echo [2/4] 正在检查/安装 FFmpeg...
echo 安装FFMPEG > %STAGE_FILE%
ffmpeg -version >nul 2>&1
if %ERRORLEVEL% neq 0 (
    if not exist "ffmpeg\ffmpeg.exe" (
        echo 未检测到 FFmpeg，正在下载便携版...
        if not exist "ffmpeg" mkdir "ffmpeg"
        powershell -command "Invoke-WebRequest -Uri 'https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip' -OutFile 'ffmpeg.zip'"
        powershell -command "Expand-Archive -Path 'ffmpeg.zip' -DestinationPath 'ffmpeg_temp' -Force"
        xcopy "ffmpeg_temp\ffmpeg-master-latest-win64-gpl\bin\*" "ffmpeg\" /E /Y
        rd /s /q "ffmpeg_temp"
        del "ffmpeg.zip"
        echo FFmpeg 下载完成。
    ) else (
        echo 本地已存在 FFmpeg。
    )
) else (
    echo 系统已安装 FFmpeg。
)
set "PATH=%CD%\ffmpeg;%PATH%"

:INSTALL_DEPENDENCIES
echo [3/4] 正在安装依赖库...
echo 安装依赖 > %STAGE_FILE%

if not exist "!VENV_DIR!\Scripts\activate.bat" (
    echo 致命错误：找不到虚拟环境激活脚本 !VENV_DIR!\Scripts\activate.bat
    pause
    exit
)

call "!VENV_DIR!\Scripts\activate.bat"

echo 正在安装 PyTorch (CUDA 12.1)...
python -m pip install torch==2.5.1+cu121 torchvision==0.20.1+cu121 torchaudio==2.5.1+cu121 --index-url https://download.pytorch.org/whl/cu121
if %ERRORLEVEL% neq 0 (
    echo 警告：GPU 版本安装失败，尝试普通版本...
    python -m pip install torch torchvision torchaudio
)

echo 正在安装其他依赖...
python -m pip install -r requirements.txt -i https://mirrors.aliyun.com/pypi/simple/
if %ERRORLEVEL% neq 0 (echo 致命错误：依赖安装失败 && pause && exit)

:RUN
echo [4/4] 正在启动 Whisper 语音转文字工具...
echo 运行 > %STAGE_FILE%
set "PATH=%CD%\ffmpeg;%PATH%"
call "!VENV_DIR!\Scripts\activate.bat"
python app.py
pause

