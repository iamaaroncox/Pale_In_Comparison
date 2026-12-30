#!/bin/sh
# Builds Pale without Xcode. "sh build.sh" makes a test version that force quit always closes.
# "sh build.sh release" makes the real one, which macOS reopens after a force quit.
set -e
cd "$(dirname "$0")"
name="Pale In Comparison"
contents="build/$name.app/Contents"
[ "$1" = release ] && flags="-O" || flags="-D DEBUG"

mkdir -p "$contents/MacOS" "$contents/Resources" "$contents/Library/LaunchAgents"
xcrun swiftc $flags -parse-as-library -swift-version 5 -target "$(uname -m)-apple-macos14.2" \
    "$name"/*.swift -o "$contents/MacOS/$name"
cp "$name/com.AaronCox.pale.plist" "$contents/Library/LaunchAgents/"
cp "$name/AppIcon.icns" "$contents/Resources/"
cat > "$contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleExecutable</key><string>$name</string>
	<key>CFBundleIconFile</key><string>AppIcon</string>
	<key>CFBundleIdentifier</key><string>AaronCox.Pale-In-Comparison</string>
	<key>CFBundleName</key><string>$name</string>
	<key>CFBundlePackageType</key><string>APPL</string>
	<key>CFBundleShortVersionString</key><string>1.0</string>
	<key>CFBundleVersion</key><string>1</string>
	<key>LSMinimumSystemVersion</key><string>14.2</string>
	<key>LSUIElement</key><true/>
</dict>
</plist>
PLIST
codesign --force --sign - "build/$name.app"
echo "Built build/$name.app"
