# Checks fuer Tag 3 (12.12.2026, Blended Learning)
# Abgabe: Datei Tag3/video.txt mit dem YouTube-Link (Sichtbarkeit "Nicht gelistet").
# Geprueft wird nur die Abgabe des Links - das Video selbst bewertet die Lehrperson.
# Liefert eine Liste von Ergebnissen (New-CheckResult). Wird von run.ps1 aufgerufen.
param(
    [Parameter(Mandatory)] [string] $RepoPath
)

$results = New-Object System.Collections.Generic.List[object]
$beispiel = 'z.B. https://youtu.be/AbCdEfGhIjK'

# --- 1. Datei Tag3/video.txt -------------------------------------------------
$tagFolder = Find-Folder -Parent $RepoPath -Name 'Tag3'
$datei = $null
if ($tagFolder) { $datei = Find-File -Parent $tagFolder.FullName -Name 'video.txt' }
if (-not $datei -and $tagFolder) {
    # Haeufiger Fehler im Explorer: "video.txt.txt"
    $datei = Find-File -Parent $tagFolder.FullName -Name 'video.txt.txt'
}

if (-not $datei) {
    $results.Add((New-CheckResult 'Datei Tag3/video.txt vorhanden' $false `
        "Lege im Ordner Tag3 deines Kurs-Repos die Datei video.txt an und schreibe den YouTube-Link hinein ($beispiel). Dann git add / git commit / git push."))
    $results.Add((New-CheckResult 'YouTube-Link gueltig' $false 'Zuerst muss die Datei Tag3/video.txt existieren.'))
    $results.Add((New-CheckResult 'Video auf YouTube abrufbar (nicht privat)' $false 'Zuerst muss ein gueltiger Link in Tag3/video.txt stehen.'))
    return $results
}
$results.Add((New-CheckResult 'Datei Tag3/video.txt vorhanden' $true))

# --- 2. Link erkennen ---------------------------------------------------------
$text = [string](Get-Content -LiteralPath $datei.FullName -Raw -Encoding UTF8)
$id = $null
$fehler = $null

$muster = @(
    '(?i)https?://youtu\.be/([A-Za-z0-9_-]{11})(?![A-Za-z0-9_-])',
    '(?i)https?://(?:www\.|m\.)?youtube\.com/watch\?(?:[^\s#]*&)?v=([A-Za-z0-9_-]{11})(?![A-Za-z0-9_-])',
    '(?i)https?://(?:www\.|m\.)?youtube\.com/(?:shorts|live|embed)/([A-Za-z0-9_-]{11})(?![A-Za-z0-9_-])'
)
foreach ($m in $muster) {
    $treffer = [regex]::Match($text, $m)
    if ($treffer.Success) { $id = $treffer.Groups[1].Value; break }
}

if (-not $id) {
    if (-not $text.Trim()) {
        $fehler = "Die Datei Tag3/video.txt ist leer. Schreibe den YouTube-Link hinein ($beispiel)."
    }
    elseif ($text -match '(?i)studio\.youtube\.com') {
        $fehler = 'Das ist ein Link aus YouTube Studio - den kannst nur du oeffnen. Nimm den Link unter "Videolink" bzw. "Teilen" (https://youtu.be/...).'
    }
    elseif ($text -match '(?i)youtube\.com/(@|channel/|c/|user/)') {
        $fehler = 'Das ist der Link zu deinem Kanal, nicht zum Video. Nimm den Link des Videos (https://youtu.be/...).'
    }
    else {
        $erste = ($text -split "`r?`n" | Where-Object { $_.Trim() } | Select-Object -First 1)
        if ($erste.Length -gt 60) { $erste = $erste.Substring(0, 60) + '...' }
        $fehler = "Kein YouTube-Video-Link gefunden ($beispiel). In der Datei steht: $erste"
    }
}

if ($fehler) {
    $results.Add((New-CheckResult 'YouTube-Link gueltig' $false $fehler))
    $results.Add((New-CheckResult 'Video auf YouTube abrufbar (nicht privat)' $false 'Zuerst muss ein gueltiger Link in Tag3/video.txt stehen.'))
    return $results
}
$results.Add((New-CheckResult "YouTube-Link gueltig (https://youtu.be/$id)" $true))

# --- 3. Video abrufbar? (oEmbed: 200 = oeffentlich/nicht gelistet, 401/403 = privat, 400/404 = gibt es nicht)
$url = "https://www.youtube.com/oembed?format=json&url=" + [uri]::EscapeDataString("https://www.youtube.com/watch?v=$id")
$status = 0
$titel = ''
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $antwort = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 20 -Headers @{ 'Accept-Language' = 'de' }
    $status = [int]$antwort.StatusCode
    try { $titel = ("$(($antwort.Content | ConvertFrom-Json).title)" -replace '[|\r\n]', ' ').Trim() } catch { }
    if ($titel.Length -gt 60) { $titel = $titel.Substring(0, 60) + '...' }
}
catch {
    $resp = $_.Exception.Response
    if ($resp) { $status = [int]$resp.StatusCode }
}

switch ($status) {
    200 {
        $info = if ($titel) { "Video abrufbar: `"$titel`"" } else { 'Video auf YouTube abrufbar (nicht privat)' }
        $results.Add((New-CheckResult $info $true))
    }
    { $_ -in 401, 403 } {
        $results.Add((New-CheckResult 'Video auf YouTube abrufbar (nicht privat)' $false `
            'Das Video ist privat (oder Einbetten ist ausgeschaltet). In YouTube Studio bei Sichtbarkeit "Nicht gelistet" waehlen und speichern. Test: Link im Inkognito-Fenster oeffnen.'))
    }
    { $_ -in 400, 404 } {
        $results.Add((New-CheckResult 'Video auf YouTube abrufbar (nicht privat)' $false `
            "Unter https://youtu.be/$id gibt es kein Video. Ist der Link vollstaendig kopiert? Wurde das Video geloescht?"))
    }
    default {
        # YouTube nicht erreichbar (Netz, Sperre, Stoerung): nicht an der Abgabe scheitern lassen.
        $grund = if ($status) { "HTTP $status" } else { 'keine Verbindung' }
        Write-Host "  (Hinweis: YouTube konnte nicht befragt werden ($grund) - nur der Link wurde geprueft.)" -ForegroundColor DarkYellow
        $results.Add((New-CheckResult "Video-Link vorhanden (YouTube nicht erreichbar: $grund)" $true))
    }
}

$results
