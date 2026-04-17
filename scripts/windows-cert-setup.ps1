# windows-cert-setup.ps1
#
# Generates an Apple Distribution certificate on WINDOWS (no Mac required)
# and packages it as a .p12 for use with the GitHub Actions iOS workflow.
#
# Prerequisites:
#   - OpenSSL installed (winget install ShiningLight.OpenSSL.Light)
#   - You've already downloaded the .cer from developer.apple.com
#     (Claude can drive the upload in Chrome once you have the .csr produced by
#      Phase 1 below. Save the resulting .cer into the SAME folder as this
#      script before running Phase 2.)
#
# Usage:
#   Phase 1 — generate the private key + CSR:
#     .\windows-cert-setup.ps1 -Phase 1 -Email "you@cowboysac.com"
#
#   Phase 2 — combine the downloaded .cer with the key into a .p12:
#     .\windows-cert-setup.ps1 -Phase 2 -P12Password "a-strong-password-you-remember"
# ---------------------------------------------------------------------

param(
    [Parameter(Mandatory = $true)] [ValidateSet(1, 2)] [int] $Phase,
    [string] $Email,
    [string] $P12Password
)

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition

$key  = Join-Path $here "hvacpro.key"
$csr  = Join-Path $here "hvacpro.csr"
$cer  = Join-Path $here "distribution.cer"    # drop the downloaded .cer here (named this)
$p12  = Join-Path $here "hvacpro-dist.p12"

function Assert-OpenSSL {
    if (-not (Get-Command openssl -ErrorAction SilentlyContinue)) {
        Write-Host "openssl not found. Install with:"
        Write-Host "  winget install ShiningLight.OpenSSL.Light"
        Write-Host "  (then restart PowerShell)"
        exit 1
    }
}

Assert-OpenSSL

switch ($Phase) {

    1 {
        if (-not $Email) { Write-Error "Provide -Email you@cowboysac.com"; exit 1 }
        Write-Host "Phase 1 — generating private key and CSR..."
        & openssl req -new -newkey rsa:2048 -nodes `
            -keyout $key `
            -out    $csr `
            -subj   "/CN=Cowboys HvacPro Distribution/emailAddress=$Email/O=Cowboys Air Conditioning and Heating Inc./C=US"
        Write-Host ""
        Write-Host "Done."
        Write-Host "  private key: $key   (KEEP SECRET, do not commit, do not share)"
        Write-Host "  CSR to upload to Apple: $csr"
        Write-Host ""
        Write-Host "Next: tell Claude you have $csr ready. Claude will drive Chrome to"
        Write-Host "upload it at developer.apple.com -> Certificates -> Apple Distribution"
        Write-Host "and download the .cer. Save the .cer alongside this script as 'distribution.cer',"
        Write-Host "then run Phase 2."
    }

    2 {
        if (-not $P12Password) { Write-Error "Provide -P12Password 'something-strong'"; exit 1 }
        if (-not (Test-Path $key)) { Write-Error "Missing $key — run Phase 1 first."; exit 1 }
        if (-not (Test-Path $cer)) { Write-Error "Missing $cer — download the .cer from Apple and save it here first."; exit 1 }

        Write-Host "Phase 2 — combining key + .cer into .p12..."
        & openssl x509 -in $cer -inform DER -out "$here\distribution.pem" -outform PEM
        & openssl pkcs12 -export `
            -out      $p12 `
            -inkey    $key `
            -in       "$here\distribution.pem" `
            -name     "Apple Distribution: Cowboys Air Conditioning and Heating Inc." `
            -passout  "pass:$P12Password"

        Remove-Item "$here\distribution.pem" -Force -ErrorAction SilentlyContinue

        Write-Host ""
        Write-Host "Done."
        Write-Host "  .p12 file: $p12"
        Write-Host "  password:  (the one you passed to -P12Password — remember it)"
        Write-Host ""
        Write-Host "Base64-encode it for GitHub secrets:"
        Write-Host "  [Convert]::ToBase64String([IO.File]::ReadAllBytes('$p12')) | Set-Clipboard"
        Write-Host "  (that copies the base64 string straight to your clipboard)"
    }
}
