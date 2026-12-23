Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$outDir = Join-Path $root "ExpenseTracker\Resources\Assets.xcassets\AppIcon.appiconset"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$width = 1024
$bitmap = [System.Drawing.Bitmap]::new($width, $width, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

$rect = [System.Drawing.Rectangle]::new(0, 0, $width, $width)
$startColor = [System.Drawing.Color]::FromArgb(15, 118, 110)
$endColor = [System.Drawing.Color]::FromArgb(20, 184, 166)
$gradient = [System.Drawing.Drawing2D.LinearGradientBrush]::new($rect, $startColor, $endColor, 45.0)
$graphics.FillRectangle($gradient, $rect)

$softBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(38, 255, 255, 255))
$graphics.FillEllipse($softBrush, 112, 112, 800, 800)

$graphics.FillEllipse([System.Drawing.Brushes]::White, 212, 212, 600, 600)

$symbol = [string][char]0x20AB
$font = [System.Drawing.Font]::new("Segoe UI", 360, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$textBrush = [System.Drawing.SolidBrush]::new($startColor)
$format = [System.Drawing.StringFormat]::new()
$format.Alignment = [System.Drawing.StringAlignment]::Center
$format.LineAlignment = [System.Drawing.StringAlignment]::Center
$textRect = [System.Drawing.RectangleF]::new(0, 232, 1024, 560)
$graphics.DrawString($symbol, $font, $textBrush, $textRect, $format)

$outFile = Join-Path $outDir "AppIcon.png"
$bitmap.Save($outFile, [System.Drawing.Imaging.ImageFormat]::Png)

$format.Dispose()
$font.Dispose()
$textBrush.Dispose()
$softBrush.Dispose()
$gradient.Dispose()
$graphics.Dispose()
$bitmap.Dispose()
