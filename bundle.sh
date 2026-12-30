#!/bin/sh
# Builds build/Nottam.app.
#
# Signing is ad hoc unless NOTTAM_SIGN_IDENTITY names a certificate. macOS ties the Screen Recording
# and Accessibility permissions to the signature, so an ad hoc build asks for them again after every
# rebuild. To keep them, pass a name from `security find-identity -v -p codesigning`.
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.blood/bin:$PATH"
app=build/Nottam.app
mkdir -p build
blood build nottam.main -o build/nottam --release
blood build dev.icon.main -o build/icon

rm -rf "$app" build/Nottam.iconset
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" build/Nottam.iconset
cp build/nottam "$app/Contents/MacOS/Nottam"
./build/icon build/icon.png
for n in 16 32 128 256 512; do
    sips -z $n $n build/icon.png --out build/Nottam.iconset/icon_${n}x${n}.png >/dev/null
    sips -z $((n * 2)) $((n * 2)) build/icon.png --out build/Nottam.iconset/icon_${n}x${n}@2x.png >/dev/null
done
iconutil -c icns build/Nottam.iconset -o "$app/Contents/Resources/Nottam.icns"
rm -rf build/Nottam.iconset

cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>Nottam</string>
    <key>CFBundleDisplayName</key><string>Nottam</string>
    <key>CFBundleIdentifier</key><string>app.nottam.Nottam</string>
    <key>CFBundleExecutable</key><string>Nottam</string>
    <key>CFBundleIconFile</key><string>Nottam</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>0.1.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>15.0</string>
    <key>LSUIElement</key><true/>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSScreenCaptureUsageDescription</key><string>Nottam takes screenshots and records the screen when you ask it to.</string>
    <key>NSMicrophoneUsageDescription</key><string>Nottam records your voice when the microphone is turned on for a recording.</string>
    <key>NSCameraUsageDescription</key><string>Nottam shows your camera in a recording when you turn it on.</string>
    <key>CFBundleURLTypes</key>
    <array>
        <dict>
            <key>CFBundleURLName</key><string>Nottam link</string>
            <key>CFBundleURLSchemes</key><array><string>nottam</string></array>
        </dict>
    </array>
</dict>
</plist>
PLIST
plutil -lint "$app/Contents/Info.plist" >/dev/null
codesign --force --sign "${NOTTAM_SIGN_IDENTITY:--}" "$app"
codesign --verify --strict "$app"
echo "$app is ready"
