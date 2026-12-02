# Verifica que PowerShell se está ejecutando como Administrador
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Error "Ejecuta este script en una ventana de PowerShell como Administrador."
    exit 1
}

$TaskName       = "EjecutarScriptCada5MinAlInicio"
$ScriptObjetivo = "C:\Users\Public\Documents\rv.ps1"

# 1. Acción: ejecutar el .ps1 como administrador (SYSTEM) sin ventana
$Action = New-ScheduledTaskAction `
    -Execute "powershell.exe" `
    -Argument "-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$ScriptObjetivo`""

# 2. Patrón de repetición: cada 5 minutos (PT5M) de forma indefinida
$Repetition = New-CimInstance `
    -ClassName "MSFT_TaskRepetitionPattern" `
    -Namespace "Root\Microsoft\Windows\TaskScheduler" `
    -Property @{
        Interval          = "PT1M"
        StopAtDurationEnd = $false
    } `
    -ClientOnly

# 3. Disparador al iniciar el equipo con la repetición asignada
$Trigger = New-ScheduledTaskTrigger -AtStartup
$Trigger.Repetition = $Repetition

# 4. Privilegios máximos (SYSTEM) y ajustes en segundo plano
$Principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
$Settings  = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -MultipleInstances IgnoreNew

Register-ScheduledTask `
    -TaskName $TaskName `
    -Action $Action `
    -Trigger $Trigger `
    -Principal $Principal `
    -Settings $Settings `
    -Description "Ejecuta $ScriptObjetivo al iniciar el equipo y cada 5 minutos." `
    -Force

Write-Host "Tarea '$TaskName' registrada correctamente." -ForegroundColor Green
