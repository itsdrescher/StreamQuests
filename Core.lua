-- Stream Quests – Kern: Einstellungen, Quest-Auswahl, Warteschlange, Statistik, Streamer.bot-Brücke, Befehle

local ADDON, ns = ...
local L = ns.L

ns.VERSION = (C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata)(ADDON, "Version") or "dev"
if ns.VERSION:find("@") then ns.VERSION = "dev" end

function ns.Print(msg) print("|cffe0b040Stream Quests:|r " .. msg) end

---------------------------------------------------------------------------
-- Einstellungen
---------------------------------------------------------------------------
local function Defaults()
  local d = {
    modes = { sport = true, give = false, fun = true, own = false },
    triggers = {},
    intensity = 1,           -- 0.5 leicht · 1 normal · 2 hart
    treadmill = false,
    giveChance = 25, giveMax = 3,
    funChance = 25,
    speak = false, sound = true, soundKey = "ready", bridge = false,
    pool = { ex = {}, give = {}, fun = {} },   -- was im Zufall dabei sein darf
    own = {},
    minimapAngle = 200, minimapHidden = false,
    logPoint = nil, cfgPoint = nil,
  }
  for _, t in ipairs(ns.TRIGGERS) do
    d.triggers[t.key] = { on = t.on, ex = t.ex, n = t.n, param = t.param }
  end
  for _, e in ipairs(ns.EXERCISES) do d.pool.ex[e.key] = { on = e.key ~= "treadmill", n = e.n } end
  for _, g in ipairs(ns.GIVEAWAY) do d.pool.give[g.id] = true end
  for _, f in ipairs(ns.FUN) do d.pool.fun[f.id] = true end
  return d
end

local function Merge(dst, src)
  for k, v in pairs(src) do
    if type(v) == "table" then
      if type(dst[k]) ~= "table" then dst[k] = {} end
      if #v == 0 then Merge(dst[k], v) end   -- Listen (eigene Aufgaben) nicht auffüllen
    elseif dst[k] == nil then
      dst[k] = v
    end
  end
end

local function Today() return date("%Y-%m-%d") end

local function Stats()
  local s = ns.db.stats
  if s.day ~= Today() then
    s.day, s.today = Today(), { done = 0, skipped = 0, deaths = 0, give = 0, ex = {} }
  end
  return s
end
ns.Stats = Stats

---------------------------------------------------------------------------
-- Quest bauen
---------------------------------------------------------------------------
local function Pick(list) return list[math.random(#list)] end

local function Amount(n)
  local v = math.floor((n or 0) * (ns.db.intensity or 1) + 0.5)
  return math.max(1, v)
end

-- Zufällige Übung aus dem Pool (Einstellungen → Aufgaben)
function ns.RandomExercise()
  local list = {}
  for _, e in ipairs(ns.EXERCISES) do
    local p = ns.db.pool.ex[e.key]
    if p and p.on and (e.key ~= "treadmill" or ns.db.treadmill) then list[#list + 1] = { key = e.key, n = p.n or e.n } end
  end
  if #list == 0 then return "pushup", 10 end
  local pick = list[math.random(#list)]
  return pick.key, pick.n
end

function ns.ExName(exKey, short)
  if exKey == "random" then return ns.L.RANDOM end
  local e = ns.EX[exKey] or ns.EX.pushup
  return ns.T(short and e.short or e)
end

function ns.PlayQuestSound()
  if not ns.db.sound or not PlaySound then return end
  local snd = ns.SOUNDS[1]
  for _, s in ipairs(ns.SOUNDS) do if s.key == ns.db.soundKey then snd = s end end
  local id = (SOUNDKIT and SOUNDKIT[snd.kit]) or snd.id
  pcall(PlaySound, id, "Master")      -- "Master": auch hörbar, wenn Effekte leise sind
end

function ns.Objective(exKey, n)
  local e = ns.EX[exKey] or ns.EX.pushup
  return ("%d %s"):format(n, ns.T(e))
end

local function SportQuest(trigger, ctx)
  local cfg = ns.db.triggers[trigger] or ns.db.triggers.death
  local exKey, n = cfg.ex, cfg.n
  if exKey == "random" then exKey, n = ns.RandomExercise() end
  if ns.db.treadmill and (trigger == "distance" or trigger == "timer") then exKey, n = "treadmill", 10 end
  n = Amount(n)
  local tpl = Pick(ns.SPORT[trigger] or ns.SPORT.test)
  local obj = ns.Objective(exKey, n)
  local text = trigger == "distance"
    and ns.T(tpl.text):format(tostring(ctx.km or cfg.param or 5), obj)
    or ns.T(tpl.text):format(obj)
  return { mode = "sport", trigger = trigger, title = ns.T(tpl.title), text = text, objective = obj, ex = exKey, n = n }
end

local function GiveawayQuest(trigger, ctx)
  local st = Stats()
  if st.today.give >= (ns.db.giveMax or 3) then return nil end
  if math.random(100) > (ns.db.giveChance or 25) and trigger ~= "test" then return nil end
  local options = {}
  for _, g in ipairs(ns.GIVEAWAY) do
    if (g.on[trigger] or trigger == "test") and ns.db.pool.give[g.id] ~= false then
      local ok = true
      if g.every and trigger == "levelup" then ok = (ctx.level or 0) % g.every == 0 end
      if g.everyDeaths then ok = trigger == "death" and st.today.deaths > 0 and st.today.deaths % g.everyDeaths == 0 end
      if ok then options[#options + 1] = g end
    end
  end
  if #options == 0 then return nil end
  local g = Pick(options)
  local text = ns.T(g.text)
  if text:find("%%d") then text = text:format(g.everyDeaths and st.today.deaths or (ctx.level or 0)) end
  return { mode = "give", trigger = trigger, title = ns.T(g.title), text = text, objective = ns.T(g.title) }
end

local function FunQuest(trigger)
  local pool = {}
  if ns.db.modes.fun then
    for _, f in ipairs(ns.FUN) do
      if ns.db.pool.fun[f.id] ~= false then pool[#pool + 1] = { kind = "fun", f = f } end
    end
  end
  if ns.db.modes.own then for _, line in ipairs(ns.db.own) do pool[#pool + 1] = { kind = "own", line = line } end end
  if #pool == 0 then return nil end
  local p = Pick(pool)
  if p.kind == "own" then
    return { mode = "own", trigger = trigger, title = L.OWN_TITLE, text = p.line, objective = p.line }
  end
  return { mode = "fun", trigger = trigger, title = ns.T(p.f.title), text = ns.T(p.f.text), objective = ns.T(p.f.title) }
end

-- Wählt eine Quest für einen Auslöser: Giveaway (falls gewürfelt) > Spaß/Eigene (falls gewürfelt) > Sport
function ns.BuildQuest(trigger, ctx)
  ctx = ctx or {}
  local m = ns.db.modes
  local q
  if m.give then q = GiveawayQuest(trigger, ctx) end
  if not q and (m.fun or m.own) and (trigger == "test" or math.random(100) <= (ns.db.funChance or 25) or not m.sport) then
    q = FunQuest(trigger)
  end
  if not q and m.sport then q = SportQuest(trigger, ctx) end
  return q
end

---------------------------------------------------------------------------
-- Warteschlange
---------------------------------------------------------------------------
ns.queue = {}
local lastFired = {}

local bridgeSeq = 0
local function Bridge(kind, q)
  if not ns.db.bridge then return end
  -- Eine Flüsterzeile an sich selbst landet im Chatlog (WoWChatLog.txt); Streamer.bot liest dort mit.
  -- Format: [SQ] Art|Nummer|Auslöser|Modus|Übung|Menge|Titel   (Art: Q = neue Quest, D = erledigt, S = übersprungen)
  bridgeSeq = bridgeSeq + 1
  local id = ("%d%d"):format(time() % 100000, bridgeSeq)
  local title = (q.title or ""):gsub("|", "/")
  local msg = ("[SQ] %s|%s|%s|%s|%s|%d|%s"):format(kind, id, q.trigger or "", q.mode or "", q.ex or "", q.n or 0, title)
  -- Im Kampf/Bosskampf sperrt WoW Nachrichten → später senden
  ns.bridgeQueue = ns.bridgeQueue or {}
  table.insert(ns.bridgeQueue, msg)
  ns.FlushBridge()
end

function ns.FlushBridge()
  local q = ns.bridgeQueue
  if not q or #q == 0 then return end
  if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then return end
  if InCombatLockdown and InCombatLockdown() then return end
  while #q > 0 do
    pcall(SendChatMessage, table.remove(q, 1), "WHISPER", nil, UnitName("player"))
  end
end

function ns.Give(trigger, ctx)
  if not ns.db then return end
  local t = ns.TRIGGER[trigger]
  if trigger ~= "test" then
    local cfg = ns.db.triggers[trigger]
    if not cfg or not cfg.on then return end
    local now = GetTime()
    if lastFired[trigger] and now - lastFired[trigger] < (t and t.cd or 10) then return end
    lastFired[trigger] = now
  end
  if trigger == "death" or trigger == "fall" then Stats().today.deaths = Stats().today.deaths + 1 end
  local q = ns.BuildQuest(trigger, ctx)
  if not q then return end
  if q.mode == "give" then Stats().today.give = Stats().today.give + 1 end
  q.t = time()
  ns.queue[#ns.queue + 1] = q
  while #ns.queue > 10 do table.remove(ns.queue, 1) end
  Bridge("Q", q)
  if ns.ShowLog then ns.ShowLog(true) end
end

function ns.Finish(done)
  local q = table.remove(ns.queue, 1)
  if not q then return end
  local st = Stats()
  if done then
    st.today.done = st.today.done + 1
    st.total.done = st.total.done + 1
    if q.ex and q.n then
      st.today.ex[q.ex] = (st.today.ex[q.ex] or 0) + q.n
      st.total.ex[q.ex] = (st.total.ex[q.ex] or 0) + q.n
    end
    if PlaySound and SOUNDKIT and ns.db.sound then PlaySound(SOUNDKIT.IG_QUEST_LIST_COMPLETE or 618) end
  else
    st.today.skipped = st.today.skipped + 1
  end
  Bridge(done and "D" or "S", q)
  if ns.ShowLog then ns.ShowLog(#ns.queue > 0) end
end

---------------------------------------------------------------------------
-- Brücke: Flüsterzeilen im eigenen Chat ausblenden, Chatlog einschalten
---------------------------------------------------------------------------
local function HideBridge(_, _, msg) return type(msg) == "string" and msg:find("^%[SQ%]") ~= nil end
if ChatFrame_AddMessageEventFilter then
  ChatFrame_AddMessageEventFilter("CHAT_MSG_WHISPER", HideBridge)
  ChatFrame_AddMessageEventFilter("CHAT_MSG_WHISPER_INFORM", HideBridge)
end

-- Chatlog nur per Klick einschalten (beim Einloggen könnte WoW das als geschützte Aktion blocken)
function ns.ApplyBridge(fromClick)
  if not ns.db.bridge then return end
  if fromClick and LoggingChat then
    pcall(LoggingChat, true)
  else
    ns.Print(ns.L.BRIDGE_HINT)
  end
end

---------------------------------------------------------------------------
-- Start und Befehle
---------------------------------------------------------------------------
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, event, name)
  if event == "ADDON_LOADED" and name == ADDON then
    StreamQuestsDB = StreamQuestsDB or {}
    StreamQuestsDB.settings = StreamQuestsDB.settings or {}
    Merge(StreamQuestsDB.settings, Defaults())
    StreamQuestsDB.stats = StreamQuestsDB.stats or { total = { done = 0, ex = {} } }
    ns.db = StreamQuestsDB.settings
    ns.db.stats = StreamQuestsDB.stats
    Stats()
  elseif event == "PLAYER_LOGIN" then
    if ns.InitTriggers then ns.InitTriggers() end
    if ns.InitLog then ns.InitLog() end
    if ns.InitMinimap then ns.InitMinimap() end
    ns.ApplyBridge(false)
    C_Timer.NewTicker(2, ns.FlushBridge)
    ns.Print(("%s %s"):format(ns.VERSION:find("^v") and ns.VERSION or ("v" .. ns.VERSION), L.LOADED))
  end
end)

local function ShowStats()
  local st = Stats()
  ns.Print(L.STATS_TODAY:format(st.today.done, st.today.skipped))
  for _, e in ipairs(ns.EXERCISES) do
    local v = st.today.ex[e.key]
    if v and v > 0 then print("   " .. ns.Objective(e.key, v)) end
  end
  ns.Print(L.STATS_TOTAL:format(st.total.done))
  for _, e in ipairs(ns.EXERCISES) do
    local v = st.total.ex[e.key]
    if v and v > 0 then print("   " .. ns.Objective(e.key, v)) end
  end
end

SLASH_STREAMQUESTS1, SLASH_STREAMQUESTS2 = "/sq", "/streamquests"
SlashCmdList.STREAMQUESTS = function(input)
  local cmd, arg = (input or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
  if cmd == "" or cmd == "log" then
    if ns.ToggleLog then ns.ToggleLog() end
  elseif cmd == "config" or cmd == "optionen" or cmd == "einstellungen" then
    if ns.ToggleOptions then ns.ToggleOptions() end
  elseif cmd == "test" then
    if arg ~= "" and ns.TRIGGER[arg] then
      local cfg = ns.db.triggers[arg]
      local was = cfg.on; cfg.on = true
      lastFired[arg] = nil
      ns.Give(arg, { level = UnitLevel("player"), km = cfg.param })
      cfg.on = was
    else
      ns.Give("test", { level = UnitLevel("player") })
    end
  elseif cmd == "stats" then
    ShowStats()
  elseif cmd == "reset" then
    ns.db.stats.day = nil; Stats(); wipe(ns.queue)
    if ns.ShowLog then ns.ShowLog(false) end
    ns.Print(L.RESET_DONE)
  elseif cmd == "minimap" then
    if ns.ToggleMinimap then ns.ToggleMinimap() end
  else
    for _, line in ipairs(L.HELP) do print(line) end
  end
end
