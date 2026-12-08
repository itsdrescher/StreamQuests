-- Stream Quests – Quest-Logbuch: Pergament-Fenster mit der aktuellen Stream-Quest

local ADDON, ns = ...
local L = ns.L

local W, H = 360, 330
local frame

local MODE_INFO = {
  sport = { label = "MODE_SPORT", reward = "REWARD_SPORT", color = { 0.15, 0.45, 0.10 } },
  give  = { label = "MODE_GIVE",  reward = "REWARD_GIVE",  color = { 0.55, 0.20, 0.60 } },
  fun   = { label = "MODE_FUN",   reward = "REWARD_FUN",   color = { 0.70, 0.35, 0.05 } },
  own   = { label = "MODE_OWN",   reward = "REWARD_OWN",   color = { 0.10, 0.30, 0.60 } },
}

---------------------------------------------------------------------------
-- Vorlesen (WoW-Sprachausgabe, falls der Client sie hat)
---------------------------------------------------------------------------
local function Speak(text)
  if not ns.db.speak or not (C_VoiceChat and C_VoiceChat.SpeakText) then return end
  local voice = 0
  if C_TTSSettings and C_TTSSettings.GetVoiceOptionID and Enum and Enum.TtsVoiceType then
    local ok, id = pcall(C_TTSSettings.GetVoiceOptionID, Enum.TtsVoiceType.Standard)
    if ok and id then voice = id end
  elseif C_VoiceChat.GetTtsVoices then
    local ok, list = pcall(C_VoiceChat.GetTtsVoices)
    if ok and list and list[1] then voice = list[1].voiceID end
  end
  local dest = Enum and Enum.VoiceTtsDestination and Enum.VoiceTtsDestination.LocalPlayback or 1
  -- Die Signatur unterscheidet sich je nach Client-Version
  if not pcall(C_VoiceChat.SpeakText, voice, text, dest, 0, 100) then
    pcall(C_VoiceChat.SpeakText, voice, text, 0, 100)
  end
end

---------------------------------------------------------------------------
-- Fenster
---------------------------------------------------------------------------
-- Kleine Schrift für Pergament: ohne Schatten (der verschwimmt auf hellem Grund), dunkel, gut lesbar
local function Crisp(fs, r, g, b, size)
  local font = (QuestFont and QuestFont.GetFont and QuestFont:GetFont()) or STANDARD_TEXT_FONT
  fs:SetFont(font, size or 12, "")
  fs:SetShadowOffset(0, 0)
  fs:SetShadowColor(0, 0, 0, 0)
  fs:SetTextColor(r, g, b)
end
local function SavePos()
  local p, _, rp, x, y = frame:GetPoint()
  ns.db.logPoint = { p, rp, x, y }
end

local function Button(text, onClick)
  local b = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  b:SetSize(110, 24)
  b:SetText(text)
  b:SetScript("OnClick", onClick)
  return b
end

function ns.InitLog()
  frame = CreateFrame("Frame", "StreamQuestsLog", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
  frame:SetSize(W, H)
  frame:SetFrameStrata("HIGH")
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); SavePos() end)
  if frame.SetBackdrop then
    frame:SetBackdrop({
      bgFile = "Interface\\Buttons\\WHITE8X8",
      edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border",
      edgeSize = 24, insets = { left = 6, right = 6, top = 6, bottom = 6 },
    })
    frame:SetBackdropColor(0.93, 0.86, 0.70, 0.97)       -- Pergament
  end
  local p = ns.db.logPoint
  if p then frame:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else frame:SetPoint("RIGHT", UIParent, "RIGHT", -60, 40) end

  -- Kopf: Questgeber-Bild + Überschrift
  frame.portrait = frame:CreateTexture(nil, "ARTWORK")
  frame.portrait:SetSize(46, 46)
  frame.portrait:SetPoint("TOPLEFT", 16, -16)
  frame.portrait:SetTexture("Interface\\AddOns\\StreamQuests\\icon")
  if frame.CreateMaskTexture then
    local mask = frame:CreateMaskTexture()
    mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(frame.portrait)
    frame.portrait:AddMaskTexture(mask)
  end

  frame.header = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  frame.header:SetPoint("TOPLEFT", frame.portrait, "TOPRIGHT", 10, -4)
  Crisp(frame.header, 0.45, 0.25, 0.05, 11)

  frame.title = frame:CreateFontString(nil, "OVERLAY", "QuestTitleFont")
  frame.title:SetPoint("TOPLEFT", frame.header, "BOTTOMLEFT", 0, -3)
  frame.title:SetPoint("RIGHT", frame, "RIGHT", -34, 0)
  frame.title:SetJustifyH("LEFT")
  frame.title:SetTextColor(0.18, 0.10, 0.02)

  frame.giver = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  frame.giver:SetPoint("TOPLEFT", frame.portrait, "BOTTOMLEFT", 0, -4)
  Crisp(frame.giver, 0.30, 0.20, 0.10, 12)
  frame.giver:SetText(L.QUESTGIVER)

  local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -4, -4)
  close:SetScript("OnClick", function() frame:Hide() end)

  -- Text
  frame.text = frame:CreateFontString(nil, "OVERLAY", "QuestFont")
  frame.text:SetPoint("TOPLEFT", frame.giver, "BOTTOMLEFT", 0, -10)
  frame.text:SetPoint("RIGHT", frame, "RIGHT", -20, 0)
  frame.text:SetJustifyH("LEFT")
  frame.text:SetTextColor(0.15, 0.09, 0.02)
  frame.text:SetSpacing(2)

  frame.objHead = frame:CreateFontString(nil, "OVERLAY", "QuestTitleFont")
  frame.objHead:SetPoint("TOPLEFT", frame.text, "BOTTOMLEFT", 0, -12)
  frame.objHead:SetTextColor(0.18, 0.10, 0.02)
  frame.objHead:SetText(L.OBJECTIVE)

  frame.obj = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  frame.obj:SetPoint("TOPLEFT", frame.objHead, "BOTTOMLEFT", 0, -4)
  frame.obj:SetPoint("RIGHT", frame, "RIGHT", -20, 0)
  frame.obj:SetJustifyH("LEFT")

  frame.rewHead = frame:CreateFontString(nil, "OVERLAY", "QuestTitleFont")
  frame.rewHead:SetPoint("TOPLEFT", frame.obj, "BOTTOMLEFT", 0, -10)
  frame.rewHead:SetTextColor(0.18, 0.10, 0.02)
  frame.rewHead:SetText(L.REWARD)

  frame.rew = frame:CreateFontString(nil, "OVERLAY", "QuestFont")
  frame.rew:SetPoint("TOPLEFT", frame.rewHead, "BOTTOMLEFT", 0, -3)
  frame.rew:SetPoint("RIGHT", frame, "RIGHT", -20, 0)
  frame.rew:SetJustifyH("LEFT")
  frame.rew:SetTextColor(0.25, 0.17, 0.08)

  -- Knöpfe und Fußzeile
  frame.done = Button(L.DONE, function() ns.Finish(true) end)
  frame.done:SetPoint("BOTTOMLEFT", 18, 40)
  frame.skip = Button(L.SKIP, function() ns.Finish(false) end)
  frame.skip:SetPoint("BOTTOMRIGHT", -18, 40)

  frame.info = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  frame.info:SetPoint("BOTTOMLEFT", 18, 70)
  frame.info:SetPoint("BOTTOMRIGHT", -18, 70)
  Crisp(frame.info, 0.25, 0.16, 0.06, 13)
  frame.info:SetJustifyH("CENTER")

  frame.brand = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  frame.brand:SetPoint("BOTTOM", 0, 16)
  Crisp(frame.brand, 0.32, 0.22, 0.10, 12)
  frame.brand:SetText(L.BRAND)

  if UISpecialFrames then table.insert(UISpecialFrames, "StreamQuestsLog") end
  frame:Hide()
end

local lastSpoken
function ns.ShowLog(open)
  if not frame then return end
  local q = ns.queue[1]
  local st = ns.Stats()
  if q then
    local info = MODE_INFO[q.mode] or MODE_INFO.sport
    frame.header:SetText(("%s · %s"):format(L.HEADER, L[info.label]))
    frame.title:SetText(q.title)
    frame.text:SetText(q.text)
    frame.obj:SetText(q.objective)
    frame.obj:SetTextColor(unpack(info.color))
    frame.rew:SetText(L[info.reward])
    frame.objHead:Show(); frame.rewHead:Show(); frame.done:Show(); frame.skip:Show()
    local waiting = #ns.queue - 1
    frame.info:SetText((waiting > 0 and (L.QUEUE:format(waiting) .. "  ·  ") or "") .. L.TODAY:format(st.today.done))
    if open then
      frame:Show()
      if lastSpoken ~= q then
        lastSpoken = q
        ns.PlayQuestSound()
        Speak(q.title .. ". " .. q.text)
      end
    end
  else
    frame.header:SetText(L.HEADER)
    frame.title:SetText("")
    frame.text:SetText(L.NONE)
    frame.obj:SetText(""); frame.rew:SetText("")
    frame.objHead:Hide(); frame.rewHead:Hide(); frame.done:Hide(); frame.skip:Hide()
    frame.info:SetText(L.TODAY:format(st.today.done))
    if not open then frame:Hide() end
  end
end

function ns.ToggleLog()
  if not frame then return end
  if frame:IsShown() then frame:Hide() else ns.ShowLog(false); frame:Show() end
end
