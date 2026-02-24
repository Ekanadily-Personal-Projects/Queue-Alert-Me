local f = CreateFrame("Frame")
f:RegisterEvent("LFG_PROPOSAL_SHOW")

f:SetScript("OnEvent", function()
    -- Play sound through Master channel (not Effects)
    PlaySoundFile("Interface\\AddOns\\QueueAlert\\alert.ogg", "Master")
end)