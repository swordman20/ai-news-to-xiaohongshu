@echo off
chcp 65001 >nul
echo 🚀 AI News to Xiaohongshu - Windows 安装脚本
echo =====================================

:: 检查 uv
where uv >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ uv 未安装，正在安装...
    powershell -Command "& {Invoke-WebRequest -Uri 'https://astral.sh/uv/install.ps1' -UseBasicParsing | Invoke-Expression}"
    set "PATH=%USERPROFILE%\.local\bin;%PATH%"
) else (
    echo ✅ uv 已安装
)

:: 检查 mcporter
where mcporter >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ mcporter 未安装，请运行: npm install -g mcporter
    exit /b 1
) else (
    echo ✅ mcporter 已安装
)

:: 安装 skills
echo.
echo 📦 安装 news-extractor skill...
npx skills add nanmicoder/newscrawler@news-extractor -g -y

echo.
echo 📦 安装 xiaohongshu skill...
npx skills add autoclaw-cc/xiaohongshu-mcp-skills@xiaohongshu -g -y

:: 部署 MCP 服务
echo.
echo 🔧 部署小红书 MCP 服务...
set "MCP_DIR=%USERPROFILE%\.xiaohongshu-mcp"
if not exist "%MCP_DIR%" mkdir "%MCP_DIR%"
if not exist "%MCP_DIR%\data" mkdir "%MCP_DIR%\data"
if not exist "%MCP_DIR%\images" mkdir "%MCP_DIR%\images"

set "BINARY_NAME=xiaohongshu-mcp-windows-amd64.exe"
set "DOWNLOAD_NAME=xiaohongshu-mcp-windows-amd64.zip"
set "BINARY_PATH=%MCP_DIR%\%BINARY_NAME%"

if not exist "%BINARY_PATH%" (
    echo 下载小红书 MCP 二进制文件...
    
    :: 尝试多个镜像
    curl -L --max-time 120 "https://ghfast.top/https://github.com/xpzouying/xiaohongshu-mcp/releases/download/v2026.03.08.1419-38be3ba/%DOWNLOAD_NAME%" -o "%TEMP%\%DOWNLOAD_NAME%" 2>nul
    
    if not exist "%TEMP%\%DOWNLOAD_NAME%" (
        echo ❌ 下载失败，请手动下载并放置到: %BINARY_PATH%
        echo 下载地址: https://github.com/xpzouying/xiaohongshu-mcp/releases
        exit /b 1
    )
    
    echo 解压文件...
    powershell -Command "& {Expand-Archive -Path '%TEMP%\%DOWNLOAD_NAME%' -DestinationPath '%TEMP%' -Force}"
    
    :: 复制二进制
    copy /Y "%TEMP%\xiaohongshu-mcp-windows-amd64.exe" "%BINARY_PATH%" >nul
    echo ✅ 二进制文件已安装
) else (
    echo ✅ 二进制文件已存在
)

:: 停止旧服务
taskkill /F /IM "%BINARY_NAME%" >nul 2>nul

:: 启动新服务
echo.
echo 🚀 启动 MCP 服务...
cd /d "%MCP_DIR%"
start /B "" "%BINARY_PATH%" -port :18060 > mcp.log 2>&1

timeout /t 3 /nobreak >nul

:: 检查服务
curl -s http://localhost:18060/mcp >nul 2>nul
if %errorlevel% equ 0 (
    echo ✅ MCP 服务已启动 (端口: 18060)
) else (
    echo ⚠️ 服务可能未启动，检查日志: %MCP_DIR%\mcp.log
)

:: 配置 MCP
echo.
echo 🔗 配置 MCP 连接...
mcporter config add xiaohongshu http://localhost:18060/mcp 2>nul

:: 验证
echo.
echo ✅ 验证安装...
mcporter list 2>nul | findstr xiaohongshu >nul && (
    echo ✅ MCP 配置成功
) || (
    echo ⚠️ MCP 配置可能需要手动检查
)

echo.
echo =====================================
echo 🎉 安装完成！
echo.
echo 📁 MCP 目录: %MCP_DIR%
echo.
echo 下一步：
echo 1. 登录小红书:
echo    mcporter call xiaohongshu.get_login_qrcode
echo    # 扫码后运行: mcporter call xiaohongshu.check_login_status
echo.
echo 2. 测试发布:
echo    uv run scripts\publish_ai_news.py --url "新闻链接"
echo.
echo 3. 查看日志:
echo    type %MCP_DIR%\mcp.log
echo =====================================
pause
