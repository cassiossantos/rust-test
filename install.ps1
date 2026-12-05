# test-scan installer for Windows
#
# Latest:
#   irm https://raw.githubusercontent.com/cassiossantos/rust-test/main/install.ps1 | iex
#
# Specific version / options (env vars, because `| iex` can't take parameters):
#   $env:TEST_SCAN_VERSION = "v0.1.1"                 # default: latest stable
#   $env:TEST_SCAN_INSTALL_DIR = "C:\tools\test-scan"  # default: %LOCALAPPDATA%\Programs\test-scan
#   $env:TEST_SCAN_REQUIRE_ATTESTATION = "1"          # fail if `gh attestation verify` can't run/pass
#   $env:TEST_SCAN_NO_PATH = "1"                      # don't touch the user PATH

function Install-TestScan {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'   # Invoke-WebRequest is very slow with the progress bar on PS 5.1

    $Repo   = 'cassiossantos/rust-test'
    $Bin    = 'test-scan'
    $Target = 'x86_64-pc-windows-msvc'

    # PS 5.1 may default to TLS 1.0/1.1
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    # --- Architecture -------------------------------------------------------
    $arch = $env:PROCESSOR_ARCHITECTURE
    if ($env:PROCESSOR_ARCHITEW6432) { $arch = $env:PROCESSOR_ARCHITEW6432 }
    switch ($arch) {
        'AMD64' { }
        'ARM64' { Write-Warning "No native ARM64 build; installing x64 (runs under emulation)." }
        default { throw "Unsupported architecture: $arch" }
    }

    # --- Version ------------------------------------------------------------
    $tag = $env:TEST_SCAN_VERSION
    if (-not $tag) {
        Write-Host "Resolving latest release..."
        $rel = Invoke-RestMethod -UseBasicParsing -Headers @{ 'User-Agent' = "$Bin-installer" } `
               -Uri "https://api.github.com/repos/$Repo/releases/latest"
        $tag = $rel.tag_name
    }
    if ($tag -notmatch '^v') { $tag = "v$tag" }

    $asset   = "$Bin-$tag-$Target.zip"
    $baseUrl = "https://github.com/$Repo/releases/download/$tag"

    # --- Download -----------------------------------------------------------
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ("$Bin-" + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        $zip  = Join-Path $tmp $asset
        $sums = Join-Path $tmp 'SHA256SUMS'

        Write-Host "Downloading $asset ($tag)..."
        Invoke-WebRequest -UseBasicParsing -Uri "$baseUrl/$asset"     -OutFile $zip
        Invoke-WebRequest -UseBasicParsing -Uri "$baseUrl/SHA256SUMS" -OutFile $sums

        # --- Checksum (fail closed) -----------------------------------------
        $line = Get-Content $sums | Where-Object { $_ -match "\s\*?$([regex]::Escape($asset))$" } | Select-Object -First 1
        if (-not $line) { throw "SHA256SUMS has no entry for $asset" }
        $expected = ($line -split '\s+')[0].ToLower()
        $actual   = (Get-FileHash -Algorithm SHA256 -Path $zip).Hash.ToLower()
        if ($expected -ne $actual) {
            throw "Checksum mismatch for $asset`n  expected: $expected`n  actual:   $actual"
        }
        Write-Host "Checksum OK  $actual"

        # --- Provenance (optional, needs GitHub CLI) ------------------------
        $requireAtt = $env:TEST_SCAN_REQUIRE_ATTESTATION -eq '1'
        if (Get-Command gh -ErrorAction SilentlyContinue) {
            & gh attestation verify $zip --repo $Repo | Out-Host
            if ($LASTEXITCODE -ne 0) {
                if ($requireAtt) { throw "Attestation verification failed" }
                Write-Warning "Attestation verification failed (continuing; set TEST_SCAN_REQUIRE_ATTESTATION=1 to enforce)."
            } else {
                Write-Host "Provenance OK (SLSA attestation verified)"
            }
        } elseif ($requireAtt) {
            throw "TEST_SCAN_REQUIRE_ATTESTATION=1 but GitHub CLI (gh) is not installed"
        } else {
            Write-Host "Skipping provenance check (install GitHub CLI to enable)."
        }

        # --- Install ----------------------------------------------------------
        $dir = $env:TEST_SCAN_INSTALL_DIR
        if (-not $dir) { $dir = Join-Path $env:LOCALAPPDATA "Programs\$Bin" }
        New-Item -ItemType Directory -Force -Path $dir | Out-Null

        Expand-Archive -Path $zip -DestinationPath $tmp -Force
        $exe = Join-Path $tmp "$Bin.exe"
        if (-not (Test-Path $exe)) { throw "$Bin.exe not found inside $asset" }
        Copy-Item $exe (Join-Path $dir "$Bin.exe") -Force   # overwrite = upgrade in place

        # --- PATH (user scope, no admin) -------------------------------------
        if ($env:TEST_SCAN_NO_PATH -ne '1') {
            $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
            $parts = @()
            if ($userPath) { $parts = $userPath -split ';' | Where-Object { $_ } }
            if ($parts -notcontains $dir) {
                [Environment]::SetEnvironmentVariable('Path', (($parts + $dir) -join ';'), 'User')
                Write-Host "Added $dir to user PATH (new terminals pick it up)."
            }
            if (($env:Path -split ';') -notcontains $dir) { $env:Path = "$env:Path;$dir" }
        }

        Write-Host ""
        Write-Host "Installed $Bin $tag -> $dir\$Bin.exe"
        & (Join-Path $dir "$Bin.exe") --version 2>$null | Out-Host
    }
    finally {
        Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
    }
}

Install-TestScan
