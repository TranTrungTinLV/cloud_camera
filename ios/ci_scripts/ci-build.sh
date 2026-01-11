#!/bin/sh

set -e

echo "🚀 Starting iOS build process..."

# Thiết lập PATH cho Flutter
export PATH="$PATH:$HOME/flutter/bin"

# Kiểm tra Flutter
echo "📋 Verifying Flutter installation:"
flutter doctor -v

echo "🔧 Cleaning previous builds..."
flutter clean

echo "📦 Getting dependencies..."
flutter pub get

echo "🍎 Updating iOS pods..."
cd ios
pod install --repo-update
cd ..

echo "🏗️ Building iOS release..."
flutter build ios --release --no-codesign

echo "✅ Build completed successfully!"
