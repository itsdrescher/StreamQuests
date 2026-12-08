# Stream Quests

**Turns your deaths, level-ups and loot into quests for your stream.**
You die in a dungeon – a quest log pops up: *"The Floor Is Calling – 10 push-ups."*
Built for WoW Forever / Classic streamers who want clip-worthy moments while questing.

by [itsdrescher](https://twitch.tv/itsdrescher_)

## Features

- **Automatic triggers** – death, death by falling, level up, distance walked, barely survived (under 10% health),
  epic or rare loot, group wipe, boss kill, quests turned in, or simply every few minutes.
- **Quest log** in classic WoW style with objective, reward, *Done* and *Skip*. Several quests queue up.
- **Modes** you can combine:
  - **Sport** – push-ups, squats, burpees, lunges, plank, wall sit … fixed exercise per trigger or **Random**
    (drawn from your own pool with your own amounts), intensity easy/normal/hard, treadmill / walking pad option
  - **Giveaway** – "gift a sub", "start a giveaway" – with chance per trigger and a daily limit
  - **Fun** – speak in rhymes, chat picks your destination, nature-documentary commentary …
  - **Own tasks** – type your own, one per line
- **Task pool** – tick exactly which exercises, giveaway tasks (e.g. gift a sub) and fun tasks may be drawn.
- **Sound** when a quest pops up (5 to choose from), **read aloud** with WoW's built-in text-to-speech (if your client supports it).
- **Counters** – quests done today and all-time, reps per exercise (`/sq stats`).
- **Streamer.bot bridge** – every quest can trigger your overlay, a stream marker and a clip (see below).
- English and German.

## Commands

| Command | Function |
|---|---|
| `/sq` | Quest log |
| `/sq config` | Settings (also: right-click on the minimap button) |
| `/sq test` | Test quest (`/sq test death`, `levelup`, `distance`, `neardeath`, `epic`, `wipe`, `boss`) |
| `/sq stats` | Today and all-time |
| `/sq reset` | Reset today's counters (new stream) |
| `/sq minimap` | Minimap button on/off |

## Streamer.bot bridge

Addons can't talk to the internet. But WoW can write the chat to a file, and Streamer.bot can read it.

1. In the addon settings tick **Streamer.bot bridge**. The addon turns on WoW's chat log and writes a hidden line for every quest.
2. In Streamer.bot create an action **"Stream Quests"** with the sub-action **Core → C# → Execute C# Code**
   and paste [`tools/StreamerBot_StreamQuests.cs`](tools/StreamerBot_StreamQuests.cs). Compile, save.
3. Optional sub-actions **Set Argument** *before* the code:
   - `logPath` = path to `WoWChatLog.txt` (e.g. `C:\Program Files (x86)\World of Warcraft\_classic_era_\Logs\WoWChatLog.txt`)
   - `clipAction` = an action that creates a clip
   - `questAction` = your own action for every quest (gets `sqTitle`, `sqMode`, `sqTrigger`, `sqExercise`, `sqReps`)
4. **Settings → Timed Actions**: new timer, every **2 seconds**, repeat, enabled. Add the trigger
   **Core → Timed Actions → (your timer)** to the action.

Sport quests are sent to overlays as WebSocket JSON `{"fitness":"task","exercise":"pushup","reps":10,"source":"WoW: …"}`,
*Done* as `{"fitness":"done"}`. If your overlay already talks, turn off *Read aloud* in the addon.

Note: WoW writes the chat log in small batches, so the overlay may react a few seconds later.

---

## 🇩🇪 Deutsch

**Macht aus Toden, Level-Ups und Beute Quests für deinen Stream.**
Du stirbst im Dungeon – ein Quest-Logbuch geht auf: *„Der Boden ruft – 10 Liegestütze.“*

- **Auslöser:** Tod, Tod durch Fallen, Level-Up, Strecke gelaufen, knapp überlebt, epische/seltene Beute, Wipe, Boss besiegt, Quests abgegeben, Timer.
- **Modi:** Sport (Menge und Übung je Auslöser, Stärke, Laufband), Giveaway (Chance + Tageslimit), Spaß, eigene Aufgaben.
- **Vorlesen** über die WoW-Sprachausgabe, **Zähler** für heute und insgesamt.
- **Streamer.bot-Verbindung** über das Chatlog: Quest → Fitness-Overlay, Stream-Marker, Clip (Einrichtung oben).

Befehle: `/sq`, `/sq config`, `/sq test`, `/sq stats`, `/sq reset`, `/sq minimap` – oder der Knopf an der Minimap.

## License

MIT
