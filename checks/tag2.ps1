# Checks fuer Tag 2 (01.12.2026): C#-Grundlagen und erste Blazor-Seite
# Wird mit release-day.ps1 -Tag 2 nach github/checks/ kopiert und damit freigeschaltet.
# Liefert eine Liste von Ergebnissen (New-CheckResult). Wird von run.ps1 aufgerufen.
param(
    [Parameter(Mandatory)] [string] $RepoPath
)

$results = New-Object System.Collections.Generic.List[object]

# Quelltext aller .cs-/.razor-Dateien eines Projekts (ohne bin/obj)
function Get-ProjektQuelltext([string] $ordner, [string] $filter) {
    $dateien = @(Get-ChildItem -LiteralPath $ordner -Recurse -File -Filter $filter -Force |
        Where-Object { $_.FullName -notmatch '[\\/](bin|obj)[\\/]' })
    ($dateien | ForEach-Object { Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8 }) -join "`n"
}

# --- 1. Docker-Nachweis (Docker wurde an Tag 1 installiert) -----------------
# Akzeptiert Tag1/docker.txt (so steht es in Uebung Tag 1 / Anleitung 06) oder Tag2/docker.txt.
$dockerFile = $null
foreach ($ordner in 'Tag1', 'Tag2') {
    $f = Find-Folder -Parent $RepoPath -Name $ordner
    if ($f -and -not $dockerFile) { $dockerFile = Find-File -Parent $f.FullName -Name 'docker.txt' }
}
$dockerOk = $false
if ($dockerFile) {
    # [string] noetig: bei leerer Datei liefert Get-Content ein leeres Array statt eines Strings
    $dockerOk = [string](Get-Content -LiteralPath $dockerFile.FullName -Raw) -match 'Hello from Docker!'
}
$hint = 'Fuehre "docker run hello-world | Out-File -FilePath Tag1\docker.txt -Encoding utf8" aus (Mac: "docker run hello-world > Tag1/docker.txt"; Docker Desktop muss laufen, Anleitung 06) und committe die Datei.'
if ($dockerFile -and -not $dockerOk) { $hint = 'docker.txt enthaelt nicht "Hello from Docker!". ' + $hint }
$results.Add((New-CheckResult 'Docker laeuft (Tag1/docker.txt)' $dockerOk $hint))

# --- 2. Lerntagebuch Tag 2 ---------------------------------------------------
$readme = Find-File -Parent $RepoPath -Name 'README.md'
$readmeText = ''
if ($readme) { $readmeText = [string](Get-Content -LiteralPath $readme.FullName -Raw -Encoding UTF8) }
$count = Measure-ContentLines (Get-ReadmeSection -ReadmeText $readmeText -Tag 2)
$results.Add((New-CheckResult 'README: Lerntagebuch Tag 2 (mind. 3 Saetze)' ($count -ge 3) `
    "Schreibe unter '## Tag 2' mindestens 3 Saetze/Stichpunkte (je mind. 3 Woerter), was du heute gelernt hast. Gefunden: $count."))

# Name aus der Titelzeile ("# HF26 - Lerntagebuch von Anna Muster")
$name = $null
$titel = $readmeText -split "`r?`n" | Where-Object { $_ -match '^\s*#\s+\S' } | Select-Object -First 1
if ($titel -and $titel -notmatch '\[Dein Name\]' -and $titel -match '(?i)\bvon\s+(.+?)\s*$') { $name = $Matches[1].Trim() }

# --- Projekte im Ordner Tag2 -------------------------------------------------
$tagFolder = Find-Folder -Parent $RepoPath -Name 'Tag2'
$projects = @()
if ($tagFolder) { $projects = @(Find-CsProj -Folder $tagFolder.FullName) }
$istWeb = { param($p) [string](Get-Content -LiteralPath $p.FullName -Raw) -match 'Microsoft\.NET\.Sdk\.(Web|BlazorWebAssembly)' }
$konsole = @($projects | Where-Object { -not (& $istWeb $_) })
$web = @($projects | Where-Object { & $istWeb $_ })

function Get-RelPfad($datei) { $datei.FullName.Substring($RepoPath.Length).TrimStart('\', '/') }

# --- 3. C#-Grundlagen: Tag2/Basics ------------------------------------------
$basics = $konsole | Where-Object { $_.FullName -match '(?i)[\\/]Basics[\\/]' } | Select-Object -First 1
if (-not $basics) { $basics = $konsole | Select-Object -First 1 }

$grundlagen = @(
    @{ K = 'Basics: for-Schleife';        Code = '\bfor\s*\(';                          Aus = 'Zahlen:\s*1\s+2\s+3\s+4\s+5\s+6\s+7\s+8\s+9\s+10\b'; Soll = 'Zahlen: 1 2 3 4 5 6 7 8 9 10'; CodeHinweis = 'eine for-Schleife' }
    # Eigene Logik ohne Vorlage: Die Zahlen muessen aus einer Schleife kommen, nicht als fester Text im Code stehen.
    @{ K = 'Basics: Vielfache von 3';     Code = '(?s)\A(?!.*\b3\D{1,6}6\D{1,6}9\D{1,6}12\b)'; Aus = 'Vielfache von 3:\s*3\s+6\s+9\s+12\s+15\s+18\s+21\s+24\s+27\s+30\b(?![ \t]+\d)'; Soll = 'Vielfache von 3: 3 6 9 12 15 18 21 24 27 30'; CodeHinweis = 'eine Schleife (die Zahlen duerfen nicht fest im Text stehen)' }
    @{ K = 'Basics: if / else';          Code = '(?s)\bif\s*\(.*\belse\b';             Aus = '(?s)\b7 ist ungerade\b.*\b8 ist gerade\b';              Soll = '7 ist ungerade / 8 ist gerade'; CodeHinweis = 'if und else' }
    @{ K = 'Basics: while-Schleife';      Code = '\bwhile\s*\(';                        Aus = 'Countdown:\s*3\s+2\s+1\s+Start';                        Soll = 'Countdown: 3 2 1 Start!'; CodeHinweis = 'eine while-Schleife' }
    @{ K = 'Basics: Methode Summe';       Code = '\bint\s+Summe\s*\(';                  Aus = 'Summe 1 bis 10:\s*55\b';                                Soll = 'Summe 1 bis 10: 55'; CodeHinweis = 'eine Methode "int Summe(int von, int bis)"' }
    @{ K = 'Basics: Liste und foreach';   Code = '(?s)List<string>.*\bforeach\s*\(';    Aus = 'Anzahl Lieblingsdinge:\s*([3-9]|\d\d+)\b';              Soll = 'Anzahl Lieblingsdinge: 3 (oder mehr)'; CodeHinweis = 'eine List<string> und foreach' }
)

if (-not $basics) {
    $results.Add((New-CheckResult 'C#-Projekt Tag2/Basics' $false `
        'Kein Konsolen-Projekt in Tag2 gefunden. Erstelle es mit "dotnet new console -o Tag2/Basics" (Uebung Tag 2, Aufgabe 2).'))
}
else {
    $rel = Get-RelPfad $basics
    $build = Invoke-WithTimeout -FilePath 'dotnet' -Arguments @('build', $basics.FullName, '-nologo', '-v', 'q') `
        -WorkingDirectory $basics.DirectoryName -TimeoutSeconds 240
    if ($build.ExitCode -ne 0) {
        $errors = ($build.Output -split "`r?`n" | Where-Object { $_ -match 'error' } | Select-Object -First 3) -join ' | '
        if ($build.TimedOut) { $errors = 'Build hat zu lange gedauert.' }
        $results.Add((New-CheckResult "C#-Projekt kompiliert ($rel)" $false "dotnet build schlaegt fehl: $errors"))
    }
    else {
        $results.Add((New-CheckResult "C#-Projekt kompiliert ($rel)" $true))
        $run = Invoke-WithTimeout -FilePath 'dotnet' -Arguments @('run', '--no-build', '--project', $basics.FullName) `
            -WorkingDirectory $basics.DirectoryName -TimeoutSeconds 60
        $out = [string]$run.Output
        $code = Get-ProjektQuelltext $basics.DirectoryName '*.cs'
        foreach ($g in $grundlagen) {
            $codeOk = $code -match $g.Code
            $ausOk = $out -match "(?i)$($g.Aus)"
            $hinweis = if ($run.TimedOut) { 'Programm wartet auf Eingabe oder endet nicht (kein Console.ReadLine() verwenden).' }
                       elseif (-not $ausOk) { "Erwartete Ausgabe: '$($g.Soll)'." }
                       else { "Die Ausgabe stimmt, aber im Code fehlt $($g.CodeHinweis)." }
            $results.Add((New-CheckResult $g.K ($codeOk -and $ausOk -and -not $run.TimedOut) $hinweis))
        }
    }
}

# --- 4. Erste Blazor-Seite: Tag2/MeinBlazor ---------------------------------
$blazor = $web | Where-Object { $_.FullName -match '(?i)[\\/]MeinBlazor[\\/]' } | Select-Object -First 1
if (-not $blazor) { $blazor = $web | Select-Object -First 1 }

if (-not $blazor) {
    $results.Add((New-CheckResult 'Blazor-Projekt in Tag2' $false `
        'Kein Blazor-Projekt in Tag2 gefunden. Erstelle es mit "dotnet new blazor -o Tag2/MeinBlazor" (Uebung Tag 2, Aufgabe 3).'))
    $results.Add((New-CheckResult 'Blazor: eigene Seite mit deinem Namen' $false 'Zuerst muss das Blazor-Projekt existieren.'))
    $results.Add((New-CheckResult 'Blazor: eigene Seite im NavMenu' $false 'Zuerst muss das Blazor-Projekt existieren.'))
    $results.Add((New-CheckResult 'Blazor: Seite mit Liste und Knopf' $false 'Zuerst muss das Blazor-Projekt existieren.'))
}
else {
    $rel = Get-RelPfad $blazor
    $build = Invoke-WithTimeout -FilePath 'dotnet' -Arguments @('build', $blazor.FullName, '-nologo', '-v', 'q') `
        -WorkingDirectory $blazor.DirectoryName -TimeoutSeconds 300
    if ($build.ExitCode -ne 0) {
        $errors = ($build.Output -split "`r?`n" | Where-Object { $_ -match 'error' } | Select-Object -First 3) -join ' | '
        if ($build.TimedOut) { $errors = 'Build hat zu lange gedauert.' }
        $results.Add((New-CheckResult "Blazor-Projekt kompiliert ($rel)" $false "dotnet build schlaegt fehl: $errors"))
    }
    else {
        $results.Add((New-CheckResult "Blazor-Projekt kompiliert ($rel)" $true))
    }

    # Eigene Seiten = .razor-Dateien mit @page, die nicht aus der Projektvorlage stammen
    $vorlage = @('/', '/counter', '/weather', '/error', '/not-found', '/notfound', '/auth')
    $seiten = @(Get-ChildItem -LiteralPath $blazor.DirectoryName -Recurse -File -Filter '*.razor' -Force |
        Where-Object { $_.FullName -notmatch '[\\/](bin|obj)[\\/]' } | ForEach-Object {
            $text = [string](Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8)
            foreach ($m in [regex]::Matches($text, '(?m)^\s*@page\s+"([^"]+)"')) {
                $route = $m.Groups[1].Value
                if ($route.ToLower() -notin $vorlage) {
                    [pscustomobject]@{ Datei = $_; Route = $route; Text = $text }
                }
            }
        })

    if (-not $name) {
        $results.Add((New-CheckResult 'Blazor: eigene Seite mit deinem Namen' $false `
            'Trage zuerst in der ersten Zeile von README.md deinen Namen ein ("# HF26 - Lerntagebuch von Anna Muster").'))
    }
    else {
        $mitName = @($seiten | Where-Object { $_.Text.IndexOf($name, [StringComparison]::OrdinalIgnoreCase) -ge 0 })
        $hinweis = if ($seiten.Count -eq 0) { 'Keine eigene Seite gefunden. Erstelle z.B. Components/Pages/UeberMich.razor mit @page "/ueber-mich".' }
                   else { "Deine Seite ($($seiten[0].Route)) muss deinen Namen '$name' enthalten (so wie in README.md, Zeile 1)." }
        $results.Add((New-CheckResult 'Blazor: eigene Seite mit deinem Namen' ($mitName.Count -gt 0) $hinweis))
    }

    $navMenu = Get-ChildItem -LiteralPath $blazor.DirectoryName -Recurse -File -Filter 'NavMenu.razor' -Force |
        Where-Object { $_.FullName -notmatch '[\\/](bin|obj)[\\/]' } | Select-Object -First 1
    $verlinkt = $false
    if ($navMenu -and $seiten.Count -gt 0) {
        $navText = [string](Get-Content -LiteralPath $navMenu.FullName -Raw -Encoding UTF8)
        foreach ($s in $seiten) {
            $ziel = [regex]::Escape($s.Route.TrimStart('/'))
            if ($navText -match "(?i)href\s*=\s*""/?$ziel""") { $verlinkt = $true }
        }
    }
    $hinweis = if (-not $navMenu) { 'NavMenu.razor nicht gefunden.' }
               elseif ($seiten.Count -eq 0) { 'Zuerst eine eigene Seite erstellen.' }
               else { "Fuege in Components/Layout/NavMenu.razor einen NavLink mit href=""$($seiten[0].Route.TrimStart('/'))"" ein (Uebung Tag 2, Aufgabe 4)." }
    $results.Add((New-CheckResult 'Blazor: eigene Seite im NavMenu' $verlinkt $hinweis))

    # Ausbau der eigenen Seite (Aufgabe 4.3): Liste mit @foreach, Knopf mit @onclick, Ein-/Ausblenden mit @if
    $bausteine = [ordered]@{ '@foreach (Liste)' = '@foreach\s*\('; '@onclick (Knopf)' = '@onclick\s*='; '@if (ein-/ausblenden)' = '@if\s*\(' }
    $fehlt = $null
    $ausgebaut = $false
    foreach ($s in @($seiten | Sort-Object { if ($name -and $_.Text.IndexOf($name, [StringComparison]::OrdinalIgnoreCase) -ge 0) { 0 } else { 1 } })) {
        $f = @($bausteine.Keys | Where-Object { $s.Text -notmatch $bausteine[$_] })
        if ($f.Count -eq 0) { $ausgebaut = $true; break }
        if ($null -eq $fehlt) { $fehlt = "Auf deiner Seite ($($s.Route)) fehlt noch: $($f -join ', '). Siehe Uebung Tag 2, Aufgabe 4, Schritt 3 (Vorbild: Counter.razor)." }
    }
    $hinweis = if ($seiten.Count -eq 0) { 'Zuerst eine eigene Seite erstellen.' } else { $fehlt }
    $results.Add((New-CheckResult 'Blazor: Seite mit Liste und Knopf' $ausgebaut $hinweis))
}

$results
