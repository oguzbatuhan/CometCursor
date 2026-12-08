#!/bin/bash
# CometCursor'u derler, her oturum açılışında otomatik başlayacak şekilde kurar.
# Kullanım: CometCursor.swift ile aynı klasörde: bash install.sh
set -e

BIN_DIR="$HOME/.local/bin"
BIN="$BIN_DIR/CometCursor"
PLIST="$HOME/Library/LaunchAgents/com.user.cometcursor.plist"
LABEL="com.user.cometcursor"

if [ "$1" = "uninstall" ]; then
    launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
    rm -f "$PLIST" "$BIN"
    echo "Kaldırıldı."
    exit 0
fi

mkdir -p "$BIN_DIR" "$HOME/Library/LaunchAgents"

echo "Derleniyor..."
swiftc -O "$(dirname "$0")/CometCursor.swift" -o "$BIN"

cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>$LABEL</string>
    <key>ProgramArguments</key>
    <array>
        <string>$BIN</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <dict>
        <key>SuccessfulExit</key>
        <false/>
    </dict>
</dict>
</plist>
EOF

# Varsa eskisini durdur, yenisini başlat
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"

echo "Tamam. Artık arka planda çalışıyor ve her açılışta otomatik başlayacak."
echo "Kaldırmak için: bash install.sh uninstall"
