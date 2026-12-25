<#
.SYNOPSIS
    Walk one USB-connected RAK4631 Meshtastic node through the standard ChiMesh provisioning steps.

.DESCRIPTION
    Uses the `meshtastic` Python CLI to set region, role, channel-zero name,
    and owner name on whichever Meshtastic device is on the first serial port
    the CLI finds. Idempotent -- re-running on an already-provisioned node is
    safe and just confirms the existing values.

    The channel key (PSK) comes from the MindAttic Vault token
    MindAttic:Vault:Tokens:chimeshPsk (%APPDATA%\MindAttic\Tokens\tokens.json),
    a base64 string of 32 random bytes. channel_psk.py reads it and writes it
    through Meshtastic's Python API, so it is never on a command line and never
    printed, then reads it back and compares. With no key in the Vault the
    script stops before it touches the node; only -Insecure goes on without one.

    Exit codes: 0 provisioned; 1 setup or argument problem; 2 no node; 3 config
    write failed; 4 config not confirmed; 5 read-back failed; 6 no usable key in
    the Vault; 7 channel key not written or not confirmed.

    Prereq:  pip install --upgrade meshtastic

.PARAMETER NodeName
    Short owner / display name for the node, e.g. chimesh-001. Required.

.PARAMETER Region
    LoRa region code. Default: US. Other accepted values: EU_868, AU_915 (written
    as Meshtastic's ANZ), and the per-country 923/919 MHz codes SG_923, MY_919,
    TH, JP, KR, TW, PH_915. AS_923 is rejected: Meshtastic has no single
    AS_923 region, so pick the code for the country the node will run in.

.PARAMETER Role
    Device role. Default: ROUTER_CLIENT. Other accepted values: CLIENT, ROUTER,
    CLIENT_MUTE. For fixed proof-of-mesh nodes use ROUTER_CLIENT.

.PARAMETER Channel
    Channel-zero name, at most 11 characters (Meshtastic's channel-name limit).
    Default: ChiMeshTest. The name is not a secret; the key is what makes the
    channel private.

.PARAMETER Port
    Optional explicit serial port (e.g. COM5). If omitted the CLI auto-detects.

.PARAMETER Insecure
    Throwaway tests only: do not read the Vault or set a channel key. The node
    keeps the key it has, which on a freshly flashed node is Meshtastic's public
    default that anyone in range can read.

.EXAMPLE
    .\provision-node.ps1 -NodeName chimesh-001

.EXAMPLE
    .\provision-node.ps1 -NodeName chimesh-002 -Role ROUTER -Port COM7
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$NodeName,

    [ValidateSet('US', 'EU_868', 'AU_915', 'AS_923', 'SG_923', 'MY_919', 'TH', 'JP', 'KR', 'TW', 'PH_915')]
    [string]$Region = 'US',

    [ValidateSet('ROUTER_CLIENT', 'CLIENT', 'ROUTER', 'CLIENT_MUTE')]
    [string]$Role = 'ROUTER_CLIENT',

    [string]$Channel = 'ChiMeshTest',

    [string]$Port,

    [switch]$Insecure
)

# 'Continue', not 'Stop': under Windows PowerShell 5.1, 'Stop' turns any
# stderr line from the meshtastic CLI (captured with 2>&1) into a terminating
# NativeCommandError, which would skip the exit-code checks and the reboot
# retry loop below. Every native call checks $LASTEXITCODE explicitly.
$ErrorActionPreference = 'Continue'

function Write-Info($msg) { Write-Host ('-> ' + $msg) -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host ('OK  ' + $msg) -ForegroundColor Green }
function Write-Warn2($msg){ Write-Host ('!!  ' + $msg) -ForegroundColor Yellow }
function Write-Err2($msg) { Write-Host ('XX  ' + $msg) -ForegroundColor Red }

# `meshtastic --info` prints the channel key twice (as "psk" and inside the
# channel URL) and the node's private key. Hide all three before showing it.
function Hide-NodeSecrets([string]$text) {
    $text = $text -replace '("(?:psk|privateKey)"\s*:\s*")[^"]*', '$1(hidden)'
    return $text -replace '(https?://(?:www\.)?meshtastic\.org/e/)\S*', '$1(hidden)'
}

# AS_923 stays in the ValidateSet only so it gets this explanation instead of a
# bare "not in set" error: Meshtastic has no AS_923 region code, the 920-923 MHz
# band is split into per-country codes. Refuse rather than guess a country.
if ($Region -eq 'AS_923') {
    Write-Err2 "Meshtastic has no AS_923 region. Pick the country code instead: SG_923 (Singapore), MY_919 (Malaysia), TH (Thailand), JP (Japan), KR (Korea), TW (Taiwan), PH_915 (Philippines)."
    exit 1
}

# Meshtastic stores the channel name in a 12-byte field (11 characters plus the
# terminator); a longer name is truncated on the node, so it would never match
# the name the other nodes were given. Refuse it up front.
if ([System.Text.Encoding]::UTF8.GetByteCount($Channel) -gt 11) {
    Write-Err2 ("channel name '{0}' is longer than Meshtastic's 11-character limit." -f $Channel)
    exit 1
}

# 1. Ensure the CLI is available.
$cli = Get-Command meshtastic -ErrorAction SilentlyContinue
if (-not $cli) {
    Write-Err2 "'meshtastic' CLI not on PATH. Install with:  pip install --upgrade meshtastic"
    exit 1
}
Write-Info ('using ' + $cli.Source)

# Meshtastic has no AU_915 region code: Australia/NZ 915-928 MHz is 'ANZ'.
# Writing 'AU_915' makes the CLI reject the value and the read-back fail.
$regionCode = if ($Region -eq 'AU_915') { 'ANZ' } else { $Region }

# 2. Build the port-selector argument once and reuse it.
$portArgs = @()
if ($Port) { $portArgs = @('--port', $Port) }

# Find the Python that has the meshtastic package (the one the CLI belongs to,
# then whatever is on PATH) and check the Vault key, before touching the node.
$pskHelper = Join-Path $PSScriptRoot 'channel_psk.py'
$python = $null
if ($Insecure) {
    Write-Warn2 '-Insecure: NO channel key will be set. A freshly flashed node keeps Meshtastic''s PUBLIC default key; anyone in range can read and send on this channel.'
} else {
    $scriptsDir = Split-Path -Parent $cli.Source
    $candidates = @((Join-Path $scriptsDir 'python.exe'), (Join-Path (Split-Path -Parent $scriptsDir) 'python.exe'))
    $candidates += @(Get-Command python -All -CommandType Application -ErrorAction SilentlyContinue | ForEach-Object { $_.Source })
    foreach ($candidate in $candidates) {
        if (-not (Test-Path -LiteralPath $candidate)) { continue }
        $pskMessage = & $candidate $pskHelper check
        $pskExit = $LASTEXITCODE
        # Only the helper's own codes count: 13 means this Python lacks the
        # package, anything else unknown is not a working Python.
        if ($pskExit -eq 0) { $python = $candidate; break }
        if ($pskExit -eq 10 -or $pskExit -eq 11) {
            Write-Err2 "$pskMessage"
            Write-Err2 'nothing was written to the node. (-Insecure provisions a throwaway test node without a private key.)'
            exit 6
        }
    }
    if (-not $python) {
        Write-Err2 'found no Python with the meshtastic package, which is needed to set the channel key. Install with:  pip install --upgrade meshtastic'
        exit 1
    }
    Write-Ok "$pskMessage"
}

# 3. Confirm a node is actually connected before we try to write anything.
Write-Info 'checking for a connected Meshtastic node ...'
$info = & meshtastic @portArgs --info 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Err2 'no Meshtastic node detected on USB. Plug in the RAK19003 USB-C and retry.'
    Write-Host (Hide-NodeSecrets ($info -join "`n"))
    exit 2
}
Write-Ok 'node responding'

# The key goes first: if it fails, nothing else has been written, and a new node
# has no region yet, so it has never transmitted on the public default key.
if (-not $Insecure) {
    $pskMessage = & $python $pskHelper write @portArgs
    if ($LASTEXITCODE -ne 0) {
        Write-Err2 "$pskMessage"
        Write-Err2 'channel key not written; the rest of the config was not sent. Do not deploy this node.'
        exit 7
    }
    Write-Ok "$pskMessage"
}

# 4. Push config in one pass -- the CLI batches --set / --ch-set arguments.
Write-Info ("setting region={0}, role={1}, owner={2}, channel0={3}" -f $regionCode, $Role, $NodeName, $Channel)
$setArgs = @(
    '--set', 'lora.region', $regionCode,
    '--set', 'device.role', $Role,
    '--ch-set', 'name', $Channel, '--ch-index', '0',
    '--set-owner', $NodeName
) + $portArgs

& meshtastic @setArgs
if ($LASTEXITCODE -ne 0) {
    Write-Err2 'config write failed. The node may need a power-cycle; re-run after it reboots.'
    exit 3
}

# The CLI reboots the node after writes. Poll `--info` rather than guess at
# a fixed sleep: nRF52840 reboots in ~2 s typically, but USB-CDC re-enumeration
# can take up to ~8 s on some Windows hosts. Retry up to 5x2s before giving up.
Write-Info 'waiting for node to come back from reboot ...'
$confirm = $null
for ($i = 0; $i -lt 5; $i++) {
    Start-Sleep -Seconds 2
    $confirm = & meshtastic @portArgs --info 2>&1
    if ($LASTEXITCODE -eq 0) { break }
}
if ($LASTEXITCODE -ne 0) {
    # Not confirmed is not done [HOUSE-LAW-8]: the config was written but
    # nothing proved it took, so fail rather than report success.
    Write-Warn2 'read-back failed after 10s (node may still be rebooting). Try `meshtastic --info` again in 10s and verify the config.'
    exit 5
}

# 5. Read back and confirm. Word-boundary anchor on Region and Role so short
# tokens like 'US' don't false-match against substrings ('USB', 'USE', etc.)
# in the verbose `--info` output. Channel name is user-chosen and can contain
# arbitrary punctuation, so it stays a plain escaped substring match.
$confirmText = $confirm -join "`n"
$regionOk  = $confirmText -match ('\b' + [regex]::Escape($regionCode) + '\b')
$roleOk    = $confirmText -match ('\b' + [regex]::Escape($Role)   + '\b')
$channelOk = $confirmText -match [regex]::Escape($Channel)

Write-Info 'reading back config ...'

# Compare the key last, after the reboot, so this is what the node really kept.
# Exit 14 is "could not read": the port can still be settling, so try again.
if (-not $Insecure) {
    for ($i = 0; $i -lt 3; $i++) {
        $pskMessage = & $python $pskHelper verify @portArgs
        $pskExit = $LASTEXITCODE
        if ($pskExit -ne 14) { break }
        Start-Sleep -Seconds 2
    }
    if ($pskExit -ne 0) {
        Write-Err2 "$pskMessage"
        Write-Err2 'channel key not confirmed; the node may be on the public default key. Do not deploy it; re-run this script.'
        exit 7
    }
    Write-Ok "$pskMessage"
}

if ($regionOk -and $roleOk -and $channelOk) {
    Write-Ok ("provisioned: $NodeName  ($regionCode / $Role / channel `"$Channel`")")
    if ($Insecure) { Write-Warn2 'channel key NOT set (-Insecure): treat this channel as public.' }
    Write-Info 'next: repeat for each remaining node, then move on to section 06 (Deploy) in README.md'
    exit 0
} else {
    Write-Warn2 'partial success -- re-read with `meshtastic --info` and verify manually:'
    if (-not $regionOk)  { Write-Warn2 "  region not confirmed (wanted $regionCode)" }
    if (-not $roleOk)    { Write-Warn2 "  role not confirmed (wanted $Role)" }
    if (-not $channelOk) { Write-Warn2 "  channel name not confirmed (wanted $Channel)" }
    exit 4
}
