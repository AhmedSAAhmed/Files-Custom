# Files Custom for Windows 11 x64

Use the **Files** desktop shortcut. Since 4.4.0.6 the Start menu and Installed apps also show this build as “Files”, the same name as the WinGet app. The version or package family tells them apart. The installed package family is `FilesCustom.Local_ef0xw4qbpw6hr` with app ID `FilesCustom`. Its alias is `files-custom.exe` and its protocol is `files-custom:`. The app has a disabled startup task. Leave the advanced default file manager setting off.

## Using the tree

In Settings → Appearance, turn **Show files in the sidebar folder tree** on or off. The custom build defaults to on. Expand a drive or pinned folder with the chevron. Single-click a folder to navigate. Double-click a file or press Enter to launch through Windows. Right-click for Open, Copy, Cut, Rename, Properties and available shell commands. Drag to a folder to copy or move. A file row cannot receive a drop. Rename refuses collisions. Windows can decline to launch blocked files or files without a handler.

The sidebar uses the existing virtualized ItemsRepeater. It enumerates one level at a time on demand, uses local file-type icons, cancels discarded loads and releases collapsed mixed branches. Up to 1,000 files and 1,000 folders are retained per expanded directory, selected in filesystem enumeration order then naturally sorted. Use the main pane for the full contents of larger directories. The limit bounds rows, not the time to read a very large directory. An unopened directory can show a chevron until checked.

Each expanded folder uses a nonrecursive change watcher with a three-second debounce. Unavailable locations may need a collapse and reopen. Restoring expansions touches those directories and their ancestors, including network paths if previously opened. The app remembers up to 64 fully qualified paths, favoring short paths, from the last tab whose expansion changed. These are stored in the package's local user settings. Clearing app data clears this state. The active tree and total process memory have no fixed global cap.

## File-type icons

Version 4.4.0.2 uses 22 bundled SVG designs. The tree selects an icon from the filename extension, with a small badge for other types. No preview, disk lookup or shell call is needed per file. Only realized rows create icon controls. The fixed artwork cache holds at most 22 sources per UI thread. To extend the mapping, edit src/Files.App/Data/Items/SidebarFileIcons.cs and place SVGs in src/Files.App/Assets/Sidebar/Formats. The previous performance report covers 4.4.0.1.

## Local rebuild

The checkout is `C:\Files-Custom` on branch `local/files-custom`, based on upstream tag `v4.4` (52948c4). The SDK is private to this checkout in `.git\sdk`. Build tools include .NET SDK 10.0.403, MSVC 14.44 x64, Windows SDK 10.0.26100.0, and the NuGet feeds in the upstream nuget.config. The private signing key stays in the current user's Windows certificate store. The public certificate is in Local Machine → Trusted People. The exact thumbprint in Rebuild.ps1 ties signing to this PC and account.

Run Windows PowerShell as the same user.

```powershell
Set-Location C:\Files-Custom
git status -sb
.\custom\Rebuild.ps1
```

The script restores the separate WinRT server, builds Release x64, runs Check.ps1, packages the Native AOT output through the MSIX targets, checks that no JIT runtime is in the package and signs a unique local MSIX under .git. A full build takes six to nine minutes. The script uses the standard .NET garbage collector. Pass `-SatoriGC` for the experimental Satori GC that upstream uses. Upstream keeps running queued UI work after the window closes, which crashed 4.4.0.4 and 4.4.0.6 on exit. Since 4.4.0.8 WindowSynchronizationContext drops that work and App.Window_Closed ends the process within five seconds if the final close stalls. Keep both when merging upstream. Each rebuild retains a `.git\package-*` folder. Archive the signed package separately before removing a checkout. The 4.4.0.1 package is archived at `.git\Optimized.msix`. The icon update is under `.git\FilesCustom-4.4.0.2-*.msix` while the certificate remains trusted and valid. No private key is in Git.

## Updating

1. Commit local edits and create a separate branch for the update. Fetch the chosen official tag. This clone started shallow, so fetch history before attempting to merge.
2. Merge the reviewed tag into the update branch. Preserve the custom identity, publisher, alias, protocol, disabled startup, and app ID. Review changes to the upstream package recipe, target framework, SDK version, UI selectors and storage APIs. Adjust the scripts if upstream changes these.
3. Set the Identity version in src\Files.App\Package.appxmanifest higher than the installed custom version (currently 4.4.0.8). Close Files Custom. Run `.\custom\Rebuild.ps1 -Install`. Recheck the shortcut, setting, restart and generated sample. Keep updates local.
4. The signing certificate is self-signed and has a two-year lifetime. Before expiry renew locally with the same subject, explicitly trust only its public certificate and update the thumbprint after verification. Never distribute the private key.

## Testing

`custom\Check.ps1` compiles the production enumeration methods and comparer against Files.Storage.dll in a disposable generated directory, without the packaged UI initializer. It checks filtering, leaves, mixed content, folder-only mode, natural order, independent caps and cancellation.

`custom\Benchmark.ps1` uses Windows UI Automation and requires the packaged v4.4 FilesDev baseline and FilesCustom.Local 4.4.0.1, the generated C:\Files-Custom\00-SidebarLab folder and English drive label Local Disk (C:). Reinstall the isolated baseline if needed with `Add-AppxPackage .git\Original.msix` after checking that FilesDev is unused. Close both test builds, archive any existing custom\release.csv, use Details view in both and leave the windows open during sampling. The script does not control the WinGet package. Remove the temporary benchmark package after testing with the publisher check below, substituting FilesDev for FilesCustom.Local.

## Uninstall

Close Files Custom. In Windows Settings → Apps → Installed apps uninstall the **Files** entry with version 4.4.0.6 or later. The WinGet app is 4.4.0.0. Alternatively, run the following for this user. Uninstalling removes the custom package's settings.

```powershell
Get-AppxPackage -Name FilesCustom.Local |
    Where-Object Publisher -eq 'CN=Files Custom Local' |
    Remove-AppxPackage
```

Remove the desktop shortcut named Files. Leave the WinGet app in place. If retiring both local packages and their signing capability, remove only certificate **ED8BD8579882909EB06FF285E0ABD09025FA6DA7** from Local Computer → Trusted People using certlm.msc as administrator. Retire the matching certificate and key from Current User → Personal using certmgr.msc only if no future rebuilds need it. Neither certificate removal nor package removal deletes this source checkout. Review generated test data and archive any work before removing the checkout.
