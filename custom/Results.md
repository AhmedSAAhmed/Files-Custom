# Files Custom Release measurements

Tested 27 December 2026 on Windows 11 Home build 26300 with 20 logical processors. Compared the official v4.4 source compiled as FilesDev against local FilesCustom.Local 4.4.0.1. Both were built in Release x64, locally signed, installed side by side and exercised through UI Automation. The WinGet installation was excluded.

| Metric | Upstream | Custom |
|---|---:|---:|
| Startup to first window, seconds | 1.752 | 1.682 |
| Mean idle working set, MiB | 425.62 | 428.59 |
| Mean idle private bytes, MiB | 219.07 | 223.14 |
| Idle CPU, percent of machine | 0.099 | 0.113 |
| Mean expanded working set, first 650 s, MiB | 425.70 | 449.92 |
| Peak sampled working set, first 650 s, MiB | 446.03 | 472.33 |
| After 30 cycles, working set, MiB | 439.68 | 469.88 |
| After 30 cycles, private bytes, MiB | 230.60 | 260.73 |
| Full run peak sampled working set, MiB | 455.23 | 472.33 |
| Full run peak sampled private bytes, MiB | 365.41 | 270.98 |
| 30-minute working set, MiB | 266.79 | 356.59 |
| 30-minute private bytes, MiB | 360.65 | 260.30 |
| Full run mean CPU, percent | 0.313 | 0.204 |

The first 650 seconds were matched by test folder and scripted workload. The full run lasted 1,802 seconds with 409 observations per build. FilesDev left the test folder for 51 observations between seconds 672 and 935. Custom stayed on the generated folder. Full-run peaks and endpoints are observations under different usage. Do not attribute those differences entirely to the sidebar. A repeat ended at 1,423 seconds when the baseline exited. Its matched first 600 seconds averaged 423.52 vs 436.95 MiB idle and 386.42 vs 422.82 MiB expanded, so the additional 30 MiB goal was not consistent.

The test sampled aggregate process working sets and private bytes for each package directory and descendant processes. The completed run recorded Files.exe and Files.App.Server.exe throughout. Shared pages may count twice. CPU is the delta of kernel plus user times divided by elapsed time and logical processors. Sampling occurred approximately every five seconds at rest and after expand and collapse. Peaks exclude startup and may miss brief spikes. Startup is a single warm launch per app, observed at 100 ms polling intervals. The two builds ran concurrently in separate windows. Foreground state and OS memory trimming can affect results.

The generated branch had 120 text files and a nested directory. Each cycle verified the child appeared then disappeared. After 30 rapid cycles and a 10-second rest, the script continued roughly once per minute to 57 cycles. Custom private bytes changed from 260.73 MiB after the initial cycles to 260.30 MiB at the end. The run did not show continuous growth. It cannot rule out leaks in other workloads. The upper memory goals were missed by both applications. Idle CPU met the goal. The process delta estimates sidebar cost and includes other process variation.

The first run data is in release.csv and results.csv. The interrupted repeat is in repeat23.csv. The test package was removed after use. The sample directory remains for review. The sidebar passed file launch in Notepad, menu inspection, rename, watcher refresh, drag move, Ctrl-drag copy, collapse and restart restoration. Two copy attempts near the bottom edge had no effect. Centered rows passed both drag operations. The enumeration test covers folder-only mode. The interactive settings toggle and clipboard paste were not independently tested.
