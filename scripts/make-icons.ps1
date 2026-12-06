# Sinav Saati PWA ikonlarini uretir (icons/ klasorune PNG).
# Calistirma: powershell -ExecutionPolicy Bypass -File scripts\make-icons.ps1
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$out = Join-Path $root 'icons'
New-Item -ItemType Directory -Force $out | Out-Null

function New-Icon([int]$size, [string]$file, [bool]$maskable) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.Clear([System.Drawing.Color]::Transparent)

  $bg = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 15, 15, 15))
  if ($maskable) {
    $g.FillRectangle($bg, 0, 0, $size, $size)
    $scale = 0.62   # guvenli alan icinde kal
  } else {
    $r = [int]($size * 0.22)
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddArc(0, 0, 2*$r, 2*$r, 180, 90)
    $path.AddArc($size-2*$r-1, 0, 2*$r, 2*$r, 270, 90)
    $path.AddArc($size-2*$r-1, $size-2*$r-1, 2*$r, 2*$r, 0, 90)
    $path.AddArc(0, $size-2*$r-1, 2*$r, 2*$r, 90, 90)
    $path.CloseFigure()
    $g.FillPath($bg, $path)
    $scale = 0.72
  }

  $c = $size / 2.0
  $rad = $size * $scale / 2.0
  $ringW = [single]($size * 0.055)

  # Ilerleme halkasi: gri iz + yesil yay
  $track = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 50, 50, 50)), $ringW
  $g.DrawEllipse($track, [single]($c-$rad), [single]($c-$rad), [single](2*$rad), [single](2*$rad))
  $arc = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 76, 175, 80)), $ringW
  $arc.StartCap = 'Round'; $arc.EndCap = 'Round'
  $g.DrawArc($arc, [single]($c-$rad), [single]($c-$rad), [single](2*$rad), [single](2*$rad), -90, 250)

  # Akrep ve yelkovan
  $hand = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 240, 240, 240)), ([single]($size * 0.05))
  $hand.StartCap = 'Round'; $hand.EndCap = 'Round'
  $g.DrawLine($hand, [single]$c, [single]$c, [single]$c, [single]($c - $rad*0.62))
  $g.DrawLine($hand, [single]$c, [single]$c, [single]($c + $rad*0.45), [single]$c)
  $dot = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 240, 240, 240))
  $d = $size * 0.07
  $g.FillEllipse($dot, [single]($c-$d/2), [single]($c-$d/2), [single]$d, [single]$d)

  $g.Dispose()
  $bmp.Save((Join-Path $out $file), [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
}

New-Icon 192 'icon-192.png' $false
New-Icon 512 'icon-512.png' $false
New-Icon 512 'maskable-512.png' $true
New-Icon 180 'apple-touch-icon.png' $true
Write-Output "Ikonlar uretildi: $out"
