# Lösung Schritt für Schritt: Tierpraxis

Die ausführliche Lösung zur [Prüfungsvorbereitung](Uebung_Pruefungsvorbereitung.md).

> **Zuerst selbst versuchen.** Hängst du fest, lies nur den Schritt, den du gerade brauchst. Dann schliesst du die Lösung und machst
> ohne sie weiter. Abtippen hilft mehr als kopieren.

| Schritt | Was entsteht |
| --- | --- |
| [1](#schritt-1-repository) | Repository auf GitHub und auf deinem Laptop |
| [2](#schritt-2-docker) | PostgreSQL läuft in Docker |
| [3](#schritt-3-tabellen) | Tabellen und Daten |
| [4](#schritt-4-abfragen) | SQL-Abfragen |
| [5](#schritt-5-blazor-und-ef-core) | Blazor-Projekt, mit der Datenbank verbunden |
| [6](#schritt-6-anzeigen) | Seite `/tiere` zeigt die Daten |
| [7](#schritt-7-hinzufügen-und-löschen) | Formular und Löschen |

Die Befehle sind für Windows. Auf dem Mac liegt der Ordner unter `~/GitHub` statt `C:\GitHub`, in Pfaden steht `/` statt `\`.

---

## Schritt 1: Repository

1. Öffne <https://github.com/new> und fülle aus:
   - **Repository name:** `Uebung-Tierpraxis`
   - **Private**
   - **Add README:** einschalten
   - **Add .gitignore:** Vorlage **VisualStudio**
   - **Create repository**
2. Grüner Knopf **Code** → **HTTPS** → Adresse kopieren. Dann im Terminal:

   ```powershell
   cd C:\GitHub
   git clone https://github.com/<dein-username>/Uebung-Tierpraxis.git
   cd Uebung-Tierpraxis
   code .
   ```

3. Ab jetzt arbeitest du im Terminal von VS Code (**Terminal → New Terminal**).

**Kontrolle:** Das Terminal zeigt `PS C:\GitHub\Uebung-Tierpraxis>`, und `git status` meldet keinen Fehler.

---

## Schritt 2: Docker

1. Starte **Docker Desktop** und warte auf **Engine running**.
2. Lege im Hauptordner die Datei `docker-compose.yml` an. Die Einrückung muss stimmen (Leerzeichen, keine Tabs):

   ```yaml
   services:
     postgres:
       image: postgres:17
       container_name: tierpraxis-postgres
       environment:
         POSTGRES_USER: praxis
         POSTGRES_PASSWORD: praxis123
         POSTGRES_DB: tierpraxis
       ports:
         - "5433:5432"
       volumes:
         - tierpraxis-pgdata:/var/lib/postgresql/data

   volumes:
     tierpraxis-pgdata:
   ```

   | Zeile | Bedeutung |
   | --- | --- |
   | `"5433:5432"` | links der Port auf deinem Laptop, rechts der Port im Container |
   | `volumes` | hier bleiben die Daten, auch wenn der Container gestoppt wird |

3. Starte die Datenbank:

   ```powershell
   docker compose up -d
   docker compose ps
   ```

4. Verbinde VS Code: Elefant-Symbol → **Add Connection**.

   | Feld | Wert |
   | --- | --- |
   | Server name | `localhost` |
   | User name | `praxis` |
   | Password | `praxis123` |
   | Database name | `tierpraxis` |
   | Connection name | `Tierpraxis` |
   | **Advanced** → Port | `5433` |

   **Test Connection** → **Save & Connect**.
5. Committen und pushen:

   ```powershell
   git add .
   git commit -m "PostgreSQL mit Docker Compose"
   git push
   ```

**Kontrolle:** `docker compose ps` zeigt `tierpraxis-postgres` mit `Up …` und `0.0.0.0:5433->5432/tcp`.

---

## Schritt 3: Tabellen

1. Lege im Hauptordner `datenbank.sql` an:

   ```sql
   -- tier zuerst loeschen: tier zeigt mit besitzer_id auf besitzer.
   DROP TABLE IF EXISTS tier;
   DROP TABLE IF EXISTS besitzer;

   CREATE TABLE besitzer (
       id        SERIAL PRIMARY KEY,
       vorname   VARCHAR(50) NOT NULL,
       nachname  VARCHAR(50) NOT NULL,
       ort       VARCHAR(50)
   );

   CREATE TABLE tier (
       id           SERIAL PRIMARY KEY,
       name         VARCHAR(50) NOT NULL,
       art          VARCHAR(50) NOT NULL,
       geburtsjahr  INTEGER,
       besitzer_id  INTEGER NOT NULL REFERENCES besitzer(id)
   );

   INSERT INTO besitzer (vorname, nachname, ort) VALUES ('Anna', 'Keller', 'Zürich');
   INSERT INTO besitzer (vorname, nachname, ort) VALUES ('Marco', 'Bianchi', 'Bern');
   INSERT INTO besitzer (vorname, nachname, ort) VALUES ('Sofia', 'Weber', 'Winterthur');
   INSERT INTO besitzer (vorname, nachname, ort) VALUES ('Luca', 'Meier', 'Basel');

   INSERT INTO tier (name, art, geburtsjahr, besitzer_id) VALUES ('Bello', 'Hund', 2019, 1);
   INSERT INTO tier (name, art, geburtsjahr, besitzer_id) VALUES ('Minka', 'Katze', 2021, 1);
   INSERT INTO tier (name, art, geburtsjahr, besitzer_id) VALUES ('Rocky', 'Hund', 2016, 2);
   INSERT INTO tier (name, art, geburtsjahr, besitzer_id) VALUES ('Kiwi', 'Wellensittich', 2022, 1);
   INSERT INTO tier (name, art, geburtsjahr, besitzer_id) VALUES ('Luna', 'Katze', 2018, 3);
   INSERT INTO tier (name, art, geburtsjahr, besitzer_id) VALUES ('Hoppel', 'Kaninchen', 2023, 3);
   ```

   **Die Reihenfolge ist entscheidend:** `tier` zeigt auf `besitzer`. Darum löschst du `tier` zuerst und legst `besitzer` zuerst an.
   Luca Meier hat absichtlich noch kein Tier.
2. Wähle oben die Verbindung **Tierpraxis** und führe die ganze Datei mit **▶ Run** aus. Führe sie gleich nochmals aus.

   Plan B im Terminal, wenn VS Code nicht will:

   ```powershell
   docker cp datenbank.sql tierpraxis-postgres:/tmp/datenbank.sql
   docker exec tierpraxis-postgres psql -U praxis -d tierpraxis -f /tmp/datenbank.sql
   ```

3. Committen und pushen:

   ```powershell
   git add .
   git commit -m "Tabellen besitzer und tier mit Daten"
   git push
   ```

**Kontrolle:** `SELECT * FROM tier;` zeigt 6 Zeilen, `SELECT * FROM besitzer;` zeigt 4 Zeilen.

---

## Schritt 4: Abfragen

1. Lege im Hauptordner `abfragen.sql` an:

   ```sql
   -- 1. Alle Tiere, die vor 2020 geboren sind, das aelteste zuerst
   SELECT name, art, geburtsjahr
   FROM tier
   WHERE geburtsjahr < 2020
   ORDER BY geburtsjahr;

   -- 2. Jedes Tier mit Vor- und Nachname des Besitzers
   SELECT t.name, t.art, b.vorname, b.nachname
   FROM tier t
   JOIN besitzer b ON t.besitzer_id = b.id;

   -- 3. Anzahl Tiere pro Besitzer
   SELECT b.vorname, b.nachname, COUNT(*) AS anzahl
   FROM besitzer b
   JOIN tier t ON t.besitzer_id = b.id
   GROUP BY b.id, b.vorname, b.nachname;

   -- 4. Anna Keller ist nach Luzern umgezogen
   UPDATE besitzer SET ort = 'Luzern' WHERE id = 1;

   -- 5. Das Tier mit der id 6 loeschen
   DELETE FROM tier WHERE id = 6;
   ```

2. Führe jede Abfrage einzeln aus (markieren, **▶ Run**). Mit den Daten aus Schritt 3 bekommst du:

   | Nr. | Ergebnis |
   | --- | --- |
   | 1 | Rocky (2016), Luna (2018), Bello (2019) |
   | 2 | 6 Zeilen, jedes Tier mit Besitzer |
   | 3 | Anna Keller 3, Sofia Weber 2, Marco Bianchi 1 (die Reihenfolge kann anders sein) |
   | 4 | 1 Zeile geändert |
   | 5 | 1 Zeile gelöscht |

   Luca Meier fehlt bei Nr. 3: Ein `JOIN` zeigt nur Besitzer, die ein Tier haben. Mit `LEFT JOIN` und `COUNT(t.id)` erscheint er mit 0.
3. Führe `datenbank.sql` nochmals ganz aus, damit alle Daten wieder da sind.
4. Committen und pushen:

   ```powershell
   git add .
   git commit -m "SQL-Abfragen"
   git push
   ```

---

## Schritt 5: Blazor und EF Core

1. Erstelle das Projekt im Hauptordner und installiere die zwei Pakete:

   ```powershell
   dotnet new blazor -o Tierpraxis
   cd Tierpraxis
   dotnet add package Npgsql.EntityFrameworkCore.PostgreSQL --version 10.*
   dotnet add package Microsoft.EntityFrameworkCore.Design --version 10.*
   ```

2. Ergänze in `Tierpraxis/appsettings.json` den Connection String. Nach `"AllowedHosts": "*"` braucht es ein Komma:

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
       "Tierpraxis": "Host=localhost;Port=5433;Database=tierpraxis;Username=praxis;Password=praxis123"
     }
   }
   ```

   Diese Werte müssen zu deiner `docker-compose.yml` passen.
3. Lass EF Core die Klassen erzeugen. Der Befehl ist **eine** Zeile, du stehst im Ordner `Tierpraxis`, und Docker läuft:

   ```powershell
   dotnet ef dbcontext scaffold "Name=ConnectionStrings:Tierpraxis" Npgsql.EntityFrameworkCore.PostgreSQL --output-dir Models --context TierpraxisContext --no-onconfiguring --no-pluralize
   ```

   Danach gibt es im Ordner `Models` die Dateien `Besitzer.cs`, `Tier.cs` und `TierpraxisContext.cs`.
4. Ergänze `Program.cs`. Ganz oben:

   ```csharp
   using Tierpraxis.Models;
   using Microsoft.EntityFrameworkCore;
   ```

   Und **vor** `var app = builder.Build();`:

   ```csharp
   // Datenbank: Connection String aus appsettings.json
   builder.Services.AddDbContext<TierpraxisContext>(options =>
       options.UseNpgsql(builder.Configuration.GetConnectionString("Tierpraxis")));
   ```

5. Kontrollieren, committen und pushen:

   ```powershell
   dotnet build
   cd ..
   git add .
   git commit -m "Blazor-Projekt mit EF Core verbunden"
   git push
   ```

**Kontrolle:** `dotnet build` meldet 0 Fehler. Auf GitHub siehst du den Ordner `Tierpraxis`, aber kein `bin` und kein `obj`.

---

## Schritt 6: Anzeigen

1. Lege `Tierpraxis/Components/Pages/Tiere.razor` an:

   ```razor
   @page "/tiere"
   @rendermode InteractiveServer
   @using Microsoft.EntityFrameworkCore
   @using Tierpraxis.Models
   @inject TierpraxisContext Db

   <PageTitle>Tiere</PageTitle>

   <h1>Tiere</h1>

   @if (tiere == null)
   {
       <p><em>Tiere werden geladen …</em></p>
   }
   else
   {
       <p>@tiere.Count Tiere in der Praxis.</p>

       <table class="table">
           <thead>
               <tr>
                   <th>Name</th>
                   <th>Art</th>
                   <th>Geburtsjahr</th>
                   <th>Alter</th>
                   <th>Besitzer</th>
               </tr>
           </thead>
           <tbody>
               @foreach (var tier in tiere)
               {
                   <tr>
                       <td>@tier.Name</td>
                       <td>@tier.Art</td>
                       <td>@tier.Geburtsjahr</td>
                       <td>@(DateTime.Now.Year - tier.Geburtsjahr)</td>
                       <td>@tier.Besitzer.Vorname @tier.Besitzer.Nachname</td>
                   </tr>
               }
           </tbody>
       </table>
   }

   @code {
       private List<Tier>? tiere;

       // läuft automatisch beim Öffnen der Seite
       protected override async Task OnInitializedAsync()
       {
           await Laden();
       }

       private async Task Laden()
       {
           // Include = JOIN: zu jedem Tier den Besitzer mitladen
           tiere = await Db.Tier.Include(t => t.Besitzer).OrderBy(t => t.Name).ToListAsync();
       }
   }
   ```

2. Ergänze in `Tierpraxis/Components/Layout/NavMenu.razor` **vor** `</nav>`:

   ```razor
   <div class="nav-item px-3">
       <NavLink class="nav-link" href="tiere">
           <span class="bi bi-list-nested-nav-menu" aria-hidden="true"></span> Tiere
       </NavLink>
   </div>
   ```

3. Starte die App und klicke im Menü auf **Tiere**:

   ```powershell
   cd Tierpraxis
   dotnet run
   ```

   Beenden mit **Ctrl + C**.
4. Committen und pushen:

   ```powershell
   cd ..
   git add .
   git commit -m "Seite Tiere zeigt alle Tiere an"
   git push
   ```

**Kontrolle:** Alle 6 Tiere erscheinen mit Alter und Besitzer, Bello zuerst.

---

## Schritt 7: Hinzufügen und löschen

Das ist neu gegenüber Schritt 6:

- **Tabelle:** eine Spalte mit dem Knopf **Löschen**
- **Unter der Tabelle:** das Formular und die Meldung
- **Im `@code`-Block:** Variablen für das Formular, `Hinzufuegen()` und `Loeschen()`. In `Laden()` werden auch die Besitzer geladen.

1. So sieht die **ganze** Datei `Tiere.razor` am Schluss aus:

   ```razor
   @page "/tiere"
   @rendermode InteractiveServer
   @using Microsoft.EntityFrameworkCore
   @using Tierpraxis.Models
   @inject TierpraxisContext Db

   <PageTitle>Tiere</PageTitle>

   <h1>Tiere</h1>

   @if (tiere == null)
   {
       <p><em>Tiere werden geladen …</em></p>
   }
   else
   {
       <p>@tiere.Count Tiere in der Praxis.</p>

       <table class="table">
           <thead>
               <tr>
                   <th>Name</th>
                   <th>Art</th>
                   <th>Geburtsjahr</th>
                   <th>Alter</th>
                   <th>Besitzer</th>
                   <th></th>
               </tr>
           </thead>
           <tbody>
               @foreach (var tier in tiere)
               {
                   <tr>
                       <td>@tier.Name</td>
                       <td>@tier.Art</td>
                       <td>@tier.Geburtsjahr</td>
                       <td>@(DateTime.Now.Year - tier.Geburtsjahr)</td>
                       <td>@tier.Besitzer.Vorname @tier.Besitzer.Nachname</td>
                       <td><button class="btn btn-danger btn-sm" @onclick="() => Loeschen(tier)">Löschen</button></td>
                   </tr>
               }
           </tbody>
       </table>
   }

   <h2>Neues Tier</h2>

   <div class="mb-2">
       <label class="form-label">Name</label>
       <input class="form-control" @bind="neuName" />
   </div>
   <div class="mb-2">
       <label class="form-label">Art</label>
       <input class="form-control" @bind="neuArt" />
   </div>
   <div class="mb-2">
       <label class="form-label">Geburtsjahr</label>
       <input class="form-control" type="number" @bind="neuGeburtsjahr" />
   </div>
   <div class="mb-2">
       <label class="form-label">Besitzer</label>
       <select class="form-select" @bind="neuBesitzerId">
           <option value="0">– bitte wählen –</option>
           @foreach (var b in besitzer)
           {
               <option value="@b.Id">@b.Vorname @b.Nachname</option>
           }
       </select>
   </div>
   <button class="btn btn-primary" @onclick="Hinzufuegen">Hinzufügen</button>

   <p>@meldung</p>

   @code {
       private List<Tier>? tiere;
       private List<Besitzer> besitzer = new();

       private string neuName = "";
       private string neuArt = "";
       private int? neuGeburtsjahr;
       private int neuBesitzerId;
       private string meldung = "";

       // läuft automatisch beim Öffnen der Seite
       protected override async Task OnInitializedAsync()
       {
           await Laden();
       }

       private async Task Laden()
       {
           // Include = JOIN: zu jedem Tier den Besitzer mitladen
           tiere = await Db.Tier.Include(t => t.Besitzer).OrderBy(t => t.Name).ToListAsync();
           besitzer = await Db.Besitzer.OrderBy(b => b.Nachname).ToListAsync();
       }

       private async Task Hinzufuegen()
       {
           if (neuName == "" || neuArt == "" || neuBesitzerId == 0)
           {
               meldung = "Bitte Name, Art und Besitzer ausfüllen.";
               return;
           }

           var tier = new Tier
           {
               Name = neuName,
               Art = neuArt,
               Geburtsjahr = neuGeburtsjahr,
               BesitzerId = neuBesitzerId
           };
           Db.Tier.Add(tier);
           await Db.SaveChangesAsync();

           meldung = "";
           neuName = "";
           neuArt = "";
           neuGeburtsjahr = null;
           neuBesitzerId = 0;
           await Laden();
       }

       private async Task Loeschen(Tier tier)
       {
           Db.Tier.Remove(tier);
           await Db.SaveChangesAsync();
           await Laden();
       }
   }
   ```

   | Zeile | Bedeutung |
   | --- | --- |
   | `@bind="neuName"` | verbindet das Eingabefeld mit der Variablen |
   | `return;` | verlässt die Methode, es wird nichts gespeichert |
   | `Db.Tier.Add(tier)` | merkt das neue Tier vor |
   | `SaveChangesAsync()` | schickt `INSERT` oder `DELETE` an PostgreSQL |
   | `await Laden()` | holt die Daten neu, die Tabelle ist aktuell |

2. Starte die App (`dotnet run` im Ordner `Tierpraxis`) und teste:
   - leeres Formular → Meldung, kein neues Tier
   - Tier ausfüllen → erscheint in der Tabelle
   - Tier löschen → verschwindet
   - `SELECT * FROM tier;` in VS Code → gleiche Daten wie auf der Webseite
3. Committen und pushen:

   ```powershell
   cd ..
   git add .
   git commit -m "Tiere hinzufuegen und loeschen"
   git push
   ```

**Fertig?** Geh zurück zur [Checkliste](Uebung_Pruefungsvorbereitung.md#checkliste) und mach den Härtetest.

---

## Wenn es nicht klappt

| Meldung | Ursache und Lösung |
| --- | --- |
| `port is already allocated` | Auf Port 5433 läuft schon etwas, z. B. die Datenbank aus einem früheren Durchgang. Stoppe sie oder nimm links einen anderen Port, z. B. `5434:5432`. Ändere ihn dann auch in VS Code und im Connection String. |
| `password authentication failed for user "praxis"` | Passwort oder Port falsch. Mit Port `5432` landest du bei `hf26-postgres`, dort gibt es den Benutzer `praxis` nicht. |
| `relation "besitzer" does not exist` | `tier` wird vor `besitzer` angelegt, oder du hast nur einen Teil der Datei ausgeführt. |
| `NU1202` bei `dotnet add package` | `--version 10.*` vergessen. |
| `dotnet ef` wurde nicht gefunden | `dotnet tool install --global dotnet-ef --version 10.*`, danach neues Terminal öffnen. |
| scaffold meldet `Build failed` | Dein Code hat einen Fehler. `dotnet build` zeigt ihn. Steht `AddDbContext` schon in `Program.cs`, obwohl es `Models` noch nicht gibt? Zeilen kurz entfernen. |
| scaffold meldet, dass Dateien schon existieren | Du hast die Tabellen geändert und erzeugst neu: `--force` anhängen. |
| `Unable to resolve service for type … TierpraxisContext` | `AddDbContext` fehlt in `Program.cs`. |
| `NullReferenceException` bei `tier.Besitzer` | `.Include(t => t.Besitzer)` fehlt. |
| Knöpfe reagieren nicht | `@rendermode InteractiveServer` fehlt oben in `Tiere.razor`. |
| `violates foreign key constraint` beim Hinzufügen | Kein Besitzer gewählt: `besitzer_id` ist 0. Die Prüfung in `Hinzufuegen()` fehlt. |

**Ganz von vorne beginnen:** Dieser Befehl löscht im Ordner `Uebung-Tierpraxis` die Übungs-Datenbank **mit allen Daten**.
`hf26-postgres` bleibt unberührt, solange du wirklich in diesem Ordner stehst.

```powershell
docker compose down -v
```
