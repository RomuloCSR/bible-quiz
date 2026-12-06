# Bible Quiz - apps 1.0: testes por script (rode depois de montar os 3 apps).
#  1. Teste do sorteio e do fluxo da tela (teste-sorteio.html no Edge headless).
#  2. Capturas no Edge (WebView do Edge): celular 412x915 (Android) e PC 1360x768.
#  3. App Windows de verdade: abre o BibleQuiz.exe do zip, tira o print de cada tela e testa "Recommend the app".
#  4. Palavras proibidas e "PIX" no app, nos pacotes e no RELEASES.md = 0.
# Saida: _capturas\ e _capturas\resultado-testes.txt
# Uso: powershell -ExecutionPolicy Bypass -File app\ferramentas\testes.ps1
$ErrorActionPreference = 'Continue'
$app   = Split-Path -Parent $PSScriptRoot
$raiz  = Split-Path -Parent $app
$out   = Join-Path $raiz '_capturas'
New-Item -ItemType Directory -Force $out | Out-Null
$edge  = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
$perfil = Join-Path $env:TEMP 'biblequiz-edge-perfil'
$moldura = 'file:///' + ((Join-Path $PSScriptRoot 'moldura-celular.html') -replace '\\', '/')
$base  = 'file:///' + ((Join-Path $app 'ui\index.html') -replace '\\', '/')
$log = New-Object Collections.Generic.List[string]
function L($s) { $log.Add($s); $s }

# ---------- 1. Sorteio e fluxo ----------
$teste = 'file:///' + ((Join-Path $PSScriptRoot 'teste-sorteio.html') -replace '\\', '/')
$dom = Join-Path $env:TEMP 'biblequiz-teste-dom.txt'
Start-Process -FilePath $edge -Wait -NoNewWindow -RedirectStandardOutput $dom -ArgumentList `
  '--headless', '--disable-gpu', '--allow-file-access-from-files', "--user-data-dir=`"$perfil-teste`"", '--virtual-time-budget=8000', '--dump-dom', $teste
$texto = [IO.File]::ReadAllText($dom, [Text.Encoding]::UTF8)
if ($texto -match '(?s)<pre id="r">(.*?)</pre>') { $res = $Matches[1] } else { $res = 'FALHOU: sem resultado' }
$res = $res -replace '&lt;','<' -replace '&gt;','>' -replace '&amp;','&'
[IO.File]::WriteAllText((Join-Path $out 'teste-sorteio.txt'), $res, (New-Object Text.UTF8Encoding $false))
$linhaRes = ($res -split "`n" | Where-Object { $_ -like 'RESULTADO*' }) -join ''
$nOk = ([regex]::Matches($res, '(?m)^OK ')).Count; $nF = ([regex]::Matches($res, '(?m)^FALHA')).Count
L "1. Sorteio e fluxo da tela: $nOk OK, $nF falhas -> $linhaRes"

# ---------- 2. Capturas no Edge ----------
$telas = [ordered]@{
  '01-inicio'          = '?tema=claro#inicio'
  '02-por-livro'       = '?tema=claro#livros'
  '03-pergunta'        = '?tema=claro&q=MAT-002#quiz/livro-40'
  '04-dica-aberta'     = '?tema=claro&q=MAT-002&dica=1#quiz/livro-40'
  '05-resposta-certa'  = '?tema=claro&q=MAT-002&resp=certa#quiz/livro-40'
  '06-resposta-errada' = '?tema=claro&q=GEN-001&resp=errada#quiz/geral'
  '07-placar-final'    = '?tema=claro&fim=24#quiz/livro-40'
  '08-escuro-pergunta' = '?tema=escuro&q=REV-001#quiz/nt'
  '09-escuro-errada'   = '?tema=escuro&q=REV-001&resp=errada#quiz/nt'
  '10-sobre'           = '?tema=claro&sobre=1#inicio'
  '11-sobre-escuro'    = '?tema=escuro&sobre=1#inicio'
  '12-desafio-livro'   = '?tema=claro&fim=6#quiz/livro-64'
  '13-por-livro-feitos' = '?tema=claro&feitos=1:27,8:12,40:24,64:6,65:5#livros'
  '14-recomendar-copiado' = '?tema=claro&indicar=1#inicio'
}
foreach ($cor in 'padrao','azul','vinho','verde') {
  foreach ($modo in 'claro','escuro') { $telas["15-cor-$cor-$modo"] = "?tema=$modo&cor=$cor#inicio" }
}
foreach ($t in $telas.Keys) {
  foreach ($tam in 'celular','pc') {
    $url = $base + $telas[$t]
    if ($tam -eq 'celular') { $url = $moldura + '?' + [uri]::EscapeDataString($url); $jan = '412,915' } else { $jan = '1360,768' }
    $png = Join-Path $out "edge-$t-$tam.png"
    & $edge --headless --disable-gpu --hide-scrollbars --user-data-dir="$perfil" --allow-file-access-from-files `
      --virtual-time-budget=3000 "--window-size=$jan" "--screenshot=$png" $url 2>$null | Out-Null
    Start-Sleep -Milliseconds 300
  }
}
$n = (Get-ChildItem $out -Filter 'edge-*.png').Count
L "2. Capturas Edge (celular 412x915 e PC 1360x768): $n arquivos"

# ---------- 3. App Windows de verdade ----------
$zip = Join-Path $raiz 'releases-1.0\BibleQuiz-Windows.zip'
$tmp = Join-Path $env:TEMP 'biblequiz-win-teste'
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
Expand-Archive $zip $tmp
$exe = Join-Path $tmp 'BibleQuiz\BibleQuiz.exe'
$cap = Join-Path $app 'windows\capturar-janela.ps1'
$win = [ordered]@{
  'windows-01-inicio'      = '?tema=claro#inicio'
  'windows-02-por-livro'   = '?tema=claro#livros'
  'windows-03-pergunta'    = '?tema=claro&q=MAT-002#quiz/livro-40'
  'windows-04-dica-aberta' = '?tema=claro&q=MAT-002&dica=1#quiz/livro-40'
  'windows-05-certa'       = '?tema=claro&q=MAT-002&resp=certa#quiz/livro-40'
  'windows-06-errada'      = '?tema=claro&q=GEN-001&resp=errada#quiz/geral'
  'windows-07-placar-final' = '?tema=claro&fim=24#quiz/livro-40'
  'windows-08-escuro'      = '?tema=escuro&q=REV-001#quiz/nt'
  'windows-09-cor-vinho'   = '?tema=claro&cor=vinho#inicio'
  'windows-10-sobre'       = '?tema=claro&sobre=1#inicio'
  'windows-11-abrir-normal' = ''
}
foreach ($k in $win.Keys) {
  $r = & powershell -ExecutionPolicy Bypass -File $cap $exe (Join-Path $out "$k.png") $win[$k]
  L "3. $k : $($r -join ' | ')"
}
$ind = & powershell -ExecutionPolicy Bypass -File (Join-Path $app 'windows\testar-indicar.ps1') $exe
L "3. Recommend the app no Windows: $($ind -join ' | ')"

# ---------- 4. Palavras proibidas ----------
# Tudo o que aparece na tela e nos pacotes (o texto biblico e conferido a parte: so informacao).
# ("child" sem hifen antes: assim ":first-child" do CSS e "appendChild"/".children" do JS nao contam; "PIX" so a palavra inteira)
$proibidas = 'World English', '(?<![-\w.])child(ren)?\b', '\bkids?\b', 'crian', 'youtube', 'adsense', '\bPIX\b'
$arquivos = @(Get-ChildItem (Join-Path $app 'ui') -Recurse -File | Where-Object { $_.Name -ne 'perguntas.js' -and $_.Extension -ne '.png' })
$arquivos += Get-ChildItem (Join-Path $app 'android\app\src') -Recurse -File -Include *.kt, *.xml
$arquivos += Get-ChildItem (Join-Path $app 'windows\src\app.cpp'), (Join-Path $app 'linux\src\app_linux.c')
$arquivos += Get-ChildItem (Join-Path $app 'linux') -File -Filter *.sh
$arquivos += Get-ChildItem (Join-Path $app 'windows') -File -Filter *.ps1
$arquivos += Get-ChildItem (Join-Path $raiz 'releases-1.0\RELEASES.md') -ErrorAction SilentlyContinue
$arquivos += Get-ChildItem (Join-Path $tmp 'BibleQuiz\README.txt')
$achou = 0
foreach ($f in $arquivos) {
  $txt = [IO.File]::ReadAllText($f.FullName, [Text.Encoding]::UTF8)
  if ($f.Name -eq 'RELEASES.md') { $txt = ($txt -split '(?m)^#### ' | Select-Object -Skip 0) -join '' }
  foreach ($p in $proibidas) {
    $m = [regex]::Matches($txt, $p, 'IgnoreCase')
    if ($m.Count) { $achou += $m.Count; L "   PROIBIDA '$p' x$($m.Count) em $($f.FullName)" }
  }
}
L "4. Palavras proibidas e PIX nos textos do app, pacotes e releases ($($arquivos.Count) arquivos): $achou"
# Dados das perguntas: perguntas, respostas e licoes (o texto biblico WEB e copiado como esta).
$js = [IO.File]::ReadAllText((Join-Path $app 'ui\dados\perguntas.js'), [Text.Encoding]::UTF8)
$info = foreach ($p in 'World English', 'PIX', 'youtube', '\bkids?\b', '\bchildren\b') { "$p=$([regex]::Matches($js, $p).Count)" }
L "   (perguntas.js, so informacao, inclui o texto biblico: $($info -join ', '))"
[IO.File]::WriteAllText((Join-Path $out 'resultado-testes.txt'), ($log -join "`r`n"), (New-Object Text.UTF8Encoding $false))
