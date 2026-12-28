[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$SourceZip,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Za-z0-9.-]{3,50}$')]
    [string]$IdentityName,

    [Parameter(Mandatory = $true)]
    [string]$Publisher,

    [Parameter(Mandatory = $true)]
    [string]$PublisherDisplayName,

    [Parameter(Mandatory = $true)]
    [string]$PackageVersion,

    [Parameter(Mandatory = $true)]
    [string]$OutputPath
)

$ErrorActionPreference = 'Stop'

$sourcePath = (Resolve-Path -LiteralPath $SourceZip).Path
$versionText = ($PackageVersion -split '[-+]', 2)[0]
$versionParts = @($versionText.Split('.'))
if ($versionParts.Count -gt 4 -or $versionParts.Count -lt 2) {
    throw "Package version must contain 2 to 4 numeric components: $PackageVersion"
}
while ($versionParts.Count -lt 4) {
    $versionParts += '0'
}
foreach ($part in $versionParts) {
    $number = 0
    if (-not [int]::TryParse($part, [ref]$number) -or $number -lt 0 -or $number -gt 65535) {
        throw "Invalid MSIX version component in: $PackageVersion"
    }
}
$manifestVersion = $versionParts -join '.'

$sdkBin = Join-Path ${env:ProgramFiles(x86)} 'Windows Kits\10\bin'
$makeAppx = Get-ChildItem -LiteralPath $sdkBin -Filter MakeAppx.exe -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -match '\\x64\\MakeAppx\.exe$' } |
    Sort-Object FullName -Descending |
    Select-Object -First 1
if (-not $makeAppx) {
    throw "MakeAppx.exe was not found under '$sdkBin'. Install the Windows 10/11 SDK."
}

$workDirectory = Join-Path $env:TEMP ("echo-msix-" + [guid]::NewGuid().ToString('N'))
$packageDirectory = Join-Path $workDirectory 'package'
$assetsDirectory = Join-Path $packageDirectory 'Assets'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$iconPath = Join-Path $repoRoot 'apps\android\src\main\ic_launcher-playstore.png'

try {
    New-Item -ItemType Directory -Force -Path $assetsDirectory | Out-Null
    Expand-Archive -LiteralPath $sourcePath -DestinationPath $packageDirectory -Force
    New-Item -ItemType Directory -Force -Path $assetsDirectory | Out-Null

    Add-Type -AssemblyName System.Drawing
    $sourceIcon = [System.Drawing.Image]::FromFile($iconPath)
    try {
        foreach ($size in @(44, 50, 150)) {
            $bitmap = New-Object System.Drawing.Bitmap($size, $size)
            try {
                $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
                try {
                    $graphics.Clear([System.Drawing.Color]::Transparent)
                    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
                    $graphics.DrawImage($sourceIcon, 0, 0, $size, $size)
                    $assetName = switch ($size) {
                        44 { 'Square44x44Logo.png' }
                        50 { 'StoreLogo.png' }
                        150 { 'Square150x150Logo.png' }
                    }
                    $bitmap.Save((Join-Path $assetsDirectory $assetName), [System.Drawing.Imaging.ImageFormat]::Png)
                } finally {
                    $graphics.Dispose()
                }
            } finally {
                $bitmap.Dispose()
            }
        }
    } finally {
        $sourceIcon.Dispose()
    }

    $escapedName = [System.Security.SecurityElement]::Escape($IdentityName)
    $escapedPublisher = [System.Security.SecurityElement]::Escape($Publisher)
    $escapedPublisherDisplayName = [System.Security.SecurityElement]::Escape($PublisherDisplayName)
    $manifest = @"
<?xml version="1.0" encoding="utf-8"?>
<Package xmlns="http://schemas.microsoft.com/appx/manifest/foundation/windows10"
         xmlns:uap="http://schemas.microsoft.com/appx/manifest/uap/windows10"
xmlns:uap10="http://schemas.microsoft.com/appx/manifest/uap/windows10/10"
         xmlns:rescap="http://schemas.microsoft.com/appx/manifest/foundation/windows10/restrictedcapabilities"
IgnorableNamespaces="uap uap10 rescap">
  <Identity Name="$escapedName" Publisher="$escapedPublisher" Version="$manifestVersion" ProcessorArchitecture="x64" />
  <Properties>
    <DisplayName>Echo Music Reborn</DisplayName>
    <PublisherDisplayName>$escapedPublisherDisplayName</PublisherDisplayName>
    <Logo>Assets\StoreLogo.png</Logo>
  </Properties>
  <Dependencies>
    <TargetDeviceFamily Name="Windows.Desktop" MinVersion="10.0.19041.0" MaxVersionTested="10.0.26100.0" />
  </Dependencies>
  <Resources>
    <Resource Language="en-us" />
  </Resources>
  <Applications>
    <Application Id="Echo"
                 Executable="echo.exe"
                 uap10:RuntimeBehavior="packagedClassicApp"
                 uap10:TrustLevel="mediumIL">
      <uap:VisualElements DisplayName="Echo Music Reborn"
                          Description="Discover, organize, and enjoy music."
                          BackgroundColor="transparent"
                          Square150x150Logo="Assets\Square150x150Logo.png"
                          Square44x44Logo="Assets\Square44x44Logo.png" />
    </Application>
  </Applications>
  <Capabilities>
    <rescap:Capability Name="runFullTrust" />
  </Capabilities>
</Package>
"@
    [System.IO.File]::WriteAllText(
        (Join-Path $packageDirectory 'AppxManifest.xml'),
        $manifest,
        (New-Object System.Text.UTF8Encoding($false))
    )

    $resolvedOutput = [System.IO.Path]::GetFullPath($OutputPath)
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $resolvedOutput) | Out-Null
    & $makeAppx.FullName pack /d $packageDirectory /p $resolvedOutput /o
    if ($LASTEXITCODE -ne 0) {
        throw "MakeAppx failed with exit code $LASTEXITCODE."
    }
    Write-Output "Created unsigned Store submission package: $resolvedOutput"
} finally {
    if (Test-Path -LiteralPath $workDirectory) {
        Remove-Item -LiteralPath $workDirectory -Recurse -Force
    }
}
