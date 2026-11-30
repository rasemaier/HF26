# Übung Tag 2 – 01.12.2026

Heute lernst du die wichtigsten Bausteine jedes Programms (Entscheidungen, Wiederholungen, Methoden, Listen)
und baust deine erste eigene Webseite mit **Blazor**.

Die Folien von heute findest du im selben Ordner ([Tag2.pdf](Tag2.pdf)).

**Du bist fertig, wenn dein Repository auf GitHub einen grünen Haken ✅ hat.**
Die genaue Liste steht unten unter [Checkliste: fertig wenn …](#checkliste-fertig-wenn-).

> **Frist: Freitag, 11.12.2026, 23:59.** Grün bis zur Frist = **2 Punkte** für die Prüfung,
> grün bis 18.12.2026 = 1 Punkt. Details: [Punkte für die Prüfung](../README.md#punkte-für-die-prüfung).
>
> Ab heute prüft der Check **Tag 1 und Tag 2**. Hattest du Tag 1 schon grün, sind deine Punkte für Tag 1 sicher –
> der Haken wird aber erst wieder grün, wenn auch Tag 2 erfüllt ist.

---

## Aufgabe 1: Vorbereiten

1. Öffne dein Kurs-Repository in VS Code (**File → Open Folder…** → `C:\GitHub\HF26-<Vorname>`).
2. Öffne das Terminal (**Terminal → New Terminal**) und hole den neusten Stand:

   ```powershell
   git pull
   ```

3. Liegt `Tag1/docker.txt` mit `Hello from Docker!` schon in deinem Repo? Wenn nicht, mach zuerst
   [Anleitung 06](../anleitungen/06_docker-postgresql.md), Teil A – der Docker-Nachweis zählt für den Check von heute.

## Code-Detektive (im Unterricht zu zweit)

Bevor du selbst Code schreibst, liest du Code. Ihr arbeitet zu zweit, die Karten erscheinen nacheinander auf dem Beamer
(je ca. 6 Minuten). Nach jeder Karte erklärt ein **zufälliges Paar** die Lösung – also müsst ihr beide verstehen, was passiert.

> **KI heute: erklären lassen – nicht schreiben lassen.**
> Code-Detektive und `Tag2/Basics` tippst du **selbst**. Wenn du nicht weiterkommst, frag die KI nach einer *Erklärung*
> («Warum läuft meine while-Schleife endlos?»), nicht nach der Lösung («Schreib mir ein Programm, das …»).
> Ab Blazor darfst du KI frei nutzen – aber du musst jede Zeile erklären können. Das gilt auch an der Prüfung.

Einmal einrichten (im Hauptordner deines Repos):

```powershell
dotnet new console -o Tag2/Detektive
```

Pro Karte ersetzt du den Inhalt von `Tag2/Detektive/Program.cs` und gehst so vor:

1. **Vorhersagen:** Was gibt der Code aus? Zuerst aufschreiben – nicht starten, keine KI.
2. **Abtippen und starten:** nicht kopieren! `dotnet run --project Tag2/Detektive` – stimmt eure Vorhersage? Wenn nicht: warum?
3. **Falle:** Frage beantworten, dann ausprobieren.
4. **Ändern:** kleine Aufgabe lösen.

`Tag2/Detektive` darf mit ins Repo, der Check prüft es nicht.

### Karte 1: for-Schleife

```csharp
for (int i = 1; i <= 5; i++)
{
    Console.WriteLine("Runde " + i);
}
```

- **Falle:** Was ändert sich mit `i < 5`? Und mit `int i = 0`?
- **Ändern:** Gib nur die geraden Zahlen von 2 bis 10 aus.

<details><summary>Auflösung</summary>

Ausgabe: `Runde 1` bis `Runde 5`.
Falle: `i < 5` → nur Runde 1 bis 4. `int i = 0` → Runde 0 bis 5 (6 Runden). Grenzen immer genau prüfen!
Ändern: zum Beispiel `for (int i = 2; i <= 10; i = i + 2)` – oder `i` von 1 bis 10 und in der Schleife `if (i % 2 == 0)`.

</details>

### Karte 2: while-Schleife

```csharp
int zahl = 1;
int schritte = 0;

while (zahl < 100)
{
    zahl = zahl * 2;
    schritte = schritte + 1;
}

Console.WriteLine(zahl + " nach " + schritte + " Schritten");
```

Tipp: Notiert nach jeder Runde `zahl` und `schritte` in einer Tabelle.

- **Falle:** Was passiert, wenn ihr `int zahl = 0;` schreibt?
- **Ändern:** Verdreifachen statt verdoppeln: Was kommt jetzt heraus?

<details><summary>Auflösung</summary>

Ausgabe: `128 nach 7 Schritten`.
Falle: Endlosschleife – `0 * 2` bleibt 0, `zahl` wird nie 100. Stoppen mit **Ctrl + C**.
Ändern: `zahl = zahl * 3;` → `243 nach 5 Schritten`.

</details>

### Karte 3: Methoden

```csharp
Console.WriteLine(Quadrat(4));
Console.WriteLine(Begruessung("Anna"));

int Quadrat(int zahl)
{
    return zahl * zahl;
}

string Begruessung(string name)
{
    return "Hallo " + name + "!";
}
```

- **Falle:** Was passiert bei `Quadrat("4")`?
- **Ändern:** Schreibe eine Methode `int Doppelt(int zahl)` und gib `Doppelt(21)` aus.

<details><summary>Auflösung</summary>

Ausgabe: `16` und `Hallo Anna!`.
Falle: Fehler schon **vor dem Start** – `"4"` ist ein string, `Quadrat` will einen int. Der Compiler passt auf.
Ändern: `return zahl * 2;` → `42`.

</details>

### Karte 4: Listen und foreach

```csharp
List<string> farben = new List<string> { "Rot", "Grün" };
farben.Add("Blau");

foreach (string farbe in farben)
{
    Console.WriteLine("- " + farbe);
}

Console.WriteLine("Anzahl: " + farben.Count);
```

- **Falle:** Was kommt heraus, wenn `farben.Add("Blau");` erst **nach** der foreach-Schleife steht?
- **Ändern:** Nummeriert ausgeben: `1. Rot`, `2. Grün`, `3. Blau`.

<details><summary>Auflösung</summary>

Ausgabe: `- Rot`, `- Grün`, `- Blau`, `Anzahl: 3`.
Falle: nur Rot und Grün – aber `Anzahl: 3`. Der Code läuft von oben nach unten.
Ändern: vor der Schleife `int nr = 1;`, in der Schleife `Console.WriteLine(nr + ". " + farbe);` und `nr++;`.

</details>

## Aufgabe 2: C#-Grundlagen – `Tag2/Basics`

> Selbst tippen – die KI darf erklären, aber nicht schreiben (siehe oben).

1. Erstelle eine neue Konsolen-App:

   ```powershell
   dotnet new console -o Tag2/Basics
   ```

2. Schreibe in `Tag2/Basics/Program.cs` ein Programm, das **genau diese Zeilen** ausgibt
   (deine Lieblingsdinge darfst du selbst wählen):

   ```text
   Zahlen: 1 2 3 4 5 6 7 8 9 10
   Vielfache von 3: 3 6 9 12 15 18 21 24 27 30
   7 ist ungerade
   8 ist gerade
   Countdown: 3 2 1 Start!
   Summe 1 bis 10: 55
   - Pizza
   - Velofahren
   - Musik
   Anzahl Lieblingsdinge: 3
   ```

3. Dabei musst du diese Bausteine verwenden (der Check schaut auch in deinen Code):

   | Ausgabe | Baustein |
   | --- | --- |
   | `Zahlen: 1 2 … 10` | eine **for-Schleife** |
   | `Vielfache von 3: 3 6 … 30` | eine **Schleife** – wie, überlegst du selbst (dazu gibt es keinen Tipp). Die Zahlen dürfen nicht fest im Text stehen. |
   | `7 ist ungerade` / `8 ist gerade` | **if / else**, am besten in einer Methode `string GeradeOderUngerade(int zahl)` |
   | `Countdown: 3 2 1 Start!` | eine **while-Schleife** |
   | `Summe 1 bis 10: 55` | eine **Methode** `int Summe(int von, int bis)`, die mit einer Schleife zusammenzählt |
   | `- Pizza` … und `Anzahl Lieblingsdinge: 3` | eine **`List<string>`** mit mindestens 3 Einträgen und **foreach** |

   **Tipps:**
   - `Console.Write(...)` schreibt **ohne** Zeilenumbruch, `Console.WriteLine(...)` mit.
   - Gerade Zahl: `zahl % 2 == 0` (der Rest beim Teilen durch 2 ist 0).
   - Zusammenzählen: vor der Schleife `int summe = 0;`, in der Schleife `summe = summe + i;`.
   - Die Anzahl Einträge einer Liste: `liste.Count`.
   - Methoden schreibst du bei diesem Programmstil **ans Ende** von `Program.cs`, unter den restlichen Code.

4. Starte das Programm und vergleiche die Ausgabe Zeile für Zeile:

   ```powershell
   dotnet run --project Tag2/Basics
   ```

5. Stimmt alles? Dann committen und pushen:

   ```powershell
   git add Tag2
   git commit -m "Tag 2: C#-Grundlagen"
   git push
   ```

> **Wichtig:** Das Programm darf **nicht** auf eine Eingabe warten (kein `Console.ReadLine()`).

## Aufgabe 3: Dein erstes Blazor-Projekt – `Tag2/MeinBlazor`

1. Erstelle das Projekt (im Hauptordner deines Repos):

   ```powershell
   dotnet new blazor -o Tag2/MeinBlazor
   ```

   (In Visual Studio: **Neues Projekt erstellen** → **Blazor-Web-App** → Projektname `MeinBlazor`,
   Speicherort `C:\GitHub\HF26-<Vorname>\Tag2`, Häkchen bei «Projektmappe und Projekt im selben Verzeichnis platzieren»,
   Interaktiver Rendermodus **Server**.)
2. Starte es:

   ```powershell
   dotnet run --project Tag2/MeinBlazor
   ```

   Im Terminal steht eine Adresse wie `http://localhost:5123`. Öffne sie im Browser
   (Ctrl + Klick auf die Adresse). Klicke dich durch **Home**, **Counter** und **Weather**.
3. Beenden mit **Ctrl + C** im Terminal.

## Aufgabe 4: Eigene Seite «Über mich»

1. Erstelle die Datei `Tag2/MeinBlazor/Components/Pages/UeberMich.razor` mit diesem Grundgerüst:

   ```razor
   @page "/ueber-mich"
   @rendermode InteractiveServer

   <PageTitle>Über mich</PageTitle>

   <h1>Anna Muster</h1>

   @code {

   }
   ```

   Die Überschrift muss **deinen Namen** enthalten – genau so geschrieben wie in der ersten Zeile von `README.md`.
2. Trage die Seite im Menü ein. Öffne `Tag2/MeinBlazor/Components/Layout/NavMenu.razor` und füge **vor** `</nav>`
   einen weiteren Eintrag ein:

   ```razor
   <div class="nav-item px-3">
       <NavLink class="nav-link" href="ueber-mich">
           <span class="bi bi-list-nested-nav-menu" aria-hidden="true"></span> Über mich
       </NavLink>
   </div>
   ```

3. Baue die Seite aus – mit dem, was du in Aufgabe 2 gelernt hast (der Check sucht `@foreach`, `@onclick` und `@if`):
   - eine `List<string>` mit deinen Lieblingsdingen im `@code`-Block, angezeigt mit `@foreach` als Liste (`<ul>` / `<li>`),
   - einen Knopf `<button class="btn btn-primary" @onclick="...">`, der mehr Infos über dich ein- und ausblendet
     (`@if` und eine `bool`-Variable).

   Schau dir dazu die Seite `Counter.razor` an: Dort siehst du eine Variable, eine Methode und einen Knopf.
4. Starte das Projekt, klicke im Menü auf **Über mich** und probiere den Knopf aus.
5. Committen und pushen:

   ```powershell
   git add Tag2
   git commit -m "Tag 2: Blazor-Seite Über mich"
   git push
   ```

> Genau diese Schritte (Blazor-Projekt, eigene Seite mit deinem Namen, Eintrag im NavMenu, Push) zeigst du am
> **Tag 3 im Video**. Wenn du sie heute einmal sauber gemacht hast, geht das Video schnell.

## Aufgabe 5: Lerntagebuch

Schreibe in `README.md` unter `## Tag 2 – 01.12.2026` **mindestens 3 Sätze oder Stichpunkte**: Was habe ich heute gelernt?
Danach committen und pushen.

## Aufgabe 6: Abgeben und Check prüfen

1. `git status` zeigt `nothing to commit, working tree clean`? Alles gepusht?
2. Auf GitHub im Reiter **Actions**: grüner Haken ✅?
3. Bei ❌: Details-Seite öffnen, Tabelle «Was tun?» lesen, korrigieren, nochmals pushen.
   Lokal prüfen geht auch: `./pruefen.ps1`
4. **Erklär-Check:** Dein Partner zeigt auf eine beliebige Zeile in `Tag2/Basics/Program.cs` – du erklärst, was sie macht.
   Das prüft nicht GitHub, sondern dein Partner oder die Lehrperson.

---

## Checkliste: fertig wenn …

- [ ] **Docker:** `Tag1/docker.txt` enthält `Hello from Docker!`.
- [ ] **README:** Unter `## Tag 2` stehen **mindestens 3 Sätze oder Stichpunkte**.
- [ ] **`Tag2/Basics`** kompiliert und gibt die Zeilen aus Aufgabe 2 aus – mit for, if/else, while, Methode `Summe` und Liste/foreach.
      Die Vielfachen von 3 kommen aus einer Schleife.
- [ ] **`Tag2/MeinBlazor`** kompiliert.
- [ ] Es gibt eine **eigene Seite** (z. B. `/ueber-mich`) mit **deinem Namen**.
- [ ] Die Seite ist im **NavMenu** verlinkt.
- [ ] Die Seite hat eine **Liste** (`@foreach`) und einen **Knopf** (`@onclick`), der etwas ein- und ausblendet (`@if`).
- [ ] Auf GitHub ist im Reiter **Actions** der neueste Lauf **✅ grün** (Tag 1 und Tag 2).
- [ ] **Erklär-Check** (im Unterricht): Du kannst jede Zeile in `Tag2/Basics` erklären.

✅ **Alles grün? Dann bist du für heute fertig.** 🎉

---

## Ausblick: Tag 3 – Blended Learning (Samstag, 12.12.2026)

Am Tag 3 arbeitest du selbstständig und nimmst ein **Video** auf: neues Repository, Blazor-Projekt, eigene Seite
mit deinem Namen im NavMenu, Commit und Push. Abgabe bis **Montag, 14.12.2026, 23:59** – 10 Punkte, unter 4 Minuten
gibt es 2 Bonuspunkte. Die genaue Aufgabe erscheint am 12.12. im Kursmaterial.

## Für Schnelle (freiwillig, wird nicht geprüft)

1. **Rechner-Seite:** Eine Seite `/rechner` mit zwei Eingabefeldern (`<input @bind="zahl1" />`) und einem Knopf,
   der die Summe anzeigt.
2. **FizzBuzz:** Gib in `Tag2/Basics` die Zahlen 1–30 aus, aber statt Vielfachen von 3 «Fizz», von 5 «Buzz»
   und von 3 und 5 «FizzBuzz». Achtung: Die Zeilen aus Aufgabe 2 müssen trotzdem erscheinen.
3. **Lieblingsdinge erweitern:** Ein Eingabefeld und ein Knopf «Hinzufügen», der einen neuen Eintrag in die Liste schreibt.
4. **KI ausprobieren:** Lass dir von einem KI-Tool deine Seite `UeberMich.razor` Zeile für Zeile erklären
   ([Anleitung 07](../anleitungen/07_ki-tools.md)). Stimmt die Erklärung?
