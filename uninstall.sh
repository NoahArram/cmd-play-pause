#!/bin/zsh
launchctl bootout gui/$UID/uk.noaharram.CmdPlayPause 2>/dev/null
rm -rf ~/Applications/CmdPlayPause.app ~/Library/LaunchAgents/uk.noaharram.CmdPlayPause.plist ~/Library/Logs/CmdPlayPause.log
tccutil reset Accessibility uk.noaharram.CmdPlayPause
