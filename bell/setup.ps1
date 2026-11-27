# 승리자리 이매점 종소리 설치 — cmd에서 한 줄로 실행합니다(안내 참고).
# C:\VZBell 폴더에 파일을 받고, 교시 시작·끝 시각마다 종이 울리도록 작업 스케줄러에 등록합니다.
$ErrorActionPreference = "Stop"
$Dir  = "C:\VZBell"
$Base = "https://tonyhwang1004.github.io/imae-clock/bell"
New-Item -ItemType Directory -Force -Path $Dir | Out-Null

Invoke-WebRequest "$Base/ring.ps1" -OutFile "$Dir\ring.ps1" -UseBasicParsing
if (-not (Test-Path "$Dir\bell.wav")) { Invoke-WebRequest "$Base/bell.wav" -OutFile "$Dir\bell.wav" -UseBasicParsing }

# 이매점 시간표의 모든 시작·끝 시각 (평일 오전 시각은 ring.ps1이 알아서 건너뜀)
$Times = @("08:00","08:30","08:40","10:00","10:20","12:00","13:10","14:20","14:40","16:10",
           "16:30","17:50","19:00","20:10","20:30","22:00","22:20","23:50","00:00","00:30")

# 예전에 등록한 종 작업이 있으면 지우고 새로 등록
schtasks /Query /FO CSV 2>$null | Select-String '"\\VZBell_' | ForEach-Object {
  $name = ($_ -split '","')[0].Trim('"').TrimStart('\')
  schtasks /Delete /TN $name /F | Out-Null
}

foreach ($t in $Times) {
  $name = "VZBell_" + $t.Replace(":","")
  $cmd  = "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$Dir\ring.ps1`" -At $t"
  schtasks /Create /TN $name /TR $cmd /SC DAILY /ST $t /IT /F | Out-Null
  Write-Host "등록: $t"
}
Write-Host ""
Write-Host "완료! 종 20개 시각이 등록되었습니다. 지금 소리를 한 번 울려 확인합니다..."
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$Dir\ring.ps1" -At test
Write-Host "소리가 났으면 설치 끝입니다. (폴더: C:\VZBell)"
