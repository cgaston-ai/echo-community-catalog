$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$width = 1440
$height = 2160
$bmp = New-Object System.Drawing.Bitmap($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit

function Brush([string]$Hex) {
    New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml($Hex))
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

$g.Clear([System.Drawing.ColorTranslator]::FromHtml("#111217"))
$white = Brush("#F7F7FA")
$muted = Brush("#A7A9B5")
$accent = Brush("#79CFF5")
$nav = Brush("#17181F")
$g.FillRectangle($nav, 0, 0, 1440, 170)

# Header
$logo = Brush("#20212A")
RoundRect $g $logo 90 44 82 82 24
$g.FillEllipse($accent, 112, 66, 38, 38)
$g.FillEllipse($nav, 124, 78, 14, 14)
$g.DrawString("Echo", (Font "Segoe UI" 48 ([System.Drawing.FontStyle]::Bold)), $white, 198, 57)
$g.DrawString("Good afternoon", (Font "Segoe UI" 32 ([System.Drawing.FontStyle]::Regular)), $muted, 198, 112)

# Hero
$hero = Brush("#252B3A")
RoundRect $g $hero 90 230 1260 620 42
$g.FillEllipse((Brush("#4773A8")), 900, 90, 680, 680)
$g.FillEllipse((Brush("#A5DCF2")), 1030, 260, 380, 380)
$g.FillEllipse((Brush("#1C2940")), 1130, 360, 180, 180)
$g.DrawString("Fresh picks", (Font "Segoe UI" 76 ([System.Drawing.FontStyle]::Bold)), $white, 150, 390)
$g.DrawString("New releases and familiar favorites,", (Font "Segoe UI" 34 ([System.Drawing.FontStyle]::Regular)), (Brush("#D7DCE8")), 150, 500)
$g.DrawString("curated for you.", (Font "Segoe UI" 34 ([System.Drawing.FontStyle]::Regular)), (Brush("#D7DCE8")), 150, 548)
RoundRect $g $white 150 650 240 82 41
$g.FillPolygon($nav, @([System.Drawing.Point]::new(238,668), [System.Drawing.Point]::new(238,714), [System.Drawing.Point]::new(278,691)))
$g.DrawString("Play", (Font "Segoe UI" 28 ([System.Drawing.FontStyle]::Bold)), $nav, 294, 673)

# Recently played
$g.DrawString("Recently played", (Font "Segoe UI" 44 ([System.Drawing.FontStyle]::Bold)), $white, 90, 930)
$cardColors = @("#B45B6A","#4773A8","#D09A61","#5F8E75","#8C6AA6")
$cardNames = @("Neon Hours","Blue Current","Golden Drive","Quiet Forest","Velvet Sky")
$cardSubs = @("Maya Lane","Afterdark","The Coast","Nova Bloom","Parallel Lines")
$cardW = 230
$cardGap = 28
for ($i = 0; $i -lt 5; $i++) {
    $x = 90 + $i * ($cardW + $cardGap)
    RoundRect $g (Brush($cardColors[$i])) $x 1020 $cardW 300 28
    $g.FillEllipse((Brush("#FFFFFF22")), ($x + 112), 1060, 180, 180)
    $g.DrawString([char]0x266B, (Font "Segoe UI" 72 ([System.Drawing.FontStyle]::Regular)), (Brush("#FFFFFFCC")), ($x + 36), 1120)
    $g.DrawString($cardNames[$i], (Font "Segoe UI" 26 ([System.Drawing.FontStyle]::Bold)), $white, $x, 1338)
    $g.DrawString($cardSubs[$i], (Font "Segoe UI" 22 ([System.Drawing.FontStyle]::Regular)), $muted, $x, 1378)
}

# Made for you
$g.DrawString("Made for you", (Font "Segoe UI" 44 ([System.Drawing.FontStyle]::Bold)), $white, 90, 1450)
$mixColors = @("#2C3A62","#5A3F72","#314F51","#74503D","#3C5870")
$mixNames = @("Daily Mix 1","Daily Mix 2","Focus Flow","Indie Finds","Discover Weekly")
for ($i = 0; $i -lt 5; $i++) {
    $x = 90 + $i * ($cardW + $cardGap)
    RoundRect $g (Brush($mixColors[$i])) $x 1540 $cardW 350 28
    $g.FillEllipse((Brush("#FFFFFF18")), ($x + 120), 1570, 170, 170)
    $g.FillPolygon((Brush("#FFFFFFDD")), @([System.Drawing.Point]::new(($x + 54),1648), [System.Drawing.Point]::new(($x + 54),1704), [System.Drawing.Point]::new(($x + 94),1676)))
    $g.DrawString($mixNames[$i], (Font "Segoe UI" 24 ([System.Drawing.FontStyle]::Bold)), $white, $x, 1910)
}

# Mini player
$g.FillRectangle((Brush("#22232B")), 0, 2010, 1440, 150)
$g.DrawLine([System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml("#343640"), 1), 0, 2010, 1440, 2010)
RoundRect $g (Brush("#4773A8")) 90 2042 86 86 18
$g.DrawString("Blue Current", (Font "Segoe UI" 32 ([System.Drawing.FontStyle]::Bold)), $white, 200, 2040)
$g.DrawString("Afterdark", (Font "Segoe UI" 24 ([System.Drawing.FontStyle]::Regular)), $muted, 200, 2084)
$g.FillEllipse($white, 690, 2040, 82, 82)
$g.FillPolygon($nav, @([System.Drawing.Point]::new(718,2062), [System.Drawing.Point]::new(718,2100), [System.Drawing.Point]::new(748,2081)))

$out = Join-Path $PSScriptRoot "Echo-Home-Screen-Poster-1440x2160.png"
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$bmp.Dispose()
Write-Output $out
