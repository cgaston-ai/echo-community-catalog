$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$width = 1920
$height = 1080
$bmp = New-Object System.Drawing.Bitmap($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

function Brush([string]$Hex) { New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml($Hex)) }
function Pen([string]$Hex, [int]$Width = 1) {
    $color = [System.Drawing.ColorTranslator]::FromHtml($Hex)
    [System.Drawing.Pen]::new($color, $Width)
}
function Font([string]$Name, [float]$Size, [System.Drawing.FontStyle]$Style = [System.Drawing.FontStyle]::Regular) {
    New-Object System.Drawing.Font($Name, $Size, $Style)
}
function RoundRect([System.Drawing.Graphics]$Graphics, [System.Drawing.Brush]$Brush, [int]$X, [int]$Y, [int]$W, [int]$H, [int]$R) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $R * 2
    $path.AddArc($X, $Y, $d, $d, 180, 90)
    $path.AddArc($X + $W - $d, $Y, $d, $d, 270, 90)
    $path.AddArc($X + $W - $d, $Y + $H - $d, $d, $d, 90, 90)
    $path.AddArc($X, $Y + $H - $d, $d, $d, 180, 90)
    $path.CloseFigure()
    $Graphics.FillPath($Brush, $path)
    $path.Dispose()
}

$bg = Brush("#111217")
$g.Clear([System.Drawing.ColorTranslator]::FromHtml("#111217"))

# Navigation rail
$rail = Brush("#17181F")
$g.FillRectangle($rail, 0, 0, 104, $height)
$accent = Brush("#8DE1FA")
$logoBg = Brush("#20212A")
RoundRect $g $logoBg 20 24 64 64 18
$g.FillEllipse($accent, 39, 43, 26, 26)
$g.FillEllipse((Brush("#17181F")), 47, 51, 10, 10)

$muted = Brush("#A7A9B5")
$white = Brush("#F7F7FA")
$navSelected = Brush("#242A36")
$navAccent = Brush("#79CFF5")
RoundRect $g $navSelected 16 128 72 72 22
$g.FillEllipse($navAccent, 39, 151, 26, 26)
RoundRect $g (Brush("#17181F")) 40 158 12 12 6
$g.DrawEllipse([System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml("#B8BBC7"), 3), 38, 220, 28, 28)
$g.FillRectangle($muted, 39, 291, 26, 5)
$g.FillRectangle($muted, 39, 301, 26, 5)
$g.FillRectangle($muted, 39, 311, 26, 5)
$g.FillEllipse($muted, 40, 956, 24, 24)

# Header
$titleFont = Font "Segoe UI" 39 ([System.Drawing.FontStyle]::Bold)
$smallFont = Font "Segoe UI" 18 ([System.Drawing.FontStyle]::Regular)
$cardTitleFont = Font "Segoe UI" 24 ([System.Drawing.FontStyle]::Bold)
$cardTextFont = Font "Segoe UI" 16 ([System.Drawing.FontStyle]::Regular)
$g.DrawString("Good afternoon", $titleFont, $white, 150, 48)
$g.DrawString("Echo", $smallFont, $muted, 150, 98)

# Header controls
RoundRect $g (Brush("#1C1D25")) 1454 48 300 62 31
$g.DrawEllipse([System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml("#79CFF5"), 3), 1474, 68, 22, 22)
$g.DrawString("Discover music", $smallFont, $white, 1510, 68)
RoundRect $g (Brush("#20212A")) 1772 48 92 62 31
$g.DrawString("•••", $cardTextFont, $white, 1798, 66)

# Hero
$hero = Brush("#252B3A")
RoundRect $g $hero 150 148 1620 270 28
$heroAccent = Brush("#4E78A8")
$heroGlow = Brush("#80C7EC")
$g.FillEllipse($heroAccent, 1268, -68, 620, 420)
$g.FillEllipse($heroGlow, 1378, 34, 290, 290)
$g.FillEllipse((Brush("#18243A")), 1470, 74, 110, 110)

$g.DrawString("FOR YOUR MORNING", $smallFont, (Brush("#BFD5EC")), 198, 188)
$g.DrawString("Fresh picks", (Font "Segoe UI" 42 ([System.Drawing.FontStyle]::Bold)), $white, 198, 224)
$g.DrawString("New releases and familiar favorites, curated for you.", $smallFont, (Brush("#D7DCE8")), 198, 286)
RoundRect $g (Brush("#F7F7FA")) 198 338 154 54 27
$g.FillPolygon((Brush("#17181F")), @([System.Drawing.Point]::new(265,351), [System.Drawing.Point]::new(265,378), [System.Drawing.Point]::new(292,365)))
$g.DrawString("Play", $smallFont, (Brush("#17181F")), 214, 351)

# Shelves
$x0 = 150
$cardW = 292
$cardH = 178
$gap = 32
$y1 = 468
$g.DrawString("Recently played", $cardTitleFont, $white, $x0, $y1 - 52)

$colors = @("#B45B6A","#4773A8","#D09A61","#5F8E75","#8C6AA6")
$names = @("Neon Hours","Blue Current","Golden Drive","Quiet Forest","Velvet Sky")
$subs = @("Maya Lane","Afterdark","The Coast","Nova Bloom","Parallel Lines")
for ($i = 0; $i -lt 5; $i++) {
    $x = $x0 + $i * ($cardW + $gap)
    $card = Brush($colors[$i])
    RoundRect $g $card $x $y1 $cardW $cardH 20
    $g.FillEllipse((Brush("#FFFFFF22")), ($x + 144), ($y1 + 20), 118, 118)
    $g.FillEllipse((Brush("#11121755")), ($x + 188), ($y1 + 66), 86, 86)
    $g.DrawString([char]0x266B, (Font "Segoe UI" 58 ([System.Drawing.FontStyle]::Regular)), (Brush("#FFFFFFCC")), ($x + 32), ($y1 + 48))
    $g.DrawString($names[$i], $cardTitleFont, $white, $x, ($y1 + $cardH + 18))
    $g.DrawString($subs[$i], $cardTextFont, $muted, $x, ($y1 + $cardH + 52))
}

$y2 = 780
$g.DrawString("Made for you", $cardTitleFont, $white, $x0, $y2 - 52)
$mixColors = @("#2C3A62","#5A3F72","#314F51","#74503D","#3C5870")
$mixNames = @("Daily Mix 1","Daily Mix 2","Focus Flow","Indie Finds","Discover Weekly")
for ($i = 0; $i -lt 5; $i++) {
    $x = $x0 + $i * ($cardW + $gap)
    RoundRect $g (Brush($mixColors[$i])) $x $y2 $cardW 150 18
    $g.FillEllipse((Brush("#FFFFFF18")), ($x + 156), ($y2 + 12), 118, 118)
    $g.DrawString([char]0x25B6, (Font "Segoe UI" 34 ([System.Drawing.FontStyle]::Regular)), (Brush("#FFFFFFDD")), ($x + 35), ($y2 + 58))
    $g.DrawString($mixNames[$i], $cardTitleFont, $white, $x, ($y2 + $cardH - 8))
}

# Mini player
$player = Brush("#22232B")
$g.FillRectangle($player, 104, 966, 1816, 114)
$g.DrawLine([System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml("#343640"), 1), 104, 966, 1920, 966)
RoundRect $g (Brush("#5A78A8")) 132 986 74 74 16
$g.FillEllipse((Brush("#FFFFFF22")), 168, 1002, 26, 26)
$g.DrawString("Blue Current", $cardTitleFont, $white, 226, 984)
$g.DrawString("Afterdark", $cardTextFont, $muted, 226, 1022)

$controlsX = 930
$g.DrawString([char]0x23EE, (Font "Segoe UI" 24 ([System.Drawing.FontStyle]::Regular)), $muted, $controlsX, 1018)
$g.FillEllipse($white, 1010, 997, 62, 62)
$g.FillPolygon((Brush("#17181F")), @([System.Drawing.Point]::new(1034,1014), [System.Drawing.Point]::new(1034,1042), [System.Drawing.Point]::new(1056,1028)))
$g.DrawString([char]0x23ED, (Font "Segoe UI" 24 ([System.Drawing.FontStyle]::Regular)), $muted, 1094, 1018)
$g.DrawString([char]0x266A, (Font "Segoe UI" 20 ([System.Drawing.FontStyle]::Regular)), $muted, 1810, 1018)

$out = Join-Path $PSScriptRoot "Echo-Home-Screen-Fullscreen-1920x1080.png"
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$bmp.Dispose()
Write-Output $out
