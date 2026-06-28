#!/bin/bash
cd "$(dirname "$0")"
DIR="$(pwd)"
LABEL="com.akshaya.morningbouquet"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

echo "Building..."
swiftc MorningBouquet.swift -o morning-bouquet || { echo "Build failed"; exit 1; }

mkdir -p "$HOME/Library/LaunchAgents"
cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key>
  <array>
    <string>$DIR/morning-bouquet</string>
    <string>--watch</string>
  </array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ProcessType</key><string>Interactive</string>
</dict>
</plist>
EOF

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
launchctl bootstrap "gui/$(id -u)" "$PLIST" 2>/dev/null || launchctl load -w "$PLIST"

echo "Installed. The bouquet now runs on login and on the first wake each day."
echo "To remove it, double-click uninstall.command."
