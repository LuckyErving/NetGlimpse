#!/bin/bash

# NetGlimpse DMG 创建脚本

set -e

# 获取版本号
VERSION=${1:-"1.0.0"}
echo "📦 创建 NetGlimpse DMG (版本 $VERSION)..."

# 检查 App Bundle 是否存在
if [ ! -d "NetGlimpse.app" ]; then
    echo "❌ 错误: NetGlimpse.app 不存在"
    echo "请先运行: ./scripts/create_app.sh"
    exit 1
fi

# 清理旧的 DMG
rm -f NetGlimpse-*.dmg

# 创建临时目录
echo "📂 创建临时目录..."
mkdir -p dmg_temp
cp -r NetGlimpse.app dmg_temp/

# 创建 Applications 符号链接（方便用户拖拽安装）
ln -s /Applications dmg_temp/Applications

# 创建 DMG
echo "🔨 创建 DMG..."
hdiutil create -volname "NetGlimpse" \
    -srcfolder dmg_temp \
    -ov -format UDZO \
    NetGlimpse-${VERSION}.dmg

# 清理临时目录
echo "🧹 清理临时文件..."
rm -rf dmg_temp

# 计算校验和
echo "🔐 计算校验和..."
shasum -a 256 NetGlimpse-${VERSION}.dmg > NetGlimpse-${VERSION}.dmg.sha256

echo "✅ DMG 创建完成！"
echo "📍 文件位置: $(pwd)/NetGlimpse-${VERSION}.dmg"
echo "📍 校验和: $(pwd)/NetGlimpse-${VERSION}.dmg.sha256"
