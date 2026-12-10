# 🎥 Tag 3 – Blended Learning: Praktische Prüfungsaufgabe GitHub & Blazor

| | |
|---|---|
| **Kurstag** | Samstag, 12.12.2026 – du arbeitest selbstständig (kein Unterricht vor Ort) |
| **Abgabeform** | Video auf YouTube, Sichtbarkeit **«Nicht gelistet»** |
| **Abgabe** | YouTube-Link in deinem Kurs-Repo `HF26-<Vorname>`, Datei **`Tag3/video.txt`**, pushen |
| **Abgabefrist** | **Montag, 14.12.2026, 23:59 Uhr** |
| **Punkte** | **10** (+2 Bonus) – zählen für die Endprüfung |

> Der automatische Check (Job **tag3**) prüft nur, ob dein Link gültig und das Video abrufbar ist –
> grüner Haken = **abgegeben**. Die Punkte gibt die Lehrperson, nachdem sie dein Video angeschaut hat.
> Alle Schritte kennst du schon von Tag 1 (Repository, klonen, push) und Tag 2 (Blazor-Seite «Über mich»).

---

## 📝 Aufgabenbeschreibung

Nimm ein **durchgehendes, ungeschnittenes Video** auf: keine Schnitte, keine Beschleunigung, keine Kürzungen.
Das Video zeigt, wie du **alle** untenstehenden Schritte vollständig ausführst.

> 🚫 **Im Video keine KI.** Zur **Vorbereitung** darfst du KI selbstverständlich nutzen – Schritte erklären lassen,
> Fehler suchen, üben. Im Video selbst darf aber **kein KI-Tool** vorkommen: kein ChatGPT, Claude, Gemini,
> Copilot-Chat o. Ä. und auch **keine KI-Vervollständigung** im Editor (graue Vorschläge von GitHub Copilot,
> die du mit Tab übernimmst). Das ist eine Ausnahme zu [Anleitung 07](../anleitungen/07_ki-tools.md):
> Das Video zeigt, was **du** kannst.

- Lade das Video auf YouTube als **«Nicht gelistet»** hoch.
- Gib den Link in deinem **Kurs-Repo** ab: Datei `Tag3/video.txt`, committen und pushen
  (siehe [Link abgeben](#-link-im-kurs-repo-abgeben)).

## 🔧 Aufgabenstellung (Schritt für Schritt)

### 1. GitHub-Repository – 2 Punkte

- Erstelle ein **neues** öffentliches oder privates GitHub-Repository.
- Klone das Repository lokal auf deinen Computer.

### 2. Blazor-Projekt – 2 Punkte

- Erstelle in diesem Ordner ein neues Blazor-Projekt.
- Das Projekt muss eindeutig im geklonten Ordner liegen.

### 3. Neue Razor-Seite – 2 Punkte

- Füge dem Blazor-Projekt eine neue Razor-Seite hinzu.
- Die neue Seite muss im Titel oder Inhalt deinen **vollständigen Namen** (Vor- und Nachname) enthalten.
- Binde die Seite ins Navigationsmenü (`NavMenu`) ein.

### 4. Projektstart – 1 Punkt

- Starte das Projekt im Terminal mit `dotnet run`.
- Zeige im Browser, dass die Seite im NavMenu sichtbar und abrufbar ist.

### 5. Commit & Push – 3 Punkte

- Führe einen Commit durch.
- Schreibe einen **sinnvollen Commit-Kommentar** (1 Punkt).
- Pushe den Code zu GitHub.
- Zeige im Video, dass der Code erfolgreich auf GitHub erschienen ist.

## ⏱️ Zeitvorgaben & Bewertung

| Videolänge | Bewertung |
|---|---|
| bis 7 Minuten | volle Punktzahl möglich |
| ab 10 Minuten | −2 Punkte |
| 13 Minuten oder länger | 0 Punkte (Aufgabe nicht bestanden) |

### ⭐ Bonuspunkte

- Videolänge **unter 4 Minuten**: **+2 Zusatzpunkte** für die Abschlussprüfung.
  Das ist freiwillig und kann die Punktzahl über 10 anheben.

### So wird bewertet

| Schritt | Das muss im Video zu sehen sein | Punkte |
|---|---|---|
| 1. Repository | Neues Repo wird auf GitHub **erstellt** und mit `git clone` **geklont** | 2 |
| 2. Blazor-Projekt | Projekt wird **im geklonten Ordner** erstellt (Pfad ist sichtbar) | 2 |
| 3. Razor-Seite | Neue `.razor`-Datei mit `@page`, **Vor- und Nachname** auf der Seite, Eintrag in `NavMenu.razor` | 2 |
| 4. Projektstart | Projekt startet, im Browser wird die Seite **über das Menü** angeklickt und angezeigt | 1 |
| 5. Commit & Push | Commit **mit sinnvoller Nachricht** (1 P.), Push (1 P.), Code ist auf GitHub sichtbar (1 P.) | 3 |
| | **Total** | **10** |
| Bonus | Video kürzer als 4:00 Minuten | +2 |

Ein **sinnvoller Commit-Kommentar** sagt, was du gemacht hast, z. B. `"Blazor-Projekt mit Seite für Anna Muster"`.
Nicht sinnvoll: `"update"`, `"test"`, `"asdf"`, `"."`.

---

## 🧭 Schritt-für-Schritt-Hilfe

Du arbeitest mit **VS Code und dem Terminal** (PowerShell) – so wie an Tag 2.

> **Wichtig:** Lege das neue Repository **nicht** in deinen Kurs-Ordner `HF26-<Vorname>`, sondern daneben,
> z. B. `C:\GitHub\Blazor-Video`. Ein Git-Repository in einem anderen Git-Repository macht Probleme.

### Schritt 1: Repository erstellen und klonen

1. Auf <https://github.com/new>:
   - **Repository name:** z. B. `Blazor-Video` (ohne Leerzeichen und Umlaute)
   - **Public** oder **Private** – beides ist erlaubt
   - **Add README:** einschalten
   - **Add .gitignore:** Vorlage **VisualStudio** wählen (heisst so, passt auch für VS Code) –
     dann landen die Ordner `bin` und `obj` nicht auf GitHub
   - **Create repository**
2. Grüner Knopf **Code** → **HTTPS** → Adresse kopieren.
3. Klonen:

   ```powershell
   cd C:\GitHub
   git clone https://github.com/<dein-username>/Blazor-Video.git
   cd Blazor-Video
   ```

### Schritt 2: Blazor-Projekt im geklonten Ordner erstellen

Im selben Terminal (du bist schon im geklonten Ordner):

```powershell
dotnet new blazor -o MeinBlazor
code .
```

`code .` öffnet den Ordner in VS Code. Dort öffnest du mit **Terminal → New Terminal** ein Terminal
für die nächsten Schritte.

Im Video muss man sehen, dass das Projekt **im geklonten Ordner** liegt – z. B. im Pfad des Terminals
(`PS C:\GitHub\Blazor-Video>`) oder im Explorer links in VS Code (`BLAZOR-VIDEO` → `MeinBlazor`).

### Schritt 3: Neue Seite mit deinem Namen

1. Neue Datei im Ordner `MeinBlazor/Components/Pages`, z. B. `UeberMich.razor`
   (im Explorer links: Rechtsklick auf **Pages** → **New File…**):

   ```razor
   @page "/ueber-mich"

   <PageTitle>Anna Muster</PageTitle>

   <h1>Anna Muster</h1>
   <p>Das ist meine Seite für die Blended-Learning-Aufgabe.</p>
   ```

   Natürlich mit **deinem vollständigen Namen**.
2. In `Components/Layout/NavMenu.razor` **vor** `</nav>` einen Eintrag einfügen:

   ```razor
   <div class="nav-item px-3">
       <NavLink class="nav-link" href="ueber-mich">
           <span class="bi bi-list-nested-nav-menu" aria-hidden="true"></span> Anna Muster
       </NavLink>
   </div>
   ```

3. Speichern (**Ctrl + S**).

### Schritt 4: Projekt starten und Seite zeigen

Im Terminal von VS Code:

```powershell
dotnet run --project MeinBlazor
```

Dann die angezeigte Adresse (z. B. `http://localhost:5123`) mit **Ctrl + Klick** öffnen.
Im Browser links im Menü **auf deinen Eintrag klicken** – die Seite mit deinem Namen erscheint.
Danach das Projekt im Terminal mit **Ctrl + C** beenden.

### Schritt 5: Commit & Push und auf GitHub zeigen

```powershell
git add .
git commit -m "Blazor-Projekt mit Seite für Anna Muster"
git push
```

Dann die Repository-Seite auf GitHub **neu laden (F5)** und zeigen: Der Ordner `MeinBlazor` und dein Commit-Kommentar
sind zu sehen. Klicke zur Sicherheit auf `MeinBlazor/Components/Pages/UeberMich.razor` – dein Name steht darin.

---

## 🎬 Video aufnehmen

### Welches Programm?

| Programm | So geht's | Hinweis |
|---|---|---|
| **Snipping Tool** (Windows 11) | `Win + Shift + R` oder Snipping Tool öffnen → **Aufzeichnen** (Kamera-Symbol) → **Neu** → ganzen Bildschirm wählen → **Start** | einfachste Lösung, nimmt den ganzen Bildschirm auf |
| **OBS Studio** (kostenlos, <https://obsproject.com>) | Quelle **Bildschirmaufnahme** hinzufügen → **Aufnahme starten** | für Profis, viele Einstellungen |
| **macOS** | `Cmd + Shift + 5` → **Ganzen Bildschirm aufnehmen** | – |

> ⚠️ Die **Xbox Game Bar** (`Win + G`) nimmt nur **ein** Programmfenster auf. Wechselst du vom Browser
> ins Terminal, fehlt der Rest im Video. Nimm lieber das Snipping Tool oder OBS.

### Vor der Aufnahme

- **Einmal ohne Aufnahme durchspielen.** Dann weisst du, wo alles ist – das spart Minuten.
- Auf GitHub **schon eingeloggt** sein (kein Passwort im Video).
- VS Code und PowerShell **schon geöffnet** haben.
- **Schrift gross machen:** im Terminal und Editor `Ctrl` + `+` bzw. `Ctrl` + Mausrad. Der Text muss im Video lesbar sein.
- **Benachrichtigungen aus** (Windows: «Nicht stören»), E-Mail und Chat schliessen – im Video soll nichts Privates erscheinen.
- **KI aus:** Browser-Tabs mit ChatGPT & Co. schliessen und in VS Code die **Copilot-Vervollständigung ausschalten**:
  unten rechts in der Statusleiste auf das **Copilot-Symbol** klicken → Vervollständigungen (Code Completions) ausschalten.
  Ist Copilot gar nicht angemeldet, ist es schon aus.
  Kontrolle: Tippst du eine Zeile, erscheint **kein grauer Vorschlag** mehr.
- Ein Repository-Name, der schon existiert, geht nicht: Wähle für die Aufnahme einen **neuen** Namen
  (oder lösche das Übungs-Repo vorher auf GitHub unter **Settings → Delete this repository**).

### Während der Aufnahme

- Ruhig und Schritt für Schritt arbeiten. Kommentieren ist erlaubt, aber nicht nötig.
- Ein Tippfehler ist kein Problem – einfach korrigieren und weitermachen. **Nicht schneiden!**
- Am Schluss zeigst du die GitHub-Seite mit deinem Code. Dann Aufnahme beenden.

### Tipps für den Bonus (unter 4 Minuten)

- Befehle wie `git clone` und `dotnet new` vorher einmal tippen – im Video geht es dann flüssig.
- Den Code für Seite und NavMenu-Eintrag darfst du vorbereiten und einfügen (Copy & Paste) –
  du musst ihn nur im richtigen Projekt anlegen. Vorbereiten darfst du ihn auch mit KI;
  im Video kopierst du ihn aus deiner eigenen Datei, nicht aus einem KI-Chat.
- Während `dotnet new` oder der Build laufen, schon den nächsten Schritt vorbereiten.

---

## 📤 Auf YouTube hochladen

1. Auf <https://www.youtube.com> mit deinem Google-Konto anmelden.
   (Beim ersten Mal fragt YouTube, ob du einen Kanal erstellen willst → **Kanal erstellen**.)
2. Oben rechts **Erstellen** (Kamera mit +) → **Video hochladen** → Datei auswählen.
3. **Titel:** z. B. `HF26 Blended Learning – Anna Muster`.
4. **Zielgruppe:** **«Nein, es ist nicht speziell für Kinder»** → **Weiter**, **Weiter**, **Weiter**.
5. **Sichtbarkeit:** **«Nicht gelistet»** wählen → **Speichern**.
6. Den **Link** kopieren (sieht aus wie `https://youtu.be/...`). Warten, bis YouTube das Video fertig verarbeitet hat.
7. **Test:** Den Link in einem **Inkognito-Fenster** öffnen (`Ctrl + Shift + N`). Läuft das Video? Ist die Schrift lesbar?

> **Nicht gelistet** heisst: Nur wer den Link hat, kann das Video sehen. Es erscheint nicht in der Suche.
> **Privat** wäre falsch – dann kann die Lehrperson es nicht ansehen, und der Check bleibt rot.

## 📥 Link im Kurs-Repo abgeben

Abgegeben wird **nur der Link** – keine Videodatei, und **nicht** im neuen Repo aus dem Video,
sondern in deinem **Kurs-Repo** `HF26-<Vorname>` (das mit dem Lerntagebuch).

1. Kurs-Repo in VS Code öffnen und zuerst den neuesten Stand holen:

   ```powershell
   cd C:\GitHub\HF26-<Vorname>
   git pull
   code .
   ```

2. Im Ordner `Tag3` eine neue Datei **`video.txt`** anlegen (VS Code: Rechtsklick auf `Tag3` → **New File**).
3. Den YouTube-Link hineinkopieren – nur den Link, z. B. `https://youtu.be/AbCdEfGhIjK` – und speichern (**Ctrl + S**).
4. Committen und pushen:

   ```powershell
   git add .
   git commit -m "Tag 3: Link zum Video"
   git push
   ```

5. Auf GitHub im Reiter **Actions** den neuesten Lauf öffnen: Der Job **tag3** muss **✅ grün** sein.
   Lokal geht es auch mit `./pruefen.ps1`.

**Check rot?** Auf der Details-Seite steht, was fehlt:

| Meldung | Lösung |
|---|---|
| Datei `Tag3/video.txt` fehlt | Datei genau so nennen, im Ordner `Tag3`, und pushen. Achtung: nicht `video.txt.txt`. |
| Kein YouTube-Video-Link | Den Link unter **Teilen** kopieren (`https://youtu.be/…`), nicht die Adresse aus YouTube Studio oder von deinem Kanal. |
| Video ist privat | In YouTube Studio bei **Sichtbarkeit** «Nicht gelistet» wählen und speichern. Dann im Reiter **Actions** den Lauf öffnen → **Re-run jobs**. |
| Unter dem Link gibt es kein Video | Link vollständig kopiert? Video gelöscht? |

> **Frist:** Massgebend ist der Zeitpunkt, an dem der Job **tag3** zum ersten Mal grün war –
> spätestens **Montag, 14.12.2026, 23:59**. Bis dahin darfst du den Link noch ändern (z. B. bessere Aufnahme);
> bewertet wird der Link, der bei der Frist in `Tag3/video.txt` steht.

---

## ✅ Checkliste vor der Abgabe

- [ ] Das Video ist **am Stück** aufgenommen (keine Schnitte, nicht beschleunigt).
- [ ] Zu sehen: **neues** Repository auf GitHub erstellt und **geklont**.
- [ ] Zu sehen: Blazor-Projekt **im geklonten Ordner** erstellt.
- [ ] Zu sehen: neue Razor-Seite mit **Vor- und Nachname**, Eintrag im **NavMenu**.
- [ ] Zu sehen: Projekt gestartet, Seite **über das Menü** im Browser geöffnet.
- [ ] Zu sehen: Commit mit **sinnvoller Nachricht**, Push, Code **auf GitHub** sichtbar.
- [ ] Video ist **kürzer als 7 Minuten** (für den Bonus: unter 4 Minuten).
- [ ] Sichtbarkeit auf YouTube: **«Nicht gelistet»**.
- [ ] Link funktioniert im **Inkognito-Fenster**.
- [ ] Im Video ist **keine KI** zu sehen (kein KI-Chat, keine Copilot-Vorschläge).
- [ ] Link in `Tag3/video.txt` im **Kurs-Repo** gepusht, Job **tag3** ✅ grün – bis **Montag, 14.12.2026, 23:59**.
- [ ] Freiwillig: Lerntagebuch in deinem Kurs-Repo unter `## Tag 3` nachgeführt.

---

## ❓ Häufige Fragen

**Darf ich KI benutzen?**
Zur Vorbereitung ja – so viel du willst. Im Video nein: kein KI-Chat und keine KI-Vervollständigung im Editor.

**Muss ich mich selbst zeigen oder sprechen?**
Nein. Es reicht, wenn der Bildschirm zu sehen ist.

**Darf ich mein Kurs-Repository `HF26-<Vorname>` verwenden?**
Nein, es muss ein **neues** Repository sein (Schritt 1 gibt 2 Punkte).

**Ich habe mich verklickt – muss ich neu anfangen?**
Nein. Korrigiere den Fehler im Video. Nur wenn du über 7 Minuten kommst, lohnt sich eine neue Aufnahme.

**`git push` fragt nach einem Login.**
Wie an Tag 1: Fenster **Connect to GitHub** → **Sign in with your browser**. Damit das nicht im Video passiert,
vorher einmal ein Übungs-Repo pushen.

**Muss der ganze Check grün sein oder nur Tag 3?**
Für die Abgabe zählt der Job **tag3**. Ist z. B. Tag 2 noch rot, ist der Haken insgesamt rot – Tag 3 ist trotzdem abgegeben.

**Der Upload auf YouTube dauert sehr lange.**
Normal bei grossen Dateien. Lade nicht erst am Montagabend hoch – plane einen Puffer ein.

**Ich habe kein Google-Konto oder will YouTube nicht verwenden.**
Melde dich **vor der Frist** bei der Lehrperson, dann finden wir eine andere Lösung.
