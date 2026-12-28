# Files Custom — IDE-Style Sidebar Tree for Windows 11

A custom fork of the open-source **[Files](https://github.com/files-community/Files)** file manager (based on upstream tag `v4.4`, commit `52948c4`) that turns the left sidebar into an **IDE-style folder and file tree** — similar to VS Code's Explorer — so you can browse, launch, rename, and drag files without clicking into every folder one by one.

Built and shared free by **Ahmed Salama** ([@salama_win](https://www.instagram.com/salama_win/)).

> Upstream credit & license: This project builds on [files-community/Files](https://github.com/files-community/Files). See [LICENSE-MPL](LICENSE-MPL) and [LICENSE-MIT](LICENSE-MIT) for licensing details.

---

## Easy Download (Project Folder + Original Blue Logo)

Want the full project folder **with the original baby-blue to midnight-blue Files logo** (`FilesCustom-Blue.ico` & `FilesCustom-Blue.png`)? Follow these 3 quick steps:

<p align="center">
  <img src="custom/FilesCustom-Blue.png" alt="Files Custom Original Blue Logo" width="128" />
</p>

1. **Download the folder:**
   - **No Git needed:** Click the green **`<> Code`** button at the top of this page → **`Download ZIP`**.
   - Right-click the downloaded `.zip` file → **`Extract All...`** (for example to `C:\Files-Custom`).
   - *(Or with Git: `git clone https://github.com/AhmedSAAhmed/Files-Custom.git`)*
2. **Find the original blue logo inside your folder:**
   - Windows icon (`.ico`, all sizes `16×16` to `256×256`): [`custom/FilesCustom-Blue.ico`](custom/FilesCustom-Blue.ico)
   - Transparent PNG (`256×256`): [`custom/FilesCustom-Blue.png`](custom/FilesCustom-Blue.png)
   - All MSIX app tile sizes: `src/Files.App/Assets/AppTiles/Dev/`
   - All 22 custom sidebar SVG file-type icons: `src/Files.App/Assets/Sidebar/Formats/`
3. **Use the logo on any Windows shortcut or folder (optional, 20 seconds):**
   - Right-click your shortcut or folder → **Properties** → **Change Icon...** (or **Customize → Change Icon...**)
   - Click **Browse...** → pick **`custom\FilesCustom-Blue.ico`** → click **OK** → **Apply**.

To build and install the full **Files Custom** Windows 11 app from the downloaded folder, use either **[Option A — Let an AI Agent Do It For You](#option-a--let-an-ai-agent-do-it-for-you)** or **[Option B — Manual Build & Run Locally](#how-to-build--run-locally)** below.

---

## Option A — Let an AI Agent Do It For You

Using **Claude Code, Codex, Cursor, Antigravity, or GitHub Copilot**? Copy and paste this single prompt and let your agent handle the download, certificate setup, build, and install safely step by step:

```text
Set up Files Custom from https://github.com/AhmedSAAhmed/Files-Custom on my Windows 11 x64 PC so I get the IDE-style sidebar folder tree and the original blue Files logo.

Follow these exact steps and stop to ask my confirmation before running any Administrator action, installing missing SDKs, or modifying system certificate stores:

1. Check prerequisites: Windows 11 x64, .NET 10 SDK (global.json uses 10.0.403), Visual Studio 2022+ with MSVC x64 build tools, and Windows SDK 10.0.26100.0 (signtool.exe). Report anything missing before installing.
2. Clone https://github.com/AhmedSAAhmed/Files-Custom.git into C:\Files-Custom (or reuse the folder if I already downloaded and extracted the ZIP).
3. Verify the original blue logo files exist at custom\FilesCustom-Blue.ico and custom\FilesCustom-Blue.png (and note where they are if I want to apply them to a shortcut).
4. Create a local self-signed code-signing certificate in Cert:\CurrentUser\My with subject "CN=Files Custom Local" (never commit, upload, or print any private key). Ask my permission before exporting only the public .cer file and trusting it in Local Machine -> Trusted People so Windows allows sideloading.
5. Update the hardcoded certificate thumbprint in custom\Rebuild.ps1 to match my new local certificate thumbprint, and if .git\sdk does not exist, update the script (or PATH) to use my global .NET 10 SDK on PATH.
6. Run .\custom\Check.ps1 first to confirm the enumeration and sorting tests pass.
7. Run .\custom\Rebuild.ps1 -Install to build Release x64 Native AOT, verify the package, sign it with my local cert, and install it side-by-side without removing my existing Files app.
8. When finished, tell me how to launch the custom "Files" app (package family FilesCustom.Local), confirm "Settings -> Appearance -> Show files in the sidebar folder tree" is turned ON, and verify the original blue logo is applied.
```

---

## Why This Exists

Standard Windows File Explorer (and stock Files v4.4) shows **folders only** in the left navigation tree. To see what files are inside a folder, you have to click into it and jump back out.

Files Custom adds a toggle directly in **Settings → Appearance**:

> **Show files in the sidebar folder tree** *(default: ON)*

Expand any drive or pinned folder with the chevron and see your folders and files right inside the sidebar.

| Before — Stock Files v4.4 (folders only) | Custom Sidebar Icons (13 of 22 bundled SVGs) |
| :---: | :---: |
| ![Stock Files v4.4](.github/assets/FilesScreenshot.png) | ![Custom Sidebar Icons](custom/icons.png) |

---

## What Changed

### 1. Lazy, IDE-style mixed sidebar tree
- **One level at a time:** uses the existing virtualized `ItemsRepeater`, enumerating folders on demand, cancelling discarded loads, and releasing collapsed mixed branches.
- **Natural sorting & caps:** retains up to **1,000 files and 1,000 folders** per expanded directory (use the main pane for larger directories).
- **Real file actions inline:**
  - Single-click a folder to navigate
  - Double-click a file or press `Enter` to launch through Windows
  - Right-click for Open, Copy, Cut, Rename, Properties, and shell commands
  - Drag to a folder to move, or `Ctrl`-drag to copy (rename refuses collisions)
- **Live refresh & memory:** each expanded folder uses a nonrecursive change watcher with a **3-second debounce**, and the app restores up to **64 open paths** across restarts.

### 2. 22 bundled local SVG file-type icons (zero disk lookups per file)
- Selects icons strictly from the filename extension (`src/Files.App/Data/Items/SidebarFileIcons.cs`), using **22 bundled SVGs** in `src/Files.App/Assets/Sidebar/Formats/` plus colored extension badges (e.g. `C#`, `RS`, `ITL`, `ITD`) for other types.
- **No thumbnail preview, disk lookup, or shell icon call** is needed per file.
- Caches at most 22 `SvgImageSource` objects per UI thread.

### 3. Crash-on-exit & packaging fixes
- `WindowSynchronizationContext` drops queued UI work after window close, and `App.Window_Closed` cleanly ends the process within 5 seconds if final shutdown stalls (fixes upstream crashes seen on close in earlier builds).
- Side-by-side local package identity (`FilesCustom.Local`, alias `files-custom.exe`, protocol `files-custom:`) with the original baby-blue-to-midnight custom app icon (`custom/FilesCustom-Blue.ico`).

---

## Real Benchmark Results (Windows 11, Release x64)

Tested side-by-side against compiled upstream `v4.4` (`FilesDev`) vs `FilesCustom.Local` on **Windows 11 Home build 26300** (20 logical processors, 1,802 s run, 409 observations per build, 57 expand/collapse cycles on a 120-file nested folder). Full methodology and raw CSVs live in [`custom/Results.md`](custom/Results.md) and [`custom/release.csv`](custom/release.csv).

![Files Custom 30-Minute Private Memory Benchmark](custom/benchmark-chart.png)

| Metric | Upstream v4.4 | Files Custom |
|---|---:|---:|
| Startup to first window (single warm launch) | 1.752 s | **1.682 s** |
| Mean idle working set | 425.62 MiB | 428.59 MiB |
| Mean idle private bytes | 219.07 MiB | 223.14 MiB |
| Idle CPU (% of machine) | 0.099% | 0.113% |
| Private bytes after 30 rapid cycles | 230.60 MiB | 260.73 MiB |
| Private bytes after 57 cycles (30 min) | 360.65 MiB* | **260.30 MiB** |
| Full-run mean CPU | 0.313% | **0.204%** |

**Honest notes & limits:**
- `*` Upstream `FilesDev` left the test folder for 51 observations between seconds 672 and 935, so do not attribute the entire endpoint gap to the sidebar alone.
- Custom private bytes moved from `260.73 MiB` (after 30 rapid cycles) to `260.30 MiB` (after 57 cycles / 30 min) — no continuous growth was observed in that run, though it cannot rule out leaks in other workloads.
- Both builds missed the upper memory target during the run.
- Two drag-copy attempts near the bottom edge had no effect; centered rows passed both drag-move and `Ctrl`-drag copy.

---

## How to Build & Run Locally

### Prerequisites
- Windows 11 x64
- [.NET 10 SDK](https://dotnet.microsoft.com/download) (`10.0.403` used locally; see `global.json`)
- Visual Studio 2022+ with **MSVC v14.44 x64** build tools & **Windows SDK `10.0.26100.0`**
- A local self-signed code-signing certificate (never commit or share private keys)

### Step 1 — Get the code
If you already used **Download ZIP** above, open PowerShell inside your extracted folder (`C:\Files-Custom`). Or clone with Git:
```powershell
git clone https://github.com/AhmedSAAhmed/Files-Custom.git
Set-Location Files-Custom
```

### Step 2 — Create your own local dev signing certificate (one-time)
`custom/Rebuild.ps1` references the original author's local certificate thumbprint (`ED8BD857...`). To sign builds on your own PC:

1. Open PowerShell and create a self-signed certificate matching the manifest publisher (`CN=Files Custom Local`), or update `Publisher` in `src/Files.App/Package.appxmanifest` to match yours:
   ```powershell
   $cert = New-SelfSignedCertificate -Type CodeSigningCert `
     -Subject "CN=Files Custom Local" `
     -CertStoreLocation "Cert:\CurrentUser\My"
   $cert.Thumbprint
   ```
2. Export only the **public** `.cer` file and trust it in **Local Machine → Trusted People** (via `certlm.msc` as Administrator) so Windows allows sideloading your local MSIX.
3. Replace the thumbprint in `custom/Rebuild.ps1` with your new `$cert.Thumbprint`.

### Step 3 — Build & install
> Note: `custom/Rebuild.ps1` looks for a local SDK under `.git\sdk`. If you installed .NET 10 globally on `PATH`, you can simply comment out or skip that path prepend, or build using the official [Files build instructions](https://files.community/docs/contributing/building-from-source).

```powershell
# Run enumeration & sorting unit checks first
.\custom\Check.ps1

# Build, verify Native AOT output, sign, and install side-by-side
.\custom\Rebuild.ps1 -Install
```

A full Native AOT Release x64 build takes roughly **6–9 minutes**.

### Step 4 — Enable or toggle the tree
Open the **Files** shortcut (package family `FilesCustom.Local`, version `4.4.0.6+`), then go to:
**Settings → Appearance → Show files in the sidebar folder tree**

---

## Adding Your Own File-Type Icons

1. Drop a lightweight SVG into `src/Files.App/Assets/Sidebar/Formats/`.
2. Add the extension mapping in [`src/Files.App/Data/Items/SidebarFileIcons.cs`](src/Files.App/Data/Items/SidebarFileIcons.cs).
3. Bump the `Version` in `src/Files.App/Package.appxmanifest` and rebuild with `.\custom\Rebuild.ps1 -Install`.

---

## Project Layout (Custom Additions)

| Path | What it does |
|---|---|
| `custom/FilesCustom-Blue.ico`, `custom/FilesCustom-Blue.png` | Original baby-blue to midnight-blue Files Custom app logo |
| `src/Files.App/Data/Items/SidebarFileIcons.cs` | Extension → local SVG icon & badge map (max 22 cached sources) |
| `src/Files.App/Assets/Sidebar/Formats/*.svg` | 22 bundled lightweight file-type SVGs |
| `src/Files.App/Utils/Storage/Helpers/FolderHelpers.cs` | Mixed folder + file enumeration, natural sorting, independent caps |
| `src/Files.App/Data/Items/ExpandableSidebarItemBase.cs` | Lazy single-level expansion & cancellation |
| `src/Files.App/ViewModels/UserControls/SidebarViewModel.cs` | Virtualized sidebar tree wiring & 64-path persistence |
| `src/Files.App/Helpers/Application/WindowSynchronizationContext.cs` | Exit-crash protection |
| `custom/Rebuild.ps1`, `custom/Check.ps1` | Release build/package/sign script & automated enumeration probe |
| `custom/Benchmark.ps1`, `custom/Summarize.ps1` | UI Automation benchmark & summary scripts |
| `custom/Results.md`, `custom/release.csv` | Full benchmark measurements & raw observations |
| `custom/README.md` | Detailed local maintenance & upstream merge notes |

---

## Credits & License

- Base project: **[Files Community (`files-community/Files`)](https://github.com/files-community/Files)** — MPL-2.0 / MIT (see [`LICENSE-MPL`](LICENSE-MPL) and [`LICENSE-MIT`](LICENSE-MIT)).
- Custom sidebar tree, icon set, benchmark suite, and packaging tweaks: **Ahmed Salama** ([@salama_win](https://www.instagram.com/salama_win/)).
- For upstream documentation, issue reporting, and official downloads, visit [files.community](https://files.community/).
