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

Confirma el sufijo del modelo en la etiqueta física. El expediente regulatorio aporta vistas del exterior de la familia RP324. [Fotografías exteriores del RP324](https://fccid.io/P27RP324/External-Photos/External-Photos-4554311).

![Pines UART de la PCB marcados RX, 3 V, TX y GND](images/pcb-uart-pins.jpg)

[Zona de radios](images/pcb-radios.jpg) · [MT7603E en detalle](images/mt7603e-2ghz.jpg) · [MT7615E en detalle](images/mt7615e-5ghz.jpg)

En la orientación de la foto, desde el tornillo hacia JP4 los contactos están anotados RX, 3 V, TX y GND. Las etiquetas RX/TX corresponden a la placa. Consulta [conexión serie y seguridad](install.es.md#serie-y-tftp).

## Distribución NAND

**Evidencia del OEM.** Los respaldos locales incluyen archivos denominados `mtd4_firmware.bin` y `mtd5_firmware2.bin`, de 32 MiB cada uno. Quedan acreditados los nombres consignados en los respaldos y el tamaño capturado. La evidencia disponible es insuficiente para precisar los offsets originales, todas las particiones o el mapa completo. Captura el mapa del firmware OEM antes de instalar. Los respaldos se conservan en privado.

**Distribución OpenWrt** según [el DTS del port](../patches/0001-ramips-add-support-for-Sercomm-RP324-C.patch). Los offsets y longitudes están en bytes.

| Partición | Inicio | Longitud | Capacidad |
| --- | ---: | ---: | ---: |
| `Bootloader` | `0x000000` | `0x080000` | 512 KiB |
| `Config` | `0x080000` | `0x020000` | 128 KiB |
| `Factory` | `0x0a0000` | `0x020000` | 128 KiB |
| `reserved` | `0x0c0000` | `0x080000` | 512 KiB |
| `kernel` | `0x140000` | `0x800000` | 8 MiB |
| `ubi` | `0x940000` | `0x76c0000` | 118.75 MiB |

El DTS marca `Bootloader`, `Factory` y `reserved` como solo lectura. El equipo lee la calibración y las MAC propias mediante NVMEM. El kernel conserva una partición NAND dedicada para el bootloader original. UBI gestiona los volúmenes, el desgaste y los bloques defectuosos en el área restante del firmware. OpenWrt aloja el sistema raíz SquashFS de solo lectura y usa UBIFS para la capa escribible. [Documentación UBI/UBIFS del kernel Linux](https://www.kernel.org/doc/html/latest/filesystems/ubifs.html).

## LEDs

Power verde permanece encendido. LAN verde refleja el enlace físico y la actividad TX/RX. Wi-Fi verde sigue el enlace de `phy1-ap0` mediante `netdev`. Su estado depende de esa interfaz AP, por lo que otra radio activa por sí sola no enciende el LED. El rojo y el azul quedan sin función asignada en operación normal. El rojo conserva los alias de failsafe y actualización.
