---
name: ai-news-to-xiaohongshu
description: |
  自动获取 AI 相关资讯并发布到小红书。
  支持从微信公众号、今日头条等平台爬取新闻，自动转换为小红书格式并发布。
  跨平台支持：macOS (Intel/Apple Silicon)、Windows x64、Linux x64。
  当用户需要自动化内容运营、批量发布 AI 资讯到小红书时使用。
homepage: https://github.com/swordman20/ai-news-to-xiaohongshu
license: MIT
acceptLicenseTerms: true
metadata:
  openclaw:
    emoji: 🤖
    requires:
      bins: ["uv", "mcporter"]
    install:
      - id: setup-macos-linux
        kind: script
        command: "./scripts/setup.sh"
        platforms: ["darwin", "linux"]
      - id: setup-windows
        kind: script
        command: "scripts\\setup.bat"
        platforms: ["win32"]
---

# AI News to Xiaohongshu

自动获取 AI 资讯并发布到小红书的完整解决方案。

## 功能特性

- 🔍 自动爬取 AI 相关新闻（微信公众号、今日头条等）
- 📝 智能内容转换（适合小红书格式）
- 🖼️ 自动配图处理
- 📤 一键发布到小红书
- ⏰ 支持定时任务

## 前置依赖

1. **OpenClaw** 已安装
2. **uv** (Python 包管理器) - 自动安装
3. **mcporter** (MCP 工具管理) - `npm install -g mcporter`
4. **小红书账号** (需扫码登录)

## 支持平台

| 平台 | 架构 | 安装方式 |
|------|------|----------|
| macOS | Apple Silicon (M1/M2/M3) | `./scripts/setup.sh` |
| macOS | Intel (x64) | `./scripts/setup.sh` |
| Windows | x64 | `scripts\setup.bat` |
| Linux | x64/ARM64 | `./scripts/setup.sh` |

## 快速开始

### 1. 安装 Skill

```bash
npx skills add yourname/ai-news-to-xiaohongshu
```

### 2. 初始化配置

```bash
./scripts/setup.sh
```

这会：
- 安装 news-extractor skill
- 安装 xiaohongshu skill
- 部署小红书 MCP 服务
- 配置 MCP 连接

### 3. 登录小红书

#### macOS / Linux
```bash
mcporter call xiaohongshu.get_login_qrcode
# 扫码登录后
mcporter call xiaohongshu.check_login_status
```

#### Windows（使用专用脚本）
```cmd
# 方式1：使用批处理脚本（推荐）
scripts\login_windows.bat

# 方式2：直接运行 Python 脚本
python scripts\login_windows.py
```

**Windows 登录说明：**
- Windows 终端可能无法正常显示二维码图片
- 使用 `login_windows.bat` 会自动将二维码保存到桌面并打开
- 二维码图片保存在：`%USERPROFILE%\Desktop\xhs_qr_code.png`

### 4. 运行

```bash
# 单次运行
uv run scripts/publish_ai_news.py

# 定时运行（每天早上9点）
./scripts/setup_cron.sh
```

## 使用方式

### 手动发布

```bash
# 指定新闻链接发布
uv run scripts/publish_ai_news.py --url "https://mp.weixin.qq.com/s/xxxxx"

# 自动搜索并发布
uv run scripts/publish_ai_news.py --auto
```

### 配置说明

编辑 `config/config.yaml`：

```yaml
# 新闻源配置
sources:
  - wechat  # 微信公众号
  - toutiao # 今日头条

# 搜索关键词
keywords:
  - "人工智能"
  - "AI"
  - "大模型"

# 小红书配置
xiaohongshu:
  default_tags:
    - "AI"
    - "人工智能"
    - "科技资讯"

# 定时任务
cron:
  enabled: true
  schedule: "0 9 * * *"  # 每天早上9点
```

## 工作流程

```
1. 搜索/指定 AI 新闻链接
      ↓
2. 使用 news-extractor 爬取内容
      ↓
3. 内容转换（格式化、加 emoji、生成标签）
      ↓
4. 下载并处理配图
      ↓
5. 调用 xiaohongshu MCP 发布
      ↓
6. 返回发布结果
```

## 目录结构

```
ai-news-to-xiaohongshu/
├── SKILL.md                 # Skill 定义
├── scripts/
│   ├── setup.sh            # 安装脚本
│   ├── publish_ai_news.py  # 主程序
│   ├── crawler.py          # 新闻爬取
│   ├── transformer.py      # 内容转换
│   └── setup_cron.sh       # 定时任务配置
├── config/
│   └── config.yaml         # 配置文件
├── references/
│   └── workflow.md         # 工作流说明
└── README.md
```

## 故障排除

| 问题 | 解决方案 |
|------|----------|
| 小红书登录失败 | 重启 MCP 服务，重新扫码 |
| 新闻爬取失败 | 检查 URL 是否支持 |
| 发布失败 | 检查登录状态和配图格式 |

## 安全提示

- 小红书 MCP 服务在本地运行，Cookie 保存在本地
- 不要分享你的 cookies.json 文件
- 频繁发布可能触发平台风控

## License

MIT
