# Liana

Liana es un escritorio remoto seguro, pensado para ayudar a otras personas siempre con su permiso.

Está basado en [RustDesk](https://github.com/rustdesk/rustdesk) y se distribuye bajo la misma licencia, **AGPL-3.0** (ver `LICENSE`). Gracias al equipo de RustDesk por su trabajo.

## Ramas

- `master`: copia sin cambios de RustDesk. Se actualiza con «Sync fork».
- `liana`: Liana. Para traer las novedades de RustDesk, se une `master` en `liana`.

## Qué cambia respecto de RustDesk

- Nombre de la app: Liana.
- Servidor propio: `red.lianaremote.net`, con su clave pública.
- Paleta verde musgo.

Todo esto lo aplica `liana/aplicar-marca.sh` durante la compilación de Windows (ver `.github/workflows/flutter-build.yml`, paso «Aplicar marca Liana»). Si RustDesk mueve las líneas que el script cambia, el script falla, para que nunca se compile una versión a medias.

## Compilar

En GitHub, pestaña **Actions** → **Flutter Nightly Build** → **Run workflow**, eligiendo la rama `liana`. El instalador de Windows queda en los artefactos de esa ejecución.
