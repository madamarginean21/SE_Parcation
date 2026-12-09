# Masoara timpul total al fiecarei scene, in milisecunde.
#
# (time) din FuzzyCLIPS pe Windows are rezolutie de 1 secunda, iar o scena
# dureaza cateva milisecunde, deci timpul se masoara din afara CLIPS:
#   - fiecare scena se ruleaza de $Repetari ori, cu iesirea ignorata;
#   - din timpul mediu se scade timpul de pornire al FuzzyCLIPS
#     (masurat separat, cu un batch care doar iese).
#
# Rulare, din folderul proiectului:
#   powershell -ExecutionPolicy Bypass -File .\masoara_timp.ps1
#   powershell -ExecutionPolicy Bypass -File .\masoara_timp.ps1 -Repetari 20 -Clips "C:\cale\fz_clips.exe"

param(
    [int]$Repetari = 10,
    [string]$Clips = (Join-Path $PSScriptRoot "..\..\..\FuzzyCLIPS64-master\FuzzyCLIPS64-master\source\fz_clips.exe")
)

if (-not (Test-Path $Clips)) {
    Write-Error "Nu gasesc FuzzyCLIPS la '$Clips'. Dati calea cu -Clips."
    exit 1
}

Set-Location $PSScriptRoot

function Measure-Batch([string]$BatFile) {
    $total = 0.0
    for ($i = 0; $i -lt $Repetari; $i++) {
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        & $Clips -f $BatFile *> $null
        $sw.Stop()
        $total += $sw.Elapsed.TotalMilliseconds
    }
    return $total / $Repetari
}

# Pornirea FuzzyCLIPS, fara nicio scena
$batGol = Join-Path $env:TEMP "se_parcare_gol.bat"
Set-Content -Path $batGol -Value "(exit)" -Encoding ascii
$pornire = Measure-Batch $batGol

$fisiere = "headers.clp", "MAIN-rules.clp", "PERCEPT-MANAGER.clp", "AddMomentBelifsGetStartTime.clp",
           "DRIVER-AGENT.clp", "TellDeleteMomentBelifsGetEndTime.clp", "initials.clp", "maneuverValidityASK.clp"

$rezultate = foreach ($dir in Get-ChildItem -Directory .\percepts | Sort-Object Name) {
    # Acelasi lucru ca fisierul go, dar scena se alege aici, fara a modifica headers.clp
    $linii = @("(clear)")
    $linii += $fisiere | ForEach-Object { "(load `"$_`")" }
    $linii += "(reset)"
    # ?*perceptsDir* apartine modulului PERCEPT-MANAGER, deci se seteaza din el
    $linii += "(set-current-module PERCEPT-MANAGER)"
    $linii += "(bind ?*perceptsDir* `"./percepts/$($dir.Name)/`")"
    $linii += "(set-current-module MAIN)"
    $linii += "(run ?*totalNrRules*)"
    $linii += "(exit)"
    $bat = Join-Path $env:TEMP "se_parcare_$($dir.Name).bat"
    Set-Content -Path $bat -Value $linii -Encoding ascii

    $cadre = (Get-ChildItem $dir.FullName -Filter "t*.clp").Count
    $scena = [math]::Max(0, (Measure-Batch $bat) - $pornire)
    [pscustomobject]@{
        "Scena"            = $dir.Name
        "Cadre"            = $cadre
        "Timp scena (ms)"  = [math]::Round($scena, 1)
        "Timp/cadru (ms)"  = [math]::Round($scena / $cadre, 2)
    }
}

"Pornire FuzzyCLIPS (scazuta din rezultate): {0:N0} ms, medie pe {1} rulari" -f $pornire, $Repetari
$rezultate | Format-Table -AutoSize
