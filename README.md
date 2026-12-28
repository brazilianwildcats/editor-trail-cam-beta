# Editor Trail Cam · beta

**Português** · [English](#english) · [Deutsch](#deutsch) · [Español](#español) · [Français](#français)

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
| **Detecção de animais** (opcional) | Uma IA sugere o trecho em que aparece um animal e separa os vídeos só com pessoas ou veículos; você confere. O instalador pergunta antes | 81,0 MB, 81.001.326 bytes (no disco: 109,5 MB, 109.474.640 bytes) | [MegaDetector v6](https://github.com/microsoft/MegaDetector) · [ONNX Runtime](https://onnxruntime.ai/) |
| **Chrome do HyperFrames** | Desenha as animações. É separado do seu navegador | 127,9 MB (Chrome 158.0.8127.88) | [Chrome Headless Shell](https://developer.chrome.com/docs/automation-and-testing/headless-chrome-shell) |
| **Editor Trail Cam** | O programa | 39,8 MB, 39.762.162 bytes | [demo](https://brazilianwildcats.github.io/editor-trail-cam-demo/) |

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
| **Animal detection** (optional) | An AI suggests the part where an animal appears and sets aside videos with only people or vehicles; you check it. The installer asks first | 81.0 MB, 81,001,326 bytes (on disk: 109.5 MB, 109,474,640 bytes) | [MegaDetector v6](https://github.com/microsoft/MegaDetector) · [ONNX Runtime](https://onnxruntime.ai/) |
| **HyperFrames' Chrome** | Draws the animations. It is separate from your web browser | 127.9 MB (Chrome 158.0.8127.88) | [Chrome Headless Shell](https://developer.chrome.com/docs/automation-and-testing/headless-chrome-shell) |
| **Editor Trail Cam** | The program | 39.8 MB, 39,762,162 bytes | [demo](https://brazilianwildcats.github.io/editor-trail-cam-demo/) |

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
| **Tiererkennung** (optional) | Eine KI schlägt den Abschnitt vor, in dem ein Tier zu sehen ist, und legt Videos nur mit Personen oder Fahrzeugen beiseite; Sie prüfen das Ergebnis. Das Installationsprogramm fragt vorher | 81,0 MB, 81.001.326 Bytes (auf der Festplatte: 109,5 MB, 109.474.640 Bytes) | [MegaDetector v6](https://github.com/microsoft/MegaDetector) · [ONNX Runtime](https://onnxruntime.ai/) |
| **Chrome für HyperFrames** | Zeichnet die Animationen. Er ist von Ihrem Browser getrennt | 127,9 MB (Chrome 158.0.8127.88) | [Chrome Headless Shell](https://developer.chrome.com/docs/automation-and-testing/headless-chrome-shell) |
| **Editor Trail Cam** | Das Programm | 39,8 MB, 39.762.162 Bytes | [demo](https://brazilianwildcats.github.io/editor-trail-cam-demo/) |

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

---

## Español

Un programa para editar los videos de tu cámara trampa: etiqueta animada de cada especie, contador de registros, "al día siguiente", ficha ecológica, cierre, portada y Shorts para YouTube.

> [!WARNING]
> **Versión beta:** el programa todavía está en prueba y puede tener errores (bugs). Si algo sale mal, manda una foto de la pantalla y cuenta qué estabas haciendo. Tus videos originales nunca se modifican.

**¿Quieres verlo antes?** Abre la [demostración en línea](https://brazilianwildcats.github.io/editor-trail-cam-demo/): las pantallas del programa con datos de ejemplo, sin instalar nada (por ahora en portugués, inglés y alemán).

### Qué se instala en tu equipo

El instalador descarga solo lo que falte, todo gratis y de las fuentes oficiales, y pregunta antes de empezar.

| Qué | Para qué sirve | Tamaño de la descarga | Sitio oficial |
|---|---|---|---|
| **Python 3.13** | El lenguaje en que está escrito el programa | 29,9 MB (Python 3.13.17) | [python.org](https://www.python.org/downloads/) |
| **ffmpeg** | Lee y convierte los videos | 264,3 MB (ffmpeg 9.1, versión completa) | [ffmpeg.org](https://ffmpeg.org/) (versión para Windows: [gyan.dev](https://www.gyan.dev/ffmpeg/builds/)) |
| **Node.js** | Hace funcionar HyperFrames | 36,8 MB (Node.js 26.15.1) | [nodejs.org](https://nodejs.org/) |
| **HyperFrames 0.9.104** | Anima las etiquetas | 34,1 MB (77 paquetes) | [HyperFrames](https://github.com/heygen-com/hyperframes) |
| **Bibliotecas de Python** | Imágenes, lectura de la franja de la cámara (OCR) y recorte de fotos con IA | 211,7 MB (38 paquetes) | [Pillow](https://pypi.org/project/pillow/) · [NumPy](https://pypi.org/project/numpy/) · [SciPy](https://pypi.org/project/scipy/) · [ONNX Runtime](https://pypi.org/project/onnxruntime/) · [RapidOCR](https://pypi.org/project/rapidocr/) · [rembg](https://pypi.org/project/rembg/) |
| **Detección de animales** (opcional) | Una IA sugiere el tramo en que aparece un animal y aparta los videos solo con personas o vehículos; tú lo revisas. El instalador pregunta antes | 81,0 MB, 81.001.326 bytes (en el disco: 109,5 MB, 109.474.640 bytes) | [MegaDetector v6](https://github.com/microsoft/MegaDetector) · [ONNX Runtime](https://onnxruntime.ai/) |
| **Chrome de HyperFrames** | Dibuja las animaciones. Es independiente de tu navegador | 127,9 MB (Chrome 158.0.8127.88) | [Chrome Headless Shell](https://developer.chrome.com/docs/automation-and-testing/headless-chrome-shell) |
| **Editor Trail Cam** | El programa | 39,8 MB, 39.762.162 bytes | [demo](https://brazilianwildcats.github.io/editor-trail-cam-demo/) |

Tamaños comprobados en las fuentes oficiales el 27/12/2026. Los de los otros programas cambian cuando salen versiones nuevas.

**También conviene saber:**

- Espacio libre recomendado en el disco: **3 GB**. La carpeta predeterminada es `C:\Editor Trail Cam` y puedes elegir otra unidad.
- En Windows se crean accesos directos en el escritorio y en el menú Inicio, y una entrada en el registro con la carpeta instalada.
- La primera vez que recortas una foto con IA, el programa descarga otros 178,6 MB (el modelo de IA, una sola vez).
- Al continuar la instalación, aceptas los términos de uso de Python, ffmpeg y Node.js.
- Tus videos se quedan en tu equipo: el programa no los envía. Internet se usa para descargar las piezas, buscar especies en iNaturalist y ver si salió una versión nueva (el programa solo consulta GitHub).
- El cierre del video todavía no tiene voz en español: sale con el texto y los sonidos.
- Para desinstalar, borra la carpeta del programa y los accesos directos. Python, ffmpeg y Node.js se quitan en Configuración > Aplicaciones.

### Instalar (Windows 10 u 11)

1. Abre **PowerShell**: haz clic en el menú Inicio, escribe `PowerShell` y presiona Enter.
2. Copia la línea de abajo, pégala en la ventana azul (el botón derecho del mouse pega) y presiona Enter:

```powershell
irm https://raw.githubusercontent.com/brazilianwildcats/editor-trail-cam-beta/main/instalar.ps1 | iex
```

3. Elige el idioma (4 = Español) y sigue lo que aparece en la pantalla. El instalador explica cada cosa que descarga y para qué sirve. Tarda de 5 a 20 minutos.
4. Al final, aparece el acceso directo **Editor Trail Cam** en el escritorio.

### Actualizar

Cuando avisemos que salió una versión nueva, pega **el mismo comando** otra vez (o usa "Actualizar Editor Trail Cam" en el menú Inicio). Solo cambia los archivos del programa: tus cámaras, especies, preferencias y aspecto quedan como están.

---

## Français

Un programme pour monter les vidéos de votre piège photo : étiquette animée de chaque espèce, compteur d'enregistrements, « le lendemain », fiche écologique, fin, miniature et Shorts pour YouTube.

> [!WARNING]
> **Version bêta :** le programme est encore en test et peut comporter des erreurs (bugs). Si quelque chose ne va pas, envoyez une photo de l'écran et dites ce que vous étiez en train de faire. Vos vidéos originales ne sont jamais modifiées.

**Envie de voir avant ?** Ouvrez la [démonstration en ligne](https://brazilianwildcats.github.io/editor-trail-cam-demo/) : les écrans du programme avec des données d'exemple, sans rien installer (pour l'instant en portugais, anglais et allemand).

### Ce qui est installé sur votre ordinateur

L'installateur ne télécharge que ce qui manque, le tout gratuit et depuis les sources officielles, et demande avant de commencer.

| Quoi | À quoi ça sert | Taille du téléchargement | Site officiel |
|---|---|---|---|
| **Python 3.13** | Le langage dans lequel le programme est écrit | 29,9 Mo (Python 3.13.17) | [python.org](https://www.python.org/downloads/) |
| **ffmpeg** | Lit et convertit les vidéos | 264,3 Mo (ffmpeg 9.1, version complète) | [ffmpeg.org](https://ffmpeg.org/) (version Windows : [gyan.dev](https://www.gyan.dev/ffmpeg/builds/)) |
| **Node.js** | Fait fonctionner HyperFrames | 36,8 Mo (Node.js 26.15.1) | [nodejs.org](https://nodejs.org/) |
| **HyperFrames 0.9.104** | Anime les étiquettes | 34,1 Mo (77 paquets) | [HyperFrames](https://github.com/heygen-com/hyperframes) |
| **Bibliothèques Python** | Images, lecture du bandeau de la caméra (OCR) et détourage de photos par IA | 211,7 Mo (38 paquets) | [Pillow](https://pypi.org/project/pillow/) · [NumPy](https://pypi.org/project/numpy/) · [SciPy](https://pypi.org/project/scipy/) · [ONNX Runtime](https://pypi.org/project/onnxruntime/) · [RapidOCR](https://pypi.org/project/rapidocr/) · [rembg](https://pypi.org/project/rembg/) |
| **Détection des animaux** (facultatif) | Une IA propose le passage où apparaît un animal et met de côté les vidéos avec seulement des personnes ou des véhicules ; vous vérifiez. L'installateur demande avant | 81,0 Mo, 81 001 326 octets (sur le disque : 109,5 Mo, 109 474 640 octets) | [MegaDetector v6](https://github.com/microsoft/MegaDetector) · [ONNX Runtime](https://onnxruntime.ai/) |
| **Chrome de HyperFrames** | Dessine les animations. Il est séparé de votre navigateur | 127,9 Mo (Chrome 158.0.8127.88) | [Chrome Headless Shell](https://developer.chrome.com/docs/automation-and-testing/headless-chrome-shell) |
| **Editor Trail Cam** | Le programme | 39,8 Mo, 39 762 162 octets | [demo](https://brazilianwildcats.github.io/editor-trail-cam-demo/) |

Tailles vérifiées auprès des sources officielles le 27/12/2026. Celles des autres programmes changent quand de nouvelles versions sortent.

**Bon à savoir :**

- Espace libre recommandé sur le disque : **3 Go**. Le dossier par défaut est `C:\Editor Trail Cam` et vous pouvez choisir un autre disque.
- Sous Windows, des raccourcis sont créés sur le bureau et dans le menu Démarrer, ainsi qu'une entrée dans le registre avec le dossier d'installation.
- Au premier détourage d'une photo par IA, le programme télécharge 178,6 Mo de plus (le modèle d'IA, une seule fois).
- En poursuivant l'installation, vous acceptez les conditions d'utilisation de Python, ffmpeg et Node.js.
- Vos vidéos restent sur votre ordinateur : le programme ne les envoie pas. Internet sert à télécharger les éléments, à chercher des espèces sur iNaturalist et à voir si une nouvelle version est sortie (le programme n'interroge que GitHub).
- La fin de la vidéo n'a pas encore de voix en français : elle sort avec le texte et les sons.
- Pour désinstaller, supprimez le dossier du programme et les raccourcis. Python, ffmpeg et Node.js se retirent dans Paramètres > Applications.

### Installer (Windows 10 ou 11)

1. Ouvrez **PowerShell** : cliquez sur le menu Démarrer, tapez `PowerShell` et appuyez sur Entrée.
2. Copiez la ligne ci-dessous, collez-la dans la fenêtre bleue (le clic droit colle) et appuyez sur Entrée :

```powershell
irm https://raw.githubusercontent.com/brazilianwildcats/editor-trail-cam-beta/main/instalar.ps1 | iex
```

3. Choisissez la langue (5 = Français) et suivez ce qui s'affiche. L'installateur explique tout ce qu'il télécharge et à quoi cela sert. Il faut de 5 à 20 minutes.
4. À la fin, le raccourci **Editor Trail Cam** apparaît sur le bureau.

### Mettre à jour

Quand nous annonçons une nouvelle version, collez de nouveau **la même commande** (ou utilisez « Mettre à jour Editor Trail Cam » dans le menu Démarrer). Seuls les fichiers du programme sont remplacés : vos caméras, espèces, préférences et votre apparence restent tels quels.
