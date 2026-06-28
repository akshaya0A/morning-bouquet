#!/bin/bash
LABEL="com.akshaya.morningbouquet"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || launchctl unload -w "$PLIST" 2>/dev/null
rm -f "$PLIST"
echo "Uninstalled. The bouquet will no longer run automatically."
echo "(The files in this folder are untouched — run install.command to set it up again.)"
