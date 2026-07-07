# convert_lrc.ps1 - 不生成备份，直接覆盖
$files = Get-ChildItem -Filter *.lrc
if ($files.Count -eq 0) {
    Write-Host "当前目录没有 .lrc 文件。" -ForegroundColor Yellow
    pause
    exit
}

foreach ($file in $files) {
    Write-Host "处理: $($file.Name)" -ForegroundColor Cyan
    $lines = Get-Content $file.FullName -Encoding UTF8
    $newLines = @()
    $i = 0
    $count = $lines.Count

    while ($i -lt $count) {
        $line = $lines[$i]
        if ($line -match '^\[\d{2}:\d{2}\.\d{1,3}\]') {
            $timeTag = $matches[0]
            if ($i+1 -lt $count) {
                $nextLine = $lines[$i+1]
                if ($nextLine -match '^\[\d{2}:\d{2}\.\d{1,3}\]') {
                    $nextTime = $matches[0]
                    if ($timeTag -eq $nextTime) {
                        $text1 = ($line -replace '^\[\d{2}:\d{2}\.\d{1,3}\]\s*', '').Trim()
                        $text2 = ($nextLine -replace '^\[\d{2}:\d{2}\.\d{1,3}\]\s*', '').Trim()
                        $newLines += "$timeTag$text1 / $text2"
                        $i += 2
                        continue
                    }
                }
            }
        }
        $newLines += $line
        $i++
    }

    $newContent = $newLines -join "`r`n"
    $utf8 = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($file.FullName, $newContent, $utf8)
    Write-Host "完成: $($file.Name)" -ForegroundColor Green
}

Write-Host "`n所有文件处理完毕！" -ForegroundColor Green
pause