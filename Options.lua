-- Stream Quests – Einstellungsfenster (/sq config)

local ADDON, ns = ...
local L = ns.L

local W = 480
local frame

local function Label(parent, text, template)
  local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlightSmall")
  fs:SetText(text)
  fs:SetJustifyH("LEFT")
  return fs
end

local function Check(parent, text, get, set)
  local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  cb:SetSize(22, 22)
  cb.label = Label(parent, text)
  cb.label:SetPoint("LEFT", cb, "RIGHT", 2, 0)
  cb:SetScript("OnClick", function(self) set(self:GetChecked() and true or false) end)
  cb.Refresh = function(self) self:SetChecked(get()) end
  return cb
end

local function NumBox(parent, width, get, set)
  local eb = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
  eb:SetSize(width, 18)
  eb:SetAutoFocus(false)
  eb:SetJustifyH("CENTER")
  eb:SetMaxLetters(4)
  eb:SetScript("OnEnterPressed", eb.ClearFocus)
  eb:SetScript("OnEscapePressed", eb.ClearFocus)
  eb:SetScript("OnTextChanged", function(self, user)
    if not user then return end
    local v = tonumber((self:GetText():gsub(",", ".")))
    if v and v > 0 then set(v) end
  end)
  eb.Refresh = function(self) self:SetText(tostring(get() or "")) end
  return eb
end

local controls = {}
local function Add(c) controls[#controls + 1] = c; return c end

local function Build()
  frame = CreateFrame("Frame", "StreamQuestsOptions", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
  frame:SetWidth(W)
  frame:SetFrameStrata("DIALOG")
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint(); ns.db.cfgPoint = { p, rp, x, y }
  end)
  if frame.SetBackdrop then
    frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 2 })
    frame:SetBackdropColor(0.05, 0.05, 0.07, 0.96)
    frame:SetBackdropBorderColor(0.88, 0.69, 0.25, 0.9)
  end
  local p = ns.db.cfgPoint
  if p then frame:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else frame:SetPoint("CENTER") end
  if UISpecialFrames then table.insert(UISpecialFrames, "StreamQuestsOptions") end

  local title = Label(frame, L.CFG_TITLE, "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 14, -12)
  local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", 2, 2)

  local y = -40
  local function Head(text)
    local h = Label(frame, text, "GameFontNormal")
    h:SetPoint("TOPLEFT", 14, y)
    y = y - 20
  end

  -- Modi
  Head(L.CFG_MODES)
  local x = 14
  for _, m in ipairs({ { "sport", L.MODE_SPORT }, { "give", L.MODE_GIVE }, { "fun", L.MODE_FUN }, { "own", L.MODE_OWN } }) do
    local cb = Add(Check(frame, m[2], function() return ns.db.modes[m[1]] end, function(v) ns.db.modes[m[1]] = v end))
    cb:SetPoint("TOPLEFT", x, y)
    x = x + 112
  end
  y = y - 26

  -- Stärke
  local il = Label(frame, L.CFG_INTENSITY .. ":")
  il:SetPoint("TOPLEFT", 18, y - 4)
  local ix = 80
  local intensityButtons = {}
  for _, opt in ipairs({ { 0.5, L.EASY }, { 1, L.NORMAL }, { 2, L.HARD } }) do
    local b = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    b:SetSize(70, 20)
    b:SetPoint("TOPLEFT", ix, y)
    b:SetText(opt[2])
    b:SetScript("OnClick", function() ns.db.intensity = opt[1]; ns.RefreshOptions() end)
    b.value = opt[1]
    intensityButtons[#intensityButtons + 1] = b
    ix = ix + 74
  end
  Add({ Refresh = function()
    for _, b in ipairs(intensityButtons) do b:SetAlpha(b.value == ns.db.intensity and 1 or 0.45) end
  end })
  y = y - 26

  local tm = Add(Check(frame, L.CFG_TREADMILL, function() return ns.db.treadmill end, function(v) ns.db.treadmill = v end))
  tm:SetPoint("TOPLEFT", 14, y)
  tm.label:SetWidth(W - 60)
  y = y - 28

  -- Auslöser
  Head(L.CFG_TRIGGERS)
  local hint = Label(frame, L.CFG_SPORT_HINT, "GameFontDisableSmall")
  hint:SetPoint("TOPLEFT", 18, y)
  y = y - 16
  for _, t in ipairs(ns.TRIGGERS) do
    local key = t.key
    local cfg = function() return ns.db.triggers[key] end
    local cb = Add(Check(frame, L["T_" .. key], function() return cfg().on end, function(v) cfg().on = v end))
    cb:SetPoint("TOPLEFT", 14, y)
    cb.label:SetWidth(180)
    cb.label:SetWordWrap(false)

    local amount = Add(NumBox(frame, 34, function() return cfg().n end, function(v) cfg().n = math.floor(v) end))
    amount:SetPoint("TOPLEFT", 222, y - 2)

    local exBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    exBtn:SetSize(120, 20)
    exBtn:SetPoint("LEFT", amount, "RIGHT", 6, 0)
    exBtn:SetScript("OnClick", function()
      local cur = ns.EX[cfg().ex] or ns.EX.pushup
      local nxt = ns.EXERCISES[cur.index % #ns.EXERCISES + 1]
      if nxt.key == "treadmill" and not ns.db.treadmill then nxt = ns.EXERCISES[nxt.index % #ns.EXERCISES + 1] end
      cfg().ex = nxt.key
      ns.RefreshOptions()
    end)
    Add({ Refresh = function()
      local e = ns.EX[cfg().ex] or ns.EX.pushup
      exBtn:SetText(ns.T(e))
      if exBtn:GetFontString() then exBtn:GetFontString():SetWidth(112); exBtn:GetFontString():SetWordWrap(false) end
    end })

    if t.param then
      local fmt = key == "distance" and L.CFG_EVERY_KM or key == "quests" and L.CFG_EVERY_Q or L.CFG_EVERY_MIN
      local pre, post = fmt:match("^(.-)%%s(.*)$")
      local box = Add(NumBox(frame, 28, function() return cfg().param end, function(v) cfg().param = v end))
      local lp = Label(frame, pre or "", "GameFontDisableSmall")
      lp:SetPoint("LEFT", exBtn, "RIGHT", 6, 0)
      box:SetPoint("LEFT", lp, "RIGHT", 6, 0)
      local lq = Label(frame, post or "", "GameFontDisableSmall")
      lq:SetPoint("LEFT", box, "RIGHT", 2, 0)
    end
    y = y - 22
  end
  y = y - 8

  -- Giveaway- und Spaß-Chance
  local gl = Label(frame, "")
  gl:SetPoint("TOPLEFT", 18, y - 3)
  local gChance = Add(NumBox(frame, 30, function() return ns.db.giveChance end, function(v) ns.db.giveChance = math.min(100, math.floor(v)); ns.RefreshOptions() end))
  local gMax = Add(NumBox(frame, 26, function() return ns.db.giveMax end, function(v) ns.db.giveMax = math.floor(v); ns.RefreshOptions() end))
  gChance:SetPoint("TOPLEFT", W - 96, y)
  gMax:SetPoint("LEFT", gChance, "RIGHT", 10, 0)
  Add({ Refresh = function() gl:SetText(L.CFG_GIVE_CHANCE:format(ns.db.giveChance, ns.db.giveMax)) end })
  y = y - 22
  local fl = Label(frame, "")
  fl:SetPoint("TOPLEFT", 18, y - 3)
  local fChance = Add(NumBox(frame, 30, function() return ns.db.funChance end, function(v) ns.db.funChance = math.min(100, math.floor(v)); ns.RefreshOptions() end))
  fChance:SetPoint("TOPLEFT", W - 96, y)
  Add({ Refresh = function() fl:SetText(L.CFG_FUN_CHANCE:format(ns.db.funChance)) end })
  y = y - 26

  -- Vorlesen, Ton, Streamer.bot
  for _, o in ipairs({ { "speak", L.CFG_SPEAK }, { "sound", L.CFG_SOUND }, { "bridge", L.CFG_BRIDGE } }) do
    local cb = Add(Check(frame, o[2], function() return ns.db[o[1]] end, function(v)
      ns.db[o[1]] = v
      if o[1] == "bridge" then ns.ApplyBridge(true) end
    end))
    cb:SetPoint("TOPLEFT", 14, y)
    cb.label:SetWidth(W - 60)
    y = y - 22
  end
  y = y - 6

  -- Eigene Aufgaben
  local ol = Label(frame, L.CFG_OWN, "GameFontNormal")
  ol:SetPoint("TOPLEFT", 14, y)
  y = y - 18
  local box = CreateFrame("Frame", nil, frame, BackdropTemplateMixin and "BackdropTemplate" or nil)
  box:SetPoint("TOPLEFT", 14, y)
  box:SetSize(W - 28, 74)
  if box.SetBackdrop then
    box:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    box:SetBackdropColor(0, 0, 0, 0.5)
    box:SetBackdropBorderColor(0.4, 0.4, 0.4, 0.8)
  end
  local scroll = CreateFrame("ScrollFrame", nil, box, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 6, -6)
  scroll:SetPoint("BOTTOMRIGHT", -26, 6)
  local edit = CreateFrame("EditBox", nil, scroll)
  edit:SetMultiLine(true)
  edit:SetAutoFocus(false)
  edit:SetFontObject(ChatFontNormal)
  edit:SetWidth(W - 70)
  edit:SetScript("OnEscapePressed", edit.ClearFocus)
  edit:SetScript("OnTextChanged", function(self, user)
    if not user then return end
    local list = {}
    for raw in (self:GetText() .. "\n"):gmatch("(.-)\n") do
      local line = raw:gsub("^%s+", ""):gsub("%s+$", "")
      if line ~= "" then list[#list + 1] = line end
    end
    ns.db.own = list
  end)
  scroll:SetScrollChild(edit)
  box:SetScript("OnMouseDown", function() edit:SetFocus() end)
  Add({ Refresh = function() edit:SetText(table.concat(ns.db.own or {}, "\n")) end })
  y = y - 84

  -- Knöpfe
  local test = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  test:SetSize(130, 22)
  test:SetPoint("TOPLEFT", 14, y)
  test:SetText(L.CFG_TEST)
  test:SetScript("OnClick", function() SlashCmdList.STREAMQUESTS("test") end)
  local reset = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  reset:SetSize(150, 22)
  reset:SetPoint("LEFT", test, "RIGHT", 8, 0)
  reset:SetText(L.CFG_RESET)
  reset:SetScript("OnClick", function() SlashCmdList.STREAMQUESTS("reset") end)
  y = y - 30

  local brand = Label(frame, L.BRAND, "GameFontDisableSmall")
  brand:SetPoint("TOPLEFT", 14, y)
  frame:SetHeight(-y + 22)
  frame:Hide()
end

function ns.RefreshOptions()
  if not frame then return end
  for _, c in ipairs(controls) do c:Refresh() end
end

function ns.ToggleOptions()
  if not frame then Build() end
  if frame:IsShown() then frame:Hide() else ns.RefreshOptions(); frame:Show() end
end
