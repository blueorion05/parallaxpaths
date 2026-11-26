Add-Type -AssemblyName System.Drawing
$projectRoot = Split-Path $PSScriptRoot -Parent
$sourcePath = Join-Path $projectRoot 'assets/Neon Game UI Icon Set.png'
$destination = Join-Path $projectRoot 'assets/ui'
[void][System.IO.Directory]::CreateDirectory($destination)
$sheet = [System.Drawing.Bitmap]::new($sourcePath)
# Authored cell boundaries exclude neighbouring artwork. The source already has
# transparency: retain its RGB and alpha, including soft highlights and glows.
$cells = [ordered]@{
    DailyRewards = @(30, 65, 429, 380)
    Shop = @(459, 85, 415, 360)
    Sync = @(875, 78, 390, 374)
    PreviousLevel = @(1265, 115, 230, 325)
    NextLevel = @(1500, 115, 240, 325)
    Settings = @(30, 475, 360, 355)
    Hint = @(390, 440, 280, 390)
    Skip = @(685, 525, 300, 285)
    Gleams = @(995, 490, 388, 335)
    StarterBlueSphere = @(1383, 475, 391, 355)
}
$manifest = [ordered]@{}
foreach ($entry in $cells.GetEnumerator()) {
    $v = $entry.Value
    $cell = $sheet.Clone([System.Drawing.Rectangle]::new($v[0], $v[1], $v[2], $v[3]), [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $minX=$cell.Width; $minY=$cell.Height; $maxX=-1; $maxY=-1
    for ($y=0; $y -lt $cell.Height; $y++) {
        for ($x=0; $x -lt $cell.Width; $x++) {
            if ($cell.GetPixel($x,$y).A -ge 8) {
                $minX=[Math]::Min($minX,$x); $maxX=[Math]::Max($maxX,$x)
                $minY=[Math]::Min($minY,$y); $maxY=[Math]::Max($maxY,$y)
            }
        }
    }
    # Bounding threshold ignores virtually invisible stray pixels only when
    # measuring bounds. Pixels inside those bounds are never recoloured/keyed.
    $bounds=[System.Drawing.Rectangle]::new($minX,$minY,$maxX-$minX+1,$maxY-$minY+1)
    $ratio=448.0/[Math]::Max($bounds.Width,$bounds.Height)
    $w=[int][Math]::Round($bounds.Width*$ratio); $h=[int][Math]::Round($bounds.Height*$ratio)
    $output=[System.Drawing.Bitmap]::new(512,512,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics=[System.Drawing.Graphics]::FromImage($output)
    $graphics.CompositingMode=[System.Drawing.Drawing2D.CompositingMode]::SourceCopy
    $graphics.InterpolationMode=[System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.PixelOffsetMode=[System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $target=[System.Drawing.Rectangle]::new([int]((512-$w)/2),[int]((512-$h)/2),$w,$h)
    $graphics.DrawImage($cell,$target,$bounds,[System.Drawing.GraphicsUnit]::Pixel)
    $output.Save((Join-Path $destination ($entry.Key+'.png')),[System.Drawing.Imaging.ImageFormat]::Png)
    $manifest[$entry.Key]=@{file=$entry.Key+'.png'; sourceCell=$v; contentBounds=@($minX,$minY,$bounds.Width,$bounds.Height); size=512; padding=32; assetId=$null}
    $graphics.Dispose(); $output.Dispose(); $cell.Dispose()
}
$sheet.Dispose()
$manifest | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $destination 'manifest.json') -Encoding UTF8
Write-Output 'Extracted 10 transparent 512x512 icons with 32px minimum padding.'
