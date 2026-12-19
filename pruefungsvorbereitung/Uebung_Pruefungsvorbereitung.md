# Prüfungsvorbereitung: Tierpraxis

An der Prüfung baust du alles **von Anfang an** selbst: GitHub-Repository, Datenbank in Docker, Blazor-App, Webseite mit Daten.
Genau das übst du hier, mit einem neuen Thema und mit weniger Anleitung als an den Kurstagen.

- **Freiwillig:** Es gibt keine Punkte und keinen automatischen Check. Du kontrollierst dich selbst mit der [Checkliste](#checkliste).
- **Lösung:** Jeder Schritt steht ausführlich in [Loesung_Schritt_fuer_Schritt.md](Loesung_Schritt_fuer_Schritt.md).
- **Die Frist für Tag 5 gilt weiterhin** (Freitag, 08.01.2027). Mach zuerst die [Übung Tag 5](../tag5_20261219/Uebung_Tag5.md) fertig.

## So übst du am besten

1. **Erster Durchgang:** Arbeite mit deinen Unterlagen (Merkblatt, Übungen Tag 4 und Tag 5). Hängst du fest, öffne zuerst
   den **Tipp**, dann in der Lösung **nur diesen einen Schritt**.
2. **Zweiter Durchgang, ein paar Tage später:** neues Repository, neues Thema (siehe [unten](#zweiter-durchgang-neues-thema)),
   ohne die Lösung. Stoppe die Zeit.

KI ist an der Prüfung erlaubt. Mach den ersten Durchgang trotzdem ohne: Nur so merkst du, was du noch nicht kannst.

## Die Aufgabe

Eine Tierpraxis will ihre Tiere auf einer Webseite verwalten. Jedes Tier gehört genau einem Besitzer, ein Besitzer kann mehrere Tiere haben.

Am Schluss sieht dein Repository so aus:

```text
Uebung-Tierpraxis/
├── .gitignore
├── README.md
├── docker-compose.yml
├── datenbank.sql
├── abfragen.sql
└── Tierpraxis/            (Blazor-Projekt)
```

### Teil 1: GitHub-Repository

Erstelle auf GitHub ein neues, **privates** Repository `Uebung-Tierpraxis` mit README und `.gitignore` und klone es nach `C:\GitHub`
(Mac: `~/GitHub`). Es liegt **neben** deinem Kurs-Repo, nicht darin.

Mach nach **jedem** Teil einen Commit mit sinnvoller Nachricht und pushe ihn.

<details><summary>Tipp</summary>

Wie an Tag 3. Als `.gitignore`-Vorlage nimmst du **VisualStudio**, dann landen `bin` und `obj` nicht auf GitHub.
→ [Lösung Schritt 1](Loesung_Schritt_fuer_Schritt.md#schritt-1-repository)

</details>

### Teil 2: Datenbank in Docker

Schreibe eine eigene `docker-compose.yml` und starte damit eine **neue** PostgreSQL-Datenbank:

| Einstellung | Wert |
| --- | --- |
| Image | `postgres:17` |
| Container-Name | `tierpraxis-postgres` |
| Benutzer / Passwort | `praxis` / `praxis123` |
| Datenbank | `tierpraxis` |
| Port auf deinem Laptop | **`5433`** (auf `5432` läuft schon `hf26-postgres`) |

Verbinde danach VS Code mit dieser Datenbank.

<details><summary>Tipp</summary>

Nimm die `docker-compose.yml` aus `C:\GitHub\HF26-postgres` als Vorlage und ändere die Werte. Bei `ports` steht links der Port
auf deinem Laptop, rechts der Port im Container. In VS Code findest du das Feld für den Port unter **Advanced**.
→ [Lösung Schritt 2](Loesung_Schritt_fuer_Schritt.md#schritt-2-docker)

</details>

### Teil 3: Tabellen und Daten

Schreibe `datenbank.sql`. Die Datei muss **mehrmals hintereinander** ohne Fehler laufen.

**besitzer:** `id` (Primärschlüssel), `vorname` (Pflicht), `nachname` (Pflicht), `ort`

**tier:** `id` (Primärschlüssel), `name` (Pflicht), `art` (Pflicht, z. B. Hund oder Katze), `geburtsjahr` (Zahl),
`besitzer_id` (Pflicht, Fremdschlüssel auf `besitzer`)

Füge mindestens **4 Besitzer** und **6 Tiere** ein. Ein Besitzer hat noch kein Tier.

<details><summary>Tipp</summary>

Gleicher Aufbau wie `autor` und `buch` an Tag 4. In welcher Reihenfolge musst du die Tabellen löschen, in welcher anlegen?
→ [Lösung Schritt 3](Loesung_Schritt_fuer_Schritt.md#schritt-3-tabellen)

</details>

### Teil 4: Abfragen

Beantworte in `abfragen.sql` mit je einem SQL-Befehl:

1. Welche Tiere sind vor 2020 geboren? Das älteste zuerst.
2. Wie heisst jedes Tier, und wie heissen Vor- und Nachname seines Besitzers?
3. Wie viele Tiere hat jeder Besitzer?
4. Ein Besitzer ist umgezogen: Ändere seinen Ort.
5. Lösche ein Tier.

Führe danach `datenbank.sql` nochmals aus, damit du wieder alle Daten hast.

<details><summary>Tipp</summary>

Der Reihe nach: `WHERE` und `ORDER BY`, `JOIN`, `COUNT` und `GROUP BY`, `UPDATE`, `DELETE`. Die letzten zwei nie ohne `WHERE`.
→ [Lösung Schritt 4](Loesung_Schritt_fuer_Schritt.md#schritt-4-abfragen)

</details>

### Teil 5: Blazor-Projekt mit der Datenbank verbinden

Erstelle im Repository das Blazor-Projekt `Tierpraxis` und verbinde es mit deiner Datenbank. Die Klassen für `tier` und `besitzer`
lässt du von EF Core erzeugen, der Context heisst `TierpraxisContext`. Am Schluss läuft `dotnet build` ohne Fehler.

<details><summary>Tipp</summary>

Die Reihenfolge ist wichtig: Projekt → zwei Pakete (`--version 10.*`) → Connection String in `appsettings.json` → scaffold → `Program.cs`.
Achte im Connection String auf **Port, Datenbank, Benutzer und Passwort**: Alle vier sind anders als an Tag 5.
→ [Lösung Schritt 5](Loesung_Schritt_fuer_Schritt.md#schritt-5-blazor-und-ef-core)

</details>

### Teil 6: Tiere anzeigen

Erstelle die Seite **`/tiere`** mit einem Eintrag im Menü. Sie zeigt alle Tiere aus der Datenbank in einer Tabelle, nach Name sortiert:

| Name | Art | Geburtsjahr | Alter | Besitzer |
| --- | --- | --- | --- | --- |
| Bello | Hund | 2019 | *berechnet* | Anna Keller |

Das **Alter** steht nicht in der Datenbank. Du berechnest es in C# aus dem Geburtsjahr.

<details><summary>Tipp</summary>

Nenne die Datei `Tiere.razor`, nicht `Tier.razor`: `Tier` heisst schon die Klasse. Den Besitzer lädst du mit `Include` mit.
Das aktuelle Jahr liefert `DateTime.Now.Year`.
→ [Lösung Schritt 6](Loesung_Schritt_fuer_Schritt.md#schritt-6-anzeigen)

</details>

### Teil 7: Tiere hinzufügen und löschen

- Unter der Tabelle steht ein Formular für ein neues Tier. Den Besitzer wählt man aus einer Liste aus.
- Fehlt Name, Art oder Besitzer, erscheint eine Meldung, und es wird **nichts** gespeichert.
- Jede Zeile der Tabelle hat einen Knopf **Löschen**.
- Nach dem Hinzufügen und Löschen ist die Tabelle sofort aktuell. Kontrolliere mit SQL, ob die Änderung wirklich in der Datenbank steht.

<details><summary>Tipp</summary>

`@bind`, `@onclick` und `if` mit `return`. `Add` und `Remove` wirken erst mit `SaveChangesAsync`.
→ [Lösung Schritt 7](Loesung_Schritt_fuer_Schritt.md#schritt-7-hinzufügen-und-löschen)

</details>

## Checkliste

- [ ] Auf GitHub liegen alle Dateien, **ohne** `bin` und `obj`.
- [ ] Es gibt mehrere Commits mit sinnvollen Nachrichten.
- [ ] `docker compose ps` zeigt `tierpraxis-postgres` mit Port `5433`.
- [ ] `datenbank.sql` läuft zweimal hintereinander ohne Fehler.
- [ ] Alle fünf Abfragen liefern, was du erwartest.
- [ ] Die Seite **Tiere** ist über das Menü erreichbar und zeigt alle Tiere mit Alter und Besitzer.
- [ ] Hinzufügen und Löschen ändern die Daten in der Datenbank. Nach einem Neustart der App sind die Änderungen noch da.
- [ ] Ein leeres Formular gibt eine Meldung und speichert nichts.
- [ ] Du kannst jede Zeile in `Tiere.razor` erklären.

**Härtetest:** Klone dein Repository in einen anderen Ordner, z. B. `C:\GitHub\Test`, und starte die App dort mit `dotnet run`
(Ordner `Tierpraxis`, die Datenbank läuft). Zeigt sie die Tiere an? Dann hast du wirklich alles gepusht.

## Zweiter Durchgang: neues Thema

Die Schritte bleiben gleich, nur die Namen ändern sich. Wähle ein Thema oder erfinde ein eigenes:

| Thema | Tabelle 1 | Tabelle 2 (mit Fremdschlüssel) |
| --- | --- | --- |
| Velowerkstatt | `kunde`: vorname, nachname, telefon | `velo`: marke, farbe, baujahr |
| Musikschule | `lehrer`: vorname, nachname, instrument | `kurs`: titel, raum, preis |
| Reisebüro | `land`: name, kontinent | `reise`: titel, tage, preis |

Stoppe vorher die alte Datenbank mit `docker compose stop` im Ordner `Uebung-Tierpraxis`, sonst ist der Port `5433` besetzt.
Gib dem neuen Container einen eigenen Namen.

Schreib auf, wie lange du pro Teil brauchst. Wo es am längsten dauert, lohnt sich das Üben am meisten.

| Teil | 1 GitHub | 2 Docker | 3 Tabellen | 4 Abfragen | 5 EF Core | 6 Anzeigen | 7 Ändern |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Meine Zeit | | | | | | | |

## Für Schnelle

1. **Bearbeiten:** Ein Knopf pro Tier füllt das Formular, **Speichern** ändert das Tier in der Datenbank.
2. **Filtern:** Ein Eingabefeld zeigt nur Tiere einer bestimmten Art.
3. **Besitzer-Seite:** `/besitzer` zeigt alle Besitzer mit der Anzahl ihrer Tiere, auch den mit 0.
