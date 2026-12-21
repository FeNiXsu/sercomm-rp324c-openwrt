# Hardware y flash del RP324-C

[English](hardware.md) · [Instalación](install.es.md)

| Componente | Evidencia del port y de las pruebas |
| --- | --- |
| SoC y memoria | MediaTek MT7621, 128 MiB de RAM |
| Flash | NAND SLC de 128 MiB, bloques de borrado de 128 KiB y páginas de 2 KiB |
| Radio | MT7603E en 2,4 GHz y MT7615E en 5 GHz. Ambas probadas. |
| Ethernet | Un puerto DSA expuesto, `lan`. Probado. |
| Serie | UART a 57600 baudios, 8N1. Véase la foto anotada. |
| Botones | En las pruebas del snapshot anterior, una pulsación corta de Reset reinició el equipo y una larga restauró los valores de fábrica. El DTS identifica WPS. El port carece de una acción WPS dedicada. |

## Exterior

![RP324-C ensamblado con vistas de los LED frontales, la carcasa en ángulo, el enchufe y el puerto LAN junto a Reset](images/rp324c-assembled.jpg)

Confirma el sufijo del modelo en la etiqueta física. El expediente regulatorio aporta vistas del exterior de la familia RP324. [Fotografías exteriores del RP324](https://fccid.io/P27RP324/External-Photos/External-Photos-4554311).

![Etiqueta exterior del Sercomm donde figura el modelo RP324-C](images/exterior-label.jpg)

## PCB y UART

| Cara frontal de la PCB con los pines UART soldados | Cara posterior de la PCB |
| --- | --- |
| ![Cara frontal de la PCB con tres pines UART soldados](images/pcb-front-soldered-uart.jpg) | ![Cara posterior de la PCB](images/pcb-reverse-overview.jpg) |

![Pines UART de la PCB marcados RX, 3 V, TX y GND](images/pcb-uart-pins.jpg)

[Zona de radios](images/pcb-radios.jpg) · [MT7603E en detalle](images/mt7603e-2ghz.jpg) · [MT7615E en detalle](images/mt7615e-5ghz.jpg)

En la orientación de la foto, desde el tornillo hacia JP4 los contactos están anotados RX, 3 V, TX y GND. Las etiquetas RX/TX corresponden a la placa. Consulta [conexión serie y seguridad](install.es.md#serie-y-tftp).

## Distribución NAND

El port sustituye deliberadamente los dos bancos de firmware de fábrica por una sola instalación de OpenWrt. El kernel tiene una partición dedicada para el U-Boot original, y UBI ocupa el resto de la NAND a partir del final del kernel. Así queda más espacio para el sistema raíz y la capa escribible. Si OpenWrt deja de arrancar, la recuperación es manual. Mientras U-Boot funcione, se puede [arrancar la initramfs en RAM por TFTP](install.es.md#serie-y-tftp) desde la consola serie y reinstalar con sysupgrade.

**Distribución OEM observada en el arranque de fábrica.** Los offsets están en bytes y el extremo final es exclusivo. El kernel original detecta 128 MiB de NAND, con páginas de 2048 bytes y 64 bytes de OOB por página.

| Entrada MTD | Inicio | Fin (exclusivo) |
| --- | ---: | ---: |
| `ALL` | `0x000000` | `0x7f80000` |
| `Bootloader` | `0x000000` | `0x080000` |
| `Config` | `0x080000` | `0x0a0000` |
| `Factory` | `0x0a0000` | `0x0c0000` |
| `firmware` | `0x140000` | `0x2140000` |
| `rootfs` | `0x411859` | `0x2140000` |
| `rootfs_data` | `0x1020000` | `0x2140000` |
| `firmware2` | `0x2140000` | `0x4140000` |

`ALL` es una entrada OEM solapada que termina en el offset indicado. `rootfs` y `rootfs_data`, creada automáticamente, están dentro de `firmware`. El kernel OEM marca `rootfs` como solo lectura debido a que su inicio no está alineado a un bloque de borrado. Cada banco de firmware ocupa 32 MiB. El arranque de fábrica registrado usa SquashFS y JFFS2 directamente sobre MTD. Captura el mapa OEM en vivo antes de instalar. Las regiones sin etiqueta quedan sin caracterizar. Fuente privada en `Bootlog.txt`.

**Distribución OpenWrt** según [el DTS del port](../patches/0001-ramips-add-support-for-Sercomm-RP324-C.patch). Los offsets y longitudes están en bytes.

| Partición | Inicio | Longitud | Capacidad |
| --- | ---: | ---: | ---: |
| `Bootloader` | `0x000000` | `0x080000` | 512 KiB |
| `Config` | `0x080000` | `0x020000` | 128 KiB |
| `Factory` | `0x0a0000` | `0x020000` | 128 KiB |
| `reserved` | `0x0c0000` | `0x080000` | 512 KiB |
| `kernel` | `0x140000` | `0x800000` | 8 MiB |
| `ubi` | `0x940000` | `0x76c0000` | 118.75 MiB |

OpenWrt conserva los rangos de `Bootloader`, `Config` y `Factory`. El DTS marca `Bootloader`, `Factory` y `reserved` como solo lectura. El equipo lee la calibración y las MAC propias mediante NVMEM. UBI gestiona los volúmenes, el reparto del desgaste y los bloques de borrado defectuosos dentro de su partición de 118,75 MiB. OpenWrt guarda ahí el sistema raíz SquashFS de solo lectura y usa UBIFS para la capa escribible. El kernel y las particiones anteriores quedan fuera del área administrada por UBI. [Documentación UBI/UBIFS del kernel Linux](https://www.kernel.org/doc/html/latest/filesystems/ubifs.html).

## LEDs

Power verde permanece encendido. LAN verde refleja el enlace físico y la actividad TX/RX. Wi-Fi verde sigue el enlace de `phy1-ap0` mediante `netdev`. Su estado depende de esa interfaz AP, por lo que otra radio activa por sí sola no enciende el LED. El rojo y el azul quedan sin función asignada en operación normal. El rojo conserva los alias de failsafe y actualización.
