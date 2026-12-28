# Trae el motor, el código del juego, el editor de Godot y lo que hace falta para compilar, en las versiones con las que está
# probado, y pone en el motor y en el juego los cambios de esta receta. Se puede repetir: lo que ya está se queda como está, y si
# la receta ha cambiado, pone los cambios nuevos.
#
# ⚠ Lo que cambies a mano en motor\ o en juego\ se pierde cuando la receta cambia.
. (Join-Path $PSScriptRoot 'comun.ps1')
if (-not (Get-Command git -EA SilentlyContinue)) { throw 'Falta Git: https://git-scm.com/downloads/win' }
$python = Find-Python
$env:GIT_TERMINAL_PROMPT = '0'             # si una dirección ya no existe, que falle en vez de pedir una contraseña
$descargas = Join-Path $raiz 'descargas'

# Un archivo, comprobado por su SHA-256.
function Get-Archivo([string]$url, [string]$destino, [string]$huella) {
    if (-not (Test-Path -LiteralPath $destino)) {
        New-Item -ItemType Directory -Force (Split-Path -Parent $destino) | Out-Null
        & curl.exe --fail -sSL -o "$destino.parte" $url
        if ($LASTEXITCODE) { throw "No se ha podido bajar $url" }
        Move-Item -LiteralPath "$destino.parte" $destino -Force
    }
    $es = (Get-FileHash -LiteralPath $destino -Algorithm SHA256).Hash
    if ($es -ne $huella) { throw "$destino no es el archivo que se esperaba (SHA-256 $es): apártalo y repite." }
}

# Un .zip, descomprimido en su sitio. Lo que haya que hacerle va en $antes: así, en su sitio solo hay carpetas terminadas.
function Get-Carpeta([string]$nombre, [string]$destino, [string]$url, [string]$huella, [scriptblock]$antes) {
    if (Test-Path -LiteralPath $destino) { Write-Host "== $nombre ya estaba" -ForegroundColor Cyan; return }
    Write-Host "== $nombre" -ForegroundColor Cyan
    Get-Archivo $url "$descargas\$nombre.zip" $huella
    New-Item -ItemType Directory -Force "$descargas\$nombre", (Split-Path -Parent $destino) | Out-Null
    & "$env:SystemRoot\System32\tar.exe" -xf "$descargas\$nombre.zip" -C "$descargas\$nombre"
    if ($LASTEXITCODE) { throw "No se ha podido descomprimir $nombre.zip" }
    if ($antes) { & $antes "$descargas\$nombre" }
    Move-Item -LiteralPath "$descargas\$nombre" $destino
    Write-Host '   bien' -ForegroundColor Green
}

# Un proyecto en un commit exacto, con los cambios de esta receta encima: sus parches y sus archivos de src\. Los renglones acaban
# siempre como en Unix: así sale igual en cualquier PC, tenga como tenga Git configurado, y es como se ha probado.
function Get-Proyecto([string]$nombre, [string]$destino, [string]$url, [string]$commit, [string[]]$parches, $nuevos) {
    $cambios = @($parches | ForEach-Object { Join-Path $repo "patches\$_" })
    $huellas = @($cambios) + @($nuevos.Keys | ForEach-Object { Join-Path $repo "src\$_" }) |
        ForEach-Object { (Get-FileHash -LiteralPath $_ -Algorithm SHA256).Hash }
    $receta = @($commit) + @($huellas) -join ' '
    $marca = Join-Path $destino '.git\receta.txt'           # lo que lleva puesto; se escribe lo último
    if ((Test-Path -LiteralPath $marca) -and (Get-Content -LiteralPath $marca -Raw).Trim() -eq $receta) {
        Write-Host "== $nombre ya estaba" -ForegroundColor Cyan; return
    }
    Invoke-Paso "preparar-$nombre-1-bajar" {
        if (-not (Test-Path -LiteralPath "$destino\.git")) { & git init -q $destino }
        & git -C $destino config core.autocrlf false
        & git -C $destino config core.eol lf
        & git -C $destino cat-file -e "$commit^{commit}"
        if ($LASTEXITCODE) { & git -C $destino fetch -q --depth 1 $url $commit }
    }
    Invoke-Paso "preparar-$nombre-2-cambios" {
        & git -C $destino reset -q --hard $commit
        foreach ($uno in $cambios) {
            if ($LASTEXITCODE -eq 0) { & git -C $destino apply --index --whitespace=nowarn $uno }
        }
    }
    foreach ($uno in $nuevos.Keys) {
        $sitio = Join-Path $destino $nuevos[$uno]
        New-Item -ItemType Directory -Force $sitio | Out-Null
        Copy-Item -LiteralPath (Join-Path $repo "src\$uno") -Destination $sitio -Force
    }
    Set-Content -LiteralPath $marca -Value $receta -Encoding ascii
}

# --- el motor y el juego ---------------------------------------------------------------------------------------------
Get-Proyecto 'motor' $motor 'https://github.com/godotengine/godot' 'ed1daf0bf001b61586d9930840f2f1394092c079' `
    @('01-xbox-support.patch', '02-smw-remastered.patch') ([ordered]@{ 'pipeline_recipes.cpp' = 'drivers\d3d12'; 'pipeline_recipes.h' = 'drivers\d3d12' })
Get-Proyecto 'juego' $juego 'https://github.com/Boswer811/Super-Mario-World-Remastered-Plus' '0dffd20ccf049d56570afa3cd9a3bc4d7935739a' `
    @('03-game.patch') ([ordered]@{ 'Xbox.gd' = 'Xbox'; 'export_presets.cfg' = '.' })

# --- con qué se junta el juego ---------------------------------------------------------------------------------------
# El editor de Godot. No toca el tuyo, si lo tienes: con «_sc_» al lado, todo lo suyo se queda en su carpeta.
Get-Carpeta 'editor' $editor 'https://github.com/godotengine/godot/releases/download/4.7.1-stable/Godot_v4.7.1-stable_win64.exe.zip' `
    'C7A289051EAEFB460B0106B60E9CD5BEE0EF55FD102DCB2BED1EB356CF3D90A1' {
    param($carpeta)
    New-Item -ItemType File -Force (Join-Path $carpeta '_sc_') | Out-Null
}

# --- con qué se compila el motor -------------------------------------------------------------------------------------
# Mesa traduce los sombreadores de Godot a los de Direct3D 12. Esta es la que Godot publica ya compilada, y lo está para el CRT
# estático; en un programa para la consola va el dinámico, y el soporte de Xbox trae con qué adaptarla.
Get-Carpeta 'mesa' "$deps\mesa-x86_64-msvc" 'https://github.com/godotengine/godot-nir-static/releases/download/25.3.1-3/godot-nir-static-x86_64-msvc-release.zip' `
    'F7796C97657FAB348774906DC938BB46FBFD1E45434244141FC8886E5E4B5530' {
    param($carpeta)
    & $python -X utf8 "$motor\xbox\patch_static_crt_lib.py" "$carpeta\bin\libNIR.windows.x86_64.lib" | Out-Null
    if ($LASTEXITCODE) { throw 'No se ha podido adaptar la biblioteca de Mesa' }
}
# Las cabeceras de Direct3D 12 de Microsoft. Ninguna de sus DLL va en el paquete.
Get-Carpeta 'agility-sdk' "$deps\agility_sdk" 'https://www.nuget.org/api/v2/package/Microsoft.Direct3D.D3D12/1.618.5' `
    '0027FC24F947C48DBDED13ADA7D280BE221EB651644E23A8A476F0F1F0A079DD'
if (Test-Path -LiteralPath "$venv\Lib\site-packages\SCons") { Write-Host '== scons ya estaba' -ForegroundColor Cyan } else {
    Invoke-Paso 'preparar-scons' {
        & $python -m venv $venv
        if ($LASTEXITCODE -eq 0) { & "$venv\Scripts\python.exe" -m pip install --quiet --disable-pip-version-check 'scons==4.11.1' }
    }
}

Write-Host "todo listo en $raiz. La carpeta «descargas» ya no hace falta." -ForegroundColor Green
