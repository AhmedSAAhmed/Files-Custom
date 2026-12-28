$data=Import-Csv (Join-Path $PSScriptRoot 'release.csv')
function Get-LabCpu($first,$last) {
 [math]::Round((100*([double]$last.CpuSeconds-[double]$first.CpuSeconds)/([double]$last.Seconds-[double]$first.Seconds)/[int]$first.Cores),3)
}
foreach($name in 'FilesDev','FilesCustom.Local'){
 $rows=@($data | Where-Object App -eq $name)
 $idle=@($rows | Where-Object Phase -eq idle)
 $nav=@($rows | Where-Object Phase -eq open)
 $after=$rows | Where-Object Phase -eq after30cycles
 $end=$rows[-1]
 [pscustomobject]@{
  Package=$name
  Seconds=$end.Seconds
  StartupMs=Get-Content (Join-Path $PSScriptRoot "..\.git\$name-start.txt")
  SampleCount=$rows.Count
  FolderMismatches=@($rows | Where-Object SampleFolder -ne True).Count
  ProcessGroups=($rows.Ids | Sort-Object -Unique) -join ','
  Processes=($rows.Processes | Sort-Object -Unique) -join ','
  IdleMiB=[math]::Round(($idle.WS | Measure-Object -Average).Average/1MB,2)
  IdlePrivateMiB=[math]::Round(($idle.Private | Measure-Object -Average).Average/1MB,2)
  IdlePercent=Get-LabCpu $rows[0] $idle[-1]
  MeanOpenMiB=[math]::Round(($nav.WS | Measure-Object -Average).Average/1MB,2)
  PeakMiB=[math]::Round(($rows.WS | Measure-Object -Maximum).Maximum/1MB,2)
  PeakPrivateMiB=[math]::Round(($rows.Private | Measure-Object -Maximum).Maximum/1MB,2)
  OpenCount=$nav.Count
  After30CyclesMiB=[math]::Round($after.WS/1MB,2)
  After30CyclesPrivateMiB=[math]::Round($after.Private/1MB,2)
  LastMiB=[math]::Round($end.WS/1MB,2)
  LastPrivateMiB=[math]::Round($end.Private/1MB,2)
  TotalCpuPercent=Get-LabCpu $rows[0] $end
  FinalIntervalCpuPercent=Get-LabCpu $rows[-4] $end
 }
}