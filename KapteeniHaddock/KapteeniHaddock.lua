local _, addon = ...

local historySize = 5
local echoTimeout = 5
local pending = {}
local history

local frame = CreateFrame("Frame")
frame:RegisterEvent("CHAT_MSG_YELL")
frame:SetScript("OnEvent", function(_, _, message, ...)
    if not history then
        return
    end

    local senderGUID = select(11, ...)
    local playerGUID = UnitGUID("player")
    if issecretvalue(message) or issecretvalue(senderGUID) or issecretvalue(playerGUID) then
        return
    end

    -- The player's chat echo confirms that the client sent this yell.
    if playerGUID and senderGUID == playerGUID and pending[message] then
        pending[message] = nil
        table.insert(history, 1, message)
        history[historySize + 1] = nil
    end
end)

SLASH_KAPTEENIHADDOCK1 = "/kapteenihaddock"
SlashCmdList.KAPTEENIHADDOCK = function()
    if C_ChatInfo.InChatMessagingLockdown() then
        print("Kapteeni Haddock: Peli rajoittaa huutamista juuri nyt.")
        return
    end

    if type(KapteeniHaddockHistory) ~= "table" then
        KapteeniHaddockHistory = {}
    end
    history = KapteeniHaddockHistory

    local excluded = {}
    for index = 1, historySize do
        local message = history[index]
        if type(message) == "string" then
            excluded[message] = true
        end
    end

    local now = GetTime()
    for message, sentAt in pairs(pending) do
        if now - sentAt >= echoTimeout then
            pending[message] = nil
        else
            excluded[message] = true
        end
    end

    local choices = {}
    for _, curse in ipairs(addon.manaukset) do
        local message = curse .. "!"
        if not excluded[message] then
            choices[#choices + 1] = message
        end
    end
    if #choices == 0 then
        return
    end

    local message = choices[math.random(#choices)]
    pending[message] = now
    -- Keep the send in the macro's keypress or click, as required for YELL.
    if not pcall(C_ChatInfo.SendChatMessage, message, "YELL") then
        pending[message] = nil
        print("Kapteeni Haddock: Huutaminen ei onnistunut.")
    end
end
