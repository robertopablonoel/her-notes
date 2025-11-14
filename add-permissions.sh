#!/bin/bash

# Script to add required permissions to the Xcode project's Info.plist
# Run this script to configure all necessary permissions for the her-notes app

PLIST_PATH="her-notes.xcodeproj/project.pbxproj"
TARGET_NAME="her-notes"

echo "Adding required permissions to Info.plist..."

# Note: In modern Xcode projects, you need to add these manually through:
# 1. Select the her-notes target in Xcode
# 2. Go to the Info tab
# 3. Add these keys under "Custom iOS Target Properties"

echo ""
echo "📝 Required Info.plist Keys:"
echo ""
echo "Add the following keys to your Xcode target's Info.plist:"
echo ""
echo "1. Microphone Permission:"
echo "   Key: NSMicrophoneUsageDescription"
echo "   Value: We need access to your microphone to record audio for transcription and meeting notes."
echo ""
echo "2. Speech Recognition Permission:"
echo "   Key: NSSpeechRecognitionUsageDescription"
echo "   Value: We use speech recognition to transcribe your audio recordings into text."
echo ""
echo "3. Photo Library Permission (optional):"
echo "   Key: NSPhotoLibraryUsageDescription"
echo "   Value: We need access to your photo library to import audio or video files."
echo ""
echo "4. Background Audio Mode:"
echo "   - Go to Signing & Capabilities tab"
echo "   - Add 'Background Modes' capability"
echo "   - Check 'Audio, AirPlay, and Picture in Picture'"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "To add these in Xcode:"
echo "1. Open her-notes.xcodeproj in Xcode"
echo "2. Select the 'her-notes' target"
echo "3. Go to the 'Info' tab"
echo "4. Click the '+' button under 'Custom iOS Target Properties'"
echo "5. Add each key and value listed above"
echo ""
echo "Or use the alternative method:"
echo "Run this command to open Xcode directly:"
echo "  open her-notes.xcodeproj"
echo ""
