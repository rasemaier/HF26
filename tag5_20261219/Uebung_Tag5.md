# Übung Tag 5 – 19.12.2026

Heute bringst du alles zusammen: Deine **Blazor-App** liest die Bücher aus deiner **PostgreSQL-Datenbank** von Tag 4,
zeigt sie an, fügt neue hinzu und löscht sie. Dazwischen übersetzt **Entity Framework Core** (EF Core) deinen C#-Code in SQL.

Die Folien von heute findest du im selben Ordner ([Tag5.pdf](Tag5.pdf)).

**Du bist fertig, wenn dein Repository auf GitHub einen grünen Haken ✅ hat.**
Die genaue Liste steht unten unter [Checkliste: fertig wenn …](#checkliste-fertig-wenn-).

> **Frist: Freitag, 08.01.2027, 23:59.** Grün bis zur Frist = **2 Punkte** für die Prüfung.
> Bei Tag 5 gibt es **keine Nachfrist** – am Tag danach ist die Prüfung.
> Details: [Punkte für die Prüfung](../README.md#punkte-für-die-prüfung).
>
> Ab heute prüft der Check **Tag 1 bis Tag 5**. Deine Punkte für frühere Tage sind sicher –
> der Haken wird aber erst wieder grün, wenn auch Tag 5 erfüllt ist.

---

## Aufgabe 1: Vorbereiten

1. Öffne dein Kurs-Repository in VS Code (**File → Open Folder…** → `C:\GitHub\HF26-<Vorname>`).
2. Öffne das Terminal (**Terminal → New Terminal**) und hole den neusten Stand:

   ```powershell
   git pull
   ```

3. Starte **Docker Desktop** und warte auf **Engine running**. Dann:

   ```powershell
   cd C:\GitHub\HF26-postgres
   docker compose up -d
   docker compose ps
   cd C:\GitHub\HF26-<Vorname>
   ```

   In der Spalte **STATUS** muss `Up … (healthy)` stehen.
4. Führe **`Tag4/datenbank.sql`** in VS Code nochmals ganz aus (Verbindung **HF26**, **▶ Run**). So hast du frische Tabellen
   `autor` und `buch` mit deinen Daten. Kontrolle: `SELECT * FROM buch;` zeigt deine Bücher.
5. Installiere das Werkzeug **dotnet-ef** (einmalig):

   ```powershell
   dotnet tool install --global dotnet-ef --version 10.*
   dotnet ef --version
   ```

   Die zweite Zeile muss eine Version **10.…** zeigen. Meldung *«ist bereits installiert»*? Dann
   `dotnet tool update --global dotnet-ef --version 10.*`. Meldung *«dotnet ef wurde nicht gefunden»*?
   Terminal schliessen, neues Terminal öffnen, nochmals versuchen.

## Theorie: Was macht Entity Framework Core?

Bis jetzt hast du SQL von Hand geschrieben. EF Core ist ein **O/R-Mapper**: Es macht aus jeder **Tabelle** eine
**C#-Klasse** und aus jeder **Zeile** ein **Objekt**. Du schreibst C#, EF Core schickt das passende SQL an PostgreSQL.

```text
PostgreSQL                         C# (EF Core)
────────────────────────────       ──────────────────────────────
Tabelle buch                  ◄──► Klasse Buch        (Models/Buch.cs)
Zeile  (1, 'Homo faber', …)   ◄──► Objekt  new Buch { Id = 1, Titel = "Homo faber", … }
Spalte titel                  ◄──► Eigenschaft  buch.Titel
Fremdschlüssel autor_id       ◄──► buch.AutorId  und  buch.Autor  (das ganze Autor-Objekt)
Datenbank hf26                ◄──► BibliothekContext  (Models/BibliothekContext.cs)
```

| SQL (Tag 4) | C# mit EF Core (heute) |
| --- | --- |
| `SELECT * FROM buch;` | `await Db.Buch.ToListAsync();` |
| `… ORDER BY titel` | `.OrderBy(b => b.Titel)` |
| `… WHERE seiten > 200` | `.Where(b => b.Seiten > 200)` |
| `… JOIN autor a ON b.autor_id = a.id` | `.Include(b => b.Autor)` |
| `INSERT INTO buch (…) VALUES (…);` | `Db.Buch.Add(buch);` und `await Db.SaveChangesAsync();` |
| `DELETE FROM buch WHERE id = 5;` | `Db.Buch.Remove(buch);` und `await Db.SaveChangesAsync();` |
| `UPDATE buch SET seiten = 208 WHERE id = 4;` | `buch.Seiten = 208;` und `await Db.SaveChangesAsync();` |

**Database First:** Die Tabellen gibt es schon (Tag 4). Mit `dotnet ef dbcontext scaffold` liest EF Core die Tabellen aus
der Datenbank und **erzeugt** die C#-Klassen für dich (Aufgabe 3).

> **KI heute: erklären lassen – nicht schreiben lassen.**
> Die Seite in Aufgabe 4 tippst du **selbst**. Ab Aufgabe 5 steht der Code bereit: Du fügst ihn ein, ergänzt einzelne
> Felder und Spalten und **verstehst**, was er macht. Wenn ein Fehler kommt, frag die KI nach einer *Erklärung*
> («Was bedeutet *Unable to resolve service for type BibliothekContext*?»), nicht nach der Lösung.
> Genau diese Schritte brauchst du an der Prüfung.

## Aufgabe 2: Blazor-Projekt `Tag5/Bibliothek`

1. Erstelle das Projekt und wechsle in den Projektordner:

   ```powershell
   dotnet new blazor -o Tag5/Bibliothek
   cd Tag5/Bibliothek
   ```

2. Öffne `Bibliothek.csproj`. Dort steht bei `<TargetFramework>` entweder `net10.0` oder `net11.0` –
   je nach .NET-Version auf deinem Laptop. Beides funktioniert, ändere nichts daran.
3. Installiere die zwei Pakete für EF Core mit PostgreSQL – **mit `--version 10.*`**, sonst kommt eine Version,
   die nicht zu .NET 10 passt (Fehler `NU1202`):

   ```powershell
   dotnet add package Npgsql.EntityFrameworkCore.PostgreSQL --version 10.*
   dotnet add package Microsoft.EntityFrameworkCore.Design --version 10.*
   ```

   | Paket | Wofür? |
   | --- | --- |
   | `Npgsql.EntityFrameworkCore.PostgreSQL` | EF Core spricht mit **PostgreSQL** |
   | `Microsoft.EntityFrameworkCore.Design` | braucht `dotnet ef` für den Befehl **scaffold** |

4. Starte das Projekt einmal (`dotnet run`), öffne die Adresse im Browser, beende mit **Ctrl + C**.

## Aufgabe 3: Verbindung zur Datenbank

1. Öffne `Tag5/Bibliothek/appsettings.json` und ergänze den **Connection String** (die «Adresse» deiner Datenbank).
   Achte auf das Komma nach `"AllowedHosts": "*"`:

   ```json
   {
     "Logging": {
       "LogLevel": {
         "Default": "Information",
         "Microsoft.AspNetCore": "Warning"
       }
     },
     "AllowedHosts": "*",
     "ConnectionStrings": {
       "Bibliothek": "Host=localhost;Port=5432;Database=hf26;Username=hf26;Password=hf26kurs"
     }
   }
   ```

   `hf26kurs` ist das Kurs-Passwort aus Anleitung 06. Hast du `hf26-postgres` mit einem anderen Passwort gestartet,
   schreibst du dein Passwort hin. Hast du in `docker-compose.yml` den Port auf `5433` geändert, schreibst du hier `Port=5433`.

   > Das Passwort steht so in deinem **privaten** Kurs-Repo. Für die Kurs-Datenbank auf deinem Laptop ist das in Ordnung.
   > In echten Projekten gehören Passwörter **nie** ins Repository (Stichwort für später: *User Secrets*).

2. Lass EF Core die Klassen erzeugen (eine Zeile, im Ordner `Tag5/Bibliothek`, Docker muss laufen):

   ```powershell
   dotnet ef dbcontext scaffold "Name=ConnectionStrings:Bibliothek" Npgsql.EntityFrameworkCore.PostgreSQL --output-dir Models --context BibliothekContext --no-onconfiguring --no-pluralize
   ```

   | Teil | Bedeutung |
   | --- | --- |
   | `"Name=ConnectionStrings:Bibliothek"` | Connection String aus `appsettings.json` verwenden |
   | `Npgsql.EntityFrameworkCore.PostgreSQL` | Die Datenbank ist PostgreSQL |
   | `--output-dir Models` | Die Klassen kommen in den Ordner `Models` |
   | `--context BibliothekContext` | So heisst die Klasse für die ganze Datenbank |
   | `--no-onconfiguring` | Den Connection String **nicht** in den Code schreiben (er steht in `appsettings.json`) |
   | `--no-pluralize` | Namen wie die Tabellen: `Db.Buch`, `Db.Autor` |

   Danach gibt es den Ordner **`Models`** mit `Autor.cs`, `Buch.cs` und `BibliothekContext.cs`. Schau sie dir an:
   Findest du die Spalten aus Tag 4 wieder? Wo steht der Fremdschlüssel?
3. Melde den `BibliothekContext` in **`Program.cs`** an. Ergänze oben zwei `using`-Zeilen:

   ```csharp
   using Bibliothek.Models;
   using Microsoft.EntityFrameworkCore;
   ```

   und **nach** `builder.Services.AddRazorComponents()…;` (vor `var app = builder.Build();`):

   ```csharp
   // Datenbank: Connection String aus appsettings.json
   builder.Services.AddDbContext<BibliothekContext>(options =>
       options.UseNpgsql(builder.Configuration.GetConnectionString("Bibliothek")));
   ```

4. `dotnet build` muss ohne Fehler durchlaufen. Dann committen und pushen (aus dem Hauptordner):

   ```powershell
   cd ..\..
   git add Tag5
   git commit -m "Tag 5: Blazor-Projekt mit EF Core verbunden"
   git push
   ```

## EF-Detektive (im Unterricht zu zweit)

Die Karten erscheinen nacheinander auf dem Beamer (je ca. 5 Minuten). Daten wie bei den SQL-Detektiven von Tag 4
(Dürrenmatt 3 Bücher, Frisch 2, Rowling 2, Dicker 0).

Pro Karte: **Vorhersagen** (aufschreiben, nicht ausführen, keine KI) → **Falle** beantworten → **Übersetzen** in SQL.

### Karte 1: C# wird SQL

```csharp
var dicke = await Db.Buch
    .Where(b => b.Seiten > 200)
    .OrderByDescending(b => b.Jahr)
    .ToListAsync();
```

- **Falle:** Wie viele Bücher sind in `dicke`? Welches zuerst?
- **Übersetzen:** Welche SQL-Abfrage schickt EF Core an PostgreSQL?

<details><summary>Auflösung</summary>

4 Bücher, zuerst «Harry Potter und die Kammer des Schreckens» (1998). Genau das Ergebnis von Karte 1 an Tag 4:
`SELECT * FROM buch WHERE seiten > 200 ORDER BY jahr DESC;`
`b => b.Seiten > 200` heisst: «für jedes Buch `b`: hat es mehr als 200 Seiten?». Erst `ToListAsync()` schickt die Abfrage wirklich ab.

</details>

### Karte 2: der vergessene JOIN

```razor
@foreach (var buch in buecher)
{
    <p>@buch.Titel von @buch.Autor.Nachname</p>
}

@code {
    // ...
    buecher = await Db.Buch.ToListAsync();
}
```

- **Falle:** Die Seite stürzt ab: `NullReferenceException`. Warum?
- **Übersetzen:** Was fehlt in C#? Was hättest du in SQL geschrieben?

<details><summary>Auflösung</summary>

`Db.Buch.ToListAsync()` holt nur die Tabelle `buch`. `buch.AutorId` ist gefüllt, aber `buch.Autor` ist `null` –
der Autor wurde nicht mitgeladen. Lösung: `Db.Buch.Include(b => b.Autor).ToListAsync()` – das ist der
`JOIN autor a ON b.autor_id = a.id` aus Karte 2 von Tag 4.

</details>

### Karte 3: gespeichert?

```csharp
var buch = new Buch { Titel = "Andorra", Jahr = 1961, Seiten = 128, AutorId = 2 };
Db.Buch.Add(buch);
```

- **Falle:** Das Buch erscheint nicht in `SELECT * FROM buch;`. Warum?
- **Übersetzen:** Welcher SQL-Befehl wird nach der fehlenden Zeile ausgeführt?

<details><summary>Auflösung</summary>

`Add` merkt sich das Buch nur im Speicher. Erst `await Db.SaveChangesAsync();` schickt
`INSERT INTO buch (titel, jahr, seiten, autor_id) VALUES ('Andorra', 1961, 128, 2);` an die Datenbank.
Danach hat `buch.Id` die neue Nummer aus `SERIAL`.

</details>

### Karte 4: der Fremdschlüssel schlägt zurück

```csharp
var frisch = await Db.Autor.FirstAsync(a => a.Nachname == "Frisch");
Db.Autor.Remove(frisch);
await Db.SaveChangesAsync();
```

- **Falle:** `SaveChangesAsync` wirft eine `DbUpdateException`. Warum? (Tipp: Karte 4 von Tag 4.)
- **Übersetzen:** Welches SQL läuft, und was müsstest du vorher löschen?

<details><summary>Auflösung</summary>

EF Core schickt `DELETE FROM autor WHERE id = 2;` – PostgreSQL meldet `violates foreign key constraint`,
weil «Homo faber» und «Andorra» noch auf Max Frisch zeigen. Der Fremdschlüssel schützt die Daten, egal ob
das SQL von dir oder von EF Core kommt. Zuerst die Bücher von Frisch löschen, dann den Autor.

</details>

## Aufgabe 4: Seite «Bücher» – anzeigen

1. Erstelle die Datei `Tag5/Bibliothek/Components/Pages/Buecher.razor` und tippe ab – nicht kopieren:

   ```razor
   @page "/buecher"
   @rendermode InteractiveServer
   @using Microsoft.EntityFrameworkCore
   @using Bibliothek.Models
   @inject BibliothekContext Db

   <PageTitle>Bücher</PageTitle>

   <h1>Bücher</h1>

   @if (buecher == null)
   {
       <p><em>Bücher werden geladen …</em></p>
   }
   else
   {
       <table class="table">
           <thead>
               <tr>
                   <th>Titel</th>
                   <th>Jahr</th>
                   <th>Autor</th>
               </tr>
           </thead>
           <tbody>
               @foreach (var buch in buecher)
               {
                   <tr>
                       <td>@buch.Titel</td>
                       <td>@buch.Jahr</td>
                       <td>@buch.Autor.Vorname @buch.Autor.Nachname</td>
                   </tr>
               }
           </tbody>
       </table>
   }

   @code {
       private List<Buch>? buecher;

       // Beim Öffnen der Seite die Bücher aus der Datenbank holen
       protected override async Task OnInitializedAsync()
       {
           await Laden();
       }

       private async Task Laden()
       {
           // Include = JOIN: zu jedem Buch den Autor mitladen
           buecher = await Db.Buch.Include(b => b.Autor).OrderBy(b => b.Titel).ToListAsync();
       }
   }
   ```

   | Zeile | Bedeutung |
   | --- | --- |
   | `@rendermode InteractiveServer` | Die Seite reagiert auf Knöpfe (brauchst du ab Aufgabe 5) |
   | `@inject BibliothekContext Db` | Blazor gibt dir den `BibliothekContext` aus `Program.cs` – unter dem Namen `Db` |
   | `OnInitializedAsync` | läuft automatisch beim Öffnen der Seite |

2. Ergänze die Tabelle selbst um eine Spalte **Seiten**.
3. Trage die Seite in `Components/Layout/NavMenu.razor` ein (wie «Über mich» an Tag 2) – mit `href="buecher"`
   und dem Text **Bücher**.
4. Starte die App (`dotnet run` im Ordner `Tag5/Bibliothek`) und klicke auf **Bücher**: Erscheinen deine Bücher aus Tag 4?
5. Committen und pushen (`git add Tag5`, `git commit -m "Tag 5: Seite Bücher"`, `git push` im Hauptordner).

## Aufgabe 5: Buch hinzufügen

Unter der Tabelle soll ein kleines Formular stehen: **Titel**, **Jahr**, **Seiten**, **Autor** und ein Knopf **Hinzufügen**.
Der Code dafür steht bereit. Du **kopierst** ihn, schreibst **keine Methode selbst** und ergänzt am Schluss das Feld **Seiten**.

1. **`@code`-Block ersetzen.** Lösche in `Buecher.razor` den ganzen alten Block von `@code {` bis zur letzten `}` der Datei
   und füge dafür diesen ein. Er enthält schon alles für Aufgabe 5 **und** 6:

   ```csharp
   @code {
       private List<Buch>? buecher;
       private List<Autor> autoren = new();

       // Für jedes Feld im Formular eine Variable
       private string neuTitel = "";
       private int? neuJahr;
       private int? neuSeiten;
       private int neuAutorId;
       private string? meldung;

       // Beim Öffnen der Seite: Bücher und Autoren aus der Datenbank holen
       protected override async Task OnInitializedAsync()
       {
           await Laden();
       }

       // SELECT: Include = JOIN, zu jedem Buch den Autor mitladen
       private async Task Laden()
       {
           buecher = await Db.Buch.Include(b => b.Autor).OrderBy(b => b.Titel).ToListAsync();
           autoren = await Db.Autor.OrderBy(a => a.Nachname).ToListAsync();
       }

       // INSERT: neues Buch speichern
       private async Task Hinzufuegen()
       {
           if (neuTitel == "" || neuAutorId == 0)
           {
               meldung = "Bitte Titel und Autor ausfüllen.";
               return;
           }

           // Neues Buch mit den Werten aus dem Formular
           var buch = new Buch
           {
               Titel = neuTitel,
               Jahr = neuJahr,
               Seiten = neuSeiten,
               AutorId = neuAutorId
           };
           Db.Buch.Add(buch);
           await Db.SaveChangesAsync();
           meldung = $"«{buch.Titel}» wurde gespeichert.";

           // Formular leeren und Tabelle neu laden
           neuTitel = "";
           neuJahr = null;
           neuSeiten = null;
           neuAutorId = 0;
           await Laden();
       }

       // DELETE: dieses Buch löschen
       private async Task Loeschen(Buch buch)
       {
           Db.Buch.Remove(buch);
           await Db.SaveChangesAsync();
           meldung = $"«{buch.Titel}» wurde gelöscht.";
           await Laden();
       }
   }
   ```

2. **Formular einfügen.** Kopiere es **zwischen** die Tabelle und `@code`, also nach der `}`, die das `else` schliesst:

   ```razor
   <h2>Neues Buch</h2>

   <div class="mb-2">
       <label class="form-label">Titel</label>
       <input class="form-control" @bind="neuTitel" />
   </div>
   <div class="mb-2">
       <label class="form-label">Jahr</label>
       <input class="form-control" type="number" @bind="neuJahr" />
   </div>
   <div class="mb-2">
       <label class="form-label">Autor</label>
       <select class="form-select" @bind="neuAutorId">
           <option value="0">– bitte wählen –</option>
           @foreach (var autor in autoren)
           {
               <option value="@autor.Id">@autor.Vorname @autor.Nachname</option>
           }
       </select>
   </div>
   <button class="btn btn-primary" @onclick="Hinzufuegen">Hinzufügen</button>

   @if (meldung != null)
   {
       <p class="mt-2">@meldung</p>
   }
   ```

3. **Das machst du:** Im Formular fehlt das Feld **Seiten**. Kopiere die vier Zeilen von **Jahr** (`<div …>` bis `</div>`),
   füge sie direkt darunter ein und ändere zwei Stellen: die Beschriftung und die Variable bei `@bind` (`neuSeiten`).
   Im `@code`-Block musst du nichts ändern, dort ist `neuSeiten` schon vorbereitet.
4. Starte die App neu (**Ctrl + C**, dann `dotnet run`) und füge ein Buch mit Jahr und Seiten hinzu.
   Kontrolliere in VS Code mit `SELECT * FROM buch;` – ist es **wirklich in der Datenbank**, auch mit den Seiten?
5. Suche diese Zeilen im Code und lies, was sie machen:

   | Zeile | Bedeutung |
   | --- | --- |
   | `@bind="neuTitel"` | verbindet das Eingabefeld mit der Variablen `neuTitel` |
   | `@onclick="Hinzufuegen"` | ein Klick auf den Knopf startet die Methode `Hinzufuegen()` |
   | `new Buch { Titel = neuTitel, … }` | neues Buch mit den Werten aus dem Formular |
   | `Db.Buch.Add(buch);` | merkt das Buch zum Speichern vor |
   | `await Db.SaveChangesAsync();` | schickt das `INSERT` an die Datenbank (Karte 3!) |
   | `await Laden();` | holt die Bücher neu, damit die Tabelle stimmt |

## Aufgabe 6: Spalten ergänzen und Buch löschen

Die Methode `Loeschen` ist seit Aufgabe 5 schon da. Es fehlen nur noch Spalten in der Tabelle.

1. **Knopf einfügen:** Ergänze in der Tabelle eine letzte Spalte. Im `<thead>` nach `<th>Autor</th>`:

   ```razor
   <th></th>
   ```

   und im `@foreach` nach der Zeile mit dem Autor:

   ```razor
   <td><button class="btn btn-danger btn-sm" @onclick="() => Loeschen(buch)">Löschen</button></td>
   ```

   `() => Loeschen(buch)` heisst: «beim Klick `Loeschen` mit **diesem** Buch aufrufen».
2. **Das machst du:** Ergänze zwischen **Autor** und dem Knopf eine Spalte **Land** mit dem Land des Autors.
   Es braucht wie bei **Seiten** (Aufgabe 4) zwei Zeilen: ein `<th>` und ein `<td>`.

   <details><summary>Tipp</summary>

   Das Land steht nicht beim Buch, sondern beim Autor: `@buch.Autor.Land`. Der Autor ist dank `Include` schon geladen.

   </details>

3. Schau dir im `@code`-Block die Methode `Loeschen` an. Was ist gleich wie bei `Hinzufuegen`, was ist anders?
4. Teste: Lösche dein neues Buch. Kontrolliere mit `SELECT * FROM buch;` in VS Code.
5. Committen und pushen (im Hauptordner):

   ```powershell
   git add Tag5
   git commit -m "Tag 5: Buecher hinzufuegen und loeschen"
   git push
   ```

> Deine Datenbank `hf26` hat sich jetzt verändert. Mit `Tag4/datenbank.sql` stellst du den Anfangszustand jederzeit wieder her.

## Aufgabe 7: Lerntagebuch

Schreibe in `README.md` unter `## Tag 5 – 19.12.2026` **mindestens 3 Sätze oder Stichpunkte**: Was habe ich heute gelernt?
Danach committen und pushen.

## Aufgabe 8: Abgeben und Check prüfen

1. `git status` zeigt `nothing to commit, working tree clean`? Alles gepusht?
2. Auf GitHub im Reiter **Actions**: grüner Haken ✅? Der Job **tag5** startet eine leere PostgreSQL-Datenbank,
   füllt sie mit deiner `Tag4/datenbank.sql`, **startet deine App** und ruft die Seite `/buecher` auf:
   Stehen dort alle Bücher mit Autor? Dazu kontrolliert er Paket, DbContext, `appsettings.json`, `Program.cs`
   und ob es Hinzufügen und Löschen gibt.
3. Bei ❌: Details-Seite öffnen, Tabelle «Was tun?» lesen, korrigieren, nochmals pushen.
   Lokal prüfen: `./pruefen.ps1` – Docker Desktop muss laufen und `hf26-postgres` gestartet sein.
   Der Check verwendet eine eigene Test-Datenbank `hf26_check`, deine Daten in `hf26` bleiben unberührt.
4. **Erklär-Check:** Dein Partner zeigt auf eine beliebige Zeile in `Buecher.razor` – du erklärst, was sie macht.

---

## Checkliste: fertig wenn …

- [ ] **README:** Unter `## Tag 5` stehen **mindestens 3 Sätze oder Stichpunkte**.
- [ ] Blazor-Projekt **`Tag5/Bibliothek`** kompiliert, mit dem Paket `Npgsql.EntityFrameworkCore.PostgreSQL`.
- [ ] **`Models/BibliothekContext.cs`** mit den Tabellen `buch` und `autor` (mit scaffold erzeugt).
- [ ] Connection String in **`appsettings.json`**, `AddDbContext` in **`Program.cs`**.
- [ ] Seite **`/buecher`** im NavMenu, zeigt beim Öffnen **alle Bücher mit Autor**.
- [ ] **Hinzufügen** (Eingabefelder mit `@bind`, `Add` + `SaveChangesAsync`) und **Löschen** (Knopf, `Remove` + `SaveChangesAsync`).
- [ ] `Tag4/datenbank.sql` ist noch da und läuft (der Check braucht sie).
- [ ] Auf GitHub ist im Reiter **Actions** der neueste Lauf **✅ grün** (Tag 1 bis Tag 5).
- [ ] **Erklär-Check** (im Unterricht): Du kannst jede Zeile in `Buecher.razor` erklären.

✅ **Alles grün? Dann bist du für heute fertig.** 🎉

---

## Prüfungsvorbereitung (Prüfung: Samstag, 09.01.2027)

An der Prüfung arbeitest du **praktisch** auf deinem Laptop – mit allem, was wir an den fünf Kurstagen gemacht haben.
Erlaubt ist alles ausser Kommunikationstools ([Prüfungsregeln](../README.md#prüfungsregeln)).

**Kannst du das – ohne nachzuschauen, wie es geht?**

| Thema | Das solltest du können | Geübt an |
| --- | --- | --- |
| Git und GitHub | Repository erstellen, klonen, `git add` / `commit` / `push`, sinnvolle Commit-Nachricht | Tag 1, Tag 3 |
| C# | Variablen, `if`/`else`, Schleifen, Methoden, Listen | Tag 2 |
| Blazor | Projekt erstellen, Seite mit `@page`, Eintrag im NavMenu, `@foreach`, `@onclick`, `@if` | Tag 2, Tag 3 |
| Datenbank | Tabellen mit Primär- und Fremdschlüssel, `INSERT`, `SELECT` mit `WHERE` / `ORDER BY` / `JOIN` / `GROUP BY`, `UPDATE`, `DELETE` | Tag 4 |
| EF Core | Pakete installieren, scaffold, `Program.cs`, Daten anzeigen, hinzufügen, löschen | Tag 5 |

**Vor der Prüfung zu Hause testen** (an der Prüfung bleibt keine Zeit für Installationen):

- [ ] `git --version`, `dotnet --version` (10.… oder 11.…), `dotnet ef --version` (10.…)
- [ ] Docker Desktop startet, `docker compose ps` im Ordner `HF26-postgres` zeigt `healthy`
- [ ] VS Code verbindet sich mit der Datenbank (Verbindung **HF26**)
- [ ] Du kannst dich bei GitHub anmelden und pushen
- [ ] Übe einmal **alles am Stück**: neues Repo → Blazor-Projekt → Tabelle in der DB → scaffold → Seite mit Anzeigen,
      Hinzufügen, Löschen → push. Wie lange brauchst du?

## Für Schnelle (freiwillig, wird nicht geprüft)

1. **Bearbeiten (UPDATE):** Ein Knopf **Bearbeiten** pro Buch füllt das Formular mit den Werten des Buches. **Speichern**
   ändert die Eigenschaften (`buch.Seiten = …`) und ruft `SaveChangesAsync()` auf – ohne `Add`. Warum braucht es kein `Add`?
2. **Suchen:** Ein Eingabefeld filtert die Liste: `.Where(b => b.Titel.Contains(suchtext))`. Welches SQL entsteht?
   (Tipp: Im Terminal erscheint das SQL, wenn du in `appsettings.Development.json` `"Microsoft.EntityFrameworkCore.Database.Command": "Information"` unter `LogLevel` einträgst.)
3. **Autoren-Seite:** Eine zweite Seite `/autoren` zeigt alle Autoren mit der Anzahl ihrer Bücher
   (`a.Buch.Count` und `Include(a => a.Buch)`) – auch die mit 0. Vergleiche mit Karte 3 von Tag 4.
4. **Fehler abfangen:** Was passiert, wenn du einen Autor mit Büchern löschst (Karte 4)? Fange die `DbUpdateException`
   mit `try` / `catch` ab und zeige eine verständliche Meldung an.
5. **KI ausprobieren:** Lass dir von einem KI-Tool deine `Buecher.razor` erklären ([Anleitung 07](../anleitungen/07_ki-tools.md)).
   Stimmt die Erklärung mit der Tabelle in der Theorie überein?
