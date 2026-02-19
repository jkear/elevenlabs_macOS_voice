# ElevenLabs Mac System Voice

Replace macOS system TTS with your ElevenLabs cloned voice. Select any text,
hit your keyboard shortcut, and hear it spoken in your voice.

---

## Prerequisites

- macOS 12+
- [uv](https://docs.astral.sh/uv/) package manager
- An ElevenLabs account with a cloned voice and API key

---

## Installation

```bash
cd ~/Devapps/elevenlabs_mac_voice
chmod +x install.sh
./install.sh
```

The installer will:
- Create a self-contained Python venv
- Install the ElevenLabs SDK
- Prompt for your API key and store it securely in macOS Keychain
- Verify the key and voice ID work
- Print Automator setup instructions

---

## Automator Quick Action Setup

1. Open **Automator** (Applications → Automator)
2. **File → New → Quick Action**
3. Configure the top bar:
   - **Workflow receives:** `text`
   - **in:** `any application`
4. In the search bar type `Run AppleScript` and drag it into the workflow
5. Delete the placeholder script entirely
6. Open `ElevenLabsTTS.applescript` and paste its contents into the box
7. **File → Save** — name it `Speak with ElevenLabs`

---

## Keyboard Shortcut

1. **System Settings → Keyboard → Keyboard Shortcuts**
2. Select **Services** in the left sidebar
3. Scroll to **Text** and find `Speak with ElevenLabs`
4. Click **Add Shortcut** and press your desired keys

Suggested: `⌘⇧S` (check it isn't taken by your most-used apps first)

---

## Usage

Select any text in any app → trigger your shortcut → audio plays.

From Terminal:
```bash
# Inline text
~/Devapps/elevenlabs_mac_voice/.venv/bin/python \
  ~/Devapps/elevenlabs_mac_voice/elevenlabs_tts.py \
  "Hello, this is a test."

# From a text file
~/Devapps/elevenlabs_mac_voice/.venv/bin/python \
  ~/Devapps/elevenlabs_mac_voice/elevenlabs_tts.py \
  /path/to/document.txt
```

---

## Updating Your API Key

If your key changes or expires:

```bash
# Remove the old key
security delete-generic-password -s "elevenlabs-tts" -a "api-key"

# Re-run the installer to set a new one
./install.sh
```

Or update it directly:
```bash
security add-generic-password -s "elevenlabs-tts" -a "api-key" -w "your-new-key"
```

---

## Troubleshooting

**Nothing happens when I trigger the shortcut**
- Make sure the Quick Action is saved and the shortcut is assigned
- Check that `elevenlabs_tts_wrapper.sh` is executable: `chmod +x ~/Devapps/elevenlabs_mac_voice/elevenlabs_tts_wrapper.sh`

**"Run install.sh first" notification**
- The venv is missing — run `./install.sh` from the project directory

**401 error / API key rejected**
- Your key may have expired or been rotated. Update it with the command above.

**Audio plays but sounds wrong**
- The voice ID is hardcoded as `TVtDNgumMv4lb9zzFzA2` in `elevenlabs_tts.py`
- Verify this matches your cloned voice in the ElevenLabs dashboard

**Error log**
- Check `/tmp/elevenlabs_tts_error.log` for the last error from the wrapper

---

## Voice & Model Config

Defaults in `elevenlabs_tts.py`:

| Setting | Value | Notes |
|---------|-------|-------|
| `VOICE_ID` | `TVtDNgumMv4lb9zzFzA2` | Your cloned voice |
| `MODEL_ID` | `eleven_turbo_v2_5` | Lowest latency, English optimized |
| `OUTPUT_FORMAT` | `mp3_44100_128` | Compatible with all paid plans |

To change the model, edit `MODEL_ID` in `elevenlabs_tts.py`. Options:
- `eleven_turbo_v2_5` — fastest, English, half credit cost (recommended)
- `eleven_multilingual_v2` — higher quality, more languages, slower
# elevenlabs_macOS_voice
