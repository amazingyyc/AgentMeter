#!/bin/zsh
set -euo pipefail

project_dir="${0:A:h:h}"
app_version="${APP_VERSION:-$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$project_dir/Resources/Info.plist")}"

if [[ ! "$app_version" =~ '^[0-9]+\.[0-9]+\.[0-9]+$' ]]; then
    print -u2 -- "APP_VERSION must use the format major.minor.patch: $app_version"
    exit 1
fi

swift build --package-path "$project_dir" --configuration release
binary_dir="$(swift build --package-path "$project_dir" --configuration release --show-bin-path)"
bundle_dir="$project_dir/build/Agent Meter.app"

if [[ ! -f "$project_dir/Resources/AppIcon.icns" ]]; then
    swift "$project_dir/scripts/generate-icon.swift" "$project_dir"
fi

mkdir -p "$bundle_dir/Contents/MacOS" "$bundle_dir/Contents/Resources"
cp "$binary_dir/AgentMeter" "$bundle_dir/Contents/MacOS/AgentMeter"
cp "$project_dir/Resources/Info.plist" "$bundle_dir/Contents/Info.plist"
cp "$project_dir/Resources/AppIcon.icns" "$bundle_dir/Contents/Resources/AppIcon.icns"
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $app_version" "$bundle_dir/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $app_version" "$bundle_dir/Contents/Info.plist"
touch "$bundle_dir"

if [[ -n "${CODE_SIGN_IDENTITY:-}" ]]; then
    codesign --force --options runtime --sign "$CODE_SIGN_IDENTITY" \
        --identifier dev.yyc.AgentMeter --timestamp "$bundle_dir"
else
    codesign --force --sign - --identifier dev.yyc.AgentMeter --timestamp=none "$bundle_dir"
fi

print -r -- "Built: $bundle_dir"
