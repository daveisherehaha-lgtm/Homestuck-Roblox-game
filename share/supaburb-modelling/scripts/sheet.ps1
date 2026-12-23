# sheet.ps1 <dir> <out.png> [cols] [cellW]: tile every gif/png/jpg in <dir> (first frame), each labelled with its file name.
# Name files 1_..., 2_... to set the order. Use it to put comic panels and Studio shots side by side.
param($dir, $out, $cols = 4, $cw = 450)
Add-Type -AssemblyName System.Drawing
$files = Get-ChildItem $dir -Include *.gif, *.png, *.jpg, *.jpeg -Recurse | Where-Object { $_.FullName -ne $out } | Sort-Object Name
$ch = [int]($cw * 0.75)
$rows = [math]::Ceiling($files.Count / $cols)
$bmp = New-Object System.Drawing.Bitmap ($cols * $cw), ($rows * ($ch + 14))
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.Clear([System.Drawing.Color]::White)
$font = New-Object System.Drawing.Font 'Arial', 8
$i = 0
foreach ($f in $files) {
	try { $img = [System.Drawing.Image]::FromFile($f.FullName) } catch { $i++; continue }
	$x = ($i % $cols) * $cw; $y = [math]::Floor($i / $cols) * ($ch + 14)
	$s = [math]::Min($cw / $img.Width, $ch / $img.Height)
	$g.DrawImage($img, $x, $y + 12, [int]($img.Width * $s), [int]($img.Height * $s))
	$g.DrawString($f.BaseName, $font, [System.Drawing.Brushes]::Black, $x, $y)
	$img.Dispose(); $i++
}
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
