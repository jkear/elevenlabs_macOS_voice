#!/bin/bash
# ElevenLabs TTS Wrapper
# Called by Automator Quick Action — passes selected text to elevenlabs_tts.py

PROJECT_DIR="$HOME/Devapps/elevenlabs_mac_voice"
PYTHON_BIN="$PROJECT_DIR/.venv/bin/python"
TTS_SCRIPT="$PROJECT_DIR/elevenlabs_tts.py"

# Bail out silently if no text passed
if [ -z "$1" ]; then
    exit 0
fi

# Bail out if setup is missing
if [ ! -f "$PYTHON_BIN" ]; then
    osascript -e 'display notification "Run install.sh first." with title "ElevenLabs TTS"'
    exit 1
fi

if [ ! -f "$TTS_SCRIPT" ]; then
    osascript -e 'display notification "elevenlabs_tts.py not found." with title "ElevenLabs TTS"'
    exit 1
fi

# Run TTS — errors surface as a macOS notification
"$PYTHON_BIN" "$TTS_SCRIPT" "$1" 2>/tmp/elevenlabs_tts_error.log
EXIT_CODE=$?

if [ $EXIT_CODE -ne 0 ]; then
    ERROR_MSG=$(tail -1 /tmp/elevenlabs_tts_error.log 2>/dev/null || echo "Unknown error")
    osascript -e "display notification \"$ERROR_MSG\" with title \"ElevenLabs TTS Error\""
fi
