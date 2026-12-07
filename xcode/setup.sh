#!/bin/bash
# Install Xcode from the Mac App Store and make it the active developer
# directory, so xcodebuild, swift and CocoaPods use it instead of the Command
# Line Tools. Steps already done are skipped, so it's safe to rerun.
#   make xcode  ->  xcode/setup.sh
# Homebrew can't install Xcode, so it isn't in a Brewfile; mas, which can, is in
# the work Brewfile. mas install, xcode-select, the license and Xcode's
# first-launch setup each ask for your password through sudo.
set -euo pipefail

XCODE_ID=497799835 # Xcode's App Store id; `mas search xcode` usually leaves it out
app=/Applications/Xcode.app

if [ ! -d "$app" ]; then
	command -v mas >/dev/null || { echo "Needs mas, from the work Brewfile: make work" >&2; exit 1; }
	echo "Installing Xcode from the App Store, a large download"
	mas install "$XCODE_ID" && [ -d "$app" ] ||
		{ echo "mas couldn't install Xcode; sign in to the App Store app, then rerun" >&2; exit 1; }
fi

[ "$(xcode-select -p 2>/dev/null)" = "$app/Contents/Developer" ] || sudo xcode-select -s "$app"
xcodebuild -license check >/dev/null 2>&1 || sudo xcodebuild -license accept
xcodebuild -checkFirstLaunchStatus || sudo xcodebuild -runFirstLaunch

xcodebuild -version
