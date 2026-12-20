# Revisión previa a la publicación

[English](review.md)

- [x] Serie reaplicada sobre la revisión upstream fijada y cotejada con el árbol Git final.
- [x] Configuración, feeds, manifiesto y hashes verificados. El ZIP único incluye las sumas de las imágenes.
- [x] Fotografías revisadas para detectar identificadores visibles y metadatos eliminados. Se excluyeron la etiqueta de la unidad y la foto con código de barras en la PCB.
- [ ] Aprobación del propietario del repositorio, las notas y los archivos. Confirmar los derechos, la atribución y la propuesta de CC BY 4.0 para las fotos antes de distribuirlas.
- [ ] Verificar los avisos y la entrega completa del código fuente correspondiente a los binarios. Revisar las recetas exactas, los archivos de fuentes y los permisos de redistribución del firmware de terceros incluido. Preparar el mecanismo de entrega del código y los avisos para adjuntarlos antes de publicar los binarios. [Licencias](../LICENSE.md).
- [x] Rangos MTD OEM documentados a partir del registro de arranque de fábrica. El registro original se conserva en privado.
- [x] El propietario confirmó el arranque TFTP en hardware de la initramfs definitiva. Una comprobación de solo lectura por SSH confirmó que OpenWrt se ejecutaba desde RAM.
- [ ] Correlacionar las pruebas físicas restantes con los hashes del lanzamiento, incluido sysupgrade de esta candidata. Una compilación limpia en otro host Linux permitiría verificar la reproducibilidad de forma independiente.
