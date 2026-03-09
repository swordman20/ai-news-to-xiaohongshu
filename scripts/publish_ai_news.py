#!/usr/bin/env python3
"""
AI News to Xiaohongshu - 主程序
自动获取 AI 资讯并发布到小红书
"""

import argparse
import json
import subprocess
import sys
import tempfile
from pathlib import Path
from urllib.parse import urlparse

# 配置
NEWS_EXTRACTOR_DIR = Path.home() / ".agents/skills/news-extractor"
XIAOHONGSHU_MCP = "xiaohongshu"


def run_command(cmd, cwd=None):
    """运行 shell 命令"""
    result = subprocess.run(
        cmd,
        shell=True,
        capture_output=True,
        text=True,
        cwd=cwd
    )
    return result.returncode == 0, result.stdout, result.stderr


def check_login():
    """检查小红书登录状态"""
    success, stdout, _ = run_command(f"mcporter call {XIAOHONGSHU_MCP}.check_login_status")
    return success and "已登录" in stdout


def extract_news(url: str) -> dict:
    """使用 news-extractor 爬取新闻"""
    print(f"🔍 正在爬取新闻: {url}")
    
    output_dir = Path(tempfile.mkdtemp())
    cmd = f"uv run scripts/extract_news.py '{url}' --output {output_dir}"
    
    success, stdout, stderr = run_command(cmd, cwd=NEWS_EXTRACTOR_DIR)
    
    if not success:
        print(f"❌ 爬取失败: {stderr}")
        return None
    
    # 查找生成的 JSON 文件
    json_files = list(output_dir.glob("*.json"))
    if not json_files:
        print("❌ 未找到输出文件")
        return None
    
    # 读取 JSON
    with open(json_files[0], 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    print(f"✅ 爬取成功: {data.get('title', 'Unknown')}")
    return data


def transform_for_xiaohongshu(news_data: dict) -> dict:
    """将新闻内容转换为小红书格式"""
    print("📝 转换内容格式...")
    
    title = news_data.get('title', '')
    texts = news_data.get('texts', [])
    images = news_data.get('images', [])
    
    # 提取关键内容（前8点）
    key_points = []
    for i, text in enumerate(texts[:20]):
        if len(text) > 10 and not text.startswith('http'):
            key_points.append(text)
        if len(key_points) >= 8:
            break
    
    # 生成小红书正文
    content_lines = [
        "刚刚看到这篇 AI 资讯，太震撼了！赶紧整理分享给大家👇",
        "",
    ]
    
    for i, point in enumerate(key_points[:8], 1):
        emoji = ["1️⃣", "2️⃣", "3️⃣", "4️⃣", "5️⃣", "6️⃣", "7️⃣", "8️⃣"][i-1]
        content_lines.append(f"{emoji} {point[:50]}{'...' if len(point) > 50 else ''}")
        content_lines.append("")
    
    content_lines.extend([
        "还有更多精彩内容...",
        "",
        "💡 你觉得哪个趋势最值得关注？欢迎在评论区讨论！",
    ])
    
    # 生成标签
    tags = ["AI", "人工智能", "科技趋势", "科技资讯", "未来科技"]
    
    # 处理标题
    xhs_title = title[:15] + "🔥必看！" if len(title) > 15 else title + "🔥必看！"
    if len(xhs_title) > 20:
        xhs_title = xhs_title[:17] + "..."
    
    return {
        "title": xhs_title,
        "content": "\n".join(content_lines),
        "images": images[:1],  # 只取第一张图
        "tags": tags,
    }


def convert_image_to_png(input_path: Path) -> Path:
    """将图片转换为 PNG（跨平台）"""
    output_path = input_path.with_suffix(".png")
    
    # macOS
    if sys.platform == "darwin":
        run_command(f'sips -s format png "{input_path}" --out "{output_path}"')
    # Windows
    elif sys.platform == "win32":
        # 使用 Pillow 或 ImageMagick
        try:
            from PIL import Image
            img = Image.open(input_path)
            img.save(output_path, "PNG")
        except ImportError:
            print("⚠️ 请安装 Pillow: pip install Pillow")
            return input_path
    # Linux
    else:
        # 尝试使用 ImageMagick
        success, _, _ = run_command(f'convert "{input_path}" "{output_path}"')
        if not success:
            # 回退到 Pillow
            try:
                from PIL import Image
                img = Image.open(input_path)
                img.save(output_path, "PNG")
            except ImportError:
                print("⚠️ 请安装 ImageMagick 或 Pillow")
                return input_path
    
    return output_path


def download_image(url: str) -> str:
    """下载图片到本地"""
    import urllib.request
    
    try:
        # 使用 urllib 替代 requests（减少依赖）
        ext = ".gif" if "gif" in url.lower() else ".jpg"
        temp_file = Path(tempfile.mktemp(suffix=ext))
        
        urllib.request.urlretrieve(url, str(temp_file))
        
        # 如果是 GIF，转换为 PNG
        if ext == ".gif":
            png_file = convert_image_to_png(temp_file)
            temp_file.unlink(missing_ok=True)
            return str(png_file)
        
        # 其他格式也转为 PNG（小红书要求）
        png_file = convert_image_to_png(temp_file)
        if png_file != temp_file:
            temp_file.unlink(missing_ok=True)
        return str(png_file)
        
    except Exception as e:
        print(f"⚠️ 图片下载失败: {e}")
        return None


def publish_to_xiaohongshu(post_data: dict) -> bool:
    """发布到小红书"""
    print("📤 正在发布到小红书...")
    
    # 下载图片
    image_path = None
    if post_data.get("images"):
        image_path = download_image(post_data["images"][0])
    
    # 构建参数
    args = {
        "title": post_data["title"],
        "content": post_data["content"],
        "tags": post_data["tags"],
    }
    
    if image_path:
        args["images"] = [image_path]
    
    # 调用 MCP 工具
    args_json = json.dumps(args, ensure_ascii=False)
    cmd = f"mcporter call {XIAOHONGSHU_MCP}.publish_content --args '{args_json}'"
    
    success, stdout, stderr = run_command(cmd)
    
    if success and "成功" in stdout:
        print(f"✅ 发布成功！")
        return True
    else:
        print(f"❌ 发布失败: {stderr or stdout}")
        return False


def main():
    parser = argparse.ArgumentParser(description="AI News to Xiaohongshu")
    parser.add_argument("--url", help="指定新闻链接")
    parser.add_argument("--auto", action="store_true", help="自动搜索并发布")
    args = parser.parse_args()
    
    print("🤖 AI News to Xiaohongshu")
    print("=" * 40)
    
    # 检查登录
    if not check_login():
        print("❌ 小红书未登录，请先扫码登录:")
        print("   mcporter call xiaohongshu.get_login_qrcode")
        return 1
    
    print("✅ 小红书已登录")
    
    # 获取新闻
    if args.url:
        news_data = extract_news(args.url)
    elif args.auto:
        print("🔄 自动模式暂未实现，请使用 --url 指定链接")
        return 1
    else:
        print("请提供参数:")
        print("  --url <新闻链接>    指定要发布的新闻")
        print("  --auto              自动搜索并发布")
        return 1
    
    if not news_data:
        return 1
    
    # 转换格式
    post_data = transform_for_xiaohongshu(news_data)
    
    print(f"\n📋 发布预览:")
    print(f"标题: {post_data['title']}")
    print(f"内容长度: {len(post_data['content'])} 字符")
    print(f"标签: {', '.join(post_data['tags'])}")
    
    # 发布
    if publish_to_xiaohongshu(post_data):
        print("\n🎉 任务完成！")
        return 0
    else:
        return 1


if __name__ == "__main__":
    sys.exit(main())
