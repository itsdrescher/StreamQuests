-- Stream Quests – Texte (Englisch als Standard, Deutsch für deutsche Clients)

local ADDON, ns = ...
ns.IS_DE = (GetLocale() == "deDE")

local L = {
  BRAND        = "Stream Quests by itsdrescher · twitch.tv/itsdrescher_",
  QUESTGIVER   = "Quest giver: Drescher",
  HEADER       = "STREAM QUEST",
  OBJECTIVE    = "Objective",
  REWARD       = "Reward",
  REWARD_SPORT = "Respect from chat · one step closer to your goal",
  REWARD_GIVE  = "A happy community",
  REWARD_FUN   = "Clip-worthy moment",
  REWARD_OWN   = "Your own rules",
  DONE         = "Done",
  SKIP         = "Skip",
  QUEUE        = "%d more waiting",
  TODAY        = "Today: %d quests done",
  NONE         = "No open quest. Die, level up or find loot – the next quest is on its way.",
  LOADED       = "loaded – |cffffffff/sq|r quest log, |cffffffff/sq config|r settings.",
  -- Modi
  MODE_SPORT   = "Sport",
  MODE_GIVE    = "Giveaway",
  MODE_FUN     = "Fun",
  MODE_OWN     = "Own tasks",
  OWN_TITLE    = "Your Own Rule",
  -- Auslöser
  T_death      = "Death",
  T_fall       = "Death by falling",
  T_levelup    = "Level up",
  T_distance   = "Distance walked",
  T_neardeath  = "Barely survived (under 10% health)",
  T_epic       = "Epic loot",
  T_rare       = "Rare loot",
  T_wipe       = "Group wipe",
  T_boss       = "Boss killed",
  T_quests     = "Quests turned in",
  T_timer      = "Every few minutes",
  T_test       = "Test",
  -- Einstellungen
  CFG_TITLE    = "Stream Quests – Settings",
  CFG_MODES    = "Modes",
  CFG_TRIGGERS = "Triggers",
  CFG_SPORT_HINT = "Amount and exercise per trigger – click the exercise to change it (\"Random\" draws from your pool):",
  CFG_EVERY_KM = "every %s km",
  CFG_EVERY_Q  = "every %s quests",
  CFG_EVERY_MIN = "every %s min",
  CFG_TREADMILL = "I have a treadmill / walking pad (distance and timer give treadmill quests)",
  CFG_INTENSITY = "Intensity",
  CFG_GIVE_CHANCE = "Giveaway chance per trigger: %d%% · max. %d per day",
  CFG_FUN_CHANCE = "Fun/own task chance per trigger: %d%%",
  CFG_SPEAK    = "Read quests aloud (WoW text-to-speech)",
  CFG_SOUND    = "Sound when a quest appears",
  CFG_BRIDGE   = "Streamer.bot bridge (writes quests to the chat log, see README)",
  CFG_OWN      = "Own tasks – one per line:",
  CFG_TEST     = "Test quest",
  CFG_RESET    = "Reset today",
  EASY = "easy", NORMAL = "normal", HARD = "hard",
  -- Befehle
  HELP = {
    "|cffffffff/sq|r – quest log",
    "|cffffffff/sq config|r – settings",
    "|cffffffff/sq test|r [death|levelup|distance|neardeath|epic|wipe|boss] – test quest",
    "|cffffffff/sq stats|r – today and all-time",
    "|cffffffff/sq reset|r – reset today's counters (new stream)",
    "|cffffffff/sq minimap|r – minimap button on/off",
  },
  STATS_TODAY  = "Today: %d done · %d skipped",
  STATS_TOTAL  = "All-time: %d done",
  RESET_DONE   = "Today's counters reset – have a good stream!",
  MM_LEFT      = "Left-click: quest log",
  MM_RIGHT     = "Right-click: settings",
  MM_SHIFT     = "Shift-click: test quest",
  MM_DRAG      = "Drag: move button",
  RANDOM       = "Random",
  TAB_GENERAL  = "General",
  TAB_TRIGGERS = "Triggers",
  TAB_POOL     = "Tasks",
  POOL_EX      = "Exercises in the random pool (amount when drawn):",
  POOL_GIVE    = "Giveaway tasks:",
  POOL_FUN     = "Fun tasks:",
  ALL_RANDOM   = "All triggers: random",
  SOUND_PICK   = "Sound:",
  SOUND_TEST   = "Play",
  RANDOM_TIP   = "Draws a random exercise from your pool (tab \"Tasks\").",
  BRIDGE_HINT  = "Streamer.bot bridge is on – type |cffffffff/chatlog|r once so WoW writes the chat log.",
}

if ns.IS_DE then
  L.QUESTGIVER = "Questgeber: Drescher"
  L.HEADER     = "STREAM-QUEST"
  L.OBJECTIVE  = "Ziel"
  L.REWARD     = "Belohnung"
  L.REWARD_SPORT = "Respekt vom Chat · ein Schritt näher an dein Ziel"
  L.REWARD_GIVE = "Eine glückliche Community"
  L.REWARD_FUN = "Clip-reifer Moment"
  L.REWARD_OWN = "Deine eigenen Regeln"
  L.DONE       = "Erledigt"
  L.SKIP       = "Überspringen"
  L.QUEUE      = "%d weitere warten"
  L.TODAY      = "Heute: %d Quests erledigt"
  L.NONE       = "Keine offene Quest. Stirb, steig auf oder finde Beute – die nächste Quest kommt bestimmt."
  L.LOADED     = "geladen – |cffffffff/sq|r Quest-Logbuch, |cffffffff/sq config|r Einstellungen."
  L.MODE_SPORT = "Sport"
  L.MODE_GIVE  = "Giveaway"
  L.MODE_FUN   = "Spaß"
  L.MODE_OWN   = "Eigene Aufgaben"
  L.OWN_TITLE  = "Deine eigene Regel"
  L.T_death    = "Tod"
  L.T_fall     = "Tod durch Fallen"
  L.T_levelup  = "Level-Up"
  L.T_distance = "Strecke gelaufen"
  L.T_neardeath = "Knapp überlebt (unter 10 % Leben)"
  L.T_epic     = "Epische Beute"
  L.T_rare     = "Seltene Beute"
  L.T_wipe     = "Gruppe tot (Wipe)"
  L.T_boss     = "Boss besiegt"
  L.T_quests   = "Quests abgegeben"
  L.T_timer    = "Alle paar Minuten"
  L.T_test     = "Test"
  L.CFG_TITLE  = "Stream Quests – Einstellungen"
  L.CFG_MODES  = "Modi"
  L.CFG_TRIGGERS = "Auslöser"
  L.CFG_SPORT_HINT = "Menge und Übung je Auslöser – auf die Übung klicken zum Wechseln („Zufall“ zieht aus deinem Pool):"
  L.CFG_EVERY_KM = "alle %s km"
  L.CFG_EVERY_Q = "alle %s Quests"
  L.CFG_EVERY_MIN = "alle %s Min."
  L.CFG_TREADMILL = "Ich habe ein Laufband / Walking Pad (Strecke und Timer geben Laufband-Quests)"
  L.CFG_INTENSITY = "Stärke"
  L.CFG_GIVE_CHANCE = "Giveaway-Chance pro Auslöser: %d %% · höchstens %d pro Tag"
  L.CFG_FUN_CHANCE = "Chance für Spaß/eigene Aufgabe pro Auslöser: %d %%"
  L.CFG_SPEAK  = "Quests vorlesen (WoW-Sprachausgabe)"
  L.CFG_SOUND  = "Ton, wenn eine Quest erscheint"
  L.CFG_BRIDGE = "Streamer.bot-Verbindung (schreibt Quests ins Chatlog, siehe README)"
  L.CFG_OWN    = "Eigene Aufgaben – eine pro Zeile:"
  L.CFG_TEST   = "Test-Quest"
  L.CFG_RESET  = "Heute zurücksetzen"
  L.EASY, L.NORMAL, L.HARD = "leicht", "normal", "hart"
  L.HELP = {
    "|cffffffff/sq|r – Quest-Logbuch",
    "|cffffffff/sq config|r – Einstellungen",
    "|cffffffff/sq test|r [death|levelup|distance|neardeath|epic|wipe|boss] – Test-Quest",
    "|cffffffff/sq stats|r – heute und insgesamt",
    "|cffffffff/sq reset|r – Zähler von heute zurücksetzen (neuer Stream)",
    "|cffffffff/sq minimap|r – Minimap-Knopf ein/aus",
  }
  L.STATS_TODAY = "Heute: %d erledigt · %d übersprungen"
  L.STATS_TOTAL = "Insgesamt: %d erledigt"
  L.RESET_DONE = "Zähler von heute zurückgesetzt – guten Stream!"
  L.MM_LEFT    = "Linksklick: Quest-Logbuch"
  L.MM_RIGHT   = "Rechtsklick: Einstellungen"
  L.MM_SHIFT   = "Shift-Klick: Test-Quest"
  L.MM_DRAG    = "Ziehen: Knopf verschieben"
  L.RANDOM     = "Zufall"
  L.TAB_GENERAL = "Allgemein"
  L.TAB_TRIGGERS = "Auslöser"
  L.TAB_POOL   = "Aufgaben"
  L.POOL_EX    = "Übungen im Zufalls-Pool (Menge, wenn sie gezogen wird):"
  L.POOL_GIVE  = "Giveaway-Aufgaben:"
  L.POOL_FUN   = "Spaß-Aufgaben:"
  L.ALL_RANDOM = "Alle Auslöser: Zufall"
  L.SOUND_PICK = "Ton:"
  L.SOUND_TEST = "Anhören"
  L.RANDOM_TIP = "Zieht eine zufällige Übung aus deinem Pool (Reiter „Aufgaben“)."
  L.BRIDGE_HINT = "Streamer.bot-Verbindung ist an – tippe einmal |cffffffff/chatlog|r, damit WoW das Chatlog schreibt."
end

ns.L = L
function ns.T(t) if type(t) == "table" then return ns.IS_DE and (t.de or t.en) or t.en end return t end
