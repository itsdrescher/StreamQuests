-- Stream Quests – Minimap-Knopf

local ADDON, ns = ...
local L = ns.L
local button

local function Place()
  local angle = math.rad(ns.db.minimapAngle or 200)
  local r = (Minimap:GetWidth() / 2) + 10
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * r, math.sin(angle) * r)
end

local function OnDragUpdate()
  local mx, my = Minimap:GetCenter()
  local cx, cy = GetCursorPosition()
  local scale = Minimap:GetEffectiveScale()
  ns.db.minimapAngle = math.deg(math.atan2(cy / scale - my, cx / scale - mx)) % 360
  Place()
end

local function Click(mouse)
  if mouse == "LeftButton" and IsShiftKeyDown() then
    SlashCmdList.STREAMQUESTS("test")
  elseif mouse == "RightButton" then
    ns.ToggleOptions()
  else
    ns.ToggleLog()
  end
end

function ns.InitMinimap()
  if not Minimap then return end
  button = CreateFrame("Button", "StreamQuestsMinimapButton", Minimap)
  button:SetSize(31, 31)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(8)
  button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  button:RegisterForDrag("LeftButton")
  button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

  local bg = button:CreateTexture(nil, "BACKGROUND")
  bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
  bg:SetSize(20, 20)
  bg:SetPoint("TOPLEFT", 7, -5)

  local icon = button:CreateTexture(nil, "ARTWORK")
  icon:SetTexture("Interface\\AddOns\\StreamQuests\\icon")
  icon:SetSize(19, 19)
  icon:SetPoint("TOPLEFT", 6, -6)
  if button.CreateMaskTexture then
    local mask = button:CreateMaskTexture()
    mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(icon)
    icon:AddMaskTexture(mask)
  end

  local border = button:CreateTexture(nil, "OVERLAY")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetSize(53, 53)
  border:SetPoint("TOPLEFT")

  button:SetScript("OnClick", function(_, mouse) Click(mouse) end)
  button:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", OnDragUpdate) end)
  button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
  button:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("Stream Quests", 0.88, 0.69, 0.25)
    local st = ns.Stats()
    GameTooltip:AddLine(L.TODAY:format(st.today.done), 1, 1, 1)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.MM_LEFT, 1, 1, 1)
    GameTooltip:AddLine(L.MM_RIGHT, 1, 1, 1)
    GameTooltip:AddLine(L.MM_SHIFT, 1, 1, 1)
    GameTooltip:AddLine(L.MM_DRAG, 0.6, 0.6, 0.6)
    GameTooltip:Show()
  end)
  button:SetScript("OnLeave", function() GameTooltip:Hide() end)

  Place()
  button:SetShown(not ns.db.minimapHidden)
end

function ns.ToggleMinimap()
  if not button then return end
  ns.db.minimapHidden = not ns.db.minimapHidden
  button:SetShown(not ns.db.minimapHidden)
end

function StreamQuests_OnCompartmentClick(_, mouse) Click(mouse) end
