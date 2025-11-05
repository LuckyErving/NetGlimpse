#!/bin/bash

# NetGlimpse App Bundle 创建脚本
# 用于本地构建和打包应用

set -e

echo "🚀 开始构建 NetGlimpse..."

# 获取版本号
VERSION=${1:-"1.0.0"}
echo "📦 版本: $VERSION"

# 清理旧的构建
echo "🧹 清理旧构建..."
rm -rf .build/release
rm -rf NetGlimpse.app

# 构建项目（通用二进制：Intel + Apple Silicon）
echo "🔨 构建 arm64 架构..."
swift build -c release --arch arm64

echo "🔨 构建 x86_64 架构..."
swift build -c release --arch x86_64

echo "🔗 创建通用二进制..."
lipo -create \
  .build/arm64-apple-macosx/release/NetGlimpse \
  .build/x86_64-apple-macosx/release/NetGlimpse \
  -output NetGlimpse

# 创建 App Bundle 结构
echo "📂 创建 App Bundle 结构..."
mkdir -p NetGlimpse.app/Contents/MacOS
mkdir -p NetGlimpse.app/Contents/Resources

# 复制可执行文件
echo "📋 复制可执行文件..."
cp NetGlimpse NetGlimpse.app/Contents/MacOS/

# 复制 Info.plist
echo "📋 复制 Info.plist..."
cp Info.plist NetGlimpse.app/Contents/

# 更新版本号
echo "🔢 更新版本号..."
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" NetGlimpse.app/Contents/Info.plist

# 设置可执行权限
echo "🔐 设置权限..."
chmod +x NetGlimpse.app/Contents/MacOS/NetGlimpse

# 复制 entitlements
cp NetGlimpse.entitlements NetGlimpse.app/Contents/

echo "✅ 构建完成！"
echo "📍 应用位置: $(pwd)/NetGlimpse.app"
echo ""
echo "运行应用："
echo "  open NetGlimpse.app"
echo ""
echo "创建 DMG："
echo "  ./scripts/create_dmg.sh $VERSION"
