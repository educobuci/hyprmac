#!/bin/bash

# Hypermac Build and Run Script
# This script builds and runs the Hypermac app for macOS

set -e  # Exit on any error

echo "🔨 Building Hypermac for macOS..."

# Build the app
xcodebuild -project Hypermac.xcodeproj \
           -scheme Hypermac \
           -destination 'platform=macOS' \
           -configuration Debug \
           build

echo "✅ Build completed successfully!"

# Find the built app
BUILD_DIR="build/Debug"
APP_PATH="$BUILD_DIR/Hypermac.app"

if [ ! -d "$APP_PATH" ]; then
    # Try alternative build location
    BUILD_DIR="$(xcodebuild -project Hypermac.xcodeproj -scheme Hypermac -destination 'platform=macOS' -showBuildSettings | grep "BUILT_PRODUCTS_DIR" | head -n1 | cut -d= -f2 | xargs)"
    APP_PATH="$BUILD_DIR/Hypermac.app"
fi

if [ -d "$APP_PATH" ]; then
    echo "🚀 Running Hypermac..."
    open "$APP_PATH"
else
    echo "❌ Could not find built app. Try building manually with:"
    echo "   xcodebuild -project Hypermac.xcodeproj -scheme Hypermac -destination 'platform=macOS' build"
fi