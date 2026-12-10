[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
try {
    $root = Join-Path $env:APPDATA 'obs-studio'
    $obs = Join-Path $env:ProgramFiles 'obs-studio\bin\64bit\obs64.exe'
    $spotify = Join-Path $env:APPDATA 'Spotify\Spotify.exe'
    $service = (Get-Content -LiteralPath (Join-Path $root 'basic\profiles\VRChat Radio\service.json') -Raw | ConvertFrom-Json).settings
    if ($service.server -ne 'rtmp://topaz.chat/live' -or $service.key -notmatch '^[A-Za-z0-9_-]{12,128}$' -or
        !(Test-Path -LiteralPath $obs) -or !(Test-Path -LiteralPath (Join-Path $root 'basic\scenes\VRChat Radio.json'))) {
        throw 'The VRChat Radio installation is incomplete.'
    }
    Set-Clipboard -Value ('rtspt://topaz.chat/live/' + $service.key)
    $shell = New-Object -ComObject WScript.Shell
    $player = Get-Process Spotify -ErrorAction SilentlyContinue | Where-Object MainWindowHandle -ne 0 | Select-Object -First 1
    if ($player) {
        $null = $shell.AppActivate($player.Id)
    } elseif (Test-Path -LiteralPath $spotify) {
        Start-Process -FilePath $spotify
    } else {
        Start-Process 'spotify:'
    }
    $running = @(Get-Process obs64 -ErrorAction SilentlyContinue)
    if ($running.Count -eq 1 -and $running[0].MainWindowTitle -like '*Profile: VRChat Radio - Scenes: VRChat Radio*') {
        $null = $shell.AppActivate($running[0].Id)
        return
    }
    if ($running.Count -gt 0) {
        throw 'The player URL has been copied. OBS is already open. Select VRChat Radio in both Profile and Scene Collection when OBS is idle.'
    }
    Start-Process -FilePath $obs -WorkingDirectory (Split-Path $obs) -ArgumentList '--profile "VRChat Radio" --collection "VRChat Radio"'
} catch {
    $dialog = New-Object -ComObject WScript.Shell
    $null = $dialog.Popup($_.Exception.Message, 0, 'VRChat Radio', 48)
    exit 1
}
