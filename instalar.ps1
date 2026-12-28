# =====================================================================================================
#  EDITOR TRAIL CAM — instalador e atualizador (beta)            Editor Trail Cam — installer and updater
#
#  Para instalar OU atualizar, cole no PowerShell:         To install OR update, paste into PowerShell:
#     irm https://raw.githubusercontent.com/brazilianwildcats/editor-trail-cam-beta/main/instalar.ps1 | iex
#
#  Instala em C:\Editor Trail Cam (ou noutra unidade que a pessoa escolher; sem administrador). Na atualização, troca só
#  os arquivos do programa: a pasta "Dados do usuário" (câmeras, espécies, preferências, marca) nunca é tocada,
#  e a versão anterior fica guardada em "Versões anteriores".
# =====================================================================================================
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # Invoke-WebRequest fica muito mais rápido sem a barra
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}

$REPO = 'brazilianwildcats/editor-trail-cam-beta'
$URL_VERSAO = "https://raw.githubusercontent.com/$REPO/main/versao.json"
$COMANDO = "irm https://raw.githubusercontent.com/$REPO/main/instalar.ps1 | iex"
$HF_VERSAO = 'hyperframes@0.9.104'

# para testar sem a internet / noutra pasta (uso do autor):
#   $env:ETC_PASTA = pasta de instalação   $env:ETC_ZIP = zip local   $env:ETC_IDIOMA = pt | en | de | es | fr
#   $env:ETC_SEM_PROGRAMAS = 1 (não instala Python/ffmpeg/Node/bibliotecas)   $env:ETC_SEM_PERGUNTAS = 1   $env:ETC_SEM_ATALHOS = 1
#   $env:ETC_IA = 1 | 0 (instala ou não a detecção de animais, sem perguntar; o botão do programa usa 1)   $env:ETC_IA_ZIP = zip local dela
$SEM_PERGUNTAS = [bool]$env:ETC_SEM_PERGUNTAS
$REG = 'HKCU:\Software\Editor Trail Cam'                          # onde ficou instalado (para a atualização achar)
$PASTA_ANTIGA = Join-Path $env:LOCALAPPDATA 'Editor Trail Cam'     # versão 0.1.0 instalava aqui
$ESPACO_GB = 3                                                      # programa + peças prontas + edições

# ----------------------------------------------------------------------------------------------- textos
$script:IDIOMA = 'pt'   # pt | en | de | es | fr
function T([string]$pt, [string]$en, [string]$de = '', [string]$es = '', [string]$fr = '') {
    if ($script:IDIOMA -eq 'en') { return $en }
    if ($script:IDIOMA -eq 'de') { if ($de) { return $de } else { return $en } }
    if ($script:IDIOMA -eq 'es') { if ($es) { return $es } else { return $en } }
    if ($script:IDIOMA -eq 'fr') { if ($fr) { return $fr } else { return $en } }
    return $pt
}
function Linha { Write-Host ('=' * 72) -ForegroundColor DarkYellow }
function Titulo([string]$pt, [string]$en, [string]$de = '', [string]$es = '', [string]$fr = '') { Write-Host ''; Write-Host ('>> ' + (T $pt $en $de $es $fr)) -ForegroundColor Yellow }
function Diz([string]$pt, [string]$en, [string]$de = '', [string]$es = '', [string]$fr = '') { Write-Host ('   ' + (T $pt $en $de $es $fr)) }
function Ok([string]$pt, [string]$en, [string]$de = '', [string]$es = '', [string]$fr = '') { Write-Host ('   OK  ' + (T $pt $en $de $es $fr)) -ForegroundColor Green }
function Aviso([string]$pt, [string]$en, [string]$de = '', [string]$es = '', [string]$fr = '') { Write-Host ('   !   ' + (T $pt $en $de $es $fr)) -ForegroundColor DarkYellow }
function Para([string]$pt, [string]$en, [string]$de = '', [string]$es = '', [string]$fr = '') {
    Write-Host ''; Write-Host ('   X   ' + (T $pt $en $de $es $fr)) -ForegroundColor Red
    Write-Host ''; Write-Host ('   ' + (T 'A instalação parou. Nada do que você já tinha foi apagado. Para tentar de novo, cole o mesmo comando:' 'Installation stopped. Nothing you already had was deleted. To try again, paste the same command:' 'Die Installation wurde angehalten. Nichts, was Sie schon hatten, wurde gelöscht. Um es erneut zu versuchen, fügen Sie denselben Befehl ein:' 'La instalación se detuvo. No se borró nada de lo que ya tenías. Para intentarlo de nuevo, pega el mismo comando:' 'L''installation s''est arrêtée. Rien de ce que vous aviez déjà n''a été supprimé. Pour réessayer, collez la même commande :'))
    Write-Host ('   ' + $COMANDO) -ForegroundColor Cyan
    throw 'parou'
}
function Pergunta([string]$pt, [string]$en, [string]$de = '', [string]$es = '', [string]$fr = '', [bool]$padraoSim = $true) {
    if ($SEM_PERGUNTAS) { return $padraoSim }
    $op = if ($padraoSim) { T '[S/n]' '[Y/n]' '[J/n]' '[S/n]' '[O/n]' } else { T '[s/N]' '[y/N]' '[j/N]' '[s/N]' '[o/N]' }
    $r = Read-Host ('   ' + (T $pt $en $de $es $fr) + ' ' + $op)
    if ([string]::IsNullOrWhiteSpace($r)) { return $padraoSim }
    return $r.Trim().ToLower().StartsWith((T 's' 'y' 'j' 's' 'o'))
}

function AtualizaPath {
    # programas recém-instalados entram no PATH desta janela sem precisar abrir outra
    $m = [Environment]::GetEnvironmentVariable('Path', 'Machine'); $u = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = "$m;$u;$env:LOCALAPPDATA\Microsoft\WinGet\Links"
}
# roda o programa escrevendo DIRETO na janela (sem passar pelo PowerShell): assim a barra de progresso
# do winget/pip fica numa linha só, em vez de virar uma linha nova a cada quadro (/ | \)
function Roda([string]$exe, [string[]]$argumentos) {
    $linha = ($argumentos | ForEach-Object { if ($_ -match '[\s"]') { '"' + ($_ -replace '"', '\"') + '"' } else { $_ } }) -join ' '
    $pr = Start-Process -FilePath $exe -ArgumentList $linha -NoNewWindow -Wait -PassThru
    $pr.ExitCode
}
function Tem([string]$cmd) { [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }
# o Windows só deixa uma instalação (MSI) por vez: com outra em andamento (Windows Update, tentativa anterior),
# o instalador do Node para com o erro 1618. Espera ela terminar (até 15 min) antes de começar.
function OutraInstalacao {
    try { $m = [System.Threading.Mutex]::OpenExisting('Global\_MSIExecute'); $m.Dispose(); $true }
    catch [System.Threading.WaitHandleCannotBeOpenedException] { $false }
    catch { $true }
}
function EsperaOutraInstalacao {
    if (-not (OutraInstalacao)) { return }
    Aviso 'O Windows está terminando outra instalação (talvez uma atualização). Esperando ela acabar…' 'Windows is finishing another installation (maybe an update). Waiting for it to end…' 'Windows schließt gerade eine andere Installation ab (vielleicht ein Update). Warte, bis sie fertig ist…' 'Windows está terminando otra instalación (quizás una actualización). Esperando a que termine…' 'Windows termine une autre installation (peut-être une mise à jour). Attente de la fin…'
    $fim = (Get-Date).AddMinutes(15)
    while ((OutraInstalacao) -and (Get-Date) -lt $fim) { Write-Host '.' -NoNewline; Start-Sleep -Seconds 10 }
    Write-Host ''
}
function InstalaComWinget([string]$id, [string]$nome, [string]$extra = '', [scriptblock]$pronto = { $true }) {
    # o nome da função NÃO pode ser 'Winget': no PowerShell a função vale antes do programa e chamaria a si mesma
    if (-not (Get-Command 'winget.exe' -CommandType Application -ErrorAction SilentlyContinue)) {
        Para "O Windows deste computador não tem o 'winget' (Instalador de Aplicativos), que baixa o $nome. Instale o 'Instalador de Aplicativos' pela Microsoft Store e cole o comando de novo." "This Windows has no 'winget' (App Installer), which downloads $nome. Install 'App Installer' from the Microsoft Store and paste the command again." "Dieses Windows hat kein 'winget' (App-Installer), das $nome herunterlädt. Installieren Sie den 'App-Installer' aus dem Microsoft Store und fügen Sie den Befehl erneut ein." "Este Windows no tiene 'winget' (Instalador de aplicación), que descarga $nome. Instala 'Instalador de aplicación' desde Microsoft Store y pega el comando de nuevo." "Ce Windows n'a pas 'winget' (Programme d'installation d'application), qui télécharge $nome. Installez 'Programme d'installation d'application' depuis le Microsoft Store et collez de nouveau la commande."
    }
    $a = @('install', '--id', $id, '-e', '--source', 'winget', '--accept-package-agreements', '--accept-source-agreements', '--silent')
    if ($extra) { $a += $extra.Split(' ') }
    for ($tentativa = 1; $tentativa -le 3; $tentativa++) {
        EsperaOutraInstalacao
        [void](Roda 'winget.exe' $a)
        AtualizaPath
        if (& $pronto) { return }
        if ($tentativa -lt 3) {
            Aviso "O $nome ainda não ficou pronto. Tentando de novo em 30 segundos ($($tentativa + 1) de 3)…" "$nome is not ready yet. Trying again in 30 seconds ($($tentativa + 1) of 3)…" "$nome ist noch nicht bereit. Neuer Versuch in 30 Sekunden ($($tentativa + 1) von 3)…" "$nome todavía no está listo. Nuevo intento en 30 segundos ($($tentativa + 1) de 3)…" "$nome n'est pas encore prêt. Nouvel essai dans 30 secondes ($($tentativa + 1) sur 3)…"
            Start-Sleep -Seconds 30
        }
    }
}
# pasta de uma instalação que já existe: a anotada no registro (ou a de teste); nenhuma = instalação nova
function PastaInstalada {
    if ($env:ETC_PASTA) { if (Test-Path (Join-Path $env:ETC_PASTA 'versao.json')) { return $env:ETC_PASTA } else { return $null } }
    try { $p = (Get-ItemProperty -Path $REG -Name 'Pasta' -ErrorAction Stop).Pasta } catch { $p = $null }
    if ($p -and (Test-Path (Join-Path $p 'versao.json'))) { return $p }
    return $null
}
# instalação nova (06/12/2026): C:\Editor Trail Cam por padrão; a pessoa pode escolher outra unidade pelo número
function EscolhePasta {
    if ($env:ETC_PASTA) { New-Item -ItemType Directory -Force $env:ETC_PASTA | Out-Null; return $env:ETC_PASTA }
    $uns = @(Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Sort-Object DeviceID)
    $livre = { param($d) [math]::Round($d.FreeSpace / 1GB, 1) }
    $boas = @($uns | Where-Object { (& $livre $_) -ge $ESPACO_GB })
    if (-not $boas) { Para "Nenhuma unidade tem $ESPACO_GB GB livres para o programa. Libere espaço e cole o comando de novo." "No drive has $ESPACO_GB GB free for the program. Free up some space and paste the command again." "Kein Laufwerk hat $ESPACO_GB GB frei für das Programm. Schaffen Sie Platz und fügen Sie den Befehl erneut ein." "Ninguna unidad tiene $ESPACO_GB GB libres para el programa. Libera espacio y pega el comando de nuevo." "Aucun disque n'a $ESPACO_GB Go libres pour le programme. Libérez de l'espace et collez de nouveau la commande." }
    $sug = $boas | Where-Object { $_.DeviceID -eq 'C:' } | Select-Object -First 1
    if (-not $sug) { $sug = $boas | Sort-Object FreeSpace -Descending | Select-Object -First 1 }
    $n = [array]::IndexOf($boas, $sug) + 1
    if ($boas.Count -gt 1 -and -not $SEM_PERGUNTAS) {
        Write-Host ''
        Diz 'Em qual unidade instalar? (espaço livre recomendado: 3 GB)' 'Which drive should it go on? (recommended free space: 3 GB)' 'Auf welchem Laufwerk installieren? (empfohlener freier Speicherplatz: 3 GB)' '¿En qué unidad instalar? (espacio libre recomendado: 3 GB)' 'Sur quel disque installer ? (espace libre recommandé : 3 Go)'
        for ($k = 0; $k -lt $boas.Count; $k++) {
            $d = $boas[$k]; $nome = if ($d.VolumeName) { " ($($d.VolumeName))" } else { '' }
            $marca = if ($d -eq $sug) { T '   <- sugerida' '   <- suggested' '   <- empfohlen' '   <- sugerida' '   <- suggéré' } else { '' }
            Diz "  $($k + 1) = $($d.DeviceID)\Editor Trail Cam$nome · $(& $livre $d) GB livres$marca" "  $($k + 1) = $($d.DeviceID)\Editor Trail Cam$nome · $(& $livre $d) GB free$marca" "  $($k + 1) = $($d.DeviceID)\Editor Trail Cam$nome · $(& $livre $d) GB frei$marca" "  $($k + 1) = $($d.DeviceID)\Editor Trail Cam$nome · $(& $livre $d) GB libres$marca" "  $($k + 1) = $($d.DeviceID)\Editor Trail Cam$nome · $(& $livre $d) Go libres$marca"
        }
        $r = (Read-Host ('   ' + (T "Número da unidade [$n]" "Drive number [$n]" "Laufwerksnummer [$n]" "Número de la unidad [$n]" "Numéro du disque [$n]"))).Trim()
        if ($r -match '^\d+$' -and [int]$r -ge 1 -and [int]$r -le $boas.Count) { $n = [int]$r }
    }
    $pasta = Join-Path ($boas[$n - 1].DeviceID + '\') 'Editor Trail Cam'
    try {   # confere se dá para gravar ali (sem administrador)
        New-Item -ItemType Directory -Force $pasta | Out-Null
        $t = Join-Path $pasta '.teste'; Set-Content -LiteralPath $t -Value 'ok'; Remove-Item -LiteralPath $t -Force
    } catch { Para "Não consegui criar a pasta $pasta. Escolha outra unidade (cole o comando de novo)." "I couldn't create the folder $pasta. Choose another drive (paste the command again)." "Der Ordner $pasta konnte nicht angelegt werden. Wählen Sie ein anderes Laufwerk (fügen Sie den Befehl erneut ein)." "No se pudo crear la carpeta $pasta. Elige otra unidad (pega el comando de nuevo)." "Impossible de créer le dossier $pasta. Choisissez un autre disque (collez de nouveau la commande)." }
    return $pasta
}
# há uma conversão rodando nesta pasta? (17/12/2026: atualizar no meio troca os arquivos que ela está usando)
# A marca fica na pasta do script; o número do processo só vale se a hora em que ele começou também bater.
function ConversaoRodando([string]$pasta) {
    $base = Join-Path $pasta 'Scripts de edição\Edições do programa web'
    if (-not (Test-Path -LiteralPath $base)) { return $false }
    foreach ($d in Get-ChildItem -LiteralPath $base -Directory) {
        $marca = Join-Path $d.FullName 'conversão em andamento (programa web).json'
        if (-not (Test-Path -LiteralPath $marca)) { continue }
        try {
            $m = Get-Content -LiteralPath $marca -Raw -Encoding UTF8 | ConvertFrom-Json
            $p = Get-Process -Id $m.pid -ErrorAction Stop
            $ini = ($p.StartTime.ToUniversalTime() - [datetime]'1970-01-01').TotalSeconds
        } catch { continue }
        if ($m.nasc) { if ([math]::Abs($ini - $m.nasc) -lt 2) { return $true } }
        elseif ($m.t0 -and $ini -ge ($m.t0 - 5) -and $ini -le ($m.t0 + 900)) { return $true }
    }
    return $false
}
function AvisaConversao {
    Write-Host ''
    Aviso 'Há uma conversão em andamento. O programa não foi alterado. Quando o vídeo terminar, rode o atualizador de novo.' 'A conversion is in progress. The program was not changed. When the video is finished, run the updater again.' 'Eine Konvertierung läuft. Das Programm wurde nicht geändert. Wenn das Video fertig ist, starten Sie die Aktualisierung erneut.' 'Hay una conversión en curso. El programa no se cambió. Cuando el video termine, ejecuta el actualizador de nuevo.' 'Une conversion est en cours. Le programme n''a pas été modifié. Quand la vidéo sera terminée, relancez la mise à jour.'
}
function VersaoPy { try { (& py -3.13 --version 2>$null) -join '' } catch { '' } }
# ----- detecção automática de animais (opcional, 28/12/2026): um pacote à parte, na pasta "Programa web\ia", que só é baixado de novo quando muda
function Tamanho([double]$n) {   # sempre o tamanho exato
    $c = [Globalization.CultureInfo]::GetCultureInfo((T 'pt-BR' 'en-US' 'de-DE' 'es-ES' 'fr-FR'))
    return [string]::Format($c, ('{0:N1} ' + (T 'MB' 'MB' 'MB' 'MB' 'Mo') + ', {1:N0} '), ($n / 1000000), $n) + (T 'bytes' 'bytes' 'Bytes' 'bytes' 'octets')
}
function InfoIA($j) {   # só aceita endereço e números no formato certo, do repositório deste programa
    if ($j -and $j.ia -and "$($j.ia.versao)" -match '^\d{1,4}$' -and "$($j.ia.sha256)" -match '^[0-9a-fA-F]{64}$' -and "$($j.ia.bytes)" -match '^\d{1,12}$' -and "$($j.ia.disco)" -match '^\d{1,12}$' `
        -and "$($j.ia.url)".StartsWith("https://github.com/$REPO/releases/download/", [StringComparison]::Ordinal)) { return $j.ia }
    return $null
}
function VersaoIA([string]$pasta) { try { return "$((Get-Content -LiteralPath (Join-Path $pasta 'Programa web\ia\versao.json') -Raw -Encoding UTF8 -ErrorAction Stop | ConvertFrom-Json).versao)" } catch { return '' } }
function QuerIA($ia, [string]$pasta) {   # precisa baixar a detecção?
    if (-not $ia) { return $false }
    $tenho = VersaoIA $pasta
    if ($tenho -eq "$($ia.versao)") { Ok 'detecção de animais já instalada (não baixa de novo)' 'animal detection already installed (no new download)' 'Tiererkennung schon installiert (kein neuer Download)' 'detección de animales ya instalada (no se descarga de nuevo)' 'détection des animaux déjà installée (pas de nouveau téléchargement)'; return $false }
    if ($env:ETC_IA -eq '0') { return $false }
    if ($tenho) { Diz "Saiu uma versão nova da detecção de animais: $(Tamanho $ia.bytes)." "There is a new version of the animal detection: $(Tamanho $ia.bytes)." "Es gibt eine neue Version der Tiererkennung: $(Tamanho $ia.bytes)." "Hay una versión nueva de la detección de animales: $(Tamanho $ia.bytes)." "Une nouvelle version de la détection des animaux est sortie : $(Tamanho $ia.bytes)."; return $true }
    if ($env:ETC_IA -eq '1') { return $true }
    if ($SEM_PERGUNTAS) { return $false }   # nada a mais é baixado sem a pessoa pedir; o programa oferece na tela
    $jaDisseNao = $false; try { $jaDisseNao = (Get-ItemProperty -Path $REG -Name 'IA' -ErrorAction Stop).IA -eq 'nao' } catch {}
    Write-Host ''
    Write-Host ('   ' + (T 'Detecção automática de animais (opcional)' 'Automatic animal detection (optional)' 'Automatische Tiererkennung (optional)' 'Detección automática de animales (opcional)' 'Détection automatique des animaux (facultatif)')) -ForegroundColor Yellow
    Diz 'Uma inteligência artificial olha os vídeos e sugere o trecho em que aparece um animal, uma pessoa ou um veículo. Você confere e ajusta. Ela não diz a espécie.' 'An artificial intelligence looks at the videos and suggests the part where an animal, a person or a vehicle appears. You check and adjust. It does not tell the species.' 'Eine künstliche Intelligenz sieht sich die Videos an und schlägt den Abschnitt vor, in dem ein Tier, eine Person oder ein Fahrzeug zu sehen ist. Sie prüfen und passen an. Die Art nennt sie nicht.' 'Una inteligencia artificial mira los videos y sugiere el tramo en que aparece un animal, una persona o un vehículo. Tú revisas y ajustas. No dice la especie.' 'Une intelligence artificielle regarde les vidéos et suggère le passage où apparaît un animal, une personne ou un véhicule. Vous vérifiez et ajustez. Elle ne dit pas l''espèce.'
    Diz 'Ela roda no seu computador (nenhum vídeo é enviado) e pode errar. Sem ela, o programa funciona igual.' 'It runs on your computer (no video is sent anywhere) and can make mistakes. Without it, the program works just the same.' 'Sie läuft auf Ihrem Computer (kein Video wird gesendet) und kann sich irren. Ohne sie funktioniert das Programm genauso.' 'Funciona en tu equipo (no se envía ningún video) y puede equivocarse. Sin ella, el programa funciona igual.' 'Elle fonctionne sur votre ordinateur (aucune vidéo n''est envoyée) et peut se tromper. Sans elle, le programme marche tout aussi bien.'
    Diz "Download: $(Tamanho $ia.bytes). No disco: $(Tamanho $ia.disco). MegaDetector v6 e ONNX Runtime, da Microsoft (Apache-2.0 e MIT)." "Download: $(Tamanho $ia.bytes). On disk: $(Tamanho $ia.disco). MegaDetector v6 and ONNX Runtime, by Microsoft (Apache-2.0 and MIT)." "Download: $(Tamanho $ia.bytes). Auf der Festplatte: $(Tamanho $ia.disco). MegaDetector v6 und ONNX Runtime von Microsoft (Apache-2.0 und MIT)." "Descarga: $(Tamanho $ia.bytes). En el disco: $(Tamanho $ia.disco). MegaDetector v6 y ONNX Runtime, de Microsoft (Apache-2.0 y MIT)." "Téléchargement : $(Tamanho $ia.bytes). Sur le disque : $(Tamanho $ia.disco). MegaDetector v6 et ONNX Runtime, de Microsoft (Apache-2.0 et MIT)."
    $sim = Pergunta 'Instalar a detecção de animais? Se disser não, dá para instalar depois.' 'Install the animal detection? If you say no, you can install it later.' 'Die Tiererkennung installieren? Wenn nicht, geht es auch später.' '¿Instalar la detección de animales? Si dices que no, se puede instalar después.' 'Installer la détection des animaux ? Si vous répondez non, vous pourrez l''installer plus tard.' (-not $jaDisseNao)
    if (-not $sim -and -not $env:ETC_PASTA) { try { if (-not (Test-Path $REG)) { New-Item -Path $REG -Force | Out-Null }; Set-ItemProperty -Path $REG -Name 'IA' -Value 'nao' } catch {} }
    return $sim
}
# Baixa, confere e troca a pasta "ia" inteira de uma vez. Se algo falhar, o programa continua instalado e a detecção antiga (se houver) fica como estava.
function InstalaIA($ia, [string]$pasta) {
    $tmp = Join-Path $env:TEMP ('editor-trail-cam-ia-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    $web = Join-Path $pasta 'Programa web'; $destino = Join-Path $web 'ia'; $novo = Join-Path $web 'ia.novo'; $velho = Join-Path $web 'ia.velho'
    try {
        if ((Test-Path -LiteralPath $velho) -and -not (Test-Path -LiteralPath $destino)) { Rename-Item -LiteralPath $velho -NewName 'ia' }   # faltou energia bem na troca: a antiga volta primeiro
        New-Item -ItemType Directory -Force $tmp | Out-Null
        $zip = Join-Path $tmp 'ia.zip'
        if ($env:ETC_IA_ZIP) { Copy-Item -LiteralPath $env:ETC_IA_ZIP $zip }
        else {
            Diz "Baixando a detecção de animais ($(Tamanho $ia.bytes))…" "Downloading the animal detection ($(Tamanho $ia.bytes))…" "Die Tiererkennung wird heruntergeladen ($(Tamanho $ia.bytes))…" "Descargando la detección de animales ($(Tamanho $ia.bytes))…" "Téléchargement de la détection des animaux ($(Tamanho $ia.bytes))…"
            $curl = Join-Path $env:SystemRoot 'System32\curl.exe'; $feito = $false   # mostra o andamento; Windows antigo não tem
            if (Test-Path $curl) { $feito = (Roda $curl @('-L', '--fail', '--proto', '=https', '--retry', '3', '-#', '-o', $zip, "$($ia.url)")) -eq 0 }
            if (-not $feito) { Invoke-WebRequest $ia.url -OutFile $zip -UseBasicParsing }
        }
        if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne "$($ia.sha256)") { throw (T 'o arquivo baixado não confere com a impressão digital publicada' 'the downloaded file does not match the published fingerprint' 'die heruntergeladene Datei stimmt nicht mit dem veröffentlichten Fingerabdruck überein' 'el archivo descargado no coincide con la huella digital publicada' 'le fichier téléchargé ne correspond pas à l''empreinte publiée') }
        foreach ($d in $novo, $velho) { if (Test-Path -LiteralPath $d) { Remove-Item -LiteralPath $d -Recurse -Force } }
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [IO.Compression.ZipFile]::ExtractToDirectory($zip, $novo)
        if (Test-Path -LiteralPath $destino) { Rename-Item -LiteralPath $destino -NewName 'ia.velho' }
        try { Rename-Item -LiteralPath $novo -NewName 'ia' } catch { if (Test-Path -LiteralPath $velho) { Rename-Item -LiteralPath $velho -NewName 'ia' }; throw }
        if (-not $env:ETC_PASTA) { Remove-ItemProperty -Path $REG -Name 'IA' -ErrorAction SilentlyContinue }
        Ok 'detecção de animais instalada e conferida' 'animal detection installed and checked' 'Tiererkennung installiert und geprüft' 'detección de animales instalada y comprobada' 'détection des animaux installée et vérifiée'
    } catch {
        Aviso "A detecção de animais não foi instalada: $($_.Exception.Message)" "The animal detection was not installed: $($_.Exception.Message)" "Die Tiererkennung wurde nicht installiert: $($_.Exception.Message)" "La detección de animales no se instaló: $($_.Exception.Message)" "La détection des animaux n'a pas été installée : $($_.Exception.Message)"
        Diz 'O programa funciona sem ela. Para tentar de novo, use o botão "Instalar a detecção" ao abrir uma pasta no programa.' 'The program works without it. To try again, use the "Install detection" button after opening a folder in the program.' 'Das Programm funktioniert auch ohne sie. Für einen neuen Versuch die Schaltfläche "Erkennung installieren" nach dem Öffnen eines Ordners im Programm nutzen.' 'El programa funciona sin ella. Para intentarlo de nuevo, usa el botón "Instalar la detección" al abrir una carpeta en el programa.' 'Le programme fonctionne sans elle. Pour réessayer, utilisez le bouton "Installer la détection" après avoir ouvert un dossier dans le programme.'
    }
    $apaga = @($tmp, $novo); if (Test-Path -LiteralPath $destino) { $apaga += $velho }
    foreach ($d in $apaga) { if (Test-Path -LiteralPath $d) { Remove-Item -LiteralPath $d -Recurse -Force -ErrorAction SilentlyContinue } }
}

# ----------------------------------------------------------------------------------------------- 0. idioma
Clear-Host
Linha
Write-Host '   EDITOR TRAIL CAM  ·  beta' -ForegroundColor Yellow
Linha
if ($env:ETC_IDIOMA -in @('pt', 'en', 'de', 'es', 'fr')) { $script:IDIOMA = $env:ETC_IDIOMA }
else {
    Write-Host ''
    Write-Host '   1 = Português'
    Write-Host '   2 = English'
    Write-Host '   3 = Deutsch'
    Write-Host '   4 = Español'
    Write-Host '   5 = Français'
    $r = Read-Host '   Idioma / Language / Sprache / Langue [1]'
    $script:IDIOMA = switch ($r.Trim()) { '2' { 'en' } '3' { 'de' } '4' { 'es' } '5' { 'fr' } default { 'pt' } }
}

try {
    # ------------------------------------------------------------------------------------------- 1. o que vai acontecer
    $PASTA = PastaInstalada
    if ($PASTA -and (ConversaoRodando $PASTA)) { AvisaConversao; return }
    # atualização que parou no meio (16/12/2026): a marca fica até o fim; enquanto existir, a cópia já guardada não é trocada
    $interrompida = [bool]($PASTA -and (Test-Path (Join-Path $PASTA 'atualizacao-em-andamento.txt')))
    $atual = if ($PASTA) { (Get-Content (Join-Path $PASTA 'versao.json') -Raw -Encoding UTF8 | ConvertFrom-Json).versao } else { $null }
    if ($env:ETC_ZIP) {
        $nova = $null; $ia = $null
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        try { $z = [IO.Compression.ZipFile]::OpenRead($env:ETC_ZIP); $r = New-Object IO.StreamReader($z.GetEntry('versao.json').Open(), [Text.Encoding]::UTF8); $ia = InfoIA ($r.ReadToEnd() | ConvertFrom-Json); $r.Dispose() } catch {} finally { if ($z) { $z.Dispose() } }
    }
    else {
        try { $nova = Invoke-RestMethod $URL_VERSAO -UseBasicParsing }
        catch { Para 'Não consegui falar com o GitHub. Confira a internet e tente de novo.' "I couldn't reach GitHub. Check the internet connection and try again." 'GitHub ist nicht erreichbar. Prüfen Sie die Internetverbindung und versuchen Sie es erneut.' 'No se pudo conectar con GitHub. Revisa la conexión a internet e inténtalo de nuevo.' 'Impossible de joindre GitHub. Vérifiez la connexion internet et réessayez.' }
    }
    if ($nova) { $ia = InfoIA $nova }
    Write-Host ''
    if ($atual) {
        Diz "Editor Trail Cam já instalado nesta pasta (versão $atual):" "Editor Trail Cam is already installed in this folder (version $atual):" "Editor Trail Cam ist in diesem Ordner schon installiert (Version $atual):" "Editor Trail Cam ya está instalado en esta carpeta (versión $atual):" "Editor Trail Cam est déjà installé dans ce dossier (version $atual) :"
        Diz "   $PASTA" "   $PASTA" "   $PASTA" "   $PASTA" "   $PASTA"
        if ($nova) {
            Diz "Versão no GitHub: $($nova.versao)  ($($nova.data))" "Version on GitHub: $($nova.versao)  ($($nova.data))" "Version auf GitHub: $($nova.versao)  ($($nova.data))" "Versión en GitHub: $($nova.versao)  ($($nova.data))" "Version sur GitHub : $($nova.versao)  ($($nova.data))"
            Write-Host ''
            Write-Host ('   ' + (T 'O que mudou:' "What's new:" 'Was ist neu:' 'Qué cambió:' 'Ce qui a changé :')) -ForegroundColor Yellow
            Write-Host ('   ' + (T $nova.novidades.pt $nova.novidades.en $nova.novidades.de $nova.novidades.es $nova.novidades.fr))
            if ($nova.versao -eq $atual -and -not $interrompida -and $env:ETC_IA -eq '1') {   # botão "Instalar a detecção": o programa já está em dia
                if (QuerIA $ia $PASTA) { InstalaIA $ia $PASTA }
                return
            }
            if ($nova.versao -eq $atual -and -not $interrompida -and -not (Pergunta 'Você já tem esta versão. Instalar de novo mesmo assim (conserta arquivos faltando)?' 'You already have this version. Install it again anyway (repairs missing files)?' 'Sie haben diese Version schon. Trotzdem neu installieren (repariert fehlende Dateien)?' 'Ya tienes esta versión. ¿Instalarla de nuevo de todos modos (repara archivos que falten)?' 'Vous avez déjà cette version. L''installer quand même de nouveau (répare les fichiers manquants) ?' $false)) {
                if (QuerIA $ia $PASTA) { InstalaIA $ia $PASTA; return }
                Write-Host ''; Ok 'Nada a fazer: o programa já está na versão mais nova.' 'Nothing to do: the program is already up to date.' 'Nichts zu tun: Das Programm ist schon auf dem neuesten Stand.' 'Nada que hacer: el programa ya está en la versión más nueva.' 'Rien à faire : le programme est déjà à jour.'
                return
            }
        }
        Write-Host ''
        Diz 'Seus dados ficam como estão: câmeras, espécies, preferências, visual e marca do canal (pasta "Dados do usuário").' 'Your data stays as it is: cameras, species, preferences, look and channel branding ("Dados do usuário" folder).' 'Ihre Daten bleiben, wie sie sind: Kameras, Arten, Einstellungen, Aussehen und Kanal-Branding (Ordner "Dados do usuário").' 'Tus datos quedan como están: cámaras, especies, preferencias, aspecto y marca del canal (carpeta "Dados do usuário").' 'Vos données restent telles quelles : caméras, espèces, préférences, style et marque de la chaîne (dossier "Dados do usuário").'
    } else {
        Diz 'Este instalador vai preparar o Editor Trail Cam neste computador. Ele explica cada passo.' 'This installer will set up Editor Trail Cam on this computer. It explains every step.' 'Dieses Installationsprogramm richtet Editor Trail Cam auf diesem Computer ein. Es erklärt jeden Schritt.' 'Este instalador va a preparar Editor Trail Cam en este equipo. Explica cada paso.' 'Cet installateur va préparer Editor Trail Cam sur cet ordinateur. Il explique chaque étape.'
        if ($nova) { Diz "Versão: $($nova.versao)  ($($nova.data))" "Version: $($nova.versao)  ($($nova.data))" "Version: $($nova.versao)  ($($nova.data))" "Versión: $($nova.versao)  ($($nova.data))" "Version : $($nova.versao)  ($($nova.data))" }
        $PASTA = EscolhePasta
        Diz "Pasta do programa: $PASTA" "Program folder: $PASTA" "Programmordner: $PASTA" "Carpeta del programa: $PASTA" "Dossier du programme : $PASTA"
    }
    Write-Host ''
    Diz 'O que pode ser baixado (só o que faltar; tudo gratuito, das páginas oficiais):' 'What may be downloaded (only what is missing; all free, from the official sources):' 'Was heruntergeladen werden kann (nur was fehlt; alles kostenlos, aus den offiziellen Quellen):' 'Lo que se puede descargar (solo lo que falte; todo gratuito, de las páginas oficiales):' 'Ce qui peut être téléchargé (seulement ce qui manque ; tout est gratuit, depuis les pages officielles) :'
    Diz '  • Python 3.13 ............ a linguagem em que o programa é escrito (29,9 MB)' '  • Python 3.13 ............ the language the program is written in (29.9 MB)' '  • Python 3.13 ............ die Sprache, in der das Programm geschrieben ist (29,9 MB)' '  • Python 3.13 ............ el lenguaje en que está escrito el programa (29,9 MB)' '  • Python 3.13 ............ le langage dans lequel le programme est écrit (29,9 Mo)'
    Diz '  • ffmpeg ................. lê e converte os vídeos (264,3 MB)' '  • ffmpeg ................. reads and converts the videos (264.3 MB)' '  • ffmpeg ................. liest und konvertiert die Videos (264,3 MB)' '  • ffmpeg ................. lee y convierte los videos (264,3 MB)' '  • ffmpeg ................. lit et convertit les vidéos (264,3 Mo)'
    Diz '  • Node.js ................ roda o HyperFrames (36,8 MB)' '  • Node.js ................ runs HyperFrames (36.8 MB)' '  • Node.js ................ startet HyperFrames (36,8 MB)' '  • Node.js ................ hace funcionar HyperFrames (36,8 MB)' '  • Node.js ................ fait fonctionner HyperFrames (36,8 Mo)'
    Diz '  • HyperFrames 0.9.104 .... anima as etiquetas (34,1 MB)' '  • HyperFrames 0.9.104 .... animates the labels (34.1 MB)' '  • HyperFrames 0.9.104 .... animiert die Einblendungen (34,1 MB)' '  • HyperFrames 0.9.104 .... anima las etiquetas (34,1 MB)' '  • HyperFrames 0.9.104 .... anime les étiquettes (34,1 Mo)'
    Diz '  • Bibliotecas Python ..... imagens, leitura da tarja (OCR) e recorte por IA (211,7 MB)' '  • Python libraries ....... images, reading the camera strip (OCR), AI cut-out (211.7 MB)' '  • Python-Bibliotheken .... Bilder, Lesen der Kamera-Infozeile (OCR), KI-Freistellung (211,7 MB)' '  • Bibliotecas de Python .. imágenes, lectura de la franja (OCR) y recorte con IA (211,7 MB)' '  • Bibliothèques Python ... images, lecture du bandeau (OCR) et détourage par IA (211,7 Mo)'
    Diz '  • Chrome do HyperFrames .. desenha as animações (127,9 MB)' "  • HyperFrames' Chrome ..... draws the animations (127.9 MB)" '  • Chrome für HyperFrames . zeichnet die Animationen (127,9 MB)' '  • Chrome de HyperFrames .. dibuja las animaciones (127,9 MB)' '  • Chrome de HyperFrames .. dessine les animations (127,9 Mo)'
    Diz '  • O programa ............. Editor Trail Cam (39,8 MB, 39.754.490 bytes)' '  • The program ............ Editor Trail Cam (39.8 MB, 39,754,490 bytes)' '  • Das Programm ........... Editor Trail Cam (39,8 MB, 39.754.490 Bytes)' '  • El programa ............ Editor Trail Cam (39,8 MB, 39.754.490 bytes)' '  • Le programme ........... Editor Trail Cam (39,8 Mo, 39 754 490 octets)'
    if ($ia -and (VersaoIA $PASTA) -ne "$($ia.versao)") {
        Diz "  • Detecção de animais .... opcional: sugere onde há animal, pessoa ou veículo ($(Tamanho $ia.bytes))" "  • Animal detection ....... optional: suggests where there is an animal, person or vehicle ($(Tamanho $ia.bytes))" "  • Tiererkennung .......... optional: schlägt vor, wo Tier, Person oder Fahrzeug zu sehen ist ($(Tamanho $ia.bytes))" "  • Detección de animales .. opcional: sugiere dónde hay un animal, una persona o un vehículo ($(Tamanho $ia.bytes))" "  • Détection des animaux .. facultatif : suggère où il y a un animal, une personne ou un véhicule ($(Tamanho $ia.bytes))"
    }
    Write-Host ''
    Diz 'Leva de 5 a 20 minutos, conforme a internet. O Windows pode pedir permissão (botão "Sim") para o Node.js.' 'It takes 5 to 20 minutes, depending on the internet. Windows may ask for permission ("Yes") for Node.js.' 'Das dauert 5 bis 20 Minuten, je nach Internet. Windows fragt bei Node.js eventuell nach einer Erlaubnis ("Ja").' 'Tarda de 5 a 20 minutos, según internet. Windows puede pedir permiso (botón "Sí") para Node.js.' 'Cela prend de 5 à 20 minutes, selon internet. Windows peut demander une autorisation (bouton "Oui") pour Node.js.'
    Diz 'Antes de continuar, saiba que:' 'Before you continue, please note:' 'Bevor Sie fortfahren:' 'Antes de continuar, ten en cuenta:' 'Avant de continuer, sachez que :'
    Diz '  • Espaço livre recomendado em disco: 3 GB.' '  • Recommended free disk space: 3 GB.' '  • Empfohlener freier Speicherplatz: 3 GB.' '  • Espacio libre recomendado en el disco: 3 GB.' '  • Espace disque libre recommandé : 3 Go.'
    Diz '  • Ao continuar, você aceita os termos de uso do Python, do ffmpeg e do Node.js (o instalador aceita por você).' '  • By continuing you accept the licence terms of Python, ffmpeg and Node.js (the installer accepts them for you).' '  • Mit dem Fortfahren akzeptieren Sie die Lizenzbedingungen von Python, ffmpeg und Node.js (das Installationsprogramm übernimmt das für Sie).' '  • Al continuar, aceptas las condiciones de uso de Python, ffmpeg y Node.js (el instalador las acepta por ti).' '  • En continuant, vous acceptez les conditions d''utilisation de Python, ffmpeg et Node.js (l''installateur les accepte pour vous).'
    Diz '  • No Windows: atalhos na área de trabalho e no menu Iniciar, e uma anotação no registro com a pasta instalada.' '  • In Windows: shortcuts on the desktop and in the Start menu, and a registry entry with the install folder.' '  • In Windows: Verknüpfungen auf dem Desktop und im Startmenü sowie ein Registrierungseintrag mit dem Installationsordner.' '  • En Windows: accesos directos en el escritorio y en el menú Inicio, y una anotación en el registro con la carpeta instalada.' '  • Dans Windows : des raccourcis sur le bureau et dans le menu Démarrer, et une entrée dans le registre avec le dossier installé.'
    Diz '  • Depois: no 1º recorte de foto por IA o programa baixa mais 178,6 MB (uma vez só).' '  • Later: the first AI photo cut-out downloads another 178.6 MB (only once).' '  • Später: beim ersten KI-Freistellen eines Fotos werden zusätzlich 178,6 MB geladen (nur einmal).' '  • Después: en el 1.º recorte de foto con IA, el programa descarga 178,6 MB más (una sola vez).' '  • Ensuite : au 1er détourage de photo par IA, le programme télécharge encore 178,6 Mo (une seule fois).'
    Diz '  • Seus vídeos ficam no seu computador, o programa não os envia. A internet é usada para baixar peças, buscar espécies no iNaturalist e ver se saiu versão nova (só consulta o GitHub).' '  • Your videos stay on your computer, the program does not upload them. The internet is used to download parts, to search species on iNaturalist and to check for a new version (it only asks GitHub).' '  • Ihre Videos bleiben auf Ihrem Computer, das Programm lädt sie nicht hoch. Das Internet dient zum Herunterladen von Bausteinen, zur Artensuche auf iNaturalist und zur Suche nach einer neuen Version (nur Anfrage an GitHub).' '  • Tus videos quedan en tu equipo, el programa no los envía. Internet se usa para descargar piezas, buscar especies en iNaturalist y ver si salió una versión nueva (solo consulta GitHub).' '  • Vos vidéos restent sur votre ordinateur, le programme ne les envoie pas. Internet sert à télécharger des éléments, à chercher des espèces sur iNaturalist et à voir si une nouvelle version est sortie (il consulte seulement GitHub).'
    Diz '  • Para desinstalar: apague a pasta do programa e os atalhos. Python, ffmpeg e Node.js saem em Configurações > Aplicativos.' '  • To uninstall: delete the program folder and the shortcuts. Python, ffmpeg and Node.js are removed in Settings > Apps.' '  • Deinstallieren: den Programmordner und die Verknüpfungen löschen. Python, ffmpeg und Node.js entfernen Sie unter Einstellungen > Apps.' '  • Para desinstalar: borra la carpeta del programa y los accesos directos. Python, ffmpeg y Node.js se quitan en Configuración > Aplicaciones.' '  • Pour désinstaller : supprimez le dossier du programme et les raccourcis. Python, ffmpeg et Node.js se retirent dans Paramètres > Applications.'
    Write-Host ''
    if (-not (Pergunta 'Continuar?' 'Continue?' 'Fortfahren?' '¿Continuar?' 'Continuer ?')) { Diz 'Cancelado. Nada foi instalado.' 'Cancelled. Nothing was installed.' 'Abgebrochen. Es wurde nichts installiert.' 'Cancelado. No se instaló nada.' 'Annulé. Rien n''a été installé.'; return }
    $querIA = QuerIA $ia $PASTA   # pergunta agora, para o resto correr sem esperar ninguém

    # ------------------------------------------------------------------------------------------- 2. programas de apoio
    AtualizaPath
    if (-not $env:ETC_SEM_PROGRAMAS) {
        Titulo '1/7  Python 3.13 — a linguagem do programa' '1/7  Python 3.13 — the program language' '1/7  Python 3.13 — die Sprache des Programms' '1/7  Python 3.13: el lenguaje del programa' '1/7  Python 3.13 : le langage du programme'
        if (VersaoPy) { Ok "já instalado ($(VersaoPy))" "already installed ($(VersaoPy))" "schon installiert ($(VersaoPy))" "ya instalado ($(VersaoPy))" "déjà installé ($(VersaoPy))" }
        else {
            Diz 'Baixando e instalando o Python 3.13 (python.org)…' 'Downloading and installing Python 3.13 (python.org)…' 'Python 3.13 wird heruntergeladen und installiert (python.org)…' 'Descargando e instalando Python 3.13 (python.org)…' 'Téléchargement et installation de Python 3.13 (python.org)…'
            InstalaComWinget 'Python.Python.3.13' 'Python 3.13' '--scope user' { [bool](VersaoPy) }
            if (-not (VersaoPy)) { Para 'O Python 3.13 não ficou disponível. Feche esta janela, abra outra e cole o comando de novo.' 'Python 3.13 is not available yet. Close this window, open a new one and paste the command again.' 'Python 3.13 ist noch nicht verfügbar. Schließen Sie dieses Fenster, öffnen Sie ein neues und fügen Sie den Befehl erneut ein.' 'Python 3.13 todavía no está disponible. Cierra esta ventana, abre otra y pega el comando de nuevo.' 'Python 3.13 n''est pas encore disponible. Fermez cette fenêtre, ouvrez-en une autre et collez de nouveau la commande.' }
            Ok "instalado ($(VersaoPy))" "installed ($(VersaoPy))" "installiert ($(VersaoPy))" "instalado ($(VersaoPy))" "installé ($(VersaoPy))"
        }

        Titulo '2/7  ffmpeg — lê e converte os vídeos' '2/7  ffmpeg — reads and converts the videos' '2/7  ffmpeg — liest und konvertiert die Videos' '2/7  ffmpeg: lee y convierte los videos' '2/7  ffmpeg : lit et convertit les vidéos'
        if ((Tem 'ffmpeg') -and (Tem 'ffprobe')) { Ok 'já instalado' 'already installed' 'schon installiert' 'ya instalado' 'déjà installé' }
        else {
            Diz 'Baixando e instalando o ffmpeg (gyan.dev)…' 'Downloading and installing ffmpeg (gyan.dev)…' 'ffmpeg wird heruntergeladen und installiert (gyan.dev)…' 'Descargando e instalando ffmpeg (gyan.dev)…' 'Téléchargement et installation de ffmpeg (gyan.dev)…'
            InstalaComWinget 'Gyan.FFmpeg' 'ffmpeg' '' { (Tem 'ffmpeg') -and (Tem 'ffprobe') }
            if (-not (Tem 'ffmpeg')) { Para 'O ffmpeg não ficou disponível. Feche esta janela, abra outra e cole o comando de novo.' 'ffmpeg is not available yet. Close this window, open a new one and paste the command again.' 'ffmpeg ist noch nicht verfügbar. Schließen Sie dieses Fenster, öffnen Sie ein neues und fügen Sie den Befehl erneut ein.' 'ffmpeg todavía no está disponible. Cierra esta ventana, abre otra y pega el comando de nuevo.' 'ffmpeg n''est pas encore disponible. Fermez cette fenêtre, ouvrez-en une autre et collez de nouveau la commande.' }
            Ok 'instalado' 'installed' 'installiert' 'instalado' 'installé'
        }

        Titulo '3/7  Node.js — roda o HyperFrames (animações)' '3/7  Node.js — runs HyperFrames (animations)' '3/7  Node.js — startet HyperFrames (Animationen)' '3/7  Node.js: hace funcionar HyperFrames (animaciones)' '3/7  Node.js : fait fonctionner HyperFrames (animations)'
        $nodeOk = $false
        if (Tem 'node') { $v = (& node --version) -replace '^v', ''; $p = $v.Split('.'); $nodeOk = ([int]$p[0] -gt 22) -or ([int]$p[0] -eq 22 -and [int]$p[1] -ge 19) }
        if ($nodeOk) { Ok "já instalado (v$v)" "already installed (v$v)" "schon installiert (v$v)" "ya instalado (v$v)" "déjà installé (v$v)" }
        else {
            Diz 'Baixando e instalando o Node.js LTS (nodejs.org). Se o Windows perguntar, clique em "Sim".' 'Downloading and installing Node.js LTS (nodejs.org). If Windows asks, click "Yes".' 'Node.js LTS wird heruntergeladen und installiert (nodejs.org). Wenn Windows fragt, klicken Sie auf "Ja".' 'Descargando e instalando Node.js LTS (nodejs.org). Si Windows pregunta, haz clic en "Sí".' 'Téléchargement et installation de Node.js LTS (nodejs.org). Si Windows pose la question, cliquez sur "Oui".'
            InstalaComWinget 'OpenJS.NodeJS.LTS' 'Node.js' '' { Tem 'node' }
            if (-not (Tem 'node')) { Para 'O Node.js não ficou disponível. Feche esta janela, abra outra e cole o comando de novo.' 'Node.js is not available yet. Close this window, open a new one and paste the command again.' 'Node.js ist noch nicht verfügbar. Schließen Sie dieses Fenster, öffnen Sie ein neues und fügen Sie den Befehl erneut ein.' 'Node.js todavía no está disponible. Cierra esta ventana, abre otra y pega el comando de nuevo.' 'Node.js n''est pas encore disponible. Fermez cette fenêtre, ouvrez-en une autre et collez de nouveau la commande.' }
            Ok "instalado ($(& node --version))" "installed ($(& node --version))" "installiert ($(& node --version))" "instalado ($(& node --version))" "installé ($(& node --version))"
        }
    }

    # ------------------------------------------------------------------------------------------- 3. o programa
    # de novo aqui: a pessoa pode ter começado uma conversão enquanto os programas eram baixados
    if (ConversaoRodando $PASTA) { AvisaConversao; return }
    Titulo '4/7  Editor Trail Cam — baixar e conferir' '4/7  Editor Trail Cam — download and check' '4/7  Editor Trail Cam — herunterladen und prüfen' '4/7  Editor Trail Cam: descargar y comprobar' '4/7  Editor Trail Cam : télécharger et vérifier'
    $tmp = Join-Path $env:TEMP ('editor-trail-cam-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Force $tmp | Out-Null
    $zip = Join-Path $tmp 'editor-trail-cam.zip'
    if ($env:ETC_ZIP) { Copy-Item $env:ETC_ZIP $zip }
    else {
        Diz 'Baixando do GitHub (39,8 MB, 39.754.490 bytes)…' 'Downloading from GitHub (39.8 MB, 39,754,490 bytes)…' 'Download von GitHub (39,8 MB, 39.754.490 Bytes)…' 'Descargando de GitHub (39,8 MB, 39.754.490 bytes)…' 'Téléchargement depuis GitHub (39,8 Mo, 39 754 490 octets)…'
        # o zip da versão anunciada (e não "o mais novo"): o pacote e a impressão digital são sempre da mesma versão (28/12/2026)
        if ("$($nova.versao)" -notmatch '^\d+\.\d+\.\d+$') { Para 'O GitHub respondeu com uma versão que não entendi. Tente de novo mais tarde.' "GitHub answered with a version I couldn't understand. Try again later." 'GitHub hat eine unverständliche Version gemeldet. Versuchen Sie es später erneut.' 'GitHub respondió con una versión que no entendí. Inténtalo de nuevo más tarde.' 'GitHub a répondu avec une version que je n''ai pas comprise. Réessayez plus tard.' }
        try { Invoke-WebRequest "https://github.com/$REPO/releases/download/v$($nova.versao)/editor-trail-cam.zip" -OutFile $zip -UseBasicParsing }
        catch { Para 'Não consegui baixar o programa. Confira a internet e tente de novo.' "I couldn't download the program. Check the internet connection and try again." 'Das Programm konnte nicht heruntergeladen werden. Prüfen Sie die Internetverbindung und versuchen Sie es erneut.' 'No se pudo descargar el programa. Revisa la conexión a internet e inténtalo de nuevo.' 'Impossible de télécharger le programme. Vérifiez la connexion internet et réessayez.' }
    }
    if ($nova) {   # o zip baixado precisa ter a impressão digital (SHA-256) que o versao.json anuncia
        $esperado = "$($nova.zip_sha256)".Trim().ToLower()
        if ($esperado -notmatch '^[0-9a-f]{64}$' -or $esperado -ne (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLower()) { Para 'O pacote baixado não confere com o publicado, e nada foi instalado. Tente de novo daqui a 10 minutos.' 'The downloaded package does not match the published one, so nothing was installed. Try again in 10 minutes.' 'Das heruntergeladene Paket stimmt nicht mit dem veröffentlichten überein, es wurde nichts installiert. Versuchen Sie es in 10 Minuten erneut.' 'El paquete descargado no coincide con el publicado, y no se instaló nada. Inténtalo de nuevo en 10 minutos.' 'Le paquet téléchargé ne correspond pas à celui publié, et rien n''a été installé. Réessayez dans 10 minutes.' }
    }
    $novoDir = Join-Path $tmp 'novo'
    Diz 'Abrindo o pacote…' 'Unpacking…' 'Entpacken…' 'Abriendo el paquete…' 'Ouverture du paquet…'
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($zip, $novoDir)
    $manNovo = Get-Content (Join-Path $novoDir 'manifesto.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    $arqNovos = @($manNovo.arquivos.PSObject.Properties.Name)
    # os nomes da lista precisam ficar DENTRO da pasta do programa (nada de "..", caminho absoluto ou unidade)
    function CaminhoSeguro($base, $rel) {
        if (-not $rel -or [IO.Path]::IsPathRooted($rel) -or $rel -match '(^|[\\/])\.\.([\\/]|$)' -or $rel -match '[:*?"<>|]') { return $false }
        return [IO.Path]::GetFullPath((Join-Path $base $rel)).StartsWith([IO.Path]::GetFullPath($base).TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)
    }
    foreach ($f in $arqNovos) {
        if (-not (CaminhoSeguro $PASTA $f)) { Para "Pacote com nome de arquivo inválido ($f). Nada foi instalado." "Package with an invalid file name ($f). Nothing was installed." "Paket mit ungültigem Dateinamen ($f). Es wurde nichts installiert." "Paquete con un nombre de archivo no válido ($f). No se instaló nada." "Paquet avec un nom de fichier non valide ($f). Rien n'a été installé." }
    }
    # confere a impressão digital de cada arquivo (download incompleto ou estragado = para antes de mexer em algo)
    $sha = [Security.Cryptography.SHA256]::Create()
    foreach ($f in $arqNovos) {
        if ($f -eq 'manifesto.json') { continue }
        $p = Join-Path $novoDir $f
        if (-not (Test-Path -LiteralPath $p)) { Para "Pacote incompleto (falta $f). Tente de novo." "Incomplete package ($f is missing). Try again." "Unvollständiges Paket ($f fehlt). Versuchen Sie es erneut." "Paquete incompleto (falta $f). Inténtalo de nuevo." "Paquet incomplet ($f manque). Réessayez." }
        $h = -join ($sha.ComputeHash([IO.File]::ReadAllBytes($p)) | ForEach-Object { $_.ToString('x2') })
        if ($h -ne $manNovo.arquivos.$f) { Para "Pacote estragado ($f). Tente de novo." "Damaged package ($f). Try again." "Beschädigtes Paket ($f). Versuchen Sie es erneut." "Paquete dañado ($f). Inténtalo de nuevo." "Paquet abîmé ($f). Réessayez." }
    }
    Ok "pacote conferido ($($arqNovos.Count) arquivos, versão $($manNovo.versao))" "package checked ($($arqNovos.Count) files, version $($manNovo.versao))" "Paket geprüft ($($arqNovos.Count) Dateien, Version $($manNovo.versao))" "paquete comprobado ($($arqNovos.Count) archivos, versión $($manNovo.versao))" "paquet vérifié ($($arqNovos.Count) fichiers, version $($manNovo.versao))"

    # ------------------------------------------------------------------------------------------- 4. bibliotecas
    # antes de trocar o programa (28/12/2026): se elas falharem, a versão que a pessoa tinha continua inteira
    if (-not $env:ETC_SEM_PROGRAMAS) {
        Titulo '5/7  Bibliotecas do Python — imagens, OCR da tarja e recorte por IA' '5/7  Python libraries — images, strip OCR and AI cut-out' '5/7  Python-Bibliotheken — Bilder, OCR der Infozeile und KI-Freistellung' '5/7  Bibliotecas de Python: imágenes, OCR de la franja y recorte con IA' '5/7  Bibliothèques Python : images, OCR du bandeau et détourage par IA'
        Diz 'Baixando (pode levar alguns minutos)…' 'Downloading (may take a few minutes)…' 'Download (kann einige Minuten dauern)…' 'Descargando (puede tardar unos minutos)…' 'Téléchargement (cela peut prendre quelques minutes)…'
        $cod = Roda 'py' @('-3.13', '-m', 'pip', 'install', '--disable-pip-version-check', '--progress-bar', 'on', '-r', (Join-Path $novoDir 'requisitos.txt'))
        if ($cod) { Para 'As bibliotecas do Python não foram instaladas. Confira a internet e tente de novo.' 'The Python libraries were not installed. Check the internet connection and try again.' 'Die Python-Bibliotheken wurden nicht installiert. Prüfen Sie die Internetverbindung und versuchen Sie es erneut.' 'Las bibliotecas de Python no se instalaron. Revisa internet e inténtalo de nuevo.' 'Les bibliothèques Python n''ont pas été installées. Vérifiez internet et réessayez.' }
        Ok 'instaladas' 'installed' 'installiert' 'instaladas' 'installées'
    }

    # ------------------------------------------------------------------------------------------- 5. troca os arquivos do programa
    if (ConversaoRodando $PASTA) { AvisaConversao; return }   # as bibliotecas levam alguns minutos
    Titulo '6/7  Editor Trail Cam — instalar' '6/7  Editor Trail Cam — install' '6/7  Editor Trail Cam — installieren' '6/7  Editor Trail Cam: instalar' '6/7  Editor Trail Cam : installer'
    New-Item -ItemType Directory -Force $PASTA | Out-Null
    $manVelhoP = Join-Path $PASTA 'manifesto.json'
    $arqVelhos = @(); $manVelhoBytes = $null
    $marcaAtu = Join-Path $PASTA 'atualizacao-em-andamento.txt'
    if (Test-Path $manVelhoP) {
        $manVelhoBytes = [IO.File]::ReadAllBytes($manVelhoP)
        $manVelho = Get-Content $manVelhoP -Raw -Encoding UTF8 | ConvertFrom-Json
        $arqVelhos = @($manVelho.arquivos.PSObject.Properties.Name)
    }
    if ((Test-Path $manVelhoP) -and -not (Test-Path $marcaAtu)) {
        # guarda a versão de agora (só os arquivos do programa) para poder voltar
        $guarda = Join-Path $PASTA ("Versões anteriores\" + $manVelho.versao)
        Diz "Guardando a versão $($manVelho.versao) em 'Versões anteriores'…" "Keeping version $($manVelho.versao) in 'Versões anteriores'…" "Version $($manVelho.versao) wird in 'Versões anteriores' aufbewahrt…" "Guardando la versión $($manVelho.versao) en 'Versões anteriores'…" "Sauvegarde de la version $($manVelho.versao) dans 'Versões anteriores'…"
        foreach ($f in $arqVelhos) {
            $src = Join-Path $PASTA $f
            if (Test-Path -LiteralPath $src) {
                $dst = Join-Path $guarda $f
                New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
                Copy-Item -LiteralPath $src -Destination $dst -Force
            }
        }
        # fica só a última versão guardada; só apaga pastas com nome de versão (o que a pessoa puser ali fica)
        Get-ChildItem (Join-Path $PASTA 'Versões anteriores') -Directory | Where-Object { $_.Name -match '^\d+\.\d+\.\d+$' -and $_.Name -ne $manVelho.versao } | Remove-Item -Recurse -Force
        Set-Content -LiteralPath $marcaAtu -Encoding ASCII -Value $manVelho.versao
    }
    # a cópia guardada é a da marca: vale também para a atualização anterior que parou por falta de energia
    $guarda = ''
    if (Test-Path -LiteralPath $marcaAtu) {
        $va = "$(Get-Content -LiteralPath $marcaAtu -TotalCount 1)".Trim()
        if ($va -match '^\d+\.\d+\.\d+$') { $guarda = Join-Path $PASTA "Versões anteriores\$va" }
    }
    Diz 'Copiando os arquivos do programa…' 'Copying the program files…' 'Programmdateien werden kopiert…' 'Copiando los archivos del programa…' 'Copie des fichiers du programme…'
    # O versao.json é o último: se faltar energia no meio, o programa continua se dizendo na versão antiga, e atualizar de novo conserta.
    # Só cópias simples, de propósito: renomear os arquivos um a um fez um antivírus barrar um instalador.
    # 'Dados do usuário' nunca entra: são os dados da pessoa.
    $ordem = @($arqNovos | Where-Object { $_ -notin 'manifesto.json', 'versao.json' -and -not $_.StartsWith('Dados do usu') }) + 'manifesto.json' + @($arqNovos | Where-Object { $_ -eq 'versao.json' })
    $faltavam = New-Object 'System.Collections.Generic.HashSet[string]'
    try {
        foreach ($f in $ordem) {
            $dst = Join-Path $PASTA $f
            if (-not (Test-Path -LiteralPath $dst)) { [void]$faltavam.Add($f) }
            New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
            Copy-Item -LiteralPath (Join-Path $novoDir $f) -Destination $dst -Force -ErrorAction Stop
        }
    } catch {
        # um arquivo não pôde ser trocado (aberto em outro programa, antivírus, disco cheio): tudo volta à versão de antes (28/12/2026)
        $porque = $_.Exception.Message; $presos = 0
        $igual = { param($a, $b) try { (Get-FileHash -LiteralPath $a -ErrorAction Stop).Hash -eq (Get-FileHash -LiteralPath $b -ErrorAction Stop).Hash } catch { $false } }
        foreach ($f in $ordem) {
            $dst = Join-Path $PASTA $f; $a = if ($guarda) { Join-Path $guarda $f } else { '' }
            try {
                if ($f -eq 'manifesto.json' -and $manVelhoBytes) { [IO.File]::WriteAllBytes($dst, $manVelhoBytes) }
                elseif ($a -and (Test-Path -LiteralPath $a)) { if (-not (& $igual $a $dst)) { Copy-Item -LiteralPath $a -Destination $dst -Force -ErrorAction Stop } }
                elseif ($faltavam.Contains($f) -and (Test-Path -LiteralPath $dst)) { Remove-Item -LiteralPath $dst -Force -ErrorAction Stop }
            } catch { $presos++ }
        }
        Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
        Write-Host "   $porque" -ForegroundColor DarkGray
        if ($presos) { Para 'Não consegui trocar os arquivos do programa. Feche o Editor Trail Cam e rode o atualizador de novo: ele termina o trabalho.' "I couldn't replace the program files. Close Editor Trail Cam and run the updater again: it will finish the job." 'Die Programmdateien konnten nicht ersetzt werden. Schließen Sie Editor Trail Cam und starten Sie den Updater erneut: Er bringt die Arbeit zu Ende.' 'No se pudieron cambiar los archivos del programa. Cierra Editor Trail Cam y ejecuta el actualizador de nuevo: él termina el trabajo.' 'Impossible de remplacer les fichiers du programme. Fermez Editor Trail Cam et relancez la mise à jour : elle terminera le travail.' }
        if (Test-Path -LiteralPath $marcaAtu) { Remove-Item -LiteralPath $marcaAtu -Force }
        if ($guarda) { Para 'Não consegui trocar os arquivos do programa, e a versão que você tinha foi devolvida. Feche o Editor Trail Cam e tente de novo.' "I couldn't replace the program files, so the version you had was put back. Close Editor Trail Cam and try again." 'Die Programmdateien konnten nicht ersetzt werden, Ihre bisherige Version wurde wiederhergestellt. Schließen Sie Editor Trail Cam und versuchen Sie es erneut.' 'No se pudieron cambiar los archivos del programa, y se devolvió la versión que tenías. Cierra Editor Trail Cam e inténtalo de nuevo.' 'Impossible de remplacer les fichiers du programme, et la version que vous aviez a été remise en place. Fermez Editor Trail Cam et réessayez.' }
        Para 'Não consegui copiar os arquivos do programa. Confira o espaço no disco e tente de novo.' "I couldn't copy the program files. Check the disk space and try again." 'Die Programmdateien konnten nicht kopiert werden. Prüfen Sie den Speicherplatz und versuchen Sie es erneut.' 'No se pudieron copiar los archivos del programa. Revisa el espacio en el disco e inténtalo de nuevo.' 'Impossible de copier les fichiers du programme. Vérifiez l''espace disque et réessayez.'
    }
    # arquivos que a versão nova não tem mais (só os que vieram com o programa; nada criado pela pessoa). Preso: fica, não atrapalha
    $setNovos = New-Object 'System.Collections.Generic.HashSet[string]' (, [string[]]$arqNovos)
    foreach ($f in $arqVelhos) {
        if (-not $setNovos.Contains($f) -and -not $f.StartsWith('Dados do usu') -and (CaminhoSeguro $PASTA $f)) {
            $p = Join-Path $PASTA $f
            if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
        }
    }
    if (Test-Path -LiteralPath $marcaAtu) { Remove-Item -LiteralPath $marcaAtu -Force }
    # fontes do Windows usadas nas capas (não vêm no pacote: são da Microsoft e todo Windows já tem)
    $fontes = Join-Path $PASTA 'Scripts de edição\Etiquetas animadas HyperFrames\assets\fonts'
    foreach ($fn in @('impact.ttf', 'segoeuii.ttf')) {
        $src = Join-Path $env:WINDIR "Fonts\$fn"
        if ((Test-Path $src) -and -not (Test-Path (Join-Path $fontes $fn))) { Copy-Item $src $fontes }
    }
    $dadosNovos = Join-Path $PASTA 'Dados do usuário'
    $dadosVelhos = Join-Path $PASTA_ANTIGA 'Dados do usuário'
    if (-not (Test-Path $dadosNovos) -and (Test-Path $dadosVelhos) -and $PASTA -ne $PASTA_ANTIGA) {   # quem tinha a 0.1.0
        Copy-Item -LiteralPath $dadosVelhos -Destination $dadosNovos -Recurse
        Ok "seus dados da instalação antiga foram copiados (a pasta antiga ficou como estava: $PASTA_ANTIGA)" "your data from the old install was copied (the old folder was left as it was: $PASTA_ANTIGA)" "Ihre Daten aus der alten Installation wurden kopiert (der alte Ordner blieb unverändert: $PASTA_ANTIGA)" "se copiaron tus datos de la instalación anterior (la carpeta anterior quedó como estaba: $PASTA_ANTIGA)" "vos données de l'ancienne installation ont été copiées (l'ancien dossier est resté tel quel : $PASTA_ANTIGA)"
    }
    New-Item -ItemType Directory -Force $dadosNovos | Out-Null
    if (-not $env:ETC_PASTA) { if (-not (Test-Path $REG)) { New-Item -Path $REG -Force | Out-Null }; Set-ItemProperty -Path $REG -Name 'Pasta' -Value $PASTA }   # recriar a chave apagaria o "não" à detecção de animais
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
    Ok "programa na pasta $PASTA" "program in $PASTA" "Programm im Ordner $PASTA" "programa en la carpeta $PASTA" "programme dans le dossier $PASTA"

    if ($querIA) {
        Titulo 'Detecção de animais (opcional)' 'Animal detection (optional)' 'Tiererkennung (optional)' 'Detección de animales (opcional)' 'Détection des animaux (facultatif)'
        InstalaIA $ia $PASTA
    }

    # ------------------------------------------------------------------------------------------- 6. Chrome
    if (-not $env:ETC_SEM_PROGRAMAS) {
        Titulo '7/7  Chrome do HyperFrames — desenha as animações' "7/7  HyperFrames' Chrome — draws the animations" '7/7  Chrome für HyperFrames — zeichnet die Animationen' '7/7  Chrome de HyperFrames: dibuja las animaciones' '7/7  Chrome de HyperFrames : dessine les animations'
        Diz 'Baixando (só na primeira vez)…' 'Downloading (first time only)…' 'Download (nur beim ersten Mal)…' 'Descargando (solo la primera vez)…' 'Téléchargement (seulement la première fois)…'
        Push-Location (Join-Path $PASTA 'Scripts de edição\Etiquetas animadas HyperFrames')
        $cod = 1
        # sem coleta de dados de uso e sem aviso de versão nova (a versão é fixa)
        $env:HYPERFRAMES_NO_TELEMETRY = '1'; $env:HYPERFRAMES_NO_UPDATE_CHECK = '1'
        try { $cod = Roda 'npx.cmd' @('--yes', $HF_VERSAO, 'browser', 'ensure') } catch {}
        Pop-Location
        if ($cod) { Aviso 'o Chrome do HyperFrames será baixado na primeira etiqueta nova (precisa de internet).' "HyperFrames' Chrome will be downloaded with the first new label (needs internet)." 'Chrome für HyperFrames wird bei der ersten neuen Einblendung heruntergeladen (braucht Internet).' 'el Chrome de HyperFrames se descargará con la primera etiqueta nueva (necesita internet).' 'le Chrome de HyperFrames sera téléchargé à la première nouvelle étiquette (il faut internet).' }
        else { Ok 'pronto' 'ready' 'bereit' 'listo' 'prêt' }
    }

    # ------------------------------------------------------------------------------------------- 7. atalhos
    $abrir = Join-Path $PASTA 'Programa web\Abrir Editor Trail Cam.bat'
    $icone = Join-Path $PASTA 'Identidade visual\Ícone do programa\Editor Trail Cam.ico'
    $atualizar = Join-Path $PASTA 'Atualizar Editor Trail Cam.bat'
    Set-Content -LiteralPath $atualizar -Encoding ASCII -Value @(
        '@echo off', 'title Atualizar Editor Trail Cam',
        "powershell -NoProfile -ExecutionPolicy Bypass -Command `"$COMANDO`"", 'pause')
    if (-not $env:ETC_SEM_ATALHOS) {
        $sh = New-Object -ComObject WScript.Shell
        $menu = Join-Path ([Environment]::GetFolderPath('Programs')) 'Editor Trail Cam'
        New-Item -ItemType Directory -Force $menu | Out-Null
        foreach ($l in @(@([Environment]::GetFolderPath('Desktop'), 'Editor Trail Cam', $abrir),
                         @($menu, 'Editor Trail Cam', $abrir),
                         @($menu, (T 'Atualizar Editor Trail Cam' 'Update Editor Trail Cam' 'Editor Trail Cam aktualisieren' 'Actualizar Editor Trail Cam' 'Mettre à jour Editor Trail Cam'), $atualizar))) {
            $k = $sh.CreateShortcut((Join-Path $l[0] ($l[1] + '.lnk')))
            $k.TargetPath = $l[2]; $k.WorkingDirectory = (Split-Path $l[2]); $k.IconLocation = $icone; $k.Save()
        }
        Ok 'atalho "Editor Trail Cam" na área de trabalho e no menu Iniciar' '"Editor Trail Cam" shortcut on the desktop and in the Start menu' 'Verknüpfung "Editor Trail Cam" auf dem Desktop und im Startmenü' 'acceso directo "Editor Trail Cam" en el escritorio y en el menú Inicio' 'raccourci "Editor Trail Cam" sur le bureau et dans le menu Démarrer'
    }

    # ------------------------------------------------------------------------------------------- pronto
    Write-Host ''
    Linha
    Write-Host ('   ' + (T "PRONTO! Editor Trail Cam $($manNovo.versao) instalado." "DONE! Editor Trail Cam $($manNovo.versao) installed." "FERTIG! Editor Trail Cam $($manNovo.versao) ist installiert." "¡LISTO! Editor Trail Cam $($manNovo.versao) instalado." "TERMINÉ ! Editor Trail Cam $($manNovo.versao) est installé.")) -ForegroundColor Green
    Linha
    Diz 'Para abrir: dois cliques em "Editor Trail Cam" na área de trabalho.' 'To open: double-click "Editor Trail Cam" on the desktop.' 'Zum Öffnen: Doppelklick auf "Editor Trail Cam" auf dem Desktop.' 'Para abrir: doble clic en "Editor Trail Cam" en el escritorio.' 'Pour ouvrir : double clic sur "Editor Trail Cam" sur le bureau.'
    Diz 'Para atualizar quando avisarem de uma versão nova: cole o mesmo comando, ou use "Atualizar Editor Trail Cam" no menu Iniciar.' "To update when you're told about a new version: paste the same command, or use 'Update Editor Trail Cam' in the Start menu." "Zum Aktualisieren bei einer neuen Version: denselben Befehl einfügen oder 'Editor Trail Cam aktualisieren' im Startmenü verwenden." 'Para actualizar cuando te avisen de una versión nueva: pega el mismo comando, o usa "Actualizar Editor Trail Cam" en el menú Inicio.' 'Pour mettre à jour quand une nouvelle version est annoncée : collez la même commande, ou utilisez "Mettre à jour Editor Trail Cam" dans le menu Démarrer.'
    if (-not $SEM_PERGUNTAS -and (Pergunta 'Abrir o programa agora?' 'Open the program now?' 'Programm jetzt öffnen?' '¿Abrir el programa ahora?' 'Ouvrir le programme maintenant ?')) { Start-Process $abrir -WorkingDirectory (Split-Path $abrir) }
}
catch {
    if ($_.Exception.Message -ne 'parou') {
        Write-Host ''
        Write-Host ('   X   ' + (T 'Erro inesperado: ' 'Unexpected error: ' 'Unerwarteter Fehler: ' 'Error inesperado: ' 'Erreur inattendue : ') + $_.Exception.Message) -ForegroundColor Red
        Write-Host ('   ' + (T 'Nada do que você já tinha foi apagado. Mande uma foto desta tela para quem te passou o programa.' 'Nothing you already had was deleted. Send a picture of this screen to whoever gave you the program.' 'Nichts, was Sie schon hatten, wurde gelöscht. Schicken Sie ein Foto dieses Bildschirms an die Person, von der Sie das Programm haben.' 'No se borró nada de lo que ya tenías. Envía una foto de esta pantalla a quien te pasó el programa.' 'Rien de ce que vous aviez déjà n''a été supprimé. Envoyez une photo de cet écran à la personne qui vous a donné le programme.'))
    }
}
