# OpenWrt 25.12.6 para Sercomm RP324-C

[English](README.md) · [Hardware y NAND](docs/hardware.es.md) · [Instalación y respaldo](docs/install.es.md)

Port comunitario para el extensor Wi-Fi Sercomm RP324-C (`sercomm,rp324c`, `ramips/mt7621`). El código se distribuye como tres parches sobre OpenWrt `v25.12.6`, commit `64900e756efa667774214f9c6b17c113222e01f7`. El árbol final del port corresponde a `c55f2b2a9bcc64fbf0f67cd92d5cca9108f46af8`. El firmware reporta `25.12.6 / r33311-981c978eff`.

El firmware incluye LuCI, `wpad-mbedtls` completo, `usteer` y `luci-app-usteer`. Admite 802.11k/v/r. Activa estas funciones según las necesidades de cada red inalámbrica. `usteer` arranca con los valores del paquete, incluido el intercambio IPv4 sobre la red lógica `lan`. La compilación no incorpora políticas de steering personalizadas.

## Compilación

Usa un host Linux compatible e instala los [requisitos de compilación de OpenWrt](https://openwrt.org/docs/guide-developer/toolchain/install-buildsystem). En WSL, usa su sistema de archivos Linux. Ejecuta la compilación desde el repositorio candidato e indica una ruta nueva.

```sh
JOBS=6 bash scripts/build.sh ../openwrt-rp324c
```

El script comprueba la revisión de OpenWrt y el árbol Git con parches, fija todos los feeds mediante `feeds.buildinfo`, aplica [`configs/config.buildinfo`](configs/config.buildinfo) y verifica el manifiesto y los metadatos generados. Las salidas quedan en `bin/targets/ramips/mt7621/`. La receta fija las fuentes y los paquetes seleccionados. La reproducción byte a byte puede depender del host y del material de firma de la compilación.

El archivo de lanzamiento incluye initramfs, sysupgrade, el manifiesto, los tres buildinfo, `profiles.json` y `sha256sums`, además de los avisos de licencia. El paquete de fuentes acompaña al firmware. Verifica los hashes del archivo y de las imágenes antes de usarlas. El propietario confirmó el arranque físico de la initramfs definitiva por TFTP a SDRAM. Consulta las [notas candidatas](docs/release.es.md) para ver tamaños, validación y limitaciones.

## Limitaciones conocidas

Las pruebas también registraron `Unexpected Link measurement report, token 1`. Un reporte de MT76 recoge el mensaje de instalación de clave en otro dispositivo. [OpenWrt #25918](https://github.com/openwrt/openwrt/issues/25918) · [MT76 #1098](https://github.com/openwrt/mt76/issues/1098).

### Aviso durante Fast Transition 802.11r

En ambos RP324-C, hostapd registró repetidamente `nl80211: kernel reports: key addition failed` durante Fast Transition 802.11r, justo antes de registrar la asociación del cliente con `auth_alg=ft`. La secuencia coincide con la descrita en upstream para la instalación prematura de la PTK. El mensaje por sí solo no demuestra que el roaming haya fallado. No se ha establecido una relación causal entre el mensaje y las pérdidas de conectividad observadas en zonas de baja cobertura.

El reporte original sigue abierto. La propuesta anterior para mac80211 se cerró sin integrarse y la propuesta para hostapd sigue abierta y sin integrar. [OpenWrt #9071](https://github.com/openwrt/openwrt/issues/9071) · [PR de mac80211 #23181](https://github.com/openwrt/openwrt/pull/23181) · [PR de hostapd #26652](https://github.com/openwrt/openwrt/pull/26652).

Cuando OpenWrt integre una corrección, comprobar que esté incluida en la versión que usa el port y repetir las pruebas físicas de Fast Transition en las dos unidades. Este seguimiento no bloquea RC1.

[Licencias](LICENSE.md) · [Comprobaciones de publicación](docs/review.es.md)
