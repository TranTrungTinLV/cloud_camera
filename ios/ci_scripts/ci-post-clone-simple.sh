#!/bin/sh

echo "🚀 Simple post-clone script starting..."

# Không dùng set -e để tránh exit sớm
echo "📂 Current directory: $(pwd)"
echo "📁 Listing files:"
ls -la

# Clone Flutter
echo "⬇️ Cloning Flutter..."
git clone https://github.com/flutter/flutter.git --depth 1 -b stable $HOME/flutter

# Đơn giản hóa PATH setup
export PATH="$HOME/flutter/bin:$PATH"

echo "🔍 Checking Flutter..."
$HOME/flutter/bin/flutter --version

echo "📦 Getting dependencies..."
$HOME/flutter/bin/flutter pub get

echo "✅ Simple setup completed!"
