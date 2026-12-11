[CmdletBinding()]
param(
    [ValidateSet('All', 'Twitch', 'Radio', 'Video')]
    [string]$Setup = 'All',
    [string]$ObsRoot = (Join-Path $env:APPDATA 'obs-studio'),
    [string]$Desktop = [Environment]::GetFolderPath('Desktop'),
    [switch]$Staging
)
$ErrorActionPreference = 'Stop'
if (!$Staging -and (Get-Process obs64 -ErrorAction SilentlyContinue)) {
    throw 'Close OBS before importing. If you are streaming or recording, finish that session first.'
}
if ($Staging -and (([IO.Path]::GetFullPath($ObsRoot).TrimEnd('\') -eq (Join-Path $env:APPDATA 'obs-studio')) -or
                  ([IO.Path]::GetFullPath($Desktop).TrimEnd('\') -eq [Environment]::GetFolderPath('Desktop')))) {
    throw 'Staging requires both a separate OBS directory and a separate Desktop directory.'
}

$repo = Split-Path $PSScriptRoot -Parent
$setups = @()
if ($Setup -in 'All', 'Twitch') { $setups += @{ Profile = 'Twitch-Starlink'; Scene = 'Twitch - Starlink' } }
if ($Setup -in 'All', 'Radio') { $setups += @{ Profile = 'VRChat Radio'; Scene = 'VRChat Radio' } }
if ($Setup -in 'All', 'Video') { $setups += @{ Profile = 'VRChat Video'; Scene = 'VRChat Video' } }
$basic = Join-Path $ObsRoot 'basic'
$assetDir = Join-Path $basic 'radio-assets'
$radioDesk = Join-Path $Desktop 'VRChat Radio'

foreach ($item in $setups) {
    foreach ($destination in (Join-Path $basic "profiles\$($item.Profile)"), (Join-Path $basic "scenes\$($item.Scene).json")) {
        if (Test-Path -LiteralPath $destination) { throw "Already exists: $destination. Back it up and rename it from OBS before importing." }
    }
}

if ($Setup -in 'All', 'Radio') {
    foreach ($destination in (Join-Path $assetDir 'Radio.png'), (Join-Path $assetDir 'Open-VRChat-Radio.ps1'), $radioDesk) {
        if (Test-Path -LiteralPath $destination) { throw "Already exists: $destination. Back it up and move it before importing." }
    }
}

if ($Setup -in 'All', 'Radio', 'Video') {
    $inputs = @(Get-PnpDevice -Class AudioEndpoint -PresentOnly | Where-Object {
        $_.Status -eq 'OK' -and $_.FriendlyName -eq 'Hi-Fi Cable Input (VB-Audio Hi-Fi Cable)' -and
        $_.InstanceId -match '^SWD\\MMDEVAPI\\\{0\.0\.0\.'
    })
    $outputs = @(Get-PnpDevice -Class AudioEndpoint -PresentOnly | Where-Object {
        $_.Status -eq 'OK' -and $_.FriendlyName -eq 'Hi-Fi Cable Output (VB-Audio Hi-Fi Cable)' -and
        $_.InstanceId -match '^SWD\\MMDEVAPI\\\{0\.0\.1\.'
    })
    if ($inputs.Count -ne 1 -or $outputs.Count -ne 1) {
        throw 'Install the official VB-Audio Hi-Fi Cable first. The VRChat setups require exactly one live playback endpoint and one live recording endpoint.'
    }
    foreach ($endpoint in $inputs[0],$outputs[0]) {
        $id = ($endpoint.InstanceId -split '\.')[-1]
        $flow = if ($endpoint.InstanceId -match '\{0\.0\.0\.') {'Render'} else {'Capture'}
        $properties = Get-Item -LiteralPath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\$flow\$id\Properties"
        $format = $properties.GetValue('{f19f064d-082c-4e27-bc73-6882a1bb8e4c},0')
        if ($format.Length -lt 24 -or [BitConverter]::ToInt16($format, 10) -ne 2 -or [BitConverter]::ToInt32($format, 12) -ne 48000) {
            throw "Set $($endpoint.FriendlyName) to stereo at 48,000 Hz in the Windows Sound control panel first."
        }
    }
}

if ($Setup -in 'All', 'Radio') {
    $bytes = New-Object byte[] 12
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    $radioKey = 'vrc-radio-' + [BitConverter]::ToString($bytes).Replace('-', '').ToLowerInvariant()
}

function Save-Json($Path, $Data) {
    [IO.File]::WriteAllText($Path, ($Data | ConvertTo-Json -Depth 60) + [Environment]::NewLine, (New-Object Text.UTF8Encoding($false)))
}

New-Item -ItemType Directory -Force -Path (Join-Path $basic 'profiles'), (Join-Path $basic 'scenes') | Out-Null
foreach ($item in $setups) {
    $profileDir = Join-Path $basic "profiles\$($item.Profile)"
    Copy-Item -LiteralPath (Join-Path $repo "profiles\$($item.Profile)") -Destination $profileDir -Recurse
    $scene = Get-Content -LiteralPath (Join-Path $repo "scenes\$($item.Scene).json") -Raw | ConvertFrom-Json
    if ($item.Profile -in 'VRChat Radio', 'VRChat Video') {
        $scene.sources | Where-Object { $_.id -eq 'wasapi_input_capture' -and $_.name -eq 'Hi-Fi Cable' } |
            ForEach-Object { $_.settings.device_id = $outputs[0].InstanceId.Substring('SWD\MMDEVAPI\'.Length) }
    }
    if ($item.Profile -eq 'VRChat Radio') {
        New-Item -ItemType Directory -Force -Path $assetDir, $radioDesk | Out-Null
        $image = Join-Path $assetDir 'Radio.png'
        Copy-Item -LiteralPath (Join-Path $repo 'assets\Radio.png') -Destination $image
        $scene.sources | Where-Object { $_.id -eq 'image_source' -and $_.name -ceq 'RADIO' } | ForEach-Object { $_.settings.file = $image.Replace('\','/') }
        $service = Get-Content -LiteralPath (Join-Path $profileDir 'service.json') -Raw | ConvertFrom-Json
        $service.settings.key = $radioKey
        Save-Json (Join-Path $profileDir 'service.json') $service
        $launcher = Join-Path $assetDir 'Open-VRChat-Radio.ps1'
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'Open-VRChat-Radio.ps1') -Destination $launcher
        $sh = New-Object -ComObject WScript.Shell
        $shortcut = $sh.CreateShortcut((Join-Path $radioDesk 'Open VRChat Radio.lnk'))
        $shortcut.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $shortcut.Arguments = '-NoProfile -STA -WindowStyle Hidden -File "' + $launcher + '"'
        $shortcut.WorkingDirectory = $assetDir
        $shortcut.WindowStyle = 7
        $shortcut.Description = 'Open Spotify and OBS and copy the VRChat Radio URL'
        $shortcut.Save()
        Set-Content -LiteralPath (Join-Path $radioDesk 'Instructions.txt') -Encoding utf8 -Value @(
            'Open the shortcut. Play audio in Spotify, then select Start Streaming in OBS.',
            'In VRChat, select Stream in the player and paste the copied URL. Use Resync if it is already loaded.',
            'Use Spotify Settings > Output > Device to select Hi-Fi Cable Input (VB-Audio Hi-Fi Cable).',
            'Select your usual output in Spotify to listen directly again.',
            'OBS recording endpoint: Hi-Fi Cable Output (VB-Audio Hi-Fi Cable)',
            "Stream key: $radioKey",
            "Player URL: rtspt://topaz.chat/live/$radioKey"
        )
    }
    Save-Json (Join-Path $basic "scenes\$($item.Scene).json") $scene
    Write-Output "Imported $($item.Scene)"
}
