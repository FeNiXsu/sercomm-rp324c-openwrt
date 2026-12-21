# Instalar y recuperar el RP324-C

[English](install.md) · [Hardware y foto de UART](hardware.es.md)

Usa estas imágenes solo en un RP324-C confirmado. La instalación en la segunda unidad del RP324-C se hizo desde el firmware de fábrica, con el bootloader original y sus variables existentes. El registro de fábrica muestra U-Boot 1.1.3 (18 de mayo de 2020) e identifica la opción **1** como carga por TFTP a SDRAM. La escritura permanente ocurre después, en OpenWrt mediante sysupgrade. El procedimiento se probó con imágenes anteriores. El propietario confirmó el arranque físico de la initramfs definitiva por TFTP a SDRAM.

## Respalda primero la NAND OEM

1. Desde una consola Linux OEM autorizada, guarda `cat /proc/mtd` y las líneas de particiones MTD del registro de arranque. Anota etiquetas, offsets cuando aparezcan, tamaños, geometría de bloque/página/OOB y datos sobre bloques defectuosos.
2. Identifica cada partición original mediante ese mapa. Con una herramienta que entienda NAND y lea la flash en modo de solo lectura, guarda las particiones en almacenamiento externo con espacio suficiente. Incluye el bootloader y su entorno donde estén expuestos, la calibración, la configuración de placa y las dos áreas de firmware. Para recuperar todo el chip puede hacer falta un lector NAND apropiado o una interfaz de recuperación OEM de solo lectura documentada.
3. Con una versión de `mtd-utils nanddump` que admita estas opciones, este ejemplo captura OOB y rellena bloques defectuosos. Sustituye `mtdX` y el nombre de salida según el mapa OEM en vivo. Confirma la sintaxis y el comportamiento de corrección de errores de la implementación instalada.

```sh
nanddump --bb=padbad --oob -f /mnt/backup/partition.oob.bin /dev/mtdX
```

Registra el comando, el modo ECC, el tratamiento de bloques defectuosos y el formato OOB. Verifica el código de salida, los tamaños y SHA‑256 en otro equipo antes de escribir la flash. Guarda las copias fuera del AP y en privado. Define un plan de recuperación OEM antes de continuar. La initramfs de OpenWrt expone su propio mapa, por lo que sus índices `mtdX` no identifican las particiones OEM. Un respaldo de ajustes OpenWrt guarda archivos de configuración y tiene otra finalidad. [Código de nanddump de mtd-utils](https://git.infraroot.at/mtd-utils.git/tree/nand-utils/nanddump.c).

## Serie y TFTP

1. Desenchufa el equipo antes de abrirlo. Usa un adaptador UART de lógica de 3,3 V, conecta GND y cruza TX del adaptador con RX de la placa, y RX con TX. Deja sin conectar el contacto de 3 V. Mantén cerrada y aislada la zona de tensión de red al energizar el equipo. Si no puedes disponer de acceso seguro, encarga la conexión a un técnico cualificado. Configura **57600 baudios, 8N1, sin control de flujo**.
2. Conecta el PC y el RP324-C mediante Ethernet en un enlace aislado. Verifica SHA‑256 y deja **initramfs-kernel.bin** en el directorio del servidor TFTP. Ajusta la dirección del PC según el valor que solicite o muestre la opción de U-Boot. Usa el nombre de fichero que pida el menú. No hace falta cambiar el entorno de forma permanente.
3. Selecciona la opción **1** de U-Boot para cargar a RAM mediante TFTP. Comprueba la transferencia y el arranque del kernel de OpenWrt por serie. Si el menú difiere, detente e identifica el bootloader y la revisión de placa. Conserva la flash del bootloader y sus variables.

## Primera instalación permanente

Con OpenWrt en RAM, copia la imagen **squashfs-sysupgrade.bin** verificada a `/tmp/rp324c-sysupgrade.bin`. Comprueba el hash después de transferirlo. Verifica que la salida de placa indique `board_name` igual a `sercomm,rp324c`. Empieza con ajustes limpios. Usa alimentación estable durante la escritura en NAND.

```sh
ubus call system board
sysupgrade -T -n /tmp/rp324c-sysupgrade.bin
# Ejecuta solo si la validación pasa:
sysupgrade -n /tmp/rp324c-sysupgrade.bin
```

Si la prueba rechaza la imagen, detente e investiga. Espera el reinicio antes de desconectar la alimentación. Arranca desde NAND y comprueba Ethernet, ambas radios, UBI y persistencia de los ajustes. La instalación desde la web OEM y el retorno directo a OEM quedan sin validar. [Código de sysupgrade de OpenWrt](https://github.com/openwrt/openwrt/blob/v25.12.6/package/base-files/files/sbin/sysupgrade).

## Actualizaciones posteriores mediante SSH o LuCI

Haz un respaldo de ajustes y cópialo fuera del equipo. Por SSH, sube y verifica la imagen sysupgrade en `/tmp` y ejecuta la prueba antes de actualizar. En LuCI, usa **Sistema → Copia de seguridad / Flashear firmware**, sube la imagen sysupgrade y revisa el resultado de validación antes de continuar. Conserva los ajustes solo cuando quieras mantener la configuración actual. Elige una instalación limpia para generar valores predeterminados nuevos.

```sh
sysupgrade -b /tmp/rp324c-settings.tar.gz
sysupgrade -T /tmp/rp324c-sysupgrade.bin
# Ejecuta solo si la validación pasa:
sysupgrade /tmp/rp324c-sysupgrade.bin
```

El ejemplo SSH conserva los ajustes. El respaldo puede contener credenciales. Al conservar ajustes, una entrada existente en `/etc/config/system` puede mantener el trigger anterior del LED Wi-Fi. Si hace falta, configura esa entrada en LuCI como `netdev`, dispositivo `phy1-ap0`, modo `link`. Conserva una copia verificada de la initramfs para recuperación mediante UART/TFTP.
