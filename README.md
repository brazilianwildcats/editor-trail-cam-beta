# Editor Trail Cam · beta

**Português** · [English](#english) · [Deutsch](#deutsch)

Programa para editar os vídeos da sua câmera de trilha: etiqueta animada de cada espécie, contador de registros, "no dia seguinte", ficha ecológica, encerramento, capa e Shorts para o YouTube.

> [!WARNING]
> **Versão beta:** o programa ainda está em teste e pode apresentar erros (bugs). Se algo der errado, mande uma foto da tela e conte o que você estava fazendo. Seus vídeos originais nunca são alterados.

**Quer ver antes?** Abra a [demonstração online](https://brazilianwildcats.github.io/editor-trail-cam-demo/): as telas do programa com dados de exemplo, sem instalar nada.

## O que é instalado no seu computador

O instalador baixa só o que faltar, tudo gratuito e das fontes oficiais, e pergunta antes de começar.

| O quê | Para que serve | Tamanho do download | Site oficial |
|---|---|---|---|
| **Python 3.13** | A linguagem em que o programa é escrito | 29,9 MB (Python 3.13.17) | [python.org](https://www.python.org/downloads/) |
| **ffmpeg** | Lê e converte os vídeos | 264,3 MB (ffmpeg 9.1, versão completa) | [ffmpeg.org](https://ffmpeg.org/) (versão para Windows: [gyan.dev](https://www.gyan.dev/ffmpeg/builds/)) |
| **Node.js** | Roda o HyperFrames | 36,8 MB (Node.js 26.15.1) | [nodejs.org](https://nodejs.org/) |
| **HyperFrames 0.9.104** | Anima as etiquetas | 34,1 MB (77 pacotes) | [HyperFrames](https://github.com/heygen-com/hyperframes) |
| **Bibliotecas do Python** | Imagens, leitura da tarja da câmera (OCR) e recorte de fotos por IA | 211,7 MB (38 pacotes) | [Pillow](https://pypi.org/project/pillow/) · [NumPy](https://pypi.org/project/numpy/) · [SciPy](https://pypi.org/project/scipy/) · [ONNX Runtime](https://pypi.org/project/onnxruntime/) · [RapidOCR](https://pypi.org/project/rapidocr/) · [rembg](https://pypi.org/project/rembg/) |
| **Chrome do HyperFrames** | Desenha as animações. É separado do seu navegador | 127,9 MB (Chrome 158.0.8127.88) | [Chrome Headless Shell](https://developer.chrome.com/docs/automation-and-testing/headless-chrome-shell) |
| **Editor Trail Cam** | O programa | 39,6 MB, 39.618.385 bytes | [demo](https://brazilianwildcats.github.io/editor-trail-cam-demo/) |

Tamanhos conferidos nas fontes oficiais em 27/12/2026. Os dos outros programas mudam quando saem versões novas deles.

**Também é bom saber:**

- Espaço livre recomendado em disco: **3 GB**. A pasta padrão é `C:\Editor Trail Cam` e você pode escolher outra unidade.
- No Windows são criados atalhos na área de trabalho e no menu Iniciar, e uma anotação no registro com a pasta instalada.
- No primeiro recorte de foto por IA, o programa baixa mais 178,6 MB (o modelo de IA, uma vez só).
- Ao continuar a instalação, você aceita os termos de uso do Python, do ffmpeg e do Node.js.
- Seus vídeos ficam no seu computador: o programa não os envia. A internet é usada para baixar as peças, buscar espécies no iNaturalist e ver se saiu versão nova (o programa só consulta o GitHub).
- Para desinstalar, apague a pasta do programa e os atalhos. Python, ffmpeg e Node.js saem em Configurações > Aplicativos.

## Instalar (Windows 10 ou 11)

1. Abra o **PowerShell**: clique no menu Iniciar, digite `PowerShell` e aperte Enter.
2. Copie a linha abaixo, cole na janela azul (botão direito do mouse cola) e aperte Enter:

```powershell
irm https://raw.githubusercontent.com/brazilianwildcats/editor-trail-cam-beta/main/instalar.ps1 | iex
```

3. Escolha o idioma e siga o que aparece na tela. O instalador explica cada coisa que baixa e para que serve. Leva de 5 a 20 minutos.
4. No fim, aparece o atalho **Editor Trail Cam** na área de trabalho.

## Atualizar

Quando avisarmos que saiu uma versão nova, cole **o mesmo comando** de novo (ou use "Atualizar Editor Trail Cam" no menu Iniciar). Ele troca só os arquivos do programa: suas câmeras, espécies, preferências e visual ficam como estão.

---

## English

A program to edit your trail camera videos: animated species label, clip counter, "next day", ecology card, ending, thumbnail and YouTube Shorts.

> [!WARNING]
> **Beta version:** the program is still being tested and may have bugs. If something goes wrong, send a picture of the screen and tell us what you were doing. Your original videos are never changed.

**Want to look first?** Open the [online demo](https://brazilianwildcats.github.io/editor-trail-cam-demo/): the program screens with sample data, nothing to install.

### What gets installed on your computer

The installer only downloads what is missing, all free and from the official sources, and asks before it starts.

| What | What it is for | Download size | Official site |
|---|---|---|---|
| **Python 3.13** | The language the program is written in | 29.9 MB (Python 3.13.17) | [python.org](https://www.python.org/downloads/) |
| **ffmpeg** | Reads and converts the videos | 264.3 MB (ffmpeg 9.1, full build) | [ffmpeg.org](https://ffmpeg.org/) (Windows build: [gyan.dev](https://www.gyan.dev/ffmpeg/builds/)) |
| **Node.js** | Runs HyperFrames | 36.8 MB (Node.js 26.15.1) | [nodejs.org](https://nodejs.org/) |
| **HyperFrames 0.9.104** | Animates the labels | 34.1 MB (77 packages) | [HyperFrames](https://github.com/heygen-com/hyperframes) |
| **Python libraries** | Images, reading the camera strip (OCR) and AI photo cut-out | 211.7 MB (38 packages) | [Pillow](https://pypi.org/project/pillow/) · [NumPy](https://pypi.org/project/numpy/) · [SciPy](https://pypi.org/project/scipy/) · [ONNX Runtime](https://pypi.org/project/onnxruntime/) · [RapidOCR](https://pypi.org/project/rapidocr/) · [rembg](https://pypi.org/project/rembg/) |
| **HyperFrames' Chrome** | Draws the animations. It is separate from your web browser | 127.9 MB (Chrome 158.0.8127.88) | [Chrome Headless Shell](https://developer.chrome.com/docs/automation-and-testing/headless-chrome-shell) |
| **Editor Trail Cam** | The program | 39.6 MB, 39,618,385 bytes | [demo](https://brazilianwildcats.github.io/editor-trail-cam-demo/) |

Sizes checked at the official sources on 2026-12-27. Those of the other programs change when new versions of them come out.

**Good to know:**

- Recommended free disk space: **3 GB**. The default folder is `C:\Editor Trail Cam` and you can pick another drive.
- In Windows, shortcuts are added to the desktop and the Start menu, plus a registry entry with the install folder.
- The first AI photo cut-out downloads another 178.6 MB (the AI model, only once).
- By continuing the installation you accept the licence terms of Python, ffmpeg and Node.js.
- Your videos stay on your computer: the program does not upload them. The internet is used to download the parts, to search species on iNaturalist and to check for a new version (the program only asks GitHub).
- To uninstall, delete the program folder and the shortcuts. Python, ffmpeg and Node.js are removed in Settings > Apps.

### Install (Windows 10 or 11)

1. Open **PowerShell**: click the Start menu, type `PowerShell` and press Enter.
2. Copy the line below, paste it into the blue window (right-click pastes) and press Enter:

```powershell
irm https://raw.githubusercontent.com/brazilianwildcats/editor-trail-cam-beta/main/instalar.ps1 | iex
```

3. Choose the language and follow the screen. The installer explains everything it downloads and what it is for. It takes 5 to 20 minutes.
4. At the end, an **Editor Trail Cam** shortcut appears on the desktop.

### Update

When we tell you about a new version, paste **the same command** again (or use "Update Editor Trail Cam" in the Start menu). It only replaces the program files: your cameras, species, preferences and look stay as they are.

---

## Deutsch

Ein Programm zum Schneiden Ihrer Wildkamera-Videos: animierte Arteinblendung, Aufnahmezähler, "am nächsten Tag", ökologischer Steckbrief, Abspann, Vorschaubild und YouTube Shorts.

> [!WARNING]
> **Beta-Version:** Das Programm wird noch getestet und kann Fehler (Bugs) enthalten. Wenn etwas schiefgeht, schicken Sie ein Foto des Bildschirms und beschreiben Sie, was Sie gerade gemacht haben. Ihre Originalvideos werden nie verändert.

**Erst ansehen?** Öffnen Sie die [Online-Demo](https://brazilianwildcats.github.io/editor-trail-cam-demo/): die Programmbildschirme mit Beispieldaten, ohne Installation.

### Was auf Ihrem Computer installiert wird

Das Installationsprogramm lädt nur herunter, was fehlt, alles kostenlos und aus den offiziellen Quellen, und fragt vor dem Start.

| Was | Wofür | Größe des Downloads | Offizielle Seite |
|---|---|---|---|
| **Python 3.13** | Die Sprache, in der das Programm geschrieben ist | 29,9 MB (Python 3.13.17) | [python.org](https://www.python.org/downloads/) |
| **ffmpeg** | Liest und konvertiert die Videos | 264,3 MB (ffmpeg 9.1, Vollversion) | [ffmpeg.org](https://ffmpeg.org/) (Windows-Version: [gyan.dev](https://www.gyan.dev/ffmpeg/builds/)) |
| **Node.js** | Startet HyperFrames | 36,8 MB (Node.js 26.15.1) | [nodejs.org](https://nodejs.org/) |
| **HyperFrames 0.9.104** | Animiert die Einblendungen | 34,1 MB (77 Pakete) | [HyperFrames](https://github.com/heygen-com/hyperframes) |
| **Python-Bibliotheken** | Bilder, Lesen der Kamera-Infozeile (OCR) und KI-Freistellung von Fotos | 211,7 MB (38 Pakete) | [Pillow](https://pypi.org/project/pillow/) · [NumPy](https://pypi.org/project/numpy/) · [SciPy](https://pypi.org/project/scipy/) · [ONNX Runtime](https://pypi.org/project/onnxruntime/) · [RapidOCR](https://pypi.org/project/rapidocr/) · [rembg](https://pypi.org/project/rembg/) |
| **Chrome für HyperFrames** | Zeichnet die Animationen. Er ist von Ihrem Browser getrennt | 127,9 MB (Chrome 158.0.8127.88) | [Chrome Headless Shell](https://developer.chrome.com/docs/automation-and-testing/headless-chrome-shell) |
| **Editor Trail Cam** | Das Programm | 39,6 MB, 39.618.385 Bytes | [demo](https://brazilianwildcats.github.io/editor-trail-cam-demo/) |

Größen am 27.12.2026 bei den offiziellen Quellen geprüft. Die der anderen Programme ändern sich, wenn neue Versionen erscheinen.

**Gut zu wissen:**

- Empfohlener freier Speicherplatz: **3 GB**. Der Standardordner ist `C:\Editor Trail Cam`, Sie können ein anderes Laufwerk wählen.
- In Windows werden Verknüpfungen auf dem Desktop und im Startmenü angelegt, dazu ein Registrierungseintrag mit dem Installationsordner.
- Beim ersten KI-Freistellen eines Fotos werden zusätzlich 178,6 MB geladen (das KI-Modell, nur einmal).
- Mit dem Fortsetzen der Installation akzeptieren Sie die Lizenzbedingungen von Python, ffmpeg und Node.js.
- Ihre Videos bleiben auf Ihrem Computer: Das Programm lädt sie nicht hoch. Das Internet dient zum Herunterladen der Bausteine, zur Artensuche auf iNaturalist und zur Suche nach einer neuen Version (das Programm fragt nur GitHub).
- Zum Deinstallieren den Programmordner und die Verknüpfungen löschen. Python, ffmpeg und Node.js entfernen Sie unter Einstellungen > Apps.

### Installieren (Windows 10 oder 11)

1. Öffnen Sie **PowerShell**: Klicken Sie auf das Startmenü, tippen Sie `PowerShell` und drücken Sie Enter.
2. Kopieren Sie die Zeile unten, fügen Sie sie in das blaue Fenster ein (Rechtsklick fügt ein) und drücken Sie Enter:

```powershell
irm https://raw.githubusercontent.com/brazilianwildcats/editor-trail-cam-beta/main/instalar.ps1 | iex
```

3. Wählen Sie die Sprache (3 = Deutsch) und folgen Sie den Hinweisen. Das Installationsprogramm erklärt alles, was es herunterlädt, und wofür. Es dauert 5 bis 20 Minuten.
4. Am Ende erscheint die Verknüpfung **Editor Trail Cam** auf dem Desktop.

### Aktualisieren

Wenn wir eine neue Version ankündigen, fügen Sie **denselben Befehl** erneut ein (oder verwenden Sie "Editor Trail Cam aktualisieren" im Startmenü). Es werden nur die Programmdateien ersetzt: Ihre Kameras, Arten, Einstellungen und das Aussehen bleiben, wie sie sind.
