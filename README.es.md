# OpenWrt 25.12.6 para Sercomm RP324-C

[English](README.md) · [Hardware y NAND](docs/hardware.es.md) · [Instalación y respaldo](docs/install.es.md)

Port comunitario de OpenWrt para el Sercomm RP324-C (`sercomm,rp324c`, `ramips/mt7621`).

## Instalar desde el firmware de fábrica

Usa estas imágenes solo en un **Sercomm RP324-C**. [Respalda la NAND OEM](docs/install.es.md#respalda-primero-la-nand-oem) antes de escribir en la flash. La instalación usa el menú de U-Boot de fábrica y se probó sin sustituir el bootloader ni guardar variables nuevas.

### 1. Descarga las dos imágenes

Abre [GitHub Releases](https://github.com/FeNiXsu/sercomm-rp324c-openwrt/releases) y descarga los archivos de la misma release.

| Terminación del archivo | Para qué sirve |
| --- | --- |
| `-initramfs-kernel.bin` | Arrancar OpenWrt en RAM desde U-Boot por TFTP. |
| `-squashfs-sysupgrade.bin` | Instalar OpenWrt en la NAND después de arrancar la initramfs. |
| `SHA256SUMS-images.txt` | Verificar las dos imágenes descargadas por separado. |

En Releases también están el ZIP del firmware, el paquete de fuentes y las sumas de ambos archivos.

### 2. Conecta la consola serie

Desenchufa el RP324-C antes de abrirlo o soldar. Localiza los contactos en la [foto anotada de la PCB](docs/images/pcb-uart-pins.jpg). Suelda tres pines o cables y conecta un **adaptador USB a UART de lógica de 3,3 V**, por ejemplo un CP2102. Consulta la [foto de la PCB con los pines soldados](docs/images/pcb-front-soldered-uart.jpg).

| Contacto del RP324-C | Adaptador USB UART |
| --- | --- |
| `GND` | `GND` |
| `RX` | `TX` |
| `TX` | `RX` |

Deja el contacto **3 V** sin conectar. Mantén la zona de tensión de red cerrada y aislada mientras el equipo esté energizado. En PuTTY, selecciona **Serial**, elige el puerto **COM** del adaptador y configura **57600 baudios, 8 bits de datos, sin paridad, 1 bit de parada y sin control de flujo**. [Configuración serie en PuTTY](https://documentation.help/PuTTY/using-serial.html).

### 3. Carga la initramfs en SDRAM

1. Conecta el PC directamente al RP324-C por Ethernet. En Windows, abre [Tftpd64](https://github.com/PJO2/tftpd64), selecciona la interfaz cableada y apunta a la carpeta de la `initramfs` verificada.
2. Enciende el RP324-C con la consola serie abierta. Selecciona la opción **1** de U-Boot para cargar por TFTP a SDRAM.
3. Cuando U-Boot lo pida, introduce la IP del equipo, la IP del servidor TFTP y el nombre del archivo initramfs. Por ejemplo, usa `192.168.1.1` para el RP324-C y `192.168.1.2` para el PC. En ese ejemplo, asigna primero `192.168.1.2/24` a la interfaz Ethernet del PC y selecciona esa dirección en Tftpd64.
4. Espera la transferencia y comprueba por serie que arranca OpenWrt. En este punto OpenWrt se ejecuta en RAM.

### 4. Instala OpenWrt en la NAND

Con la initramfs en marcha, usa la imagen **sysupgrade** verificada para la primera instalación en la NAND.

#### Opción 1 — LuCI

1. Abre LuCI en [http://192.168.1.1](http://192.168.1.1). Ve a **System → Backup / Flash Firmware** y luego a **Flash new firmware image → Flash image…**.
2. Sube la imagen **sysupgrade** y comprueba que LuCI la valide. Desmarca **Keep settings and retain the current configuration** para esta primera instalación y pulsa **Continue**. Si la validación falla, detente.

#### Opción 2 — SSH y SCP

Copia la imagen **sysupgrade** a `/tmp` por Ethernet. Si OpenWrt usa su IP predeterminada `192.168.1.1`, ejecuta esto desde el PC:

```sh
scp -O openwrt-ramips-mt7621-sercomm_rp324c-squashfs-sysupgrade.bin root@192.168.1.1:/tmp/rp324c-sysupgrade.bin
```

En OpenWrt, comprueba que `board_name` sea `sercomm,rp324c`, compara la suma de la imagen con `SHA256SUMS-images.txt` y valida la imagen.

```sh
ubus call system board
sha256sum /tmp/rp324c-sysupgrade.bin
sysupgrade -T -n /tmp/rp324c-sysupgrade.bin
```

Si coinciden la placa y la suma y pasa la validación, instala con ajustes limpios.

```sh
sysupgrade -n /tmp/rp324c-sysupgrade.bin
```

Mantén la alimentación hasta que el equipo reinicie desde la NAND. Abre LuCI y establece una contraseña para `root`. Para las siguientes actualizaciones usa la imagen **sysupgrade** desde LuCI o por SSH. [Guía completa de instalación, respaldo y actualización](docs/install.es.md).

## Compilación

El código se distribuye como tres parches sobre OpenWrt `v25.12.6`, commit `64900e756efa667774214f9c6b17c113222e01f7`. El árbol final del port corresponde a `c55f2b2a9bcc64fbf0f67cd92d5cca9108f46af8`. El firmware reporta `25.12.6 / r33311-981c978eff`.

El firmware incluye LuCI, `wpad-mbedtls` completo, `usteer` y `luci-app-usteer`. Admite 802.11k/v/r. Activa estas funciones según las necesidades de cada red inalámbrica. `usteer` arranca con los valores del paquete, incluido el intercambio IPv4 sobre la red lógica `lan`. La compilación no incorpora políticas de steering personalizadas.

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
