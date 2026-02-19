-- ElevenLabs TTS Service for macOS
-- Paste into an Automator Quick Action → Run AppleScript
-- Workflow receives: text — in: any application

on run {input, parameters}
    set theText to input as text
    
    -- Bail silently if nothing selected
    if theText is "" then return input
    
    set wrapperScript to (POSIX path of (path to home folder)) & "Devapps/elevenlabs_mac_voice/elevenlabs_tts_wrapper.sh"
    
    -- Ensure executable
    do shell script "chmod +x " & quoted form of wrapperScript
    
    -- Run TTS
    try
        do shell script quoted form of wrapperScript & " " & quoted form of theText
    on error errMsg
        display notification errMsg with title "ElevenLabs TTS Error"
    end try
    
    return input
end run
