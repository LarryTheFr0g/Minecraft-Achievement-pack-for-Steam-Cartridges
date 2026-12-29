# --- setup ---









#----- your in game user name-----
# example how the line should look: $name     = "LarryTheFrog"

$name     = "YOUR MINECRAFT USERNAME"


#----- location of the game launcher----- 
# example how the line should look: $launcher = "C:\Program Files (x86)\Minecraft Launcher\MinecraftLauncher.exe"

$launcher = "YOUR MINECRAFT LAUNCHER LOCATION"


#----- location of the log file that will be read for achievement unlock messages----- 
# this should be correct for you unless you mc installation folder was intentinally changed from AppData\Roaming\.minecraft

$src      = "$env:APPDATA\.minecraft\logs\latest.log" 


# location of the log file that will be made to be written into
# this should be correct for you unless you mc installation folder was intentinally changed from AppData\Roaming\.minecraft
$out      = "$env:APPDATA\.minecraft\logs\my-advancements.log"


# --- setup over ---



























$pat = "^\[\d{2}:\d{2}:\d{2}\] \[Render thread/INFO\]: \[System\] \[CHAT\] $([regex]::Escape($name)) has (?:made the advancement|completed the challenge|reached the goal) \[(.+)\]\s*$"
$script:pos = 0
$script:created = $null

$script:seen = New-Object 'System.Collections.Generic.HashSet[string]'
if (Test-Path $out) { Get-Content $out | ForEach-Object { [void]$script:seen.Add($_.Trim()) } }

function Read-NewLines {
  if (-not (Test-Path $src)) { return }
  try {
    $f = Get-Item $src
    # a new game session replaces the log, so start from the top
    if ($f.CreationTime -ne $script:created) { $script:pos = 0; $script:created = $f.CreationTime }
    $fs = [IO.File]::Open($src, 'Open', 'Read', 'ReadWrite')
    try {
      if ($fs.Length -lt $script:pos) { $script:pos = 0 }
      $fs.Seek($script:pos, 'Begin') | Out-Null
      $sr = New-Object IO.StreamReader($fs)
      while (($line = $sr.ReadLine()) -ne $null) {
        if ($line -match $pat) {
          $entry = "Achievement unlocked: $($Matches[1])"
          if ($script:seen.Add($entry)) { Add-Content $out $entry }
        }
      }
      $script:pos = $fs.Position
    } finally { $fs.Close() }
  } catch {}
}

# skip whatever the previous session left in the log
$f = Get-Item $src -ErrorAction SilentlyContinue
if ($f) { $script:pos = $f.Length; $script:created = $f.CreationTime }

Start-Process $launcher
$start = Get-Date
$gameSeen = $false
$misses = 0

while ($true) {
  Read-NewLines

  $game = Get-CimInstance Win32_Process -Filter "Name='javaw.exe' OR Name='java.exe'" |
          Where-Object { $_.CommandLine -match 'minecraft' }
  $launcherUp = Get-Process MinecraftLauncher -ErrorAction SilentlyContinue

  if ($game) { $gameSeen = $true; $misses = 0 }
  elseif ($gameSeen -or (-not $launcherUp -and ((Get-Date) - $start).TotalSeconds -gt 60)) { $misses++ }
  else { $misses = 0 }

  if ($misses -ge 3) { break }   # about 15 seconds with no game running
  Start-Sleep 5
}

Read-NewLines   # one last pass so the final advancement isn't missed