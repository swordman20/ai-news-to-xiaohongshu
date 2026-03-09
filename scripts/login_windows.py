#!/usr/bin/env python3
"""
Windows 专用小红书登录脚本
解决 Windows 终端二维码显示问题
"""

import subprocess
import json
import base64
import os
from pathlib import Path

def get_login_qrcode():
    """获取登录二维码并保存为图片"""
    print("🔧 正在获取小红书登录二维码...")
    print("=" * 50)
    
    # 调用 mcporter 获取二维码
    result = subprocess.run(
        ['mcporter', 'call', 'xiaohongshu.get_login_qrcode', '--output', 'json'],
        capture_output=True,
        text=True,
        encoding='utf-8'
    )
    
    if result.returncode != 0:
        print(f"❌ 获取二维码失败: {result.stderr}")
        return False
    
    try:
        # 解析返回的 JSON
        data = json.loads(result.stdout)
        
        # 查找图片数据
        for item in data.get('content', []):
            if item.get('type') == 'image':
                img_data = item.get('data', '')
                if img_data:
                    # 保存二维码图片
                    save_path = Path.home() / 'Desktop' / 'xhs_qr_code.png'
                    
                    # 解码 base64
                    img_bytes = base64.b64decode(img_data)
                    
                    # 保存文件
                    with open(save_path, 'wb') as f:
                        f.write(img_bytes)
                    
                    print(f"✅ 二维码已保存到: {save_path}")
                    print(f"📏 图片大小: {len(img_bytes)} bytes")
                    print("\n📱 请用小红书 App 扫描桌面上的二维码图片")
                    print("⏰ 二维码有效期: 5分钟")
                    print("=" * 50)
                    
                    # 尝试自动打开图片
                    os.startfile(save_path)
                    
                    return True
        
        print("❌ 未找到二维码图片数据")
        return False
        
    except Exception as e:
        print(f"❌ 处理二维码时出错: {e}")
        return False

def check_login_status():
    """检查登录状态"""
    print("\n🔍 检查登录状态...")
    
    result = subprocess.run(
        ['mcporter', 'call', 'xiaohongshu.check_login_status'],
        capture_output=True,
        text=True,
        encoding='utf-8'
    )
    
    print(result.stdout)
    if result.stderr:
        print(f"Error: {result.stderr}")
    
    return "已登录" in result.stdout

if __name__ == "__main__":
    print("🤖 小红书 Windows 登录助手")
    print("=" * 50)
    
    # 获取二维码
    if get_login_qrcode():
        print("\n💡 操作提示:")
        print("1. 查看桌面上打开的二维码图片")
        print("2. 打开小红书 App → 点击右上角 '+' → 扫一扫")
        print("3. 扫描桌面上的二维码图片")
        print("4. 在手机上点击'确认登录'")
        print("5. 等待 5-10 秒后，按回车键检查登录状态")
        
        input("\n按回车键检查登录状态...")
        
        # 检查登录状态
        if check_login_status():
            print("\n🎉 登录成功！可以开始使用小红书功能了。")
        else:
            print("\n⏳ 可能还未登录，请稍等片刻再试。")
            print("   如果一直失败，请重启 MCP 服务后重试。")
    else:
        print("\n❌ 获取二维码失败，请检查:")
        print("   1. MCP 服务是否运行: mcporter list")
        print("   2. 小红书 skill 是否安装: npx skills list")
        print("   3. 网络连接是否正常")
