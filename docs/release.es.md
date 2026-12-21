# Borrador de lanzamiento · v25.12.6-rp324c-rc1

[English](release.md) · [Comprobaciones de publicación](review.es.md)

**Descripción propuesta del repositorio:** Port de OpenWrt 25.12.6 para Sercomm RP324-C con compilación reproducible y 802.11k/v/r opcional.

**Título propuesto:** Sercomm RP324-C · OpenWrt 25.12.6 RC1

La candidata incluye el port para NAND, la carga a RAM mediante U-Boot original, LuCI y los valores predeterminados de LED corregidos. Wi-Fi verde usa `netdev` sobre `phy1-ap0` en modo `link`. El firmware incluye `wpad-mbedtls` completo, `usteer` y `luci-app-usteer`. Se conservan los valores de los paquetes y el usuario decide si habilita 802.11k/v/r en cada red inalámbrica.

| Archivo | Initramfs en bytes | Sysupgrade en bytes |
| --- | ---: | ---: |
| `rp324c-25.12.6-rc1.zip` | 8 478 419 | 8 694 307 |

Las imágenes también están adjuntas por separado como `openwrt-ramips-mt7621-sercomm_rp324c-initramfs-kernel.bin` y `openwrt-ramips-mt7621-sercomm_rp324c-squashfs-sysupgrade.bin`. Verifica esas descargas con `SHA256SUMS-images.txt`. Para una primera instalación, [empieza por el README](../README.es.md#instalar-desde-el-firmware-de-fábrica).

La primera publicación se prepara como versión preliminar (`v25.12.6-rp324c-rc1`). El ZIP conserva los nombres de OpenWrt, las sumas de ambas imágenes y los avisos de licencia. El archivo `rp324c-25.12.6-rc1-sources.tar.zst` reúne las fuentes de la compilación. `SHA256SUMS.txt` verifica ambos archivos de lanzamiento. **El propietario confirmó el arranque físico de la initramfs definitiva por TFTP a SDRAM.** La imagen supera 8 MiB en 89 811 bytes. El límite de la partición NAND de 8 MiB corresponde al kernel interno de sysupgrade.

## Validación

- **Initramfs definitiva.** El propietario confirmó la carga por TFTP a SDRAM. Una comprobación de solo lectura por SSH sobre Ethernet confirmó el ID del RP324-C, OpenWrt 25.12.6, la raíz en `tmpfs`, la detección de ambos chips Wi-Fi, UBI asociado a `mtd5`, los paquetes esperados y el valor `netdev` del LED Wi-Fi. Esta comprobación corresponde al arranque en RAM.

- **Pruebas físicas en ambas unidades del RP324-C con imágenes anteriores.** Arranque por TFTP en RAM, instalación desde el firmware de fábrica en la segunda unidad conservando U-Boot y sus variables, arranque NAND, instalación con ajustes limpios, sysupgrade conservando la configuración, actualización desde LuCI, Ethernet, ambas radios y sus potencias, UBI/UBIFS y corrección del LED Wi-Fi.
- **Reset en el snapshot anterior.** La pulsación corta reinició el equipo y la larga restauró los valores de fábrica. La acción WPS específica queda sin implementar.
- **Movilidad inalámbrica probada físicamente.** Fast Transition 802.11r entre radios de un mismo AP y entre los dos RP324-C, intercambio de información de Usteer, generación y sincronización de Neighbor Reports 802.11k, y habilitación de BSS Transition Management 802.11v. Este último resultado confirma la habilitación. La aceptación de cada solicitud BTM por parte del cliente queda sin medir.
- **Verificación estática de estos archivos exactos.** SHA‑256, CRC de cabecera y carga uImage, DTB y valores de LED incorporados, manifiesto y feeds fijados y compatibilidad sysupgrade `1.1`. La última modificación del port ajusta el LED verde Wi-Fi. Las pruebas de instalación persistente y de actualización mediante LuCI corresponden a compilaciones anteriores.

Consulta [instalación](install.es.md), [hardware y NAND](hardware.es.md) y las [limitaciones conocidas](../README.es.md#limitaciones-conocidas).

## Problema conocido durante Fast Transition 802.11r

En ambos RP324-C, hostapd registró repetidamente `nl80211: kernel reports: key addition failed` durante Fast Transition 802.11r, justo antes de registrar la asociación del cliente con `auth_alg=ft`. La secuencia coincide con la descrita en upstream para la instalación prematura de la PTK. El mensaje por sí solo no demuestra que el roaming haya fallado. No se ha establecido una relación causal entre el mensaje y las pérdidas de conectividad observadas en zonas de baja cobertura.

El reporte original sigue abierto. La propuesta anterior para mac80211 se cerró sin integrarse y la propuesta para hostapd sigue abierta y sin integrar. [OpenWrt #9071](https://github.com/openwrt/openwrt/issues/9071) · [PR de mac80211 #23181](https://github.com/openwrt/openwrt/pull/23181) · [PR de hostapd #26652](https://github.com/openwrt/openwrt/pull/26652).

Cuando OpenWrt integre una corrección, comprobar que esté incluida en la versión que usa el port y repetir las pruebas físicas de Fast Transition en las dos unidades. Este seguimiento no bloquea RC1.
