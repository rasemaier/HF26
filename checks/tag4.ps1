# Checks fuer Tag 4 (15.12.2026): Datenbanken und SQL mit PostgreSQL
# Wird mit release-day.ps1 -Tag 4 nach github/checks/ kopiert und damit freigeschaltet.
# Liefert eine Liste von Ergebnissen (New-CheckResult). Wird von run.ps1 aufgerufen.
#
# Abgabe im Schueler-Repo:
#   Tag4/datenbank.sql  - DROP/CREATE TABLE autor und buch + INSERT
#   Tag4/abfragen.sql   - SELECT (ORDER BY, WHERE, JOIN, COUNT/GROUP BY), UPDATE, DELETE
#
# Die Skripte werden wirklich ausgefuehrt, immer in einer leeren Test-Datenbank hf26_check:
#   GitHub Actions: frischer Container postgres:17 (hf26-check), wird am Schluss entfernt
#   Lokal:          Container hf26-postgres aus Anleitung 06 (die Daten in hf26 bleiben unberuehrt)
param(
    [Parameter(Mandatory)] [string] $RepoPath
)

$results = New-Object System.Collections.Generic.List[object]
$isCi = $env:GITHUB_ACTIONS -eq 'true'
$pgUser = 'hf26'
$pgDb = 'hf26_check'
$container = if ($isCi) { 'hf26-check' } else { 'hf26-postgres' }

function Invoke-Docker([string[]] $DockerArgs, [int] $Timeout = 60) {
    try { Invoke-WithTimeout -FilePath 'docker' -Arguments $DockerArgs -WorkingDirectory $RepoPath -TimeoutSeconds $Timeout }
    catch { [pscustomobject]@{ ExitCode = -1; Output = "$_"; TimedOut = $false } }
}

# psql im Container; NOTICE-Meldungen (z.B. "table does not exist, skipping") unterdruecken
function Invoke-Psql([string[]] $PsqlArgs, [string] $Db = $pgDb, [int] $Timeout = 60) {
    Invoke-Docker (@('exec', '-e', 'PGOPTIONS=-c client_min_messages=warning', $container,
            'psql', '-X', '-q', '-v', 'ON_ERROR_STOP=1', '-U', $pgUser, '-d', $Db) + $PsqlArgs) $Timeout
}

# Einzelne Abfrage, liefert die Zeilen (ohne Kopf, Spalten mit | getrennt)
function Get-SqlZeilen([string] $Sql) {
    $r = Invoke-Psql @('-A', '-t', '-c', $Sql)
    if ($r.ExitCode -ne 0) { return @() }
    @(([string]$r.Output) -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}

# Erste Fehlermeldung von psql als kurzer Hinweis ("Zeile 12: syntax error at or near ...")
function Get-PsqlFehler([string] $Output) {
    foreach ($zeile in ($Output -split "`r?`n")) {
        if ($zeile -match '^psql:[^:]*:(\d+):\s*(ERROR|FATAL):\s*(.+)$') { return "Zeile $($Matches[1]): $($Matches[3].Trim())" }
        if ($zeile -match '(ERROR|FATAL|error):\s*(.+)$') { return $Matches[2].Trim() }
    }
    ($Output -split "`r?`n" | Where-Object { $_.Trim() } | Select-Object -First 1)
}

# SQL-Datei in den Container kopieren (ohne BOM, als UTF-8) und mit psql ausfuehren
function Invoke-SqlDatei($Datei) {
    # ReadAllText erkennt die Kodierung am BOM und entfernt ihn (psql wuerde am BOM scheitern)
    $text = [IO.File]::ReadAllText($Datei.FullName)
    $temp = [IO.Path]::GetTempFileName()
    try {
        [IO.File]::WriteAllText($temp, $text, (New-Object Text.UTF8Encoding($false)))
        $ziel = "/tmp/hf26_$($Datei.Name.ToLower())"
        $cp = Invoke-Docker @('cp', $temp, "${container}:$ziel")
        if ($cp.ExitCode -ne 0) { return [pscustomobject]@{ Ok = $false; Fehler = "docker cp: $(Get-PsqlFehler ([string]$cp.Output))" } }
        $r = Invoke-Psql @('-f', $ziel) -Timeout 60
        if ($r.TimedOut) { return [pscustomobject]@{ Ok = $false; Fehler = 'Das Skript hat zu lange gedauert (ueber 60 Sekunden).' } }
        [pscustomobject]@{ Ok = ($r.ExitCode -eq 0); Fehler = (Get-PsqlFehler ([string]$r.Output)) }
    }
    finally { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue }
}

# SQL-Text ohne Kommentare und ohne Inhalt von Texten ('...'), aufgeteilt in Befehle
function Get-SqlBefehle([string] $Sql) {
    $s = [regex]::Replace($Sql, "(?s)/\*.*?\*/", ' ')
    $s = [regex]::Replace($s, "--[^\r\n]*", ' ')
    $s = [regex]::Replace($s, "'(?:[^']|'')*'", "''")
    @($s -split ';' | ForEach-Object { ($_ -replace '\s+', ' ').Trim() } | Where-Object { $_ })
}

# --- 1. Lerntagebuch Tag 4 ---------------------------------------------------
$readme = Find-File -Parent $RepoPath -Name 'README.md'
$readmeText = ''
if ($readme) { $readmeText = [string](Get-Content -LiteralPath $readme.FullName -Raw -Encoding UTF8) }
$count = Measure-ContentLines (Get-ReadmeSection -ReadmeText $readmeText -Tag 4)
$results.Add((New-CheckResult 'README: Lerntagebuch Tag 4 (mind. 3 Saetze)' ($count -ge 3) `
    "Schreibe unter '## Tag 4' mindestens 3 Saetze/Stichpunkte (je mind. 3 Woerter), was du heute gelernt hast. Gefunden: $count."))

# --- Dateien -------------------------------------------------------------------
$tagFolder = Find-Folder -Parent $RepoPath -Name 'Tag4'
$dbDatei = $null
$abfrageDatei = $null
if ($tagFolder) {
    $dbDatei = Find-File -Parent $tagFolder.FullName -Name 'datenbank.sql'
    $abfrageDatei = Find-File -Parent $tagFolder.FullName -Name 'abfragen.sql'
}

# --- 2. PostgreSQL bereitstellen ----------------------------------------------
$pgBereit = $false
$pgHinweis = ''
if ($dbDatei) {
    $v = Invoke-Docker @('version', '--format', '{{.Server.Version}}') 30
    if ($v.ExitCode -ne 0) {
        $pgHinweis = 'Docker laeuft nicht. Starte Docker Desktop und warte auf "Engine running" (Anleitung 06).'
    }
    else {
        if ($isCi) {
            $null = Invoke-Docker @('rm', '-f', $container) 30
            $run = Invoke-Docker @('run', '-d', '--name', $container, '-e', "POSTGRES_USER=$pgUser",
                '-e', 'POSTGRES_PASSWORD=check', '-e', 'POSTGRES_DB=hf26', 'postgres:17') 240
            if ($run.ExitCode -ne 0) { $pgHinweis = "PostgreSQL-Container fuer den Check liess sich nicht starten: $(Get-PsqlFehler ([string]$run.Output)) - Re-run jobs versuchen." }
        }
        else {
            $insp = Invoke-Docker @('inspect', '-f', '{{.State.Running}}', $container) 30
            if ($insp.ExitCode -ne 0 -or ([string]$insp.Output).Trim() -ne 'true') {
                $pgHinweis = 'Der Container hf26-postgres laeuft nicht. Im Ordner C:\GitHub\HF26-postgres "docker compose up -d" ausfuehren (Anleitung 06, Teil B).'
            }
        }
        if (-not $pgHinweis) {
            # pg_isready ueber TCP: erst wahr, wenn die Initialisierung des Containers fertig ist
            $frist = (Get-Date).AddSeconds(90)
            do {
                $ready = Invoke-Docker @('exec', $container, 'pg_isready', '-h', '127.0.0.1', '-U', $pgUser, '-d', 'hf26') 15
                if ($ready.ExitCode -eq 0) { break }
                Start-Sleep -Seconds 2
            } while ((Get-Date) -lt $frist)
            if ($ready.ExitCode -ne 0) {
                $pgHinweis = 'PostgreSQL antwortet nicht. Pruefe mit "docker compose ps" im Ordner HF26-postgres, ob "(healthy)" steht.'
            }
            else {
                $null = Invoke-Psql @('-c', "DROP DATABASE IF EXISTS $pgDb WITH (FORCE)") -Db 'hf26'
                $neu = Invoke-Psql @('-c', "CREATE DATABASE $pgDb") -Db 'hf26'
                if ($neu.ExitCode -eq 0) { $pgBereit = $true }
                else { $pgHinweis = "Test-Datenbank $pgDb liess sich nicht anlegen: $(Get-PsqlFehler ([string]$neu.Output))" }
            }
        }
    }
    if (-not $pgBereit) {
        $results.Add((New-CheckResult 'PostgreSQL fuer den Check bereit' $false $pgHinweis))
    }
}

# --- 3. datenbank.sql ausfuehren (zweimal) -------------------------------------
$tabellenDa = $false
$zuerst = if (-not $dbDatei) { 'Zuerst Tag4/datenbank.sql anlegen.' } elseif (-not $pgBereit) { 'Zuerst muss PostgreSQL laufen (siehe oben).' } else { '' }

if (-not $dbDatei) {
    $results.Add((New-CheckResult 'Tag4/datenbank.sql laeuft ohne Fehler' $false `
        'Lege im Ordner Tag4 die Datei datenbank.sql an (Uebung Tag 4, Aufgabe 2), dann git add / git commit / git push.'))
    $results.Add((New-CheckResult 'datenbank.sql laeuft mehrmals (DROP TABLE IF EXISTS)' $false $zuerst))
}
elseif (-not $pgBereit) {
    $results.Add((New-CheckResult 'Tag4/datenbank.sql laeuft ohne Fehler' $false $zuerst))
    $results.Add((New-CheckResult 'datenbank.sql laeuft mehrmals (DROP TABLE IF EXISTS)' $false $zuerst))
}
else {
    $lauf1 = Invoke-SqlDatei $dbDatei
    $results.Add((New-CheckResult 'Tag4/datenbank.sql laeuft ohne Fehler' $lauf1.Ok `
        "Fehler in datenbank.sql, $($lauf1.Fehler). Fuehre die ganze Datei in VS Code aus und lies die Meldung im Reiter Messages."))
    if ($lauf1.Ok) {
        $lauf2 = Invoke-SqlDatei $dbDatei
        $h = "Beim 2. Ausfuehren: $($lauf2.Fehler)."
        if ($lauf2.Fehler -match 'already exists') { $h += ' Setze an den Anfang: DROP TABLE IF EXISTS buch; DROP TABLE IF EXISTS autor;' }
        elseif ($lauf2.Fehler -match 'depend') { $h += ' Loesche zuerst buch, dann autor (buch zeigt auf autor).' }
        $results.Add((New-CheckResult 'datenbank.sql laeuft mehrmals (DROP TABLE IF EXISTS)' $lauf2.Ok $h))
        $tabellenDa = $lauf2.Ok
    }
    else {
        $results.Add((New-CheckResult 'datenbank.sql laeuft mehrmals (DROP TABLE IF EXISTS)' $false 'Zuerst muss datenbank.sql einmal ohne Fehler laufen.'))
    }
}

# --- 4. Tabellen, Schluessel, Daten -------------------------------------------
$soll = [ordered]@{
    autor = @('id', 'vorname', 'nachname', 'land')
    buch  = @('id', 'titel', 'jahr', 'seiten', 'autor_id')
}
$fkOk = $false
if ($tabellenDa) {
    $spalten = @(Get-SqlZeilen "SELECT table_name || '.' || column_name FROM information_schema.columns WHERE table_schema = 'public'")
    $tabellen = @($spalten | ForEach-Object { ($_ -split '\.')[0] } | Select-Object -Unique)
    $pks = @(Get-SqlZeilen ("SELECT tc.table_name || '.' || k.column_name FROM information_schema.table_constraints tc " +
        "JOIN information_schema.key_column_usage k ON k.constraint_name = tc.constraint_name AND k.table_schema = tc.table_schema " +
        "WHERE tc.constraint_type = 'PRIMARY KEY' AND tc.table_schema = 'public'"))

    foreach ($t in $soll.Keys) {
        $kriterium = "Tabelle $t ($($soll[$t] -join ', ')) mit Primaerschluessel id"
        $ok = $false
        if ($tabellen -cnotcontains $t) {
            $andere = @($tabellen | Where-Object { $_ -ieq $t })
            $hinweis = if ($andere.Count -gt 0) { "Die Tabelle heisst ""$($andere[0])"". Schreibe Tabellennamen klein und ohne Anfuehrungszeichen: CREATE TABLE $t (...)." }
                       elseif ($tabellen.Count -gt 0) { "Tabelle $t nicht gefunden (gefunden: $($tabellen -join ', ')). Die Tabellen muessen genau autor und buch heissen." }
                       else { "Tabelle $t nicht gefunden. Lege sie in datenbank.sql mit CREATE TABLE $t (...) an." }
        }
        else {
            $fehlt = @($soll[$t] | Where-Object { $spalten -cnotcontains "$t.$_" })
            $pkSpalten = @($pks | Where-Object { $_ -like "$t.*" })
            if ($fehlt.Count -gt 0) { $hinweis = "In der Tabelle $t fehlen die Spalten: $($fehlt -join ', ') (klein geschrieben, siehe Uebung Tag 4, Aufgabe 2)." }
            elseif ($pkSpalten -cnotcontains "$t.id") { $hinweis = "Die Spalte $t.id muss der Primaerschluessel sein: id SERIAL PRIMARY KEY." }
            else { $ok = $true; $hinweis = '' }
        }
        $results.Add((New-CheckResult $kriterium $ok $hinweis))
    }

    $fks = @(Get-SqlZeilen ("SELECT c.conrelid::regclass::text || '.' || a.attname || '>' || c.confrelid::regclass::text || '.' || af.attname " +
        "FROM pg_constraint c JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = ANY (c.conkey) " +
        "JOIN pg_attribute af ON af.attrelid = c.confrelid AND af.attnum = ANY (c.confkey) WHERE c.contype = 'f'"))
    $fkOk = $fks -ccontains 'buch.autor_id>autor.id'
    $results.Add((New-CheckResult 'Fremdschluessel buch.autor_id -> autor.id' $fkOk `
        'Die Spalte autor_id in buch muss auf autor zeigen: autor_id INTEGER NOT NULL REFERENCES autor(id).'))

    $anzahl = @{}
    foreach ($t in $soll.Keys) {
        $anzahl[$t] = 0
        # @(...) noetig: eine einzelne Zeile kaeme sonst als String zurueck, und [int]'8'[0] waere 56
        if ($tabellen -ccontains $t) {
            $z = @(Get-SqlZeilen "SELECT count(*) FROM $t")
            if ($z.Count -gt 0) { $anzahl[$t] = [int]$z[0] }
        }
    }
    $datenOk = $anzahl['autor'] -ge 4 -and $anzahl['buch'] -ge 5
    $results.Add((New-CheckResult 'Daten: mind. 4 Autoren und 5 Buecher' $datenOk `
        "Gefunden: $($anzahl['autor']) Autoren und $($anzahl['buch']) Buecher. Fuege mit INSERT INTO ... mehr Zeilen ein (3 vorgegebene Autoren + dein eigener)."))
}
else {
    $h = if ($zuerst) { $zuerst } else { 'Zuerst muss datenbank.sql ohne Fehler laufen (siehe oben).' }
    foreach ($t in $soll.Keys) { $results.Add((New-CheckResult "Tabelle $t ($($soll[$t] -join ', ')) mit Primaerschluessel id" $false $h)) }
    $results.Add((New-CheckResult 'Fremdschluessel buch.autor_id -> autor.id' $false $h))
    $results.Add((New-CheckResult 'Daten: mind. 4 Autoren und 5 Buecher' $false $h))
}

# --- 5. abfragen.sql ausfuehren ------------------------------------------------
if (-not $abfrageDatei) {
    $results.Add((New-CheckResult 'Tag4/abfragen.sql laeuft ohne Fehler (nach datenbank.sql)' $false `
        'Lege im Ordner Tag4 die Datei abfragen.sql an (Uebung Tag 4, Aufgabe 3), dann git add / git commit / git push.'))
}
elseif (-not $tabellenDa) {
    $h = if ($zuerst) { $zuerst } else { 'Zuerst muss datenbank.sql ohne Fehler laufen (siehe oben).' }
    $results.Add((New-CheckResult 'Tag4/abfragen.sql laeuft ohne Fehler (nach datenbank.sql)' $false $h))
}
else {
    $lauf = Invoke-SqlDatei $abfrageDatei
    $h = "Fehler in abfragen.sql, $($lauf.Fehler)."
    if ($lauf.Fehler -match 'violates foreign key') { $h += ' Du loeschst einen Autor, der noch Buecher hat - loesche in Frage 6 ein Buch (siehe Karte 4).' }
    else { $h += ' Fuehre zuerst datenbank.sql ganz aus, dann abfragen.sql ganz - so prueft es der Check.' }
    $results.Add((New-CheckResult 'Tag4/abfragen.sql laeuft ohne Fehler (nach datenbank.sql)' $lauf.Ok $h))
}

# --- 6. Bausteine in abfragen.sql ---------------------------------------------
$befehle = @()
if ($abfrageDatei) { $befehle = Get-SqlBefehle ([IO.File]::ReadAllText($abfrageDatei.FullName)) }
$selects = @($befehle | Where-Object { $_ -match '^(?i)(SELECT|WITH)\b' })
$updates = @($befehle | Where-Object { $_ -match '^(?i)UPDATE\b' })
$deletes = @($befehle | Where-Object { $_ -match '^(?i)DELETE\b' })
$keineDatei = 'Zuerst Tag4/abfragen.sql anlegen.'

$bausteine = @(
    @{ K = 'Abfragen: sortieren (ORDER BY)';          Liste = $selects; Muster = '(?i)\bORDER\s+BY\b';               H = 'Es fehlt ein SELECT mit ORDER BY (Frage 1: alle Buecher, das aelteste zuerst).' }
    @{ K = 'Abfragen: filtern (SELECT ... WHERE)';    Liste = $selects; Muster = '(?i)\bWHERE\b';                    H = 'Es fehlt ein SELECT mit WHERE (Frage 2: Buecher mit mehr als 200 Seiten).' }
    @{ K = 'Abfragen: verbinden (JOIN ... ON)';       Liste = $selects; Muster = '(?i)\bJOIN\b.*\bON\b';             H = 'Es fehlt ein SELECT mit JOIN ... ON (Frage 3: jedes Buch mit dem Namen des Autors, siehe Karte 2).' }
    @{ K = 'Abfragen: zaehlen (COUNT + GROUP BY)';    Liste = $selects; Muster = '(?i)\bCOUNT\s*\(.*\bGROUP\s+BY\b'; H = 'Es fehlt ein SELECT mit COUNT(...) und GROUP BY (Frage 4: Anzahl Buecher pro Autor, siehe Karte 3).' }
)
foreach ($b in $bausteine) {
    $ok = @($b.Liste | Where-Object { $_ -match $b.Muster }).Count -gt 0
    $results.Add((New-CheckResult $b.K $ok $(if ($abfrageDatei) { $b.H } else { $keineDatei })))
}

foreach ($art in @(@{ K = 'Abfragen: aendern (UPDATE ... WHERE)'; Liste = $updates; Wort = 'UPDATE'; Frage = 'Frage 5: Seitenzahl eines Buches korrigieren'; Folge = 'aendert alle Zeilen' },
                   @{ K = 'Abfragen: loeschen (DELETE ... WHERE)'; Liste = $deletes; Wort = 'DELETE'; Frage = 'Frage 6: ein Buch loeschen'; Folge = 'loescht alle Zeilen' })) {
    $mitWhere = @($art.Liste | Where-Object { $_ -match '(?i)\bWHERE\b' })
    $ohneWhere = @($art.Liste | Where-Object { $_ -notmatch '(?i)\bWHERE\b' })
    $ok = $mitWhere.Count -gt 0 -and $ohneWhere.Count -eq 0
    $h = if (-not $abfrageDatei) { $keineDatei }
         elseif ($ohneWhere.Count -gt 0) { "Ein $($art.Wort) ohne WHERE $($art.Folge)! Ergaenze WHERE, z.B. WHERE id = 3." }
         else { "Es fehlt ein $($art.Wort) mit WHERE ($($art.Frage))." }
    $results.Add((New-CheckResult $art.K $ok $h))
}

# --- Aufraeumen ----------------------------------------------------------------
if ($pgBereit) {
    if ($isCi) { $null = Invoke-Docker @('rm', '-f', $container) 60 }
    else { $null = Invoke-Psql @('-c', "DROP DATABASE IF EXISTS $pgDb WITH (FORCE)") -Db 'hf26' }
}

$results
