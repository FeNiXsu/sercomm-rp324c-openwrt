# Revisión previa a la publicación

[English](review.md)

- [x] Serie reaplicada sobre la revisión upstream fijada y cotejada con el árbol Git final.
- [x] Configuración, feeds, manifiestos y hashes de ambas variantes verificados. Los ZIP incluyen las sumas de la variante correspondiente.
- [x] Fotografías revisadas para detectar identificadores visibles y metadatos eliminados. Se excluyeron la etiqueta de la unidad y la foto con código de barras en la PCB.
- [ ] Aprobación del propietario del repositorio, las notas y los archivos. Confirmar los derechos, la atribución y la propuesta de CC BY 4.0 para las fotos antes de distribuirlas.
- [ ] Verificar los avisos y la entrega completa del código fuente correspondiente a los binarios. Revisar las recetas exactas, los archivos de fuentes y los permisos de redistribución del firmware de terceros incluido. Preparar el mecanismo de entrega del código y los avisos para adjuntarlos antes de publicar los binarios. [Licencias](../LICENSE.md).
- [ ] Confirmar el mapa OEM completo mediante un registro de fábrica saneado o `/proc/mtd` de fábrica con offsets de una fuente autorizada. La guía actual identifica únicamente las dos áreas de firmware respaldadas.
- [ ] Correlacionar las pruebas físicas con los SHA‑256 exactos del lanzamiento. Mantener la initramfs Roaming pendiente de prueba TFTP en hardware hasta comprobarla. Una compilación limpia de ambas variantes en otro host Linux permitiría verificar la reproducibilidad de forma independiente.
