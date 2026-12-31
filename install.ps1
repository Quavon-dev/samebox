& {
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$from = if ($env:SAMEBOX_FROM) { $env:SAMEBOX_FROM } else { 'https://github.com/Quavon-dev/samebox/releases/latest/download' }
$name = 'samebox-windows-x64.zip'
$to = Join-Path $env:LOCALAPPDATA 'Programs\Samebox'
$running = $false
function mine($name) { Get-Process $name -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$to\*" } }
$work = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid())

if (-not [Environment]::Is64BitOperatingSystem) { throw 'samebox: needs 64-bit Windows' }
New-Item -ItemType Directory $work | Out-Null
try {
    'Downloading Samebox...'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $web = New-Object Net.WebClient
    $web.DownloadFile("$from/$name", "$work\$name")
    $web.DownloadFile("$from/SHA256SUMS", "$work\SHA256SUMS")
    $line = Get-Content "$work\SHA256SUMS" | Where-Object { $_.EndsWith("  $name") }
    if (-not $line) { throw "samebox: there is no checksum for $name" }
    if ((Get-FileHash "$work\$name" -Algorithm SHA256).Hash -ne $line.Split(' ')[0]) { throw 'samebox: the download is damaged, please try again' }
    Expand-Archive "$work\$name" $work

    if (mine 'samebox-app') { throw 'samebox: please close the Samebox window and try again' }
    & "$work\samebox\samebox.exe" --version | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'samebox: this build does not run here' }
    $ErrorActionPreference = 'Continue'
    $running = [bool]((& "$work\samebox\samebox.exe" stop 2>$null) -match 'stopped')
    $ErrorActionPreference = 'Stop'
    foreach ($try in 1..50) { if (-not (mine 'samebox')) { break }; Start-Sleep -Milliseconds 200 }
    if (mine 'samebox') { throw 'samebox: a samebox command is still running, please end it and try again' }
    New-Item -ItemType Directory -Force (Split-Path $to) | Out-Null
    if (-not (Test-Path $to) -and (Test-Path "$to.old")) { Move-Item "$to.old" $to }
    foreach ($left in "$to.new", "$to.old") { if (Test-Path $left) { Remove-Item -Recurse -Force $left } }
    Copy-Item -Recurse "$work\samebox" "$to.new"
    if (Test-Path $to) { Move-Item $to "$to.old" }
    try { Move-Item "$to.new" $to } catch { if (Test-Path "$to.old") { Move-Item "$to.old" $to }; throw }
    if (Test-Path "$to.old") { Remove-Item -Recurse -Force "$to.old" -ErrorAction SilentlyContinue }

    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
    $path = [string]$key.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
    if (($path -split ';') -notcontains $to) {
        $key.SetValue('Path', (@($path.TrimEnd(';'), $to) -ne '' -join ';'), 'ExpandString')
        # Setting any variable this way tells open windows to read PATH again
        [Environment]::SetEnvironmentVariable('SAMEBOX_INSTALL', $null, 'User')
    }
    $key.Close()
    if (Test-Path "$to\samebox-app.exe") {
        $link = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path ([Environment]::GetFolderPath('Programs')) 'Samebox.lnk'))
        $link.TargetPath = "$to\samebox-app.exe"
        $link.IconLocation = "$to\samebox.ico"
        $link.Save()
        'Samebox is installed. Open it from the Start menu, or type "samebox help" in a new terminal.'
    } else {
        'Samebox is installed. Open a new terminal and type: samebox help'
    }
} finally {
    if ($running -and (Test-Path "$to\samebox.exe")) { & "$to\samebox.exe" status | Out-Null }
    Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}
}
