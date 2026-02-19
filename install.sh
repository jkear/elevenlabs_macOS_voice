#!/bin/bash
# ElevenLabs Mac System Voice — Installer
# Project: ~/Devapps/elevenlabs_mac_voice/

set -e

PROJECT_DIR="$HOME/Devapps/elevenlabs_mac_voice"
VENV_DIR="$PROJECT_DIR/.venv"
KEYCHAIN_SERVICE="elevenlabs-tts"
KEYCHAIN_ACCOUNT="api-key"
VOICE_ID="TVtDNgumMv4lb9zzFzA2"

echo ""
echo "🎙️  ElevenLabs Mac System Voice — Installer"
echo "============================================"
echo ""

# ── 1. Check uv ──────────────────────────────────────────────────────────────
if ! command -v uv &>/dev/null; then
    echo "❌ uv is not installed. Install it first:"
    echo "   curl -LsSf https://astral.sh/uv/install.sh | sh"
    exit 1
fi
echo "✓ uv found: $(uv --version)"

# ── 2. Create venv ───────────────────────────────────────────────────────────
echo ""
echo "📦 Creating Python venv..."
uv venv "$VENV_DIR" --python 3.11
echo "✓ Venv created at $VENV_DIR"

# ── 3. Install elevenlabs SDK ─────────────────────────────────────────────────
echo ""
echo "📥 Installing elevenlabs SDK..."
uv pip install --python "$VENV_DIR/bin/python" elevenlabs
echo "✓ elevenlabs SDK installed"

# ── 4. API key ────────────────────────────────────────────────────────────────
echo ""
echo "🔑 ElevenLabs API Key Setup"
echo "   Find your key at: https://elevenlabs.io/app/settings/api-keys"
echo ""

# Check if key already exists in keychain
EXISTING_KEY=$(security find-generic-password -s "$KEYCHAIN_SERVICE" -a "$KEYCHAIN_ACCOUNT" -w 2>/dev/null || true)

if [ -n "$EXISTING_KEY" ]; then
    echo "   A key already exists in Keychain for '$KEYCHAIN_SERVICE'."
    read -r -p "   Replace it? (y/n): " REPLACE
    if [[ "$REPLACE" != "y" && "$REPLACE" != "Y" ]]; then
        echo "   Keeping existing key."
        API_KEY="$EXISTING_KEY"
    else
        read -r -s -p "   Paste your ElevenLabs API key: " API_KEY
        echo ""
        security delete-generic-password -s "$KEYCHAIN_SERVICE" -a "$KEYCHAIN_ACCOUNT" 2>/dev/null || true
        security add-generic-password -s "$KEYCHAIN_SERVICE" -a "$KEYCHAIN_ACCOUNT" -w "$API_KEY"
        echo "   ✓ API key stored in Keychain"
    fi
else
    read -r -s -p "   Paste your ElevenLabs API key: " API_KEY
    echo ""
    security add-generic-password -s "$KEYCHAIN_SERVICE" -a "$KEYCHAIN_ACCOUNT" -w "$API_KEY"
    echo "   ✓ API key stored in Keychain"
fi

# ── 5. Verify key + voice ID ──────────────────────────────────────────────────
echo ""
echo "🔍 Verifying API key and voice ID..."
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
    -H "xi-api-key: $API_KEY" \
    "https://api.elevenlabs.io/v1/voices/$VOICE_ID")

if [ "$HTTP_STATUS" == "200" ]; then
    echo "✓ API key valid, voice ID $VOICE_ID confirmed"
elif [ "$HTTP_STATUS" == "401" ]; then
    echo "❌ API key rejected (401). Check your key and try again."
    exit 1
elif [ "$HTTP_STATUS" == "404" ]; then
    echo "❌ Voice ID not found (404). Check the voice ID."
    exit 1
else
    echo "⚠️  Unexpected response: HTTP $HTTP_STATUS — continuing anyway"
fi

# ── 6. Make wrapper executable ────────────────────────────────────────────────
echo ""
echo "🔧 Setting permissions..."
chmod +x "$PROJECT_DIR/elevenlabs_tts_wrapper.sh"
echo "✓ Wrapper script is executable"

# ── 7. Done — print Automator instructions ───────────────────────────────────
echo ""
echo "✅ Installation complete!"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Next: Set up the Automator Quick Action"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  1. Open Automator (Applications → Automator)"
echo "  2. File → New → Quick Action"
echo "  3. Set 'Workflow receives' to: text"
echo "     Set 'in' to: any application"
echo "  4. Search for 'Run AppleScript' and add it"
echo "  5. Delete the default script and paste the"
echo "     contents of: $PROJECT_DIR/ElevenLabsTTS.applescript"
echo "  6. File → Save → name it: Speak with ElevenLabs"
echo ""
echo "  Then assign a keyboard shortcut:"
echo "  System Settings → Keyboard → Keyboard Shortcuts"
echo "  → Services → Text → Speak with ElevenLabs"
echo ""
echo "  Test it: select any text and trigger your shortcut."
echo ""
