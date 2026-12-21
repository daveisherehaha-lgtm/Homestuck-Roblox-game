# zoom.ps1 <panel> <x> <y> <w> <h> <scale> <out.png>: crop a region of a comic panel and blow it up with hard pixels,
# to measure a character (heights, widths, where the eyes and buttons sit) or read a small detail.
param($src, [int]$x, [int]$y, [int]$w, [int]$h, [int]$k, $out)
Add-Type -AssemblyName System.Drawing
$i = [System.Drawing.Image]::FromFile($src)
$b = New-Object System.Drawing.Bitmap ($w * $k), ($h * $k)
$g = [System.Drawing.Graphics]::FromImage($b)
$g.InterpolationMode = 'NearestNeighbor'
$g.DrawImage($i, (New-Object System.Drawing.Rectangle 0, 0, ($w * $k), ($h * $k)), (New-Object System.Drawing.Rectangle $x, $y, $w, $h), 'Pixel')
$b.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $b.Dispose(); $i.Dispose()
