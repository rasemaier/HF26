# Übung Tag 4 – 15.12.2026

Heute lernst du, wie eine **Datenbank** aufgebaut ist (Tabellen, Primär- und Fremdschlüssel) und sprichst mit ihr
in **SQL**: Tabellen anlegen, Daten einfügen, abfragen, ändern und löschen. Du arbeitest mit deiner eigenen
PostgreSQL-Datenbank in Docker ([Anleitung 06](../anleitungen/06_docker-postgresql.md)).

Die Folien von heute findest du im selben Ordner ([Tag4.pdf](Tag4.pdf)).

**Du bist fertig, wenn dein Repository auf GitHub einen grünen Haken ✅ hat.**
Die genaue Liste steht unten unter [Checkliste: fertig wenn …](#checkliste-fertig-wenn-).

> **Frist: Freitag, 18.12.2026, 23:59.** Grün bis zur Frist = **2 Punkte** für die Prüfung,
> grün bis 25.12.2026 = 1 Punkt. Details: [Punkte für die Prüfung](../README.md#punkte-für-die-prüfung).
>
> Ab heute prüft der Check **Tag 1 bis Tag 4**. Deine Punkte für frühere Tage sind sicher –
> der Haken wird aber erst wieder grün, wenn auch Tag 4 erfüllt ist.

---

## Aufgabe 1: Vorbereiten

1. Öffne dein Kurs-Repository in VS Code (**File → Open Folder…** → `C:\GitHub\HF26-<Vorname>`).
2. Öffne das Terminal (**Terminal → New Terminal**) und hole den neusten Stand:

   ```powershell
   git pull
   ```

3. Starte **Docker Desktop** und warte, bis **Engine running** erscheint. Dann prüfst du die Datenbank:

   ```powershell
   cd C:\GitHub\HF26-postgres
   docker compose up -d
   docker compose ps
   ```

   In der Spalte **STATUS** muss `Up … (healthy)` stehen. Gibt es den Ordner `HF26-postgres` noch nicht,
   machst du jetzt [Anleitung 06](../anleitungen/06_docker-postgresql.md), **Teil B** – das Kurs-Passwort steht auf dem Beamer.
4. Verbinde VS Code mit der Datenbank (Erweiterung **PostgreSQL** von Microsoft, Elefant-Symbol links).
   Wie das geht, steht in [Anleitung 06](../anleitungen/06_docker-postgresql.md), **Teil C**. Test:
   **HF26 → Databases** aufklappen, Rechtsklick auf `hf26` → **New Query** → `SELECT version();` ausführen.
5. Zurück in dein Kurs-Repo:

   ```powershell
   cd C:\GitHub\HF26-<Vorname>
   ```

> **So führst du SQL in VS Code aus:** Öffne eine `.sql`-Datei, wähle oben die Verbindung **HF26** (Datenbank `hf26`)
> und klicke auf **▶ (Run)** oben rechts. Ist Text markiert, läuft nur der markierte Teil, sonst die ganze Datei.
> Das Ergebnis erscheint unten im Fenster **Results**, Fehler im Reiter **Messages**.
>
> **Plan B im Terminal** (wenn VS Code nicht will) – führt die ganze Datei aus:
>
> ```powershell
> docker cp Tag4\datenbank.sql hf26-postgres:/tmp/datenbank.sql
> docker exec hf26-postgres psql -U hf26 -d hf26 -f /tmp/datenbank.sql
> ```

## Theorie: Vom Chaos zur Tabelle (im Unterricht zu zweit)

Ein Buchclub führt seine Bücher in **einer** grossen Tabelle:

| titel | jahr | autor_name | autor_land |
| --- | --- | --- | --- |
| Der Richter und sein Henker | 1952 | Friedrich Dürrenmatt | Schweiz |
| Der Besuch der alten Dame | 1956 | Friedrich Dürrenmatt | Schweiz |
| Homo faber | 1957 | Max Frisch | Schweiz |
| Harry Potter und der Stein der Weisen | 1997 | J. K. Rowling | Grossbritannien |
| Harry Potter und die Kammer des Schreckens | 1998 | Joanne K. Rowling | England |

Besprecht zu zweit (ca. 5 Minuten, auf Papier):

1. Welche Angaben stehen **mehrfach** da (Redundanz)?
2. Rowling ist umgezogen – wie viele Zeilen musst du ändern? Was passiert, wenn du eine vergisst?
3. Wie speicherst du eine neue Autorin, von der du noch **kein** Buch hast?
4. Du löschst «Homo faber». Was weisst du danach nicht mehr über Max Frisch?
5. Wie würdet ihr die Tabelle aufteilen?

<details><summary>Auflösung</summary>

1. Name und Land des Autors stehen bei **jedem** Buch – das ist **Redundanz** (doppelte Daten).
   Schon passiert: «J. K. Rowling» / «Joanne K. Rowling» und «Grossbritannien» / «England» – die Daten widersprechen sich.
2. Alle Zeilen mit Rowling. Vergisst du eine, ist die Tabelle **inkonsistent** (Änderungs-Anomalie).
3. Gar nicht – ohne Buch gibt es keine Zeile (Einfüge-Anomalie).
4. Alles – Max Frisch verschwindet mit seinem letzten Buch (Lösch-Anomalie).
5. Zwei Tabellen: **autor** (jeder Autor genau einmal, mit eigener `id`) und **buch**. Jedes Buch merkt sich nur
   die `autor_id` – einen **Fremdschlüssel**, der auf den **Primärschlüssel** `autor.id` zeigt.
   Genau diese zwei Tabellen baust du in Aufgabe 2.

</details>

> **KI heute: erklären lassen – nicht schreiben lassen.**
> `datenbank.sql` und `abfragen.sql` tippst du **selbst**. Wenn ein Fehler kommt, frag die KI nach einer *Erklärung*
> («Was bedeutet *violates foreign key constraint*?»), nicht nach der Lösung. Jede Zeile musst du erklären können –
> auch an der Prüfung.

## Aufgabe 2: Tabellen anlegen – `Tag4/datenbank.sql`

Du baust eine kleine **Bibliothek** mit zwei Tabellen:

```text
autor                        buch
───────────────              ───────────────
id        (PK)  ◄──────┐     id        (PK)
vorname                │     titel
nachname               │     jahr
land                   │     seiten
                       └──── autor_id  (FK)

Ein Autor hat viele Bücher – jedes Buch hat genau einen Autor.
```

1. Lege im Ordner `Tag4` die Datei **`datenbank.sql`** an (VS Code: Rechtsklick auf `Tag4` → **New File…**).
2. Tippe diesen Anfang ab – nicht kopieren:

   ```sql
   -- Alte Tabellen loeschen, damit die Datei mehrmals laufen darf.
   -- buch zuerst: buch zeigt mit autor_id auf autor.
   DROP TABLE IF EXISTS buch;
   DROP TABLE IF EXISTS autor;

   CREATE TABLE autor (
       id        SERIAL PRIMARY KEY,
       vorname   VARCHAR(50) NOT NULL,
       nachname  VARCHAR(50) NOT NULL,
       land      VARCHAR(50)
   );

   INSERT INTO autor (vorname, nachname, land) VALUES ('Friedrich', 'Dürrenmatt', 'Schweiz');
   INSERT INTO autor (vorname, nachname, land) VALUES ('Max', 'Frisch', 'Schweiz');
   INSERT INTO autor (vorname, nachname, land) VALUES ('Joanne K.', 'Rowling', 'Grossbritannien');
   ```

3. Füge **mindestens einen eigenen Autor** hinzu (deine Lieblingsautorin, dein Lieblingsautor). Er bekommt die `id` 4.
4. Schreibe darunter **selbst** die Tabelle `buch` mit diesen Spalten:

   | Spalte | Typ | Regel |
   | --- | --- | --- |
   | `id` | `SERIAL` | Primärschlüssel |
   | `titel` | `VARCHAR(200)` | muss ausgefüllt sein (`NOT NULL`) |
   | `jahr` | `INTEGER` | |
   | `seiten` | `INTEGER` | |
   | `autor_id` | `INTEGER` | muss ausgefüllt sein, **Fremdschlüssel** auf `autor(id)`: `REFERENCES autor(id)` |

5. Füge **mindestens 5 Bücher** ein, davon mindestens eines von deinem eigenen Autor. Beispiel:

   ```sql
   INSERT INTO buch (titel, jahr, seiten, autor_id) VALUES ('Homo faber', 1957, 203, 2);
   ```

6. Führe die **ganze Datei** aus (nichts markieren, **▶ Run**). Führe sie gleich **nochmals** aus – es darf kein Fehler kommen.
7. Kontrolle in einem neuen Abfragefenster (**New Query**):

   ```sql
   SELECT * FROM autor;
   SELECT * FROM buch;
   ```

8. Committen und pushen:

   ```powershell
   git add Tag4
   git commit -m "Tag 4: Tabellen autor und buch"
   git push
   ```

**Tipps:**

- Texte stehen in **einfachen** Anführungszeichen: `'Schweiz'`. Ein Apostroph im Text wird verdoppelt: `'Bob''s Buch'`.
- Jeder Befehl endet mit einem **Strichpunkt** `;`.
- Die `id` füllst du **nicht** selbst aus – `SERIAL` zählt automatisch 1, 2, 3 …
- `-- …` ist ein Kommentar, er wird nicht ausgeführt.
- Fehler `relation "buch" does not exist`? Dann hast du einen Teil der Datei markiert oder die Tabelle noch nicht angelegt.

## SQL-Detektive (im Unterricht zu zweit)

Die Karten erscheinen nacheinander auf dem Beamer (je ca. 5 Minuten). Alle Karten verwenden diese Daten –
achte auf **Joël Dicker**: Er hat (noch) kein Buch in der Tabelle.

<details><summary>Daten der Karten anzeigen</summary>

**autor**

| id | vorname | nachname | land |
| --- | --- | --- | --- |
| 1 | Friedrich | Dürrenmatt | Schweiz |
| 2 | Max | Frisch | Schweiz |
| 3 | Joanne K. | Rowling | Grossbritannien |
| 4 | Joël | Dicker | Schweiz |

**buch**

| id | titel | jahr | seiten | autor_id |
| --- | --- | --- | --- | --- |
| 1 | Der Richter und sein Henker | 1952 | 128 | 1 |
| 2 | Der Besuch der alten Dame | 1956 | 156 | 1 |
| 3 | Das Versprechen | 1958 | 240 | 1 |
| 4 | Homo faber | 1957 | 203 | 2 |
| 5 | Andorra | 1961 | 128 | 2 |
| 6 | Harry Potter und der Stein der Weisen | 1997 | 336 | 3 |
| 7 | Harry Potter und die Kammer des Schreckens | 1998 | 352 | 3 |

</details>

Pro Karte:

1. **Vorhersagen:** Welche Zeilen kommen heraus? Zuerst aufschreiben – nicht ausführen, keine KI.
2. **Falle:** Frage beantworten.
3. **Ändern:** Abfrage so umschreiben, dass sie die neue Frage beantwortet – in deiner Datenbank ausprobieren.

### Karte 1: filtern und sortieren

```sql
SELECT titel, jahr
FROM buch
WHERE seiten > 200
ORDER BY jahr DESC;
```

- **Falle:** Was ändert sich ohne `DESC`? Und mit `seiten >= 203`?
- **Ändern:** Alle Bücher, die **vor 1960** erschienen sind, nach Titel sortiert.

<details><summary>Auflösung</summary>

4 Zeilen: Kammer des Schreckens 1998, Stein der Weisen 1997, Das Versprechen 1958, Homo faber 1957.
`WHERE` filtert **Zeilen**, `SELECT titel, jahr` wählt **Spalten**, `ORDER BY … DESC` sortiert absteigend.
Falle: Ohne `DESC` aufsteigend (1957 zuerst) – `ASC` ist der Standard. Mit `>= 203` bleibt es bei 4 Zeilen:
Homo faber hat genau 203 Seiten.
Ändern: `SELECT * FROM buch WHERE jahr < 1960 ORDER BY titel;`

</details>

### Karte 2: Tabellen verbinden (JOIN)

```sql
SELECT b.titel, a.nachname
FROM buch b
JOIN autor a ON b.autor_id = a.id
WHERE a.land = 'Schweiz'
ORDER BY b.jahr;
```

- **Falle:** Joël Dicker kommt aus der Schweiz. Warum fehlt er im Ergebnis?
- **Ändern:** Alle Bücher von **Rowling** mit Titel und Seitenzahl.

<details><summary>Auflösung</summary>

5 Zeilen: Der Richter und sein Henker – Dürrenmatt, Der Besuch der alten Dame – Dürrenmatt, Homo faber – Frisch,
Das Versprechen – Dürrenmatt, Andorra – Frisch.
`JOIN … ON` hängt an jedes Buch die passende Autor-Zeile: dort, wo `buch.autor_id` gleich `autor.id` ist.
`b` und `a` sind Abkürzungen für die Tabellennamen.
Falle: Ein `JOIN` liefert nur Zeilen, die **auf beiden Seiten** einen Partner haben. Dicker hat kein Buch.
Ändern: `… JOIN autor a ON b.autor_id = a.id WHERE a.nachname = 'Rowling';` mit `SELECT b.titel, b.seiten`.

</details>

### Karte 3: zählen (GROUP BY)

```sql
SELECT a.nachname, COUNT(*) AS anzahl
FROM autor a
JOIN buch b ON b.autor_id = a.id
GROUP BY a.nachname
ORDER BY anzahl DESC;
```

- **Falle:** Wie viele Zeilen kommen heraus – 4 Autoren oder weniger?
- **Ändern:** Die **Summe der Seiten** pro Autor (Tipp: `SUM(b.seiten)`).

<details><summary>Auflösung</summary>

Dürrenmatt 3, Frisch 2, Rowling 2 (Frisch und Rowling können die Plätze tauschen – beide haben 2).
`GROUP BY` macht aus allen Zeilen mit gleichem Nachnamen **eine** Gruppe, `COUNT(*)` zählt die Zeilen pro Gruppe.
Falle: nur 3 – Dicker fehlt wieder wegen des `JOIN` (Karte 2). Mit `LEFT JOIN` und `COUNT(b.id)` erscheint er mit 0.
Ändern: `SELECT a.nachname, SUM(b.seiten) AS seiten … GROUP BY a.nachname;`

</details>

### Karte 4: ändern und löschen

```sql
UPDATE buch SET seiten = 208 WHERE id = 4;
DELETE FROM autor WHERE id = 2;
```

- **Falle 1:** Der `DELETE` gibt einen Fehler. Warum? Lies die Meldung genau.
- **Falle 2:** Was passiert bei `UPDATE buch SET seiten = 208;` – ohne `WHERE`?
- **Ändern:** Lösche Max Frisch trotzdem – was musst du vorher tun?

<details><summary>Auflösung</summary>

Der `UPDATE` ändert Homo faber auf 208 Seiten. Der `DELETE` meldet
`violates foreign key constraint "buch_autor_id_fkey"`: Homo faber und Andorra zeigen noch auf Autor 2.
Der **Fremdschlüssel** schützt dich – es gäbe sonst Bücher ohne Autor. (`DELETE FROM autor WHERE id = 4;` klappt.)
Falle 2: **Alle** Bücher haben danach 208 Seiten. `UPDATE` und `DELETE` immer mit `WHERE`!
Ändern: zuerst `DELETE FROM buch WHERE autor_id = 2;`, dann `DELETE FROM autor WHERE id = 2;`

</details>

## Aufgabe 3: Abfragen – `Tag4/abfragen.sql`

1. Lege die Datei **`Tag4/abfragen.sql`** an.
2. Schreibe zu jeder Frage einen Kommentar und darunter **deine** SQL-Abfrage:

   | Nr. | Frage | Baustein |
   | --- | --- | --- |
   | 1 | Alle Bücher, das älteste zuerst | `ORDER BY` |
   | 2 | Alle Bücher mit mehr als 200 Seiten | `WHERE` |
   | 3 | Jedes Buch mit Vor- und Nachname des Autors | `JOIN … ON` |
   | 4 | Anzahl Bücher pro Autor | `COUNT` und `GROUP BY` |
   | 5 | Die Seitenzahl eines Buches korrigieren | `UPDATE … SET … WHERE` |
   | 6 | Ein Buch löschen | `DELETE … WHERE` |

   So beginnt die Datei:

   ```sql
   -- 1. Alle Buecher, das aelteste zuerst
   SELECT titel, jahr FROM buch ORDER BY jahr;
   ```

3. Führe jede Abfrage **einzeln** aus (markieren, **▶ Run**) und kontrolliere das Ergebnis.
4. Ganz zum Schluss: zuerst `datenbank.sql` ganz ausführen, dann `abfragen.sql` ganz – es darf **kein Fehler** kommen.
   Genau so prüft es der Check auf GitHub.
5. Committen und pushen:

   ```powershell
   git add Tag4
   git commit -m "Tag 4: SQL-Abfragen"
   git push
   ```

> **Wichtig:** `UPDATE` und `DELETE` **immer mit `WHERE`** – sonst trifft es alle Zeilen. Der Check prüft das.
> Löschst du in Frage 6 einen Autor statt eines Buches, kommt der Fehler aus Karte 4.

## Aufgabe 4: Lerntagebuch

Schreibe in `README.md` unter `## Tag 4 – 15.12.2026` **mindestens 3 Sätze oder Stichpunkte**: Was habe ich heute gelernt?
Danach committen und pushen.

## Aufgabe 5: Abgeben und Check prüfen

1. `git status` zeigt `nothing to commit, working tree clean`? Alles gepusht?
2. Auf GitHub im Reiter **Actions**: grüner Haken ✅? Der Job **tag4** startet eine leere PostgreSQL-Datenbank,
   führt `datenbank.sql` (zweimal) und danach `abfragen.sql` aus und kontrolliert Tabellen, Schlüssel und Daten.
3. Bei ❌: Details-Seite öffnen, Tabelle «Was tun?» lesen, korrigieren, nochmals pushen.
   Lokal prüfen geht auch: `./pruefen.ps1` – dafür muss Docker Desktop laufen und `hf26-postgres` gestartet sein.
   Der Check verwendet eine eigene Test-Datenbank `hf26_check`, deine Daten in `hf26` bleiben unberührt.
4. **Erklär-Check:** Dein Partner zeigt auf eine beliebige Zeile in `Tag4/abfragen.sql` – du erklärst, was sie macht.
   Das prüft nicht GitHub, sondern dein Partner oder die Lehrperson.

---

## Checkliste: fertig wenn …

- [ ] **README:** Unter `## Tag 4` stehen **mindestens 3 Sätze oder Stichpunkte**.
- [ ] **`Tag4/datenbank.sql`** läuft ohne Fehler – auch zweimal hintereinander (`DROP TABLE IF EXISTS` am Anfang).
- [ ] Tabelle **`autor`** mit `id` (Primärschlüssel), `vorname`, `nachname`, `land`.
- [ ] Tabelle **`buch`** mit `id` (Primärschlüssel), `titel`, `jahr`, `seiten`, `autor_id`.
- [ ] **`buch.autor_id`** ist ein Fremdschlüssel auf `autor(id)`.
- [ ] Mindestens **4 Autoren** und **5 Bücher**.
- [ ] **`Tag4/abfragen.sql`** läuft nach `datenbank.sql` ohne Fehler – mit `ORDER BY`, `WHERE`, `JOIN`,
      `COUNT` + `GROUP BY`, `UPDATE … WHERE` und `DELETE … WHERE`.
- [ ] Auf GitHub ist im Reiter **Actions** der neueste Lauf **✅ grün** (Tag 1 bis Tag 4).
- [ ] **Erklär-Check** (im Unterricht): Du kannst jede Zeile in `Tag4/abfragen.sql` erklären.

✅ **Alles grün? Dann bist du für heute fertig.** 🎉

---

## Ausblick: Tag 5 (Samstag, 19.12.2026)

Am Tag 5 bringen wir beides zusammen: Deine Blazor-App liest die Bücher aus deiner PostgreSQL-Datenbank
und zeigt sie auf einer Seite an (mit **Entity Framework Core**). Dafür muss bis dann laufen:

- Docker Desktop und der Container `hf26-postgres` (`docker compose ps` → `healthy`),
- deine Tabellen `autor` und `buch` mit Daten (einfach `Tag4/datenbank.sql` nochmals ausführen).

## Für Schnelle (freiwillig, wird nicht geprüft)

1. **ER-Diagramm mit PlantUML:** Zeichne die Tabellen `autor` und `buch` mit ihrer Beziehung auf
   <https://www.planttext.com/> und speichere den Text als `Tag4/modell.puml`:

   ```text
   @startuml
   entity autor {
     * id : SERIAL <<PK>>
     --
     vorname : VARCHAR(50)
     nachname : VARCHAR(50)
     land : VARCHAR(50)
   }
   entity buch {
     * id : SERIAL <<PK>>
     --
     titel : VARCHAR(200)
     jahr : INTEGER
     seiten : INTEGER
     autor_id : INTEGER <<FK>>
   }
   autor ||--o{ buch
   @enduml
   ```

2. **Dritte Tabelle:** Eine Tabelle `genre` (`id`, `name`) und in `buch` eine Spalte `genre_id` als Fremdschlüssel.
   Welche Abfrage zeigt jedes Buch mit Autor **und** Genre? (Tipp: zwei `JOIN`.)
3. **Autoren ohne Buch:** Zeige alle Autoren mit der Anzahl ihrer Bücher – auch die mit 0 (Tipp: `LEFT JOIN`, Karte 3).
4. **KI ausprobieren:** Lass dir von einem KI-Tool deine `abfragen.sql` Zeile für Zeile erklären
   ([Anleitung 07](../anleitungen/07_ki-tools.md)). Stimmt die Erklärung?
