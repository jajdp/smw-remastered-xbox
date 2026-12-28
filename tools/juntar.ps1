# Junta el juego en un solo archivo, el que abre el motor en la consola: paquetes\game.pck
#   juntar.ps1
#
# Lo hace el editor de Godot, sin abrir ninguna ventana: primero prepara los dibujos y los sonidos, y luego lo mete todo junto. La
# primera vez tarda más; después solo prepara lo que haya cambiado.
. (Join-Path $PSScriptRoot 'comun.ps1')
$godot = Join-Path $editor 'Godot_v4.7.1-stable_win64_console.exe'
Confirm-Ruta "$juego\.git\receta.txt" 'Falta el código del juego, o está a medias: ejecuta preparar.ps1.'
Confirm-Ruta $godot 'Falta el editor de Godot: ejecuta preparar.ps1.'
New-Item -ItemType Directory -Force $paquetes, $registros | Out-Null

# Lo que dice el editor va a dos archivos, y de ahí al registro del paso: leído sobre la marcha, a veces se queda esperando.
function Invoke-Editor([string]$nombre, [string[]]$ordenes) {
    Invoke-Paso $nombre {
        $dice = Join-Path $registros "$nombre-editor.txt"
        $proceso = Start-Process -FilePath $godot -ArgumentList (@('--headless', '--path', $juego) + $ordenes) -NoNewWindow -Wait -PassThru `
            -RedirectStandardOutput $dice -RedirectStandardError "$dice.errores"
        $todo = Get-Content -LiteralPath $dice, "$dice.errores" -Encoding utf8
        $todo
        # Ese guion del juego nombra un complemento que su autor ya quitó. No lo usa ninguna pantalla.
        $malos = @($todo | Where-Object { $_ -match 'SCRIPT ERROR|Parse Error|Failed to load script' -and $_ -notmatch 'InputHelper|input_binding_node\.gd' })
        $malos | ForEach-Object { "error: $_" }
        $global:LASTEXITCODE = $(if ($proceso.ExitCode) { $proceso.ExitCode } elseif ($malos) { 1 } else { 0 })
    }
}
if (Test-Path -LiteralPath $datos) { Move-Item -LiteralPath $datos "$datos.anterior" -Force }
Invoke-Editor 'juntar-1-preparar' @('--import')
Invoke-Editor 'juntar-2-meter' @('--export-pack', 'Xbox', $datos)

# El editor acaba «bien» también cuando no ha podido escribirlo.
Confirm-Ruta $datos 'El editor no lo ha dejado: mira registros\juntar-2-meter.log'
$cabeza = New-Object byte[] 4
$archivo = [IO.File]::OpenRead($datos)
try { [void]$archivo.Read($cabeza, 0, 4) } finally { $archivo.Close() }
if ([Text.Encoding]::ASCII.GetString($cabeza) -ne 'GDPC' -or (Get-Item -LiteralPath $datos).Length -lt 50MB) {
    throw "$datos no está entero: mira registros\juntar-2-meter.log"
}
Write-Host ('listo: {0}  ({1:N1} MB)' -f $datos, ((Get-Item -LiteralPath $datos).Length / 1MB)) -ForegroundColor Green
