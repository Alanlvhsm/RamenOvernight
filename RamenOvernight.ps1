# Ramen Overnight 1.1 | Steam 4968640 | Build 26941433 | Windows x64
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('Install','Restore','Status')]
    [string]$Action,
    [string]$Bin
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$originalHash = '8895C851BA9309445DFE9255B339A37CD3635AF350380BAE1CFC5D83D98DE35A'
$modifiedHash = '44686E78B364C6A3A56ECB48D61E4CD99EAE3F311BF11F3ED5C228DD737CF11D'
$offset = 0x5ad7c87
$before = 'cccccccccccccccccc4883ec2880b9b0000000017511488b01ff501084c07507b0014883c428c332c04883c428c3cccccccccccccccccccccc'
$after  = '488d8998f1ffffeb184883ec2880b9b000000001751fe89eb4ffff84c07516eb0de8b39affff3401904883c428c3488d542420ebcb32c0ebf0'
# Only AMenRamenBowlActor's ShouldDiscardAtDayEnd and adjacent alignment bytes.
# Keep the original IngredientsAdded and refrigeration checks. The fixed build's
# IsRefrigerated at RVA 05ad3b40 preserves RCX. Convert the interface to the actor
# (-0xe68), call GetAddedBoiledNoodleItemId at RVA 05ad2160 with a local output
# at rsp+20h, and invert the boolean. Both calls stay inside the unwind range.
function Get-RamenFileHash([string]$Path) {
    $hash = [Security.Cryptography.SHA256]::Create()
    try {
        $file = [IO.File]::OpenRead($Path)
        try { return [BitConverter]::ToString($hash.ComputeHash($file)).Replace('-', '') }
        finally { $file.Dispose() }
    } finally { $hash.Dispose() }
}
function Confirm-RamenClosed {
    if (Get-Process -Name 'RealRamenSimulator','RealRamenSimulator-Win64-Shipping' -ErrorAction SilentlyContinue) {
        throw '請完全關閉遊戲後再試一次。'
    }
}
function Find-RamenExecutable([string]$Folder) {
    $folderPath = $Folder.Trim()
    if ($folderPath -match '^"(.+)"$' -or $folderPath -match "^'(.+)'$") {
        $folderPath = $Matches[1]
    }
    if (-not [IO.Directory]::Exists($folderPath)) { return }
    $binPath = 'RealRamenSimulator\Binaries\Win64'
    $gamePath = "Japanese Ramen Simulator\$binPath"
    $folders = @('', $binPath, 'Binaries\Win64', 'Win64', $gamePath, "common\$gamePath", "steamapps\common\$gamePath")
    foreach ($suffix in $folders) {
        $dir = [IO.Path]::Combine($folderPath, $suffix)
        $file = [IO.Path]::Combine($dir, 'RealRamenSimulator-Win64-Shipping.exe')
        if ([IO.File]::Exists($file)) { return [IO.Path]::GetFullPath($file) }
    }
}
function Invoke-RamenChange {
    if ([string]::IsNullOrWhiteSpace($Bin)) {
        Write-Host '在 Steam 遊戲庫右鍵點選遊戲，選擇「管理」→「瀏覽本機檔案」。'
        Write-Host '複製檔案總管網址列的完整路徑並貼到下方。也可輸入 Steam 遊戲庫或 Win64 資料夾。'
        do {
            $folder = Read-Host '請輸入遊戲資料夾路徑（直接按 Enter 取消）'
            if ([string]::IsNullOrWhiteSpace($folder)) {
                Write-Host '已取消，沒有修改檔案。'
                return
            }
            $target = Find-RamenExecutable $folder
            if (!$target) { Write-Host '找不到遊戲主程式，請確認路徑後重新輸入。' -ForegroundColor Yellow }
        } until ($target)
    } else {
        $target = Find-RamenExecutable $Bin
        if (!$target) { throw '找不到指定的遊戲主程式，請確認遊戲位置。' }
    }
    Write-Host "遊戲檔案  $target"
    $item = Get-Item -LiteralPath $target
    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw '不支援連結檔案。' }
    $target = $item.FullName
    $backup = "$target.RamenOvernight.26941433.bak"
    $current = Get-RamenFileHash $target
    if ($current -eq $originalHash) { Write-Host '目前狀態  原版，尚未套用 MOD。' }
    elseif ($current -eq $modifiedHash) { Write-Host '目前狀態  已套用熟麵過夜 MOD。' }
    else { throw '主程式版本不符或已有其他修改，已停止。僅支援 Steam Build 26941433 的指定原版或此 MOD。' }
    if ($Action -eq 'Status') {
        if (Test-Path -LiteralPath $backup) {
            if ((Get-RamenFileHash $backup) -eq $originalHash) { Write-Host '原版備份  驗證通過。' }
            else { Write-Warning '備份驗證失敗，請保留檔案並檢查來源。' }
        } else { Write-Host '原版備份  尚未建立。' }
        return
    }
    $installing = $Action -eq 'Install'
    if (($installing -and $current -eq $modifiedHash) -or (!$installing -and $current -eq $originalHash)) {
        Write-Host '已是指定狀態，沒有修改檔案。'
        return
    }
    Confirm-RamenClosed
    $hasBackup = Test-Path -LiteralPath $backup
    if ($hasBackup -and (Get-RamenFileHash $backup) -ne $originalHash) {
        throw '備份的 SHA-256 不符，已停止。請保留並移開舊備份後重試。'
    }
    if ($installing) {
        $expected = $modifiedHash
        $replacement = $after
        if (!$hasBackup) {
            [IO.File]::Copy($target, $backup, $false)
            if ((Get-RamenFileHash $backup) -ne $originalHash) { throw '建立備份失敗，未套用 MOD。' }
        }
        Write-Host "已驗證原版備份  $backup"
    } else {
        $expected = $originalHash
        $replacement = $before
    }
    $temp = [IO.Path]::Combine($item.DirectoryName, "Ramen-$([guid]::NewGuid().ToString('N')).tmp")
    $previous = "$temp.previous"
    $created = $false
    try {
        if (!$installing -and $hasBackup) {
            [IO.File]::Copy($backup, $temp, $false)
            $created = $true
        } else {
            # Reversal also works if the original backup was manually removed.
            [IO.File]::Copy($target, $temp, $false)
            $created = $true
            $stream = [IO.File]::Open($temp,'Open','Write','None')
            try {
                $stream.Position = $offset
                for ($i = 0; $i -lt $replacement.Length; $i += 2) {
                    $stream.WriteByte([Convert]::ToByte($replacement.Substring($i,2),16))
                }
                $stream.Flush($true)
            } finally { $stream.Dispose() }
        }
        if ((Get-RamenFileHash $temp) -ne $expected) { throw '暫存檔驗證失敗，未替換主程式。' }
        Confirm-RamenClosed
        if ((Get-RamenFileHash $target) -ne $current) { throw '遊戲檔案已變更，請等 Steam 結束更新後再試。' }
        [IO.File]::Replace($temp, $target, $previous)
        $created = $false
        if ((Get-RamenFileHash $previous) -ne $current -or (Get-RamenFileHash $target) -ne $expected) {
            if ((Get-RamenFileHash $target) -eq $expected) {
                [IO.File]::Replace($previous, $target, $temp)
                $created = $true
            }
            throw '替換時偵測到其他檔案變更，請在 Steam 驗證遊戲檔案。'
        }
        [IO.File]::Delete($previous)
        if ($installing) { Write-Host '安裝完成，SHA-256 驗證通過。可從 Steam 啟動遊戲。' -ForegroundColor Green }
        else { Write-Host '已還原原版，SHA-256 驗證通過。原有備份會保留。' -ForegroundColor Green }
    } finally {
        if ($created -and [IO.File]::Exists($temp)) { [IO.File]::Delete($temp) }
        if ([IO.File]::Exists($previous)) { Write-Warning "已保留替換前的檔案  $previous" }
    }
}
try {
    Write-Host '熟麵過夜 MOD 1.1   |   Japanese Ramen Simulator   |   Build 26941433' -ForegroundColor Cyan
    Invoke-RamenChange
    exit 0
} catch {
    Write-Host ("操作失敗  " + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
