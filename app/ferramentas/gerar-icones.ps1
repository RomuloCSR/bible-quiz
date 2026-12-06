# Bible Quiz - apps 1.0: gera todos os icones a partir do icone do site
# (app\ui\imagens\icone.png, copiado de bible-quiz-site\assets\imagens\icone.png, 256 px).
# Copiado do gerar-icones.ps1 da Biblia Traduzida.
#   Android: mipmap-*dpi\ic_quiz.png, ic_quiz_round.png e ic_quiz_frente.png (icone adaptativo, Android 8+)
#   Windows: windows\src\quiz.ico (16 a 256 px)      Linux: linux\bible-quiz.png (256 px)
# Uso: powershell -ExecutionPolicy Bypass -File app\ferramentas\gerar-icones.ps1
Add-Type -AssemblyName System.Drawing
$app = Split-Path -Parent $PSScriptRoot
$origem = Join-Path $app 'ui\imagens\icone.png'
$res = Join-Path $app 'android\app\src\main\res'
$grande = [Drawing.Image]::FromFile($origem)
$fundo = [Drawing.Color]::FromArgb(255, 0x2C, 0x3E, 0x50)

function Novo([int]$n) {
  $bmp = New-Object Drawing.Bitmap $n, $n, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::HighQuality
  $g.PixelOffsetMode = [Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.Clear([Drawing.Color]::Transparent)
  return @($bmp, $g)
}
function Bytes($bmp) { $ms = New-Object IO.MemoryStream; $bmp.Save($ms, [Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose(); return ,$ms.ToArray() }
function Inteiro([int]$n) { $b, $g = Novo $n; $g.DrawImage($grande, 0, 0, $n, $n); $g.Dispose(); return ,(Bytes $b) }
# Redondo: circulo azul-escuro com o icone um pouco menor dentro
function Redondo([int]$n) {
  $b, $g = Novo $n
  $br = New-Object Drawing.SolidBrush $fundo
  $g.FillEllipse($br, 0, 0, $n - 1, $n - 1); $br.Dispose()
  $m = [int]($n * 0.08); $g.DrawImage($grande, $m, $m, $n - 2 * $m, $n - 2 * $m); $g.Dispose()
  return ,(Bytes $b)
}
# Frente do icone adaptativo: tela de 108 dp com o icone em 76 dp no meio (fundo em themes.xml)
function Frente([int]$n) {
  $b, $g = Novo $n
  $t = [int]($n * 76 / 108); $m = [int](($n - $t) / 2)
  $g.DrawImage($grande, $m, $m, $t, $t); $g.Dispose()
  return ,(Bytes $b)
}

$dens = [ordered]@{ 'mdpi' = 1.0; 'hdpi' = 1.5; 'xhdpi' = 2.0; 'xxhdpi' = 3.0; 'xxxhdpi' = 4.0 }
foreach ($d in $dens.Keys) {
  $pasta = Join-Path $res "mipmap-$d"
  New-Item -ItemType Directory -Force $pasta | Out-Null
  $n = [int](48 * $dens[$d]); $f = [int](108 * $dens[$d])
  [IO.File]::WriteAllBytes((Join-Path $pasta 'ic_quiz.png'), (Inteiro $n))
  [IO.File]::WriteAllBytes((Join-Path $pasta 'ic_quiz_round.png'), (Redondo $n))
  [IO.File]::WriteAllBytes((Join-Path $pasta 'ic_quiz_frente.png'), (Frente $f))
  "mipmap-$d  ${n}px / frente ${f}px"
}
$v26 = Join-Path $res 'mipmap-anydpi-v26'
New-Item -ItemType Directory -Force $v26 | Out-Null
$xml = @"
<?xml version="1.0" encoding="utf-8"?>
<!-- Adaptive icon (Android 8+): dark blue background of the site icon and the icon in the middle. Made by gerar-icones.ps1 -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_quiz_fundo" />
    <foreground android:drawable="@mipmap/ic_quiz_frente" />
</adaptive-icon>
"@
$u = New-Object Text.UTF8Encoding $false
[IO.File]::WriteAllText((Join-Path $v26 'ic_quiz.xml'), $xml.Replace("`r`n", "`n"), $u)
[IO.File]::WriteAllText((Join-Path $v26 'ic_quiz_round.xml'), $xml.Replace("`r`n", "`n"), $u)

# Windows: .ico com imagens PNG dentro
$tamanhos = 16, 24, 32, 48, 64, 128, 256
$imgs = @(); foreach ($t in $tamanhos) { $imgs += ,(Inteiro $t) }
$ico = New-Object IO.MemoryStream
$w = New-Object IO.BinaryWriter $ico
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$tamanhos.Count)
$pos = 6 + 16 * $tamanhos.Count
for ($i = 0; $i -lt $tamanhos.Count; $i++) {
  $t = $tamanhos[$i]; $b = if ($t -ge 256) { 0 } else { $t }
  $w.Write([byte]$b); $w.Write([byte]$b); $w.Write([byte]0); $w.Write([byte]0)
  $w.Write([uint16]1); $w.Write([uint16]32); $w.Write([uint32]$imgs[$i].Length); $w.Write([uint32]$pos)
  $pos += $imgs[$i].Length
}
foreach ($x in $imgs) { $w.Write($x) }
$w.Flush()
$destIco = Join-Path $app 'windows\src\quiz.ico'
[IO.File]::WriteAllBytes($destIco, $ico.ToArray())
"$destIco  $($ico.Length) bytes"

# Linux: 256 px para a janela e o menu (.desktop)
$destPng = Join-Path $app 'linux\bible-quiz.png'
Copy-Item $origem $destPng -Force
"$destPng"
$grande.Dispose()
