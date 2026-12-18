# Borrador de lanzamiento · v25.12.6-rp324c-rc1

[English](release.md) · [Comprobaciones de publicación](review.es.md)

**Descripción propuesta del repositorio:** Port de OpenWrt 25.12.6 para Sercomm RP324-C con compilaciones reproducibles Standard y Roaming 802.11k/v/r.

**Título propuesto:** Sercomm RP324-C · OpenWrt 25.12.6 RC1

La candidata incluye el port para NAND, la carga a RAM mediante U-Boot original, LuCI y los valores predeterminados de LED corregidos. Ambas variantes usan `netdev` sobre `phy1-ap0` en modo `link` para Wi-Fi verde. Roaming añade `wpad-mbedtls` completo, `usteer` y `luci-app-usteer`. Las políticas conservan los valores predeterminados de los paquetes y se pueden definir para cada instalación.

| Archivo | Initramfs en bytes | Sysupgrade en bytes |
| --- | ---: | ---: |
| `rp324c-25.12.6-rc1-standard.zip` | 8 169 558 | 8 366 627 |
| `rp324c-25.12.6-rc1-roaming.zip` | 8 478 419 | 8 694 307 |

Tras la aprobación, adjunta los dos ZIP y `SHA256SUMS.txt` al lanzamiento. Los directorios de variante conservan los nombres generados por OpenWrt y sus sumas. Empieza la instalación OEM con la initramfs Standard y selecciona el sysupgrade deseado. La initramfs Roaming supera 8 MiB. Su arranque TFTP con este tamaño exacto sigue por confirmar. El límite de 8 MiB de la NAND corresponde al kernel interno del sysupgrade.

## Validación

- **Pruebas físicas comunicadas en Gemelo 1 y Gemelo 2.** Arranque por TFTP en RAM, instalación desde OEM en Gemelo 2 conservando U-Boot y sus variables, arranque NAND, instalación con ajustes limpios, sysupgrade conservando la configuración, actualización desde LuCI, Ethernet, ambas radios y sus potencias, UBI/UBIFS y corrección del LED Wi-Fi.
- **Reset en el snapshot anterior.** La pulsación corta reinició el equipo y la larga restauró los valores de fábrica. La acción WPS específica queda sin implementar.
- **Roaming probado físicamente.** Fast Transition 802.11r entre radios de un mismo AP y entre los dos RP324-C, intercambio de información de Usteer, generación y sincronización de Neighbor Reports 802.11k, y habilitación de BSS Transition Management 802.11v. Este último resultado confirma la habilitación. La aceptación de cada solicitud BTM por parte del cliente queda sin medir.
- **Verificación estática de estos archivos exactos.** SHA‑256, CRC de cabecera y carga uImage, DTB y valores de LED incorporados, manifiestos y feeds fijados por variante y compatibilidad sysupgrade `1.1`. Correlaciona el firmware de las pruebas físicas con los SHA‑256 publicados antes de afirmar que cada binario candidato pasó una prueba física.

Consulta [instalación](install.es.md), [hardware y NAND](hardware.es.md) y las [referencias upstream](../README.es.md#problemas-documentados-en-upstream).
