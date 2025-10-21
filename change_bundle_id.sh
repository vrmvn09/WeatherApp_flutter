#!/bin/bash

# Script to change Bundle Identifier for iOS app
# Usage: ./change_bundle_id.sh com.yourname.weatherapp

if [ -z "$1" ]; then
    echo "Usage: ./change_bundle_id.sh com.yourname.weatherapp"
    echo "Example: ./change_bundle_id.sh com.arman.weatherapp"
    exit 1
fi

NEW_BUNDLE_ID="$1"
PROJECT_FILE="ios/Runner.xcodeproj/project.pbxproj"

echo "Changing Bundle Identifier to: $NEW_BUNDLE_ID"

# Backup the original file
cp "$PROJECT_FILE" "$PROJECT_FILE.backup"

# Replace the bundle identifier
sed -i '' "s/PRODUCT_BUNDLE_IDENTIFIER = com\.example\.weatherappFlutter/PRODUCT_BUNDLE_IDENTIFIER = $NEW_BUNDLE_ID/g" "$PROJECT_FILE"

echo "Bundle Identifier changed successfully!"
echo "You can now try running: flutter run -d '00008140-000A58683E08801C'"
echo ""
echo "If you need to revert changes, run:"
echo "cp $PROJECT_FILE.backup $PROJECT_FILE"
