# Installs zi on Windows (x86-64): downloads the release, checks its SHA-256, puts zi.exe in
# %LOCALAPPDATA%\Programs\zi and adds that folder to your user PATH.
#
#   irm https://raw.githubusercontent.com/ziro-language/Ziro/main/scripts/install.ps1 | iex
#
# Settings (environment variables):
#   ZI_VERSION      a release tag such as v0.1.0 (default: the latest release)
#   ZI_INSTALL_DIR  where to put zi.exe (default: %LOCALAPPDATA%\Programs\zi)
#   ZI_BASE_URL     where the release files are (default: the GitHub release)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

$repo = "ziro-language/Ziro"
$dir = if ($env:ZI_INSTALL_DIR) { $env:ZI_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA "Programs\zi" }

if ($env:ZI_BASE_URL) { $base = $env:ZI_BASE_URL }
elseif ($env:ZI_VERSION) { $base = "https://github.com/$repo/releases/download/$($env:ZI_VERSION)" }
else { $base = "https://github.com/$repo/releases/latest/download" }

$work = Join-Path ([System.IO.Path]::GetTempPath()) ("zi-install-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $work | Out-Null
try {
    Write-Host "Downloading zi from $base"
    Invoke-WebRequest "$base/zi-windows-x64.exe" -OutFile (Join-Path $work "zi-windows-x64.exe")
    Invoke-WebRequest "$base/SHA256SUMS" -OutFile (Join-Path $work "SHA256SUMS")

    $line = Get-Content (Join-Path $work "SHA256SUMS") | Where-Object { $_ -match "zi-windows-x64\.exe$" } | Select-Object -First 1
    $expected = if ($line) { ($line -split "\s+")[0].ToLowerInvariant() } else { "" }
    $actual = (Get-FileHash (Join-Path $work "zi-windows-x64.exe") -Algorithm SHA256).Hash.ToLowerInvariant()
    if (-not $expected -or $expected -ne $actual) {
        throw "the download does not match SHA256SUMS; nothing was installed."
    }

    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Copy-Item (Join-Path $work "zi-windows-x64.exe") (Join-Path $dir "zi.exe") -Force
    Write-Host ("Installed " + (& (Join-Path $dir "zi.exe") --version) + " to " + (Join-Path $dir "zi.exe"))

    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $parts = if ($userPath) { $userPath -split ";" } else { @() }
    if ($parts -notcontains $dir) {
        [Environment]::SetEnvironmentVariable("Path", (($parts + $dir) | Where-Object { $_ }) -join ";", "User")
        Write-Host "Added $dir to your PATH. Open a new terminal to use zi."
    }
}
finally {
    Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}