// Stream Quests → Streamer.bot
// Liest das WoW-Chatlog (WoWChatLog.txt) mit und reagiert auf neue Stream-Quests:
//  - Sport-Quest  → Aufgabe im Fitness-Overlay (WebSocket {"fitness":"task",...})
//  - jede Quest   → Stream-Marker, optional Clip-Aktion und eigene Aktion
//  - "Erledigt"   → Aufgabe im Overlay abhaken
//
// Einrichtung: siehe README (Abschnitt "Streamer.bot"). Diese Aktion per Timer alle 2 Sekunden ausführen.
// Argumente der Aktion (Sub-Action "Set Argument", optional):
//   logPath     = Pfad zu WoWChatLog.txt
//   clipAction  = Name einer Aktion, die einen Clip erstellt (z. B. "Fitness Clip")
//   questAction = Name einer eigenen Aktion für jede neue Quest (bekommt sqTitle, sqMode, sqTrigger, sqExercise, sqReps)
using System;
using System.IO;
using System.Text;

public class CPHInline
{
    static readonly string[] OverlayExercises = { "pushup", "squat", "burpee", "jack", "situp", "lunge", "plank", "wallsit", "treadmill" };

    public bool Execute()
    {
        string path = Arg("logPath", @"C:\Program Files (x86)\World of Warcraft\_classic_era_\Logs\WoWChatLog.txt");
        if (!File.Exists(path)) return true;

        long pos = CPH.GetGlobalVar<long>("sq_pos", false);
        string seen = CPH.GetGlobalVar<string>("sq_seen", false) ?? "";
        long len = new FileInfo(path).Length;
        if (pos <= 0 || pos > len)
        {
            // Erster Lauf oder neue Datei: alte Zeilen überspringen
            CPH.SetGlobalVar("sq_pos", len, false);
            return true;
        }
        if (pos == len) return true;

        using (var fs = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
        {
            fs.Seek(pos, SeekOrigin.Begin);
            var bytes = new byte[len - pos];
            int read = fs.Read(bytes, 0, bytes.Length);
            string text = Encoding.UTF8.GetString(bytes, 0, read);
            int lastNl = text.LastIndexOf('\n');
            if (lastNl < 0) return true;               // noch keine vollständige Zeile
            pos += Encoding.UTF8.GetByteCount(text.Substring(0, lastNl + 1));
            foreach (var raw in text.Substring(0, lastNl + 1).Split('\n'))
            {
                int i = raw.IndexOf("[SQ] ");
                if (i < 0) continue;
                Handle(raw.Substring(i + 5).TrimEnd('\r'), ref seen);
            }
        }
        CPH.SetGlobalVar("sq_pos", pos, false);
        if (seen.Length > 2000) seen = seen.Substring(seen.Length - 1000);
        CPH.SetGlobalVar("sq_seen", seen, false);
        return true;
    }

    void Handle(string msg, ref string seen)
    {
        // Art|Nummer|Auslöser|Modus|Übung|Menge|Titel
        var p = msg.Split('|');
        if (p.Length < 7) return;
        string kind = p[0], id = p[1], trigger = p[2], mode = p[3], ex = p[4], reps = p[5];
        string title = string.Join("|", p, 6, p.Length - 6);
        // Die Flüsterzeile steht doppelt im Log (gesendet + empfangen) → jede Nummer nur einmal
        if (seen.Contains("|" + id + kind + "|")) return;
        seen += "|" + id + kind + "|";

        bool overlay = mode == "sport" && Array.IndexOf(OverlayExercises, ex) >= 0;
        if (kind == "Q")
        {
            if (overlay)
                CPH.WebsocketBroadcastJson("{\"fitness\":\"task\",\"exercise\":\"" + Esc(ex) + "\",\"reps\":" + Esc(reps) + ",\"source\":\"WoW: " + Esc(title) + "\"}");
            try { CPH.CreateStreamMarker("Stream Quest: " + title); } catch { }
            string clip = Arg("clipAction", "");
            if (clip != "") CPH.RunAction(clip, false);
            string own = Arg("questAction", "");
            if (own != "")
            {
                CPH.SetArgument("sqTitle", title); CPH.SetArgument("sqMode", mode); CPH.SetArgument("sqTrigger", trigger);
                CPH.SetArgument("sqExercise", ex); CPH.SetArgument("sqReps", reps);
                CPH.RunAction(own, false);
            }
        }
        else if (kind == "D" && overlay)
        {
            CPH.WebsocketBroadcastJson("{\"fitness\":\"done\"}");
        }
    }

    string Arg(string key, string fallback)
    {
        object v;
        return args.TryGetValue(key, out v) && v != null && v.ToString() != "" ? v.ToString() : fallback;
    }

    static string Esc(string s) { return (s ?? "").Replace("\\", "\\\\").Replace("\"", "\\\""); }
}
