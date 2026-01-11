#!/bin/sh

# Debug mode - hiển thị từng command được thực thi
set -x

echo "🛠️ Starting post-clone setup..."
echo "📂 Current directory: $(pwd)"
echo "👤 Current user: $(whoami)"
echo "🏠 Home directory: $HOME"

# Kiểm tra môi trường
echo "🔍 Checking environment..."
which git || echo "Git not found"
which curl || echo "Curl not found"

# Tạo thư mục Flutter nếu chưa có
echo "📁 Creating Flutter directory..."
mkdir -p $HOME/flutter

# Clone Flutter với error handling
echo "⬇️ Downloading Flutter SDK..."
if [ ! -d "$HOME/flutter/.git" ]; then
    echo "Cloning Flutter..."
    git clone https://github.com/flutter/flutter.git --depth 1 -b stable $HOME/flutter || {
        echo "❌ Failed to clone Flutter"
        exit 1
    }
else
    echo "Flutter already exists, updating..."
    cd $HOME/flutter
    git pull origin stable || echo "Failed to update Flutter, continuing..."
    cd -
fi

# Export PATH
echo "🛤️ Setting up PATH..."
export PATH="$PATH:$HOME/flutter/bin"

# Kiểm tra Flutter installation
echo "🔍 Verifying Flutter installation..."
if [ -f "$HOME/flutter/bin/flutter" ]; then
    echo "✅ Flutter binary found"
    echo "📍 Flutter path: $HOME/flutter/bin/flutter"

    # Kiểm tra flutter version
    echo "📋 Flutter version:"
    $HOME/flutter/bin/flutter --version || {
        echo "❌ Flutter version check failed"
        exit 1
    }
else
    echo "❌ Flutter binary not found"
    exit 1
fi

# Pre-cache Flutter (với timeout)
echo "📦 Pre-caching Flutter tools..."
timeout 300 $HOME/flutter/bin/flutter precache --ios || {
    echo "⚠️ Flutter precache failed or timed out, continuing..."
}

# Pub get
echo "🔧 Getting Flutter dependencies..."
$HOME/flutter/bin/flutter pub get || {
    echo "❌ Flutter pub get failed"
    exit 1
}

# Kiểm tra thư mục ios
echo "🍎 Checking iOS directory..."
if [ -d "ios" ]; then
    echo "✅ iOS directory found"

    # Kiểm tra Podfile
    if [ -f "ios/Podfile" ]; then
        echo "✅ Podfile found"

        # Pod install với error handling
        echo "📱 Installing CocoaPods dependencies..."
        cd ios

        # Kiểm tra pod command
        which pod || {
            echo "❌ CocoaPods not found, installing..."
            sudo gem install cocoapods || {
                echo "❌ Failed to install CocoaPods"
                cd ..
                exit 1
            }
        }

        # Chạy pod install
        pod install --repo-update || {
            echo "❌ Pod install failed"
            cd ..
            exit 1
        }

        cd ..
        echo "✅ CocoaPods installation completed"
    else
        echo "⚠️ Podfile not found, skipping pod install"
    fi
else
    echo "⚠️ iOS directory not found"
fi

echo "🎉 Post-clone setup completed successfully!"
