[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$GameDirectory = '',
    [string]$DllPath = '',
    [string]$IniPath = '',
    [string]$KeysPath = '',
    [string]$DxWrapperRuntimeDirectory = '',
    [string]$DxWrapperConfigPath = '',
    [string]$DgVoodooRuntimeDirectory = '',
    [string]$DgVoodooConfigPath = '',
    [switch]$ResetSettings,
    [switch]$SkipGameHashCheck
)

$ErrorActionPreference = 'Stop'
# Windows 7 ships Windows PowerShell 2.0. Keep this entry point compatible
# without requiring a framework/PowerShell upgrade before installing the patch.
$scriptDirectory = Split-Path -Parent $MyInvocation.MyCommand.Path
$repoRoot = Split-Path -Parent $scriptDirectory
if (-not $GameDirectory) {
    $localExecutable = Join-Path $scriptDirectory 'DD_CD.EXE'
    if (-not (Test-Path -LiteralPath $localExecutable -PathType Leaf)) {
        throw 'GameDirectory is required unless install.ps1 is beside DD_CD.EXE.'
    }
    $GameDirectory = $scriptDirectory
}
$game = (Resolve-Path -LiteralPath $GameDirectory).Path
$dungeon = Join-Path $game 'Dungeon.dll'
$executable = Join-Path $game 'DD_CD.EXE'
$mss32 = Join-Path $game 'MSS32.DLL'
$gogMusicWrapper = Join-Path $game 'WIN32.dll'
$gogMusicFirstTrack = Join-Path $game 'MUSIC\track02.ogg'
$localizedGogMss32Sha256 =
    'CC7E8D381B21049175FF25F2F628347718DF7C8070661DFB31EC4C71FC47AB85'
$musicEnabledGogMss32Sha256 =
    '43C879A24FF746674A959B85C0223C73F92CCBD4BB7E81D81100BEEC232FB410'
$gogMusicImportOffset = 0x24188
$gogMusicImportRedirectRequired = $false
$expectedDungeons = @(
    # English Steam and GOG releases.
    '95FE9CE0FFF387F00704548F152E4340815213FCB3833DBE1B5C42871E7D2E56',
    # French GOG release.
    'CA58E0AF445B1EB66B7B7653D71371D81E4B03DD5BDB2F82AE01C0A2E499C0FA',
    # German GOG release.
    '83F7E98973A497358EB8E51EA844A803F9AFE3E255A3C680E12058E0679D1D3B',
    # Italian GOG release.
    '1FBF70AB094C8E767FEF5EDE13FF1FF0D94D5E887645E5F9A401F84C1C228747'
)
$expectedExecutables = @(
    # Steam and English, French, and Italian GOG releases.
    '0C644A00E62652E046C5DAD2960F0F6C8C1998F4CA065780FBD7811D9908BF1F',
    # German GOG release.
    '4CD498274D32392EA11864616C44241BE3624748B3D16E88D6DF9330A8C9497F'
)
# Validate only the files consumed by this installer, before any writes.
# The game may be copied anywhere; Steam's layout/manifest is not required.
foreach ($required in @('Dungeon.dll', 'DD_CD.EXE',
                         'ASYLUM\keys.cfg', 'ASYLUM\config.dat')) {
    $requiredPath = Join-Path $game $required
    if (-not (Test-Path -LiteralPath $requiredPath -PathType Leaf)) {
        throw "Required game file was not found: $requiredPath"
    }
}

function Get-FileSha256 {
    param([Parameter(Mandatory = $true)][string]$Path)

    # Use the .NET stream directly so the installer's -WhatIf preference can't
    # suppress read-only hashing through the FileSystem provider.
    $stream = [System.IO.File]::OpenRead($Path)
    try {
        $hasher = [System.Security.Cryptography.SHA256]::Create()
        try {
            return ([System.BitConverter]::ToString(
                $hasher.ComputeHash($stream))).Replace('-', '')
        }
        finally {
            $hasher.Clear()
        }
    }
    finally {
        $stream.Close()
    }
}

# GOG ships the same Miles binary in every language, but only the English
# installer redirects its WINMM import to GOG's local WIN32.dll CD-audio/OGG
# wrapper. The French, German and Italian packages leave two bytes unpatched,
# so Miles sees zero Redbook tracks even though MUSIC\trackNN.ogg is present.
# Detect that exact known binary now; the actual two-byte edit is performed
# only after the rollback copy has been created below.
if (Test-Path -LiteralPath $mss32 -PathType Leaf) {
    $mss32Hash = Get-FileSha256 -Path $mss32
    if ($mss32Hash -eq $localizedGogMss32Sha256) {
        foreach ($requiredMusicFile in @($gogMusicWrapper, $gogMusicFirstTrack)) {
            if (-not (Test-Path -LiteralPath $requiredMusicFile -PathType Leaf)) {
                throw "Required GOG music file was not found: $requiredMusicFile"
            }
        }
        $gogMusicImportRedirectRequired = $true
    }
}

if (-not $SkipGameHashCheck) {
    foreach ($binary in @(
        @{ Name = 'Dungeon.dll'; Path = $dungeon; Expected = $expectedDungeons },
        @{ Name = 'DD_CD.EXE'; Path = $executable; Expected = $expectedExecutables }
    )) {
        $actual = Get-FileSha256 -Path $binary.Path
        if ($binary.Expected -notcontains $actual) {
            Write-Warning (
                "$($binary.Name) does not match the version tested by the " +
                "project. Expected SHA-256: $($binary.Expected -join ', '); actual: " +
                "$actual. Installation will continue, but the patch may be " +
                'partially or completely incompatible with these game files.')
        }
    }
}

if (-not $DgVoodooRuntimeDirectory) {
    $payloadRuntime = Join-Path $scriptDirectory 'payload\dgVoodoo'
    $repositoryRuntime = Join-Path $repoRoot 'third_party\dgVoodoo2-2.86.2\x86'
    $DgVoodooRuntimeDirectory = if (
        (Test-Path -LiteralPath (Join-Path $payloadRuntime 'D3D9.dll') -PathType Leaf) -and
        (Test-Path -LiteralPath (Join-Path $payloadRuntime 'D3DImm.dll') -PathType Leaf)
    ) {
        $payloadRuntime
    } else {
        $repositoryRuntime
    }
}
$dgRuntime = (Resolve-Path -LiteralPath $DgVoodooRuntimeDirectory).Path
$dgVoodooPayload = @(
    @{
        Name = 'D3DImm.dll'
        Sha256 = '8B2850D0AF5F07CF2928AC9666192C3ADCB0290F10ED8F942F1594F3A4F51C73'
    },
    @{
        Name = 'D3D9.dll'
        Sha256 = 'D8D2E15BF5D0E01C89317A733492997DE8F7F562A972FE564FD17D194EE5D1F3'
    }
)
foreach ($wrapper in $dgVoodooPayload) {
    $path = Join-Path $dgRuntime $wrapper.Name
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Bundled dgVoodoo runtime file is missing: $path"
    }
    $actualHash = Get-FileSha256 -Path $path
    if ($actualHash -ne $wrapper.Sha256) {
        throw "Bundled dgVoodoo runtime file failed verification: $($wrapper.Name)"
    }
}
if (-not $DxWrapperRuntimeDirectory) {
    $payloadRuntime = Join-Path $scriptDirectory 'payload\dxwrapper'
    $repositoryRuntime = Join-Path $repoRoot `
        'third_party\deathtrap-dxwrapper-release225\x86'
    $DxWrapperRuntimeDirectory = if (
        (Test-Path -LiteralPath (Join-Path $payloadRuntime 'DDraw.dll') -PathType Leaf) -and
        (Test-Path -LiteralPath (Join-Path $payloadRuntime 'dxwrapper.dll') -PathType Leaf)
    ) {
        $payloadRuntime
    } else {
        $repositoryRuntime
    }
}
$dxRuntime = (Resolve-Path -LiteralPath $DxWrapperRuntimeDirectory).Path
$dxWrapperPayload = @(
    @{
        Name = 'DDraw.dll'
        Sha256 = '8BAE794EB7506711F57B690CFB8660A5F008B0185E764F8CB56D5972E01A9F33'
    },
    @{
        Name = 'dxwrapper.dll'
        Sha256 = '2D9FABE6BE522E653B0E02CBF27854AF2701FF545E812E86263641F7274C0CC1'
    }
)
foreach ($wrapper in $dxWrapperPayload) {
    $path = Join-Path $dxRuntime $wrapper.Name
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Bundled Deathtrap dxwrapper runtime file is missing: $path"
    }
    $actualHash = Get-FileSha256 -Path $path
    if ($actualHash -ne $wrapper.Sha256) {
        throw "Bundled Deathtrap dxwrapper file failed verification: $($wrapper.Name)"
    }
}
if (-not $DxWrapperConfigPath) {
    $payloadConfig = Join-Path $scriptDirectory 'payload\dxwrapper.ini'
    $DxWrapperConfigPath = if (Test-Path -LiteralPath $payloadConfig -PathType Leaf) {
        $payloadConfig
    } else {
        Join-Path $repoRoot 'config\dxwrapper-dgvoodoo.ini'
    }
}
$dxConfigSource = (Resolve-Path -LiteralPath $DxWrapperConfigPath).Path
$dxConfigText = [System.IO.File]::ReadAllText($dxConfigSource)
foreach ($requiredSetting in @(
    '^Dd7to9\s*=\s*1\s*$',
    '^DdrawUseExternalD3D9\s*=\s*1\s*$',
    '^DdrawInternalResolutionScale\s*=\s*[234]\s*$',
    '^DdrawWidescreenAspectX1000\s*=\s*1\s*$'
)) {
    if (-not [regex]::IsMatch($dxConfigText, '(?m)' + $requiredSetting)) {
        throw "Bundled dxwrapper configuration is missing: $requiredSetting"
    }
}
if (-not $DgVoodooConfigPath) {
    $payloadConfig = Join-Path $scriptDirectory 'payload\dgVoodoo.conf'
    $DgVoodooConfigPath = if (Test-Path -LiteralPath $payloadConfig -PathType Leaf) {
        $payloadConfig
    } else {
        Join-Path $repoRoot 'config\dgVoodoo-recommended.conf'
    }
}
$dgConfigSource = (Resolve-Path -LiteralPath $DgVoodooConfigPath).Path
$dgConfigText = [System.IO.File]::ReadAllText($dgConfigSource)
if (-not [regex]::IsMatch($dgConfigText,
        '(?m)^OutputAPI\s*=\s*d3d11_fl11_0\s*$')) {
    throw 'Bundled dgVoodoo configuration must use OutputAPI = d3d11_fl11_0.'
}
if ($dgConfigText -notmatch `
        '(?ms)^\[DirectX\]\s*$.*?^Antialiasing\s*=\s*8x\s*$') {
    throw 'Bundled dgVoodoo DirectX configuration must use Antialiasing = 8x.'
}

if (-not $DllPath) {
    $payloadDll = Join-Path $scriptDirectory 'payload\DINPUT.dll'
    $flatDll = Join-Path $scriptDirectory 'DINPUT.dll'
    $DllPath = if (Test-Path -LiteralPath $payloadDll -PathType Leaf) {
        $payloadDll
    } elseif (Test-Path -LiteralPath $flatDll -PathType Leaf) {
        $flatDll
    } else {
        Join-Path $repoRoot 'dist\DINPUT.dll'
    }
}
$dll = (Resolve-Path -LiteralPath $DllPath).Path
if (-not $IniPath) {
    $payloadIni = Join-Path $scriptDirectory 'payload\deathtrap_native.ini'
    $flatIni = Join-Path $scriptDirectory 'deathtrap_native.ini'
    $IniPath = if (Test-Path -LiteralPath $payloadIni -PathType Leaf) {
        $payloadIni
    } elseif (Test-Path -LiteralPath $flatIni -PathType Leaf) {
        $flatIni
    } else {
        Join-Path $repoRoot 'config\deathtrap_native.ini'
    }
}
$ini = (Resolve-Path -LiteralPath $IniPath).Path
if (-not $KeysPath) {
    $payloadKeys = Join-Path $scriptDirectory 'payload\keys.cfg'
    $flatKeys = Join-Path $scriptDirectory 'keys.cfg'
    $KeysPath = if (Test-Path -LiteralPath $payloadKeys -PathType Leaf) {
        $payloadKeys
    } elseif (Test-Path -LiteralPath $flatKeys -PathType Leaf) {
        $flatKeys
    } else {
        Join-Path $repoRoot 'config\keys.cfg'
    }
}
$keysSource = (Resolve-Path -LiteralPath $KeysPath).Path
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupId = [guid]::NewGuid().ToString('N')
$backup = Join-Path $game "back\deathtrap-native50-overlay-$stamp-$backupId"
$keys = Join-Path $game 'ASYLUM\keys.cfg'
$retailConfig = Join-Path $game 'ASYLUM\config.dat'

function Set-RetailConfigValue {
    param(
        [Parameter(Mandatory = $true)][string]$Text,
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string]$Value
    )

    $newline = if ($Text.Contains("`r`n")) { "`r`n" } else { "`n" }
    $namePattern = [regex]::Escape($Name)
    # The retail DDCONFIG utility can append its first Direct3D field without
    # a newline (for example, "RESOLUTION 5RENDERING_PLATFORM 0").  Split that
    # malformed boundary before normalizing the setting.
    $Text = [regex]::Replace(
        $Text, "(?m)(?<=\S)(?=$namePattern\s+)", $newline)
    $hadTerminalNewline = $Text.EndsWith("`n")
    $lines = New-Object 'System.Collections.Generic.List[string]'
    foreach ($existingLine in [regex]::Split($Text, "\r?\n")) {
        $lines.Add($existingLine)
    }
    if ($hadTerminalNewline -and $lines.Count -gt 0 -and
            $lines[$lines.Count - 1] -eq '') {
        $lines.RemoveAt($lines.Count - 1)
    }

    $pattern = "^\s*$namePattern(?:\s+.*)?\s*$"
    $rewritten = New-Object 'System.Collections.Generic.List[string]'
    $inserted = $false
    foreach ($existingLine in $lines) {
        if ([regex]::IsMatch($existingLine, $pattern)) {
            if (-not $inserted) {
                $rewritten.Add("$Name $Value")
                $inserted = $true
            }
            continue
        }
        $rewritten.Add($existingLine)
    }
    if (-not $inserted) {
        $rewritten.Add("$Name $Value")
    }

    # .NET 2.0 has the string[] overload, not the newer IEnumerable overload.
    $result = [string]::Join($newline, [string[]]$rewritten.ToArray())
    if ($hadTerminalNewline -or $Text.Length -eq 0) {
        $result += $newline
    }
    return $result
}

function Get-NativePrimaryDisplayResolution {
    # EnumDisplaySettings reports the physical current mode. Unlike
    # SystemParameters/WinForms dimensions, it is not virtualized by the
    # desktop's 125/150/200 percent DPI scale.
    if (-not ('DeathtrapInstaller.DisplayMode' -as [type])) {
        Add-Type @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;

namespace DeathtrapInstaller {
    public static class DisplayMode {
        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Ansi)]
        private struct PointL {
            public int X;
            public int Y;
        }

        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Ansi)]
        private struct DevMode {
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)]
            public string DeviceName;
            public short SpecVersion;
            public short DriverVersion;
            public short Size;
            public short DriverExtra;
            public int Fields;
            public PointL Position;
            public int DisplayOrientation;
            public int DisplayFixedOutput;
            public short Color;
            public short Duplex;
            public short YResolution;
            public short TTOption;
            public short Collate;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)]
            public string FormName;
            public short LogPixels;
            public int BitsPerPel;
            public int PelsWidth;
            public int PelsHeight;
            public int DisplayFlags;
            public int DisplayFrequency;
            public int ICMMethod;
            public int ICMIntent;
            public int MediaType;
            public int DitherType;
            public int Reserved1;
            public int Reserved2;
            public int PanningWidth;
            public int PanningHeight;
        }

        [DllImport("user32.dll", CharSet = CharSet.Ansi)]
        private static extern bool EnumDisplaySettings(
            string deviceName, int modeNumber, ref DevMode mode);

        public static int[] CurrentPrimary() {
            DevMode mode = new DevMode();
            mode.Size = (short)Marshal.SizeOf(mode);
            if (!EnumDisplaySettings(null, -1, ref mode) ||
                    mode.PelsWidth < 640 || mode.PelsHeight < 480) {
                throw new Win32Exception(
                    "Unable to read the primary monitor's current mode.");
            }
            return new int[] { mode.PelsWidth, mode.PelsHeight };
        }
    }
}
'@
    }

    $resolution = [DeathtrapInstaller.DisplayMode]::CurrentPrimary()
    return @{
        Width = [int]$resolution[0]
        Height = [int]$resolution[1]
    }
}

function Test-WrapperPreference($Id, $Value) {
    # Never carry forward loader, plugin or compatibility switches.
    switch ($Id) {
        '[Dd7to9]DdrawInternalResolutionScale' { return $Value -match '^[234]$' }
        '[d3d9]ForceVsyncMode' { return $Value -match '^[0-9]{1,9}$' }
        '[d3d9]LimitPerFrameFPS' { return $Value -match '^[0-9]{1,9}$' }
        '[d3d9]EnableVSync' { return $Value -match '^[01]$' }
        '[d3d9]ShowFPSCounter' { return $Value -match '^[01]$' }
        '[General]DisableLogging' { return $Value -match '^[01]$' }
    }
    return $false
}

function Merge-InstallerIni($Source, $Destination, $Native) {
    $values = @{}
    $section = ''
    if (-not $ResetSettings -and [System.IO.File]::Exists($Destination)) {
        foreach ($line in [System.IO.File]::ReadAllLines($Destination)) {
            $clean = ($line -replace '[#;].*$', '').Trim()
            if ($clean.StartsWith('[')) {
                $section = if ($clean.EndsWith(']')) { $clean } else { '' }
            } elseif ($section -and $clean -match '^([^=]+)=(.+)$') {
                $id = $section + $Matches[1].Trim()
                $value = $Matches[2].Trim()
                if ($value -and -not $values.ContainsKey($id) -and
                        ($Native -or (Test-WrapperPreference $id $value))) {
                    $values[$id] = $value
                }
            }
        }
    }
    if ($Native -and (-not $values.ContainsKey('[Display]WindowWidth') -or
                      -not $values.ContainsKey('[Display]WindowHeight'))) {
        $size = Get-NativePrimaryDisplayResolution
        foreach ($axis in @('Width', 'Height')) {
            $id = '[Display]Window' + $axis
            if (-not $values.ContainsKey($id)) { $values[$id] = $size[$axis] }
        }
    }
    # Keep release comments and new keys. Match by section as well as key.
    $section = ''
    $found = @{}
    $lines = [System.IO.File]::ReadAllLines($Source)
    for ($i = 0; $i -lt $lines.Length; $i++) {
        $line = $lines[$i]
        if ($line.Trim().StartsWith('[')) {
            $section = $line.Trim()
        } elseif ($line -match '^(\s*([^#;=]+?)\s*=\s*)') {
            $id = $section + $Matches[2].Trim()
            if ($values.ContainsKey($id)) {
                $found[$id] = $true
                $lines[$i] = $Matches[1] + $values[$id]
            }
        }
    }
    if ($Native -and (-not $found.ContainsKey('[Display]WindowWidth') -or
                      -not $found.ContainsKey('[Display]WindowHeight'))) {
        throw "Missing display dimensions in $Source"
    }
    return ($lines -join "`r`n") + "`r`n"
}

if ($PSCmdlet.ShouldProcess($game, 'Install Deathtrap Native 50 overlay')) {
    $iniDestination = Join-Path $game 'deathtrap_native.ini'
    $dxDestination = Join-Path $game 'dxwrapper.ini'
    $nativeText = Merge-InstallerIni $ini $iniDestination $true
    $wrapperText = Merge-InstallerIni $dxConfigSource $dxDestination $false
    $utf8NoBom = New-Object System.Text.UTF8Encoding -ArgumentList $false
    New-Item -ItemType Directory -Force -Path $backup | Out-Null
    $backupFiles = @(
        'DINPUT.dll',
        'native50-e3-model.n50p',
        'deathtrap_native.ini',
        'DDraw.dll',
        'dxwrapper.dll',
        'dxwrapper.ini',
        'D3D9.dll',
        'D3DImm.dll',
        'dgVoodoo.conf',
        'ASYLUM\keys.cfg',
        'ASYLUM\config.dat'
    )
    if ($gogMusicImportRedirectRequired) {
        $backupFiles += 'MSS32.DLL'
    }
    foreach ($existing in $backupFiles) {
        $path = Join-Path $game $existing
        if (Test-Path -LiteralPath $path) {
            $backupName = $existing -replace '[\\/]', '_'
            Copy-Item -LiteralPath $path -Destination (Join-Path $backup $backupName) -Force
        }
    }
    if ($gogMusicImportRedirectRequired) {
        $mss32Bytes = [System.IO.File]::ReadAllBytes($mss32)
        $expectedImport = [System.Text.Encoding]::ASCII.GetBytes('WINMM.dll')
        $replacementImport = [System.Text.Encoding]::ASCII.GetBytes('WIN32.dll')
        if ($mss32Bytes.Length -lt
                ($gogMusicImportOffset + $expectedImport.Length)) {
            throw 'Known localized GOG MSS32.DLL is unexpectedly truncated.'
        }
        for ($index = 0; $index -lt $expectedImport.Length; $index++) {
            if ($mss32Bytes[$gogMusicImportOffset + $index] -ne
                    $expectedImport[$index]) {
                throw 'Known localized GOG MSS32.DLL has an unexpected import table.'
            }
            $mss32Bytes[$gogMusicImportOffset + $index] =
                $replacementImport[$index]
        }
        [System.IO.File]::WriteAllBytes($mss32, $mss32Bytes)
        if ((Get-FileSha256 -Path $mss32) -ne $musicEnabledGogMss32Sha256) {
            throw 'GOG music import redirect failed verification.'
        }
    }
    $logsDirectory = Join-Path $game 'logs'
    New-Item -ItemType Directory -Force -Path $logsDirectory | Out-Null
    foreach ($legacyLog in @('deathtrap_native_render.log', 'deathtrap_native_present.log')) {
        $legacyPath = Join-Path $game $legacyLog
        if (Test-Path -LiteralPath $legacyPath) {
            $legacyBase = [System.IO.Path]::GetFileNameWithoutExtension($legacyLog)
            $legacyDestination = Join-Path $logsDirectory "$legacyBase-legacy-$stamp.log"
            Move-Item -LiteralPath $legacyPath -Destination $legacyDestination
        }
    }
    $dllDestination = Join-Path $game 'DINPUT.dll'
    $modelDelta = Join-Path (Split-Path -Parent $dll) 'native50-e3-model.n50p'
    if (-not (Test-Path -LiteralPath $modelDelta -PathType Leaf)) {
        $modelDelta = Join-Path $repoRoot 'assets\models\e3-model.n50p'
    }
    if (Test-Path -LiteralPath $modelDelta -PathType Leaf) {
        Copy-Item -LiteralPath $modelDelta -Destination (Join-Path $game 'native50-e3-model.n50p') -Force
    }
    if (-not $dll.Equals($dllDestination,
            [System.StringComparison]::OrdinalIgnoreCase)) {
        Copy-Item -LiteralPath $dll -Destination $dllDestination -Force
    }
    [System.IO.File]::WriteAllText($iniDestination, $nativeText, $utf8NoBom)
    foreach ($wrapper in $dgVoodooPayload) {
        Copy-Item -LiteralPath (Join-Path $dgRuntime $wrapper.Name) `
            -Destination (Join-Path $game $wrapper.Name) -Force
    }
    foreach ($wrapper in $dxWrapperPayload) {
        Copy-Item -LiteralPath (Join-Path $dxRuntime $wrapper.Name) `
            -Destination (Join-Path $game $wrapper.Name) -Force
    }
    [System.IO.File]::WriteAllText($dxDestination, $wrapperText, $utf8NoBom)
    Copy-Item -LiteralPath $dgConfigSource `
        -Destination (Join-Path $game 'dgVoodoo.conf') -Force
    if (-not (Test-Path -LiteralPath $keys)) {
        throw "Retail control file was not found: $keys"
    }
    if (-not (Test-Path -LiteralPath $retailConfig)) {
        throw "Retail rendering configuration was not found: $retailConfig"
    }
    # The DLL's modern input routing and the action table are one tested unit.
    # Back up the user's previous file above, then install the exact profile
    # shipped with this build instead of trying to merge arbitrary remaps.
    $keyText = [System.IO.File]::ReadAllText($keysSource)
    $keyText = [regex]::Replace($keyText, "\r?\n", "`r`n")
    if (-not $keyText.EndsWith("`r`n")) {
        $keyText += "`r`n"
    }
    if ($keyText.Contains("`r`r`n")) {
        throw 'Bundled keys.cfg normalized to invalid CR-CR-LF line endings.'
    }
    [System.IO.File]::WriteAllText(
        $keys, $keyText, [System.Text.Encoding]::ASCII)

    $configText = [System.IO.File]::ReadAllText($retailConfig)
    foreach ($setting in @(
        @('RENDERING_PLATFORM', '13'),
        @('D3D_ALLOW_MIPMAP', '1'),
        @('D3D_ALLOW_PALETTISED', '0'),
        @('D3D_TYPE1_SHADOWS', '1')
    )) {
        $configText = Set-RetailConfigValue -Text $configText `
            -Name $setting[0] -Value $setting[1]
    }
    if ($configText.Contains("`r`r`n")) {
        throw 'Refusing to write ASYLUM/config.dat with invalid CR-CR-LF line endings.'
    }
    [System.IO.File]::WriteAllText(
        $retailConfig, $configText, [System.Text.Encoding]::ASCII)
    Write-Host "Installed overlay into: $game"
    Write-Host 'Installed the tested native-canvas Dd7to9 layer and configuration.'
    Write-Host 'Installed dgVoodoo 2.86.2 x86 D3D9 as the final D3D11 backend.'
    Write-Host 'Installed the modern keyboard, mouse and XInput control profile.'
    if ($gogMusicImportRedirectRequired) {
        Write-Host 'Enabled the installed GOG OGG soundtrack for this localization.'
    }
    if ($ResetSettings) {
        Write-Host 'Installed default INI settings.'
    } else {
        Write-Host 'Kept existing game and graphics preferences and added new defaults.'
    }
    Write-Host 'Applied the required Direct3D rendering profile.'
    Write-Host "Rollback copy: $backup"
}
