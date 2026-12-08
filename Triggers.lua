-- Stream Quests – Auslöser: erkennt im Spiel die Momente, aus denen eine Quest wird

local ADDON, ns = ...

local YARD_M = 0.9144
local function IsSecret(v) return issecretvalue and issecretvalue(v) or false end

---------------------------------------------------------------------------
-- Strecke (Position in Welt-Koordinaten, Yards)
---------------------------------------------------------------------------
local function MyWorldPos()
  if not (C_Map and C_Map.GetBestMapForUnit) then return end
  local ok, mapID = pcall(C_Map.GetBestMapForUnit, "player")
  if not ok or not mapID or IsSecret(mapID) then return end
  local ok2, pos = pcall(C_Map.GetPlayerMapPosition, mapID, "player")
  if not ok2 or not pos then return end
  local ok3, cont, world = pcall(C_Map.GetWorldPosFromMapPos, mapID, pos)
  if not ok3 or not world then return end
  local x, y = world:GetXY()
  if not x or IsSecret(x) then return end
  return cont, x, y
end

local last, walked = nil, 0
local function SampleDistance()
  local cfg = ns.db.triggers.distance
  local cont, x, y = MyWorldPos()
  if not cont then last = nil; return end
  local now = GetTime()
  if last and last.cont == cont then
    local dx, dy = x - last.x, y - last.y
    local d, dt = math.sqrt(dx * dx + dy * dy), now - last.t
    -- nur zu Fuß: kein Reittier, keine Flugroute, kein Teleport
    if d > 0.05 and dt > 0 and d / dt <= 12 and not (IsMounted and IsMounted()) and not (UnitOnTaxi and UnitOnTaxi("player")) then
      walked = walked + d
      local stepKm = math.max(0.5, tonumber(cfg.param) or 5)
      if walked * YARD_M / 1000 >= stepKm then
        walked = 0
        ns.Give("distance", { km = stepKm })
      end
    end
  end
  last = { cont = cont, x = x, y = y, t = now }
end

---------------------------------------------------------------------------
-- Knapp überlebt, Tod durch Fallen
---------------------------------------------------------------------------
local lowSince, lastFall = nil, 0

local function CheckHealth()
  if UnitIsDeadOrGhost("player") then lowSince = nil; return end
  local ok, hp, max = pcall(function() return UnitHealth("player"), UnitHealthMax("player") end)
  if not ok or not hp or not max or IsSecret(hp) or IsSecret(max) or max == 0 then return end
  local pct = hp / max
  if pct < 0.10 and pct > 0 then
    lowSince = lowSince or GetTime()
  elseif lowSince and pct > 0.30 then
    -- war unter 10 % und hat sich erholt → knapp überlebt
    lowSince = nil
    ns.Give("neardeath")
  end
end

local function OnCombatLog()
  if not CombatLogGetCurrentEventInfo then return end
  local ok, _, sub, _, _, _, _, _, destGUID, _, _, _, envType = pcall(CombatLogGetCurrentEventInfo)
  if ok and sub == "ENVIRONMENTAL_DAMAGE" and destGUID == UnitGUID("player") and envType == "FALLING" then
    lastFall = GetTime()
  end
end

local function OnDeath()
  lowSince = nil
  if GetTime() - lastFall < 3 then ns.Give("fall") else ns.Give("death") end
  C_Timer.After(1, function()
    -- Wipe: alle in der Gruppe tot
    if not IsInGroup() or IsInRaid() then return end
    for i = 1, GetNumSubgroupMembers() do
      local u = "party" .. i
      if UnitExists(u) and not UnitIsDeadOrGhost(u) then return end
    end
    ns.Give("wipe")
  end)
end

---------------------------------------------------------------------------
-- Beute: epische (lila) und seltene (blaue) Gegenstände, die man selbst bekommt
---------------------------------------------------------------------------
local LOOT_SELF = {}
local function ToPattern(fmt)
  if not fmt then return nil end
  fmt = fmt:gsub("%%%d%$([sd])", "%%%1")
  local p = fmt:gsub("([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1")
  return "^" .. p:gsub("%%s", "(.+)"):gsub("%%d", "(%%d+)") .. "$"
end
for _, g in ipairs({ "LOOT_ITEM_SELF", "LOOT_ITEM_SELF_MULTIPLE", "LOOT_ITEM_PUSHED_SELF", "LOOT_ITEM_PUSHED_SELF_MULTIPLE" }) do
  if _G[g] then LOOT_SELF[#LOOT_SELF + 1] = ToPattern(_G[g]) end
end

local function OnLoot(msg)
  if type(msg) ~= "string" or IsSecret(msg) then return end
  local mine = false
  for _, p in ipairs(LOOT_SELF) do if msg:match(p) then mine = true break end end
  if not mine then return end
  local link = msg:match("|Hitem:[^|]+|h[^|]*|h")
  local color = msg:match("|c(%x%x%x%x%x%x%x%x)|Hitem")
  local quality
  if link and C_Item and C_Item.GetItemQualityByID then
    local ok, q = pcall(C_Item.GetItemQualityByID, link); if ok then quality = q end
  end
  if not quality and color then
    color = color:lower()
    if color == "ffa335ee" then quality = 4 elseif color == "ff0070dd" then quality = 3 elseif color == "ffff8000" then quality = 5 end
  end
  if quality and quality >= 4 then ns.Give("epic") elseif quality == 3 then ns.Give("rare") end
end

---------------------------------------------------------------------------
-- Boss besiegt, Quests abgegeben, Timer
---------------------------------------------------------------------------
local turnedIn = 0
local timerStart

local function OnTick()
  local cfg = ns.db.triggers.timer
  if not cfg.on then timerStart = nil; return end
  timerStart = timerStart or GetTime()
  if GetTime() - timerStart >= math.max(5, tonumber(cfg.param) or 30) * 60 then
    timerStart = GetTime()
    ns.Give("timer")
  end
end

---------------------------------------------------------------------------
-- Start
---------------------------------------------------------------------------
function ns.InitTriggers()
  local f = CreateFrame("Frame")
  for _, e in ipairs({ "PLAYER_DEAD", "PLAYER_LEVEL_UP", "UNIT_HEALTH", "CHAT_MSG_LOOT",
                       "ENCOUNTER_END", "QUEST_TURNED_IN", "COMBAT_LOG_EVENT_UNFILTERED" }) do
    pcall(f.RegisterEvent, f, e)
  end
  f:SetScript("OnEvent", function(_, event, a, b, c, d, e)
    if event == "PLAYER_DEAD" then
      OnDeath()
    elseif event == "PLAYER_LEVEL_UP" then
      ns.Give("levelup", { level = a })
    elseif event == "UNIT_HEALTH" then
      if a == "player" then CheckHealth() end
    elseif event == "CHAT_MSG_LOOT" then
      pcall(OnLoot, a)
    elseif event == "ENCOUNTER_END" then
      if e == 1 then ns.Give("boss") end              -- encounterID, name, difficulty, groupSize, success
    elseif event == "QUEST_TURNED_IN" then
      turnedIn = turnedIn + 1
      if turnedIn >= math.max(1, tonumber(ns.db.triggers.quests.param) or 10) then
        turnedIn = 0
        ns.Give("quests")
      end
    elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
      OnCombatLog()
    end
  end)
  C_Timer.NewTicker(1, SampleDistance)
  C_Timer.NewTicker(15, OnTick)
end
