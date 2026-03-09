@echo off
chcp 65001 >nul
echo ========================================
echo  小红书 Windows 登录助手
echo ========================================
echo.

REM 检查 Python
where python >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ 未找到 Python，请先安装 Python 3.8+
    pause
    exit /b 1
)

REM 检查 mcporter
where mcporter >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ 未找到 mcporter，请先运行: npm install -g mcporter
    pause
    exit /b 1
)

echo ✅ 环境检查通过
echo.

REM 运行登录脚本
python "%~dp0login_windows.py"

pause
