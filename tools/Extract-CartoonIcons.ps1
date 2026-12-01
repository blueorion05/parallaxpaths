Add-Type -AssemblyName System.Drawing
$projectRoot = Split-Path $PSScriptRoot -Parent
$sourcePath = Join-Path $projectRoot 'assets/Cute Pastel Sticker Icon Collection.png'
$destination = Join-Path $projectRoot 'assets/ui'
[void][System.IO.Directory]::CreateDirectory($destination)
$sheet = [System.Drawing.Bitmap]::new($sourcePath)
# Authored cell boundaries exclude neighbouring artwork. The source already has
# transparency: retain its RGB and alpha, including soft highlights and glows.
$cells = [ordered]@{
    DailyRewards = @(40, 90, 357, 365)
    Shop = @(402, 85, 361, 365)
    Sync = @(765, 90, 375, 375)
    PreviousLevel = @(1150, 135, 242, 320)
    NextLevel = @(1450, 135, 242, 320)
    Settings = @(35, 490, 320, 330)
    Hint = @(365, 465, 349, 355)
    Skip = @(715, 520, 300, 275)
    IQBrain = @(1020, 505, 362, 290)
    StarterBlueSphere = @(1383, 485, 391, 335)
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
