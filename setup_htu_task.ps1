# ============================================
# 河南师范大学通知爬虫 - Windows 计划任务安装脚本
# 用法：
#   1. 右键「开始」→ 选择「终端(管理员)」或「Windows PowerShell(管理员)」
#   2. 进入仓库目录后执行：  .\setup_htu_task.ps1
# 默认每天 12:00 和 22:00 运行；想改时间直接改下面 $trigger1/$trigger2
# ============================================
$ErrorActionPreference = "Stop"

# —— 按你的环境填（已填好）——
$pythonPath = "C:\software\miniconda3\python.exe"
$projectDir = "D:\Desktop\暑假目标\AI\Deekseep Harness\auto-get-schoolinformation-scri"

# 自检
if (-not (Test-Path $pythonPath)) {
    Write-Host "[X] 找不到 Python: $pythonPath" -ForegroundColor Red
    exit 1
}
if (-not (Test-Path (Join-Path $projectDir "main.py"))) {
    Write-Host "[X] 找不到项目: $projectDir" -ForegroundColor Red
    exit 1
}

# 每天 12:00 和 22:00 触发
$trigger1 = New-ScheduledTaskTrigger -Daily -At "12:00"
$trigger2 = New-ScheduledTaskTrigger -Daily -At "22:00"

# 电池供电也允许运行；错过触发时间后尽快补跑；可唤醒电脑
$settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -WakeToRun

# 动作：用 miniconda 的 python 在项目目录里执行 main.py
$action = New-ScheduledTaskAction `
    -Execute $pythonPath `
    -Argument "main.py" `
    -WorkingDirectory $projectDir

# 只在你登录的会话里运行（这样能弹出 Chromium 窗口过 WAF）
$principal = New-ScheduledTaskPrincipal `
    -UserId "$env:USERDOMAIN\$env:USERNAME" `
    -LogonType Interactive `
    -RunLevel Limited

Register-ScheduledTask `
    -TaskName "HTU Notice Crawler" `
    -Action $action `
    -Trigger $trigger1, $trigger2 `
    -Settings $settings `
    -Principal $principal `
    -Force

Write-Host ""
Write-Host "[OK] 计划任务 'HTU Notice Crawler' 已注册：每天 12:00 和 22:00 自动运行" -ForegroundColor Green
Write-Host ""
Write-Host "立即手动测试一次：" -ForegroundColor Yellow
Write-Host "    Start-ScheduledTask -TaskName 'HTU Notice Crawler'"
Write-Host "查看任务状态：" -ForegroundColor Yellow
Write-Host "    Get-ScheduledTask -TaskName 'HTU Notice Crawler' | Select-Object State"
Write-Host "删除任务（不想要时）：" -ForegroundColor Yellow
Write-Host "    Unregister-ScheduledTask -TaskName 'HTU Notice Crawler' -Confirm:`$false"
