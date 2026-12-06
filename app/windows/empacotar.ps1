# empacotar.ps1 - gera releases-1.0\BibleQuiz-Windows.zip (pasta BibleQuiz com BibleQuiz.exe,
# WebView2Loader.dll, ui\ e README.txt). A pasta ui\ e copiada de app\ui a cada vez.
# Rode antes o compilar.ps1.
# Uso: powershell -ExecutionPolicy Bypass -File app\windows\empacotar.ps1 [nome-do-zip]

param([string]$Nome = "BibleQuiz-Windows.zip")
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
$raiz  = (Resolve-Path "..\..").Path
$pasta = "build\pacote\BibleQuiz"
$saida = Join-Path $raiz "releases-1.0"
$zip   = Join-Path $saida $Nome

Remove-Item -Recurse -Force "build\pacote" -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $pasta, $saida | Out-Null
Copy-Item "build\BibleQuiz.exe", "kit\WebView2Loader.dll" $pasta
Copy-Item "..\ui" $pasta -Recurse

$leia = @"
Bible Quiz - Wisdom and Knowledge - App for Windows 1.0

To open: double-click BibleQuiz.exe.
No installation needed, and it works without internet.
To carry it on a USB drive: copy this whole folder.

If you see "Windows protected your PC":
click "More info" and then "Run anyway".
This message appears because the app is free and not sold in a store.

Bible text: WEB (public domain, ebible.org)
Open project: https://github.com/RomuloCSR/bible-quiz
Site: https://www.biblialivre.app.br/bible-quiz/
Found an error? Please report it only on GitHub, in the Issues tab.
Voluntary donations to the ministry via PayPal: rocosari@gmail.com
"@
[IO.File]::WriteAllText((Join-Path (Resolve-Path $pasta) "README.txt"), $leia, (New-Object Text.UTF8Encoding($false)))

Remove-Item $zip -ErrorAction SilentlyContinue
Compress-Archive -Path $pasta -DestinationPath $zip
Write-Host "Pronto: $zip ($([math]::Round((Get-Item $zip).Length/1MB,2)) MB)"
(Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
