# OpenWrt 25.12.6 para Sercomm RP324-C

[English](README.md) · [Hardware y NAND](docs/hardware.es.md) · [Instalación y respaldo](docs/install.es.md)

Port comunitario para el extensor Wi-Fi Sercomm RP324-C (`sercomm,rp324c`, `ramips/mt7621`). El código se distribuye como tres parches sobre OpenWrt `v25.12.6`, commit `64900e756efa667774214f9c6b17c113222e01f7`. El árbol final del port corresponde a `c55f2b2a9bcc64fbf0f67cd92d5cca9108f46af8`. El firmware reporta `25.12.6 / r33311-981c978eff`.

| Variante | Paquetes y uso |
| --- | --- |
| **Standard** | LuCI y `wpad-basic-mbedtls`. Usa la initramfs Standard para la instalación y recuperación documentadas. |
| **Roaming** | LuCI, `wpad-mbedtls` completo, `usteer` y `luci-app-usteer` para 802.11k/v/r. `usteer` arranca con los valores de fábrica, incluido el intercambio IPv4 sobre la red lógica `lan`. Configura el roaming para cada instalación. |

## Compilación

Usa un host Linux compatible e instala los [requisitos de compilación de OpenWrt](https://openwrt.org/docs/guide-developer/toolchain/install-buildsystem). En WSL, usa su sistema de archivos Linux. Ejecuta cada variante desde el repositorio candidato con una ruta nueva e independiente.

```sh
JOBS=6 bash scripts/build.sh standard ../openwrt-rp324c-standard
JOBS=6 bash scripts/build.sh roaming ../openwrt-rp324c-roaming
```

El script comprueba la revisión de OpenWrt y el árbol Git con parches, fija todos los feeds mediante `feeds.buildinfo`, aplica el `config.buildinfo` seleccionado y verifica el manifiesto y los metadatos generados. Los cambios opcionales de Kconfig figuran también en [roaming.config](configs/roaming/roaming.config). Las salidas quedan en `bin/targets/ramips/mt7621/` dentro de cada checkout. La receta fija las fuentes y los paquetes seleccionados. La reproducción byte a byte puede depender del host y del material de firma de la compilación.

El firmware se distribuye mediante archivos de lanzamiento. Cada uno incluye ambas imágenes, el manifiesto, los tres buildinfo, `profiles.json` y `sha256sums`. Verifica los hashes del archivo y de las imágenes antes de usarlas. Consulta las [notas candidatas](docs/release.es.md) para ver tamaños, validación y limitaciones.

## Problemas documentados en upstream

Las pruebas registraron `Unexpected Link measurement report, token 1` y `nl80211: kernel reports: key addition failed`. Los informes upstream dan contexto. Las pruebas no establecieron la causa en este equipo y el informe de MT76 corresponde a otro dispositivo. [OpenWrt #25918](https://github.com/openwrt/openwrt/issues/25918) · [OpenWrt #9071](https://github.com/openwrt/openwrt/issues/9071) · [MT76 #1098](https://github.com/openwrt/mt76/issues/1098).

[Licencias](LICENSE.md) · [Comprobaciones de publicación](docs/review.es.md)
