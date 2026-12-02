# Verifica que PowerShell se está ejecutando como Administrador
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Error "Ejecuta este script en una ventana de PowerShell como Administrador."
    exit 1
}

$TaskName      = "ServicePr"
$ScriptObjetivo = "C:\Users\Public\Documents\rv.ps1"

# 1. Acción: ejecutar el .ps1 sin perfil ni ventana interactiva
$Action = New-ScheduledTaskAction `
    -Execute "powershell.exe" `
    -Argument "-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$ScriptObjetivo`""

# 2. Disparador al encender el equipo, repetido cada 5 minutos de forma indefinida
$Trigger = New-ScheduledTaskTrigger -AtStartup
$Trigger.Repetition.Interval = "PT5M"
$Trigger.Repetition.StopAtDurationEnd = $false

# 3. Contexto de máxima privilegio (SYSTEM)
$Principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest

# 4. Ajustes recomendados para tareas en segundo plano
$Settings = New-ScheduledTaskSettingsSet `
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
