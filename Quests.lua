-- Stream Quests – Übungen und Quest-Texte

local ADDON, ns = ...

-- Übungen (unit: reps = Wiederholungen, sec = Sekunden, min = Minuten)
-- n = Standardmenge, wenn die Übung zufällig gezogen wird; short = Name auf den Knöpfen
ns.EXERCISES = {
  { key = "pushup",    n = 10, en = "push-ups",                 de = "Liegestütze" },
  { key = "squat",     n = 20, en = "squats",                   de = "Kniebeugen" },
  { key = "burpee",    n = 8,  en = "burpees",                  de = "Burpees" },
  { key = "jack",      n = 25, en = "jumping jacks",            de = "Hampelmänner" },
  { key = "situp",     n = 15, en = "sit-ups",                  de = "Sit-ups" },
  { key = "lunge",     n = 20, en = "lunges",                   de = "Ausfallschritte" },
  { key = "plank",     n = 45, en = "seconds plank",            de = "Sekunden Unterarmstütz", unit = "sec",
    short = { en = "Plank (sec)", de = "Unterarmstütz (Sek.)" } },
  { key = "wallsit",   n = 45, en = "seconds wall sit",         de = "Sekunden Wandsitzen",    unit = "sec",
    short = { en = "Wall sit (sec)", de = "Wandsitzen (Sek.)" } },
  { key = "treadmill", n = 10, en = "minutes on the treadmill", de = "Minuten auf dem Laufband", unit = "min",
    short = { en = "Treadmill (min)", de = "Laufband (Min.)" } },
}
ns.EX = {}
for i, e in ipairs(ns.EXERCISES) do e.index = i; ns.EX[e.key] = e end

-- Standard je Auslöser: Übung, Menge, an/aus, Abklingzeit (Sekunden), Parameter
ns.TRIGGERS = {
  { key = "death",     ex = "pushup",  n = 10, on = true,  cd = 20 },
  { key = "fall",      ex = "jack",    n = 20, on = true,  cd = 20 },
  { key = "levelup",   ex = "squat",   n = 20, on = true,  cd = 5 },
  { key = "distance",  ex = "lunge",   n = 20, on = true,  cd = 60,  param = 5 },     -- alle X km
  { key = "neardeath", ex = "burpee",  n = 5,  on = true,  cd = 180 },
  { key = "epic",      ex = "plank",   n = 60, on = true,  cd = 10 },
  { key = "rare",      ex = "situp",   n = 10, on = false, cd = 60 },
  { key = "wipe",      ex = "burpee",  n = 15, on = true,  cd = 120 },
  { key = "boss",      ex = "pushup",  n = 15, on = true,  cd = 30 },
  { key = "quests",    ex = "squat",   n = 15, on = false, cd = 30,  param = 10 },    -- alle X abgegebenen Quests
  { key = "timer",     ex = "wallsit", n = 45, on = false, cd = 60,  param = 30 },    -- alle X Minuten
}
ns.TRIGGER = {}
for _, t in ipairs(ns.TRIGGERS) do ns.TRIGGER[t.key] = t end

-- Sport-Quests: Titel und Text je Auslöser (%s = Ziel, z. B. "10 Liegestütze")
ns.SPORT = {
  death = {
    { title = { en = "The Floor Is Calling", de = "Der Boden ruft" },
      text = { en = "You died. The ground is already close – make use of it: %s.", de = "Du bist gestorben. Der Boden ist eh schon nah – nutz ihn: %s." } },
    { title = { en = "Spirit Healer's Fee", de = "Gebühr beim Geistheiler" },
      text = { en = "Resurrection isn't free. The spirit healer wants %s.", de = "Wiederbelebung gibt's nicht umsonst. Der Geistheiler verlangt %s." } },
  },
  fall = {
    { title = { en = "Gravity Wins Again", de = "Die Schwerkraft gewinnt" },
      text = { en = "Death by falling. Show your legs who's boss: %s.", de = "Tod durch Fallen. Zeig deinen Beinen, wer der Boss ist: %s." } },
  },
  levelup = {
    { title = { en = "Level Up – In Real Life Too", de = "Level-Up – auch im echten Leben" },
      text = { en = "Your character got stronger. Now it's your turn: %s.", de = "Dein Charakter ist stärker geworden. Jetzt bist du dran: %s." } },
  },
  distance = {
    { title = { en = "The Long Road", de = "Der lange Weg" },
      text = { en = "Your character has walked %s km. Your legs haven't – yet: %s.", de = "Dein Charakter ist %s km gelaufen. Deine Beine noch nicht: %s." } },
  },
  neardeath = {
    { title = { en = "That Was Close", de = "Das war knapp" },
      text = { en = "Survived on almost no health. Burn off the adrenaline: %s.", de = "Mit fast keinem Leben überlebt. Bau das Adrenalin ab: %s." } },
  },
  epic = {
    { title = { en = "Purple Rain", de = "Lila Regen" },
      text = { en = "Epic loot! Hold that excitement – literally: %s.", de = "Epische Beute! Halt die Freude fest – wortwörtlich: %s." } },
  },
  rare = {
    { title = { en = "Something Blue", de = "Etwas Blaues" },
      text = { en = "Rare loot dropped. Earn it: %s.", de = "Seltene Beute gefunden. Verdien sie dir: %s." } },
  },
  wipe = {
    { title = { en = "Team Building", de = "Teambuilding" },
      text = { en = "The whole group is down. Nobody gets up before you've done %s.", de = "Die ganze Gruppe liegt. Keiner steht auf, bevor du %s gemacht hast." } },
  },
  boss = {
    { title = { en = "Victory Lap", de = "Ehrenrunde" },
      text = { en = "Boss down! Celebrate like a champion: %s.", de = "Boss besiegt! Feier wie ein Champion: %s." } },
  },
  quests = {
    { title = { en = "Errand Runner", de = "Laufbursche" },
      text = { en = "Another pile of quests turned in. Your reward: %s.", de = "Wieder ein Stapel Quests abgegeben. Deine Belohnung: %s." } },
  },
  timer = {
    { title = { en = "Stretch Break", de = "Bewegungspause" },
      text = { en = "Time flies while gaming. Get up for a moment: %s.", de = "Beim Zocken vergeht die Zeit. Kurz aufstehen: %s." } },
  },
  test = {
    { title = { en = "Test Quest", de = "Test-Quest" },
      text = { en = "This is what a stream quest looks like: %s.", de = "So sieht eine Stream-Quest aus: %s." } },
  },
}

-- Giveaway-Quests: nur bei bestimmten Auslösern, mit Chance und Tageslimit
ns.GIVEAWAY = {
  { id = "sub_level", on = { levelup = true }, every = 5,
    label = { en = "Gift a sub every 5 levels", de = "Sub verschenken alle 5 Level" },
    title = { en = "Milestone Gift", de = "Meilenstein-Geschenk" },
    text = { en = "Level %d reached! Gift a sub to someone in chat.", de = "Level %d erreicht! Verschenke einen Sub an jemanden aus dem Chat." } },
  { id = "raffle", on = { epic = true, boss = true },
    label = { en = "Giveaway on epic loot / boss kill", de = "Verlosung bei epischer Beute / Boss" },
    title = { en = "Share the Loot", de = "Beute teilen" },
    text = { en = "Luck is on your side – share it: start a giveaway in chat.", de = "Das Glück ist auf deiner Seite – teil es: Starte eine Verlosung im Chat." } },
  { id = "sub_deaths", on = { death = true }, everyDeaths = 10,
    label = { en = "Gift a sub every 10th death", de = "Sub verschenken bei jedem 10. Tod" },
    title = { en = "Ten Times Down", de = "Zehnmal am Boden" },
    text = { en = "That was death number %d today. As an apology: gift a sub.", de = "Das war Tod Nummer %d heute. Als Entschuldigung: Verschenke einen Sub." } },
  { id = "sub_wipe", on = { wipe = true },
    label = { en = "Consolation sub after a wipe", de = "Trostpreis-Sub nach einem Wipe" },
    title = { en = "Consolation Prize", de = "Trostpreis" },
    text = { en = "The group wiped. Cheer up chat: the next person who writes !lucky gets a gifted sub.", de = "Die Gruppe ist gewipet. Muntere den Chat auf: Wer als Nächstes !glück schreibt, bekommt einen Sub geschenkt." } },
}

-- Spaß-Quests: passen zu jedem Auslöser
ns.FUN = {
  { id = "rhymes", title = { en = "Bard Mode", de = "Barden-Modus" },
    text = { en = "For the next 5 minutes you may only speak in rhymes.", de = "Die nächsten 5 Minuten darfst du nur in Reimen sprechen." } },
  { id = "chatgoal", title = { en = "Chat Decides", de = "Der Chat entscheidet" },
    text = { en = "Let chat pick your next destination – no objections allowed.", de = "Der Chat bestimmt dein nächstes Ziel – ohne Widerspruch." } },
  { id = "story", title = { en = "Story Time", de = "Geschichtenstunde" },
    text = { en = "Tell chat your most embarrassing gaming moment.", de = "Erzähl dem Chat deinen peinlichsten Gaming-Moment." } },
  { id = "onfoot", title = { en = "On Foot", de = "Zu Fuß" },
    text = { en = "Walk to your next quest goal without a mount.", de = "Lauf zum nächsten Questziel ohne Reittier." } },
  { id = "dance", title = { en = "Dance Battle", de = "Tanzduell" },
    text = { en = "/dance in front of the next NPC or player you meet.", de = "/tanzen vor dem nächsten NPC oder Spieler, den du triffst." } },
  { id = "narrator", title = { en = "Narrator", de = "Erzähler" },
    text = { en = "Commentate everything you do for 3 minutes like a nature documentary.", de = "Kommentiere 3 Minuten lang alles, was du tust, wie in einer Tierdoku." } },
  { id = "accent", title = { en = "Accent Challenge", de = "Akzent-Challenge" },
    text = { en = "Chat picks an accent – keep it up for the next 5 minutes.", de = "Der Chat sucht einen Akzent aus – halt ihn die nächsten 5 Minuten durch." } },
  { id = "water", title = { en = "Hydration Check", de = "Trink-Check" },
    text = { en = "Drink a big glass of water – cheers to chat!", de = "Trink ein großes Glas Wasser – Prost an den Chat!" } },
}

-- Töne, wenn eine Quest aufgeht (SOUNDKIT-Name, Ersatz-ID)
ns.SOUNDS = {
  { key = "quest",   kit = "IG_QUEST_LIST_OPEN", id = 875,  en = "Quest log",    de = "Questlog" },
  { key = "ready",   kit = "READY_CHECK",        id = 8960, en = "Ready check",  de = "Bereitschaftscheck" },
  { key = "warning", kit = "RAID_WARNING",       id = 8959, en = "Raid warning", de = "Schlachtzugswarnung" },
  { key = "levelup", kit = "LEVELUP",            id = 888,  en = "Level up",     de = "Level-Up" },
  { key = "alarm",   kit = "ALARM_CLOCK_WARNING_3", id = 12889, en = "Alarm",    de = "Wecker" },
}
