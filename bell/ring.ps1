# 승리자리 이매점 종소리 — 작업 스케줄러가 정해진 시각마다 이 파일을 실행합니다.
#   ring.ps1 -At 08:00        → 그 시각 규칙에 맞으면 종을 울림
#   ring.ps1 -At test         → 규칙 상관없이 바로 한 번 울림(소리 확인용)
param([string]$At = "test")

$Dir = Split-Path -Parent $MyInvocation.MyCommand.Path

# ───── 방학·공휴일 (이 날엔 평일도 주말 시간표처럼 아침부터 울림) ─────
# 방학: "시작일~종료일" 형식으로 한 줄씩 추가
$Vacations = @(
  # "2026-12-24~2027-02-28"
)
$Holidays = @("2026-12-25","2027-01-01","2027-02-06","2027-02-07","2027-02-08","2027-02-09","2027-03-01")

# 평일(학기 중)에는 아래 시각엔 울리지 않음 — 16:00부터 입실이라 0~4교시가 없음
$MorningOnly = @("08:00","08:30","08:40","10:00","10:20","12:00","13:10","14:20","14:40","16:10")

function Play-Bell {
  $file = $null
  foreach ($n in @("bell.mp3","bell.wav")) {           # 송도 종소리를 bell.mp3로 넣으면 그게 우선
    $p = Join-Path $Dir $n
    if (Test-Path $p) { $file = $p; break }
  }
  if (-not $file) { return }
  if ($file.EndsWith(".wav")) {                          # wav는 끝까지 확실하게 재생
    (New-Object System.Media.SoundPlayer $file).PlaySync()
    return
  }
  Add-Type -AssemblyName PresentationCore
  $mp = New-Object System.Windows.Media.MediaPlayer
  $mp.Open([Uri]$file)
  $mp.Volume = 1.0
  $mp.Play()
  # 길이를 알 때까지 잠깐 기다렸다가 끝까지 재생
  $wait = 0
  while (-not $mp.NaturalDuration.HasTimeSpan -and $wait -lt 50) { Start-Sleep -Milliseconds 100; $wait++ }
  $len = if ($mp.NaturalDuration.HasTimeSpan) { $mp.NaturalDuration.TimeSpan.TotalSeconds } else { 15 }
  Start-Sleep -Seconds ([Math]::Ceiling($len) + 1)
  $mp.Close()
}

function Is-FullDay([datetime]$d) {
  if ($d.DayOfWeek -eq 'Saturday' -or $d.DayOfWeek -eq 'Sunday') { return $true }
  $s = $d.ToString("yyyy-MM-dd")
  if ($Holidays -contains $s) { return $true }
  foreach ($v in $Vacations) {
    $a,$b = $v.Split("~")
    if ($s -ge $a.Trim() -and $s -le $b.Trim()) { return $true }
  }
  return $false
}

$log = Join-Path $Dir "bell-log.txt"
if ($At -eq "test") { Play-Bell; Add-Content $log "$(Get-Date -f 'yyyy-MM-dd HH:mm:ss') test"; exit }

$today = Get-Date
if ($MorningOnly -contains $At -and -not (Is-FullDay $today)) {
  Add-Content $log "$(Get-Date -f 'yyyy-MM-dd HH:mm:ss') $At skip(평일 오전)"
  exit
}
Play-Bell
Add-Content $log "$(Get-Date -f 'yyyy-MM-dd HH:mm:ss') $At ring"
