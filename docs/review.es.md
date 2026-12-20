# Revisión previa a la publicación

[English](review.md)

- [x] Serie reaplicada sobre la revisión upstream fijada y cotejada con el árbol Git final.
- [x] Configuración, feeds, manifiesto y hashes verificados. El ZIP único incluye las sumas de las imágenes.
- [x] Fotografías revisadas para detectar identificadores visibles y metadatos eliminados. Se excluyeron la etiqueta de la unidad y la foto con código de barras en la PCB.
- [x] El propietario dio por cerrada la etapa de desarrollo y autorizó preparar la primera publicación.
- [x] Paquete local de fuentes y avisos preparado. Incluye el árbol del port, las revisiones exactas de los feeds, la configuración y 96 archivos de descarga de la compilación. Se cotejaron los cinco blobs MediaTek con sus originales y se incluyó su aviso. [Licencias](../LICENSE.md).
- [ ] Confirmar los derechos, la atribución y la propuesta de CC BY 4.0 para las fotos antes de distribuirlas.
- [x] Rangos MTD OEM documentados a partir del registro de arranque de fábrica. El registro original se conserva en privado.
- [x] El propietario confirmó el arranque TFTP en hardware de la initramfs definitiva. Una comprobación de solo lectura por SSH confirmó que OpenWrt se ejecutaba desde RAM.
- [x] Sysupgrade persistente y LuCI comprobados en compilaciones anteriores. Ambas unidades demostraron funcionamiento satisfactorio con Ethernet, Wi-Fi y roaming. La última modificación del port ajusta el LED verde Wi-Fi.

## Preparación en GitHub

Confirma la cuenta propietaria y el nombre del repositorio. Crea un borrador marcado como pre-release con el tag `v25.12.6-rp324c-rc1` y las [notas de lanzamiento](release.es.md). Adjunta `rp324c-25.12.6-rc1.zip`, `rp324c-25.12.6-rc1-sources.tar.zst` y `SHA256SUMS.txt` al mismo lanzamiento. La publicación queda para la aprobación final. [Documentación de GitHub Releases](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository).
