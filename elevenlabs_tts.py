#!/usr/bin/env python3
"""
ElevenLabs Mac System Voice
Reads text from argument or file, streams TTS via ElevenLabs API, plays with afplay.

Usage:
  python elevenlabs_tts.py "Text to speak"
  python elevenlabs_tts.py /path/to/file.txt
"""

import sys
import os
import subprocess
import tempfile
from pathlib import Path

# ── Config ────────────────────────────────────────────────────────────────────
VOICE_ID = "TVtDNgumMv4lb9zzFzA2"
MODEL_ID = "eleven_turbo_v2_5"
OUTPUT_FORMAT = "mp3_44100_128"
KEYCHAIN_SERVICE = "elevenlabs-tts"
KEYCHAIN_ACCOUNT = "api-key"


def get_api_key() -> str:
    """Retrieve API key from macOS Keychain."""
    result = subprocess.run(
        ["security", "find-generic-password",
         "-s", KEYCHAIN_SERVICE,
         "-a", KEYCHAIN_ACCOUNT,
         "-w"],
        capture_output=True,
        text=True
    )
    if result.returncode != 0:
        print("❌ Could not retrieve API key from Keychain.", file=sys.stderr)
        print("   Run install.sh to set up your API key.", file=sys.stderr)
        sys.exit(1)
    return result.stdout.strip()


def get_text(arg: str) -> str:
    """Resolve text from inline string or file path."""
    path = Path(arg)
    if path.is_file():
        text = path.read_text(encoding="utf-8").strip()
        if not text:
            print("❌ File is empty.", file=sys.stderr)
            sys.exit(1)
        return text
    return arg.strip()


def stream_and_play(text: str, api_key: str) -> None:
    """Stream TTS from ElevenLabs and play with afplay."""
    from elevenlabs.client import ElevenLabs

    client = ElevenLabs(api_key=api_key)

    # Stream audio generator
    audio_stream = client.text_to_speech.convert_as_stream(
        voice_id=VOICE_ID,
        text=text,
        model_id=MODEL_ID,
        output_format=OUTPUT_FORMAT,
    )

    # Write stream to temp file then play
    with tempfile.NamedTemporaryFile(suffix=".mp3", delete=False) as tmp:
        tmp_path = tmp.name
        for chunk in audio_stream:
            if chunk:
                tmp.write(chunk)

    try:
        subprocess.run(["afplay", tmp_path], check=True)
    finally:
        os.unlink(tmp_path)


def main():
    if len(sys.argv) < 2:
        print("Usage: python elevenlabs_tts.py \"text\" or /path/to/file.txt",
              file=sys.stderr)
        sys.exit(1)

    text = get_text(sys.argv[1])

    if not text:
        # Nothing to speak — exit silently
        sys.exit(0)

    api_key = get_api_key()
    stream_and_play(text, api_key)


if __name__ == "__main__":
    main()
