#!/bin/zsh
set -euo pipefail
cd "$(dirname "$0")"
command -v swiftc >/dev/null && xcrun --find swiftc >/dev/null || { echo "Install the Command Line Tools first: xcode-select --install"; exit 1 }
if ! command -v media-control >/dev/null && [[ ! -x /opt/homebrew/bin/media-control && ! -x /usr/local/bin/media-control ]]; then
  command -v brew >/dev/null || { echo "Install Homebrew first (https://brew.sh), then run this again"; exit 1 }
  brew install media-control
fi
# A stable signing identity keeps permission grants across rebuilds; ad-hoc ("-") works but may not.
if [[ -z ${IDENTITY:-} ]]; then
  security find-identity -v -p codesigning | grep -q "Apple Development" && IDENTITY="Apple Development" || IDENTITY=-
fi
mkdir -p build ~/Applications ~/Library/LaunchAgents
cp test.swift build/main.swift
swiftc -swift-version 5 DoubleTap.swift build/main.swift -o build/test && build/test
app=build/CmdPlayPause.app/Contents
mkdir -p $app/MacOS
swiftc -O -swift-version 5 DoubleTap.swift main.swift -o $app/MacOS/CmdPlayPause
cp Info.plist $app/
codesign --force --sign "$IDENTITY" build/CmdPlayPause.app
[[ ${1:-} == --build-only ]] && exit 0
plist=~/Library/LaunchAgents/uk.noaharram.CmdPlayPause.plist
launchctl bootout gui/$UID/uk.noaharram.CmdPlayPause 2>/dev/null || true
rm -rf ~/Applications/CmdPlayPause.app
cp -R build/CmdPlayPause.app ~/Applications/
sed "s|HOME_DIR|$HOME|g" uk.noaharram.CmdPlayPause.plist > $plist
sleep 0.5
launchctl bootstrap gui/$UID $plist
echo "Installed. Allow CmdPlayPause in System Settings > Privacy & Security > Accessibility."
