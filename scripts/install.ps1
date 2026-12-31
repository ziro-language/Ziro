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

# Downloads a file and goes on where it stopped when the connection breaks. curl.exe, a part of Windows 10 and 11, shows
# how far it is; without it, or when it cannot reach the address, PowerShell downloads without a word.
function Get-ZiFile($url, $file, [switch]$small) {
    # Other hosts than the console take what curl writes about its progress for errors.
    if ($Host.Name -eq "ConsoleHost" -and (Get-Command curl.exe -CommandType Application -ErrorAction SilentlyContinue)) {
        $show = if ($small) { "--silent" } else { "--progress-bar" }
        foreach ($try in 1..5) {
            & curl.exe --fail --location $show --connect-timeout 20 --speed-limit 100 --speed-time 30 --continue-at - --output $file $url
            if ($LASTEXITCODE -eq 0) { return }
            if ($LASTEXITCODE -eq 22) { break }
            # The server cannot go on in the middle of a file: from the start, then.
            if ($LASTEXITCODE -eq 33) { Remove-Item $file -ErrorAction SilentlyContinue }
            if ($try -lt 5) { Write-Host "The connection broke; trying again..."; Start-Sleep -Seconds 2 }
        }
        Remove-Item $file -ErrorAction SilentlyContinue
    }
    # Without -UseBasicParsing, Windows PowerShell stops and asks whether it may run what it downloads.
    Invoke-WebRequest $url -OutFile $file -UseBasicParsing
}

$work = Join-Path ([System.IO.Path]::GetTempPath()) ("zi-install-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $work | Out-Null
try {
    $target = Join-Path $dir "zi.exe"
    Get-ZiFile "$base/SHA256SUMS" (Join-Path $work "SHA256SUMS") -small
    $line = Get-Content (Join-Path $work "SHA256SUMS") | Where-Object { $_ -match "zi-windows-x64\.exe$" } | Select-Object -First 1
    $expected = if ($line) { ($line -split "\s+")[0].ToLowerInvariant() } else { "" }

    if ($expected -and (Test-Path $target) -and (Get-FileHash $target -Algorithm SHA256).Hash.ToLowerInvariant() -eq $expected) {
        Write-Host ((& $target --version) + " is installed already, in $target")
    }
    else {
        Write-Host "Downloading zi (about 12 MB) from $base"
        $download = Join-Path $work "zi-windows-x64.exe"
        Get-ZiFile "$base/zi-windows-x64.exe" $download
        if (-not $expected -or $expected -ne (Get-FileHash $download -Algorithm SHA256).Hash.ToLowerInvariant()) {
            throw "the download does not match SHA256SUMS; nothing was installed."
        }
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        # Windows does not overwrite a program that runs, such as the language server of an open editor, but it renames it.
        Remove-Item (Join-Path $dir "zi-old-*.exe") -ErrorAction SilentlyContinue
        if (Test-Path $target) { Move-Item $target (Join-Path $dir ("zi-old-" + [guid]::NewGuid().ToString("N") + ".exe")) }
        Copy-Item $download $target
        Remove-Item (Join-Path $dir "zi-old-*.exe") -ErrorAction SilentlyContinue
        Write-Host ("Installed " + (& $target --version) + " to $target")
    }

    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $parts = if ($userPath) { $userPath -split ";" } else { @() }
    if ($parts -notcontains $dir) {
        [Environment]::SetEnvironmentVariable("Path", (($parts + $dir) | Where-Object { $_ }) -join ";", "User")
        Write-Host "Added $dir to your PATH. Other terminals that are open now need to be opened again."
    }
    # The PATH above is for new windows; this one keeps its own.
    if (($env:Path -split ";") -notcontains $dir) { $env:Path = $env:Path.TrimEnd(";") + ";" + $dir }
    Write-Host "Try it: zi --version"
}
finally {
    Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}