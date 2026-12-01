Add-Type -AssemblyName PresentationCore

Write-Host "`n=== CÁC GIÁ TRỊ FONT ĐÃ ĐĂNG KÝ ===" -ForegroundColor Cyan

$fontKeys = @(
    'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts',
    'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
)

foreach ($key in $fontKeys) {
    Write-Host "`n[$key]" -ForegroundColor Yellow

    if (Test-Path $key) {
        $item = Get-ItemProperty -Path $key
        $item.PSObject.Properties |
            Where-Object {
                $_.Name -notmatch '^PS' -and
                $_.Name -match 'Segoe UI|Google Sans Flex'
            } |
            Sort-Object Name |
            ForEach-Object {
                '{0} = {1}' -f $_.Name, $_.Value
            }
    } else {
        Write-Host '(Không có khóa này)'
    }
}

Write-Host "`n=== FAMILY VÀ TYPEFACE WINDOWS NHẬN DIỆN ===" -ForegroundColor Cyan

$families = [System.Windows.Media.Fonts]::SystemFontFamilies |
    Where-Object { $_.Source -match 'Segoe UI|Google Sans Flex' } |
    Sort-Object Source

foreach ($family in $families) {
    Write-Host "`nFamily: $($family.Source)" -ForegroundColor Yellow

    foreach ($face in $family.GetTypefaces()) {
        $names = @(
            $face.FaceNames.GetEnumerator() |
            ForEach-Object { '{0}: {1}' -f $_.Key, $_.Value }
        ) -join '; '

        [PSCustomObject]@{
            Weight    = $face.Weight.ToString()
            WeightNum = $face.Weight.ToOpenTypeWeight()
            Style     = $face.Style.ToString()
            Stretch   = $face.Stretch.ToString()
            FaceNames = $names
        }
    }
}