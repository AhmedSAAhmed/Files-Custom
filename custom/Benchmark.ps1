param([switch]$AlreadyRunning)
Set-Location (Split-Path $PSScriptRoot -Parent)
if((Get-AppxPackage FilesCustom.Local).Version -ne '4.4.0.1'){throw 'Wrong test package'}
if(Test-Path "$PSScriptRoot\release.csv"){throw 'Archive the previous release.csv first'}
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
function Get-LabWindow($name){
 $pkg=Get-AppxPackage -Name $name
 $app=Get-Process Files | Where-Object {$_.Path -eq "$($pkg.InstallLocation)\Files.exe" -and $_.MainWindowHandle -ne [IntPtr]::Zero} | Select-Object -First 1
 if(!$app){throw 'No window'}
 [Windows.Automation.AutomationElement]::FromHandle($app.MainWindowHandle)
}
function Get-LabItems($win){
 $cond=New-Object Windows.Automation.PropertyCondition([Windows.Automation.AutomationElement]::ControlTypeProperty,[Windows.Automation.ControlType]::ListItem)
 $win.FindAll([Windows.Automation.TreeScope]::Descendants,$cond)
}
function Find-LabRow($win,$row){
 Get-LabItems $win | Where-Object {$_.Current.Name -eq $row} | Select-Object -First 1
}
function Set-LabState($win,$row,$expand){
 $el=Find-LabRow $win $row
 for($i=0; !$el -and $i -lt 6; $i++){
  Start-Sleep -Milliseconds 350
  $el=Find-LabRow $win $row
 }
 if(!$el){throw "missing $row"}
 $pat=$el.GetCurrentPattern([Windows.Automation.ExpandCollapsePattern]::Pattern)
 if($expand){$pat.Expand()}else{$pat.Collapse()}
}
$ErrorActionPreference='Stop'
if(!$AlreadyRunning){
foreach($name in 'FilesDev','FilesCustom.Local'){
$p=Get-AppxPackage -Name $name
if(!$p -or $p.Publisher -ne 'CN=Files Custom Local'){throw 'wrong package'}
$protocol=if($name -eq 'FilesDev'){'files-dev'}else{'files-custom'}
$timer=[Diagnostics.Stopwatch]::StartNew()
[void][Diagnostics.Process]::Start("${protocol}:?folder=C%3A%5CFiles-Custom%5C00-SidebarLab")
do{Start-Sleep -Milliseconds 100; $app=Get-Process Files -ErrorAction SilentlyContinue | Where-Object {$_.Path -like "$($p.InstallLocation)\*" -and $_.MainWindowHandle -ne [IntPtr]::Zero}}until($app -or $timer.Elapsed.TotalSeconds -gt 30)
$timer.ElapsedMilliseconds | Set-Content ".git\$name-start.txt"
$app | Select-Object Id,MainWindowHandle,Path
$timer.ElapsedMilliseconds
$win=Get-LabWindow $name
$win.GetCurrentPattern([Windows.Automation.WindowPattern]::Pattern).SetWindowVisualState([Windows.Automation.WindowVisualState]::Maximized)
Start-Sleep -Seconds 4
Write-Output "$name $($win.Current.Name) restored=$([bool](Find-LabRow $win '01-Branch'))"
}
$ErrorActionPreference='Stop'
}
$apps=@('FilesDev','FilesCustom.Local')
$roots=@{}
$windows=@{}
foreach($name in $apps){
 $roots[$name]=(Get-AppxPackage $name).InstallLocation
 $windows[$name]=Get-LabWindow $name
 $windows[$name].GetCurrentPattern([Windows.Automation.WindowPattern]::Pattern).SetWindowVisualState([Windows.Automation.WindowVisualState]::Maximized)
 Start-Sleep -Seconds 1
 $scroll=$windows[$name].FindFirst([Windows.Automation.TreeScope]::Descendants,(New-Object Windows.Automation.PropertyCondition([Windows.Automation.AutomationElement]::AutomationIdProperty,'MenuItemHostScrollViewer'))).GetCurrentPattern([Windows.Automation.ScrollPattern]::Pattern)
 if($scroll.Current.VerticallyScrollable){$scroll.SetScrollPercent(-1,0); Start-Sleep -Milliseconds 450}
 foreach($row in 'Drives','Local Disk (C:)','Files-Custom','00-SidebarLab'){
 Set-LabState $windows[$name] $row $true
 Start-Sleep -Milliseconds 650
 }

 Start-Sleep -Seconds 1
 Set-LabState $windows[$name] '01-Branch' $false
 if($scroll.Current.VerticallyScrollable){$scroll.SetScrollPercent(-1,25); Start-Sleep -Milliseconds 500}
 if($windows[$name].Current.Name -notlike '00-SidebarLab*'){
  (Find-LabRow $windows[$name] '00-SidebarLab').GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke()
  Start-Sleep -Seconds 2
 }
 if($windows[$name].Current.Name -notlike '00-SidebarLab*'){throw 'Unexpected folder'}
}
$timer=[Diagnostics.Stopwatch]::StartNew()
$csv=Join-Path $PSScriptRoot 'release.csv'
function Save-LabSample($phase){
 $processes=Get-CimInstance Win32_Process -Property ProcessId,ParentProcessId,ExecutablePath,Name,WorkingSetSize,PrivatePageCount,KernelModeTime,UserModeTime
 foreach($name in $apps){
  $owned=@($processes | Where-Object ExecutablePath -like "$($roots[$name])\*")
  if(!$owned.Count){throw "Process exited: $name"}
  do{
   $ids=@($owned.ProcessId)
   $children=@($processes | Where-Object {$_.ParentProcessId -in $ids -and $_.ProcessId -notin $ids})
   $owned+=$children
  }while($children.Count)
  $ws=$private=$cpu=0
  foreach($proc in $owned){
   $ws+=$proc.WorkingSetSize
   $private+=$proc.PrivatePageCount
   $cpu+=($proc.KernelModeTime+$proc.UserModeTime)/1e7
  }
  [pscustomobject]@{App=$name;Seconds=[math]::Round($timer.Elapsed.TotalSeconds,3);Phase=$phase;WS=$ws;Private=$private;CpuSeconds=$cpu;Cores=[Environment]::ProcessorCount;Processes=($owned.Name -join '+');Ids=($owned.ProcessId -join '+');SampleFolder=($windows[$name].Current.Name -like '00-SidebarLab*')} | Export-Csv $csv -Append -NoTypeInformation
 }
}
function Invoke-LabCycle {
 foreach($expanded in $true,$false){
  foreach($name in $apps){ Set-LabState $windows[$name] '01-Branch' $expanded }
  Start-Sleep -Milliseconds 550
  foreach($name in $apps){
   for($attempt=0;$attempt -lt 8;$attempt++){
    if([bool](Find-LabRow $windows[$name] '02-Nested') -eq $expanded){break}
    Start-Sleep -Milliseconds 350
   }
   if([bool](Find-LabRow $windows[$name] '02-Nested') -ne $expanded){throw "Expansion mismatch $name $expanded"}
  }
  if($expanded){Save-LabSample 'open'}else{Save-LabSample 'closed'}
 }
}
Save-LabSample 'start'
1..6 | ForEach-Object {Start-Sleep -Seconds 5; Save-LabSample 'idle'}
1..30 | ForEach-Object {Invoke-LabCycle}
Start-Sleep -Seconds 10
Save-LabSample 'after30cycles'
$next=180
while($timer.Elapsed.TotalSeconds -lt 1800){
 if($timer.Elapsed.TotalSeconds -ge $next -and $next -lt 1770){Invoke-LabCycle; $next+=60}
 Start-Sleep -Seconds 5
 Save-LabSample 'rest'
}
Save-LabSample 'end'
Get-Content $csv -Tail 2
