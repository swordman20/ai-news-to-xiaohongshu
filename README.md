# 🤖 AI News to Xiaohongshu

自动获取 AI 相关资讯并发布到小红书的 OpenClaw Skill。

## ✨ 功能特性

- 🔍 **自动爬取** - 支持微信公众号、今日头条等平台
- 📝 **智能转换** - 自动格式化为小红书风格
- 🖼️ **配图处理** - 自动下载、转换图片格式
- 📤 **一键发布** - 调用 MCP 工具直接发布
- ⏰ **定时任务** - 支持 cron 定时自动运行

## 🚀 快速开始

### 安装

```bash
# 方式1：通过 skills CLI 安装
npx skills add yourname/ai-news-to-xiaohongshu

# 方式2：手动克隆
git clone https://github.com/yourname/ai-news-to-xiaohongshu.git
cd ai-news-to-xiaohongshu
./scripts/setup.sh
```

### 配置

1. **登录小红书**
   ```bash
   mcporter call xiaohongshu.get_login_qrcode
   # 扫码后检查状态
   mcporter call xiaohongshu.check_login_status
   ```

2. **编辑配置**（可选）
   ```bash
   vim config/config.yaml
   ```

### 使用

```bash
# 发布指定新闻
uv run scripts/publish_ai_news.py --url "https://mp.weixin.qq.com/s/xxxxx"

# 自动搜索并发布（开发中）
uv run scripts/publish_ai_news.py --auto
```

## 📁 项目结构

```
ai-news-to-xiaohongshu/
├── SKILL.md              # Skill 定义文件
├── README.md             # 说明文档
├── scripts/
│   ├── setup.sh          # 安装脚本
│   └── publish_ai_news.py # 主程序
└── config/
    └── config.yaml       # 配置文件
```

## 🔧 依赖组件

| 组件 | 用途 |
|------|------|
| news-extractor | 新闻内容爬取 |
| xiaohongshu-mcp | 小红书 MCP 服务 |
| mcporter | MCP 工具管理 |
| uv | Python 包管理 |

## ⚠️ 注意事项

- 需要提前登录小红书账号
- Cookie 保存在本地 `~/.xiaohongshu-mcp/data/`
- 频繁发布可能触发平台风控，建议控制频率

## 📄 License

MIT License
