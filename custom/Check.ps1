$ErrorActionPreference='Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
$bin='src\Files.App\bin\x64\Release\net10.0-windows10.0.26100.0\win-x64'
$testDir=Join-Path (Get-Location) ('.git\probe-'+[guid]::NewGuid())
[void][IO.Directory]::CreateDirectory($testDir)
$source=@'
global using System;
global using System.Collections.Generic;
global using System.Threading;
global using Files.App.Helpers;
using System.IO;
using System.Linq;
using Files.App.Utils.Storage;
class Probe
{
    static void Check(bool expected, string label)
    {
        if (!expected) throw new Exception(label);
        Console.WriteLine("PASS " + label);
    }

    static void Main(string[] args)
    {
        string dir = args[0];
        Directory.CreateDirectory(Path.Combine(dir, "child"));
        File.WriteAllText(Path.Combine(dir, "child", "deep.txt"), "generated");
        foreach (string name in new[] { "test10.txt", "test2.txt", ".dot", "hidden.txt" })
            File.WriteAllText(Path.Combine(dir, name), "generated");
        File.SetAttributes(Path.Combine(dir, "hidden.txt"), FileAttributes.Hidden);
        var rows = FolderHelpers.EnumerateSubfolders(dir, false, false, false, includeFiles:true);
        Check(rows.Count == 3 && rows.Count(r=>r.IsFile)==2, "mixed, hidden and dot filtering");
        Check(rows.Single(r=>!r.IsFile).HasSubfolders, "folder with only files expandable");
        Check(rows[1].Name=="test2.txt" && rows[2].Name=="test10.txt", "natural order");
        Check(rows.All(r=>!r.IsFile || !r.HasSubfolders), "leaf flags");
        Check(FolderHelpers.EnumerateSubfolders(dir,true,true,true).Count==1,"folder-only mode");
        Check(FolderHelpers.EnumerateSubfolders(dir,true,true,true,includeFiles:true).Count==5,"show hidden and dot");
        Check(FolderHelpers.EnumerateSubfolders(dir,true,true,true,1,true).Count==2,"independent caps");
        try {
            FolderHelpers.EnumerateSubfolders(dir,true,true,true,1000,true,new CancellationToken(true));
            throw new Exception("Cancellation ignored");
        } catch(OperationCanceledException){Console.WriteLine("PASS cancellation");}
    }
}
'@
[IO.File]::WriteAllText("$testDir\Probe.cs",$source)
$dotnet='.git\sdk\dotnet.exe'
$refs=Get-ChildItem '.git\sdk\packs\Microsoft.NETCore.App.Ref\10.0.14\ref\net10.0\*.dll' | ForEach-Object {"/r:$($_.FullName)"}
$helper=Get-Content -Raw src\Files.App\Utils\Storage\Helpers\FolderHelpers.cs
$helper=$helper.Substring(0,$helper.IndexOf('public static unsafe bool CheckFolderAccessWithWin32'))+$helper.Substring($helper.IndexOf('public static unsafe List<SubfolderEntry> EnumerateSubfolders'))
[IO.File]::WriteAllText("$testDir\Enumerator.cs",$helper)
& $dotnet '.git\sdk\sdk\10.0.403\Roslyn\bincore\csc.dll' /nologo /optimize+ /target:exe "/out:$testDir\Probe.dll" $refs /nullable:enable /unsafe "/r:$bin\Files.Storage.dll" "$testDir\Enumerator.cs" src\Files.App\Helpers\NaturalStringComparer.cs "$testDir\Probe.cs"
if($LASTEXITCODE){throw 'Compile failed'}
Copy-Item "$bin\Files.Storage.dll","$bin\WinRT.Runtime.dll","$bin\Microsoft.Windows.SDK.NET.dll" $testDir
[IO.File]::WriteAllText("$testDir\Probe.runtimeconfig.json",'{"runtimeOptions":{"tfm":"net10.0","framework":{"name":"Microsoft.NETCore.App","version":"10.0.0"}}}')
& $dotnet "$testDir\Probe.dll" "$testDir\input"
if($LASTEXITCODE){throw 'Check failed'}
