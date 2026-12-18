# Checks fuer Tag 5 (19.12.2026): Blazor + PostgreSQL mit Entity Framework Core
# Wird mit release-day.ps1 -Tag 5 nach github/checks/ kopiert und damit freigeschaltet.
# Liefert eine Liste von Ergebnissen (New-CheckResult). Wird von run.ps1 aufgerufen.
#
# Abgabe im Schueler-Repo:
#   Tag5/Bibliothek/...   Blazor-Projekt mit Npgsql.EntityFrameworkCore.PostgreSQL,
#                         DbContext (scaffold), Connection String in appsettings.json,
#                         Seite /buecher: Buecher mit Autor anzeigen, hinzufuegen, loeschen
#   Tag4/datenbank.sql    (von Tag 4) liefert Tabellen und Daten fuer den Test
#
# Die App wird wirklich gestartet, immer mit einer leeren Test-Datenbank hf26_check:
#   GitHub Actions: frischer Container postgres:17 (hf26-check, Port 55432), wird am Schluss entfernt
#   Lokal:          Container hf26-postgres aus Anleitung 06, Port und Passwort aus appsettings.json
#                   (die Daten in hf26 bleiben unberuehrt)
# Der Check ersetzt den Connection String ueber die Umgebungsvariable ConnectionStrings__<Name>.
param(
    [Parameter(Mandatory)] [string] $RepoPath
)

$results = New-Object System.Collections.Generic.List[object]
$isCi = $env:GITHUB_ACTIONS -eq 'true'
$pgUser = 'hf26'
$pgDb = 'hf26_check'
$container = if ($isCi) { 'hf26-check' } else { 'hf26-postgres' }
$ciPort = 55432

function Invoke-Docker([string[]] $DockerArgs, [int] $Timeout = 60) {
    try { Invoke-WithTimeout -FilePath 'docker' -Arguments $DockerArgs -WorkingDirectory $RepoPath -TimeoutSeconds $Timeout }
    catch { [pscustomobject]@{ ExitCode = -1; Output = "$_"; TimedOut = $false } }
}

function Invoke-Psql([string[]] $PsqlArgs, [string] $Db = $pgDb, [int] $Timeout = 60) {
    Invoke-Docker (@('exec', '-e', 'PGOPTIONS=-c client_min_messages=warning', $container,
            'psql', '-X', '-q', '-v', 'ON_ERROR_STOP=1', '-U', $pgUser, '-d', $Db) + $PsqlArgs) $Timeout
}

function Get-SqlZeilen([string] $Sql) {
    $r = Invoke-Psql @('-A', '-t', '-c', $Sql)
    if ($r.ExitCode -ne 0) { return @() }
    @(([string]$r.Output) -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}

function Get-PsqlFehler([string] $Output) {
    foreach ($zeile in ($Output -split "`r?`n")) {
        if ($zeile -match '^psql:[^:]*:(\d+):\s*(ERROR|FATAL):\s*(.+)$') { return "Zeile $($Matches[1]): $($Matches[3].Trim())" }
        if ($zeile -match '(ERROR|FATAL|error):\s*(.+)$') { return $Matches[2].Trim() }
    }
    ($Output -split "`r?`n" | Where-Object { $_.Trim() } | Select-Object -First 1)
}

function Invoke-SqlDatei($Datei) {
    $text = [IO.File]::ReadAllText($Datei.FullName)
    $temp = [IO.Path]::GetTempFileName()
    try {
        [IO.File]::WriteAllText($temp, $text, (New-Object Text.UTF8Encoding($false)))
        $ziel = "/tmp/hf26_t5_$($Datei.Name.ToLower())"
        $cp = Invoke-Docker @('cp', $temp, "${container}:$ziel")
        if ($cp.ExitCode -ne 0) { return [pscustomobject]@{ Ok = $false; Fehler = "docker cp: $(Get-PsqlFehler ([string]$cp.Output))" } }
        $r = Invoke-Psql @('-f', $ziel) -Timeout 60
        if ($r.TimedOut) { return [pscustomobject]@{ Ok = $false; Fehler = 'Das Skript hat zu lange gedauert (ueber 60 Sekunden).' } }
        [pscustomobject]@{ Ok = ($r.ExitCode -eq 0); Fehler = (Get-PsqlFehler ([string]$r.Output)) }
    }
    finally { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue }
}

# Quelltext aller Dateien eines Typs (ohne bin/obj)
function Get-Dateien([string] $ordner, [string] $filter) {
    @(Get-ChildItem -LiteralPath $ordner -Recurse -File -Filter $filter -Force |
        Where-Object { $_.FullName -notmatch '[\\/](bin|obj)[\\/]' })
}
function Get-Text($datei) { [string](Get-Content -LiteralPath $datei.FullName -Raw -Encoding UTF8) }

# Teil eines Connection Strings ("Password=...;") lesen
function Get-CsTeil([string] $cs, [string[]] $namen) {
    foreach ($teil in ($cs -split ';')) {
        $kv = $teil -split '=', 2
        if ($kv.Count -eq 2 -and ($namen -contains $kv[0].Trim().ToLower())) { return $kv[1].Trim() }
    }
    $null
}

function Get-FreierPort {
    $l = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0)
    $l.Start(); $port = $l.LocalEndpoint.Port; $l.Stop(); $port
}

# Erste aussagekraeftige Fehlermeldung aus dem Log der App
function Get-AppFehler([string] $log) {
    $zeilen = @($log -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $z = $zeilen | Where-Object { $_ -match '(Exception|PostgresException|error CS|Unhandled)\b.*:' -and $_ -notmatch '^\s*at ' } | Select-Object -First 1
    if (-not $z) { $z = $zeilen | Where-Object { $_ -match '(?i)\b(fail|error)\b' } | Select-Object -First 1 }
    if ($z.Length -gt 300) { $z = $z.Substring(0, 300) + ' ...' }
    $z
}

# Typische Fehler beim Start / beim Abrufen der Seite in einen Tipp uebersetzen
function Get-AppTipp([string] $fehler) {
    if ($fehler -match '28P01|password authentication') { return ' Tipp: Passwort im Connection String (appsettings.json) pruefen.' }
    if ($fehler -match '42P01|relation .* does not exist') { return ' Tipp: Die Tabellen heissen in PostgreSQL buch und autor - DbContext mit dotnet ef dbcontext scaffold erzeugen, nicht von Hand umbenennen.' }
    if ($fehler -match '42703|column .* does not exist') { return ' Tipp: Eine Spalte im Modell gibt es in der Datenbank nicht. Scaffold nochmals ausfuehren (Option --force), nachdem Tag4/datenbank.sql gelaufen ist.' }
    if ($fehler -match 'Unable to resolve service|No service for type|Cannot provide a value for property') { return ' Tipp: Der DbContext ist in Program.cs nicht registriert: builder.Services.AddDbContext<...>(options => options.UseNpgsql(...)).' }
    if ($fehler -match 'ConnectionString|Host can''t be null|connection string') { return ' Tipp: Der Connection String fehlt. Er gehoert in appsettings.json unter "ConnectionStrings".' }
    if ($fehler -match 'Failed to connect|Connection refused|No such host') { return ' Tipp: Host und Port im Connection String pruefen (Host=localhost;Port=5432).' }
    if ($fehler -match 'NullReference') { return ' Tipp: Wird beim Laden der Buecher der Autor mitgeladen? Include(b => b.Autor).' }
    ''
}

# --- 1. Lerntagebuch Tag 5 ---------------------------------------------------
$readme = Find-File -Parent $RepoPath -Name 'README.md'
$readmeText = ''
if ($readme) { $readmeText = [string](Get-Content -LiteralPath $readme.FullName -Raw -Encoding UTF8) }
$count = Measure-ContentLines (Get-ReadmeSection -ReadmeText $readmeText -Tag 5)
$results.Add((New-CheckResult 'README: Lerntagebuch Tag 5 (mind. 3 Saetze)' ($count -ge 3) `
    "Schreibe unter '## Tag 5' mindestens 3 Saetze/Stichpunkte (je mind. 3 Woerter), was du heute gelernt hast. Gefunden: $count."))

# --- Blazor-Projekt in Tag5 ------------------------------------------------------
$kriterien = [ordered]@{
    Paket    = 'Paket Npgsql.EntityFrameworkCore.PostgreSQL'
    Build    = 'Blazor-Projekt kompiliert'
    Context  = 'DbContext fuer die Tabellen buch und autor (scaffold)'
    Config   = 'Connection String in appsettings.json, DbContext in Program.cs registriert'
    Seite    = 'Seite Buecher (@page) im NavMenu'
    Liste    = 'App gestartet: Seite zeigt alle Buecher aus der Datenbank'
    Autor    = 'App gestartet: Seite zeigt zu jedem Buch den Autor'
    Add      = 'Buch hinzufuegen (Eingabefeld mit @bind, Add + SaveChanges)'
    Remove   = 'Buch loeschen (Knopf mit @onclick, Remove + SaveChanges)'
    Interakt = 'Seite ist interaktiv (@rendermode InteractiveServer)'
}

$tagFolder = Find-Folder -Parent $RepoPath -Name 'Tag5'
$projekt = $null
if ($tagFolder) {
    $web = @(Find-CsProj -Folder $tagFolder.FullName | Where-Object { (Get-Text $_) -match 'Microsoft\.NET\.Sdk\.Web' })
    $projekt = $web | Where-Object { $_.FullName -match '(?i)[\\/]Bibliothek[\\/]' } | Select-Object -First 1
    if (-not $projekt) { $projekt = $web | Select-Object -First 1 }
}

if (-not $projekt) {
    $h = 'Kein Blazor-Projekt in Tag5 gefunden. Erstelle es mit "dotnet new blazor -o Tag5/Bibliothek" (Uebung Tag 5, Aufgabe 2).'
    $results.Add((New-CheckResult $kriterien.Paket $false $h))
    foreach ($k in @($kriterien.Keys | Select-Object -Skip 1)) { $results.Add((New-CheckResult $kriterien[$k] $false 'Zuerst muss das Blazor-Projekt in Tag5 existieren.')) }
    return $results
}

$projOrdner = $projekt.DirectoryName
$rel = $projekt.FullName.Substring($RepoPath.Length).TrimStart('\', '/')
$csprojText = Get-Text $projekt
$csDateien = Get-Dateien $projOrdner '*.cs'
$razorDateien = Get-Dateien $projOrdner '*.razor'
$csText = ($csDateien | ForEach-Object { Get-Text $_ }) -join "`n"

# --- 2. Paket -------------------------------------------------------------------
$tfm = if ($csprojText -match '<TargetFramework>\s*net(\d+)\.\d+') { [int]$Matches[1] } else { 0 }
$paketOk = $csprojText -match '(?i)Include\s*=\s*"Npgsql\.EntityFrameworkCore\.PostgreSQL"'
$h = "Im Ordner Tag5/Bibliothek: dotnet add package Npgsql.EntityFrameworkCore.PostgreSQL --version $(if ($tfm) { $tfm } else { 10 }).*"
$results.Add((New-CheckResult $kriterien.Paket $paketOk $h))

# --- 3. Build -------------------------------------------------------------------
$build = Invoke-WithTimeout -FilePath 'dotnet' -Arguments @('build', $projekt.FullName, '-nologo', '-v', 'q', '-c', 'Debug') `
    -WorkingDirectory $projOrdner -TimeoutSeconds 300
$buildOk = $build.ExitCode -eq 0
if ($buildOk) {
    $results.Add((New-CheckResult "$($kriterien.Build) ($rel)" $true))
}
else {
    # Pfade kuerzen ("C:\...\Bibliothek.csproj : error NU1202: ..." -> "error NU1202: ..."), doppelte Zeilen weg
    $fehler = (@($build.Output -split "`r?`n" | Where-Object { $_ -match '\berror\b' } |
        ForEach-Object { ($_ -replace '^.*?[\\/]([^\\/]+\.(cs|razor|csproj))', '$1' -replace '\s*\[[^\]]*\.csproj\]\s*$', '').Trim() } |
        Select-Object -Unique -First 3)) -join ' | '
    if ($build.TimedOut) { $fehler = 'Build hat zu lange gedauert.' }
    if ($fehler -match 'NU1202|nicht kompatibel|not compatible') {
        $fehler += " Tipp: Die Paket-Version muss zur .NET-Version passen: --version $tfm.* (siehe <TargetFramework> in $($projekt.Name))."
    }
    elseif ($fehler -match 'NETSDK1045|does not support targeting|unterst.tzt.*nicht') {
        $fehler += ' Tipp: Das Projekt braucht eine neuere .NET-Version als auf GitHub installiert ist. Erstelle es mit .NET 10 (dotnet new blazor -f net10.0).'
    }
    $results.Add((New-CheckResult "$($kriterien.Build) ($rel)" $false "dotnet build schlaegt fehl: $fehler"))
}

# --- 4. DbContext -----------------------------------------------------------------
$ctxDatei = $csDateien | Where-Object { (Get-Text $_) -match ':\s*DbContext\b' } | Select-Object -First 1
$ctxText = if ($ctxDatei) { Get-Text $ctxDatei } else { '' }
$ctxName = if ($ctxText -match 'class\s+(\w+)\s*:\s*DbContext\b') { $Matches[1] } else { $null }
$tabellenOk = $ctxText -match '(?i)ToTable\(\s*"buch"' -and $ctxText -match '(?i)ToTable\(\s*"autor"'
$h = if (-not $ctxDatei) { 'Kein DbContext gefunden. Erzeuge ihn mit dotnet ef dbcontext scaffold ... -o Models -c BibliothekContext (Uebung Tag 5, Aufgabe 3).' }
     else { "Im DbContext $ctxName fehlen die Tabellen buch und/oder autor (ToTable(""buch"")). Fuehre zuerst Tag4/datenbank.sql aus, dann scaffold nochmals mit --force." }
$results.Add((New-CheckResult $kriterien.Context ([bool]$ctxDatei -and $tabellenOk) $h))

# --- 5. Connection String / Program.cs -----------------------------------------------
$csNamen = New-Object System.Collections.Generic.List[string]
foreach ($m in [regex]::Matches($csText, 'GetConnectionString\(\s*"([^"]+)"')) { if (-not $csNamen.Contains($m.Groups[1].Value)) { $csNamen.Add($m.Groups[1].Value) } }
foreach ($m in [regex]::Matches($csText, '"Name=(?:ConnectionStrings:)?([^"]+)"')) { if (-not $csNamen.Contains($m.Groups[1].Value)) { $csNamen.Add($m.Groups[1].Value) } }
$appCs = [ordered]@{}
foreach ($datei in @(Get-ChildItem -LiteralPath $projOrdner -File -Filter 'appsettings*.json' -Force)) {
    try {
        $json = (Get-Text $datei) | ConvertFrom-Json
        if ($json.ConnectionStrings) {
            foreach ($p in $json.ConnectionStrings.PSObject.Properties) { if (-not $appCs.Contains($p.Name)) { $appCs[$p.Name] = [string]$p.Value } }
        }
    } catch { }
}
foreach ($n in $appCs.Keys) { if (-not $csNamen.Contains($n)) { $csNamen.Add($n) } }

$registriert = $csText -match 'AddDbContext(Factory|Pool)?\s*<' -and $csText -match '\bUseNpgsql\s*\('
$hartkodiert = $ctxText -match 'UseNpgsql\(\s*"Host='
$configOk = $registriert -and $appCs.Count -gt 0 -and -not $hartkodiert
$h = if ($hartkodiert) { 'Der Connection String steht fest im DbContext (OnConfiguring). Scaffold mit --no-onconfiguring und den Connection String in appsettings.json ablegen.' }
     elseif ($appCs.Count -eq 0) { 'In appsettings.json fehlt der Abschnitt "ConnectionStrings": { "Bibliothek": "Host=localhost;Port=5432;Database=hf26;Username=hf26;Password=..." }.' }
     else { "In Program.cs fehlt: builder.Services.AddDbContext<$(if ($ctxName) { $ctxName } else { 'BibliothekContext' })>(options => options.UseNpgsql(builder.Configuration.GetConnectionString(""$($appCs.Keys | Select-Object -First 1)"")));" }
$results.Add((New-CheckResult $kriterien.Config $configOk $h))

# --- 6. Seite Buecher -----------------------------------------------------------------
$vorlage = @('/', '/counter', '/weather', '/error', '/not-found', '/notfound', '/auth')
$seiten = @(foreach ($d in $razorDateien) {
        $text = Get-Text $d
        foreach ($m in [regex]::Matches($text, '(?m)^\s*@page\s+"([^"]+)"')) {
            $route = $m.Groups[1].Value
            if ($route.ToLower() -notin $vorlage) {
                $db = ($ctxName -and $text -match "\b$ctxName\b") -or $text -match '\b(Include|ToListAsync|ToList|SaveChanges(Async)?)\s*\('
                [pscustomobject]@{ Datei = $d; Route = $route; Text = $text; Db = $db }
            }
        }
    })
$dbSeiten = @($seiten | Where-Object { $_.Db } | Sort-Object { if ($_.Route -match '(?i)buech|buch') { 0 } else { 1 } })
$seite = $dbSeiten | Select-Object -First 1

$navMenu = Get-Dateien $projOrdner 'NavMenu.razor' | Select-Object -First 1
$verlinkt = $false
if ($navMenu -and $seite) {
    $ziel = [regex]::Escape($seite.Route.TrimStart('/'))
    $verlinkt = (Get-Text $navMenu) -match "(?i)href\s*=\s*""/?$ziel"""
}
$h = if (-not $seite) { 'Keine Seite gefunden, die Daten aus der Datenbank laedt. Erstelle Components/Pages/Buecher.razor mit @page "/buecher" (Uebung Tag 5, Aufgabe 4).' }
     elseif (-not $navMenu) { 'NavMenu.razor nicht gefunden.' }
     else { "Fuege in Components/Layout/NavMenu.razor einen NavLink mit href=""$($seite.Route.TrimStart('/'))"" ein." }
$results.Add((New-CheckResult $kriterien.Seite ([bool]$seite -and $verlinkt) $h))

# --- 7. App starten und Seite abrufen -----------------------------------------------
$listeOk = $false; $autorOk = $false
$listeH = ''; $autorH = ''
$pgBereit = $false

$voraus = if (-not $buildOk) { 'Zuerst muss das Projekt kompilieren (siehe oben).' }
          elseif (-not $seite) { 'Zuerst die Seite Buecher erstellen (siehe oben).' }
          elseif ($csNamen.Count -eq 0) { 'Zuerst den Connection String in appsettings.json eintragen (siehe oben).' }
          else { '' }

# Daten fuer den Test: Tag4/datenbank.sql
$dbDatei = $null
$tag4 = Find-Folder -Parent $RepoPath -Name 'Tag4'
if ($tag4) { $dbDatei = Find-File -Parent $tag4.FullName -Name 'datenbank.sql' }
if (-not $voraus -and -not $dbDatei) { $voraus = 'Tag4/datenbank.sql fehlt - der Check braucht sie, um die Tabellen buch und autor anzulegen (Uebung Tag 4).' }

# Port und Passwort fuer die Verbindung
$pgPort = $ciPort; $pgPasswort = 'check'
if (-not $voraus -and -not $isCi) {
    $vorbild = $null
    foreach ($n in $csNamen) { if ($appCs.Contains($n)) { $vorbild = $appCs[$n]; break } }
    if (-not $vorbild -and $appCs.Count -gt 0) { $vorbild = @($appCs.Values)[0] }
    $pgPasswort = Get-CsTeil $vorbild @('password', 'pwd')
    $p = Get-CsTeil $vorbild @('port')
    $pgPort = if ($p) { [int]$p } else { 5432 }
    if (-not $pgPasswort) { $voraus = 'Im Connection String in appsettings.json fehlt Password=... (das Kurs-Passwort).' }
}

if (-not $voraus) {
    $v = Invoke-Docker @('version', '--format', '{{.Server.Version}}') 30
    if ($v.ExitCode -ne 0) { $voraus = 'Docker laeuft nicht. Starte Docker Desktop und warte auf "Engine running" (Anleitung 06).' }
    else {
        if ($isCi) {
            $null = Invoke-Docker @('rm', '-f', $container) 30
            $run = Invoke-Docker @('run', '-d', '--name', $container, '-p', "${ciPort}:5432", '-e', "POSTGRES_USER=$pgUser",
                '-e', "POSTGRES_PASSWORD=$pgPasswort", '-e', 'POSTGRES_DB=hf26', 'postgres:17') 240
            if ($run.ExitCode -ne 0) { $voraus = "PostgreSQL-Container fuer den Check liess sich nicht starten: $(Get-PsqlFehler ([string]$run.Output)) - Re-run jobs versuchen." }
        }
        else {
            $insp = Invoke-Docker @('inspect', '-f', '{{.State.Running}}', $container) 30
            if ($insp.ExitCode -ne 0 -or ([string]$insp.Output).Trim() -ne 'true') {
                $voraus = 'Der Container hf26-postgres laeuft nicht. Im Ordner C:\GitHub\HF26-postgres "docker compose up -d" ausfuehren (Anleitung 06, Teil B).'
            }
        }
        if (-not $voraus) {
            $frist = (Get-Date).AddSeconds(90)
            do {
                $ready = Invoke-Docker @('exec', $container, 'pg_isready', '-h', '127.0.0.1', '-U', $pgUser, '-d', 'hf26') 15
                if ($ready.ExitCode -eq 0) { break }
                Start-Sleep -Seconds 2
            } while ((Get-Date) -lt $frist)
            if ($ready.ExitCode -ne 0) { $voraus = 'PostgreSQL antwortet nicht. Pruefe mit "docker compose ps" im Ordner HF26-postgres, ob "(healthy)" steht.' }
            else {
                $null = Invoke-Psql @('-c', "DROP DATABASE IF EXISTS $pgDb WITH (FORCE)") -Db 'hf26'
                $neu = Invoke-Psql @('-c', "CREATE DATABASE $pgDb") -Db 'hf26'
                if ($neu.ExitCode -ne 0) { $voraus = "Test-Datenbank $pgDb liess sich nicht anlegen: $(Get-PsqlFehler ([string]$neu.Output))" }
                else {
                    $pgBereit = $true
                    $lauf = Invoke-SqlDatei $dbDatei
                    if (-not $lauf.Ok) { $voraus = "Tag4/datenbank.sql laeuft nicht ohne Fehler ($($lauf.Fehler)). Zuerst Tag 4 korrigieren." }
                }
            }
        }
    }
}

if ($voraus) {
    $listeH = $voraus; $autorH = $voraus
}
else {
    # Erwartete Daten aus der Test-Datenbank
    $buecher = @(Get-SqlZeilen "SELECT b.titel || '|' || COALESCE(a.nachname, '') FROM buch b LEFT JOIN autor a ON a.id = b.autor_id ORDER BY b.id" |
        ForEach-Object { $t = $_ -split '\|', 2; [pscustomobject]@{ Titel = $t[0]; Nachname = $t[1] } })

    # Gebaute DLL suchen (bin/Debug/<tfm>/<Name>.dll)
    $asm = if ($csprojText -match '<AssemblyName>\s*([^<\s]+)\s*</AssemblyName>') { $Matches[1] } else { [IO.Path]::GetFileNameWithoutExtension($projekt.Name) }
    $dll = Get-ChildItem -LiteralPath (Join-Path $projOrdner 'bin') -Recurse -File -Filter "$asm.dll" -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -match '[\\/]Debug[\\/]' -and $_.FullName -notmatch '[\\/](publish|ref|refint)[\\/]' } |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1

    if (-not $dll) {
        $listeH = "Die gebaute App ($asm.dll) wurde nicht gefunden."; $autorH = $listeH
    }
    else {
        $port = Get-FreierPort
        $basis = "http://127.0.0.1:$port"
        $checkCs = "Host=127.0.0.1;Port=$pgPort;Database=$pgDb;Username=$pgUser;Password=$pgPasswort"

        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = 'dotnet'
        $psi.Arguments = '"' + $dll.FullName + '"'
        $psi.WorkingDirectory = $projOrdner
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $psi.EnvironmentVariables['ASPNETCORE_URLS'] = $basis
        $psi.EnvironmentVariables['ASPNETCORE_ENVIRONMENT'] = 'Development'
        $psi.EnvironmentVariables['DOTNET_CLI_TELEMETRY_OPTOUT'] = '1'
        $psi.EnvironmentVariables['Logging__LogLevel__Default'] = 'Warning'
        foreach ($n in $csNamen) { $psi.EnvironmentVariables["ConnectionStrings__$($n -replace ':', '__')"] = $checkCs }

        $app = [System.Diagnostics.Process]::Start($psi)
        $outTask = $app.StandardOutput.ReadToEndAsync()
        $errTask = $app.StandardError.ReadToEndAsync()
        $html = $null; $status = 0; $abrufFehler = ''
        try {
            # Warten, bis die App antwortet (max. 60 s)
            $frist = (Get-Date).AddSeconds(60)
            $laeuft = $false
            while ((Get-Date) -lt $frist -and -not $app.HasExited) {
                try { $null = Invoke-WebRequest -Uri "$basis/" -UseBasicParsing -TimeoutSec 10; $laeuft = $true; break }
                catch { if ($_.Exception.Response) { $laeuft = $true; break }; Start-Sleep -Milliseconds 500 }
            }
            if ($laeuft) {
                try {
                    $r = Invoke-WebRequest -Uri ($basis + '/' + $seite.Route.TrimStart('/')) -UseBasicParsing -TimeoutSec 30
                    $status = [int]$r.StatusCode; $html = [string]$r.Content
                }
                catch {
                    $abrufFehler = $_.Exception.Message
                    if ($_.Exception.Response) { $status = [int]$_.Exception.Response.StatusCode }
                }
            }
        }
        finally {
            if (-not $app.HasExited) { try { $app.Kill() } catch { } ; $null = $app.WaitForExit(5000) }
        }
        $log = $outTask.Result + "`n" + $errTask.Result

        if (-not $laeuft) {
            $f = Get-AppFehler $log
            $listeH = "Die App startet nicht: $f$(Get-AppTipp $f)"
        }
        elseif ($null -eq $html) {
            $f = Get-AppFehler $log
            if (-not $f) { $f = $abrufFehler }
            $listeH = "Seite $($seite.Route) liefert einen Fehler (HTTP $status): $f$(Get-AppTipp $f)"
        }
        else {
            $text = [System.Net.WebUtility]::HtmlDecode($html) -replace '\s+', ' '
            $fehlend = @($buecher | Where-Object { $text.IndexOf(($_.Titel -replace '\s+', ' '), [StringComparison]::OrdinalIgnoreCase) -lt 0 })
            $listeOk = $buecher.Count -gt 0 -and $fehlend.Count -eq 0
            if ($buecher.Count -eq 0) { $listeH = 'Nach Tag4/datenbank.sql ist die Tabelle buch leer.' }
            elseif ($fehlend.Count -eq $buecher.Count) {
                $f = Get-AppFehler $log
                $listeH = "Auf der Seite $($seite.Route) erscheint kein Buchtitel aus der Datenbank (z.B. ""$($buecher[0].Titel)"")."
                if ($f) { $listeH += " Fehler im Log: $f$(Get-AppTipp $f)" }
                else { $listeH += ' Lade die Buecher beim Oeffnen der Seite in OnInitializedAsync (nicht erst per Knopf) und zeige sie mit @foreach an.' }
            }
            else { $listeH = "Es fehlen $($fehlend.Count) von $($buecher.Count) Buechern, z.B. ""$($fehlend[0].Titel)"". Zeige alle Buecher an (ohne Where/Take)." }

            if ($listeOk) {
                $ohneAutor = @($buecher | Where-Object { $_.Nachname -and $text.IndexOf($_.Nachname, [StringComparison]::OrdinalIgnoreCase) -lt 0 })
                $autorOk = $ohneAutor.Count -eq 0
                $autorH = "Der Autor ""$(@($ohneAutor)[0].Nachname)"" fehlt auf der Seite. Lade den Autor mit Include(b => b.Autor) und zeige @buch.Autor.Nachname an."
            }
            else { $autorH = 'Zuerst muessen die Buecher angezeigt werden (siehe oben).' }
        }
        if (-not $autorH) { $autorH = 'Zuerst muessen die Buecher angezeigt werden (siehe oben).' }
    }
}
$results.Add((New-CheckResult $kriterien.Liste $listeOk $listeH))
$results.Add((New-CheckResult $kriterien.Autor $autorOk $autorH))

# --- 8. Hinzufuegen / Loeschen / interaktiv (im Quelltext der Seite) ------------------------
$seitenText = if ($seite) { $seite.Text } else { '' }
# Methoden koennen auch in einer Code-behind-Datei (Buecher.razor.cs) stehen
if ($seite) {
    $cb = Join-Path $seite.Datei.DirectoryName ($seite.Datei.Name + '.cs')
    if (Test-Path -LiteralPath $cb) { $seitenText += "`n" + [string](Get-Content -LiteralPath $cb -Raw -Encoding UTF8) }
}
$speichern = $seitenText -match '\bSaveChanges(Async)?\s*\('
$keineSeite = 'Zuerst die Seite Buecher erstellen (siehe oben).'

$addOk = $seitenText -match '\.(Add|AddAsync)\s*\(' -and $speichern -and $seitenText -match '@bind'
$h = if (-not $seite) { $keineSeite }
     elseif ($seitenText -notmatch '@bind') { 'Es fehlt ein Eingabefeld fuer den Titel: <input @bind="neuTitel" /> (Uebung Tag 5, Aufgabe 5).' }
     elseif (-not $speichern) { 'Nach Add(...) fehlt await Db.SaveChangesAsync(); - sonst wird nichts in die Datenbank geschrieben.' }
     else { 'Es fehlt Db.Buch.Add(buch); in einer Methode, die ein neues Buch erstellt (Uebung Tag 5, Aufgabe 5).' }
$results.Add((New-CheckResult $kriterien.Add $addOk $h))

$removeOk = ($seitenText -match '\.(Remove|RemoveRange)\s*\(' -and $speichern -or $seitenText -match '\bExecuteDelete(Async)?\s*\(') -and $seitenText -match '@onclick'
$h = if (-not $seite) { $keineSeite }
     elseif ($seitenText -notmatch '@onclick') { 'Es fehlt ein Knopf zum Loeschen: <button @onclick="() => Loeschen(buch)">Loeschen</button> (Uebung Tag 5, Aufgabe 6).' }
     elseif (-not $speichern) { 'Nach Remove(...) fehlt await Db.SaveChangesAsync();.' }
     else { 'Es fehlt Db.Buch.Remove(buch); in der Methode zum Loeschen (Uebung Tag 5, Aufgabe 6).' }
$results.Add((New-CheckResult $kriterien.Remove $removeOk $h))

$appRazor = Get-Dateien $projOrdner 'App.razor' | Select-Object -First 1
$global = $appRazor -and (Get-Text $appRazor) -match '<Routes[^>]*@rendermode\s*=\s*"?@?(RenderMode\.)?InteractiveServer'
$interaktivOk = $global -or $seitenText -match '@rendermode\s+(RenderMode\.)?InteractiveServer'
$h = if (-not $seite) { $keineSeite } else { "Ohne @rendermode InteractiveServer (2. Zeile in $($seite.Datei.Name)) reagieren die Knoepfe nicht." }
$results.Add((New-CheckResult $kriterien.Interakt $interaktivOk $h))

# --- Aufraeumen ----------------------------------------------------------------
if ($pgBereit) {
    if ($isCi) { $null = Invoke-Docker @('rm', '-f', $container) 60 }
    else { $null = Invoke-Psql @('-c', "DROP DATABASE IF EXISTS $pgDb WITH (FORCE)") -Db 'hf26' }
}

$results
