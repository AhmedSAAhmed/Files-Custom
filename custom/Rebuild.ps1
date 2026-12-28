[CmdletBinding()]
param([switch]$Install, [switch]$SatoriGC)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
$root = (Get-Location).Path
$env:PATH = "$root\.git\sdk;${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer;$env:PATH"
$env:DOTNET_CLI_TELEMETRY_OPTOUT = '1'
$tools = 'C:\Program Files (x86)\Windows Kits\10\bin\10.0.26100.0\x64'
$cert = Get-Item Cert:\CurrentUser\My\ED8BD8579882909EB06FF285E0ABD09025FA6DA7
if (!$cert.HasPrivateKey -or $cert.NotAfter -lt (Get-Date)) { throw 'Local signing key unavailable or expired' }
[xml]$source = Get-Content src\Files.App\Package.appxmanifest -Raw
$identity = $source.Package.Identity
if ($identity.Name -ne 'FilesCustom.Local' -or $identity.Publisher -ne $cert.Subject -or $source.Package.Applications.Application.Id -ne 'FilesCustom') {
    throw 'Unexpected package identity'
}
$installed = Get-AppxPackage -Name FilesCustom.Local
if ($Install -and $installed -and ([version]$installed.Version -ge [version]$identity.Version -or $installed.Publisher -ne $cert.Subject)) {
    throw 'Check publisher and increment the custom manifest version before installing an update'
}
# A global property reaches both the app and the server it publishes.
$gc = if ($SatoriGC) { "-p:UseSatoriGC=true" } else { "-p:UseSatoriGC=false" }
dotnet restore src\Files.App.Server\Files.App.Server.csproj -p:Configuration=Release -p:Platform=x64 $gc
if ($LASTEXITCODE) { throw 'Server restore failed' }
# Package through the MSIX targets: only they swap in the Native AOT publish output. The .appxrecipe lists the JIT build.
$dest = Join-Path $root ('.git\package-' + [guid]::NewGuid())
dotnet build src\Files.App\Files.App.csproj -c Release -p:Platform=x64 -m:2 -p:GenerateAppxPackageOnBuild=true -p:UapAppxPackageBuildMode=SideloadOnly -p:AppxBundle=Never -p:AppxPackageSigningEnabled=false $gc "-p:AppxPackageDir=$dest\"
if ($LASTEXITCODE) { throw 'Release build failed' }
& "$PSScriptRoot\Check.ps1"
$package = @(Get-ChildItem $dest -Recurse -Filter *.msix | Where-Object FullName -notmatch '\\Dependencies\\')
if ($package.Count -ne 1) { throw "Expected one package in $dest, found $($package.Count)" }
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [IO.Compression.ZipFile]::OpenRead($package[0].FullName)
try {
    $reader = [IO.StreamReader]::new($zip.GetEntry('AppxManifest.xml').Open())
    try { [xml]$built = $reader.ReadToEnd() } finally { $reader.Dispose() }
    $names = $zip.Entries.FullName
    $exe = $zip.GetEntry('Files.exe')
    if (!$exe -or $exe.Length -lt 20MB -or $names -contains 'coreclr.dll' -or $names -contains 'clrjit.dll' -or $names -contains 'Files.dll') {
        throw 'Package does not contain the Native AOT build'
    }
    if ($names -notcontains 'Files.App.Server/Files.App.Server.exe') { throw 'Package is missing the server' }
} finally { $zip.Dispose() }
if ($built.Package.Identity.Name -ne 'FilesCustom.Local' -or $built.Package.Identity.Publisher -ne $cert.Subject -or $built.Package.Identity.Version -ne $identity.Version) {
    throw 'Unexpected build identity'
}
$out = Join-Path $root ('.git\FilesCustom-' + $identity.Version + '-' + [guid]::NewGuid() + '.msix')
Copy-Item $package[0].FullName $out
& "$tools\signtool.exe" sign /fd SHA256 /sha1 $cert.Thumbprint $out
if ($LASTEXITCODE) { throw 'Signing failed' }
& "$tools\signtool.exe" verify /pa $out
if ($LASTEXITCODE) { throw 'Verification failed' }
Write-Output $out
if ($Install) { Add-AppxPackage -Path $out }
