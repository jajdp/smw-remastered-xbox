# tools/

*(English: [README.md](README.md))*

Se ejecutan en este orden, como dice [`../docs/INSTALL.es.md`](../docs/INSTALL.es.md):

| | |
|---|---|
| `preparar.ps1` | Descarga el motor, el código del juego, el editor de Godot y con qué se compila el motor, y pone nuestros cambios en el motor y en el juego |
| `compilar.ps1` | Compila el motor. Si se corta, o cambias algo, sigue por donde iba. `-Hilos 4`, si el PC se queda sin memoria |
| `juntar.ps1` | Junta el juego en un solo archivo, `game.pck` |
| `empaquetar.ps1 -Version 1.0.0.0` | Lo empaqueta y lo firma con tu certificado. Con `-Semilla`, un paquete mínimo, para cuando la consola dice que no hay sitio |

Estos son los que usan ellos, y no se ejecutan solos:

| | |
|---|---|
| `comun.ps1` | Lo que comparten los otros cuatro |
| `imagenes.ps1` | Dibuja las imágenes que falten en el paquete |

No hay ninguna ruta que editar: todo va en la carpeta que contiene a este repositorio. Cada paso deja todo lo que dice en
`registros\`, al lado.

⚠ Lo que cambies a mano en `motor\` o en `juego\` se pierde cuando cambia esta receta: `preparar.ps1` los deja otra vez como vienen.

`-Version` tiene que subir en cada paquete. La consola no cambia un paquete instalado por otro que lleve la misma versión, y el fallo
hace pensar que lo que está mal es la compilación nueva.
