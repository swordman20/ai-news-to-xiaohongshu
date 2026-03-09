#!/bin/bash
set -e

echo "🚀 AI News to Xiaohongshu - 安装脚本"
echo "====================================="

# 检测操作系统和架构
detect_platform() {
    OS=$(uname -s | tr '[:upper:]' '[:lower:]')
    ARCH=$(uname -m)
    
    case "$OS" in
        linux)
            PLATFORM="linux"
            ;;
        darwin)
            PLATFORM="darwin"
            ;;
        mingw*|msys*|cygwin*)
            PLATFORM="windows"
            ;;
        *)
            echo "❌ 不支持的操作系统: $OS"
            exit 1
            ;;
    esac
    
    case "$ARCH" in
        x86_64|amd64)
            ARCH="amd64"
            ;;
        arm64|aarch64)
            ARCH="arm64"
            ;;
        *)
            echo "❌ 不支持的架构: $ARCH"
            exit 1
            ;;
    esac
    
    echo "$PLATFORM-$ARCH"
}

PLATFORM=$(detect_platform)
echo "📱 检测到平台: $PLATFORM"

# 检查依赖
check_dependency() {
    if ! command -v $1 &> /dev/null; then
        echo "❌ $1 未安装"
        return 1
    else
        echo "✅ $1 已安装"
        return 0
    fi
}

echo ""
echo "📋 检查依赖..."
check_dependency "uv" || { 
    echo "正在安装 uv..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.local/bin:$PATH"
}
check_dependency "mcporter" || { 
    echo "请安装 mcporter: npm install -g mcporter"
    exit 1
}

# 安装 news-extractor skill
echo ""
echo "📦 安装 news-extractor skill..."
npx skills add nanmicoder/newscrawler@news-extractor -g -y || echo "⚠️ 可能已安装"

# 安装 xiaohongshu skill
echo ""
echo "📦 安装 xiaohongshu skill..."
npx skills add autoclaw-cc/xiaohongshu-mcp-skills@xiaohongshu -g -y || echo "⚠️ 可能已安装"

# 部署小红书 MCP 服务
echo ""
echo "🔧 部署小红书 MCP 服务..."
MCP_DIR="$HOME/.xiaohongshu-mcp"
mkdir -p "$MCP_DIR/data" "$MCP_DIR/images"

# 根据平台设置二进制文件名
if [[ "$PLATFORM" == "windows-amd64" ]]; then
    BINARY_NAME="xiaohongshu-mcp-windows-amd64.exe"
    DOWNLOAD_NAME="xiaohongshu-mcp-windows-amd64.zip"
else
    BINARY_NAME="xiaohongshu-mcp-${PLATFORM}"
    DOWNLOAD_NAME="xiaohongshu-mcp-${PLATFORM}.tar.gz"
fi

BINARY_PATH="$MCP_DIR/$BINARY_NAME"

# 下载 MCP 二进制
if [ ! -f "$BINARY_PATH" ]; then
    echo "下载小红书 MCP 二进制文件: $DOWNLOAD_NAME"
    
    # GitHub 代理（国内加速）
    PROXY_URLS=(
        "https://ghfast.top/"
        "https://ghproxy.com/"
        "https://mirror.ghproxy.com/"
        ""
    )
    
    DOWNLOADED=false
    for PROXY in "${PROXY_URLS[@]}"; do
        URL="${PROXY}https://github.com/xpzouying/xiaohongshu-mcp/releases/download/v2026.03.08.1419-38be3ba/${DOWNLOAD_NAME}"
        echo "尝试下载: $URL"
        
        if curl -L --connect-timeout 10 --max-time 120 "$URL" -o "/tmp/${DOWNLOAD_NAME}" 2>/dev/null; then
            if [ -s "/tmp/${DOWNLOAD_NAME}" ]; then
                DOWNLOADED=true
                break
            fi
        fi
    done
    
    if [ "$DOWNLOADED" = false ]; then
        echo "❌ 下载失败，请手动下载并放置到: $BINARY_PATH"
        echo "下载地址: https://github.com/xpzouying/xiaohongshu-mcp/releases"
        exit 1
    fi
    
    # 解压
    echo "解压文件..."
    cd /tmp
    if [[ "$PLATFORM" == "windows-amd64" ]]; then
        unzip -o "$DOWNLOAD_NAME" 2>/dev/null || { echo "❌ 解压失败"; exit 1; }
    else
        tar -xzf "$DOWNLOAD_NAME" 2>/dev/null || { echo "❌ 解压失败"; exit 1; }
    fi
    
    # 查找并复制二进制
    if [ -f "/tmp/xiaohongshu-mcp-${PLATFORM}" ]; then
        cp "/tmp/xiaohongshu-mcp-${PLATFORM}" "$BINARY_PATH"
    elif [ -f "/tmp/xiaohongshu-mcp" ]; then
        cp "/tmp/xiaohongshu-mcp" "$BINARY_PATH"
    else
        echo "❌ 未找到二进制文件"
        ls -la /tmp/xiaohongshu-mcp* 2>/dev/null || true
        exit 1
    fi
    
    chmod +x "$BINARY_PATH"
    echo "✅ 二进制文件已安装: $BINARY_PATH"
else
    echo "✅ 二进制文件已存在: $BINARY_PATH"
fi

# 启动服务
echo ""
echo "🚀 启动 MCP 服务..."

# 停止旧服务
if [[ "$PLATFORM" == "windows-amd64" ]]; then
    taskkill //F //IM "xiaohongshu-mcp-windows-amd64.exe" 2>/dev/null || true
else
    pkill -f "xiaohongshu-mcp-${PLATFORM}" 2>/dev/null || true
fi

sleep 2

# 启动新服务
cd "$MCP_DIR"
if [[ "$PLATFORM" == "windows-amd64" ]]; then
    # Windows 使用 start 命令后台运行
    start //B "$BINARY_PATH" -port :18060 > mcp.log 2>&1
else
    nohup "$BINARY_PATH" -port :18060 > mcp.log 2>&1 &
fi

sleep 3

# 检查服务是否启动
if curl -s http://localhost:18060/mcp > /dev/null 2>&1; then
    echo "✅ MCP 服务已启动 (端口: 18060)"
else
    echo "⚠️ 服务可能未启动，检查日志: $MCP_DIR/mcp.log"
fi

# 配置 MCP 连接
echo ""
echo "🔗 配置 MCP 连接..."
mcporter config add xiaohongshu http://localhost:18060/mcp 2>/dev/null || true

# 验证
echo ""
echo "✅ 验证安装..."
if mcporter list 2>/dev/null | grep -q xiaohongshu; then
    echo "✅ MCP 配置成功"
else
    echo "⚠️ MCP 配置可能需要手动检查"
    echo "   运行: mcporter config add xiaohongshu http://localhost:18060/mcp"
fi

echo ""
echo "====================================="
echo "🎉 安装完成！"
echo ""
echo "📋 平台信息: $PLATFORM"
echo "📁 MCP 目录: $MCP_DIR"
echo ""
echo "下一步："
echo "1. 登录小红书:"
echo "   mcporter call xiaohongshu.get_login_qrcode"
echo "   # 扫码后运行: mcporter call xiaohongshu.check_login_status"
echo ""
echo "2. 测试发布:"
echo "   uv run scripts/publish_ai_news.py --url '新闻链接'"
echo ""
echo "3. 查看日志:"
echo "   tail -f $MCP_DIR/mcp.log"
echo "====================================="
