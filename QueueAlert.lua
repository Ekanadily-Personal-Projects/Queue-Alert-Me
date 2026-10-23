-- QueueAlert
-- Plays a custom sound when a dungeon / LFG group is ready to be accepted.
-- Updated for Midnight 12.1.5 (Interface 120105).

local ADDON_NAME = ...

-- Derived from the addon instead of hardcoded, so the alert keeps working even
-- if the addon folder is renamed (the .toc file must match the folder name).
local SOUND_FILE = "Interface\\AddOns\\" .. ADDON_NAME .. "\\alert.ogg"
local SOUND_CHANNEL = "Master" -- Master: the alert ignores the Effects volume slider

local REPLAY_GUARD = 1 -- seconds; the proposal event can fire more than once
local lastAlertAt, soundWarningShown

local function PlayAlert()
    local now = GetTime()
    if lastAlertAt and (now - lastAlertAt) < REPLAY_GUARD then
        return false
    end
    lastAlertAt = now

    -- pcall: a missing/corrupt file must never raise a Lua error on a queue pop.
    local ok, willPlay = pcall(PlaySoundFile, SOUND_FILE, SOUND_CHANNEL)
    if ok and willPlay then
        return true
    end

    -- Custom file unavailable or the channel is muted: fall back to Blizzard's
    -- ready-check sound so the alert is never silently lost.
    if SOUNDKIT and SOUNDKIT.READY_CHECK then
        PlaySound(SOUNDKIT.READY_CHECK, SOUND_CHANNEL)
    end

    if not soundWarningShown then
        soundWarningShown = true
        print("|cffffd200QueueAlert:|r could not play " .. SOUND_FILE
            .. " - check that alert.ogg is in the addon folder and that game sound is not muted.")
    end

    return false
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("LFG_PROPOSAL_SHOW")
eventFrame:SetScript("OnEvent", function(_, event)
    if event == "LFG_PROPOSAL_SHOW" then
        PlayAlert()
    end
end)

-- Plain Lua trim so the slash handler depends on no Blizzard helper globals.
local function Trim(str)
    return (str:gsub("^%s+", ""):gsub("%s+$", ""))
end

SLASH_QUEUEALERT1 = "/qa"
SLASH_QUEUEALERT2 = "/queuealert"
SlashCmdList.QUEUEALERT = function(msg)
    local command = Trim(msg or ""):lower()

    if command == "test" then
        lastAlertAt = nil -- bypass the replay guard for a manual test
        if PlayAlert() then
            print("|cffffd200QueueAlert:|r playing " .. SOUND_FILE)
        end
        return
    end

    print("|cffffd200QueueAlert:|r plays a custom alert when a dungeon / LFG group is ready.")
    print("  /qa test - play the alert now")
end
