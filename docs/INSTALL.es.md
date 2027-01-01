# Compilarlo e instalarlo

*(English: [INSTALL.md](INSTALL.md))*

De una carpeta vacía al juego en la consola. Se siguió así, con las órdenes de esta página, antes de publicarla. Los pasos 2, 3, 4 y
6 tardan unos 12 minutos en un PC de 24 hilos, y casi todo ese rato no hace falta estar delante.

## 1. Lo que necesita el PC

| | |
|---|---|
| **Windows** | 10 u 11, de 64 bits, y unos 4 GB libres en la unidad donde se compila |
| **[Git](https://git-scm.com/downloads/win)** | Cualquier versión reciente |
| **[Python](https://www.python.org/downloads/windows/)** | 3.9 o más nuevo |
| **[Visual Studio 2022](https://visualstudio.microsoft.com/vs/older-downloads/)** | Basta el Community, que es gratis. En su instalador: la carga de trabajo **Desarrollo para el escritorio con C++** (*Desktop development with C++*) y, en **Componentes individuales**, **Universal Windows Platform tools** (`Microsoft.VisualStudio.ComponentGroup.UWP.Support`), que su buscador encuentra por el nombre |
| **Tu propia ROM** | *Super Mario World* de Super Nintendo, no el que viene dentro de *Super Mario All-Stars*. Cualquiera de [estas](DEPENDENCIES.es.md#las-rom-que-admite) |

Si falta algo, los guiones se paran enseguida y dicen qué.

**Todas las órdenes de esta página van en el mismo sitio:**

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde la carpeta que se crea para esto, `C:\smwr`.

## 2. Bajarlo todo

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Estas líneas crean la carpeta, `C:\smwr`, y entran en ella.

```powershell
mkdir C:\smwr
cd C:\smwr
git clone https://github.com/jajdp/smw-remastered-xbox
powershell -ExecutionPolicy Bypass -File smw-remastered-xbox\tools\preparar.ps1
```

La carpeta puede ser otra, siempre que su ruta sea corta y **no lleve espacios, eñes ni acentos**.

`preparar.ps1` trae el motor y el código del juego, les pone el soporte de Xbox y nuestros cambios, y baja el editor de Godot, que es quien
junta el juego, y lo que hace falta para compilar el motor. Tarda unos 4 minutos: son unos 250 MB.

**Ha ido bien si** termina con una línea verde, `todo listo en C:\smwr`. Si se corta a medias, vuelve a ejecutarlo: lo que ya
está se queda como está.

## 3. Compilar el motor

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde `C:\smwr` (escribe antes `cd C:\smwr`).

```powershell
powershell -ExecutionPolicy Bypass -File smw-remastered-xbox\tools\compilar.ps1
```

Tarda unos 6 minutos en un PC de 24 hilos, y más cuantos menos tenga. Va con prioridad baja, así que el PC se puede seguir
usando. Lo que va compilando se ve en `registros\compilar.log`. Si se corta, vuelve a ejecutarlo: sigue por donde iba.

**Ha ido bien si** la última línea es `listo: C:\smwr\motor\bin\godot.windows.template_release.x86_64.exe`.

## 4. Juntar el juego

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde `C:\smwr` (escribe antes `cd C:\smwr`).

```powershell
powershell -ExecutionPolicy Bypass -File smw-remastered-xbox\tools\juntar.ps1
```

El editor de Godot prepara los dibujos y los sonidos y lo mete todo en un archivo, sin abrir ninguna ventana. Tarda unos 2 minutos.

**Ha ido bien si** termina con `listo: C:\smwr\paquetes\game.pck`, de unos 61 MB.

## 5. El certificado

Una consola solo instala paquetes firmados, y la firma es tuya. **Una vez y nunca más**, crea un certificado:

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde cualquier carpeta.

```powershell
New-SelfSignedCertificate -Type Custom -Subject 'CN=My Xbox packages' -FriendlyName 'My Xbox packages' `
    -KeyUsage DigitalSignature -CertStoreLocation 'Cert:\CurrentUser\My' -NotAfter (Get-Date).AddYears(5) `
    -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
```

Se queda en tu usuario de Windows, y la consola no necesita una copia.

## 6. El paquete

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde `C:\smwr` (escribe antes `cd C:\smwr`).

```powershell
powershell -ExecutionPolicy Bypass -File smw-remastered-xbox\tools\empaquetar.ps1 -Version 1.0.0.0
```

**Ha ido bien si** termina con `listo: C:\smwr\paquetes\SMWRemasteredPlus_1.0.0.0_x64.msix`, de unos 71 MB. Al lado deja
`Microsoft.VCLibs.x64.14.00.appx`, las bibliotecas de C++ de Microsoft, que la consola pide. Si ya tenías otros certificados tuyos,
se para y los enumera: elige uno con `-Certificado 'CN=My Xbox packages'`.

⚠ Ese paquete lleva dentro el juego, con dibujos y música de Nintendo: es para tus consolas, no para compartirlo.

El paquete sale con unas imágenes sencillas: las letras SMW sobre un fondo azul. Para poner las tuyas, mira [ASSETS.es.md](ASSETS.es.md).

## 7. Instalarlo

La consola tiene que estar en **modo desarrollador** ([cómo se activa](https://learn.microsoft.com/es-es/windows/uwp/xbox-apps/devkit-activation)),
**con un perfil iniciado** y con su portal encendido: en **Dev Home**, pestaña **Home**, **Remote Access Settings**, marca
**Enable Xbox Device Portal** y pon un usuario y una contraseña. La dirección la enseña ahí el propio Dev Home.

1. En el PC, abre esa dirección en un navegador: `https://`, los números de la consola y `:11443` al final. El navegador avisa de
   que el sitio no es de confianza, porque el certificado es de la propia consola: sigue adelante y escribe ese usuario y esa
   contraseña.
2. En **Home**, dentro de **My games & apps**, pulsa **Add**.
3. Elige `C:\smwr\paquetes\SMWRemasteredPlus_1.0.0.0_x64.msix` y pulsa **Next**.
4. Como dependencia, elige `C:\smwr\paquetes\Microsoft.VCLibs.x64.14.00.appx`, y pulsa **Start**.

**Ha ido bien si** **Super Mario World Remastered Plus** aparece en esa lista. Si la consola dice que no hay sitio, mira
[ese apartado](#si-la-consola-dice-que-no-hay-sitio).

## 8. Darle tu ROM

El juego no saca nada de ella: solo comprueba que la tienes. Sin ella no empieza.

1. En el PC, haz una copia de tu ROM y llámala `baserom.sfc`.
2. En la consola, abre **Super Mario World Remastered Plus**. La primera vez pasa unos 13 segundos en negro, y luego pide ese archivo.
   Déjalo abierto: abrirlo es lo que crea su carpeta.
3. En el portal, **File explorer** → **LocalAppData** → la carpeta que empieza por `SMWRemasteredPlus` → `LocalState` →
   `SuperMarioWorldRemastered`. Elige ahí `baserom.sfc` y pulsa **Upload**.
4. En la consola, pulsa **A**.

**Ha ido bien si** lo dice y sale el título. La ROM se queda ahí: al actualizar el juego no la vuelve a pedir.

## 9. Jugar

| Qué | Mando de Xbox |
|---|---|
| Moverse, agacharse y mirar arriba | La cruceta o la palanca izquierda |
| Saltar, y aceptar en los menús | **A** |
| Correr, agarrar, usar la flor o la capa | **X** o **Y** |
| Salto giratorio | **RB** o **RT** |
| Picado, si lo enciendes en **OPTIONS** | **LT** |
| Soltar el objeto de reserva | **Ver** |
| Pausa | **Menú** |
| Volver atrás en los menús | **B** |
| En **OPTIONS**: cambiar de página, y aplicar | **LB** y **RB**, y **Menú**. ⚠ Si sales con **B** sin aplicar, no se guarda nada |
| (propio del port) Contador de fotogramas | Pulsar la palanca derecha, **R3**. Empieza encendido, abajo a la izquierda |

- **Guardar:** el juego guarda solo al terminar un nivel, y en el mapa con **Menú** → **SAVE GAME**.
- **De dos a cuatro jugadores:** **PLAY GAME** pregunta **HOW MANY PLAYERS?**, y después cada uno pulsa un botón de su propio mando. Con la
  partida ya empezada, en el mapa, **Menú** → **PLAYER SETUP**.
- **ONLINE** está hecho para ratón: con el mando se abre y se sale con **B**, pero no se llega a sus campos.
- **Salir con el botón Xbox:** el juego espera, y si vuelves a él por la guía —otra vez el botón **Xbox**, bajar hasta el juego y **A**—
  sigue donde estaba. Si lo abres otra vez desde Dev Home, o abres otro juego entre medias, la consola lo cierra. Pero entonces vuelve él
  solo, en unos 10 segundos, **a donde estabas, y en pausa**: el mismo nivel y el mismo sitio, con tus monedas, vidas, tiempo y puntos,
  lo que llevabas puesto, y los demás jugadores con sus mandos. Con **B** apretado mientras se abre, va al título. En un nivel que avanza
  solo, vuelve al principio de ese nivel.
- **Tus partidas** son las del propio juego, y nada de lo anterior las toca. Las del PC también valen: son los archivos de
  `%APPDATA%\SuperMarioWorldRemastered\Saves\Super Mario World`, y van en el mismo sitio dentro de la carpeta del paso 8, con el juego
  cerrado.

## 10. Actualizarlo o quitarlo

**Un paquete nuevo**, con otras imágenes o porque esta receta ha cambiado: `git -C smw-remastered-xbox pull`, y después otra
vez los pasos 2 (solo su última línea), 3, 4 y 6, subiendo la versión cada vez: la consola no admite un paquete distinto con el mismo
número, ni uno más bajo. Cierra el juego e instálalo encima, como en el paso 7: las partidas, los ajustes y la ROM se quedan.

**Quitarlo de la consola**: en Dev Home, sobre el juego, el botón **Ver** y **Uninstall**. ⚠ Se lleva **tus partidas**: están en
`LocalState\SuperMarioWorldRemastered\Saves`, y el **File explorer** del portal deja bajarlas antes, archivo por archivo. Los ajustes son
`settings.cfg`, a su lado.

**Del PC**: borra `C:\smwr`. Y el certificado, si no lo quieres para nada más: en `certmgr.msc`, dentro de **Personal**, y la
copia que Windows deja en **Entidades de certificación intermedias**.

## Si la consola dice que no hay sitio

La primera instalación de un programa pasa por una zona de la consola de solo 5 GB, que comparten todos los que instales. Si está casi
llena contesta `There is not enough space on the disk` (`0x80070070`), aunque quede sitio de sobra en el resto. Las actualizaciones
van a otro lado. Así que se instala primero un paquete mínimo, la **semilla**, y después el de verdad, que ya es una actualización:

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde `C:\smwr` (escribe antes `cd C:\smwr`).

```powershell
powershell -ExecutionPolicy Bypass -File smw-remastered-xbox\tools\empaquetar.ps1 -Version 0.9.0.0 -Semilla
```

Instala `C:\smwr\paquetes\SMWRemasteredPlus_0.9.0.0_x64-semilla.msix` como en el paso 7, no lo abras, y repite el paso 7 con el
paquete de verdad.

## Cuando algo sale mal

| Lo que ves | Lo que es |
|---|---|
| `A Visual Studio 2022 le falta: …` | Ese componente no está instalado: añádelo con el instalador de Visual Studio |
| `Falta Python 3.9 o más nuevo` | No hay Python, o es viejo. Un Windows nuevo trae un `python` que solo abre la Tienda: ese no vale |
| `La carpeta … lleva espacios, eñes o acentos` | El motor no se puede compilar desde una ruta así: usa otra carpeta, como `C:\smwr` |
| Falla un paso que empieza por `preparar-`, o `No se ha podido bajar …` | No hay conexión, o se ha cortado. Vuelve a ejecutarlo |
| Falla `compilar`, y su registro habla de memoria (`C1060`, `C1002`) | El PC se ha quedado sin ella: repite el paso 3 con `-Hilos 4` al final |
| Falla `juntar-` | El archivo que nombra, en `registros`, dice por qué. Si el antivirus ha quitado algo, repite el paso 2 |
| La consola rechaza el paquete, o lo instala y sigue siendo el de antes | La versión no ha subido: el paso 6 con un `-Version` más alto |
| El juego está instalado, y al abrirlo no hace nada | No hay ningún perfil iniciado en la consola: pasa después de cada reinicio |
| Sigue pidiendo la ROM | El archivo no se llama `baserom.sfc` —Windows esconde el final de los nombres: ojo con `baserom.sfc.sfc`—, no está en `SuperMarioWorldRemastered`, o es una versión que el juego no conoce: [conoce estas](DEPENDENCIES.es.md#las-rom-que-admite) |
| La imagen se congela a los pocos segundos de abrirlo, o el juego se abre dos veces | La consola le ha quitado la gráfica. Espera sin tocar nada: se da cuenta en unos 12 segundos y se abre otra vez solo ([por qué](HOW-IT-WORKS.es.md#cuando-la-consola-le-quita-la-gráfica)) |

Lo que el juego cuenta de sí mismo está en `LocalState\uwp_boot.log`, y lo de la vez anterior, en `uwp_boot.prev.log`.
