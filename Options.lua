-- Stream Quests – Einstellungsfenster (/sq config) mit drei Reitern: Allgemein · Auslöser · Aufgaben

local ADDON, ns = ...
local L = ns.L

local W = 500
local frame
local pages, tabs = {}, {}
local controls = {}
local function Add(c) controls[#controls + 1] = c; return c end

---------------------------------------------------------------------------
-- Bausteine
---------------------------------------------------------------------------
local function Label(parent, text, template)
  local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlightSmall")
  fs:SetText(text)
  fs:SetJustifyH("LEFT")
  return fs
end

local function Check(parent, text, get, set, width)
  local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  cb:SetSize(22, 22)
  cb.label = Label(parent, text)
  cb.label:SetPoint("LEFT", cb, "RIGHT", 2, 0)
  if width then cb.label:SetWidth(width); cb.label:SetWordWrap(false) end
  cb:SetScript("OnClick", function(self) set(self:GetChecked() and true or false) end)
  cb.Refresh = function(self) self:SetChecked(get() and true or false) end
  return Add(cb)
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
  return Add(eb)
end

local function Btn(parent, text, w, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w, 22)
  b:SetText(text)
  b:SetScript("OnClick", onClick)
  return b
end

local function Tip(widget, textFn)
  widget:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(textFn(), 1, 1, 1, true)
    GameTooltip:Show()
  end)
  widget:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

local function Page()
  local p = CreateFrame("Frame", nil, frame)
  p:SetPoint("TOPLEFT", 0, -64)
  p:SetPoint("TOPRIGHT", 0, -64)
  p:Hide()
  pages[#pages + 1] = p
  return p
end

---------------------------------------------------------------------------
-- Reiter 1: Allgemein
---------------------------------------------------------------------------
local function BuildGeneral(p)
  local y = -4
  local function Head(text) local h = Label(p, text, "GameFontNormal"); h:SetPoint("TOPLEFT", 14, y); y = y - 20 end

  Head(L.CFG_MODES)
  local x = 14
  for _, m in ipairs({ { "sport", L.MODE_SPORT }, { "give", L.MODE_GIVE }, { "fun", L.MODE_FUN }, { "own", L.MODE_OWN } }) do
    local cb = Check(p, m[2], function() return ns.db.modes[m[1]] end, function(v) ns.db.modes[m[1]] = v end)
    cb:SetPoint("TOPLEFT", x, y)
    x = x + 116
  end
  y = y - 28

  local il = Label(p, L.CFG_INTENSITY .. ":")
  il:SetPoint("TOPLEFT", 18, y - 4)
  local ix, ib = 90, {}
  for _, opt in ipairs({ { 0.5, L.EASY }, { 1, L.NORMAL }, { 2, L.HARD } }) do
    local b = Btn(p, opt[2], 74, function() ns.db.intensity = opt[1]; ns.RefreshOptions() end)
    b:SetPoint("TOPLEFT", ix, y)
    b.value = opt[1]
    ib[#ib + 1] = b
    ix = ix + 78
  end
  Add({ Refresh = function() for _, b in ipairs(ib) do b:SetAlpha(b.value == ns.db.intensity and 1 or 0.4) end end })
  y = y - 28

  local tm = Check(p, L.CFG_TREADMILL, function() return ns.db.treadmill end, function(v) ns.db.treadmill = v end, W - 60)
  tm:SetPoint("TOPLEFT", 14, y)
  y = y - 32

  -- Chancen
  local gl = Label(p, "")
  gl:SetPoint("TOPLEFT", 18, y - 3)
  local gChance = NumBox(p, 30, function() return ns.db.giveChance end, function(v) ns.db.giveChance = math.min(100, math.floor(v)); ns.RefreshOptions() end)
  local gMax = NumBox(p, 26, function() return ns.db.giveMax end, function(v) ns.db.giveMax = math.floor(v); ns.RefreshOptions() end)
  gChance:SetPoint("TOPLEFT", W - 96, y)
  gMax:SetPoint("LEFT", gChance, "RIGHT", 10, 0)
  Add({ Refresh = function() gl:SetText(L.CFG_GIVE_CHANCE:format(ns.db.giveChance, ns.db.giveMax)) end })
  y = y - 24
  local fl = Label(p, "")
  fl:SetPoint("TOPLEFT", 18, y - 3)
  local fChance = NumBox(p, 30, function() return ns.db.funChance end, function(v) ns.db.funChance = math.min(100, math.floor(v)); ns.RefreshOptions() end)
  fChance:SetPoint("TOPLEFT", W - 96, y)
  Add({ Refresh = function() fl:SetText(L.CFG_FUN_CHANCE:format(ns.db.funChance)) end })
  y = y - 32

  -- Ton mit Auswahl
  local snd = Check(p, L.CFG_SOUND, function() return ns.db.sound end, function(v) ns.db.sound = v end, 220)
  snd:SetPoint("TOPLEFT", 14, y)
  local function Preview() local was = ns.db.sound; ns.db.sound = true; ns.PlayQuestSound(); ns.db.sound = was end
  local pick = Btn(p, "", 150, function()
    local idx = 1
    for i, s in ipairs(ns.SOUNDS) do if s.key == ns.db.soundKey then idx = i end end
    ns.db.soundKey = ns.SOUNDS[idx % #ns.SOUNDS + 1].key
    ns.RefreshOptions()
    Preview()
  end)
  pick:SetPoint("TOPLEFT", 270, y)
  local test = Btn(p, L.SOUND_TEST, 70, Preview)
  test:SetPoint("LEFT", pick, "RIGHT", 4, 0)
  Add({ Refresh = function()
    for _, s in ipairs(ns.SOUNDS) do if s.key == ns.db.soundKey then pick:SetText(ns.T(s)) end end
  end })
  y = y - 26

  local speak = Check(p, L.CFG_SPEAK, function() return ns.db.speak end, function(v) ns.db.speak = v end, W - 60)
  speak:SetPoint("TOPLEFT", 14, y)
  y = y - 24
  local bridge = Check(p, L.CFG_BRIDGE, function() return ns.db.bridge end, function(v) ns.db.bridge = v; ns.ApplyBridge(true) end, W - 60)
  bridge:SetPoint("TOPLEFT", 14, y)
  y = y - 36

  local tq = Btn(p, L.CFG_TEST, 130, function() SlashCmdList.STREAMQUESTS("test") end)
  tq:SetPoint("TOPLEFT", 14, y)
  local rs = Btn(p, L.CFG_RESET, 160, function() SlashCmdList.STREAMQUESTS("reset") end)
  rs:SetPoint("LEFT", tq, "RIGHT", 8, 0)
  y = y - 30
  p.height = -y
end

---------------------------------------------------------------------------
-- Reiter 2: Auslöser
---------------------------------------------------------------------------
local function BuildTriggers(p)
  local y = -4
  local hint = Label(p, L.CFG_SPORT_HINT, "GameFontDisableSmall")
  hint:SetPoint("TOPLEFT", 18, y)
  hint:SetWidth(W - 36)
  y = y - 30
  for _, t in ipairs(ns.TRIGGERS) do
    local key = t.key
    local cfg = function() return ns.db.triggers[key] end
    local cb = Check(p, L["T_" .. key], function() return cfg().on end, function(v) cfg().on = v end, 170)
    cb:SetPoint("TOPLEFT", 14, y)

    local amount = NumBox(p, 34, function() return cfg().n end, function(v) cfg().n = math.floor(v) end)
    amount:SetPoint("TOPLEFT", 214, y - 2)

    local exBtn = Btn(p, "", 150, function()
      -- Reihenfolge: Zufall → alle Übungen → Zufall …
      local cur = cfg().ex
      local order = { "random" }
      for _, e in ipairs(ns.EXERCISES) do
        if e.key ~= "treadmill" or ns.db.treadmill then order[#order + 1] = e.key end
      end
      local idx = 1
      for i, k in ipairs(order) do if k == cur then idx = i end end
      cfg().ex = order[idx % #order + 1]
      ns.RefreshOptions()
    end)
    exBtn:SetPoint("LEFT", amount, "RIGHT", 6, 0)
    Tip(exBtn, function()
      local k = cfg().ex
      if k == "random" then return L.RANDOM_TIP end
      return ns.Objective(k, cfg().n)
    end)
    Add({ Refresh = function()
      local k = cfg().ex
      exBtn:SetText(k == "random" and ("|cffffd100" .. L.RANDOM .. "|r") or ns.ExName(k, true))
      amount:SetAlpha(k == "random" and 0.35 or 1)    -- bei Zufall gilt die Menge aus dem Pool
    end })

    if t.param then
      local fmt = key == "distance" and L.CFG_EVERY_KM or key == "quests" and L.CFG_EVERY_Q or L.CFG_EVERY_MIN
      local pre, post = fmt:match("^(.-)%%s(.*)$")
      local lp = Label(p, pre or "", "GameFontDisableSmall")
      lp:SetPoint("LEFT", exBtn, "RIGHT", 6, 0)
      local box = NumBox(p, 28, function() return cfg().param end, function(v) cfg().param = v end)
      box:SetPoint("LEFT", lp, "RIGHT", 6, 0)
      local lq = Label(p, post or "", "GameFontDisableSmall")
      lq:SetPoint("LEFT", box, "RIGHT", 2, 0)
    end
    y = y - 23
  end
  y = y - 8
  local all = Btn(p, L.ALL_RANDOM, 180, function()
    for _, t in ipairs(ns.TRIGGERS) do ns.db.triggers[t.key].ex = "random" end
    ns.RefreshOptions()
  end)
  all:SetPoint("TOPLEFT", 14, y)
  y = y - 30
  p.height = -y
end

---------------------------------------------------------------------------
-- Reiter 3: Aufgaben (was im Zufall dabei sein darf)
---------------------------------------------------------------------------
local function BuildPool(p)
  local y = -4
  local function Head(text) local h = Label(p, text, "GameFontNormal"); h:SetPoint("TOPLEFT", 14, y); y = y - 20 end

  Head(L.POOL_EX)
  for i, e in ipairs(ns.EXERCISES) do
    local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
    local px, py = 14 + col * 240, y - row * 23
    local entry = function() return ns.db.pool.ex[e.key] end
    local cb = Check(p, ns.ExName(e.key, true), function() return entry().on end, function(v) entry().on = v end, 140)
    cb:SetPoint("TOPLEFT", px, py)
    local nb = NumBox(p, 34, function() return entry().n end, function(v) entry().n = math.floor(v) end)
    nb:SetPoint("TOPLEFT", px + 172, py - 2)
  end
  y = y - math.ceil(#ns.EXERCISES / 2) * 23 - 10

  Head(L.POOL_GIVE)
  for i, g in ipairs(ns.GIVEAWAY) do
    local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
    local cb = Check(p, ns.T(g.label), function() return ns.db.pool.give[g.id] ~= false end, function(v) ns.db.pool.give[g.id] = v end, 210)
    cb:SetPoint("TOPLEFT", 14 + col * 240, y - row * 23)
    Tip(cb, function() return (ns.T(g.text):gsub("%%d", "X")) end)
  end
  y = y - math.ceil(#ns.GIVEAWAY / 2) * 23 - 10

  Head(L.POOL_FUN)
  for i, f in ipairs(ns.FUN) do
    local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
    local cb = Check(p, ns.T(f.title), function() return ns.db.pool.fun[f.id] ~= false end, function(v) ns.db.pool.fun[f.id] = v end, 210)
    cb:SetPoint("TOPLEFT", 14 + col * 240, y - row * 23)
    Tip(cb, function() return ns.T(f.text) end)
  end
  y = y - math.ceil(#ns.FUN / 2) * 23 - 10

  Head(L.CFG_OWN)
  local box = CreateFrame("Frame", nil, p, BackdropTemplateMixin and "BackdropTemplate" or nil)
  box:SetPoint("TOPLEFT", 14, y)
  box:SetSize(W - 28, 70)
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
  y = y - 80
  p.height = -y
end

---------------------------------------------------------------------------
-- Fenster
---------------------------------------------------------------------------
local function ShowPage(i)
  for k, p in ipairs(pages) do p:SetShown(k == i) end
  for k, t in ipairs(tabs) do t:SetAlpha(k == i and 1 or 0.5) end
  local h = pages[i].height or 300
  pages[i]:SetHeight(h)
  frame:SetHeight(64 + h + 26)
  ns.db.cfgTab = i
end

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
  local pt = ns.db.cfgPoint
  if pt then frame:SetPoint(pt[1], UIParent, pt[2], pt[3], pt[4]) else frame:SetPoint("CENTER") end
  if UISpecialFrames then table.insert(UISpecialFrames, "StreamQuestsOptions") end

  local title = Label(frame, L.CFG_TITLE, "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 14, -12)
  local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", 2, 2)

  local names = { L.TAB_GENERAL, L.TAB_TRIGGERS, L.TAB_POOL }
  for i, n in ipairs(names) do
    local t = Btn(frame, n, 120, function() ShowPage(i) end)
    t:SetPoint("TOPLEFT", 14 + (i - 1) * 124, -36)
    tabs[i] = t
  end

  BuildGeneral(Page())
  BuildTriggers(Page())
  BuildPool(Page())

  local brand = Label(frame, L.BRAND, "GameFontDisableSmall")
  brand:SetPoint("BOTTOMLEFT", 14, 10)
  frame:Hide()
end

function ns.RefreshOptions()
  if not frame then return end
  for _, c in ipairs(controls) do c:Refresh() end
end

function ns.ToggleOptions()
  if not frame then Build() end
  if frame:IsShown() then frame:Hide() else
    ns.RefreshOptions()
    ShowPage(ns.db.cfgTab or 1)
    frame:Show()
  end
end
